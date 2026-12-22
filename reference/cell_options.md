# Set options for the current notebook cell

`cell_options()` sets options, as
[`options()`](https://rdrr.io/r/base/options.html) does, until the
current notebook cell ends: the kernel then restores their previous
values. It is an error outside a notebook cell.

## Usage

``` r
cell_options(...)
```

## Arguments

- ...:

  Options to set, as `name = value`.

## Value

The previous values of the options, invisibly.

## Examples

``` r
if (is_xeusr()) {
  # Plots of this cell only are 4 inches wide
  cell_options(jupyter.plot_width = 4)
}
```
