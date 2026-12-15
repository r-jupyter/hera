# calling the kernel outside a kernel is an error naming the caller

    Code
      f()
    Condition
      Error in `f()`:
      ! Must be called in a xeus-r kernel.

# a xeus-r kernel without the API is too old

    Code
      f()
    Condition
      Error in `f()`:
      ! This xeus-r kernel is too old for hera.
      i Update xeus-r to 0.12.0 or later.

# a missing capability is an error

    Code
      f()
    Condition
      Error in `f()`:
      ! This xeus-r kernel does not provide "echo".
      i Update xeus-r.

# a missing known capability names the xeus-r release with it

    Code
      f()
    Condition
      Error in `f()`:
      ! This xeus-r kernel does not provide "display".
      i Update xeus-r to 0.12.0 or later.

