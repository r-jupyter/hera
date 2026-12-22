# Is R running in a xeus-r kernel?

Tests whether the current R session runs in a xeus-r Jupyter kernel that
provides the API hera uses, from xeus-r 1.0.0. hera's functions forward
to the kernel when it does, and fall back otherwise.

## Usage

``` r
is_xeusr()
```

## Value

`TRUE` in a xeus-r kernel, `FALSE` otherwise.

## See also

[`xeusr_capabilities()`](https://r-jupyter.github.io/hera/dev/reference/xeusr_capabilities.md)
for what the kernel provides.

## Examples

``` r
is_xeusr()
#> [1] FALSE
```
