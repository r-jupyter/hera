# hera (development version)

* hera moves to its own repository, as a package for extending the xeus-r
  kernel. The kernel's own R code stays in xeus-r, and the kernel works
  without hera (jupyter-xeus/xeus-r#314).
* hera calls the xeus-r kernel through the capabilities the kernel lists in
  the API it attaches as `tools:xeus-r` (#1), so that hera and xeus-r are
  updated independently. Each function checks the capability it needs when
  it is called. Outside a kernel, its functions signal an error of class
  `hera_xeusr_unavailable`; in a kernel that is too old or does not provide
  a capability, of class `hera_xeusr_unsupported`, naming the xeus-r
  release that provides it. `xeusr_capabilities()` lists them, and
  `xeusr_has_capability()` tests one. `is_xeusr()`
  is `TRUE` in kernels that provide the API, from xeus-r 0.12.0.
* `mime_bundle()` and `mime_types()` represent R objects in notebooks, and
  packages register methods for their classes, listing hera in `Suggests`
  (#2). Objects are shown as text as the kernel shows them, or as `print()`
  writes them outside a kernel. htmltools tags are standalone HTML pages.
* `display()` shows an object in the cell's output, and prints it outside a
  kernel. `display_data()` publishes representations; `clear_output()`
  clears the output, and does nothing outside a kernel.
* `comm_register_target()`, `comm_unregister_target()`, `comm_new()` and
  `comm_info()` work with comms, through the kernel's comm manager,
  which is also `CommManager` (#3). The kernel creates the comm and message
  objects; their interface is documented in `?comms`.
* `cell_options()` sets options until the current notebook cell ends (#4).
