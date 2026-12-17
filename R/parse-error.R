#' Observe parse errors
#'
#' @description
#' `on_cell_parse_error()` calls `handler(condition, code)` for each cell
#' whose code R can't parse, as the kernel reports it. A package can explain
#' a syntax error, such as a missing comma or a pipe placeholder, in the
#' cell's output.
#'
#' Code R can't parse never runs, so its errors never reach the handlers of
#' [on_uncaught_error()].
#'
#' * **Every cell R can't parse,** whether its code is wrong (`1 +* 2`) or
#'   incomplete (`f(`).
#' * **With the error and the code:** `condition` is R's error from
#'   [parse()], whose message gives the line and column, and `code` is the
#'   cell's code.
#' * **Before the error is reported:** what the handler displays, with
#'   [display()], shows above the error in the cell's output.
#' * **In order:** handlers are called in the order they were registered.
#' * **It only observes:** the cell doesn't run, whatever the handlers do.
#'   The restarts established outside a handler aren't available to it, and
#'   an error or a jump in it stops there: the kernel logs it, and the other
#'   handlers run.
#'
#' In kernels without the `cell_parse_error` capability (see
#' [xeusr_capabilities()]), and outside a kernel, handlers are never called.
#'
#' @param handler A function of the error condition and the cell's code.
#'
#' @returns A function without arguments that stops the handler, invisibly.
#'
#' @examples
#' stop_handler <- on_cell_parse_error(function(condition, code) {
#'   if (grepl("|>", code, fixed = TRUE)) {
#'     display("The native pipe needs a function call on its right.")
#'   }
#' })
#' stop_handler()
#'
#' @export
on_cell_parse_error <- function(handler) {
  if (!is.function(handler)) {
    cli::cli_abort(
      "{.arg handler} must be a function, not {.obj_type_friendly {handler}}."
    )
  }
  if (!xeusr_has_capability("cell_parse_error")) {
    return(invisible(function() invisible(NULL)))
  }
  xeusr_api("on_cell_parse_error", "cell_parse_error")(handler)
}
