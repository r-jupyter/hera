#' A mock xeus-r kernel, for tests
#'
#' @description
#' `local_mock_kernel()` makes hera's functions behave as in a xeus-r
#' kernel, for the rest of the calling function, typically a test. It
#' records what R publishes, and lets the test play the frontend of comms.
#' Packages built on hera use it to test their notebook code with
#' testthat, outside a kernel.
#'
#' The mock provides the capabilities of the kernel's API, which hera uses
#' instead of the kernel's, even in a kernel. Data goes through JSON as in
#' xeus-r, so a test sees what a frontend would receive.
#'
#' It does not run cells, capture plots, or check messages against
#' Jupyter's schema. [error_data()] gives a simplified structure: the error
#' and its causes, with their class, call and message, without cli's markup,
#' frames or locations, which only the kernel recovers.
#'
#' The mock exists for the duration of the test, so it does not see what a
#' package does when it loads, such as registering comm targets in
#' `.onLoad()`. Register them in a function that runs when they are needed,
#' for example when a widget is first shown, and call it in the test.
#'
#' @section The mock:
#' `local_mock_kernel()` returns the mock, an object with these methods:
#'
#' * `$outputs()`: what R published in the cell's output, in order, each a
#'   list with a `type`: `"display_data"` or `"update_display_data"`, with
#'   `data`, `metadata`, and `id` if there is one, or `"clear_output"`, with
#'   `wait`. Data and metadata are as a frontend receives them, parsed from
#'   JSON. An update is recorded after what it updates, which stays as it was.
#' * `$logs()`: what was written to the kernel's log with [xeusr_log()], in
#'   order, each a list with the `level` and the `message`. The mock writes
#'   messages of every level.
#' * `$parent_header()`: the header of the request being handled, as
#'   [parent_header()] gives it: a cell's, always the same one, or that of
#'   the frontend's message while R handles it.
#' * `$comms(target_name = NULL)`: the comms of one target, or all of them,
#'   whether R or the frontend created them. Each comm has the interface
#'   described in [comms].
#' * `$sent(comm)`: the messages R sent through `comm`, in order, each a
#'   list with a `type`, `"open"`, `"send"` or `"close"`, and `data`,
#'   `metadata` and `buffers`, as a frontend receives them: without data or
#'   metadata, an empty named list, from `{}`.
#' * `$frontend_open(target_name, data = NULL, metadata = NULL)`: the
#'   frontend opens a comm to `target_name`, whose callback, registered with
#'   [comm_register_target()], R calls. Returns the comm, invisibly.
#' * `$frontend_send(comm, data = NULL, metadata = NULL, buffers = list())`:
#'   the frontend sends a message, which R passes to the comm's
#'   `$on_message()` handler.
#' * `$frontend_close(comm, data = NULL, metadata = NULL)`: the frontend
#'   closes the comm, and R calls its `$on_close()` handler. Closing a comm
#'   that is already closed does nothing.
#' * `$frontend_announce(capabilities = list(), connection = NULL)`: a
#'   frontend connection announces its capabilities (see [frontend_has()]),
#'   a named list such as `list("r-jupyter.statusbar" = list(protocols = 1))`.
#'   The handlers registered with [frontend_on_announce()] are called; an
#'   error in one is a warning, where the kernel logs it. A new connection
#'   by default, or an existing one, whose announcement it replaces.
#'   Returns the connection's id, invisibly.
#' * `$frontend_disconnect(connection)`: a connection goes away, and with it
#'   what it announced.
#' * `$uncaught_error(condition)`: an error terminates the cell, and the
#'   handlers registered with [on_uncaught_error()] are called, from where
#'   the test calls it: called from a calling handler, they see the stack
#'   of the error. It plays an error the kernel would report: which errors
#'   those are is the kernel's to decide (see [on_uncaught_error()]). An
#'   error in a handler, or a jump to the `abort` restart, is a warning, once
#'   they all ran, where the kernel logs it: the other handlers run. Unlike
#'   the kernel, the mock doesn't hide the restarts the test establishes.
#' * `$browser_prompt(frames = list())`: R stops at a browser prompt, and the
#'   handlers registered with [on_browser_prompt()] are called with `frames`, a
#'   list of lists with `call` and `env`, or with `NULL`: R goes on. An error in a
#'   handler is a warning, where the kernel logs it.
#' * `$complete(code, cursor_pos = nchar(code))`: the frontend asks how to
#'   complete `code`, and the handlers registered with
#'   [on_complete_request()] are asked. Returns the answer of the first that
#'   has one, or `NULL`. An error in a handler is a warning, where the kernel
#'   logs it.
#' * `$inspect(code, cursor_pos = nchar(code), detail_level = 0L)`: the same
#'   for what is at the cursor, with [on_inspect_request()].
#' * `$end_cell()`: the cell ends, and the options set with
#'   [cell_options()] are restored. It also happens when the mock goes away.
#'
#' @param capabilities The capabilities the mock kernel provides, all those
#'   that hera knows by default (see [xeusr_capabilities()]). Fewer
#'   capabilities simulate an older or partial kernel.
#' @param xeusr The xeus-r version the mock kernel reports.
#' @param .local_envir The environment whose end removes the mock.
#'
#' @returns The mock, invisibly.
#'
#' @family testing
#'
#' @examples
#' local({
#'   kernel <- local_mock_kernel()
#'
#'   # A package registers a comm target, then the frontend opens a comm
#'   comm_register_target("echo", function(comm, message) {
#'     comm$on_message(function(message) comm$send(message$content$data))
#'   })
#'   comm <- kernel$frontend_open("echo")
#'   kernel$frontend_send(comm, list(hello = "world"))
#'   str(kernel$sent(comm))
#'
#'   display(1:3)
#'   str(kernel$outputs())
#' })
#'
#' @export
local_mock_kernel <- function(
  capabilities = xeusr_capability_table$capability,
  xeusr = "1.1.0",
  .local_envir = parent.frame()
) {
  rlang::check_installed("jsonlite", "for the mock kernel.")
  capabilities <- as.character(capabilities)
  unknown <- setdiff(capabilities, xeusr_capability_table$capability)
  if (length(unknown)) {
    cli::cli_abort("Unknown capabilit{?y/ies}: {.val {unknown}}.")
  }

  kernel <- mock_kernel_new()
  api <- mock_kernel_api(kernel, capabilities, xeusr)

  env <- new.env(parent = emptyenv())
  for (name in names(api)) {
    assign(paste0(".xr.api.", name), api[[name]], envir = env)
  }

  previous <- mock_kernel_state$api
  mock_kernel_state$api <- env
  # Another kernel, where nothing was shown yet.
  previous_ids <- display_ids$shown
  display_ids$shown <- character()
  withr::defer(
    {
      kernel$end_cell()
      mock_kernel_state$api <- previous
      display_ids$shown <- previous_ids
    },
    envir = .local_envir
  )

  invisible(kernel)
}

