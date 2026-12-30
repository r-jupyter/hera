# Changelog

## hera 1.1.0

- [`on_browser_prompt()`](https://paon.science/hera/reference/on_browser_prompt.md)
  calls a function each time R stops at the prompt of
  [`browser()`](https://rdrr.io/r/base/browser.html), with the calls
  that led there, and when it goes on. It needs xeus-r 1.1.0.

- [`on_complete_request()`](https://paon.science/hera/reference/on_complete_request.md)
  and
  [`on_inspect_request()`](https://paon.science/hera/reference/on_complete_request.md)
  let a package answer the frontend while the user writes code: how to
  complete it, and what is at the cursor. They need xeus-r 1.1.0
  (r-jupyter/roadmap#30).

- [`display()`](https://paon.science/hera/reference/display.md) and
  [`display_data()`](https://paon.science/hera/reference/display_data.md)
  have an `id` argument, and
  [`update_display()`](https://paon.science/hera/reference/display.md)
  and
  [`update_display_data()`](https://paon.science/hera/reference/display_data.md)
  replace what was shown with it, from any cell. They need xeus-r 1.1.0
  (jupyter-xeus/xeus-r#384).

- [`local_mock_kernel()`](https://paon.science/hera/reference/local_mock_kernel.md)
  records updates and the ids of outputs, and its `$browser_prompt()`
  calls the handlers of
  [`on_browser_prompt()`](https://paon.science/hera/reference/on_browser_prompt.md).
  Its `$complete()` and `$inspect()` ask those of
  [`on_complete_request()`](https://paon.science/hera/reference/on_complete_request.md)
  and
  [`on_inspect_request()`](https://paon.science/hera/reference/on_complete_request.md).

- [`vignette("frontends")`](https://paon.science/hera/articles/frontends.md)
  says how frontends announce what they support: each JupyterLab
  extension now does it for itself, without
  jupyterlab-frontend-capabilities, which is archived
  ([\#49](https://github.com/r-jupyter/hera/issues/49)).

## hera 1.0.0

hera is now the package for extending the xeus-r kernel. It has its own
repository and [website](https://paon.science/hera/), and the kernel’s
own R code stays in xeus-r, which works without hera
(jupyter-xeus/xeus-r#314).

### Breaking changes

- hera needs xeus-r 1.0.0 or later, and R 4.6.0 or later
  (jupyter-xeus/xeus-r#379). Kernels before xeus-r 1.0.0 need the hera
  they ship with. If this one replaces it, each cell is an error, named
  `hera_xeusr_too_old`, which says how to recover.

- `Comm` is no longer exported: create comms with
  [`comm_new()`](https://paon.science/hera/reference/comms.md)
  ([\#3](https://github.com/r-jupyter/hera/issues/3)).

- [`View()`](https://rdrr.io/r/utils/View.html) and `complete()` are
  gone. The kernel completes code itself.

- htmltools tags and htmlwidgets are shown as text, and so are data
  frames with
  [`display()`](https://paon.science/hera/reference/display.md). hera
  represents every object as text until a package registers methods for
  its class ([\#2](https://github.com/r-jupyter/hera/issues/2),
  r-jupyter/roadmap#23).

- [`is_xeusr()`](https://paon.science/hera/reference/is_xeusr.md) is
  `TRUE` only in xeus-r 1.0.0 or later.

- A comm closed by either side is closed for good: `$close()` does
  nothing on it, and `$open()` and `$send()` signal an error of class
  `xeusr_comm_closed` (jupyter-xeus/xeus-r#347).

### The kernel’s capabilities

- [`xeusr_capabilities()`](https://paon.science/hera/reference/xeusr_capabilities.md)
  lists what the kernel provides to hera, and
  [`xeusr_has_capability()`](https://paon.science/hera/reference/xeusr_capabilities.md)
  tests one capability. Each function of hera checks the one it needs
  when it is called, so hera and xeus-r are updated independently
  ([\#1](https://github.com/r-jupyter/hera/issues/1)).

- Functions that need the kernel signal an error of class
  `hera_xeusr_unavailable` outside of it, and of class
  `hera_xeusr_unsupported` in a kernel without the capability, with the
  xeus-r release that provides it
  ([\#1](https://github.com/r-jupyter/hera/issues/1)).

### Output

- [`mime_types()`](https://paon.science/hera/reference/mime_types.md)
  and
  [`mime_bundle()`](https://paon.science/hera/reference/mime_types.md)
  methods can be registered by packages that only suggest hera.
  [`vignette("representations")`](https://paon.science/hera/articles/representations.md)
  walks through an example
  ([\#2](https://github.com/r-jupyter/hera/issues/2)).

- [`display()`](https://paon.science/hera/reference/display.md) prints
  the object outside a kernel, and
  [`clear_output()`](https://paon.science/hera/reference/display_data.md)
  does nothing there.
  [`display()`](https://paon.science/hera/reference/display.md) splices
  metadata from a list with `!!!`.

- [`parent_header()`](https://paon.science/hera/reference/parent_header.md)
  gives the header of the request that the kernel is handling, and
  [`with_parent_header()`](https://paon.science/hera/reference/parent_header.md)
  runs code whose output belongs to another request, for example to show
  the output of a comm’s handler in a cell.

### Comms and frontends

- [`comm_new()`](https://paon.science/hera/reference/comms.md),
  [`comm_register_target()`](https://paon.science/hera/reference/comms.md),
  [`comm_unregister_target()`](https://paon.science/hera/reference/comms.md)
  and [`comm_info()`](https://paon.science/hera/reference/comms.md) work
  with comms, through the kernel’s comm manager, which is also
  `CommManager`.
  [`?comms`](https://paon.science/hera/reference/comms.md) documents the
  comm and message objects
  ([\#3](https://github.com/r-jupyter/hera/issues/3)).

- [`frontend_capabilities()`](https://paon.science/hera/reference/frontend.md)
  and
  [`frontend_has()`](https://paon.science/hera/reference/frontend.md)
  tell what the connected frontends support, and
  [`frontend_on_announce()`](https://paon.science/hera/reference/frontend.md)
  calls a function when one announces it. Packages can tell whether a
  frontend will show what they send, and send one that connects later
  the state it missed
  ([\#25](https://github.com/r-jupyter/hera/issues/25)).

### Errors and logging

- [`on_uncaught_error()`](https://paon.science/hera/reference/on_uncaught_error.md)
  registers a handler for the errors that terminate a cell, or for those
  of some classes. It is called with the stack of the error, before the
  kernel reports it. Code that R can’t parse is an error of class
  `xeusr_parse_error` (jupyter-xeus/xeus-r#359).

- [`error_data()`](https://paon.science/hera/reference/error_data.md)
  gives the structure of a condition: its message with cli’s markup, its
  causes, and the calls that led to it (jupyter-xeus/xeus-r#357).

- [`xeusr_log()`](https://paon.science/hera/reference/xeusr_log.md)
  writes to the kernel’s log rather than to the notebook
  (jupyter-xeus/xeus-r#62).

### Testing

- [`local_mock_kernel()`](https://paon.science/hera/reference/local_mock_kernel.md)
  is a mock xeus-r kernel, to test notebook code with testthat. It
  records display data, comm messages and logs, and the test plays the
  frontend. With fewer capabilities, it simulates an older or partial
  kernel ([\#16](https://github.com/r-jupyter/hera/issues/16)).

## hera 0.1.0

- Initial CRAN submission.
