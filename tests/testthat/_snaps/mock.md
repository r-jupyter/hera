# a comm R closes is closed for good

    Code
      comm$send(list(a = 1))
    Condition
      Error in `comm$send()`:
      ! Can't send a message on comm "c0mm0000000000000000000000000001": it is closed.

# comms that R creates are recorded with what R sends

    Code
      print(comm)
    Output
      <Comm id=c0mm0000000000000000000000000001 target_name='widget' description='a widget'>

# the frontend cannot open a comm to an unknown target

    Code
      kernel$frontend_open("nowhere")
    Condition
      Error in `kernel$frontend_open()`:
      ! No comm target "nowhere" is registered.

# unknown capabilities are an error

    Code
      local_mock_kernel(capabilities = "teleport")
    Condition
      Error in `local_mock_kernel()`:
      ! Unknown capability: "teleport".

