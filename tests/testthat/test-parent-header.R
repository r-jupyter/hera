test_that("parent_header() is the request being handled", {
  kernel <- local_mock_kernel()
  cell <- parent_header()
  expect_identical(cell$msg_type, "execute_request")

  seen <- list()
  comm_register_target("target", function(comm, message) {
    seen$open <<- list(parent_header(), message$header)
    comm$on_message(function(message) {
      seen$message <<- list(parent_header(), message$header)
    })
    comm$on_close(function(message) {
      seen$close <<- list(parent_header(), message$header)
    })
  })
  comm <- kernel$frontend_open("target")
  kernel$frontend_send(comm)
  kernel$frontend_close(comm)

  expect_identical(seen$open[[1]], seen$open[[2]])
  expect_identical(seen$message[[1]], seen$message[[2]])
  expect_identical(seen$close[[1]], seen$close[[2]])
  expect_identical(seen$open[[1]]$msg_type, "comm_open")
  expect_identical(seen$message[[1]]$msg_type, "comm_msg")
  expect_identical(seen$close[[1]]$msg_type, "comm_close")
  expect_identical(parent_header(), cell)
})

test_that("the request is the cell's again after a handler fails", {
  kernel <- local_mock_kernel()
  cell <- parent_header()
  comm_register_target("target", function(comm, message) {
    comm$on_message(function(message) stop("boom"))
  })
  comm <- kernel$frontend_open("target")
  expect_error(kernel$frontend_send(comm), "boom")
  expect_identical(parent_header(), cell)
})

test_that("parent_header() needs the capability", {
  expect_error(parent_header(), class = "hera_xeusr_unavailable")
  local_mock_kernel(capabilities = "display")
  expect_error(parent_header(), class = "hera_xeusr_unsupported")
})

test_that("with_parent_header() runs code for another request", {
  kernel <- local_mock_kernel()
  cell <- parent_header()
  seen <- NULL
  comm_register_target("target", function(comm, message) {
    value <- with_parent_header(cell, {
      seen$inside <<- parent_header()
      "value"
    })
    seen$value <<- value
    try(with_parent_header(cell, stop("boom")), silent = TRUE)
    seen$after <<- parent_header()
  })
  kernel$frontend_open("target")
  expect_identical(seen$inside, cell)
  expect_identical(seen$value, "value")
  expect_identical(seen$after$msg_type, "comm_open")
})
