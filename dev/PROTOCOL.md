# Frontend capabilities protocol

Version 1. A frontend tells the kernel which protocols it implements, so
that code in the kernel knows whether a frontend will show what it
sends, and can send a frontend that connects later the state it missed.

Nothing in it is specific to a language. The kernel registers the comm
target, and the frontend opens comms to it: the reverse of most comm
protocols, because only the frontend knows when it connects.

## Transport

The kernel registers the comm target `r-jupyter.frontend-capabilities`.
The frontend opens comms to it for each kernel it connects to, as soon
as it is connected, and again after each restart. The kernel then has
the announcement before the first cell, also when a notebook is
restarted and run at once.

A kernel without the target closes the comm, as Jupyter kernels do with
an unknown target: the frontend doesn’t open it again until the kernel
restarts.

## Announcing

The data of `comm_open`:

``` json
{
  "version": 1,
  "capabilities": {
    "r-jupyter.frontend-capabilities": { "protocols": [1] },
    "r-jupyter.statusbar": { "protocols": [1] }
  }
}
```

- `version`: the version of this protocol.
- `capabilities`: what the frontend supports, by name. A name is the
  comm target or the MIME type of the protocol it implements, and
  `protocols` the versions of it the frontend speaks. The frontend
  announces this protocol itself, so that a kernel can tell it is there
  when nothing else is.

A capability can have other fields, which its own protocol defines, as
[`r-jupyter.settings`](https://github.com/r-jupyter/jupyter/blob/main/PROTOCOL.md)
does. A kernel ignores those it doesn’t know.

A frontend can announce on several comms: in JupyterLab, each extension
announces what it speaks itself, on a comm of its own. What a frontend
supports is all of them together, so a kernel can’t count frontends by
their announcements.

When what it supports changes, as when an extension is loaded later, the
frontend sends what it supports now, in full:

``` json
{ "method": "update", "capabilities": { "...": { "protocols": [1] } } }
```

## Versions

A kernel that doesn’t speak the version closes the comm with the
versions it speaks:

``` json
{ "reason": "unsupported-version", "versions": [1] }
```

and an announcement it can’t read with `{ "reason": "invalid" }`. The
frontend then doesn’t announce again until the kernel restarts.

## Withdrawing

Closing the comm withdraws what it announced. The frontend closes it
when the notebook or console is closed or changes kernel, and when the
page goes away (`pagehide`): the kernel can’t tell a closed page from
its websocket.

A page that crashes, or loses its connection for good, can’t close it,
and what it announced stays until the kernel restarts. A kernel should
take an announcement to mean that a frontend may support a protocol, not
that one is there to see what it sends.

## Connections

In a page, JupyterLab lets one connection per kernel handle comms: a
console opened on a notebook’s kernel shares the notebook’s
announcements. Each page, and each frontend, announces separately.

## Implementations

- **Kernel:** [xeus-r](https://github.com/jupyter-xeus/xeus-r), from
  1.0.0. R packages read the announcements with hera’s
  [`frontend_has()`](https://paon.science/hera/dev/reference/frontend.md),
  [`frontend_capabilities()`](https://paon.science/hera/dev/reference/frontend.md)
  and
  [`frontend_on_announce()`](https://paon.science/hera/dev/reference/frontend.md).
- **Frontend:** r-jupyter’s JupyterLab extensions, with the same file,
  [`src/capabilities.ts`](https://github.com/r-jupyter/jupyterlab-r-statusbar/blob/main/src/capabilities.ts),
  which other extensions can copy.
