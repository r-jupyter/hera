test_that("hera's functions run in the mock kernel", {
  kernel <- local_mock_kernel()

  expect_true(is_xeusr())
  expect_true(all(xeusr_capabilities()$available))
  expect_s3_class(kernel, "hera_mock_kernel")
})

test_that("the mock goes away when the test's scope ends", {
  local({
    local_mock_kernel()
    expect_true(is_xeusr())
  })
  expect_false(is_xeusr())
})

test_that("mocks nest, and come before the kernel's API", {
  local_xeusr(xeusr = "0.13.0")
  local({
    local_mock_kernel(capabilities = "display")
    expect_identical(xeusr_capabilities()$available[1:2], c(TRUE, FALSE))
    local({
      local_mock_kernel()
      expect_true(xeusr_has_capability("comm"))
    })
    expect_false(xeusr_has_capability("comm"))
  })
  expect_identical(xeusr_kernel_version(), "0.13.0")
})

test_that("display data is recorded as a frontend receives it", {
  kernel <- local_mock_kernel()

  display(1:3)
  display_data(list(
    "text/plain" = "x",
    "application/json" = list(a = 1L, b = NULL)
  ))
  clear_output(wait = TRUE)

  outputs <- kernel$outputs()
  expect_length(outputs, 3)
  expect_identical(outputs[[1]]$type, "display_data")
  expect_identical(outputs[[1]]$data[["text/plain"]], "[1] 1 2 3")
  expect_identical(outputs[[1]]$metadata, setNames(list(), character()))
  expect_identical(
    outputs[[2]]$data[["application/json"]],
    list(a = 1L, b = setNames(list(), character()))
  )
  expect_identical(outputs[[3]], list(type = "clear_output", wait = TRUE))
})

test_that("R and the frontend exchange messages through comms", {
  kernel <- local_mock_kernel()
  received <- NULL
  closed <- NULL
  comm_register_target("echo", function(comm, message) {
    received <<- message$content$data
    comm$on_message(function(message) comm$send(message$content$data))
    comm$on_close(function(message) closed <<- message$content$data)
  })

  comm <- kernel$frontend_open("echo", data = list(hello = "world"))
  expect_identical(received, list(hello = "world"))
  expect_identical(comm$target_name, "echo")
  expect_identical(
    comm_info("echo"),
    setNames(list(c(target_name = "echo")), comm$id)
  )

  kernel$frontend_send(comm, list(x = 1:3))
  kernel$frontend_close(comm, list(bye = TRUE))

  sent <- kernel$sent(comm)
  expect_identical(vapply(sent, `[[`, "", "type"), "send")
  expect_identical(sent[[1]]$data, list(x = list(1L, 2L, 3L)))
  expect_identical(closed, list(bye = TRUE))
  expect_length(comm_info("echo"), 0)
})

test_that("a comm the frontend closes is closed for R", {
  kernel <- local_mock_kernel()
  closes <- 0L
  comm_register_target("echo", function(comm, message) {
    comm$on_close(function(message) closes <<- closes + 1L)
  })
  comm <- kernel$frontend_open("echo")

  kernel$frontend_close(comm)
  kernel$frontend_close(comm)
  expect_identical(closes, 1L)

  expect_error(comm$send(list(a = 1)), class = "xeusr_comm_closed")
  expect_no_error(comm$close())
  expect_length(kernel$sent(comm), 0)
})

test_that("a comm R closes is closed for good", {
  kernel <- local_mock_kernel()
  comm <- comm_new("widget")
  comm$open()
  comm$close()

  expect_length(comm_info("widget"), 0)
  expect_no_error(comm$close())
  expect_error(comm$open(), class = "xeusr_comm_closed")
  expect_snapshot(error = TRUE, comm$send(list(a = 1)))
  expect_identical(
    vapply(kernel$sent(comm), `[[`, "", "type"),
    c("open", "close")
  )
})

test_that("comms that R creates are recorded with what R sends", {
  kernel <- local_mock_kernel()

  comm <- comm_new("widget", description = "a widget")
  comm$open(data = list(version = 1L), buffers = list(as.raw(1:3)))
  comm$close()

  expect_identical(kernel$comms("widget"), list(comm))
  expect_identical(kernel$comms("other"), list())
  sent <- kernel$sent(comm)
  expect_identical(sent[[1]]$type, "open")
  expect_identical(sent[[1]]$data, list(version = 1L))
  expect_identical(sent[[1]]$buffers, list(as.raw(1:3)))
  expect_identical(sent[[2]]$type, "close")
  expect_identical(sent[[2]]$data, structure(list(), names = character()))
  expect_error(comm$send(buffers = list("not raw")))
  expect_snapshot(print(comm))
})

test_that("comm messages without data have an empty object, as in the kernel", {
  kernel <- local_mock_kernel()
  empty <- structure(list(), names = character())

  comm <- comm_new("widget")
  comm$open()
  comm$send()
  comm$send(list(a = NULL))
  comm$close()

  sent <- kernel$sent(comm)
  expect_identical(sent[[1]]$data, empty)
  expect_identical(sent[[2]]$data, empty)
  expect_identical(sent[[3]]$data, list(a = NULL))
  expect_identical(sent[[4]]$data, empty)
})

test_that("the frontend cannot open a comm to an unknown target", {
  kernel <- local_mock_kernel()
  expect_snapshot(kernel$frontend_open("nowhere"), error = TRUE)
})

test_that("cell options last until the cell ends", {
  kernel <- local_mock_kernel()
  withr::local_options(hera.test.option = "before")

  old <- cell_options(hera.test.option = "during")
  expect_identical(old, list(hera.test.option = "before"))
  expect_identical(getOption("hera.test.option"), "during")

  kernel$end_cell()
  expect_identical(getOption("hera.test.option"), "before")
})

test_that("cell options are restored when the mock goes away", {
  withr::local_options(hera.test.option = "before")
  local({
    local_mock_kernel()
    cell_options(hera.test.option = "during")
  })
  expect_identical(getOption("hera.test.option"), "before")
})

test_that("fewer capabilities simulate an older or partial kernel", {
  local_mock_kernel(capabilities = c("display", "text_plain"), xeusr = "1.0.0")

  expect_true(xeusr_has_capability("display"))
  expect_false(xeusr_has_capability("comm"))
  expect_null(CommManager)
  expect_error(comm_new("echo"), class = "hera_xeusr_unsupported")
})

test_that("unknown capabilities are an error", {
  expect_snapshot(local_mock_kernel(capabilities = "teleport"), error = TRUE)
})

test_that("the mock does not change the random seed", {
  set.seed(1)
  expected <- runif(1)
  set.seed(1)
  local({
    kernel <- local_mock_kernel()
    comm_register_target("echo", function(comm, message) NULL)
    kernel$frontend_open("echo")
    comm_new("echo")
  })
  expect_identical(runif(1), expected)
})
