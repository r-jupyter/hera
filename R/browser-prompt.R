#' Know when R stops at a browser prompt
#'
#' @description
#' `on_browser_prompt()` calls `handler(frames)` each time R stops at the
#' prompt of [browser()], before the frontend asks the user what to do. A
#' package can show where R is, and what the variables are, while R waits.
#'
#' * **Each time R stops:** in [browser()], in a function under [debug()], in
#'   the frame selected in [recover()], and then after each step and each
#'   expression the user types there.
#' * **When R goes on,** the handler is called with `NULL`: as soon as the user
#'   answers `c`, `cont` or `Q`. After the last step of a function, and after
#'   an error, it can be later, but not after the end of the cell's top-level
#'   expression.
#' * **What it sends arrives:** comm messages (see [comms]) and what it
#'   displays reach the frontend while R waits. Messages of the frontend don't
#'   reach R until the cell has run.
#' * **It only observes:** R stops, and goes on, whatever the handler does. An
#'   error or a jump in it stops there: the kernel logs it, and the other
#'   handlers run. It can't ask for input, with [readline()] or `browser()`.
#' * **In order:** handlers are called in the order they were registered.
#'
#' Where the frontend doesn't answer questions, as when a notebook runs with
#' nbconvert, `browser()` doesn't stop, and handlers aren't called. Neither are
#' they outside a kernel, and in kernels without the `browser_prompt`
#' capability (see [xeusr_capabilities()]).
#'
#' @param handler A function of `frames`: the calls that led to where R
#'   stopped, innermost first, each a named list with at least:
#'   * `call`: the call.
#'   * `env`: the environment where it evaluates, with its variables. To
#'     look at them without evaluating promises, such as arguments that weren't
#'     used yet, see [rlang::env_binding_are_lazy()][rlang::env_binding_are_active].
#'
#'   The list is empty when `browser()` is called at top level, and `frames` is
#'   `NULL` when R goes on. Don't keep the frames after that: their variables
#'   would stay in memory.
#'
#' @returns A function without arguments that stops the handler, invisibly.
#'
#' @examples
#' stop_handler <- on_browser_prompt(function(frames) {
#'   if (length(frames)) {
#'     env <- frames[[1]]$env
#'     message("Variables: ", toString(ls(env)))
#'   }
#' })
#' stop_handler()
#'
#' @export
on_browser_prompt <- function(handler) {
  if (!is.function(handler)) {
    cli::cli_abort(
      "{.arg handler} must be a function, not {.obj_type_friendly {handler}}."
    )
  }
  if (!xeusr_has_capability("browser_prompt")) {
    return(invisible(function() invisible(NULL)))
  }
  xeusr_api("on_browser_prompt", "browser_prompt")(handler)
}
