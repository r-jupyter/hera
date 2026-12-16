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
#'   [rlang::abort()] and so from cli, that nothing catches. Not errors
#'   caught by [try()] or [tryCatch()], nor those from [signalCondition()].
#' * **With the stack of the error:** the handler runs before the stack
#'   unwinds, so [sys.function()] and [sys.call()] see the frames that led
#'   to the error.
#' * **Before the error is reported:** what the handler displays, with
#'   [display()], shows above the error in the cell's output.
#' * **It only observes:** R's error handling goes on after the handlers,
#'   whatever they do. An error in a handler is logged by the kernel, and
#'   doesn't stop the others.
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
