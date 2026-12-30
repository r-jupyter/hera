# the handler must be a function

    Code
      on_complete_request("rnorm")
    Condition
      Error in `on_complete_request()`:
      ! `handler` must be a function, not a string.

---

    Code
      on_inspect_request(NULL)
    Condition
      Error in `on_inspect_request()`:
      ! `handler` must be a function, not NULL.

