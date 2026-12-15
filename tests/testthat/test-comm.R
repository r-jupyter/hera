# A mocked comm manager, recording the calls hera makes.
mock_comm_manager <- function() {
  calls <- list()
  record <- function(method) {
    force(method)
    function(...) {
      calls[[length(calls) + 1L]] <<- c(list(method), list(...))
      structure(list(method = method), class = "mock_comm")
    }
  }

  manager <- new.env()
  for (method in c(
    "register_comm_target",
    "unregister_comm_target",
    "new_comm",
    "get_comm_info"
  )) {
    manager[[method]] <- record(method)
  }
  manager$calls <- function() calls
  manager
}

test_that("CommManager is the kernel's comm manager", {
  manager <- mock_comm_manager()
  local_xeusr(comm_manager = function() manager, capabilities = "comm")

  expect_identical(CommManager, manager)
  expect_identical(hera::CommManager, manager)
})

test_that("CommManager is NULL outside a kernel", {
  expect_null(CommManager)
  expect_null(hera::CommManager)
})

test_that("comm functions forward to the comm manager", {
  manager <- mock_comm_manager()
  local_xeusr(comm_manager = function() manager, capabilities = "comm")
  callback <- function(comm, message) NULL

  expect_null(register_comm_target("echo", callback))
  comm <- new_comm("echo", description = "a comm")
  get_comm_info("echo")
  expect_null(unregister_comm_target("echo"))

  expect_s3_class(comm, "mock_comm")
  expect_identical(
    manager$calls(),
    list(
      list("register_comm_target", "echo", callback),
      list("new_comm", "echo", "a comm"),
      list("get_comm_info", "echo"),
      list("unregister_comm_target", "echo")
    )
  )
})

test_that("comm functions are an error outside a kernel", {
  expect_snapshot(new_comm("echo"), error = TRUE)
  expect_error(register_comm_target("echo"), class = "hera_xeusr_unavailable")
})

test_that("comm functions are an error in a kernel without comms", {
  local_xeusr(capabilities = character())

  expect_error(new_comm("echo"), class = "hera_xeusr_unsupported")
  expect_null(CommManager)
})
