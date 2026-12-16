#' What the connected frontends support
#'
#' @description
#' Jupyter frontends can tell the kernel which protocols they implement: a
#' frontend extension announces them when it connects to the kernel, over a
#' comm to the `r-jupyter.frontend-capabilities` target that the kernel
#' registers at startup. In JupyterLab, the
#' [jupyterlab-frontend-capabilities](https://github.com/r-jupyter/jupyterlab-frontend-capabilities)
#' plugin announces for the extensions that register with it. A package can
#' then tell whether a frontend will show what it sends, and send a frontend
#' that connects later the state it missed.
#'
#' * `frontend_capabilities()` lists what each connection announced. A
#'   notebook and a console on the same kernel are two connections, and so
#'   are two browser pages.
#' * `frontend_has()` tests whether at least one connection announced a
#'   capability, and a version of its protocol.
#' * `frontend_on_announce()` calls `handler(capabilities, connection)` each
#'   time a connection announces its capabilities, or changes them: when it
#'   connects, and when the kernel restarts. Packages with state use it to
#'   send it again.
#'
#' Announcements are handled between cells, as all messages from frontends:
#' a frontend that connects while a cell runs is known once it has finished.
#' Frontends that announce nothing, such as headless runs with papermill or
#' nbconvert, and kernels without the `frontend_capabilities` capability
#' (see [xeusr_capabilities()]), have no capabilities: `frontend_has()` is
#' then `FALSE`, and handlers are never called.
#'
#' @param capability The name of a capability, a single string. By
#'   convention, the comm target or MIME type of the protocol, such as
#'   `"r-jupyter.statusbar"`.
#' @param protocol A version of the capability's protocol, an integer, or
#'   `NULL` for any version.
#' @param handler A function of `capabilities`, what the connection
#'   announced, and `connection`, its id. It is called between cells, and
#'   what it sends over comms reaches every connected frontend. An error in
#'   it is logged by the kernel, and doesn't stop other handlers.
#'
#' @returns
#' * `frontend_capabilities()`: a named list, by connection, of what each
#'   announced: a named list, by capability, such as
#'   `list("r-jupyter.statusbar" = list(protocols = 1L))`.
#' * `frontend_has()`: `TRUE` or `FALSE`.
#' * `frontend_on_announce()`: a function without arguments that stops the
#'   handler, invisibly.
#'
#' @examples
#' frontend_has("r-jupyter.statusbar")
#'
#' if (frontend_has("r-jupyter.statusbar", protocol = 1)) {
#'   # Show items in the status bar
#' } else {
#'   # Fall back, as to text in the cell's output
#' }
#'
#' stop_handler <- frontend_on_announce(function(capabilities, connection) {
#'   if ("r-jupyter.statusbar" %in% names(capabilities)) {
#'     # Send the items again
#'   }
#' })
#' stop_handler()
#'
#' @name frontend
NULL

#' @rdname frontend
#' @export
frontend_capabilities <- function() {
  if (!xeusr_has_capability("frontend_capabilities")) {
    return(stats::setNames(list(), character()))
  }
  xeusr_api("frontend_capabilities")()
}

#' @rdname frontend
#' @export
frontend_has <- function(capability, protocol = NULL) {
  if (!rlang::is_string(capability) || !nzchar(capability)) {
    cli::cli_abort(
      "{.arg capability} must be a single non-empty string, not {.obj_type_friendly {capability}}."
    )
  }
  if (
    !is.null(protocol) &&
      !(rlang::is_scalar_integerish(protocol) && !is.na(protocol))
  ) {
    cli::cli_abort(
      "{.arg protocol} must be a single integer or {.code NULL}, not {.obj_type_friendly {protocol}}."
    )
  }

  for (announced in frontend_capabilities()) {
    if (!capability %in% names(announced)) {
      next
    }
    if (is.null(protocol)) {
      return(TRUE)
    }
    protocols <- unlist(announced[[capability]]$protocols)
    if (is.numeric(protocols) && protocol %in% protocols) {
      return(TRUE)
    }
  }
  FALSE
}

#' @rdname frontend
#' @export
frontend_on_announce <- function(handler) {
  if (!is.function(handler)) {
    cli::cli_abort(
      "{.arg handler} must be a function, not {.obj_type_friendly {handler}}."
    )
  }
  if (!xeusr_has_capability("frontend_capabilities")) {
    return(invisible(function() invisible(NULL)))
  }
  xeusr_api("frontend_on_announce", "frontend_capabilities")(handler)
}
