test_that("handlers get the frames, then NULL, in order", {
  kernel <- local_mock_kernel()
  seen <- list()
  on_browser_prompt(function(frames) seen <<- c(seen, list(list("a", frames))))
  stop_b <- on_browser_prompt(function(frames) seen <<- c(seen, list("b")))

  frames <- list(list(call = quote(f(1)), env = environment()))
  kernel$browser_prompt(frames)
  stop_b()
  stop_b()
  kernel$browser_prompt(NULL)

  expect_identical(seen, list(list("a", frames), "b", list("a", NULL)))
})

test_that("a failing handler is a warning, and the others run", {
  kernel <- local_mock_kernel()
  called <- FALSE
  on_browser_prompt(function(frames) stop("boom"))
  on_browser_prompt(function(frames) called <<- TRUE)

  expect_warning(kernel$browser_prompt(), "boom")
  expect_true(called)
})

test_that("without the capability, or a kernel, handlers are never called", {
  stop_handler <- on_browser_prompt(function(frames) NULL)
  expect_null(stop_handler())

  local_mock_kernel(capabilities = "display")
  stop_handler <- on_browser_prompt(function(frames) NULL)
  expect_null(stop_handler())
})

test_that("the handler must be a function", {
  expect_snapshot(on_browser_prompt("stop"), error = TRUE)
})
