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
#' `with_parent_header()` runs code whose output belongs to another request,
#' whose header `parent_header()` gave earlier. No cell sent the message that
#' calls a comm's handler, so JupyterLab doesn't show in the notebook what
#' the handler prints, displays or raises: with the header of a cell that
#' ran, it shows in that cell's output.
#'
#' They need a kernel with the `parent_header` capability (see
#' [xeusr_capabilities()]): elsewhere, it is an error.
#'
#' @param header A header, from `parent_header()`.
#' @param code Code to run.
#'
#' @returns `parent_header()`: a named list, with at least `msg_id` and
#'   `msg_type`. An empty list before the kernel's first request.
#'
#'   `with_parent_header()`: the value of `code`.
#'
#' @examples
#' if (xeusr_has_capability("parent_header")) {
#'   cell <- parent_header()
#'   comm_register_target("hello", function(comm, message) {
#'     # In the output of this cell
#'     with_parent_header(cell, cat("Hello from the frontend"))
#'   })
#' }
#'
#' @export
parent_header <- function() {
  xeusr_api("parent_header")()
}

#' @rdname parent_header
#' @export
with_parent_header <- function(header, code) {
  xeusr_api("with_parent_header", "parent_header")(header, code)
}
