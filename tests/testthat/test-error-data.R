test_that("error_data() forwards the condition to the kernel", {
  local_mock_kernel()
  cnd <- simpleError("boom", call = quote(f(x)))

  data <- error_data(cnd)

  expect_identical(data$version, 1L)
  expect_identical(data$ename, "simpleError")
  expect_identical(data$evalue, "boom")
  expect_identical(data$conditions[[1]]$call, "f(x)")
  expect_identical(data$conditions[[1]]$message, list(list(text = "boom")))
})

test_that("the mock gives the causes of rlang errors", {
  local_mock_kernel()
  cnd <- tryCatch(
    rlang::abort("outer", parent = simpleError("inner")),
    error = identity
  )

  data <- error_data(cnd)

  expect_length(data$conditions, 2)
  expect_identical(data$conditions[[2]]$message, list(list(text = "inner")))
})

test_that("from a handler of uncaught errors, the kernel's data", {
  kernel <- local_mock_kernel()
  seen <- NULL
  on_uncaught_error(function(cnd) seen <<- error_data(cnd))

  kernel$uncaught_error(simpleError("boom"))

  expect_identical(seen$evalue, "boom")
})

test_that("error_data() needs a condition", {
  local_mock_kernel()
  expect_snapshot(error_data("boom"), error = TRUE)
})

test_that("error_data() needs the capability", {
  expect_error(
    error_data(simpleError("boom")),
    class = "hera_xeusr_unavailable"
  )

  local_mock_kernel(capabilities = "display")
  expect_snapshot(error_data(simpleError("boom")), error = TRUE)
})
