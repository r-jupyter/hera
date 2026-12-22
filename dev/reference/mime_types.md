# Representations of R objects in notebooks

The xeus-r kernel shows values in a notebook by their representations as
MIME types, such as `text/plain`, `text/html` or `image/png`. The
frontend shows the richest one it supports.

- `mime_types()` lists the types an object can be represented as.

- `mime_bundle()` computes its representations among `mimetypes`, and
  leaves out the others.

The default methods represent objects as `text/plain`: the text the
kernel shows for them, or what
[`print()`](https://rdrr.io/r/base/print.html) writes outside a kernel.
hera represents no class itself: packages do, for their own classes or
those of other packages, as jupyter.htmlwidgets does for htmlwidgets.

## Usage

``` r
mime_types(x)

mime_bundle(x, mimetypes = mime_types(x), ...)
```

## Arguments

- x:

  An object.

- mimetypes:

  MIME types to represent `x` as.

- ...:

  Additional arguments for methods.

## Value

- `mime_types()`: a character vector of MIME types.

- `mime_bundle()`: a list with `data`, the representations named by MIME
  type, and `metadata`.

## Methods for your classes

A package gives its classes rich representations by registering methods
for both generics. It can list hera in `Suggests` rather than `Imports`:
the methods are registered when hera is loaded, which the kernel does.

    #' @exportS3Method hera::mime_types
    mime_types.my_table <- function(x) {
      c("text/plain", "text/html")
    }

    #' @exportS3Method hera::mime_bundle
    mime_bundle.my_table <- function(x, mimetypes = mime_types(x), ...) {
      data <- list()
      if ("text/plain" %in% mimetypes) {
        data[["text/plain"]] <- format(x)
      }
      if ("text/html" %in% mimetypes) {
        data[["text/html"]] <- my_table_html(x)
      }
      list(data = data, metadata = list())
    }

Representations are sent to the frontend as JSON: strings, numbers and
lists. Binary data, such as images, is base64 encoded. Metadata are
keyed by MIME type, for example
`list("text/html" = list(isolated = TRUE))`.

## Examples

``` r
mime_types(letters)
#> [1] "text/plain"
mime_bundle(letters)
#> $data
#> $data$`text/plain`
#> [1] " [1] \"a\" \"b\" \"c\" \"d\" \"e\" \"f\" \"g\" \"h\" \"i\" \"j\" \"k\" \"l\" \"m\" \"n\" \"o\" \"p\" \"q\" \"r\" \"s\"\n[20] \"t\" \"u\" \"v\" \"w\" \"x\" \"y\" \"z\""
#> 
#> 
#> $metadata
#> named list()
#> 
```
