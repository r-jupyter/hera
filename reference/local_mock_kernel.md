# A mock xeus-r kernel, for tests

`local_mock_kernel()` makes hera's functions behave as in a xeus-r
kernel, for the rest of the calling function, typically a test. It
records what R publishes, and lets the test play the frontend of comms.
Packages built on hera use it to test their notebook code with testthat,
outside a kernel.

The mock provides the capabilities of the kernel's API, which hera uses
instead of the kernel's, even in a kernel. Data goes through JSON as in
xeus-r, so a test sees what a frontend would receive.

It does not run cells, capture plots, or check messages against
Jupyter's schema.
[`error_data()`](https://paon.science/hera/reference/error_data.md)
gives a simplified structure: the error and its causes, with their
class, call and message, without cli's markup, frames or locations,
which only the kernel recovers.

The mock exists for the duration of the test, so it does not see what a
package does when it loads, such as registering comm targets in
`.onLoad()`. Register them in a function that runs when they are needed,
for example when a widget is first shown, and call it in the test.

## Usage

``` r
local_mock_kernel(
  capabilities = xeusr_capability_table$capability,
  xeusr = "1.1.0",
  .local_envir = parent.frame()
)
```

## Arguments

- capabilities:

  The capabilities the mock kernel provides, all those that hera knows
  by default (see
  [`xeusr_capabilities()`](https://paon.science/hera/reference/xeusr_capabilities.md)).
  Fewer capabilities simulate an older or partial kernel.

- xeusr:

  The xeus-r version the mock kernel reports.

- .local_envir:

  The environment whose end removes the mock.

## Value

The mock, invisibly.

## The mock

`local_mock_kernel()` returns the mock, an object with these methods:

- `$outputs()`: what R published in the cell's output, in order, each a
  list with a `type`: `"display_data"` or `"update_display_data"`, with
  `data`, `metadata`, and `id` if there is one, or `"clear_output"`,
  with `wait`. Data and metadata are as a frontend receives them, parsed
  from JSON. An update is recorded after what it updates, which stays as
  it was.

- `$logs()`: what was written to the kernel's log with
  [`xeusr_log()`](https://paon.science/hera/reference/xeusr_log.md), in
  order, each a list with the `level` and the `message`. The mock writes
  messages of every level.

- `$parent_header()`: the header of the request being handled, as
  [`parent_header()`](https://paon.science/hera/reference/parent_header.md)
  gives it: a cell's, always the same one, or that of the frontend's
  message while R handles it.

- `$comms(target_name = NULL)`: the comms of one target, or all of them,
  whether R or the frontend created them. Each comm has the interface
  described in [comms](https://paon.science/hera/reference/comms.md).

- `$sent(comm)`: the messages R sent through `comm`, in order, each a
  list with a `type`, `"open"`, `"send"` or `"close"`, and `data`,
  `metadata` and `buffers`, as a frontend receives them: without data or
  metadata, an empty named list, from
  [`{}`](https://rdrr.io/r/base/Paren.html).

- `$frontend_open(target_name, data = NULL, metadata = NULL)`: the
  frontend opens a comm to `target_name`, whose callback, registered
  with
  [`comm_register_target()`](https://paon.science/hera/reference/comms.md),
  R calls. Returns the comm, invisibly.

- `$frontend_send(comm, data = NULL, metadata = NULL, buffers = list())`:
  the frontend sends a message, which R passes to the comm's
  `$on_message()` handler.

- `$frontend_close(comm, data = NULL, metadata = NULL)`: the frontend
  closes the comm, and R calls its `$on_close()` handler. Closing a comm
  that is already closed does nothing.

- `$frontend_announce(capabilities = list(), connection = NULL)`: a
  frontend connection announces its capabilities (see
  [`frontend_has()`](https://paon.science/hera/reference/frontend.md)),
  a named list such as
  `list("r-jupyter.statusbar" = list(protocols = 1))`. The handlers
  registered with
  [`frontend_on_announce()`](https://paon.science/hera/reference/frontend.md)
  are called; an error in one is a warning, where the kernel logs it. A
  new connection by default, or an existing one, whose announcement it
  replaces. Returns the connection's id, invisibly.

- `$frontend_disconnect(connection)`: a connection goes away, and with
  it what it announced.

- `$uncaught_error(condition)`: an error terminates the cell, and the
  handlers registered with
  [`on_uncaught_error()`](https://paon.science/hera/reference/on_uncaught_error.md)
  are called, from where the test calls it: called from a calling
  handler, they see the stack of the error. It plays an error the kernel
  would report: which errors those are is the kernel's to decide (see
  [`on_uncaught_error()`](https://paon.science/hera/reference/on_uncaught_error.md)).
  An error in a handler, or a jump to the `abort` restart, is a warning,
  once they all ran, where the kernel logs it: the other handlers run.
  Unlike the kernel, the mock doesn't hide the restarts the test
  establishes.

- `$browser_prompt(frames = list())`: R stops at a browser prompt, and
  the handlers registered with
  [`on_browser_prompt()`](https://paon.science/hera/reference/on_browser_prompt.md)
  are called with `frames`, a list of lists with `call` and `env`, or
  with `NULL`: R goes on. An error in a handler is a warning, where the
  kernel logs it.

- `$complete(code, cursor_pos = nchar(code))`: the frontend asks how to
  complete `code`, and the handlers registered with
  [`on_complete_request()`](https://paon.science/hera/reference/on_complete_request.md)
  are asked. Returns the answer of the first that has one, or `NULL`. An
  error in a handler is a warning, where the kernel logs it.

- `$inspect(code, cursor_pos = nchar(code), detail_level = 0L)`: the
  same for what is at the cursor, with
  [`on_inspect_request()`](https://paon.science/hera/reference/on_complete_request.md).

- `$end_cell()`: the cell ends, and the options set with
  [`cell_options()`](https://paon.science/hera/reference/cell_options.md)
  are restored. It also happens when the mock goes away.

## Examples

``` r
local({
  kernel <- local_mock_kernel()

  # A package registers a comm target, then the frontend opens a comm
  comm_register_target("echo", function(comm, message) {
    comm$on_message(function(message) comm$send(message$content$data))
  })
  comm <- kernel$frontend_open("echo")
  kernel$frontend_send(comm, list(hello = "world"))
  str(kernel$sent(comm))

  display(1:3)
  str(kernel$outputs())
})
#> List of 1
#>  $ :List of 4
#>   ..$ type    : chr "send"
#>   ..$ data    :List of 1
#>   .. ..$ hello: chr "world"
#>   ..$ metadata: Named list()
#>   ..$ buffers : list()
#> List of 1
#>  $ :List of 3
#>   ..$ type    : chr "display_data"
#>   ..$ data    :List of 1
#>   .. ..$ text/plain: chr "[1] 1 2 3"
#>   ..$ metadata: Named list()
```
