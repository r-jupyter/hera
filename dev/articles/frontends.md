# Frontends: what the notebook supports

Many features of a notebook take two pieces: an R package where the
kernel runs, and an extension where the frontend runs, JupyterLab for
example. The R package sends something over a comm, and the extension
shows it: a notification, an item in the status bar. The two pieces are
installed separately, often in different environments, and a missing
extension fails quietly: a status item that never shows.

This article shows how an R package tells what the frontends connected
to the kernel support, with
[`frontend_has()`](https://paon.science/hera/dev/reference/frontend.md),
[`frontend_capabilities()`](https://paon.science/hera/dev/reference/frontend.md)
and
[`frontend_on_announce()`](https://paon.science/hera/dev/reference/frontend.md),
and how the core packages of [r-jupyter](https://github.com/r-jupyter)
use them. The examples run in hera’s mock kernel, which plays the
frontends.

``` r

library(hera)
```

## Frontends announce what they support

A frontend tells the kernel what it supports when it connects, over a
comm to the `r-jupyter.frontend-capabilities` target that xeus-r
registers at startup. In JupyterLab, each extension announces for
itself: it names the protocols it implements, by the name of its comm
target or MIME type, with their versions. It also announces the frontend
capabilities protocol, so that a kernel can tell a frontend that says
what it supports from one that says nothing.

The protocol knows nothing of R: other kernels can speak it too. It is
documented in hera’s
[PROTOCOL.md](https://github.com/r-jupyter/hera/blob/main/PROTOCOL.md).

Each extension announces separately, and so does each browser page:
[`frontend_capabilities()`](https://paon.science/hera/dev/reference/frontend.md)
lists the announcements, whose number isn’t the number of frontends:

``` r

local({
  kernel <- local_mock_kernel()
  kernel$frontend_announce(list(
    "r-jupyter.frontend-capabilities" = list(protocols = 1L),
    "r-jupyter.statusbar" = list(protocols = 1L)
  ))
  kernel$frontend_announce(list(
    "r-jupyter.frontend-capabilities" = list(protocols = 1L),
    "r-jupyter.notifications" = list(protocols = 1L)
  ))

  str(frontend_capabilities())
})
#> List of 2
#>  $ fr0n0000000000000000000000000001:List of 2
#>   ..$ r-jupyter.frontend-capabilities:List of 1
#>   .. ..$ protocols: int 1
#>   ..$ r-jupyter.statusbar            :List of 1
#>   .. ..$ protocols: int 1
#>  $ fr0n0000000000000000000000000002:List of 2
#>   ..$ r-jupyter.frontend-capabilities:List of 1
#>   .. ..$ protocols: int 1
#>   ..$ r-jupyter.notifications        :List of 1
#>   .. ..$ protocols: int 1
```

Announcements are handled between cells, as all messages from frontends:
a frontend that connects while a cell runs is known once it has
finished.

## Will a frontend show it?

[`frontend_has()`](https://paon.science/hera/dev/reference/frontend.md)
tests whether at least one announcement has a capability, and, with
`protocol`, a version of its protocol:

``` r

local({
  kernel <- local_mock_kernel()
  kernel$frontend_announce(list("r-jupyter.statusbar" = list(protocols = 1L)))

  c(
    statusbar = frontend_has("r-jupyter.statusbar"),
    version_1 = frontend_has("r-jupyter.statusbar", protocol = 1L),
    version_2 = frontend_has("r-jupyter.statusbar", protocol = 2L),
    notifications = frontend_has("r-jupyter.notifications")
  )
})
#>     statusbar     version_1     version_2 notifications 
#>          TRUE          TRUE         FALSE         FALSE
```

A frontend that announces nothing may still show what R sends: it has no
extension to say so, or it is a headless run, with papermill or
nbconvert. So `FALSE` means “no frontend said so”, not “no frontend
will”. Packages tell the two apart with the announcement of the frontend
capabilities protocol. This is how
[jupyter.notifications](https://github.com/r-jupyter/jupyter.notifications)
decides whether to send a notification, or signal it as a message, as it
does outside a kernel:

``` r

# Whether a frontend may show notifications: one says it does, or none
# says what it supports.
notification_shown <- function() {
  !frontend_has("r-jupyter.frontend-capabilities") ||
    frontend_has("r-jupyter.notifications", protocol = 1L)
}
```

## A frontend that connects later

A frontend that connects after R sent something hasn’t seen it: a status
item created before the page was reloaded, for example.
[`frontend_on_announce()`](https://paon.science/hera/dev/reference/frontend.md)
calls a handler each time a connection announces its capabilities, or
changes them: when it connects, and when the kernel restarts. A package
with state sends it again:

``` r

local({
  kernel <- local_mock_kernel()
  items <- c("Loading data", "Fitting model")

  frontend_on_announce(function(capabilities, connection) {
    if (!is.null(capabilities[["r-jupyter.statusbar"]])) {
      cat("Sending", length(items), "items to", connection, "\n")
    }
  })

  kernel$frontend_announce(list("r-jupyter.statusbar" = list(protocols = 1L)))
  kernel$frontend_announce(list("r-jupyter.notifications" = list(protocols = 1L)))
})
#> Sending 2 items to fr0n0000000000000000000000000002
```

This is how
[jupyter.statusbar](https://github.com/r-jupyter/jupyter.statusbar)
shows its items again: it registers the handler when it loads, and opens
the comm of each item again for a frontend that says it shows status
items. What a handler sends over comms reaches every connected frontend.

[`frontend_on_announce()`](https://paon.science/hera/dev/reference/frontend.md)
returns a function that stops the handler. An error in a handler is
logged by the kernel, and doesn’t stop the others.

## What works in this notebook

The [jupyter](https://github.com/r-jupyter/jupyter) package attaches the
core packages of r-jupyter, as tidyverse does its own: hera,
[jupyter.notifications](https://github.com/r-jupyter/jupyter.notifications)
and [jupyter.statusbar](https://github.com/r-jupyter/jupyter.statusbar).
It knows each feature’s two pieces, and reads
[`frontend_capabilities()`](https://paon.science/hera/dev/reference/frontend.md)
to say what works in the notebook:
[`library(jupyter)`](https://rdrr.io/r/base/library.html) says so in its
startup message, and `jupyter_sitrep()` details each feature, the
capabilities each frontend announced with their protocols, and how to
install what is missing.

| Feature | R package | JupyterLab extension |
|----|----|----|
| Errors as panels | the kernel, [xeus-r](https://github.com/jupyter-xeus/xeus-r) | [jupyterlab-r-errors](https://github.com/r-jupyter/jupyterlab-r-errors) |
| Notifications | [jupyter.notifications](https://github.com/r-jupyter/jupyter.notifications) | [jupyterlab-r-notifications](https://github.com/r-jupyter/jupyterlab-r-notifications) |
| Items in the status bar | [jupyter.statusbar](https://github.com/r-jupyter/jupyter.statusbar) | [jupyterlab-r-statusbar](https://github.com/r-jupyter/jupyterlab-r-statusbar) |

[jupyterlab-r](https://github.com/r-jupyter/jupyterlab-r) installs the
extensions.

## For your own extension

To be part of this, an extension announces the protocols it implements,
under the name of its comm target or MIME type, and the R package tests
that name with
[`frontend_has()`](https://paon.science/hera/dev/reference/frontend.md).
In TypeScript, copy
[`src/capabilities.ts`](https://github.com/r-jupyter/jupyterlab-r-statusbar/blob/main/src/capabilities.ts)
of any of r-jupyter’s extensions, which has nothing specific to them:

``` ts
const announcer = new CapabilityAnnouncer({
  'my-extension.target': { protocols: [1] }
});
// For each notebook, once its comm targets are registered
announcer.watch(panel.sessionContext);
```

## Without the capability

In kernels without the `frontend_capabilities` capability (see
[`xeusr_capabilities()`](https://paon.science/hera/dev/reference/xeusr_capabilities.md)),
and outside a kernel, there are no frontends:
[`frontend_capabilities()`](https://paon.science/hera/dev/reference/frontend.md)
is empty,
[`frontend_has()`](https://paon.science/hera/dev/reference/frontend.md)
is `FALSE`, and handlers are never called. Your code runs the same,
which is what the pattern of jupyter.notifications above relies on.

See
[`?frontend_has`](https://paon.science/hera/dev/reference/frontend.md)
for the functions,
[`vignette("comms")`](https://paon.science/hera/dev/articles/comms.md)
for comms, and
[`vignette("kernel-api")`](https://paon.science/hera/dev/articles/kernel-api.md)
for the kernel’s capabilities.
