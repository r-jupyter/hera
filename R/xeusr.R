#' Is R running in a xeus-r kernel?
#'
#' Tests whether the current R session runs in a xeus-r Jupyter kernel that
#' provides the API hera uses, from xeus-r 0.12.0. hera's functions forward
#' to the kernel when it does, and fall back otherwise.
#'
#' @return `TRUE` in a xeus-r kernel, `FALSE` otherwise.
#'
#' @seealso [xeusr_capabilities()] for what the kernel provides.
#'
#' @examples
#' is_xeusr()
#'
#' @export
is_xeusr <- function() {
  xeusr_state() == "api"
}

#' Capabilities of the xeus-r kernel
#'
#' @description
#' hera calls the xeus-r kernel through capabilities, each a function of the
#' kernel with a fixed contract. The kernel lists the capabilities it
#' provides, and each of hera's functions checks the one it needs when it is
#' called: a kernel without it makes that function fall back, or signal an
#' error that says which xeus-r release provides it. hera and xeus-r can
#' therefore be updated independently.
#'
#' A capability never changes once released: a new contract is a new
#' capability, and the kernel keeps the old one for older versions of hera.
#'
#' * `xeusr_capabilities()` lists the capabilities hera knows, and those the
#'   kernel provides.
#' * `xeusr_has_capability()` tests whether the kernel provides one, for
#'   code that adapts to the kernel. It is `FALSE` outside a kernel.
#'
#' @param capability The name of a capability, such as `"comm"`.
#'
#' @returns `xeusr_capabilities()`: a data frame with a row for each
#'   capability that hera knows or that the kernel provides:
#'   * `capability`: its name.
#'   * `description`: what it provides.
#'   * `functions`: hera's functions that use it, `NA` for a capability that
#'     this version of hera does not know.
#'   * `xeusr`: the first xeus-r release that provides it, `NA` for a
#'     capability that this version of hera does not know.
#'   * `available`: whether the current kernel provides it, `FALSE`
#'     outside a kernel.
#'
#'   `xeusr_has_capability()`: `TRUE` or `FALSE`.
#'
#' @examples
#' xeusr_capabilities()
#'
#' if (xeusr_has_capability("comm")) {
#'   comm_info()
#' }
#'
#' @export
xeusr_capabilities <- function() {
  known <- xeusr_capability_table
  provided <- xeusr_kernel_capabilities()

  unknown <- setdiff(provided, known$capability)
  if (length(unknown)) {
    known <- rbind(
      known,
      data.frame(
        capability = unknown,
        description = NA_character_,
        functions = NA_character_,
        xeusr = NA_character_
      )
    )
  }

  known$available <- known$capability %in% provided
  known
}

#' @rdname xeusr_capabilities
#' @export
xeusr_has_capability <- function(capability) {
  if (!rlang::is_string(capability) || !nzchar(capability)) {
    cli::cli_abort(
      "{.arg capability} must be a single string, not {.obj_type_friendly {capability}}."
    )
  }

  capability %in% xeusr_kernel_capabilities()
}

# The kernel's API ------------------------------------------------------------
#
# hera calls the xeus-r kernel only through R functions that the kernel
# attaches to the search path as tools:xeus-r, named .xr.api.<name>(), as
# rstudioapi calls RStudio's .rs.api.* functions in tools:rstudio. The
# kernel's native routines are private to it.
#
# .xr.api.info() describes the kernel: a named list with its xeus-r version,
# `xeusr`, and the capabilities it provides, `capabilities`. Its elements
# are only ever added, so hera reads those it knows. A capability
# is the contract of one function, which never changes once released: a new
# contract is a new capability, so that hera adapts to what the kernel
# provides instead of comparing version numbers. A function checks the
# capability it needs when it is called, never when hera is loaded.

xeusr_api_env_name <- "tools:xeus-r"

# The capabilities hera knows: what each provides, the hera functions that
# use it, and the first xeus-r release that provides it.
xeusr_capability_table <- data.frame(
  capability = c(
    "display",
    "clear_output",
    "text_plain",
    "comm",
    "cell_options"
  ),
  description = c(
    "Publish display data in the cell's output.",
    "Clear the cell's output.",
    "The text the kernel shows for a value.",
    "Comms with the frontend, through the kernel's comm manager.",
    "Options for the current cell."
  ),
  functions = c(
    "display(), display_data()",
    "clear_output()",
    "mime_bundle()",
    "comm_*(), CommManager",
    "cell_options()"
  ),
  xeusr = "0.12.0"
)

# The first xeus-r release with the kernel API.
xeusr_api_since <- "0.12.0"