# The API of the active mock kernel, which hera uses instead of the kernel's
# tools:xeus-r. Mocks nest: each restores the one before it.
mock_kernel_state <- new.env(parent = emptyenv())
mock_kernel_api_env <- function() mock_kernel_state$api

# The functions of the kernel's API that the mock provides.
mock_kernel_api <- function(kernel, capabilities, xeusr) {
  api <- list(
    info = function() list(xeusr = xeusr, capabilities = capabilities)
  )
  publish_data <- function(type, data, metadata, id = NULL) {
    output <- list(
      type = type,
      data = mock_json(mock_json_object(data)),
      metadata = mock_json(mock_json_object(metadata))
    )
    output$id <- id
    kernel$publish(output)
    invisible(NULL)
  }
  if ("display" %in% capabilities) {
    api$display_data <- function(data = NULL, metadata = NULL) {
      publish_data("display_data", data, metadata)
    }
  }
  if ("display_id" %in% capabilities) {
    api$display_data_with_id <- function(id, data = NULL, metadata = NULL) {
      publish_data("display_data", data, metadata, id)
    }
    api$update_display_data <- function(id, data = NULL, metadata = NULL) {
      publish_data("update_display_data", data, metadata, id)
    }
  }
  if ("clear_output" %in% capabilities) {
    api$clear_output <- function(wait = FALSE) {
      kernel$publish(list(type = "clear_output", wait = isTRUE(wait)))
      invisible(NULL)
    }
  }
  if ("error_data" %in% capabilities) {
    api$error_data <- function(cnd) mock_error_data(cnd)
  }
  if ("text_plain" %in% capabilities) {
    # The kernel's text: what print() writes, except for htmlwidgets,
    # which say that jupyter.htmlwidgets is missing.
    api$text_plain <- function(x) {
      if (inherits(x, "htmlwidget")) {
        return("HTML widget requires the jupyter.htmlwidgets package.")
      }
      paste(utils::capture.output(print(x)), collapse = "\n")
    }
  }
  if ("comm" %in% capabilities) {
    api$comm_manager <- function() kernel$comm_manager
  }
  if ("cell_options" %in% capabilities) {
    api$cell_options <- function(...) kernel$cell_options(...)
  }
  if ("frontend_capabilities" %in% capabilities) {
    api$frontend_capabilities <- function() kernel$frontends()
    api$frontend_on_announce <- function(handler) {
      kernel$frontend_on_announce(handler)
    }
  }
  if ("parent_header" %in% capabilities) {
    api$parent_header <- function() kernel$parent_header()
    api$with_parent_header <- function(header, code) {
      kernel$with_parent_header(header, code)
    }
  }
  if ("log" %in% capabilities) {
    api$log <- function(level, message) kernel$log(level, message)
    api$log_enabled <- function(level) TRUE
  }
  if ("uncaught_error" %in% capabilities) {
    api$on_uncaught_error <- function(handler) {
      kernel$on_uncaught_error(handler)
    }
  }
  if ("browser_prompt" %in% capabilities) {
    api$on_browser_prompt <- function(handler) {
      kernel$on_browser_prompt(handler)
    }
  }
  if ("complete_request" %in% capabilities) {
    api$on_complete_request <- function(handler) {
      kernel$on_complete_request(handler)
    }
  }
  if ("inspect_request" %in% capabilities) {
    api$on_inspect_request <- function(handler) {
      kernel$on_inspect_request(handler)
    }
  }
  api
}

