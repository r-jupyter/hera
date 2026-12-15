#' Is R running in a xeus-r kernel?
#'
#' Tests whether the current R session runs in a xeus-r Jupyter kernel that
#' provides the API hera uses. hera's functions forward to the kernel when
#' it does, and fall back otherwise.
#'
#' @return `TRUE` in a xeus-r kernel, `FALSE` otherwise.
#'
#' @examples
#' is_xeusr()
#'
#' @export
is_xeusr <- function() {
  !is.null(xeusr_api_info())
}

# The kernel's API ------------------------------------------------------------
#
# hera calls the xeus-r kernel only through R functions that the kernel
# attaches to the search path as tools:xeus-r, named .xr.api.<name>(), as
# rstudioapi calls RStudio's .rs.api.* functions in tools:rstudio. The
# kernel's native routines are private to it.
#
# .xr.api.version() returns the API version, bumped only by breaking
# changes, and the capabilities the kernel provides. A function checks the
# capability it needs when it is called, never when hera is loaded.

xeusr_api_env_name <- "tools:xeus-r"

# The API versions hera implements. A new version is a breaking change, so
# a kernel with a version hera does not implement is not used, whether it
# is older or newer.
xeusr_api_versions <- 1L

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

# Whether hera implements the kernel's API `version`.
xeusr_api_supported <- function(version) {
  is.numeric(version) &&
    length(version) == 1L &&
    !is.na(version) &&
    version %in% xeusr_api_versions
}

# The kernel's API version and capabilities, as a list with `version` and
# `capabilities`, or NULL outside a kernel or with an API version hera does
# not implement.
xeusr_api_info <- function() {
  version <- xeusr_api_fn("version")
  if (is.null(version)) {
    return(NULL)
  }

  info <- version()
  if (!xeusr_api_supported(info$version)) {
    return(NULL)
  }

  info$capabilities <- as.character(info$capabilities)
  info
}

# Whether the kernel provides `capability`.
xeusr_has <- function(capability) {
  info <- xeusr_api_info()
  !is.null(info) && capability %in% info$capabilities
}

# The kernel's API function `name`, for a capability of the kernel. Signals
# an error, naming the caller, outside a kernel or when the kernel does not
# provide the capability.
xeusr_api <- function(name, capability = name, call = caller_env()) {
  info <- xeusr_api_info()

  if (is.null(info)) {
    version <- xeusr_api_fn("version")

    if (is.null(version)) {
      cli::cli_abort(
        "Must be called in a xeus-r kernel.",
        class = "hera_xeusr_unavailable",
        call = call
      )
    }

    kernel_version <- version()$version
    newer <- is.numeric(kernel_version) &&
      length(kernel_version) == 1L &&
      !is.na(kernel_version) &&
      kernel_version > max(xeusr_api_versions)

    message <- if (newer) {
      c(
        "This xeus-r kernel is newer than hera supports.",
        i = "Update hera."
      )
    } else {
      c(
        "This xeus-r kernel is older than hera supports.",
        i = "Update xeus-r."
      )
    }

    cli::cli_abort(message, class = "hera_xeusr_unsupported", call = call)
  }

  fn <- xeusr_api_fn(name)

  if (!capability %in% info$capabilities || is.null(fn)) {
    cli::cli_abort(
      c(
        "This xeus-r kernel does not support {.val {capability}}.",
        i = "Update xeus-r."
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