# The kernel's API function `name`, or NULL.
xeusr_api_fn <- function(name) {
  if (!xeusr_api_env_name %in% search()) {
    return(NULL)
  }

  fn <- get0(
    paste0(".xr.api.", name),
    envir = as.environment(xeusr_api_env_name),
    inherits = FALSE
  )

  if (is.function(fn)) fn else NULL
}

# Whether R is embedded in a xeus-r kernel, from the kernel's native
# routines. Kernels before the API (xeus-r 0.11 and earlier) have them too.
xeusr_embedded <- function() {
  embedding <- getLoadedDLLs()[["(embedding)"]]
  !is.null(embedding) &&
    "xeusr_kernel_info_request" %in%
      names(getDLLRegisteredRoutines(embedding)$.Call)
}

# "api" in a kernel with the API, "old" in a xeus-r kernel without it, and
# "none" outside a kernel.
xeusr_state <- function() {
  if (!is.null(xeusr_api_fn("info"))) {
    "api"
  } else if (xeusr_embedded()) {
    "old"
  } else {
    "none"
  }
}

# The kernel's description, from .xr.api.info(), or NULL outside a kernel.
xeusr_kernel_info <- function() {
  info <- xeusr_api_fn("info")
  if (is.null(info)) NULL else info()
}

# The capabilities the kernel provides, character(0) outside a kernel.
xeusr_kernel_capabilities <- function() {
  capabilities <- xeusr_kernel_info()$capabilities
  if (is.character(capabilities)) capabilities else character()
}

# The kernel's xeus-r version, or NULL when it is unknown.
xeusr_kernel_version <- function() {
  version <- xeusr_kernel_info()$xeusr
  if (rlang::is_string(version) && nzchar(version)) version else NULL
}


# The kernel's API function `name`, for a capability of the kernel. Signals
# an error, naming the caller, outside a kernel, in a kernel without the
# API, or when the kernel does not provide the capability.
xeusr_api <- function(name, capability = name, call = caller_env()) {
  state <- xeusr_state()

  if (state == "none") {
    cli::cli_abort(
      "Must be called in a xeus-r kernel.",
      class = "hera_xeusr_unavailable",
      call = call
    )
  }

  if (state == "old") {
    cli::cli_abort(
      c(
        "This xeus-r kernel is too old for hera.",
        i = "Update xeus-r to {xeusr_api_since} or later."
      ),
      class = "hera_xeusr_unsupported",
      call = call
    )
  }

  fn <- xeusr_api_fn(name)

  if (!xeusr_has_capability(capability) || is.null(fn)) {
    since <- xeusr_capability_table$xeusr[
      xeusr_capability_table$capability == capability
    ]
    update <- if (length(since)) {
      "Update xeus-r to {since} or later."
    } else {
      "Update xeus-r."
    }

    kernel_version <- xeusr_kernel_version()
    kernel <- if (is.null(kernel_version)) {
      "This xeus-r kernel"
    } else {
      "This xeus-r kernel ({kernel_version})"
    }

    cli::cli_abort(
      c(
        paste(kernel, "does not provide {.val {capability}}."),
        i = update
      ),
      class = "hera_xeusr_unsupported",
      call = call
    )
  }

  fn
}

# Outside a kernel ------------------------------------------------------------
#
# Functions with a fallback outside a kernel, such as display(), say that
# they are meant for a Jupyter notebook. As lifecycle does for deprecations,
# the message is shown once per session, and only in interactive sessions,
# so that scripts, documents and tests that share code with notebooks stay
# quiet. The hera.verbosity option controls it, as lifecycle_verbosity does:
# "default", "quiet" (never) or "verbose" (at every call).

inform_outside_kernel <- function(fn, fallback) {
  verbosity <- getOption("hera.verbosity", "default")
  verbosity <- rlang::arg_match0(
    verbosity,
    c("default", "quiet", "verbose"),
    arg_nm = "hera.verbosity"
  )

  if (verbosity == "quiet") {
    return(invisible(FALSE))
  }
  if (verbosity == "default" && !rlang::is_interactive()) {
    return(invisible(FALSE))
  }

  cli::cli_inform(
    c(
      "{.fn {fn}} is meant for a Jupyter notebook with the xeus-r kernel.",
      i = "Outside a kernel, it {fallback}.",
      i = "Set {.code options(hera.verbosity = \"quiet\")} to silence this message."
    ),
    class = "hera_outside_kernel",
    .frequency = if (verbosity == "default") "once" else "always",
    .frequency_id = paste0("hera_outside_kernel_", fn)
  )
  invisible(TRUE)
}