mock_kernel_new <- function() {
  kernel <- new.env(parent = emptyenv())
  outputs <- list()
  comms <- list()
  sent <- list()
  targets <- list()
  restore <- list()
  count <- 0L
  # Ids from a counter, so that the mock does not change the random seed.
  next_id <- function(prefix) {
    count <<- count + 1L
    sprintf("%s%028d", prefix, count)
  }

  # Frontend connections and what they announced, and the handlers of
  # announcements, in the order they were registered.
  frontends <- stats::setNames(list(), character())
  announce_handlers <- list()

  kernel$frontends <- function() frontends
  kernel$frontend_on_announce <- function(handler) {
    key <- next_id("h4nd")
    announce_handlers[[key]] <<- handler
    invisible(function() {
      announce_handlers[[key]] <<- NULL
      invisible(NULL)
    })
  }
  kernel$frontend_announce <- function(
    capabilities = list(),
    connection = NULL
  ) {
    if (is.null(connection)) {
      connection <- next_id("fr0n")
    }
    # Parsed from JSON as the kernel parses it.
    capabilities <- jsonlite::fromJSON(mock_json_object(capabilities))
    frontends[[connection]] <<- capabilities
    for (handler in announce_handlers) {
      tryCatch(
        handler(capabilities, connection),
        error = function(cnd) {
          cli::cli_warn(
            "A frontend capabilities handler failed: {conditionMessage(cnd)}"
          )
        }
      )
    }
    invisible(connection)
  }
  # Handlers of uncaught errors, in the order they were registered.
  error_handlers <- list()
  kernel$on_uncaught_error <- function(handler) {
    key <- next_id("3rr0")
    error_handlers[[key]] <<- handler
    invisible(function() {
      error_handlers[[key]] <<- NULL
      invisible(NULL)
    })
  }
  kernel$uncaught_error <- function(condition) {
    mock_call_handlers(error_handlers, list(condition), "An uncaught error")
  }

  # Handlers of browser prompts, in the order they were registered.
  browser_handlers <- list()
  kernel$on_browser_prompt <- function(handler) {
    key <- next_id("br0w")
    browser_handlers[[key]] <<- handler
    invisible(function() {
      browser_handlers[[key]] <<- NULL
      invisible(NULL)
    })
  }
  kernel$browser_prompt <- function(frames = list()) {
    mock_call_handlers(browser_handlers, list(frames), "A browser prompt")
  }

  # Handlers of the requests about code: the last registered is asked first.
  complete_handlers <- list()
  kernel$on_complete_request <- function(handler) {
    key <- next_id("c0de")
    complete_handlers[[key]] <<- handler
    invisible(function() {
      complete_handlers[[key]] <<- NULL
      invisible(NULL)
    })
  }
  kernel$complete <- function(code, cursor_pos = nchar(code)) {
    mock_ask_handlers(
      complete_handlers,
      list(code, as.integer(cursor_pos)),
      "A complete_request"
    )
  }
  inspect_handlers <- list()
  kernel$on_inspect_request <- function(handler) {
    key <- next_id("1n5p")
    inspect_handlers[[key]] <<- handler
    invisible(function() {
      inspect_handlers[[key]] <<- NULL
      invisible(NULL)
    })
  }
  kernel$inspect <- function(
    code,
    cursor_pos = nchar(code),
    detail_level = 0L
  ) {
    mock_ask_handlers(
      inspect_handlers,
      list(code, as.integer(cursor_pos), as.integer(detail_level)),
      "An inspect_request"
    )
  }

  kernel$frontend_disconnect <- function(connection) {
    frontends[[connection]] <<- NULL
    invisible(NULL)
  }

  kernel$publish <- function(output) {
    outputs[[length(outputs) + 1L]] <<- output
  }
  kernel$outputs <- function() outputs

  # What was written to the kernel's log, in order.
  logs <- list()
  kernel$log <- function(level, message) {
    logs[[length(logs) + 1L]] <<- list(
      level = level,
      message = paste(message, collapse = "\n")
    )
    invisible(TRUE)
  }
  kernel$logs <- function() logs

  kernel$cell_options <- function(...) {
    old <- options(...)
    restore[[length(restore) + 1L]] <<- old
    invisible(old)
  }
  kernel$end_cell <- function() {
    for (old in rev(restore)) {
      options(old)
    }
    restore <<- list()
    invisible(kernel)
  }

  # R sends a message through a comm. As in the kernel, a comm closed by
  # either side is closed for good: closing it again does nothing, and
  # opening it or sending on it is an error.
  record <- function(comm, type, data, metadata, buffers) {
    stopifnot(is.list(buffers), all(vapply(buffers, is.raw, logical(1))))
    if (comm$closed) {
      if (identical(type, "close")) {
        return(invisible(NULL))
      }
      action <- if (identical(type, "open")) "open" else "send a message on"
      cli::cli_abort(
        "Can't {action} comm {.val {comm$id}}: it is closed.",
        class = "xeusr_comm_closed",
        call = rlang::caller_env()
      )
    }
    id <- comm$id
    sent[[id]][[length(sent[[id]]) + 1L]] <<- list(
      type = type,
      # Without data, the kernel sends {}, not null.
      data = mock_json(
        if (is.null(data)) {
          mock_json_object(data)
        } else {
          mock_to_json(data, null = "null")
        }
      ),
      metadata = mock_json(mock_json_object(metadata)),
      buffers = buffers
    )
    if (identical(type, "close")) {
      comm$closed <- TRUE
    }
    invisible(NULL)
  }

  new_comm <- function(target_name, description = "") {
    comm <- mock_comm(next_id("c0mm"), target_name, description, record)
    comms[[comm$id]] <<- comm
    sent[[comm$id]] <<- list()
    comm
  }

  kernel$comm_manager <- new.env(parent = emptyenv())
  kernel$comm_manager$register_comm_target <- function(
    target_name,
    callback = function(comm, message) {}
  ) {
    targets[[target_name]] <<- callback
    invisible(NULL)
  }
  kernel$comm_manager$unregister_comm_target <- function(target_name) {
    targets[[target_name]] <<- NULL
    invisible(NULL)
  }
  kernel$comm_manager$new_comm <- function(target_name, description = "") {
    if (is.null(targets[[target_name]])) {
      kernel$comm_manager$register_comm_target(target_name)
    }
    new_comm(target_name, description)
  }
  kernel$comm_manager$get_comm_info <- function(target_name = NULL) {
    open <- Filter(
      function(comm) {
        !comm$closed &&
          (is.null(target_name) || identical(comm$target_name, target_name))
      },
      comms
    )
    lapply(open, function(comm) c(target_name = comm$target_name))
  }

  # The request being handled: the cell's, or the comm message a handler was
  # called for.
  parent_header <- list(
    msg_id = sprintf("3xec%028d", 0L),
    msg_type = "execute_request"
  )
  kernel$parent_header <- function() parent_header
  kernel$with_parent_header <- function(header, code) {
    previous <- parent_header
    parent_header <<- header
    on.exit(parent_header <<- previous)
    force(code)
  }
  handle <- function(handler, message, type = "comm_msg") {
    message$header$msg_type <- type
    previous <- parent_header
    parent_header <<- message$header
    on.exit(parent_header <<- previous)
    handler(message)
  }

  kernel$comms <- function(target_name = NULL) {
    if (is.null(target_name)) {
      return(unname(comms))
    }
    unname(Filter(
      function(comm) identical(comm$target_name, target_name),
      comms
    ))
  }
  kernel$sent <- function(comm) {
    sent[[mock_comm_id(comm)]]
  }

  kernel$frontend_open <- function(target_name, data = NULL, metadata = NULL) {
    callback <- targets[[target_name]]
    if (is.null(callback)) {
      cli::cli_abort("No comm target {.val {target_name}} is registered.")
    }
    comm <- new_comm(target_name)
    handle(
      function(message) callback(comm, message),
      mock_message(comm, next_id("0msg"), data, metadata),
      type = "comm_open"
    )
    invisible(comm)
  }
  kernel$frontend_send <- function(
    comm,
    data = NULL,
    metadata = NULL,
    buffers = list()
  ) {
    comm <- comms[[mock_comm_id(comm)]]
    if (!is.null(comm$message_handler)) {
      handle(
        comm$message_handler,
        mock_message(comm, next_id("0msg"), data, metadata, buffers)
      )
    }
    invisible(NULL)
  }
  kernel$frontend_close <- function(comm, data = NULL, metadata = NULL) {
    comm <- comms[[mock_comm_id(comm)]]
    # The kernel no longer knows a closed comm, and ignores closing it again.
    if (comm$closed) {
      return(invisible(NULL))
    }
    comm$closed <- TRUE
    if (!is.null(comm$close_handler)) {
      handle(
        comm$close_handler,
        mock_message(comm, next_id("0msg"), data, metadata),
        type = "comm_close"
      )
    }
    invisible(NULL)
  }

  structure(kernel, class = "hera_mock_kernel")
}

