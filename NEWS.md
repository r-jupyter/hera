# hera (development version)

* hera moves to its own repository, as a package for extending the xeus-r
  kernel. The kernel's own R code stays in xeus-r, and the kernel works
  without hera (jupyter-xeus/xeus-r#314).
* hera calls the xeus-r kernel through the API the kernel attaches as
  `tools:xeus-r` (#1). Outside a kernel, its functions signal an error of
  class `hera_xeusr_unavailable`; in a kernel that does not support them,
  of class `hera_xeusr_unsupported`. `is_xeusr()` is `TRUE` in kernels that
  provide the API, from xeus-r 0.12.0.
