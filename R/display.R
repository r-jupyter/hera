#' Display an R object in the notebook
#'
#' `display()` shows an object in the cell's output, with the
#' representations [mime_bundle()] produces for it, as the kernel shows the
#' value of a cell. Outside a xeus-r kernel, it prints the object.
#'
#' With an `id`, `update_display()` can later replace what `display()` showed,
#' where it is, from the same cell or another one.
#'
#' @section Updating an output:
#' An `id` is a string that you choose. `update_display()` updates every output
#' shown with it. It is an error, of class `hera_display_id_unknown`, to
#' update an `id` that nothing was shown with in this R session.
#'
#' `display()` always shows a new output, also when the `id` was already used.
#' JupyterLab then shows the new object in the earlier outputs too.
#'
#' Notebooks don't save ids: run the cells again to update the outputs of a
#' notebook that was closed.
#'
#' This needs xeus-r 1.1.0 or later. It doesn't apply to plots drawn on a
#' graphics device, such as those of [plot()]: see [clear_output()] to redraw
#' them.
#'
#' @section Outside a kernel:
#' `display()`, `update_display()` and `clear_output()` are meant for Jupyter
#' notebooks with the xeus-r kernel. Outside a kernel, the first two fall back
#' to printing the object, and `clear_output()` to doing nothing. They say so once per session in interactive
#' sessions. Set `options(hera.verbosity = "quiet")` to silence the message,
#' or `"verbose"` to show it at every call, as `lifecycle_verbosity` does for
#' deprecations.
#'
#' @param obj An R object to display.
#' @param ... <[`dynamic-dots`][rlang::dyn-dots]> Named metadata
#'   entries for the display message.
#' @param mimetypes MIME types to represent `obj` as. Types it cannot be
#'   represented as are left out.
#' @param id A string that identifies the output, to update it later. `NULL`,
#'   the default of `display()`, for an output that isn't updated.
#'
#' @returns `obj`, invisibly.
#'
#' @seealso [display_data()] to display representations computed elsewhere.
#'
#' @examples
#' display(head(mtcars))
#'
#' # Replaces the first output in a notebook
#' display("Working...", id = "status")
#' update_display("Done.", id = "status")
#'
#' @export
display <- function(obj, ..., mimetypes = mime_types(obj), id = NULL) {
  check_display_id(id, null = TRUE)

  if (!is_xeusr()) {
    inform_outside_kernel("display", "prints the object")
    print(obj)
    return(invisible(obj))
  }

  bundle <- display_bundle(obj, mimetypes, ...)
  publish_display_data(bundle$data, bundle$metadata, id)
  invisible(obj)
}

#' @rdname display
#' @export
update_display <- function(obj, id, ..., mimetypes = mime_types(obj)) {
  check_display_id(id)

  if (!is_xeusr()) {
    inform_outside_kernel("update_display", "prints the object")
    print(obj)
    return(invisible(obj))
  }

  # Before the object is represented, which may be long.
  update <- display_updater(id)

  bundle <- display_bundle(obj, mimetypes, ...)
  update(bundle$data, bundle$metadata)
  invisible(obj)
}

display_bundle <- function(obj, mimetypes, ...) {
  bundle <- mime_bundle(obj, mimetypes = mimetypes)

  metadata <- rlang::list2(...)
  if (length(metadata)) {
    bundle$metadata <- utils::modifyList(as.list(bundle$metadata), metadata)
  }

  bundle
}

#' Display data in the notebook
#'
#' @description
#' * `display_data()` publishes representations in the cell's output, as a
#'   Jupyter `display_data` message.
#' * `update_display_data()` replaces the representations that
#'   `display_data()` published with the same `id` (see the section "Updating
#'   an output" in [display()]).
#' * `clear_output()` clears the cell's output. Outside a xeus-r kernel, it
#'   does nothing (see the section "Outside a kernel" in [display()]).
#'
#' @param data Representations, named by MIME type, for example
#'   `list("text/plain" = "hello", "text/html" = "<b>hello</b>")`.
#' @param metadata Metadata, named by MIME type.
#' @param id A string that identifies the output, to update it later. `NULL`,
#'   the default of `display_data()`, for an output that isn't updated.
#' @param wait If `TRUE`, the output is cleared when new output is
#'   available, which avoids flickering.
#'
#' @returns `NULL`, invisibly.
#'
#' @examples
#' if (is_xeusr()) {
#'   display_data(list("text/html" = "<b>hello</b>", "text/plain" = "hello"))
#'   clear_output(wait = TRUE)
#' }
#'
#' @export
display_data <- function(data = NULL, metadata = NULL, id = NULL) {
  check_display_id(id, null = TRUE)
  publish_display_data(data, metadata, id)
}

#' @rdname display_data
#' @export
update_display_data <- function(data = NULL, metadata = NULL, id) {
  check_display_id(id)
  display_updater(id)(data, metadata)
  invisible(NULL)
}

publish_display_data <- function(data, metadata, id, call = caller_env()) {
  if (is.null(id)) {
    xeusr_api("display_data", "display", call = call)(data, metadata)
  } else {
    show <- xeusr_api("display_data_with_id", "display_id", call = call)
    show(id, data, metadata)
    display_ids$shown <- union(display_ids$shown, id)
  }
  invisible(NULL)
}

# The ids that outputs were shown with in this session. Frontends ignore an
# update with an id they don't know, and don't tell the kernel.
display_ids <- new.env(parent = emptyenv())
display_ids$shown <- character()

# A function that updates the outputs shown with `id`.
display_updater <- function(id, call = caller_env()) {
  update <- xeusr_api("update_display_data", "display_id", call = call)

  if (!id %in% display_ids$shown) {
    cli::cli_abort(
      c(
        "No output was shown with id {.val {id}} in this session.",
        i = "Show one first, with {.code display(id = )}."
      ),
      class = "hera_display_id_unknown",
      call = call
    )
  }

  function(data, metadata) update(id, data, metadata)
}

check_display_id <- function(id, null = FALSE, call = caller_env()) {
  if (null && is.null(id)) {
    return(invisible(NULL))
  }
  if (!rlang::is_string(id) || !nzchar(id)) {
    cli::cli_abort(
      "{.arg id} must be a single, non-empty string, not {.obj_type_friendly {id}}.",
      call = call
    )
  }
  invisible(NULL)
}

#' @rdname display_data
#' @export
clear_output <- function(wait = FALSE) {
  if (!is_xeusr()) {
    inform_outside_kernel("clear_output", "does nothing")
    return(invisible(NULL))
  }

  xeusr_api("clear_output")(isTRUE(wait))
  invisible(NULL)
}
