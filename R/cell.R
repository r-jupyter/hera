#' Set options for the current notebook cell
#'
#' `cell_options()` sets options, as [options()] does, until the current
#' notebook cell ends: the kernel then restores their previous values. It is
#' an error outside a notebook cell.
#'
#' @param ... Options to set, as `name = value`.
#'
#' @returns The previous values of the options, invisibly.
#'
#' @examples
#' if (is_xeusr()) {
#'   # Plots of this cell only are 4 inches wide
#'   cell_options(jupyter.plot_width = 4)
#' }
#'
#' @export
cell_options <- function(...) {
  invisible(xeusr_api("cell_options")(...))
}
