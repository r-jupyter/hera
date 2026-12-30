# Package index

## Representations

How R objects are shown in notebooks. The article [A peacock in your
notebook](https://paon.science/hera/articles/representations.md) walks
through an example.

- [`mime_types()`](https://paon.science/hera/reference/mime_types.md)
  [`mime_bundle()`](https://paon.science/hera/reference/mime_types.md) :
  Representations of R objects in notebooks

## Output

The cell’s output.

- [`display()`](https://paon.science/hera/reference/display.md)
  [`update_display()`](https://paon.science/hera/reference/display.md) :
  Display an R object in the notebook
- [`display_data()`](https://paon.science/hera/reference/display_data.md)
  [`update_display_data()`](https://paon.science/hera/reference/display_data.md)
  [`clear_output()`](https://paon.science/hera/reference/display_data.md)
  : Display data in the notebook

## Comms

Communication with the frontend, for example for widgets. See the
article [Comms: talking to the
frontend](https://paon.science/hera/articles/comms.md).

- [`comm_register_target()`](https://paon.science/hera/reference/comms.md)
  [`comm_unregister_target()`](https://paon.science/hera/reference/comms.md)
  [`comm_new()`](https://paon.science/hera/reference/comms.md)
  [`comm_info()`](https://paon.science/hera/reference/comms.md)
  [`CommManager`](https://paon.science/hera/reference/comms.md) : Comms:
  communication with the frontend

## Frontends

What the frontends connected to the kernel support. See the article
[Frontends: what the notebook
supports](https://paon.science/hera/articles/frontends.md).

- [`frontend_capabilities()`](https://paon.science/hera/reference/frontend.md)
  [`frontend_has()`](https://paon.science/hera/reference/frontend.md)
  [`frontend_on_announce()`](https://paon.science/hera/reference/frontend.md)
  : What the connected frontends support

## Cells

- [`cell_options()`](https://paon.science/hera/reference/cell_options.md)
  : Set options for the current notebook cell
- [`parent_header()`](https://paon.science/hera/reference/parent_header.md)
  [`with_parent_header()`](https://paon.science/hera/reference/parent_header.md)
  : The request the kernel is handling

## Errors

The errors that terminate a cell.

- [`on_uncaught_error()`](https://paon.science/hera/reference/on_uncaught_error.md)
  : Observe uncaught errors
- [`error_data()`](https://paon.science/hera/reference/error_data.md) :
  The structure of an error

## Debugging

- [`on_browser_prompt()`](https://paon.science/hera/reference/on_browser_prompt.md)
  : Know when R stops at a browser prompt

## Writing code

The completions and the help that frontends show while writing code.

- [`on_complete_request()`](https://paon.science/hera/reference/on_complete_request.md)
  [`on_inspect_request()`](https://paon.science/hera/reference/on_complete_request.md)
  : Answer requests about the code being written

## Logging

- [`xeusr_log()`](https://paon.science/hera/reference/xeusr_log.md) :
  Write to the kernel's log

## The kernel

Whether code runs in xeus-r, and what the kernel provides. See the
article [The kernel’s
API](https://paon.science/hera/articles/kernel-api.md), which lists each
capability.

- [`is_xeusr()`](https://paon.science/hera/reference/is_xeusr.md) : Is R
  running in a xeus-r kernel?
- [`xeusr_capabilities()`](https://paon.science/hera/reference/xeusr_capabilities.md)
  [`xeusr_has_capability()`](https://paon.science/hera/reference/xeusr_capabilities.md)
  : Capabilities of the xeus-r kernel

## Testing

- [`local_mock_kernel()`](https://paon.science/hera/reference/local_mock_kernel.md)
  : A mock xeus-r kernel, for tests
