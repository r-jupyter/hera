# Display an R object in the notebook

`display()` shows an object in the cell's output, with the
representations
[`mime_bundle()`](https://paon.science/hera/dev/reference/mime_types.md)
produces for it, as the kernel shows the value of a cell. Outside a
xeus-r kernel, it prints the object.

## Usage

``` r
display(obj, ..., mimetypes = mime_types(obj), id = NULL)

update_display(obj, id, ..., mimetypes = mime_types(obj))
```

## Arguments

- obj:

  An R object to display.

- ...:

  \<[`dynamic-dots`](https://rlang.r-lib.org/reference/dyn-dots.html)\>
  Named metadata entries for the display message.

- mimetypes:

  MIME types to represent `obj` as. Types it cannot be represented as
  are left out.

- id:

  A string that identifies the output, to update it later. `NULL`, the
  default of `display()`, for an output that isn't updated.

## Value

`obj`, invisibly.

## Details

With an `id`, `update_display()` can later replace what `display()`
showed, where it is, from the same cell or another one.

## Updating an output

An `id` is a string that you choose. `update_display()` updates every
output shown with it. It is an error, of class
`hera_display_id_unknown`, to update an `id` that nothing was shown with
in this R session.

`display()` always shows a new output, also when the `id` was already
used. JupyterLab then shows the new object in the earlier outputs too.

Notebooks don't save ids: run the cells again to update the outputs of a
notebook that was closed.

This needs xeus-r 1.1.0 or later. It doesn't apply to plots drawn on a
graphics device, such as those of
[`plot()`](https://rdrr.io/r/graphics/plot.default.html): see
[`clear_output()`](https://paon.science/hera/dev/reference/display_data.md)
to redraw them.

## Outside a kernel

`display()`, `update_display()` and
[`clear_output()`](https://paon.science/hera/dev/reference/display_data.md)
are meant for Jupyter notebooks with the xeus-r kernel. Outside a
kernel, the first two fall back to printing the object, and
[`clear_output()`](https://paon.science/hera/dev/reference/display_data.md)
to doing nothing. They say so once per session in interactive sessions.
Set `options(hera.verbosity = "quiet")` to silence the message, or
`"verbose"` to show it at every call, as `lifecycle_verbosity` does for
deprecations.

## See also

[`display_data()`](https://paon.science/hera/dev/reference/display_data.md)
to display representations computed elsewhere.

## Examples

``` r
display(head(mtcars))
#>                    mpg cyl disp  hp drat    wt  qsec vs am gear carb
#> Mazda RX4         21.0   6  160 110 3.90 2.620 16.46  0  1    4    4
#> Mazda RX4 Wag     21.0   6  160 110 3.90 2.875 17.02  0  1    4    4
#> Datsun 710        22.8   4  108  93 3.85 2.320 18.61  1  1    4    1
#> Hornet 4 Drive    21.4   6  258 110 3.08 3.215 19.44  1  0    3    1
#> Hornet Sportabout 18.7   8  360 175 3.15 3.440 17.02  0  0    3    2
#> Valiant           18.1   6  225 105 2.76 3.460 20.22  1  0    3    1

# Replaces the first output in a notebook
display("Working...", id = "status")
#> [1] "Working..."
update_display("Done.", id = "status")
#> [1] "Done."
```
