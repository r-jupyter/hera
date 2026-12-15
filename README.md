# hera

<!-- badges: start -->
[![Lifecycle: experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
[![R-CMD-check](https://github.com/tadascience/hera/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/tadascience/hera/actions/workflows/R-CMD-check.yaml)
<!-- badges: end -->

hera is the R package for extending [xeus-r](https://github.com/jupyter-xeus/xeus-r),
the Jupyter kernel for R. Packages and notebooks use it to give R objects
rich representations, publish display data, and communicate with the
front end through comms.

The kernel works without hera: hera adds extension points. Loading it has
no side effects, and its functions degrade gracefully outside a kernel, so
packages can depend on it.

hera moved here from xeus-r, where it was the kernel's own R code
([jupyter-xeus/xeus-r#314](https://github.com/jupyter-xeus/xeus-r/issues/314)).

- `mime_bundle()` and `mime_types()`: representations of R objects in
  notebooks. Packages register methods for their classes.
- `display()`, `display_data()` and `clear_output()`: the cell's output.
- `comm_register_target()`, `comm_new()` and the other `comm_` functions:
  comms with the frontend, for example for widgets.
- `cell_options()`: options for the current cell.

## Installation

hera needs xeus-r 0.12.0 or later. Install the development version from
GitHub:

``` r
# install.packages("pak")
pak::pak("tadascience/hera")
```

Kernels before xeus-r 0.12.0 ship their own package named hera, which
they need to run any cell. Do not install this hera into the R library of
such a kernel: it would replace that package and break the kernel. To use
both, install this hera into a separate library, for example with
`pak::pak("tadascience/hera", lib = "~/R/hera")`, and use that library only
with xeus-r 0.12.0 or later.

## Example

``` r
library(hera)

# TRUE in a xeus-r notebook, FALSE elsewhere
is_xeusr()

# Shown in the cell's output, or printed outside a notebook
display(head(mtcars))

# Plots of this cell only are 4 inches wide
cell_options(jupyter.plot_width = 4)
```

A package gives its objects rich representations by registering methods,
with hera in `Suggests`:

``` r
#' @exportS3Method hera::mime_types
mime_types.my_table <- function(x) c("text/plain", "text/html")

#' @exportS3Method hera::mime_bundle
mime_bundle.my_table <- function(x, mimetypes = mime_types(x), ...) {
  list(
    data = list("text/plain" = format(x), "text/html" = my_table_html(x)),
    metadata = list()
  )
}
```

## Compatibility with xeus-r

hera calls the kernel through an API that xeus-r provides to R code. Its
version changes only when the API changes in ways that break hera, and the
kernel lists what it supports, so hera and xeus-r are released
independently. hera uses only the API versions it implements. Outside a
kernel, or in a kernel whose API version hera does not implement, older or
newer, hera's functions fall back, or signal an error that says which to
update.

| hera | Kernel API | First xeus-r release with it |
| --- | --- | --- |
| 0.7.0 | 1 | 0.12.0 |
