test_that("is_xeusr() is FALSE outside a kernel", {
  expect_false(is_xeusr())
})

test_that("is_xeusr() is TRUE in a kernel that provides the API", {
  local_xeusr()
  expect_true(is_xeusr())
})

test_that("is_xeusr() is FALSE with an API older than hera supports", {
  local_xeusr(version = 0L)
  expect_false(is_xeusr())
})

test_that("kernel API functions are found by name", {
  local_xeusr(echo = function(x) x)

  expect_identical(xeusr_api("echo")("hi"), "hi")
  expect_true(xeusr_has("echo"))
  expect_false(xeusr_has("comm"))
})

test_that("calling the kernel outside a kernel is an error naming the caller", {
  f <- function() xeusr_api("echo")

  expect_error(f(), class = "hera_xeusr_unavailable")
  expect_snapshot(f(), error = TRUE)
})

test_that("an old kernel API is an error suggesting to update xeus-r", {
  local_xeusr(echo = function(x) x, version = 0L)
  f <- function() xeusr_api("echo")

  expect_error(f(), class = "hera_xeusr_unsupported")
  expect_snapshot(f(), error = TRUE)
})

test_that("a newer kernel API is not used, even with familiar capabilities", {
  local_xeusr(echo = function(x) x, version = 2L)
  f <- function() xeusr_api("echo")

  expect_false(is_xeusr())
  expect_false(xeusr_has("echo"))
  expect_error(f(), class = "hera_xeusr_unsupported")
  expect_snapshot(f(), error = TRUE)
})

test_that("a malformed kernel API version is not used", {
  local_xeusr(echo = function(x) x, version = NA_integer_)
  expect_false(is_xeusr())

  local_xeusr(echo = function(x) x, version = c(1L, 2L))
  expect_false(is_xeusr())
})

test_that("a missing capability is an error", {
  local_xeusr(echo = function(x) x, capabilities = character())
  f <- function() xeusr_api("echo")

  expect_error(f(), class = "hera_xeusr_unsupported")
  expect_snapshot(f(), error = TRUE)
})

test_that("a capability without its function is an error", {
  local_xeusr(capabilities = "echo")

  expect_error(xeusr_api("echo"), class = "hera_xeusr_unsupported")
})

test_that("kernel API functions are looked up when called", {
  expect_null(xeusr_api_fn("echo"))

  local_xeusr(echo = function(x) x)
  expect_true(is.function(xeusr_api_fn("echo")))
})
