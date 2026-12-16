test_that("without announcements, frontends have no capabilities", {
  local_mock_kernel()

  expect_identical(
    frontend_capabilities(),
    stats::setNames(list(), character())
  )
  expect_false(frontend_has("r-jupyter.statusbar"))
})

test_that("announcements are kept by connection, as parsed from JSON", {
  kernel <- local_mock_kernel()

  a <- kernel$frontend_announce(list(
    "r-jupyter.statusbar" = list(protocols = 1L)
  ))
  b <- kernel$frontend_announce(list())

  capabilities <- frontend_capabilities()
  expect_named(capabilities, c(a, b))
  expect_identical(
    capabilities[[a]],
    list("r-jupyter.statusbar" = list(protocols = 1L))
  )
  expect_length(capabilities[[b]], 0L)

  kernel$frontend_disconnect(a)
  expect_named(frontend_capabilities(), b)
})

test_that("frontend_has() asks whether any connection has a capability", {
  kernel <- local_mock_kernel()
  kernel$frontend_announce(list())
  kernel$frontend_announce(list(
    "r-jupyter.statusbar" = list(protocols = c(1L, 2L)),
    "r-jupyter.errors" = list()
  ))

  expect_true(frontend_has("r-jupyter.statusbar"))
  expect_true(frontend_has("r-jupyter.statusbar", protocol = 2))
  expect_false(frontend_has("r-jupyter.statusbar", protocol = 3))
  expect_true(frontend_has("r-jupyter.errors"))
  expect_false(frontend_has("r-jupyter.errors", protocol = 1))
  expect_false(frontend_has("r-jupyter.notifications"))
})

test_that("an announcement replaces what the connection announced", {
  kernel <- local_mock_kernel()
  connection <- kernel$frontend_announce(list(a = list()))
  kernel$frontend_announce(list(b = list()), connection = connection)

  expect_false(frontend_has("a"))
  expect_true(frontend_has("b"))
})

test_that("handlers are called on announcements until stopped", {
  kernel <- local_mock_kernel()
  calls <- list()
  stop_handler <- frontend_on_announce(function(capabilities, connection) {
    calls[[length(calls) + 1L]] <<- list(names(capabilities), connection)
  })

  connection <- kernel$frontend_announce(list(a = list()))
  expect_identical(calls, list(list("a", connection)))

  expect_invisible(stop_handler())
  kernel$frontend_announce(list(a = list()))
  expect_length(calls, 1L)
})

test_that("a failing handler is a warning, and doesn't stop the others", {
  kernel <- local_mock_kernel()
  called <- FALSE
  frontend_on_announce(function(capabilities, connection) stop("boom"))
  frontend_on_announce(function(capabilities, connection) called <- TRUE)
  frontend_on_announce(function(capabilities, connection) called <<- TRUE)

  expect_warning(kernel$frontend_announce(list()), "boom")
  expect_true(called)
})

test_that("without the capability, nothing is announced and handlers do nothing", {
  local_mock_kernel(capabilities = "comm")

  expect_length(frontend_capabilities(), 0L)
  expect_false(frontend_has("r-jupyter.statusbar"))
  stop_handler <- frontend_on_announce(function(capabilities, connection) {})
  expect_true(is.function(stop_handler))
  expect_null(stop_handler())
})

test_that("outside a kernel, frontends have no capabilities", {
  expect_length(frontend_capabilities(), 0L)
  expect_false(frontend_has("r-jupyter.statusbar"))
  expect_true(is.function(frontend_on_announce(function(...) NULL)))
})

test_that("frontend_has() and frontend_on_announce() check their arguments", {
  local_mock_kernel()

  expect_snapshot(error = TRUE, {
    frontend_has(1)
    frontend_has("")
    frontend_has("a", protocol = "1")
    frontend_has("a", protocol = 1.5)
    frontend_on_announce("f")
  })
})
