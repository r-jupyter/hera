# The kernel's API: capabilities

hera is the R side of the xeus-r kernel’s extension points. It doesn’t
reach into the kernel: it calls the functions the kernel gives R code,
its API, each of which belongs to a *capability*. This article explains
how that works, and lists each capability with the hera functions that
use it.

``` r

library(hera)
```

## How hera talks to the kernel

At startup, the xeus-r kernel attaches an environment to the search
path, `tools:xeus-r`, with functions named `.xr.api.<name>()`, as
RStudio does with its `.rs.api.*` functions in `tools:rstudio`.
`.xr.api.info()` describes the kernel: its xeus-r version, and the
capabilities it provides.

A capability is the contract of one or more of these functions: their
arguments and what they do. **A capability never changes once
released.** A new contract is a new capability, and the kernel keeps the
old one for older versions of hera. So hera and xeus-r are updated
independently: hera adapts to the capabilities the kernel provides,
instead of comparing version numbers.

Each of hera’s functions checks the capability it needs when it is
called, never when hera is loaded. Without it, or outside a kernel, the
function falls back to something sensible when there is one, or signals
an error that says which xeus-r release provides the capability.

## What hera knows

[`xeusr_capabilities()`](https://paon.science/hera/reference/xeusr_capabilities.md)
lists the capabilities this version of hera knows, what they provide,
the functions that use them, and the first xeus-r release that provides
them:

``` r

caps <- xeusr_capabilities()
knitr::kable(caps[c("capability", "description", "functions", "xeusr")])
```

| capability | description | functions | xeusr |
|:---|:---|:---|:---|
| display | Publish display data in the cell’s output. | display(), display_data() | 1.0.0 |
| clear_output | Clear the cell’s output. | clear_output() | 1.0.0 |
| text_plain | The text the kernel shows for a value. | mime_bundle() | 1.0.0 |
| comm | Comms with the frontend, through the kernel’s comm manager. | comm\_\*(), CommManager | 1.0.0 |
| cell_options | Options for the current cell. | cell_options() | 1.0.0 |
| frontend_capabilities | What the connected frontends announce they support. | frontend\_\*() | 1.0.0 |
| uncaught_error | Handlers of the errors that terminate a cell. | on_uncaught_error() | 1.0.0 |
| error_data | The structure of errors, as frontend extensions get it. | error_data() | 1.0.0 |
| log | The kernel’s log, for messages that are not the notebook’s. | xeusr_log() | 1.0.0 |
| parent_header | The request being handled, the parent of what is published. | parent_header(), with_parent_header() | 1.0.0 |
| browser_prompt | Handlers of the prompts of browser(). | on_browser_prompt() | 1.1.0 |
| display_id | Outputs shown under an id, and updated later. | display(id =), update_display(), display_data(id =), update_display_data() | 1.1.0 |
| complete_request | Handlers that complete the code being written. | on_complete_request() | 1.1.0 |
| inspect_request | Handlers that say what is at the cursor. | on_inspect_request() | 1.1.0 |

In a kernel, its `available` column says which the kernel provides;
here, outside a kernel, none is. Code that adapts to the kernel tests
one with
[`xeusr_has_capability()`](https://paon.science/hera/reference/xeusr_capabilities.md):

``` r

xeusr_has_capability("comm")
#> [1] FALSE
```

## Each capability

### `display`: the cell’s output

[`display()`](https://paon.science/hera/reference/display.md) shows an R
object in the cell’s output with the representations
[`mime_bundle()`](https://paon.science/hera/reference/mime_types.md)
makes for it, as the kernel shows the value of a cell.
[`display_data()`](https://paon.science/hera/reference/display_data.md)
publishes representations made elsewhere, named by MIME type. Outside a
kernel, [`display()`](https://paon.science/hera/reference/display.md)
prints the object;
[`display_data()`](https://paon.science/hera/reference/display_data.md)
is an error, as there is nowhere to publish.

See
[`vignette("representations")`](https://paon.science/hera/articles/representations.md)
for giving a class its own representations.

### `display_id`: updating an output

[`display()`](https://paon.science/hera/reference/display.md) and
[`display_data()`](https://paon.science/hera/reference/display_data.md)
take an `id`, a string.
[`update_display()`](https://paon.science/hera/reference/display.md) and
[`update_display_data()`](https://paon.science/hera/reference/display_data.md)
replace what was shown with it, where it is in the notebook, from the
same cell or another one:

``` r

display("Working...", id = "status")
update_display("Done.", id = "status")
```

Updating an `id` that nothing was shown with is an error. In a package,
make ids that no other code uses, for example with the package’s name in
them. Outside a kernel,
[`update_display()`](https://paon.science/hera/reference/display.md)
prints the object, as
[`display()`](https://paon.science/hera/reference/display.md) does.

### `clear_output`: clearing the cell’s output

[`clear_output()`](https://paon.science/hera/reference/display_data.md)
clears the cell’s output, for example to redraw an animation, with
`wait = TRUE` to clear it only when new output comes. Outside a kernel,
it does nothing.

### `text_plain`: the text of a value

The `text/plain` representation of a value, in
[`mime_bundle()`](https://paon.science/hera/reference/mime_types.md), is
the text the kernel shows for it, so that values print as in the rest of
the notebook. Without the capability, it is what
[`print()`](https://rdrr.io/r/base/print.html) writes.

### `comm`: communication with the frontend

The `comm_*()` functions and `CommManager` exchange messages with the
notebook’s frontend, for example with Jupyter widgets: R registers
targets the frontend opens comms to, or opens comms itself. Outside a
kernel, they are an error, except `CommManager`, which is `NULL`.

See [`vignette("comms")`](https://paon.science/hera/articles/comms.md).

### `cell_options`: options for one cell

[`cell_options()`](https://paon.science/hera/reference/cell_options.md)
sets options, as [`options()`](https://rdrr.io/r/base/options.html)
does, until the current cell ends: the kernel then restores their
previous values. For example, `cell_options(jupyter.plot_width = 4)`
makes the plots of one cell narrower. Outside a cell, it is an error.

### `frontend_capabilities`: what the frontends support

[`frontend_capabilities()`](https://paon.science/hera/reference/frontend.md),
[`frontend_has()`](https://paon.science/hera/reference/frontend.md) and
[`frontend_on_announce()`](https://paon.science/hera/reference/frontend.md)
tell what the frontends connected to the kernel support, as their
extensions announce it when they connect. A package can tell whether a
frontend will show what it sends, and send a frontend that connects
later the state it missed. Outside a kernel, there are no frontends:
[`frontend_has()`](https://paon.science/hera/reference/frontend.md) is
`FALSE`, and handlers are never called.

See
[`vignette("frontends")`](https://paon.science/hera/articles/frontends.md).

### `uncaught_error`: errors that terminate a cell

[`on_uncaught_error()`](https://paon.science/hera/reference/on_uncaught_error.md)
calls a handler for each error that terminates a cell, with the stack of
the error in place, before the kernel reports it: what the handler
displays shows above the error. A package can explain the errors it
knows, or offer a way to fix them: with `class`, a handler gets only the
errors of those classes. Handlers only observe: the kernel reports the
error whatever they do, as the restarts outside a handler aren’t
available to it, and an error or a jump in it stops there. Code R can’t
parse ends its cell with an error of class `xeusr_parse_error`, which
keeps the cell’s `code` and `filename`, the `line` and `column` where
R’s parser stopped, what it found there as `reason`, and whether the
code is only `incomplete` (see
[`on_uncaught_error()`](https://paon.science/hera/reference/on_uncaught_error.md)):
a package can explain a mistake it recognises, such as code from another
language.

``` r

on_uncaught_error(
  function(condition) display("This looks like Python."),
  class = "xeusr_parse_error"
)
```

Outside a kernel, handlers are never called.

### `error_data`: the structure of errors

[`error_data()`](https://paon.science/hera/reference/error_data.md)
gives the structure of a condition, as the kernel publishes that of
uncaught errors for frontend extensions such as
[jupyterlab-r-errors](https://github.com/r-jupyter/jupyterlab-r-errors):
its chain of causes, cli’s markup, and the frames of the calls that led
to it. From a handler of
[`on_uncaught_error()`](https://paon.science/hera/reference/on_uncaught_error.md),
the frames are those of the error’s stack, with where each is in the
notebook; for any other condition, those of the trace it carries, such
as rlang’s. A package keeps the last error this way:

``` r

last <- NULL
on_uncaught_error(function(condition) last <<- error_data(condition))
```

Outside a kernel, it is an error. The mock gives a simplified structure,
without cli’s markup or frames.

### `browser_prompt`: where R stops

[`on_browser_prompt()`](https://paon.science/hera/reference/on_browser_prompt.md)
calls a handler each time R stops at the prompt of
[`browser()`](https://rdrr.io/r/base/browser.html), with the calls that
led there and their environments, then with `NULL` when it goes on. What
the handler sends reaches the frontend while R waits for the user, so a
package can show the variables of the function that is being debugged.
Handlers only observe, as those of
[`on_uncaught_error()`](https://paon.science/hera/reference/on_uncaught_error.md).

``` r

on_browser_prompt(function(frames) {
  if (length(frames)) {
    xeusr_log("Stopped in {.code {deparse1(frames[[1]]$call)}}.", level = "info")
  }
})
```

Outside a kernel, handlers are never called. The mock calls them with
`kernel$browser_prompt(frames)`.

### `complete_request` and `inspect_request`: code being written

[`on_complete_request()`](https://paon.science/hera/reference/on_complete_request.md)
and
[`on_inspect_request()`](https://paon.science/hera/reference/on_complete_request.md)
answer the frontend while the user writes code, with the content of the
replies of Jupyter’s protocol: how to complete the code, and what to
show about what is at the cursor. The handler registered last is asked
first, and `NULL` leaves the request to the others, then to the kernel,
which gives R’s own completions.

``` r

on_inspect_request(function(code, cursor_pos, detail_level) {
  if (code == "answer") {
    list(data = list("text/plain" = "42"))
  }
})
```

Outside a kernel, handlers are never called. The mock asks them with
`kernel$complete(code)` and `kernel$inspect(code)`.

### `log`: the kernel’s log

[`xeusr_log()`](https://paon.science/hera/reference/xeusr_log.md) writes
a message to the kernel’s log, not to the notebook: its standard error,
which the terminal of the Jupyter server shows, and the file
`XEUS_R_LOG_FILE` names. A message is written if its level is within the
kernel’s, `options(xeusr.log_level = )`, the `XEUS_R_LOG_LEVEL`
environment variable or `"warning"`; above it, the message isn’t built.

``` r

xeusr_log("Can't reach {.url {url}}, retrying.", level = "warning")
```

Outside a kernel, nothing is written. The mock keeps the messages of
every level: `kernel$logs()`.

### `parent_header`: the request being handled

[`parent_header()`](https://paon.science/hera/reference/parent_header.md)
gives the header of the message the kernel is handling: the
`execute_request` of a cell or, in a comm’s handler, the `comm_msg` that
called it. It is the parent of all that R publishes meanwhile, so a
frontend can route that output: jupyter.widgets’ `Output()` gives the
frontend its `msg_id` to capture it.

``` r

parent_header()$msg_id
```

No cell sent the message that calls a comm’s handler, so what the
handler prints, displays or raises doesn’t show in the notebook. Keep
the header of a cell, and run the handler’s code with it:

``` r

cell <- parent_header()
comm$on_message(function(message) {
  with_parent_header(cell, cat("In the output of the cell"))
})
```

Outside a kernel, they are errors. In the mock, all cells are one
request, and each message from the frontend is its own.

## Testing

[`local_mock_kernel()`](https://paon.science/hera/reference/local_mock_kernel.md)
provides every capability hera knows, for the rest of a test, or those
you name: test how your code behaves in a kernel that lacks one.

``` r

local({
  local_mock_kernel(capabilities = c("display", "text_plain"))
  c(
    display = xeusr_has_capability("display"),
    comm = xeusr_has_capability("comm")
  )
})
#> display    comm 
#>    TRUE   FALSE
```

## Kernels before the API

The API appeared in xeus-r 1.0.0. Older kernels ship their own package
named hera, which they need to run any cell: see the README’s section on
installation before installing this hera next to such a kernel.
