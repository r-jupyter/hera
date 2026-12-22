#' The request the kernel is handling
#'
#' @description
#' `parent_header()` gives the header of the Jupyter message that the kernel
#' is handling: the `execute_request` of the cell that runs, or, in a handler
#' of a comm (see [comms]), the `comm_msg` or `comm_open` that called it.
#'
#' What R publishes meanwhile, its text, displays and errors, has that
#' message as parent. A frontend can route it from there: output widgets, for
#' example, take the output whose parent has the `msg_id` they are given.
#'
#' It needs a kernel with the `parent_header` capability (see
#' [xeusr_capabilities()]): elsewhere, it is an error.
#'
#' @returns A named list, with at least `msg_id` and `msg_type`. An empty
#'   list before the kernel's first request.
#'
#' @examples
#' if (xeusr_has_capability("parent_header")) {
#'   parent_header()$msg_id
#' }
#'
#' @export
parent_header <- function() {
  xeusr_api("parent_header")()
}
