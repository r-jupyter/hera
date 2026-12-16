# frontend_has() and frontend_on_announce() check their arguments

    Code
      frontend_has(1)
    Condition
      Error in `frontend_has()`:
      ! `capability` must be a single non-empty string, not a number.
    Code
      frontend_has("")
    Condition
      Error in `frontend_has()`:
      ! `capability` must be a single non-empty string, not `""`.
    Code
      frontend_has("a", protocol = "1")
    Condition
      Error in `frontend_has()`:
      ! `protocol` must be a single integer or `NULL`, not a string.
    Code
      frontend_has("a", protocol = 1.5)
    Condition
      Error in `frontend_has()`:
      ! `protocol` must be a single integer or `NULL`, not a number.
    Code
      frontend_on_announce("f")
    Condition
      Error in `frontend_on_announce()`:
      ! `handler` must be a function, not a string.

