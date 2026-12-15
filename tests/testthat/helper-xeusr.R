# Attaches a mocked kernel API, as xeus-r attaches tools:xeus-r, for the
# duration of a test. Functions in `...` become .xr.api.<name>().
local_xeusr <- function(
  ...,
  xeusr = "0.12.0",
  capabilities = names(list(...)),
  env = parent.frame()
) {
  api <- attach(NULL, name = "tools:xeus-r", warn.conflicts = FALSE)
  withr::defer(detach("tools:xeus-r", character.only = TRUE), envir = env)

  fns <- list(...)
  fns$info <- function() {
    list(xeusr = xeusr, capabilities = capabilities)
  }

  for (name in names(fns)) {
    assign(paste0(".xr.api.", name), fns[[name]], envir = api)
  }

  invisible(api)
}
