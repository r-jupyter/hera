# Comms: communication with the frontend

Comms exchange messages between R and the notebook's frontend, for
example with Jupyter widgets. The xeus-r kernel creates the comm and
message objects, described below; hera forwards to it.

- `comm_register_target()` calls `callback(comm, message)` when the
  frontend opens a comm for `target_name`. `comm_unregister_target()`
  stops it.

- `comm_new()` creates a comm for `target_name`, to open with `$open()`.

- `comm_info()` lists the open comms, of one target or all of them.

- `CommManager` is the kernel's comm manager, whose methods these
  functions call: `$register_comm_target()`,
  `$unregister_comm_target()`, `$new_comm()` and `$get_comm_info()`. It
  is `NULL` outside a xeus-r kernel.

## Usage

``` r
comm_register_target(
  target_name,
  callback = function(comm, message) {
 }
)

comm_unregister_target(target_name)

comm_new(target_name, description = "")

comm_info(target_name = NULL)

CommManager
```

## Arguments

- target_name:

  Name of the comm target, for example `"jupyter.widget"`.

- callback:

  A function of a comm and the message that opened it.

- description:

  A description of the comm, shown when it is printed.

## Value

- `comm_register_target()`, `comm_unregister_target()`: `NULL`,
  invisibly.

- `comm_new()`: a comm.

- `comm_info()`: the open comms, as a list named by comm id.

## Comms

- `$id`, `$target_name`: the comm's id and target.

- `$open(data = NULL, metadata = NULL, buffers = list())`,
  `$send(data = NULL, metadata = NULL, buffers = list())`,
  `$close(data = NULL, metadata = NULL, buffers = list())`: `data` and
  `metadata` are sent as JSON, and `buffers` is a list of raw vectors,
  sent as binary buffers.

- `$on_message(handler)`: `handler(message)` is called with each message
  the frontend sends.

- `$on_close(handler)`: `handler(message)` is called when the frontend
  closes the comm.

A comm closed by either side is closed for good: `comm_info()` no longer
lists it, `$close()` does nothing, and `$open()` and `$send()` signal an
error of class `xeusr_comm_closed`. In Jupyter, every frontend connected
to the kernel shares a comm, and a frontend that does not know its
target closes it, for all of them.

## Messages

`$content`, `$header`, `$parent_header`, `$metadata`: lists, from the
message's JSON. `$buffers`: a list of raw vectors. The data a frontend
sends is `message$content$data`.

## Examples

``` r
if (is_xeusr()) {
  comm_register_target("echo", function(comm, message) {
    comm$on_message(function(message) {
      comm$send(message$content$data)
    })
  })

  comm <- comm_new("echo")
  comm$open(data = list(hello = "world"))
}
```
