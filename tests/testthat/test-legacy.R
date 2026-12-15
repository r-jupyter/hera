# Kernels before xeus-r 0.12.0 call hera:::hera_call() and hera:::hera_new()
# from C++, and end on an R error: the stubs must return what they expect.

test_that("cells explain that the kernel is too old", {
  result <- hera_call("execute", "1 + 1", 1L, FALSE)

  expect_s3_class(result, "error_reply")
  expect_length(result, 3L)
  expect_identical(result[[1L]], "hera_xeusr_too_old")
  expect_type(result[[2L]], "character")
  expect_identical(result[[3L]], result[[2L]])
  expect_match(result[[2L]], "Update xeus-r to 0.12.0 or later", fixed = TRUE)
  expect_match(
    result[[2L]],
    "reinstall the xeus-r version you use",
    fixed = TRUE
  )
})

test_that("completion and inspection find nothing", {
  complete <- hera_call("complete", "rno", 3L)
  expect_identical(complete[[1L]], character())
  expect_type(complete[[2L]], "integer")
  expect_length(complete[[2L]], 2L)

  expect_identical(hera_call("inspect", "rnorm", 3L), list(FALSE))
})

test_that("other calls and comm objects do nothing", {
  expect_null(hera_call(".CommManager__register_target_callback", NULL, NULL))
  expect_null(hera_new("Comm", NULL))
})
