# The structure of an error

`error_data()` gives the structure of a condition, as the xeus-r kernel
publishes that of uncaught errors for frontend extensions such as
[jupyterlab-r-errors](https://github.com/r-jupyter/jupyterlab-r-errors):
its chain of causes, cli's markup as spans, and the frames of the calls
that led to it. A package builds on it without a copy of the kernel's
code, to show an error again, or another way.

- **For any condition,** the frames are those of the trace it carries,
  such as rlang's, if any.

- **From a handler of
  [`on_uncaught_error()`](https://r-jupyter.github.io/hera/dev/reference/on_uncaught_error.md),**
  for its condition, the frames are those of the calls that led to the
  error, with where each is in the notebook, and the text is its
  author's, with cli's markup: the kernel captures them then, while the
  stack is in place.

The structure is version 1 of the format of jupyterlab-r-errors,
described in its
[design](https://github.com/r-jupyter/jupyterlab-r-errors/blob/main/docs/design.md).
A version can gain fields, never change those it has.

`error_data()` needs a kernel with the `error_data` capability (see
[`xeusr_capabilities()`](https://r-jupyter.github.io/hera/dev/reference/xeusr_capabilities.md)):
elsewhere, it is an error.

## Usage

``` r
error_data(cnd)
```

## Arguments

- cnd:

  A condition.

## Value

A named list: `version`, `ename` and `evalue`, the error's name and
message, `conditions`, the error and its causes, from the error raised
last, and `frames`, with `frames_omitted`, the number of frames left out
of a long trace.

## Examples

``` r
if (xeusr_has_capability("error_data")) {
  # Keep the last uncaught error, with the calls that led to it.
  last <- NULL
  stop_handler <- on_uncaught_error(function(condition) {
    last <<- error_data(condition)
  })
}
```
