#' Representations of R objects in notebooks
#'
#' @description
#' The xeus-r kernel shows values in a notebook by their representations as
#' MIME types, such as `text/plain`, `text/html` or `image/png`. The
#' frontend shows the richest one it supports.
#'
#' * `mime_types()` lists the types an object can be represented as.
#' * `mime_bundle()` computes its representations among `mimetypes`, and
#'   leaves out the others.
#'
#' The default methods represent objects as `text/plain`: the text the
#' kernel shows for them, or what `print()` writes outside a kernel. hera
#' represents no class itself: packages do, for their own classes or those
#' of other packages, as jupyter.htmlwidgets does for htmlwidgets.
#'
#' @section Methods for your classes:
#' A package gives its classes rich representations by registering methods
#' for both generics. It can list hera in `Suggests` rather than `Imports`:
#' the methods are registered when hera is loaded, which the kernel does.
#'
#' ```r
#' #' @exportS3Method hera::mime_types
#' mime_types.my_table <- function(x) {
#'   c("text/plain", "text/html")
#' }
#'
#' #' @exportS3Method hera::mime_bundle
#' mime_bundle.my_table <- function(x, mimetypes = mime_types(x), ...) {
#'   data <- list()
#'   if ("text/plain" %in% mimetypes) {
#'     data[["text/plain"]] <- format(x)
#'   }
#'   if ("text/html" %in% mimetypes) {
#'     data[["text/html"]] <- my_table_html(x)
#'   }
#'   list(data = data, metadata = list())
#' }
#' ```
#'
#' Representations are sent to the frontend as JSON: strings, numbers and
#' lists. Binary data, such as images, is base64 encoded. Metadata are
#' keyed by MIME type, for example `list("text/html" = list(isolated = TRUE))`.
#'
#' @param x An object.
#' @param mimetypes MIME types to represent `x` as.
#' @param ... Additional arguments for methods.
#'
#' @returns
#' * `mime_types()`: a character vector of MIME types.
#' * `mime_bundle()`: a list with `data`, the representations named by MIME
#'   type, and `metadata`.
#'
#' @examples
#' mime_types(letters)
#' mime_bundle(letters)
#'
#' @export
mime_types <- function(x) {
  UseMethod("mime_types")
}

#' @export
mime_types.default <- function(x) {
  "text/plain"
}

#' @rdname mime_types
#' @export
mime_bundle <- function(x, mimetypes = mime_types(x), ...) {
  UseMethod("mime_bundle")
}

#' @export
mime_bundle.default <- function(x, mimetypes = mime_types(x), ...) {
  # The text is the kernel's. It says what is missing for values that a
  # package represents, such as htmlwidgets without jupyter.htmlwidgets.
  data <- namedlist()

  if ("text/plain" %in% mimetypes) {
    data[["text/plain"]] <- text_plain(x)
  }

  list(data = data, metadata = namedlist())
}

# The text a value is shown as: the kernel's, so that values print as in the
# rest of the notebook, or what print() writes outside a kernel.
text_plain <- function(x) {
  if (xeusr_has_capability("text_plain")) {
    return(xeusr_api("text_plain")(x))
  }

  paste(utils::capture.output(print(x)), collapse = "\n")
}

namedlist <- function() {
  `names<-`(list(), character())
}
