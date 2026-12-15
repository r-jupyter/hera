test_that("types a value cannot be represented as are left out", {
  bundle <- mime_bundle(letters, c("text/plain", "text/html", "image/png"))

  expect_named(bundle$data, "text/plain")
})

test_that("htmltools tags are a standalone, isolated HTML page", {
  skip_if_not_installed("htmltools")

  bundle <- mime_bundle(htmltools::tagList(htmltools::h1("hi")))

  expect_identical(bundle$data[["text/plain"]], "<h1>hi</h1>")
  expect_match(bundle$data[["text/html"]], "^<!doctype html>")
  expect_match(bundle$data[["text/html"]], "<h1>hi</h1>", fixed = TRUE)
  expect_identical(bundle$metadata[["text/html"]], list(isolated = TRUE))
})

test_that("HTML dependencies are inlined, or linked when served", {
  skip_if_not_installed("htmltools")

  dir <- withr::local_tempdir()
  # Exact bytes: writeLines() would write CRLF line endings on Windows.
  writeBin(charToRaw("var x = 1;\n"), file.path(dir, "x.js"))
  writeBin(charToRaw("h1 {}\n"), file.path(dir, "y.css"))
  local_dep <- htmltools::htmlDependency(
    "local",
    "1",
    src = c(file = dir),
    script = "x.js",
    stylesheet = "y.css"
  )
  served_dep <- htmltools::htmlDependency(
    "served",
    "1",
    src = c(href = "https://example.org/served"),
    script = list(list(src = "s.js", type = "module"))
  )
  tag <- htmltools::attachDependencies(
    htmltools::p("a"),
    list(local_dep, served_dep)
  )

  html <- mime_bundle(tag)$data[["text/html"]]

  js <- base64enc::base64encode(charToRaw("var x = 1;\n"))
  css <- base64enc::base64encode(charToRaw("h1 {}\n"))
  expect_match(
    html,
    paste0("data:application/javascript;base64,", js),
    fixed = TRUE
  )
  expect_match(html, paste0("data:text/css;base64,", css), fixed = TRUE)
  expect_match(
    html,
    '<script src="https://example.org/served/s.js" type="module">',
    fixed = TRUE
  )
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
