test_that("is_xeusr() is FALSE outside a kernel", {
  expect_false(is_xeusr())
})

test_that("is_xeusr() is TRUE in a kernel that provides the API", {
  local_xeusr()
  expect_true(is_xeusr())
})

test_that("kernel API functions are found by name", {
  local_xeusr(echo = function(x) x)

  expect_identical(xeusr_api("echo")("hi"), "hi")
  expect_true(xeusr_has_capability("echo"))
  expect_false(xeusr_has_capability("comm"))
})

test_that("calling the kernel outside a kernel is an error naming the caller", {
  f <- function() xeusr_api("echo")

  expect_error(f(), class = "hera_xeusr_unavailable")
  expect_snapshot(f(), error = TRUE)
})

test_that("a xeus-r kernel without the API is too old", {
  local_mocked_bindings(xeusr_embedded = function() TRUE)
  f <- function() xeusr_api("echo")

  expect_false(is_xeusr())
  expect_error(f(), class = "hera_xeusr_unsupported")
  expect_snapshot(f(), error = TRUE)
})

test_that("hera reads the elements of the kernel's info it knows", {
  local_xeusr(echo = function(x) x)
  info <- .xr.api.info
  assign(
    ".xr.api.info",
    function() c(info(), list(future = "ignored")),
    envir = as.environment("tools:xeus-r")
  )

  expect_true(is_xeusr())
  expect_identical(xeusr_api("echo")("hi"), "hi")
})

test_that("an unknown kernel version is left out of errors", {
  local_xeusr(xeusr = NA_character_, capabilities = character())

  expect_snapshot(xeusr_api("display_data", "display"), error = TRUE)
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

test_that("a missing known capability names the xeus-r release with it", {
  local_xeusr(display_data = function(...) NULL, capabilities = character())
  f <- function() xeusr_api("display_data", "display")

  expect_snapshot(f(), error = TRUE)
})

test_that("xeusr_capabilities() lists what hera knows and the kernel has", {
  caps <- xeusr_capabilities()

  expect_named(
    caps,
    c("capability", "description", "functions", "xeusr", "available")
  )
  expect_setequal(
    caps$capability,
    c("display", "clear_output", "text_plain", "comm", "cell_options")
  )
  expect_false(any(caps$available))
})

test_that("xeusr_capabilities() shows the kernel's capabilities", {
  local_xeusr(capabilities = c("display", "comm", "future_thing"))
  caps <- xeusr_capabilities()

  expect_identical(
    caps$capability[caps$available],
    c("display", "comm", "future_thing")
  )
  unknown <- caps[caps$capability == "future_thing", ]
  expect_true(is.na(unknown$xeusr))
  expect_true(is.na(unknown$functions))
})

test_that("xeusr_has_capability() tests one capability of the kernel", {
  expect_false(xeusr_has_capability("comm"))

  local_xeusr(capabilities = c("display", "comm"))
  expect_true(xeusr_has_capability("comm"))
  expect_false(xeusr_has_capability("cell_options"))
  expect_false(xeusr_has_capability("unknown"))
})

test_that("xeusr_has_capability() takes one capability name", {
  expect_snapshot(xeusr_has_capability(c("a", "b")), error = TRUE)
  expect_error(xeusr_has_capability(NA_character_))
  expect_error(xeusr_has_capability(""))
})
