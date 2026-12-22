# hera 1.0.0

* `parent_header()` gives the header of the request the kernel is handling,
  the cell's or, in a comm's handler, the comm message's. Output widgets
  need it to capture what R publishes. `with_parent_header()` runs code whose
  output belongs to another request: a comm's handler shows its output in a
  cell with it. The kernel's `parent_header` capability.

* `xeusr_log()` writes to the kernel's log rather than to the notebook: its
  standard error, which the Jupyter server shows, and the file
  `XEUS_R_LOG_FILE` names, at a level, up to the kernel's
  `options(xeusr.log_level = )`. The kernel's `log` capability
  (jupyter-xeus/xeus-r#62). `local_mock_kernel()` keeps what is written:
  `$logs()`.

* `display()` splices metadata from a list with `!!!`.

* `error_data()` gives the structure of a condition, as the kernel publishes
  that of uncaught errors for frontend extensions: its causes, cli's markup
  and its frames. From a handler of `on_uncaught_error()`, the frames are
  the calls that led to the error, with where each is in the notebook. The
  kernel's `error_data` capability (jupyter-xeus/xeus-r#357).

* `on_uncaught_error()` calls a handler for each error that terminates a
  cell, with the stack of the error, before the kernel reports it: the
  kernel's `uncaught_error` capability (jupyter-xeus/xeus-r#359). With
  `class`, a handler gets only the errors of those classes. Code R
  can't parse ends its cell with an error of class `xeusr_parse_error`,
  which keeps the code and where R's parser stopped. Packages
  can't add global calling handlers while a cell runs. `local_mock_kernel()`
  plays errors with `$uncaught_error()`.
* `frontend_capabilities()`, `frontend_has()` and `frontend_on_announce()`
  tell what the frontends connected to the kernel support, as they announce
  it over the `r-jupyter.frontend-capabilities` comm, the kernel's
  `frontend_capabilities` capability (#25). Packages can tell whether a
  frontend will show what they send, and send a frontend that connects later
  the state it missed. `local_mock_kernel()` plays frontends with
  `$frontend_announce()` and `$frontend_disconnect()`.
* hera moves to its own repository, as a package for extending the xeus-r
  kernel. The kernel's own R code stays in xeus-r, and the kernel works
  without hera (jupyter-xeus/xeus-r#314).
* hera needs R 4.6.0 or later, as xeus-r does (jupyter-xeus/xeus-r#379).
* hera calls the xeus-r kernel through the capabilities the kernel lists in
  the API it attaches as `tools:xeus-r` (#1), so that hera and xeus-r are
  updated independently. Each function checks the capability it needs when
  it is called. Outside a kernel, its functions signal an error of class
  `hera_xeusr_unavailable`; in a kernel that does not provide a capability,
  of class `hera_xeusr_unsupported`, naming the xeus-r release that
  provides it. `xeusr_capabilities()` lists them, and
  `xeusr_has_capability()` tests one. `is_xeusr()`
  is `TRUE` in kernels that provide the API, from xeus-r 1.0.0.
* Kernels before xeus-r 1.0.0 run every cell through the hera package
  they ship with. If this hera replaces it, those kernels keep running and
  each cell is an error, `hera_xeusr_too_old`, that says how to recover,
  instead of the kernel stopping on the first cell.
* `mime_bundle()` and `mime_types()` represent R objects in notebooks, and
  packages register methods for their classes, listing hera in `Suggests`
  (#2). Objects are shown as text as the kernel shows them, or as `print()`
  writes them outside a kernel. hera represents no class itself: htmltools
  tags are their HTML source, as text, until a package represents them
  (r-jupyter/roadmap#23). The article `vignette("representations")` walks
  through an example.
* hera has a website, https://r-jupyter.github.io/hera/, with its reference
  grouped by topic (#13).
* `display()` shows an object in the cell's output, and prints it outside a
  kernel. `display_data()` publishes representations; `clear_output()`
  clears the output, and does nothing outside a kernel.
* `comm_register_target()`, `comm_unregister_target()`, `comm_new()` and
  `comm_info()` work with comms, through the kernel's comm manager,
  which is also `CommManager` (#3). The kernel creates the comm and message
  objects; their interface is documented in `?comms`.
* `cell_options()` sets options until the current notebook cell ends (#4).
* `local_mock_kernel()` is a mock xeus-r kernel for tests, so packages built
  on hera test their notebook code with testthat (#16). It records display
  data and what R sends through comms, as a frontend receives them, and the
  test plays the frontend. Fewer capabilities simulate older or partial
  kernels.
* A comm closed by either side is closed for good, in xeus-r and in the
  mock kernel: `$close()` does nothing on a closed comm, and `$open()` and
  `$send()` signal an error of class `xeusr_comm_closed`
  (jupyter-xeus/xeus-r#347).
