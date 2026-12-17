# error_data() needs a condition

    Code
      error_data("boom")
    Condition
      Error in `error_data()`:
      ! `cnd` must be a condition, not a string.

# error_data() needs the capability

    Code
      error_data(simpleError("boom"))
    Condition
      Error in `error_data()`:
      ! This xeus-r kernel (1.0.0) does not provide "error_data".
      i Update xeus-r to 1.0.0 or later.

