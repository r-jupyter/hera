test_that("types a value cannot be represented as are left out", {
  bundle <- mime_bundle(letters, c("text/plain", "text/html", "image/png"))

  expect_named(bundle$data, "text/plain")
})

test_that("htmltools tags are their HTML source, as text", {
  skip_if_not_installed("htmltools")

  tag <- htmltools::tagList(htmltools::h1("hi"))

  expect_identical(mime_types(tag), "text/plain")
  expect_identical(mime_bundle(tag)$data, list("text/plain" = "<h1>hi</h1>"))
})

test_that("help pages are plain text only", {
  expect_identical(
    mime_types(utils::help("mean", package = "base")),
    "text/plain"
  )
})

test_that("text/plain is what print() writes outside a kernel", {
  x <- data.frame(x = c(1.5, 22), y = c("a", "bb"))

  expect_identical(
    mime_bundle(x)$data[["text/plain"]],
    paste(capture.output(print(x)), collapse = "\n")
  )
})

test_that("text/plain is the kernel's in a kernel", {
  local_xeusr(text_plain = function(x) "from the kernel")

  expect_identical(mime_bundle(1:3)$data[["text/plain"]], "from the kernel")
})

test_that("text/plain is what print() writes in a kernel without it", {
  local_xeusr()

  expect_identical(mime_bundle(1:3)$data[["text/plain"]], "[1] 1 2 3")
})

test_that("htmlwidgets have the kernel's text, which names jupyter.htmlwidgets", {
  local_mock_kernel()
  widget <- structure(list(), class = c("leaflet", "htmlwidget"))

  expect_identical(
    mime_bundle(widget)$data[["text/plain"]],
    "HTML widget requires the jupyter.htmlwidgets package."
  )
})

test_that("empty data and metadata are named lists, sent as JSON objects", {
  bundle <- mime_bundle(letters, "image/png")

  expect_identical(bundle$data, setNames(list(), character()))
  expect_identical(bundle$metadata, setNames(list(), character()))
})