mock_comm_id <- function(comm) {
  id <- if (is.environment(comm)) comm$id else comm
  if (!rlang::is_string(id)) {
    cli::cli_abort("{.arg comm} must be a comm of the mock kernel.")
  }
  id
}

# A comm, with the interface of the kernel's comms (see ?comms).
mock_comm <- function(id, target_name, description, record) {
  comm <- new.env(parent = emptyenv())
  comm$id <- id
  comm$target_name <- target_name
  comm$description <- description
  comm$closed <- FALSE
  comm$message_handler <- NULL
  comm$close_handler <- NULL
  comm$open <- function(data = NULL, metadata = NULL, buffers = list()) {
    record(comm, "open", data, metadata, buffers)
  }
  comm$send <- function(data = NULL, metadata = NULL, buffers = list()) {
    record(comm, "send", data, metadata, buffers)
  }
  comm$close <- function(data = NULL, metadata = NULL, buffers = list()) {
    record(comm, "close", data, metadata, buffers)
  }
  comm$on_message <- function(handler) {
    comm$message_handler <- handler
    invisible(NULL)
  }
  comm$on_close <- function(handler) {
    comm$close_handler <- handler
    invisible(NULL)
  }
  structure(comm, class = "hera_mock_comm")
}

# A message from the frontend, parsed as the kernel parses it.
mock_message <- function(comm, id, data, metadata = NULL, buffers = list()) {
  content <- list(comm_id = comm$id, data = data)
  if (!is.null(comm$target_name)) {
    content$target_name <- comm$target_name
  }
  message <- new.env(parent = emptyenv())
  message$content <- jsonlite::fromJSON(mock_to_json(content, null = "null"))
  message$header <- list(msg_id = id, msg_type = "comm_msg")
  message$parent_header <- mock_json_parse("{}")
  message$metadata <- jsonlite::fromJSON(mock_json_object(metadata))
  message$buffers <- buffers
  structure(message, class = "hera_mock_message")
}

