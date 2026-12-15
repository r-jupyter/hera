# Kernels before xeus-r 0.12.0 ship their own package named hera, and run
# every cell through it: they load it at startup and call hera:::hera_call()
# and hera:::hera_new() from C++. This hera can replace that package when it
# is installed into the same library. Those kernels then find hera, but not
# the functions they need, and stop on the first cell.
#
# These two functions keep such a kernel running, and make it say what
# happened: each cell is an error with the way out, and completion,
# inspection and comms find nothing. They return what xeus-r 0.11 expects,
# because an R error from them ends the kernel. Kernels from xeus-r 0.12.0
# never call them.

hera_call <- function(fn, ...) {
  switch(
    fn,
    # A list of class error_reply, read by position: the error's name, its
    # message and its traceback. (xeus-r 0.11 calls the first two evalue
    # and ename, but passes them to xeus as the name and the message.)
    execute = structure(
      list(
        "hera_xeusr_too_old",
        legacy_kernel_message(),
        legacy_kernel_message()
      ),
      class = "error_reply"
    ),
    # Matches, and the start and end of the completed text.
    complete = list(character(), c(0L, 0L)),
    # Whether something was found, and its representation.
    inspect = list(FALSE),
    NULL
  )
}

hera_new <- function(klass, xp, ...) {
  NULL
}

legacy_kernel_message <- function() {
  paste0(
    "This xeus-r kernel is older than ",
    xeusr_api_since,
    " and runs cells through the hera package it ships with, which hera ",
    utils::packageVersion("hera"),
    " replaced. Update xeus-r to ",
    xeusr_api_since,
    " or later, or reinstall the xeus-r version you use, which restores ",
    "its own hera."
  )
}
