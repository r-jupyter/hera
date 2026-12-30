# Capabilities of the xeus-r kernel

hera calls the xeus-r kernel through capabilities, each a function of
the kernel with a fixed contract. The kernel lists the capabilities it
provides, and each of hera's functions checks the one it needs when it
is called: a kernel without it makes that function fall back, or signal
an error that says which xeus-r release provides it. hera and xeus-r can
therefore be updated independently.

A capability never changes once released: a new contract is a new
capability, and the kernel keeps the old one for older versions of hera.

- `xeusr_capabilities()` lists the capabilities hera knows, and those
  the kernel provides.

- `xeusr_has_capability()` tests whether the kernel provides one, for
  code that adapts to the kernel. It is `FALSE` outside a kernel.

## Usage

``` r
xeusr_capabilities()

xeusr_has_capability(capability)
```

## Arguments

- capability:

  The name of a capability, such as `"comm"`.

## Value

`xeusr_capabilities()`: a data frame with a row for each capability that
hera knows or that the kernel provides:

- `capability`: its name.

- `description`: what it provides.

- `functions`: hera's functions that use it, `NA` for a capability that
  this version of hera does not know.

- `xeusr`: the first xeus-r release that provides it, `NA` for a
  capability that this version of hera does not know.

- `available`: whether the current kernel provides it, `FALSE` outside a
  kernel.

`xeusr_has_capability()`: `TRUE` or `FALSE`.

## Examples

``` r
xeusr_capabilities()
#>               capability
#> 1                display
#> 2           clear_output
#> 3             text_plain
#> 4                   comm
#> 5           cell_options
#> 6  frontend_capabilities
#> 7         uncaught_error
#> 8             error_data
#> 9                    log
#> 10         parent_header
#> 11        browser_prompt
#> 12            display_id
#> 13      complete_request
#> 14       inspect_request
#>                                                    description
#> 1                   Publish display data in the cell's output.
#> 2                                     Clear the cell's output.
#> 3                       The text the kernel shows for a value.
#> 4  Comms with the frontend, through the kernel's comm manager.
#> 5                                Options for the current cell.
#> 6          What the connected frontends announce they support.
#> 7                Handlers of the errors that terminate a cell.
#> 8      The structure of errors, as frontend extensions get it.
#> 9  The kernel's log, for messages that are not the notebook's.
#> 10 The request being handled, the parent of what is published.
#> 11                       Handlers of the prompts of browser().
#> 12               Outputs shown under an id, and updated later.
#> 13              Handlers that complete the code being written.
#> 14                    Handlers that say what is at the cursor.
#>                                                                     functions
#> 1                                                   display(), display_data()
#> 2                                                              clear_output()
#> 3                                                               mime_bundle()
#> 4                                                       comm_*(), CommManager
#> 5                                                              cell_options()
#> 6                                                                frontend_*()
#> 7                                                         on_uncaught_error()
#> 8                                                                error_data()
#> 9                                                                 xeusr_log()
#> 10                                      parent_header(), with_parent_header()
#> 11                                                        on_browser_prompt()
#> 12 display(id =), update_display(), display_data(id =), update_display_data()
#> 13                                                      on_complete_request()
#> 14                                                       on_inspect_request()
#>    xeusr available
#> 1  1.0.0     FALSE
#> 2  1.0.0     FALSE
#> 3  1.0.0     FALSE
#> 4  1.0.0     FALSE
#> 5  1.0.0     FALSE
#> 6  1.0.0     FALSE
#> 7  1.0.0     FALSE
#> 8  1.0.0     FALSE
#> 9  1.0.0     FALSE
#> 10 1.0.0     FALSE
#> 11 1.1.0     FALSE
#> 12 1.1.0     FALSE
#> 13 1.1.0     FALSE
#> 14 1.1.0     FALSE

if (xeusr_has_capability("comm")) {
  comm_info()
}
```
