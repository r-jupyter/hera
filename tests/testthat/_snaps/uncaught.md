# the handler must be a function

    Code
      on_uncaught_error("stop")
    Condition
      Error in `on_uncaught_error()`:
      ! `handler` must be a function, not a string.

# class must be NULL or classes

    Code
      on_uncaught_error(identity, class = 1)
    Condition
      Error in `on_uncaught_error()`:
      ! `class` must be `NULL` or a non-empty character vector without missing values, not a number.
    Code
      on_uncaught_error(identity, class = character())
    Condition
      Error in `on_uncaught_error()`:
      ! `class` must be `NULL` or a non-empty character vector without missing values, not an empty character vector.
    Code
      on_uncaught_error(identity, class = NA_character_)
    Condition
      Error in `on_uncaught_error()`:
      ! `class` must be `NULL` or a non-empty character vector without missing values, not a character `NA`.

