#' Write to the kernel's log
#'
#' @description
#' `xeusr_log()` writes a message to the xeus-r kernel's log, rather than
#' to the notebook: what a package wants its developers, or whoever runs
#' the Jupyter server, to find when something goes wrong, without showing
#' it to the user. The kernel's log is its standard error, which the
#' terminal of the Jupyter server shows, and the file the `JUPYTER_LOGFILE`
#' environment variable names; in JupyterLite, the browser's console.
#'
#' The message is written if its level is within the kernel's log level:
#' `options(xeusr.log_level = )`, or else the `XEUS_R_LOG_LEVEL`
#' environment variable, or else `"warning"`. `"off"` logs nothing. Above
#' the level, the message isn't even built, so a debug message costs little.
#'
#' In kernels without the `log` capability (see [xeusr_capabilities()]),
#' and outside a kernel, nothing is written.
#'
#' @param ... The message, interpolated as [cli::format_inline()] does, in
#'   `.envir`. cli's styles are removed: the log is plain text.
#' @param level The message's level: `"info"`, `"debug"`, `"warning"` or
#'   `"error"`.
#' @param .envir The environment the message is interpolated in.
#'
#' @returns Whether the message was written, invisibly.
#'
#' @examples
#' xeusr_log("Registered {.val {3}} comm targets.")
#' xeusr_log("Can't reach the server: {.url https://example.com}", level = "warning")
#'
#' @export
xeusr_log <- function(
  ...,
  level = c("info", "debug", "warning", "error"),
  .envir = parent.frame()
) {
  level <- rlang::arg_match(level)
  if (!xeusr_has_capability("log")) {
    return(invisible(FALSE))
  }
  if (!isTRUE(xeusr_api("log_enabled", "log")(level))) {
    return(invisible(FALSE))
  }
  message <- cli::ansi_strip(cli::format_inline(..., .envir = .envir))
  invisible(isTRUE(xeusr_api("log", "log")(level, message)))
}
