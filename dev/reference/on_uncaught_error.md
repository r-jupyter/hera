# Observe uncaught errors

`on_uncaught_error()` calls `handler(condition)` for each error that
terminates a cell, as the kernel reports it, or for those of the classes
in `class`. A package can show more about the errors it knows, such as a
way to fix them, in the cell's output.

A package can't add global calling handlers of its own while a cell
runs:
[`globalCallingHandlers()`](https://rdrr.io/r/base/conditions.html)
refuses while handlers are on the stack, as the kernel's are. The
kernel's own global error handler calls the handlers registered here
instead.

- **Errors that terminate a cell:** errors from
  [`stop()`](https://rdrr.io/r/base/stop.html), and from
  [`rlang::abort()`](https://rlang.r-lib.org/reference/abort.html) and
  so from cli, that nothing catches: those the kernel reports. Not:

  - errors caught by [`try()`](https://rdrr.io/r/base/try.html) or
    [`tryCatch()`](https://rdrr.io/r/base/conditions.html);

  - errors from
    [`signalCondition()`](https://rdrr.io/r/base/conditions.html), which
    returns;

  - errors that R sends to a restart, with `options(error = browser)`
    for example, or
    [`tryInvokeRestart()`](https://rdrr.io/r/base/conditions.html);

  - an error raised while an earlier one unwinds, from an
    [`on.exit()`](https://rdrr.io/r/base/on.exit.html) cleanup for
    example: the handlers see the first one only;

  - errors outside a cell, such as in a comm's callback.

- **Code R can't parse:** its cell ends with an error of class
  `xeusr_parse_error`, without a call, whose message is R's error from
  [`parse()`](https://rdrr.io/r/base/parse.html). As in R's console,
  global calling handlers see it too. It keeps what happened, in these
  fields:

  - `code`: the cell's code.

  - `filename`: the cell's source file, as `"cell-3.R"`.

  - `line`, `column`: where R's parser reports the error, as integers,
    or `NA_integer_` when R's message doesn't say. For an unexpected end
    of input, the line after the last one, and column 0; for an
    unterminated string, where the string starts.

  - `reason`: what R's parser found there, as `"unexpected '*'"`,
    `"unexpected INCOMPLETE_STRING"` or
    `"repeated formal argument 'x'"`. It is R's text, in the language of
    the session: to recognise a mistake, look at `code` rather than at
    `reason`.

  - `incomplete`: `TRUE` when the code is only incomplete, as `f(` or an
    unterminated string.

- **With the stack of the error:** the handler runs before the stack
  unwinds, so [`sys.function()`](https://rdrr.io/r/base/sys.parent.html)
  and [`sys.call()`](https://rdrr.io/r/base/sys.parent.html) see the
  frames that led to the error.

- **Before the error is reported:** what the handler displays, with
  [`display()`](https://r-jupyter.github.io/hera/dev/reference/display.md),
  shows above the error in the cell's output.

- **Of the classes it asks for:** with `class`, the handler is called
  only for the errors that inherit from one of them, as
  [`inherits()`](https://rdrr.io/r/base/class.html) tells.

- **In order:** handlers are called in the order they were registered.

- **It only observes:** R's error handling goes on after the handlers,
  whatever they do. The restarts established outside a handler aren't
  available to it, so it can't recover from the error, and an error or a
  jump in it stops there: the kernel logs it, the other handlers run,
  and the error is reported.

In kernels without the `uncaught_error` capability (see
[`xeusr_capabilities()`](https://r-jupyter.github.io/hera/dev/reference/xeusr_capabilities.md)),
and outside a kernel, handlers are never called.

## Usage

``` r
on_uncaught_error(handler, class = NULL)
```

## Arguments

- handler:

  A function of the error condition.

- class:

  `NULL`, for every error, or a character vector of classes: the handler
  is called for the errors that inherit from one of them.

## Value

A function without arguments that stops the handler, invisibly.

## Examples

``` r
stop_handler <- on_uncaught_error(
  function(condition) display("How to fix it"),
  class = "my_package_error"
)
stop_handler()

# Explain a syntax error.
stop_handler <- on_uncaught_error(
  function(condition) {
    if (grepl("|>", condition$code, fixed = TRUE)) {
      display("The native pipe needs a function call on its right.")
    }
  },
  class = "xeusr_parse_error"
)
stop_handler()
```
