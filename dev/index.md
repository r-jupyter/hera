# hera

hera is the R package for extending
[xeus-r](https://github.com/jupyter-xeus/xeus-r), the Jupyter kernel for
R. Packages and notebooks use it to give R objects rich representations,
publish display data, and communicate with the front end through comms.

The kernel works without hera: hera adds extension points. Loading it
has no side effects, and its functions degrade gracefully outside a
kernel, so packages can depend on it.

hera moved here from xeus-r, where it was the kernel’s own R code
([jupyter-xeus/xeus-r#314](https://github.com/jupyter-xeus/xeus-r/issues/314)).

- [`mime_bundle()`](https://paon.science/hera/dev/reference/mime_types.md)
  and
  [`mime_types()`](https://paon.science/hera/dev/reference/mime_types.md):
  representations of R objects in notebooks. Packages register methods
  for their classes.
- [`display()`](https://paon.science/hera/dev/reference/display.md),
  [`display_data()`](https://paon.science/hera/dev/reference/display_data.md)
  and
  [`clear_output()`](https://paon.science/hera/dev/reference/display_data.md):
  the cell’s output, which
  [`update_display()`](https://paon.science/hera/dev/reference/display.md)
  updates.
- [`comm_register_target()`](https://paon.science/hera/dev/reference/comms.md),
  [`comm_new()`](https://paon.science/hera/dev/reference/comms.md) and
  the other `comm_` functions: comms with the frontend, for example for
  widgets.
- [`cell_options()`](https://paon.science/hera/dev/reference/cell_options.md):
  options for the current cell.
- [`local_mock_kernel()`](https://paon.science/hera/dev/reference/local_mock_kernel.md):
  a mock kernel, to test notebook code.

## Installation

hera needs xeus-r 1.0.0 or later. Install it from GitHub:

``` r

# install.packages("pak")
pak::pak("r-jupyter/hera")
```

Kernels before xeus-r 1.0.0 ship their own package named hera, which
they need to run any cell. Do not install this hera into the R library
of such a kernel: it would replace that package and break the kernel. To
use both, install this hera into a separate library, for example with
`pak::pak("r-jupyter/hera", lib = "~/R/hera")`, and use that library
only with xeus-r 1.0.0 or later. If this hera does replace an older
kernel’s, the kernel keeps running and each cell is an error, of name
`hera_xeusr_too_old`, that says how to recover: update xeus-r, or
reinstall the version you use.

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

The article [A peacock in your
notebook](https://paon.science/hera/articles/representations.html)
([`vignette("representations", package = "hera")`](https://paon.science/hera/dev/articles/representations.md))
walks through an example, from plain text to a picture that fans out.

More articles on the site:
[Comms](https://paon.science/hera/articles/comms.html), to talk with the
frontend;
[Frontends](https://paon.science/hera/articles/frontends.html), to tell
what the notebook supports; and [The kernel’s
API](https://paon.science/hera/articles/kernel-api.html), each
capability of xeus-r that hera uses.

## Testing

[`local_mock_kernel()`](https://paon.science/hera/dev/reference/local_mock_kernel.md)
makes hera’s functions behave as in a xeus-r kernel for the rest of a
test, so packages built on hera can test their notebook code with
testthat. It records what R publishes, and the test plays the frontend
of comms:

``` r

test_that("the echo target sends back what it receives", {
  kernel <- local_mock_kernel()
  comm_register_target("echo", function(comm, message) {
    comm$on_message(function(message) comm$send(message$content$data))
  })

  comm <- kernel$frontend_open("echo")
  kernel$frontend_send(comm, list(hello = "world"))

  expect_equal(kernel$sent(comm)[[1]]$data, list(hello = "world"))
})
```

Data goes through JSON as in xeus-r, so `kernel$outputs()` and
`kernel$sent()` are what a frontend receives. With fewer `capabilities`,
the mock simulates an older or partial kernel, to test fallbacks.

The mock exists for the duration of a test, so it does not see what a
package does when it loads, such as registering comm targets in
`.onLoad()`. Register them in a function that runs when they are needed,
for example when a widget is first shown, and call it in the test.

## Compatibility with xeus-r

hera calls the kernel through capabilities that xeus-r provides to R
code, each a function with a fixed contract. The kernel lists the
capabilities it provides, and each of hera’s functions checks the one it
needs when it is called. A kernel without it makes that function fall
back, or signal an error that says which xeus-r release provides it.
hera and xeus-r are therefore updated independently.

A capability never changes once released: a new contract is a new
capability, and the kernel keeps the old one for older versions of hera.

[`xeusr_capabilities()`](https://paon.science/hera/dev/reference/xeusr_capabilities.md)
lists the capabilities hera knows, the functions that use them, the
first xeus-r release with each, and whether the current kernel provides
them.
[`xeusr_has_capability()`](https://paon.science/hera/dev/reference/xeusr_capabilities.md)
tests one, for code that adapts to the kernel:

``` r

if (xeusr_has_capability("comm")) {
  comm_register_target("my_target", function(comm, message) {})
}
```

| Capability | hera functions | First xeus-r release |
|----|----|----|
| `display` | [`display()`](https://paon.science/hera/dev/reference/display.md), [`display_data()`](https://paon.science/hera/dev/reference/display_data.md) | 1.0.0 |
| `clear_output` | [`clear_output()`](https://paon.science/hera/dev/reference/display_data.md) | 1.0.0 |
| `text_plain` | [`mime_bundle()`](https://paon.science/hera/dev/reference/mime_types.md) | 1.0.0 |
| `comm` | `comm_*()`, `CommManager` | 1.0.0 |
| `cell_options` | [`cell_options()`](https://paon.science/hera/dev/reference/cell_options.md) | 1.0.0 |
| `frontend_capabilities` | [`frontend_capabilities()`](https://paon.science/hera/dev/reference/frontend.md), [`frontend_has()`](https://paon.science/hera/dev/reference/frontend.md), [`frontend_on_announce()`](https://paon.science/hera/dev/reference/frontend.md) | 1.0.0 |
| `uncaught_error` | [`on_uncaught_error()`](https://paon.science/hera/dev/reference/on_uncaught_error.md) | 1.0.0 |
| `error_data` | [`error_data()`](https://paon.science/hera/dev/reference/error_data.md) | 1.0.0 |
| `log` | [`xeusr_log()`](https://paon.science/hera/dev/reference/xeusr_log.md) | 1.0.0 |
| `parent_header` | [`parent_header()`](https://paon.science/hera/dev/reference/parent_header.md), [`with_parent_header()`](https://paon.science/hera/dev/reference/parent_header.md) | 1.0.0 |
| `display_id` | `display(id =)`, [`update_display()`](https://paon.science/hera/dev/reference/display.md), `display_data(id =)`, [`update_display_data()`](https://paon.science/hera/dev/reference/display_data.md) | 1.1.0 |
