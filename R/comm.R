#' Comms: communication with the frontend
#'
#' @description
#' Comms exchange messages between R and the notebook's frontend, for
#' example with Jupyter widgets. The xeus-r kernel creates the comm and
#' message objects, described below; hera forwards to it.
#'
#' * `register_comm_target()` calls `callback(comm, message)` when the
#'   frontend opens a comm for `target_name`. `unregister_comm_target()`
#'   stops it.
#' * `new_comm()` creates a comm for `target_name`, to open with `$open()`.
#' * `get_comm_info()` lists the open comms, of one target or all of them.
#' * `CommManager` is the kernel's comm manager, whose methods of the same
#'   names these functions call. It is `NULL` outside a xeus-r kernel.
#'
#' @section Comms:
#' * `$id`, `$target_name`: the comm's id and target.
#' * `$open(data = NULL, metadata = NULL, buffers = list())`,
#'   `$send(data = NULL, metadata = NULL, buffers = list())`,
#'   `$close(data = NULL, metadata = NULL, buffers = list())`: `data` and
#'   `metadata` are sent as JSON, and `buffers` is a list of raw vectors,
#'   sent as binary buffers.
#' * `$on_message(handler)`: `handler(message)` is called with each message
#'   the frontend sends.
#' * `$on_close(handler)`: `handler(message)` is called when the frontend
#'   closes the comm.
#'
#' @section Messages:
#' `$content`, `$header`, `$parent_header`, `$metadata`: lists, from the
#' message's JSON. `$buffers`: a list of raw vectors. The data a frontend
#' sends is `message$content$data`.
#'
#' @param target_name Name of the comm target, for example
#'   `"jupyter.widget"`.
#' @param callback A function of a comm and the message that opened it.
#' @param description A description of the comm, shown when it is printed.
#'
#' @returns
#' * `register_comm_target()`, `unregister_comm_target()`: `NULL`,
#'   invisibly.
#' * `new_comm()`: a comm.
#' * `get_comm_info()`: the open comms, as a list named by comm id.
#'
#' @examples
#' if (is_xeusr()) {
#'   register_comm_target("echo", function(comm, message) {
#'     comm$on_message(function(message) {
#'       comm$send(message$content$data)
#'     })
#'   })
#'
#'   comm <- new_comm("echo")
#'   comm$open(data = list(hello = "world"))
#' }
#'
#' @name comms
NULL

#' @rdname comms
#' @export
register_comm_target <- function(
  target_name,
  callback = function(comm, message) {}
) {
  comm_manager()$register_comm_target(target_name, callback)
  invisible(NULL)
}

#' @rdname comms
#' @export
unregister_comm_target <- function(target_name) {
  comm_manager()$unregister_comm_target(target_name)
  invisible(NULL)
}

#' @rdname comms
#' @export
new_comm <- function(target_name, description = "") {
  comm_manager()$new_comm(target_name, description)
}

#' @rdname comms
#' @export
get_comm_info <- function(target_name = NULL) {
  comm_manager()$get_comm_info(target_name)
}

#' @rdname comms
#' @name CommManager
#' @usage CommManager
#' @export CommManager
NULL

comm_manager <- function(call = caller_env()) {
  xeusr_api("comm_manager", "comm", call = call)()
}

# CommManager is an active binding, created when hera is loaded, so that it
# is the kernel's comm manager whenever it is read.
comm_manager_binding <- function() {
  if (!xeusr_has("comm")) {
    return(NULL)
  }

  xeusr_api("comm_manager", "comm")()
}
