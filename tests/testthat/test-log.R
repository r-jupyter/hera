test_that("messages go to the kernel's log, interpolated, without styles", {
  kernel <- local_mock_kernel()
  n <- 3L

  expect_true(xeusr_log("Registered {.val {n}} targets."))
  expect_true(xeusr_log(
    "Can't reach {.url https://example.com}",
    level = "warning"
  ))

  expect_identical(
    kernel$logs(),
    list(
      list(level = "info", message = "Registered 3 targets."),
      list(level = "warning", message = "Can't reach <https://example.com>")
    )
  )
})

test_that("messages above the kernel's level are not built", {
  written <- list()
  local_xeusr(
    log = function(level, message) {
      written[[length(written) + 1L]] <<- list(level, message)
      invisible(TRUE)
    },
    log_enabled = function(level) level %in% c("error", "warning"),
    capabilities = "log"
  )
  built <- FALSE

  expect_false(xeusr_log("{built <- TRUE}", level = "debug"))
  expect_true(xeusr_log("kept", level = "error"))

  expect_false(built)
  expect_identical(written, list(list("error", "kept")))
})

test_that("nothing is written outside a kernel, or without the capability", {
  built <- FALSE
  expect_false(xeusr_log("{built <- TRUE}"))

  local_mock_kernel(capabilities = "display")
  expect_false(xeusr_log("{built <- TRUE}"))

  expect_false(built)
})

test_that("levels are checked", {
  local_mock_kernel()
  expect_snapshot(xeusr_log("message", level = "verbose"), error = TRUE)
})