# JSON as the kernel writes it.
mock_to_json <- function(x, ...) {
  jsonlite::toJSON(x, auto_unbox = TRUE, digits = NA, na = "null", ...)
}
mock_json_object <- function(x) {
  if (!length(x)) {
    x <- stats::setNames(list(), character())
  }
  mock_to_json(x)
}
mock_json_parse <- function(json) {
  jsonlite::fromJSON(json, simplifyVector = FALSE)
}
# Data as a frontend receives it.
mock_json <- function(json) mock_json_parse(json)

#' @export
print.hera_mock_kernel <- function(x, ...) {
  cat(
    cli::format_inline(
      "<mock xeus-r kernel: {length(x$outputs())} output{?s}, {length(x$comms())} comm{?s}>"
    ),
    "\n",
    sep = ""
  )
  invisible(x)
}

#' @export
print.hera_mock_comm <- function(x, ...) {
  description <- if (identical(x$description, "")) {
    ""
  } else {
    cli::format_inline(" description='{x$description}'")
  }
  cat(
    cli::format_inline(
      "<Comm id={x$id} target_name='{x$target_name}'{description}>"
    ),
    "\n",
    sep = ""
  )
  invisible(x)
}

#' @export
print.hera_mock_message <- function(x, ...) {
  for (field in c("content", "header", "parent_header", "metadata")) {
    print(cli::rule(paste0("$", field)))
    utils::str(x[[field]])
  }
  invisible(x)
}

