# Display an R object in the notebook

`display()` shows an object in the cell's output, with the
representations
[`mime_bundle()`](https://r-jupyter.github.io/hera/dev/reference/mime_types.md)
produces for it, as the kernel shows the value of a cell. Outside a
xeus-r kernel, it prints the object.

## Usage

``` r
display(obj, ..., mimetypes = mime_types(obj))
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

## Value

`obj`, invisibly.

## Outside a kernel

`display()` and
[`clear_output()`](https://r-jupyter.github.io/hera/dev/reference/display_data.md)
are meant for Jupyter notebooks with the xeus-r kernel. Outside a
kernel, they fall back to printing the object and to doing nothing, and
say so once per session in interactive sessions. Set
`options(hera.verbosity = "quiet")` to silence the message, or
`"verbose"` to show it at every call, as `lifecycle_verbosity` does for
deprecations.

## See also

[`display_data()`](https://r-jupyter.github.io/hera/dev/reference/display_data.md)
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
```
