test_that("handlers get the errors that terminate a cell, in order", {
  kernel <- local_mock_kernel()
  seen <- list()
  on_uncaught_error(function(cnd) seen <<- c(seen, list(list("a", cnd))))
  stop_b <- on_uncaught_error(function(cnd) seen <<- c(seen, list("b")))

  cnd <- simpleError("uncaught")
  kernel$uncaught_error(cnd)
  stop_b()
  stop_b()
  kernel$uncaught_error(cnd)

  expect_identical(seen, list(list("a", cnd), "b", list("a", cnd)))
})

test_that("handlers see the stack of the error", {
  kernel <- local_mock_kernel()
  functions <- NULL
  on_uncaught_error(function(cnd) {
    functions <<- lapply(seq_len(sys.nframe()), sys.function)
  })
  failing <- function() stop("deep")

  try(
    withCallingHandlers(failing(), error = kernel$uncaught_error),
    silent = TRUE
  )

  expect_true(any(vapply(functions, identical, logical(1), failing)))
})

test_that("what a handler displays is in the cell's output", {
  kernel <- local_mock_kernel()
  on_uncaught_error(function(cnd) display_data(list("text/plain" = "Fix")))

  kernel$uncaught_error(simpleError("uncaught"))

  expect_identical(kernel$outputs()[[1]]$data, list("text/plain" = "Fix"))
})

test_that("a failing handler is a warning, and the others run", {
  kernel <- local_mock_kernel()
  called <- FALSE
  on_uncaught_error(function(cnd) stop("boom"))
  on_uncaught_error(function(cnd) called <<- TRUE)

  expect_warning(kernel$uncaught_error(simpleError("x")), "boom")
  expect_true(called)
})

test_that("the others run when warnings are errors", {
  withr::local_options(warn = 2)
  kernel <- local_mock_kernel()
  seen <- NULL
  on_uncaught_error(function(cnd) stop("boom"))
  on_uncaught_error(function(cnd) seen <<- cnd)

  cnd <- simpleError("x")
  expect_error(kernel$uncaught_error(cnd), "boom")
  expect_identical(seen, cnd)
})

test_that("without the capability, or a kernel, handlers are never called", {
  stop_handler <- on_uncaught_error(function(cnd) NULL)
  expect_null(stop_handler())

  local_mock_kernel(capabilities = "display")
  stop_handler <- on_uncaught_error(function(cnd) NULL)
  expect_null(stop_handler())
})

test_that("the handler must be a function", {
  expect_snapshot(on_uncaught_error("stop"), error = TRUE)
})

test_that("with class, handlers get only the errors of those classes", {
  kernel <- local_mock_kernel()
  seen <- list()
  on_uncaught_error(
    function(cnd) seen <<- c(seen, list(cnd)),
    class = c("a_error", "b_error")
  )

  a <- errorCondition("a", class = "a_error")
  b <- errorCondition("b", class = "b_error")
  kernel$uncaught_error(a)
  kernel$uncaught_error(simpleError("other"))
  kernel$uncaught_error(b)

  expect_identical(seen, list(a, b))
})

test_that("handlers of a class can be stopped", {
  kernel <- local_mock_kernel()
  called <- FALSE
  stop_handler <- on_uncaught_error(
    function(cnd) called <<- TRUE,
    class = "a_error"
  )

  stop_handler()
  kernel$uncaught_error(errorCondition("a", class = "a_error"))

  expect_false(called)
})

test_that("handlers of a class see the stack of the error", {
  kernel <- local_mock_kernel()
  functions <- NULL
  on_uncaught_error(
    function(cnd) functions <<- lapply(seq_len(sys.nframe()), sys.function),
    class = "simpleError"
  )
  failing <- function() stop("deep")

  try(
    withCallingHandlers(failing(), error = kernel$uncaught_error),
    silent = TRUE
  )

  expect_true(any(vapply(functions, identical, logical(1), failing)))
})

# Errors of code R can't parse, with the fields the kernel gives them.
parse_error <- function(code, line, column, reason, incomplete = FALSE) {
  errorCondition(
    paste0("cell-1.R:", line, ":", column, ": ", reason),
    class = "xeusr_parse_error",
    call = NULL,
    code = code,
    filename = "cell-1.R",
    line = line,
    column = column,
    reason = reason,
    incomplete = incomplete
  )
}

test_that("handlers can ask for the errors of code R can't parse", {
  kernel <- local_mock_kernel()
  seen <- list()
  on_uncaught_error(
    function(condition) seen <<- c(seen, list(condition)),
    class = "xeusr_parse_error"
  )

  wrong <- parse_error("1 +* 2", 1L, 4L, "unexpected '*'")
  incomplete <- parse_error(
    "f(",
    2L,
    0L,
    "unexpected end of input",
    incomplete = TRUE
  )
  kernel$uncaught_error(wrong)
  kernel$uncaught_error(simpleError("boom"))
  kernel$uncaught_error(incomplete)

  # They reach the handler whole.
  expect_identical(seen, list(wrong, incomplete))
  expect_false(seen[[1L]]$incomplete)
  expect_true(seen[[2L]]$incomplete)
})

test_that("class must be NULL or classes", {
  expect_snapshot(error = TRUE, {
    on_uncaught_error(identity, class = 1)
    on_uncaught_error(identity, class = character())
    on_uncaught_error(identity, class = NA_character_)
  })
})
