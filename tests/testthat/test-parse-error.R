test_that("handlers get the condition and the code, in order", {
  kernel <- local_mock_kernel()
  seen <- list()
  on_cell_parse_error(function(cnd, code) {
    seen <<- c(seen, list(list("a", cnd, code)))
  })
  stop_b <- on_cell_parse_error(function(cnd, code) seen <<- c(seen, list("b")))

  cnd <- simpleError("unexpected '*'")
  kernel$cell_parse_error(cnd, "1 +* 2")
  stop_b()
  stop_b()
  kernel$cell_parse_error(cnd, "f(")

  expect_identical(
    seen,
    list(list("a", cnd, "1 +* 2"), "b", list("a", cnd, "f("))
  )
})

test_that("what a handler displays is in the cell's output", {
  kernel <- local_mock_kernel()
  on_cell_parse_error(function(cnd, code) {
    display_data(list("text/plain" = "Fix"))
  })

  kernel$cell_parse_error(simpleError("unexpected"), "1 +* 2")

  expect_identical(kernel$outputs()[[1]]$data, list("text/plain" = "Fix"))
})

test_that("a failing handler is a warning, and the others run", {
  withr::local_options(warn = 2)
  kernel <- local_mock_kernel()
  called <- FALSE
  on_cell_parse_error(function(cnd, code) stop("boom"))
  on_cell_parse_error(function(cnd, code) called <<- TRUE)

  expect_error(kernel$cell_parse_error(simpleError("x"), "x"), "boom")
  expect_true(called)
})

test_that("without the capability, or a kernel, handlers are never called", {
  stop_handler <- on_cell_parse_error(function(cnd, code) NULL)
  expect_null(stop_handler())

  local_mock_kernel(capabilities = "display")
  stop_handler <- on_cell_parse_error(function(cnd, code) NULL)
  expect_null(stop_handler())
})

test_that("the handler must be a function", {
  expect_snapshot(on_cell_parse_error("stop"), error = TRUE)
})
