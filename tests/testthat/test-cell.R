test_that("cell_options() forwards to the kernel", {
  received <- NULL
  local_xeusr(cell_options = function(...) {
    received <<- list(...)
    list(jupyter.plot_width = 7)
  })

  expect_invisible(old <- cell_options(jupyter.plot_width = 4))

  expect_identical(received, list(jupyter.plot_width = 4))
  expect_identical(old, list(jupyter.plot_width = 7))
})

test_that("cell_options() is an error outside a kernel", {
  expect_snapshot(cell_options(jupyter.plot_width = 4), error = TRUE)
})
