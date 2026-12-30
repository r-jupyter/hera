test_that("the last handler is asked first, and NULL leaves it to the others", {
  kernel <- local_mock_kernel()
  answer <- function(x) list(matches = x, cursor_start = 0L, cursor_end = 3L)
  on_complete_request(function(code, cursor_pos) answer("first"))
  stop_last <- on_complete_request(function(code, cursor_pos) {
    if (cursor_pos == 3L) answer("last")
  })

  expect_identical(kernel$complete("abc")$matches, "last")
  expect_identical(kernel$complete("abc", 1)$matches, "first")
  stop_last()
  stop_last()
  expect_identical(kernel$complete("abc")$matches, "first")
})

test_that("an inspect handler gets the detail level", {
  kernel <- local_mock_kernel()
  expect_null(kernel$inspect("x"))

  on_inspect_request(function(code, cursor_pos, detail_level) {
    list(data = list("text/plain" = paste(code, cursor_pos, detail_level)))
  })
  expect_identical(kernel$inspect("x")$data[[1]], "x 1 0")
  expect_identical(kernel$inspect("x", detail_level = 1)$data[[1]], "x 1 1")
})

test_that("a failing handler is a warning, and the next one is asked", {
  kernel <- local_mock_kernel()
  on_inspect_request(function(code, cursor_pos, detail_level) {
    list(data = list("text/plain" = "found"))
  })
  on_inspect_request(function(code, cursor_pos, detail_level) stop("boom"))

  expect_warning(answer <- kernel$inspect("x"), "boom")
  expect_identical(answer$data[[1]], "found")
})

test_that("without the capabilities, or a kernel, handlers are never called", {
  expect_null(on_complete_request(function(code, cursor_pos) NULL)())

  local_mock_kernel(capabilities = "display")
  expect_null(on_inspect_request(function(...) NULL)())
})

test_that("the handler must be a function", {
  expect_snapshot(on_complete_request("rnorm"), error = TRUE)
  expect_snapshot(on_inspect_request(NULL), error = TRUE)
})
