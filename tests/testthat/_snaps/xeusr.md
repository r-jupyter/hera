# calling the kernel outside a kernel is an error naming the caller

    Code
      f()
    Condition
      Error in `f()`:
      ! Must be called in a xeus-r kernel.

# an old kernel API is an error suggesting to update xeus-r

    Code
      f()
    Condition
      Error in `f()`:
      ! This xeus-r kernel is older than hera supports.
      i Update xeus-r.

# a newer kernel API is not used, even with familiar capabilities

    Code
      f()
    Condition
      Error in `f()`:
      ! This xeus-r kernel is newer than hera supports.
      i Update hera.

# a missing capability is an error

    Code
      f()
    Condition
      Error in `f()`:
      ! This xeus-r kernel does not support "echo".
      i Update xeus-r.

