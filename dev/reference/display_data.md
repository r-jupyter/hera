# Display data in the notebook

- `display_data()` publishes representations in the cell's output, as a
  Jupyter `display_data` message.

- `clear_output()` clears the cell's output. Outside a xeus-r kernel, it
  does nothing (see the section "Outside a kernel" in
  [`display()`](https://r-jupyter.github.io/hera/dev/reference/display.md)).

## Usage

``` r
display_data(data = NULL, metadata = NULL)

clear_output(wait = FALSE)
```

## Arguments

- data:

  Representations, named by MIME type, for example
  `list("text/plain" = "hello", "text/html" = "<b>hello</b>")`.

- metadata:

  Metadata, named by MIME type.

- wait:

  If `TRUE`, the output is cleared when new output is available, which
  avoids flickering.

## Value

`NULL`, invisibly.

## Examples

``` r
if (is_xeusr()) {
  display_data(list("text/html" = "<b>hello</b>", "text/plain" = "hello"))
  clear_output(wait = TRUE)
}
```
