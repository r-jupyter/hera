#' Display an R object in the notebook
#'
#' `display()` shows an object in the cell's output, with the
#' representations [mime_bundle()] produces for it, as the kernel shows the
#' value of a cell. Outside a xeus-r kernel, it prints the object.
#'
#' @param obj An R object to display.
#' @param ... Named metadata entries for the display message.
#' @param mimetypes MIME types to represent `obj` as. Types it cannot be
#'   represented as are left out.
#'
#' @returns `obj`, invisibly.
#'
#' @seealso [display_data()] to display representations computed elsewhere.
#'
#' @examples
#' display(head(mtcars))
#'
#' @export
display <- function(obj, ..., mimetypes = mime_types(obj)) {
  if (!is_xeusr()) {
    print(obj)
    return(invisible(obj))
  }

  bundle <- mime_bundle(obj, mimetypes = mimetypes)

  metadata <- list(...)
  if (length(metadata)) {
    bundle$metadata <- utils::modifyList(as.list(bundle$metadata), metadata)
  }

  display_data(bundle$data, bundle$metadata)
  invisible(obj)
}

#' Display data in the notebook
#'
#' @description
#' * `display_data()` publishes representations in the cell's output, as a
#'   Jupyter `display_data` message.
#' * `clear_output()` clears the cell's output. Outside a xeus-r kernel, it
#'   does nothing.
#'
#' @param data Representations, named by MIME type, for example
#'   `list("text/plain" = "hello", "text/html" = "<b>hello</b>")`.
#' @param metadata Metadata, named by MIME type.
#' @param wait If `TRUE`, the output is cleared when new output is
#'   available, which avoids flickering.
#'
#' @returns `NULL`, invisibly.
#'
#' @examples
#' if (is_xeusr()) {
#'   display_data(list("text/html" = "<b>hello</b>", "text/plain" = "hello"))
#'   clear_output(wait = TRUE)
#' }
#'
#' @export
display_data <- function(data = NULL, metadata = NULL) {
  xeusr_api("display_data", "display")(data, metadata)
  invisible(NULL)
}

#' @rdname display_data
#' @export
clear_output <- function(wait = FALSE) {
  if (!is_xeusr()) {
    return(invisible(NULL))
  }

  xeusr_api("clear_output")(isTRUE(wait))
  invisible(NULL)
}
