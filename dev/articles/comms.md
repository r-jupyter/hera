# Comms: talking to the frontend

A cell’s output goes one way: R publishes it, and the notebook shows it.
Comms go both ways. A comm is a channel between R and code running in
the notebook’s frontend, such as a JupyterLab extension: each side sends
messages the other receives, for as long as the comm is open. Jupyter
widgets are built on them, and so is anything that updates the page
without running a cell, or reacts to what the user does there.

This article shows how R code uses comms with hera, the `comm_*()`
functions. The examples run in hera’s mock kernel,
[`local_mock_kernel()`](https://r-jupyter.github.io/hera/dev/reference/local_mock_kernel.md),
which plays the frontend’s side, so that what you see here is what a
frontend would receive.

``` r

library(hera)
```

## Targets

Each comm belongs to a *target*, a name both sides agree on, such as
`"jupyter.widget"`. One side registers the target, with a callback; the
other opens a comm to it. A comm can be opened by either side:

- **The frontend opens it**, and R answers: R registers the target with
  [`comm_register_target()`](https://r-jupyter.github.io/hera/dev/reference/comms.md).
- **R opens it**, and the frontend answers: R creates the comm with
  [`comm_new()`](https://r-jupyter.github.io/hera/dev/reference/comms.md)
  and opens it with `$open()`, and the frontend extension has registered
  the target.

## When the frontend opens the comm

[`comm_register_target()`](https://r-jupyter.github.io/hera/dev/reference/comms.md)
calls `callback(comm, message)` each time the frontend opens a comm to
the target. The callback usually sets the comm’s handlers:
`$on_message()` for each message the frontend sends, and `$on_close()`
for when it closes the comm. Here, an echo:

``` r

local({
  kernel <- local_mock_kernel()

  comm_register_target("echo", function(comm, message) {
    comm$on_message(function(message) {
      comm$send(message$content$data)
    })
  })

  # The frontend opens a comm, and sends a message.
  comm <- kernel$frontend_open("echo")
  kernel$frontend_send(comm, list(hello = "world"))

  # What R sent back.
  str(kernel$sent(comm))
})
#> List of 1
#>  $ :List of 4
#>   ..$ type    : chr "send"
#>   ..$ data    :List of 1
#>   .. ..$ hello: chr "world"
#>   ..$ metadata: Named list()
#>   ..$ buffers : list()
```

[`comm_unregister_target()`](https://r-jupyter.github.io/hera/dev/reference/comms.md)
stops answering. Comms already open stay open.

## When R opens the comm

[`comm_new()`](https://r-jupyter.github.io/hera/dev/reference/comms.md)
creates a comm, and `$open()` opens it, with data the frontend receives
along with it. `$send()` sends more, and `$close()` closes it:

``` r

local({
  kernel <- local_mock_kernel()

  comm <- comm_new("counter")
  comm$open(data = list(count = 0L))
  comm$send(data = list(count = 1L))
  comm$close()

  vapply(kernel$sent(comm), `[[`, "", "type")
})
#> [1] "open"  "send"  "close"
```

In a notebook, the frontend needs an extension that registers the
target. In a JupyterLab extension, with `@jupyterlab/services`, it is a
callback on the kernel:

``` ts
kernel.registerCommTarget("counter", (comm, msg) => {
  comm.onMsg = (msg) => console.log(msg.content.data);
});
```

A frontend that doesn’t know the target closes the comm right away. To
know in advance whether it does, see “Which frontends listen” below.

## Messages and data

`data` and `metadata` are sent as JSON: R lists become objects, vectors
arrays, and a vector of length one a single value. `buffers` is a list
of raw vectors, sent as binary buffers next to the JSON, for data too
large or too binary for it.

The messages R receives, in the callbacks and handlers, have `$content`,
`$header`, `$parent_header` and `$metadata`, lists from the message’s
JSON, and `$buffers`, a list of raw vectors. What the frontend sent is
`message$content$data`. A JSON object arrives as a named list, and an
array of numbers as a vector, of integers when they are whole:

``` r

local({
  kernel <- local_mock_kernel()
  received <- NULL

  comm_register_target("inbox", function(comm, message) {
    comm$on_message(function(message) received <<- message$content$data)
  })

  comm <- kernel$frontend_open("inbox")
  kernel$frontend_send(comm, list(name = "Hera", eyes = c(1, 2, 3)))
  str(received)
})
#> List of 2
#>  $ name: chr "Hera"
#>  $ eyes: int [1:3] 1 2 3
```

## Closing

A comm closed by either side is closed for good:
[`comm_info()`](https://r-jupyter.github.io/hera/dev/reference/comms.md)
no longer lists it, `$close()` does nothing, and `$open()` and `$send()`
signal an error of class `xeusr_comm_closed`. When the frontend closes
it, R calls its `$on_close()` handler:

``` r

local({
  kernel <- local_mock_kernel()

  comm_register_target("echo", function(comm, message) {
    comm$on_close(function(message) cat("closed by the frontend\n"))
  })

  comm <- kernel$frontend_open("echo")
  open <- length(comm_info("echo"))
  kernel$frontend_close(comm)
  c(open = open, after_close = length(comm_info("echo")))
})
#> closed by the frontend
#>        open after_close 
#>           1           0
```

## Several frontends

A notebook and a console on the same kernel, or two browser pages, are
several frontends. They share the kernel’s comms: what R sends reaches
each of them, and a frontend that doesn’t know a target closes the comm
for all of them.

## Which frontends listen

A frontend extension can announce the targets it implements, when it
connects to the kernel: see
[`frontend_has()`](https://r-jupyter.github.io/hera/dev/reference/frontend.md).
A package then opens a comm only when a frontend will answer, and sends
a frontend that connects later the state it missed, with
[`frontend_on_announce()`](https://r-jupyter.github.io/hera/dev/reference/frontend.md):

``` r

send_state <- function() {
  if (frontend_has("my.package.state", protocol = 1L)) {
    comm <- comm_new("my.package.state")
    comm$open(data = current_state())
  }
}

frontend_on_announce(function(capabilities, connection) {
  if (!is.null(capabilities[["my.package.state"]])) {
    send_state()
  }
})
```

## In a package

Register targets in a function that runs when they are needed, for
example when an object is first shown, rather than in `.onLoad()`: the
code then also runs in a test with
[`local_mock_kernel()`](https://r-jupyter.github.io/hera/dev/reference/local_mock_kernel.md),
which only exists for the test. Outside a kernel, the `comm_*()`
functions are an error: test
[`is_xeusr()`](https://r-jupyter.github.io/hera/dev/reference/is_xeusr.md),
or `xeusr_has_capability("comm")`, when your code also runs elsewhere.

With testthat, the mock plays the frontend: `$frontend_open()`,
`$frontend_send()` and `$frontend_close()` act for it, `$sent()` says
what R sent through a comm, and `$comms()` lists the comms of a target:

``` r

test_that("the counter starts at zero", {
  kernel <- local_mock_kernel()

  comm <- comm_new("counter")
  comm$open(data = list(count = 0L))

  expect_equal(kernel$sent(comm)[[1]]$data, list(count = 0L))
})
```

See [`?comms`](https://r-jupyter.github.io/hera/dev/reference/comms.md)
for every function and method, and
[`?local_mock_kernel`](https://r-jupyter.github.io/hera/dev/reference/local_mock_kernel.md)
for the mock.
