# hera 1.1.0

* `on_browser_prompt()` calls a function each time R stops at the prompt of
  `browser()`, with the calls that led there, and when it goes on. It needs
  xeus-r 1.1.0.

* `on_complete_request()` and `on_inspect_request()` let a package answer the
  frontend while the user writes code: how to complete it, and what is at the
  cursor. They need xeus-r 1.1.0 (r-jupyter/roadmap#30).

* `display()` and `display_data()` have an `id` argument, and
  `update_display()` and `update_display_data()` replace what was shown with
  it, from any cell. They need xeus-r 1.1.0 (jupyter-xeus/xeus-r#384).

* `local_mock_kernel()` records updates and the ids of outputs, and its
  `$browser_prompt()` calls the handlers of `on_browser_prompt()`. Its
  `$complete()` and `$inspect()` ask those of `on_complete_request()` and
  `on_inspect_request()`.

* `vignette("frontends")` says how frontends announce what they support: each
  JupyterLab extension now does it for itself, without
  jupyterlab-frontend-capabilities, which is archived (#49).

# hera 1.0.0

hera is now the package for extending the xeus-r kernel. It has its own
repository and [website](https://paon.science/hera/), and the kernel's
own R code stays in xeus-r, which works without hera
(jupyter-xeus/xeus-r#314).

## Breaking changes

* hera needs xeus-r 1.0.0 or later, and R 4.6.0 or later
  (jupyter-xeus/xeus-r#379). Kernels before xeus-r 1.0.0 need the hera they
  ship with. If this one replaces it, each cell is an error, named
  `hera_xeusr_too_old`, which says how to recover.

* `Comm` is no longer exported: create comms with `comm_new()` (#3).

* `View()` and `complete()` are gone. The kernel completes code itself.

* htmltools tags and htmlwidgets are shown as text, and so are data frames
  with `display()`. hera represents every object as text until a package
  registers methods for its class (#2, r-jupyter/roadmap#23).

* `is_xeusr()` is `TRUE` only in xeus-r 1.0.0 or later.

* A comm closed by either side is closed for good: `$close()` does nothing on
  it, and `$open()` and `$send()` signal an error of class
  `xeusr_comm_closed` (jupyter-xeus/xeus-r#347).

## The kernel's capabilities

* `xeusr_capabilities()` lists what the kernel provides to hera, and
  `xeusr_has_capability()` tests one capability. Each function of hera checks
  the one it needs when it is called, so hera and xeus-r are updated
  independently (#1).

* Functions that need the kernel signal an error of class
  `hera_xeusr_unavailable` outside of it, and of class
  `hera_xeusr_unsupported` in a kernel without the capability, with the
  xeus-r release that provides it (#1).

## Output

* `mime_types()` and `mime_bundle()` methods can be registered by packages
  that only suggest hera. `vignette("representations")` walks through an
  example (#2).

* `display()` prints the object outside a kernel, and `clear_output()` does
  nothing there. `display()` splices metadata from a list with `!!!`.

* `parent_header()` gives the header of the request that the kernel is
  handling, and `with_parent_header()` runs code whose output belongs to
  another request, for example to show the output of a comm's handler in a
  cell.

## Comms and frontends

* `comm_new()`, `comm_register_target()`, `comm_unregister_target()` and
  `comm_info()` work with comms, through the kernel's comm manager, which is
  also `CommManager`. `?comms` documents the comm and message objects (#3).

* `frontend_capabilities()` and `frontend_has()` tell what the connected
  frontends support, and `frontend_on_announce()` calls a function when one
  announces it. Packages can tell whether a frontend will show what they
  send, and send one that connects later the state it missed (#25).

## Errors and logging

* `on_uncaught_error()` registers a handler for the errors that terminate a
  cell, or for those of some classes. It is called with the stack of the
  error, before the kernel reports it. Code that R can't parse is an error of
  class `xeusr_parse_error` (jupyter-xeus/xeus-r#359).

* `error_data()` gives the structure of a condition: its message with cli's
  markup, its causes, and the calls that led to it
  (jupyter-xeus/xeus-r#357).

* `xeusr_log()` writes to the kernel's log rather than to the notebook
  (jupyter-xeus/xeus-r#62).

## Testing

* `local_mock_kernel()` is a mock xeus-r kernel, to test notebook code with
  testthat. It records display data, comm messages and logs, and the test
  plays the frontend. With fewer capabilities, it simulates an older or
  partial kernel (#16).

# hera 0.1.0

* Initial CRAN submission.
