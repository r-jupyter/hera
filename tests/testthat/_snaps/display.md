# outside a kernel, a message says what the functions are for

    Code
      display(1:3)
    Message
      `display()` is meant for a Jupyter notebook with the xeus-r kernel.
      i Outside a kernel, it prints the object.
      i Set `options(hera.verbosity = "quiet")` to silence this message.
    Output
      [1] 1 2 3
    Code
      clear_output()
    Message
      `clear_output()` is meant for a Jupyter notebook with the xeus-r kernel.
      i Outside a kernel, it does nothing.
      i Set `options(hera.verbosity = "quiet")` to silence this message.

# updating an id that nothing was shown with is an error

    Code
      update_display(2, id = "resutls")
    Condition
      Error in `update_display()`:
      ! No output was shown with id "resutls" in this session.
      i Show one first, with `display(id = )`.
    Code
      update_display_data(list(`text/plain` = "2"), id = "resutls")
    Condition
      Error in `update_display_data()`:
      ! No output was shown with id "resutls" in this session.
      i Show one first, with `display(id = )`.

# a display id is a string

    Code
      display(1, id = 1)
    Condition
      Error in `display()`:
      ! `id` must be a single, non-empty string, not a number.
    Code
      display_data(id = "")
    Condition
      Error in `display_data()`:
      ! `id` must be a single, non-empty string, not `""`.
    Code
      update_display(1, id = NULL)
    Condition
      Error in `update_display()`:
      ! `id` must be a single, non-empty string, not NULL.
    Code
      update_display_data(id = c("a", "b"))
    Condition
      Error in `update_display_data()`:
      ! `id` must be a single, non-empty string, not a character vector.

# display ids need a kernel with the capability

    Code
      display(1, id = "a")
    Condition
      Error in `display()`:
      ! This xeus-r kernel (1.0.0) does not provide "display_id".
      i Update xeus-r to 1.1.0 or later.
    Code
      update_display(1, id = "a")
    Condition
      Error in `update_display()`:
      ! This xeus-r kernel (1.0.0) does not provide "display_id".
      i Update xeus-r to 1.1.0 or later.

