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
#' kernel shows for them, or what `print()` writes outside a kernel.
#' htmltools tags are also represented as `text/html`, a standalone page
#' shown isolated in the notebook.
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

#' @export
mime_types.shiny.tag.list <- function(x) {
  c("text/plain", "text/html")
}

#' @export
mime_types.shiny.tag <- function(x) {
  c("text/plain", "text/html")
}

#' @rdname mime_types
#' @export
mime_bundle <- function(x, mimetypes = mime_types(x), ...) {
  UseMethod("mime_bundle")
}

#' @export
mime_bundle.default <- function(x, mimetypes = mime_types(x), ...) {
  # htmlwidgets are represented by the jupyter.htmlwidgets package, which
  # registers a method for them. Without it, this explains what is missing.
  if (inherits(x, "htmlwidget")) {
    data <- namedlist()

    if ("text/plain" %in% mimetypes) {
      data[[
        "text/plain"
      ]] <- "HTML widget requires the jupyter.htmlwidgets package."
    }

    return(list(data = data, metadata = namedlist()))
  }

  data <- namedlist()

  if ("text/plain" %in% mimetypes) {
    data[["text/plain"]] <- text_plain(x)
  }

  list(data = data, metadata = namedlist())
}

#' @export
mime_bundle.shiny.tag <- function(x, mimetypes = mime_types(x), ...) {
  mime_bundle_html_tags(x, mimetypes)
}

#' @export
mime_bundle.shiny.tag.list <- function(x, mimetypes = mime_types(x), ...) {
  mime_bundle_html_tags(x, mimetypes)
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

# htmltools tags: text/plain is their HTML source, as print() shows it, and
# text/html a standalone page with their HTML dependencies inlined, shown
# isolated in an iframe.
mime_bundle_html_tags <- function(x, mimetypes) {
  data <- namedlist()
  metadata <- namedlist()

  if ("text/plain" %in% mimetypes) {
    data[["text/plain"]] <- text_plain(x)
  }

  if ("text/html" %in% mimetypes) {
    data[["text/html"]] <- html_page(x)
    metadata[["text/html"]] <- list(isolated = TRUE)
  }

  list(data = data, metadata = metadata)
}

html_page <- function(x) {
  rendered <- htmltools::renderTags(x)
  dependencies <- vapply(
    rendered$dependencies,
    html_dependency_tags,
    character(1)
  )

  paste(
    "<!doctype html>",
    "<html>",
    "<head>",
    '<meta charset="utf-8">',
    paste(dependencies, collapse = "\n"),
    as.character(rendered$head),
    "</head>",
    "<body>",
    as.character(rendered$html),
    "</body>",
    "</html>",
    sep = "\n"
  )
}

# Script and stylesheet tags for an HTML dependency. Files are inlined as
# data URIs, since the notebook cannot reach the R library; dependencies
# served from a URL keep it.
html_dependency_tags <- function(dependency) {
  source <- function(file) {
    if (!is.null(dependency$src$file)) {
      path <- file.path(dependency$src$file, file)
      list(path = path)
    } else if (!is.null(dependency$src$href)) {
      list(url = paste(dependency$src$href, file, sep = "/"))
    } else {
      NULL
    }
  }

  uri <- function(file, mime) {
    src <- source(file)
    if (is.null(src)) {
      return(NULL)
    }
    if (!is.null(src$url)) {
      return(src$url)
    }
    bytes <- readBin(src$path, raw(), file.info(src$path)$size)
    paste0("data:", mime, ";base64,", base64enc::base64encode(bytes))
  }

  # Script and stylesheet entries are file names, or lists with the file
  # name in `src` or `href` and other attributes, such as `type`.
  entry_file <- function(entry, field) {
    if (is.list(entry)) entry[[field]] else entry
  }

  entry_attributes <- function(entry, field) {
    if (!is.list(entry)) {
      return("")
    }
    attributes <- entry[setdiff(names(entry), field)]
    paste0(
      sprintf(' %s="%s"', names(attributes), unlist(attributes)),
      collapse = ""
    )
  }

  scripts <- vapply(
    as.list(dependency$script),
    function(entry) {
      src <- uri(entry_file(entry, "src"), "application/javascript")
      if (is.null(src)) {
        return("")
      }
      sprintf(
        '<script src="%s"%s></script>',
        src,
        entry_attributes(entry, "src")
      )
    },
    character(1)
  )

  stylesheets <- vapply(
    as.list(dependency$stylesheet),
    function(entry) {
      href <- uri(entry_file(entry, "href"), "text/css")
      if (is.null(href)) {
        return("")
      }
      sprintf(
        '<link href="%s" rel="stylesheet"%s />',
        href,
        entry_attributes(entry, "href")
      )
    },
    character(1)
  )

  paste(c(scripts, stylesheets), collapse = "\n")
}
