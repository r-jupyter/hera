# Developing hera

Follow the [tidyverse style guide](https://style.tidyverse.org/) for R
code and the workflows in [R Packages](https://r-pkgs.org/) for package
development.

- Format R code with [Air](https://posit-dev.github.io/air/), configured
  in `air.toml`. CI checks the formatting.
- Use roxygen2 with Markdown for documentation. Regenerate and commit
  `man/` and `NAMESPACE` when their source changes.
- Write focused testthat tests for each function as it is added. Tests
  run outside a kernel: mock the kernel where a test needs one.
- Keep runtime dependencies lean, and loading free of side effects: hera
  must not change options, devices or functions when it is loaded.
- Run `R CMD check` on a built source tarball before release.

## Relationship with xeus-r

hera is the extension API of the
[xeus-r](https://github.com/jupyter-xeus/xeus-r) kernel. The kernel’s
own R code lives in xeus-r, and the kernel works without hera. hera
calls the kernel through its native routines, which it reaches only when
[`is_xeusr()`](https://r-jupyter.github.io/hera/dev/reference/is_xeusr.md)
is `TRUE`.
