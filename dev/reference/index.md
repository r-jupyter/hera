# Package index

## Representations

How R objects are shown in notebooks. The article [A peacock in your
notebook](https://r-jupyter.github.io/hera/dev/articles/representations.md)
walks through an example.

- [`mime_types()`](https://r-jupyter.github.io/hera/dev/reference/mime_types.md)
  [`mime_bundle()`](https://r-jupyter.github.io/hera/dev/reference/mime_types.md)
  : Representations of R objects in notebooks

## Output

The cell’s output.

- [`display()`](https://r-jupyter.github.io/hera/dev/reference/display.md)
  : Display an R object in the notebook
- [`display_data()`](https://r-jupyter.github.io/hera/dev/reference/display_data.md)
  [`clear_output()`](https://r-jupyter.github.io/hera/dev/reference/display_data.md)
  : Display data in the notebook

## Comms

Communication with the frontend, for example for widgets. See the
article [Comms: talking to the
frontend](https://r-jupyter.github.io/hera/dev/articles/comms.md).

- [`comm_register_target()`](https://r-jupyter.github.io/hera/dev/reference/comms.md)
  [`comm_unregister_target()`](https://r-jupyter.github.io/hera/dev/reference/comms.md)
  [`comm_new()`](https://r-jupyter.github.io/hera/dev/reference/comms.md)
  [`comm_info()`](https://r-jupyter.github.io/hera/dev/reference/comms.md)
  [`CommManager`](https://r-jupyter.github.io/hera/dev/reference/comms.md)
  : Comms: communication with the frontend

## Frontends

What the frontends connected to the kernel support. See the article
[Frontends: what the notebook
supports](https://r-jupyter.github.io/hera/dev/articles/frontends.md).

- [`frontend_capabilities()`](https://r-jupyter.github.io/hera/dev/reference/frontend.md)
  [`frontend_has()`](https://r-jupyter.github.io/hera/dev/reference/frontend.md)
  [`frontend_on_announce()`](https://r-jupyter.github.io/hera/dev/reference/frontend.md)
  : What the connected frontends support

## Cells

- [`cell_options()`](https://r-jupyter.github.io/hera/dev/reference/cell_options.md)
  : Set options for the current notebook cell
- [`parent_header()`](https://r-jupyter.github.io/hera/dev/reference/parent_header.md)
  [`with_parent_header()`](https://r-jupyter.github.io/hera/dev/reference/parent_header.md)
  : The request the kernel is handling

## Errors

The errors that terminate a cell.

- [`on_uncaught_error()`](https://r-jupyter.github.io/hera/dev/reference/on_uncaught_error.md)
  : Observe uncaught errors
- [`error_data()`](https://r-jupyter.github.io/hera/dev/reference/error_data.md)
  : The structure of an error

## Logging

- [`xeusr_log()`](https://r-jupyter.github.io/hera/dev/reference/xeusr_log.md)
  : Write to the kernel's log

## The kernel

Whether code runs in xeus-r, and what the kernel provides. See the
article [The kernel’s
API](https://r-jupyter.github.io/hera/dev/articles/kernel-api.md), which
lists each capability.

- [`is_xeusr()`](https://r-jupyter.github.io/hera/dev/reference/is_xeusr.md)
  : Is R running in a xeus-r kernel?
- [`xeusr_capabilities()`](https://r-jupyter.github.io/hera/dev/reference/xeusr_capabilities.md)
  [`xeusr_has_capability()`](https://r-jupyter.github.io/hera/dev/reference/xeusr_capabilities.md)
  : Capabilities of the xeus-r kernel

## Testing

- [`local_mock_kernel()`](https://r-jupyter.github.io/hera/dev/reference/local_mock_kernel.md)
  : A mock xeus-r kernel, for tests
