.onLoad <- function(libname, pkgname) {
  ns <- topenv()

  if (exists("CommManager", envir = ns, inherits = FALSE)) {
    rm("CommManager", envir = ns)
  }
  makeActiveBinding("CommManager", comm_manager_binding, ns)
}
