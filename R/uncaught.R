#' Observe uncaught errors
#'
#' @description
#' `on_uncaught_error()` calls `handler(condition)` for each error that
#' terminates a cell, as the kernel reports it. A package can show more
#' about the errors it knows, such as a way to fix them, in the cell's
#' output.
#'
#' A package can't add global calling handlers of its own while a cell runs:
#' [globalCallingHandlers()] refuses while handlers are on the stack, as the
#' kernel's are. The kernel's own global error handler calls the handlers
#' registered here instead.
#'
#' * **Errors that terminate a cell:** errors from [stop()], and from
#'   [rlang::abort()] and so from cli, that nothing catches: those the kernel
#'   reports. Not:
#'   - errors caught by [try()] or [tryCatch()];
#'   - errors from [signalCondition()], which returns;
#'   - errors that R sends to a restart, with `options(error = browser)` for
#'     example, or [tryInvokeRestart()];
#'   - an error raised while an earlier one unwinds, from an [on.exit()]
#'     cleanup for example: the handlers see the first one only;
#'   - errors outside a cell, such as in a comm's callback.
#' * **Code R can't parse:** its cell ends with an error of class
#'   `xeusr_parse_error`, without a call, whose message is R's error from
#'   [parse()]. As in R's console, global calling handlers see it too. It
#'   keeps what happened, in these fields:
#'   - `code`: the cell's code.
#'   - `filename`: the cell's source file, as `"cell-3.R"`.
#'   - `line`, `column`: where R's parser reports the error, as integers,
#'     or `NA_integer_` when R's message doesn't say. For an unexpected end
#'     of input, the line after the last one, and column 0; for an
#'     unterminated string, where the string starts.
#'   - `reason`: what R's parser found there, as `"unexpected '*'"`,
#'     `"unexpected INCOMPLETE_STRING"` or `"repeated formal argument 'x'"`.
#'     It is R's text, in the language of the session: to recognise a
#'     mistake, look at `code` rather than at `reason`.
#'   - `incomplete`: `TRUE` when the code is only incomplete, as `f(` or an
#'     unterminated string.
#' * **With the stack of the error:** the handler runs before the stack
#'   unwinds, so [sys.function()] and [sys.call()] see the frames that led
#'   to the error.
#' * **Before the error is reported:** what the handler displays, with
#'   [display()], shows above the error in the cell's output.
#' * **In order:** handlers are called in the order they were registered.
#' * **It only observes:** R's error handling goes on after the handlers,
#'   whatever they do. The restarts established outside a handler aren't
#'   available to it, so it can't recover from the error, and an error or a
#'   jump in it stops there: the kernel logs it, the other handlers run, and
#'   the error is reported.
#'
#' In kernels without the `uncaught_error` capability (see
#' [xeusr_capabilities()]), and outside a kernel, handlers are never called.
#'
#' @param handler A function of the error condition.
#'
#' @returns A function without arguments that stops the handler, invisibly.
#'
#' @examples
#' stop_handler <- on_uncaught_error(function(condition) {
#'   if (inherits(condition, "my_package_error")) {
#'     display("How to fix it")
#'   }
#' })
#' stop_handler()
#'
#' # Explain a syntax error.
#' stop_handler <- on_uncaught_error(function(condition) {
#'   if (
#'     inherits(condition, "xeusr_parse_error") &&
#'       grepl("|>", condition$code, fixed = TRUE)
#'   ) {
#'     display("The native pipe needs a function call on its right.")
#'   }
#' })
#' stop_handler()
#'
#' @export
on_uncaught_error <- function(handler) {
  if (!is.function(handler)) {
    cli::cli_abort(
      "{.arg handler} must be a function, not {.obj_type_friendly {handler}}."
    )
  }
  if (!xeusr_has_capability("uncaught_error")) {
    return(invisible(function() invisible(NULL)))
  }
  xeusr_api("on_uncaught_error", "uncaught_error")(handler)
}
