# Write to the kernel's log

`xeusr_log()` writes a message to the xeus-r kernel's log, rather than
to the notebook: what a package wants its developers, or whoever runs
the Jupyter server, to find when something goes wrong, without showing
it to the user. The kernel's log is its standard error, which the
terminal of the Jupyter server shows, and the file the `XEUS_R_LOG_FILE`
environment variable names; in JupyterLite, the browser's console.

The message is written if its level is within the kernel's log level:
`options(xeusr.log_level = )`, or else the `XEUS_R_LOG_LEVEL`
environment variable, or else `"warning"`. `"off"` logs nothing. Above
the level, the message isn't even built, so a debug message costs
little.

In kernels without the `log` capability (see
[`xeusr_capabilities()`](https://r-jupyter.github.io/hera/dev/reference/xeusr_capabilities.md)),
and outside a kernel, nothing is written.

## Usage

``` r
xeusr_log(
  ...,
  level = c("info", "debug", "warning", "error"),
  .envir = parent.frame()
)
```

## Arguments

- ...:

  The message, interpolated as
  [`cli::format_inline()`](https://cli.r-lib.org/reference/format_inline.html)
  does, in `.envir`. cli's styles are removed: the log is plain text.

- level:

  The message's level: `"info"`, `"debug"`, `"warning"` or `"error"`.

- .envir:

  The environment the message is interpolated in.

## Value

Whether the message was written, invisibly.

## Examples

``` r
xeusr_log("Registered {.val {3}} comm targets.")
xeusr_log("Can't reach the server: {.url https://example.com}", level = "warning")
```
