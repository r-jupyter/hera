# Answer requests about the code being written

While a user writes code, the frontend asks the kernel how to complete
it, and what is at the cursor, to show it: in JupyterLab, with Tab, and
with Shift + Tab or in the Contextual Help panel.

- `on_complete_request()` registers a handler of the first ones.

- `on_inspect_request()` registers a handler of the second ones.

A handler answers with the content of the reply of [Jupyter's
protocol](https://jupyter-client.readthedocs.io/en/stable/messaging.html),
or leaves the request to others with `NULL`:

- **The last one first:** the handler registered last is asked first,
  then those before it. In the end, the kernel answers: with R's own
  completions, and with nothing to show.

- **Quietly:** what a handler prints is dropped, and its warnings and
  messages are muffled. An error or a jump in it, or an answer that
  isn't valid, is written to the kernel's log, and leaves the request to
  the next one.

- **Between cells:** requests are answered when no cell runs. The user
  waits for the answer: it has to be fast, and to change nothing in the
  session.

These functions are for packages that complete all of R's code. To
complete the arguments of the functions of your package, see the
jupyter.completion package.

Outside a kernel, and in kernels without the `complete_request` and
`inspect_request` capabilities (see
[`xeusr_capabilities()`](https://paon.science/hera/reference/xeusr_capabilities.md)),
handlers aren't called.

## Usage

``` r
on_complete_request(handler)

on_inspect_request(handler)
```

## Arguments

- handler:

  For `on_complete_request()`, a function of `code`, a string, and
  `cursor_pos`, the number of characters before the cursor. It returns
  `NULL` or a list with:

  - `matches`: a character vector.

  - `cursor_start`, `cursor_end`: the positions, as `cursor_pos`, of the
    code that a match replaces.

  - `metadata`: optionally, a named list.

  For `on_inspect_request()`, a function of `code`, `cursor_pos` and
  `detail_level`, 0 or 1 for more details. It returns `NULL` or a list
  with:

  - `data`: a MIME bundle, a named list such as
    `list("text/plain" = "Some help")`.

  - `metadata`: optionally, the metadata of the bundle, a named list.

## Value

A function without arguments that stops the handler, invisibly.

## Examples

``` r
stop_handler <- on_complete_request(function(code, cursor_pos) {
  if (code == "hel" && cursor_pos == 3) {
    list(matches = "hello", cursor_start = 0, cursor_end = 3)
  }
})
stop_handler()
```