# A simplified version 1 of the kernel's error data: the error and its
# causes, without cli's markup, frames or locations.
mock_error_data <- function(cnd) {
  conditions <- list()
  current <- cnd
  while (inherits(current, "condition")) {
    call <- conditionCall(current)
    message <- cli::ansi_strip(conditionMessage(current))
    conditions[[length(conditions) + 1L]] <- list(
      class = I(class(current)),
      call = if (is.call(call)) paste(deparse(call), collapse = "\n") else NULL,
      location = NULL,
      message = list(list(text = message)),
      bullets = list(),
      footer = list()
    )
    current <- if (inherits(current, "rlang_error")) current$parent else NULL
  }

  list(
    version = 1L,
    ename = class(cnd)[[1L]],
    evalue = cli::ansi_strip(conditionMessage(cnd)),
    conditions = conditions,
    frames = list(),
    frames_omitted = 0L
  )
}

# Calls each of `handlers` with `args`, as the kernel does: one that fails
# doesn't stop the others. Failures are warned about once every handler has
# run, as a warning can be an error (`options(warn = 2)`) and stop the others.
# Calls each handler with `args`, so that it can only observe, as the kernel
# does: an error in it, or a jump to the abort restart, stops there, and the
# others run. What failed is a warning, once they all ran, where the kernel
# logs it. Unlike the kernel, which hides them, the restarts that the test
# establishes are available to the handlers.
mock_call_handlers <- function(handlers, args, what) {
  failures <- character()
  for (handler in handlers) {
    withRestarts(
      tryCatch(
        do.call(handler, args),
        error = function(cnd) {
          failures <<- c(
            failures,
            sprintf("%s handler failed: %s", what, conditionMessage(cnd))
          )
        }
      ),
      abort = function() {
        failures <<- c(failures, sprintf("%s handler did not return", what))
      }
    )
  }
  for (failure in failures) {
    cli::cli_warn("{failure}")
  }
  invisible(NULL)
}

# Asks the handlers of a request, the last registered first, until one
# answers.
mock_ask_handlers <- function(handlers, args, what) {
  for (handler in rev(handlers)) {
    answer <- NULL
    mock_call_handlers(
      list(function() answer <<- do.call(handler, args)),
      list(),
      what
    )
    if (!is.null(answer)) {
      return(answer)
    }
  }
  NULL
}
