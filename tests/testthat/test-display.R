# A mocked kernel that records the data it is asked to display.
local_display_kernel <- function(env = parent.frame()) {
  sent <- new.env()
  sent$displayed <- list()
  sent$cleared <- list()

  local_xeusr(
    display_data = function(data, metadata) {
      sent$displayed[[length(sent$displayed) + 1L]] <- list(
        data = data,
        metadata = metadata
      )
    },
    clear_output = function(wait) {
      sent$cleared[[length(sent$cleared) + 1L]] <- wait
    },
    capabilities = c("display", "clear_output"),
    env = env
  )

  sent
}

test_that("display() publishes the object's MIME bundle", {
  sent <- local_display_kernel()

  expect_invisible(display(letters[1:3], note = "displayed"))

  expect_length(sent$displayed, 1L)
  expect_identical(
    sent$displayed[[1L]]$data[["text/plain"]],
    '[1] "a" "b" "c"'
  )
  expect_identical(sent$displayed[[1L]]$metadata$note, "displayed")
})

test_that("display() splices metadata", {
  sent <- local_display_kernel()
  display(letters[1:3], !!!list(note = "displayed"), other = 1)

  metadata <- sent$displayed[[1L]]$metadata
  expect_identical(metadata$note, "displayed")
  expect_identical(metadata$other, 1)
})

test_that("display() uses methods registered for the object's class", {
  sent <- local_display_kernel()
  x <- structure(1, class = "hera_test_shown")
  local_mocked_bindings(
    mime_bundle = function(x, mimetypes = mime_types(x), ...) {
      list(data = list("text/html" = "<b>shown</b>"), metadata = list())
    }
  )

  display(x)

  expect_identical(sent$displayed[[1L]]$data[["text/html"]], "<b>shown</b>")
})

test_that("display() prints outside a kernel", {
  expect_output(out <- display(1:3), "[1] 1 2 3", fixed = TRUE)
  expect_identical(out, 1:3)
})

test_that("outside a kernel, a message says what the functions are for", {
  withr::local_options(hera.verbosity = "verbose")

  expect_snapshot({
    display(1:3)
    clear_output()
  })
})

test_that("the message is quiet in non-interactive sessions", {
  withr::local_options(rlang_interactive = FALSE)

  expect_no_message(expect_output(display(1:3)))
  expect_no_message(clear_output())
})

test_that("the message is shown once per session in interactive sessions", {
  withr::local_options(rlang_interactive = TRUE)
  rlang::reset_message_verbosity("hera_outside_kernel_display")

  expect_message(expect_output(display(1:3)), class = "hera_outside_kernel")
  expect_no_message(expect_output(display(1:3)))
})

test_that("hera.verbosity = \"quiet\" silences the message", {
  withr::local_options(rlang_interactive = TRUE, hera.verbosity = "quiet")
  rlang::reset_message_verbosity("hera_outside_kernel_clear_output")

  expect_no_message(clear_output())
})

test_that("display_data() forwards to the kernel", {
  sent <- local_display_kernel()

  expect_null(display_data(list("text/plain" = "hi"), list()))
  expect_identical(sent$displayed[[1L]]$data, list("text/plain" = "hi"))
})

test_that("display_data() is an error outside a kernel", {
  expect_error(
    display_data(list("text/plain" = "hi")),
    class = "hera_xeusr_unavailable"
  )
})

test_that("clear_output() forwards to the kernel, and does nothing outside", {
  expect_null(clear_output())

  sent <- local_display_kernel()
  clear_output(wait = TRUE)
  clear_output()

  expect_identical(sent$cleared, list(TRUE, FALSE))
})
