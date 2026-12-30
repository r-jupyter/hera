# Display data in the notebook

- `display_data()` publishes representations in the cell's output, as a
  Jupyter `display_data` message.

- `update_display_data()` replaces the representations that
  `display_data()` published with the same `id` (see the section
  "Updating an output" in
  [`display()`](https://paon.science/hera/dev/reference/display.md)).

- `clear_output()` clears the cell's output. Outside a xeus-r kernel, it
  does nothing (see the section "Outside a kernel" in
  [`display()`](https://paon.science/hera/dev/reference/display.md)).

## Usage

``` r
display_data(data = NULL, metadata = NULL, id = NULL)

update_display_data(data = NULL, metadata = NULL, id)

clear_output(wait = FALSE)
```

## Arguments

- data:

  Representations, named by MIME type, for example
  `list("text/plain" = "hello", "text/html" = "<b>hello</b>")`.

- metadata:

  Metadata, named by MIME type.

- id:

  A string that identifies the output, to update it later. `NULL`, the
  default of `display_data()`, for an output that isn't updated.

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
