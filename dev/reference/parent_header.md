# The request the kernel is handling

`parent_header()` gives the header of the Jupyter message that the
kernel is handling: the `execute_request` of the cell that runs, or, in
a handler of a comm (see
[comms](https://r-jupyter.github.io/hera/dev/reference/comms.md)), the
`comm_msg` or `comm_open` that called it.

What R publishes meanwhile, its text, displays and errors, has that
message as parent. A frontend can route it from there: output widgets,
for example, take the output whose parent has the `msg_id` they are
given.

`with_parent_header()` runs code whose output belongs to another
request, whose header `parent_header()` gave earlier. No cell sent the
message that calls a comm's handler, so JupyterLab doesn't show in the
notebook what the handler prints, displays or raises: with the header of
a cell that ran, it shows in that cell's output.

They need a kernel with the `parent_header` capability (see
[`xeusr_capabilities()`](https://r-jupyter.github.io/hera/dev/reference/xeusr_capabilities.md)):
elsewhere, it is an error.

## Usage

``` r
parent_header()

with_parent_header(header, code)
```

## Arguments

- header:

  A header, from `parent_header()`.

- code:

  Code to run.

## Value

`parent_header()`: a named list, with at least `msg_id` and `msg_type`.
An empty list before the kernel's first request.

`with_parent_header()`: the value of `code`.

## Examples

``` r
if (xeusr_has_capability("parent_header")) {
  cell <- parent_header()
  comm_register_target("hello", function(comm, message) {
    # In the output of this cell
    with_parent_header(cell, cat("Hello from the frontend"))
  })
}
```
