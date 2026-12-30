# A peacock in your notebook: rich representations

A console shows text. A notebook can show much more: HTML, images,
LaTeX, or anything a JupyterLab extension knows how to draw. This
article gives a small object a rich representation, in the way a package
would. The object is a peacock, the bird of Hera: she put the hundred
eyes of [Argus](https://en.wikipedia.org/wiki/Argus_Panoptes), her
watchman, on its tail. Here, it gets an eye for each feather.

``` r

library(hera)
```

## A plain bird

A peacock has feathers, and a tail that is more or less spread:

``` r

peacock <- function(feathers = 9, spread = 1) {
  structure(list(feathers = feathers, spread = spread), class = "peacock")
}

format.peacock <- function(x, ...) {
  tail <- if (x$spread >= 1) {
    "fanned"
  } else if (x$spread <= 0) {
    "folded"
  } else {
    sprintf("%d%% open", round(100 * x$spread))
  }
  sprintf("<peacock> %d feathers, tail %s", x$feathers, tail)
}

print.peacock <- function(x, ...) {
  cat(format(x), "\n", sep = "")
  invisible(x)
}

peacock()
#> <peacock> 9 feathers, tail fanned
```

In a xeus-r notebook too, this is all the peacock is: the kernel shows a
value as the text [`print()`](https://rdrr.io/r/base/print.html) writes,
unless a method of hera says otherwise.

## Fanning out

The bird deserves a picture. This function draws one in SVG, with an eye
for each feather, spread over an angle that depends on `spread`:

``` r

peacock_svg <- function(x, width = 240) {
  ox <- 120
  oy <- 130
  point <- function(r, deg) {
    c(ox + r * sinpi(deg / 180), oy - r * cospi(deg / 180))
  }

  half <- 100 * x$spread
  angles <- if (x$feathers == 1) 0 else seq(-half, half, length.out = x$feathers)

  feather <- function(deg) {
    tip <- point(95, deg)
    sprintf(
      paste0(
        '<line x1="%g" y1="%g" x2="%.1f" y2="%.1f" stroke="#7fd6a4" stroke-width="1.5"/>',
        '<g transform="translate(%.1f,%.1f) rotate(%.1f)">',
        '<ellipse rx="11" ry="14" fill="#1f9a72"/>',
        '<ellipse cy="1.5" rx="7" ry="9" fill="#d9b23a"/>',
        '<ellipse cy="2" rx="5.5" ry="7" fill="#2f73c8"/>',
        '<ellipse cy="3" rx="3" ry="4" fill="#0b1630"/>',
        "</g>"
      ),
      ox, oy, tip[1], tip[2], tip[1], tip[2], deg
    )
  }

  body <- sprintf(
    paste0(
      '<ellipse cx="%g" cy="%g" rx="16" ry="30" fill="#276DC3"/>',
      '<circle cx="%g" cy="%g" r="9" fill="#276DC3"/>',
      '<circle cx="%g" cy="%g" r="1.8" fill="#ffffff"/>',
      '<path d="M%g,%g l9,3 l-9,3 z" fill="#e8d9a8"/>'
    ),
    ox, oy + 20, ox, oy - 14, ox + 3, oy - 16, ox + 7, oy - 18
  )

  paste0(
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 240 190" ',
    'width="', width, '">',
    paste(vapply(angles, feather, character(1)), collapse = ""),
    body,
    "</svg>"
  )
}
```

hera has two generics for representations, and the peacock gets a method
for each.
[`mime_types()`](https://paon.science/hera/dev/reference/mime_types.md)
lists the [MIME
types](https://developer.mozilla.org/en-US/docs/Web/HTTP/Guides/MIME_types)
an object can be shown as.
[`mime_bundle()`](https://paon.science/hera/dev/reference/mime_types.md)
computes them:

``` r

mime_types.peacock <- function(x) {
  c("text/plain", "image/svg+xml")
}

mime_bundle.peacock <- function(x, mimetypes = mime_types(x), ...) {
  data <- list()
  if ("text/plain" %in% mimetypes) {
    data[["text/plain"]] <- format(x)
  }
  if ("image/svg+xml" %in% mimetypes) {
    data[["image/svg+xml"]] <- peacock_svg(x)
  }
  list(data = data, metadata = list())
}
```

Now, in a notebook, the value of a cell that ends with `peacock()` is
shown as the bird. Here it is in JupyterLab, with the code of this
article in an earlier cell:

![A JupyterLab cell, peacock(), whose output is the peacock with its
tail fanned out.](jupyterlab-peacock.png)

The kernel sends both representations. The frontend shows the richest
one it supports, the picture in JupyterLab. The text is still there for
those that show only text, such as a console, or a notebook converted to
a script.

## Choosing what to show

[`display()`](https://paon.science/hera/dev/reference/display.md) shows
an object in the cell’s output, anywhere in the cell rather than only at
its end. Its `mimetypes` argument restricts the representations, for
example to see the text in a notebook:

``` r

display(peacock(), mimetypes = "text/plain")
```

With
[`clear_output()`](https://paon.science/hera/dev/reference/display_data.md),
the bird can even open its tail. Each display replaces the previous one,
and `wait = TRUE` keeps the old one until the new one arrives, so that
the image does not flicker:

``` r

for (spread in seq(0, 1, by = 0.1)) {
  clear_output(wait = TRUE)
  display(peacock(spread = spread))
  Sys.sleep(0.1)
}
```

![](data:image/svg+xml;base64,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdib3g9IjAgMCAyNDAgMTkwIiB3aWR0aD0iMTYwIj48bGluZSB4MT0iMTIwIiB5MT0iMTMwIiB4Mj0iMTIwLjAiIHkyPSIzNS4wIiBzdHJva2U9IiM3ZmQ2YTQiIHN0cm9rZS13aWR0aD0iMS41Ij48L2xpbmU+PGcgdHJhbnNmb3JtPSJ0cmFuc2xhdGUoMTIwLjAsMzUuMCkgcm90YXRlKC0wLjApIj48ZWxsaXBzZSByeD0iMTEiIHJ5PSIxNCIgZmlsbD0iIzFmOWE3MiI+PC9lbGxpcHNlPjxlbGxpcHNlIGN5PSIxLjUiIHJ4PSI3IiByeT0iOSIgZmlsbD0iI2Q5YjIzYSI+PC9lbGxpcHNlPjxlbGxpcHNlIGN5PSIyIiByeD0iNS41IiByeT0iNyIgZmlsbD0iIzJmNzNjOCI+PC9lbGxpcHNlPjxlbGxpcHNlIGN5PSIzIiByeD0iMyIgcnk9IjQiIGZpbGw9IiMwYjE2MzAiPjwvZWxsaXBzZT48L2c+PGxpbmUgeDE9IjEyMCIgeTE9IjEzMCIgeDI9IjEyMC4wIiB5Mj0iMzUuMCIgc3Ryb2tlPSIjN2ZkNmE0IiBzdHJva2Utd2lkdGg9IjEuNSI+PC9saW5lPjxnIHRyYW5zZm9ybT0idHJhbnNsYXRlKDEyMC4wLDM1LjApIHJvdGF0ZSgtMC4wKSI+PGVsbGlwc2Ugcng9IjExIiByeT0iMTQiIGZpbGw9IiMxZjlhNzIiPjwvZWxsaXBzZT48ZWxsaXBzZSBjeT0iMS41IiByeD0iNyIgcnk9IjkiIGZpbGw9IiNkOWIyM2EiPjwvZWxsaXBzZT48ZWxsaXBzZSBjeT0iMiIgcng9IjUuNSIgcnk9IjciIGZpbGw9IiMyZjczYzgiPjwvZWxsaXBzZT48ZWxsaXBzZSBjeT0iMyIgcng9IjMiIHJ5PSI0IiBmaWxsPSIjMGIxNjMwIj48L2VsbGlwc2U+PC9nPjxsaW5lIHgxPSIxMjAiIHkxPSIxMzAiIHgyPSIxMjAuMCIgeTI9IjM1LjAiIHN0cm9rZT0iIzdmZDZhNCIgc3Ryb2tlLXdpZHRoPSIxLjUiPjwvbGluZT48ZyB0cmFuc2Zvcm09InRyYW5zbGF0ZSgxMjAuMCwzNS4wKSByb3RhdGUoLTAuMCkiPjxlbGxpcHNlIHJ4PSIxMSIgcnk9IjE0IiBmaWxsPSIjMWY5YTcyIj48L2VsbGlwc2U+PGVsbGlwc2UgY3k9IjEuNSIgcng9IjciIHJ5PSI5IiBmaWxsPSIjZDliMjNhIj48L2VsbGlwc2U+PGVsbGlwc2UgY3k9IjIiIHJ4PSI1LjUiIHJ5PSI3IiBmaWxsPSIjMmY3M2M4Ij48L2VsbGlwc2U+PGVsbGlwc2UgY3k9IjMiIHJ4PSIzIiByeT0iNCIgZmlsbD0iIzBiMTYzMCI+PC9lbGxpcHNlPjwvZz48bGluZSB4MT0iMTIwIiB5MT0iMTMwIiB4Mj0iMTIwLjAiIHkyPSIzNS4wIiBzdHJva2U9IiM3ZmQ2YTQiIHN0cm9rZS13aWR0aD0iMS41Ij48L2xpbmU+PGcgdHJhbnNmb3JtPSJ0cmFuc2xhdGUoMTIwLjAsMzUuMCkgcm90YXRlKC0wLjApIj48ZWxsaXBzZSByeD0iMTEiIHJ5PSIxNCIgZmlsbD0iIzFmOWE3MiI+PC9lbGxpcHNlPjxlbGxpcHNlIGN5PSIxLjUiIHJ4PSI3IiByeT0iOSIgZmlsbD0iI2Q5YjIzYSI+PC9lbGxpcHNlPjxlbGxpcHNlIGN5PSIyIiByeD0iNS41IiByeT0iNyIgZmlsbD0iIzJmNzNjOCI+PC9lbGxpcHNlPjxlbGxpcHNlIGN5PSIzIiByeD0iMyIgcnk9IjQiIGZpbGw9IiMwYjE2MzAiPjwvZWxsaXBzZT48L2c+PGxpbmUgeDE9IjEyMCIgeTE9IjEzMCIgeDI9IjEyMC4wIiB5Mj0iMzUuMCIgc3Ryb2tlPSIjN2ZkNmE0IiBzdHJva2Utd2lkdGg9IjEuNSI+PC9saW5lPjxnIHRyYW5zZm9ybT0idHJhbnNsYXRlKDEyMC4wLDM1LjApIHJvdGF0ZSgtMC4wKSI+PGVsbGlwc2Ugcng9IjExIiByeT0iMTQiIGZpbGw9IiMxZjlhNzIiPjwvZWxsaXBzZT48ZWxsaXBzZSBjeT0iMS41IiByeD0iNyIgcnk9IjkiIGZpbGw9IiNkOWIyM2EiPjwvZWxsaXBzZT48ZWxsaXBzZSBjeT0iMiIgcng9IjUuNSIgcnk9IjciIGZpbGw9IiMyZjczYzgiPjwvZWxsaXBzZT48ZWxsaXBzZSBjeT0iMyIgcng9IjMiIHJ5PSI0IiBmaWxsPSIjMGIxNjMwIj48L2VsbGlwc2U+PC9nPjxsaW5lIHgxPSIxMjAiIHkxPSIxMzAiIHgyPSIxMjAuMCIgeTI9IjM1LjAiIHN0cm9rZT0iIzdmZDZhNCIgc3Ryb2tlLXdpZHRoPSIxLjUiPjwvbGluZT48ZyB0cmFuc2Zvcm09InRyYW5zbGF0ZSgxMjAuMCwzNS4wKSByb3RhdGUoLTAuMCkiPjxlbGxpcHNlIHJ4PSIxMSIgcnk9IjE0IiBmaWxsPSIjMWY5YTcyIj48L2VsbGlwc2U+PGVsbGlwc2UgY3k9IjEuNSIgcng9IjciIHJ5PSI5IiBmaWxsPSIjZDliMjNhIj48L2VsbGlwc2U+PGVsbGlwc2UgY3k9IjIiIHJ4PSI1LjUiIHJ5PSI3IiBmaWxsPSIjMmY3M2M4Ij48L2VsbGlwc2U+PGVsbGlwc2UgY3k9IjMiIHJ4PSIzIiByeT0iNCIgZmlsbD0iIzBiMTYzMCI+PC9lbGxpcHNlPjwvZz48bGluZSB4MT0iMTIwIiB5MT0iMTMwIiB4Mj0iMTIwLjAiIHkyPSIzNS4wIiBzdHJva2U9IiM3ZmQ2YTQiIHN0cm9rZS13aWR0aD0iMS41Ij48L2xpbmU+PGcgdHJhbnNmb3JtPSJ0cmFuc2xhdGUoMTIwLjAsMzUuMCkgcm90YXRlKC0wLjApIj48ZWxsaXBzZSByeD0iMTEiIHJ5PSIxNCIgZmlsbD0iIzFmOWE3MiI+PC9lbGxpcHNlPjxlbGxpcHNlIGN5PSIxLjUiIHJ4PSI3IiByeT0iOSIgZmlsbD0iI2Q5YjIzYSI+PC9lbGxpcHNlPjxlbGxpcHNlIGN5PSIyIiByeD0iNS41IiByeT0iNyIgZmlsbD0iIzJmNzNjOCI+PC9lbGxpcHNlPjxlbGxpcHNlIGN5PSIzIiByeD0iMyIgcnk9IjQiIGZpbGw9IiMwYjE2MzAiPjwvZWxsaXBzZT48L2c+PGxpbmUgeDE9IjEyMCIgeTE9IjEzMCIgeDI9IjEyMC4wIiB5Mj0iMzUuMCIgc3Ryb2tlPSIjN2ZkNmE0IiBzdHJva2Utd2lkdGg9IjEuNSI+PC9saW5lPjxnIHRyYW5zZm9ybT0idHJhbnNsYXRlKDEyMC4wLDM1LjApIHJvdGF0ZSgtMC4wKSI+PGVsbGlwc2Ugcng9IjExIiByeT0iMTQiIGZpbGw9IiMxZjlhNzIiPjwvZWxsaXBzZT48ZWxsaXBzZSBjeT0iMS41IiByeD0iNyIgcnk9IjkiIGZpbGw9IiNkOWIyM2EiPjwvZWxsaXBzZT48ZWxsaXBzZSBjeT0iMiIgcng9IjUuNSIgcnk9IjciIGZpbGw9IiMyZjczYzgiPjwvZWxsaXBzZT48ZWxsaXBzZSBjeT0iMyIgcng9IjMiIHJ5PSI0IiBmaWxsPSIjMGIxNjMwIj48L2VsbGlwc2U+PC9nPjxsaW5lIHgxPSIxMjAiIHkxPSIxMzAiIHgyPSIxMjAuMCIgeTI9IjM1LjAiIHN0cm9rZT0iIzdmZDZhNCIgc3Ryb2tlLXdpZHRoPSIxLjUiPjwvbGluZT48ZyB0cmFuc2Zvcm09InRyYW5zbGF0ZSgxMjAuMCwzNS4wKSByb3RhdGUoLTAuMCkiPjxlbGxpcHNlIHJ4PSIxMSIgcnk9IjE0IiBmaWxsPSIjMWY5YTcyIj48L2VsbGlwc2U+PGVsbGlwc2UgY3k9IjEuNSIgcng9IjciIHJ5PSI5IiBmaWxsPSIjZDliMjNhIj48L2VsbGlwc2U+PGVsbGlwc2UgY3k9IjIiIHJ4PSI1LjUiIHJ5PSI3IiBmaWxsPSIjMmY3M2M4Ij48L2VsbGlwc2U+PGVsbGlwc2UgY3k9IjMiIHJ4PSIzIiByeT0iNCIgZmlsbD0iIzBiMTYzMCI+PC9lbGxpcHNlPjwvZz48ZWxsaXBzZSBjeD0iMTIwIiBjeT0iMTUwIiByeD0iMTYiIHJ5PSIzMCIgZmlsbD0iIzI3NkRDMyI+PC9lbGxpcHNlPjxjaXJjbGUgY3g9IjEyMCIgY3k9IjExNiIgcj0iOSIgZmlsbD0iIzI3NkRDMyI+PC9jaXJjbGU+PGNpcmNsZSBjeD0iMTIzIiBjeT0iMTE0IiByPSIxLjgiIGZpbGw9IiNmZmZmZmYiPjwvY2lyY2xlPjxwYXRoIGQ9Ik0xMjcsMTEyIGw5LDMgbC05LDMgeiIgZmlsbD0iI2U4ZDlhOCIgLz48L3N2Zz4=)![](data:image/svg+xml;base64,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdib3g9IjAgMCAyNDAgMTkwIiB3aWR0aD0iMTYwIj48bGluZSB4MT0iMTIwIiB5MT0iMTMwIiB4Mj0iNDcuMiIgeTI9IjY4LjkiIHN0cm9rZT0iIzdmZDZhNCIgc3Ryb2tlLXdpZHRoPSIxLjUiPjwvbGluZT48ZyB0cmFuc2Zvcm09InRyYW5zbGF0ZSg0Ny4yLDY4LjkpIHJvdGF0ZSgtNTAuMCkiPjxlbGxpcHNlIHJ4PSIxMSIgcnk9IjE0IiBmaWxsPSIjMWY5YTcyIj48L2VsbGlwc2U+PGVsbGlwc2UgY3k9IjEuNSIgcng9IjciIHJ5PSI5IiBmaWxsPSIjZDliMjNhIj48L2VsbGlwc2U+PGVsbGlwc2UgY3k9IjIiIHJ4PSI1LjUiIHJ5PSI3IiBmaWxsPSIjMmY3M2M4Ij48L2VsbGlwc2U+PGVsbGlwc2UgY3k9IjMiIHJ4PSIzIiByeT0iNCIgZmlsbD0iIzBiMTYzMCI+PC9lbGxpcHNlPjwvZz48bGluZSB4MT0iMTIwIiB5MT0iMTMwIiB4Mj0iNjIuMiIgeTI9IjU0LjYiIHN0cm9rZT0iIzdmZDZhNCIgc3Ryb2tlLXdpZHRoPSIxLjUiPjwvbGluZT48ZyB0cmFuc2Zvcm09InRyYW5zbGF0ZSg2Mi4yLDU0LjYpIHJvdGF0ZSgtMzcuNSkiPjxlbGxpcHNlIHJ4PSIxMSIgcnk9IjE0IiBmaWxsPSIjMWY5YTcyIj48L2VsbGlwc2U+PGVsbGlwc2UgY3k9IjEuNSIgcng9IjciIHJ5PSI5IiBmaWxsPSIjZDliMjNhIj48L2VsbGlwc2U+PGVsbGlwc2UgY3k9IjIiIHJ4PSI1LjUiIHJ5PSI3IiBmaWxsPSIjMmY3M2M4Ij48L2VsbGlwc2U+PGVsbGlwc2UgY3k9IjMiIHJ4PSIzIiByeT0iNCIgZmlsbD0iIzBiMTYzMCI+PC9lbGxpcHNlPjwvZz48bGluZSB4MT0iMTIwIiB5MT0iMTMwIiB4Mj0iNzkuOSIgeTI9IjQzLjkiIHN0cm9rZT0iIzdmZDZhNCIgc3Ryb2tlLXdpZHRoPSIxLjUiPjwvbGluZT48ZyB0cmFuc2Zvcm09InRyYW5zbGF0ZSg3OS45LDQzLjkpIHJvdGF0ZSgtMjUuMCkiPjxlbGxpcHNlIHJ4PSIxMSIgcnk9IjE0IiBmaWxsPSIjMWY5YTcyIj48L2VsbGlwc2U+PGVsbGlwc2UgY3k9IjEuNSIgcng9IjciIHJ5PSI5IiBmaWxsPSIjZDliMjNhIj48L2VsbGlwc2U+PGVsbGlwc2UgY3k9IjIiIHJ4PSI1LjUiIHJ5PSI3IiBmaWxsPSIjMmY3M2M4Ij48L2VsbGlwc2U+PGVsbGlwc2UgY3k9IjMiIHJ4PSIzIiByeT0iNCIgZmlsbD0iIzBiMTYzMCI+PC9lbGxpcHNlPjwvZz48bGluZSB4MT0iMTIwIiB5MT0iMTMwIiB4Mj0iOTkuNCIgeTI9IjM3LjMiIHN0cm9rZT0iIzdmZDZhNCIgc3Ryb2tlLXdpZHRoPSIxLjUiPjwvbGluZT48ZyB0cmFuc2Zvcm09InRyYW5zbGF0ZSg5OS40LDM3LjMpIHJvdGF0ZSgtMTIuNSkiPjxlbGxpcHNlIHJ4PSIxMSIgcnk9IjE0IiBmaWxsPSIjMWY5YTcyIj48L2VsbGlwc2U+PGVsbGlwc2UgY3k9IjEuNSIgcng9IjciIHJ5PSI5IiBmaWxsPSIjZDliMjNhIj48L2VsbGlwc2U+PGVsbGlwc2UgY3k9IjIiIHJ4PSI1LjUiIHJ5PSI3IiBmaWxsPSIjMmY3M2M4Ij48L2VsbGlwc2U+PGVsbGlwc2UgY3k9IjMiIHJ4PSIzIiByeT0iNCIgZmlsbD0iIzBiMTYzMCI+PC9lbGxpcHNlPjwvZz48bGluZSB4MT0iMTIwIiB5MT0iMTMwIiB4Mj0iMTIwLjAiIHkyPSIzNS4wIiBzdHJva2U9IiM3ZmQ2YTQiIHN0cm9rZS13aWR0aD0iMS41Ij48L2xpbmU+PGcgdHJhbnNmb3JtPSJ0cmFuc2xhdGUoMTIwLjAsMzUuMCkgcm90YXRlKDAuMCkiPjxlbGxpcHNlIHJ4PSIxMSIgcnk9IjE0IiBmaWxsPSIjMWY5YTcyIj48L2VsbGlwc2U+PGVsbGlwc2UgY3k9IjEuNSIgcng9IjciIHJ5PSI5IiBmaWxsPSIjZDliMjNhIj48L2VsbGlwc2U+PGVsbGlwc2UgY3k9IjIiIHJ4PSI1LjUiIHJ5PSI3IiBmaWxsPSIjMmY3M2M4Ij48L2VsbGlwc2U+PGVsbGlwc2UgY3k9IjMiIHJ4PSIzIiByeT0iNCIgZmlsbD0iIzBiMTYzMCI+PC9lbGxpcHNlPjwvZz48bGluZSB4MT0iMTIwIiB5MT0iMTMwIiB4Mj0iMTQwLjYiIHkyPSIzNy4zIiBzdHJva2U9IiM3ZmQ2YTQiIHN0cm9rZS13aWR0aD0iMS41Ij48L2xpbmU+PGcgdHJhbnNmb3JtPSJ0cmFuc2xhdGUoMTQwLjYsMzcuMykgcm90YXRlKDEyLjUpIj48ZWxsaXBzZSByeD0iMTEiIHJ5PSIxNCIgZmlsbD0iIzFmOWE3MiI+PC9lbGxpcHNlPjxlbGxpcHNlIGN5PSIxLjUiIHJ4PSI3IiByeT0iOSIgZmlsbD0iI2Q5YjIzYSI+PC9lbGxpcHNlPjxlbGxpcHNlIGN5PSIyIiByeD0iNS41IiByeT0iNyIgZmlsbD0iIzJmNzNjOCI+PC9lbGxpcHNlPjxlbGxpcHNlIGN5PSIzIiByeD0iMyIgcnk9IjQiIGZpbGw9IiMwYjE2MzAiPjwvZWxsaXBzZT48L2c+PGxpbmUgeDE9IjEyMCIgeTE9IjEzMCIgeDI9IjE2MC4xIiB5Mj0iNDMuOSIgc3Ryb2tlPSIjN2ZkNmE0IiBzdHJva2Utd2lkdGg9IjEuNSI+PC9saW5lPjxnIHRyYW5zZm9ybT0idHJhbnNsYXRlKDE2MC4xLDQzLjkpIHJvdGF0ZSgyNS4wKSI+PGVsbGlwc2Ugcng9IjExIiByeT0iMTQiIGZpbGw9IiMxZjlhNzIiPjwvZWxsaXBzZT48ZWxsaXBzZSBjeT0iMS41IiByeD0iNyIgcnk9IjkiIGZpbGw9IiNkOWIyM2EiPjwvZWxsaXBzZT48ZWxsaXBzZSBjeT0iMiIgcng9IjUuNSIgcnk9IjciIGZpbGw9IiMyZjczYzgiPjwvZWxsaXBzZT48ZWxsaXBzZSBjeT0iMyIgcng9IjMiIHJ5PSI0IiBmaWxsPSIjMGIxNjMwIj48L2VsbGlwc2U+PC9nPjxsaW5lIHgxPSIxMjAiIHkxPSIxMzAiIHgyPSIxNzcuOCIgeTI9IjU0LjYiIHN0cm9rZT0iIzdmZDZhNCIgc3Ryb2tlLXdpZHRoPSIxLjUiPjwvbGluZT48ZyB0cmFuc2Zvcm09InRyYW5zbGF0ZSgxNzcuOCw1NC42KSByb3RhdGUoMzcuNSkiPjxlbGxpcHNlIHJ4PSIxMSIgcnk9IjE0IiBmaWxsPSIjMWY5YTcyIj48L2VsbGlwc2U+PGVsbGlwc2UgY3k9IjEuNSIgcng9IjciIHJ5PSI5IiBmaWxsPSIjZDliMjNhIj48L2VsbGlwc2U+PGVsbGlwc2UgY3k9IjIiIHJ4PSI1LjUiIHJ5PSI3IiBmaWxsPSIjMmY3M2M4Ij48L2VsbGlwc2U+PGVsbGlwc2UgY3k9IjMiIHJ4PSIzIiByeT0iNCIgZmlsbD0iIzBiMTYzMCI+PC9lbGxpcHNlPjwvZz48bGluZSB4MT0iMTIwIiB5MT0iMTMwIiB4Mj0iMTkyLjgiIHkyPSI2OC45IiBzdHJva2U9IiM3ZmQ2YTQiIHN0cm9rZS13aWR0aD0iMS41Ij48L2xpbmU+PGcgdHJhbnNmb3JtPSJ0cmFuc2xhdGUoMTkyLjgsNjguOSkgcm90YXRlKDUwLjApIj48ZWxsaXBzZSByeD0iMTEiIHJ5PSIxNCIgZmlsbD0iIzFmOWE3MiI+PC9lbGxpcHNlPjxlbGxpcHNlIGN5PSIxLjUiIHJ4PSI3IiByeT0iOSIgZmlsbD0iI2Q5YjIzYSI+PC9lbGxpcHNlPjxlbGxpcHNlIGN5PSIyIiByeD0iNS41IiByeT0iNyIgZmlsbD0iIzJmNzNjOCI+PC9lbGxpcHNlPjxlbGxpcHNlIGN5PSIzIiByeD0iMyIgcnk9IjQiIGZpbGw9IiMwYjE2MzAiPjwvZWxsaXBzZT48L2c+PGVsbGlwc2UgY3g9IjEyMCIgY3k9IjE1MCIgcng9IjE2IiByeT0iMzAiIGZpbGw9IiMyNzZEQzMiPjwvZWxsaXBzZT48Y2lyY2xlIGN4PSIxMjAiIGN5PSIxMTYiIHI9IjkiIGZpbGw9IiMyNzZEQzMiPjwvY2lyY2xlPjxjaXJjbGUgY3g9IjEyMyIgY3k9IjExNCIgcj0iMS44IiBmaWxsPSIjZmZmZmZmIj48L2NpcmNsZT48cGF0aCBkPSJNMTI3LDExMiBsOSwzIGwtOSwzIHoiIGZpbGw9IiNlOGQ5YTgiIC8+PC9zdmc+)![](data:image/svg+xml;base64,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdib3g9IjAgMCAyNDAgMTkwIiB3aWR0aD0iMTYwIj48bGluZSB4MT0iMTIwIiB5MT0iMTMwIiB4Mj0iMjYuNCIgeTI9IjE0Ni41IiBzdHJva2U9IiM3ZmQ2YTQiIHN0cm9rZS13aWR0aD0iMS41Ij48L2xpbmU+PGcgdHJhbnNmb3JtPSJ0cmFuc2xhdGUoMjYuNCwxNDYuNSkgcm90YXRlKC0xMDAuMCkiPjxlbGxpcHNlIHJ4PSIxMSIgcnk9IjE0IiBmaWxsPSIjMWY5YTcyIj48L2VsbGlwc2U+PGVsbGlwc2UgY3k9IjEuNSIgcng9IjciIHJ5PSI5IiBmaWxsPSIjZDliMjNhIj48L2VsbGlwc2U+PGVsbGlwc2UgY3k9IjIiIHJ4PSI1LjUiIHJ5PSI3IiBmaWxsPSIjMmY3M2M4Ij48L2VsbGlwc2U+PGVsbGlwc2UgY3k9IjMiIHJ4PSIzIiByeT0iNCIgZmlsbD0iIzBiMTYzMCI+PC9lbGxpcHNlPjwvZz48bGluZSB4MT0iMTIwIiB5MT0iMTMwIiB4Mj0iMjguMiIgeTI9IjEwNS40IiBzdHJva2U9IiM3ZmQ2YTQiIHN0cm9rZS13aWR0aD0iMS41Ij48L2xpbmU+PGcgdHJhbnNmb3JtPSJ0cmFuc2xhdGUoMjguMiwxMDUuNCkgcm90YXRlKC03NS4wKSI+PGVsbGlwc2Ugcng9IjExIiByeT0iMTQiIGZpbGw9IiMxZjlhNzIiPjwvZWxsaXBzZT48ZWxsaXBzZSBjeT0iMS41IiByeD0iNyIgcnk9IjkiIGZpbGw9IiNkOWIyM2EiPjwvZWxsaXBzZT48ZWxsaXBzZSBjeT0iMiIgcng9IjUuNSIgcnk9IjciIGZpbGw9IiMyZjczYzgiPjwvZWxsaXBzZT48ZWxsaXBzZSBjeT0iMyIgcng9IjMiIHJ5PSI0IiBmaWxsPSIjMGIxNjMwIj48L2VsbGlwc2U+PC9nPjxsaW5lIHgxPSIxMjAiIHkxPSIxMzAiIHgyPSI0Ny4yIiB5Mj0iNjguOSIgc3Ryb2tlPSIjN2ZkNmE0IiBzdHJva2Utd2lkdGg9IjEuNSI+PC9saW5lPjxnIHRyYW5zZm9ybT0idHJhbnNsYXRlKDQ3LjIsNjguOSkgcm90YXRlKC01MC4wKSI+PGVsbGlwc2Ugcng9IjExIiByeT0iMTQiIGZpbGw9IiMxZjlhNzIiPjwvZWxsaXBzZT48ZWxsaXBzZSBjeT0iMS41IiByeD0iNyIgcnk9IjkiIGZpbGw9IiNkOWIyM2EiPjwvZWxsaXBzZT48ZWxsaXBzZSBjeT0iMiIgcng9IjUuNSIgcnk9IjciIGZpbGw9IiMyZjczYzgiPjwvZWxsaXBzZT48ZWxsaXBzZSBjeT0iMyIgcng9IjMiIHJ5PSI0IiBmaWxsPSIjMGIxNjMwIj48L2VsbGlwc2U+PC9nPjxsaW5lIHgxPSIxMjAiIHkxPSIxMzAiIHgyPSI3OS45IiB5Mj0iNDMuOSIgc3Ryb2tlPSIjN2ZkNmE0IiBzdHJva2Utd2lkdGg9IjEuNSI+PC9saW5lPjxnIHRyYW5zZm9ybT0idHJhbnNsYXRlKDc5LjksNDMuOSkgcm90YXRlKC0yNS4wKSI+PGVsbGlwc2Ugcng9IjExIiByeT0iMTQiIGZpbGw9IiMxZjlhNzIiPjwvZWxsaXBzZT48ZWxsaXBzZSBjeT0iMS41IiByeD0iNyIgcnk9IjkiIGZpbGw9IiNkOWIyM2EiPjwvZWxsaXBzZT48ZWxsaXBzZSBjeT0iMiIgcng9IjUuNSIgcnk9IjciIGZpbGw9IiMyZjczYzgiPjwvZWxsaXBzZT48ZWxsaXBzZSBjeT0iMyIgcng9IjMiIHJ5PSI0IiBmaWxsPSIjMGIxNjMwIj48L2VsbGlwc2U+PC9nPjxsaW5lIHgxPSIxMjAiIHkxPSIxMzAiIHgyPSIxMjAuMCIgeTI9IjM1LjAiIHN0cm9rZT0iIzdmZDZhNCIgc3Ryb2tlLXdpZHRoPSIxLjUiPjwvbGluZT48ZyB0cmFuc2Zvcm09InRyYW5zbGF0ZSgxMjAuMCwzNS4wKSByb3RhdGUoMC4wKSI+PGVsbGlwc2Ugcng9IjExIiByeT0iMTQiIGZpbGw9IiMxZjlhNzIiPjwvZWxsaXBzZT48ZWxsaXBzZSBjeT0iMS41IiByeD0iNyIgcnk9IjkiIGZpbGw9IiNkOWIyM2EiPjwvZWxsaXBzZT48ZWxsaXBzZSBjeT0iMiIgcng9IjUuNSIgcnk9IjciIGZpbGw9IiMyZjczYzgiPjwvZWxsaXBzZT48ZWxsaXBzZSBjeT0iMyIgcng9IjMiIHJ5PSI0IiBmaWxsPSIjMGIxNjMwIj48L2VsbGlwc2U+PC9nPjxsaW5lIHgxPSIxMjAiIHkxPSIxMzAiIHgyPSIxNjAuMSIgeTI9IjQzLjkiIHN0cm9rZT0iIzdmZDZhNCIgc3Ryb2tlLXdpZHRoPSIxLjUiPjwvbGluZT48ZyB0cmFuc2Zvcm09InRyYW5zbGF0ZSgxNjAuMSw0My45KSByb3RhdGUoMjUuMCkiPjxlbGxpcHNlIHJ4PSIxMSIgcnk9IjE0IiBmaWxsPSIjMWY5YTcyIj48L2VsbGlwc2U+PGVsbGlwc2UgY3k9IjEuNSIgcng9IjciIHJ5PSI5IiBmaWxsPSIjZDliMjNhIj48L2VsbGlwc2U+PGVsbGlwc2UgY3k9IjIiIHJ4PSI1LjUiIHJ5PSI3IiBmaWxsPSIjMmY3M2M4Ij48L2VsbGlwc2U+PGVsbGlwc2UgY3k9IjMiIHJ4PSIzIiByeT0iNCIgZmlsbD0iIzBiMTYzMCI+PC9lbGxpcHNlPjwvZz48bGluZSB4MT0iMTIwIiB5MT0iMTMwIiB4Mj0iMTkyLjgiIHkyPSI2OC45IiBzdHJva2U9IiM3ZmQ2YTQiIHN0cm9rZS13aWR0aD0iMS41Ij48L2xpbmU+PGcgdHJhbnNmb3JtPSJ0cmFuc2xhdGUoMTkyLjgsNjguOSkgcm90YXRlKDUwLjApIj48ZWxsaXBzZSByeD0iMTEiIHJ5PSIxNCIgZmlsbD0iIzFmOWE3MiI+PC9lbGxpcHNlPjxlbGxpcHNlIGN5PSIxLjUiIHJ4PSI3IiByeT0iOSIgZmlsbD0iI2Q5YjIzYSI+PC9lbGxpcHNlPjxlbGxpcHNlIGN5PSIyIiByeD0iNS41IiByeT0iNyIgZmlsbD0iIzJmNzNjOCI+PC9lbGxpcHNlPjxlbGxpcHNlIGN5PSIzIiByeD0iMyIgcnk9IjQiIGZpbGw9IiMwYjE2MzAiPjwvZWxsaXBzZT48L2c+PGxpbmUgeDE9IjEyMCIgeTE9IjEzMCIgeDI9IjIxMS44IiB5Mj0iMTA1LjQiIHN0cm9rZT0iIzdmZDZhNCIgc3Ryb2tlLXdpZHRoPSIxLjUiPjwvbGluZT48ZyB0cmFuc2Zvcm09InRyYW5zbGF0ZSgyMTEuOCwxMDUuNCkgcm90YXRlKDc1LjApIj48ZWxsaXBzZSByeD0iMTEiIHJ5PSIxNCIgZmlsbD0iIzFmOWE3MiI+PC9lbGxpcHNlPjxlbGxpcHNlIGN5PSIxLjUiIHJ4PSI3IiByeT0iOSIgZmlsbD0iI2Q5YjIzYSI+PC9lbGxpcHNlPjxlbGxpcHNlIGN5PSIyIiByeD0iNS41IiByeT0iNyIgZmlsbD0iIzJmNzNjOCI+PC9lbGxpcHNlPjxlbGxpcHNlIGN5PSIzIiByeD0iMyIgcnk9IjQiIGZpbGw9IiMwYjE2MzAiPjwvZWxsaXBzZT48L2c+PGxpbmUgeDE9IjEyMCIgeTE9IjEzMCIgeDI9IjIxMy42IiB5Mj0iMTQ2LjUiIHN0cm9rZT0iIzdmZDZhNCIgc3Ryb2tlLXdpZHRoPSIxLjUiPjwvbGluZT48ZyB0cmFuc2Zvcm09InRyYW5zbGF0ZSgyMTMuNiwxNDYuNSkgcm90YXRlKDEwMC4wKSI+PGVsbGlwc2Ugcng9IjExIiByeT0iMTQiIGZpbGw9IiMxZjlhNzIiPjwvZWxsaXBzZT48ZWxsaXBzZSBjeT0iMS41IiByeD0iNyIgcnk9IjkiIGZpbGw9IiNkOWIyM2EiPjwvZWxsaXBzZT48ZWxsaXBzZSBjeT0iMiIgcng9IjUuNSIgcnk9IjciIGZpbGw9IiMyZjczYzgiPjwvZWxsaXBzZT48ZWxsaXBzZSBjeT0iMyIgcng9IjMiIHJ5PSI0IiBmaWxsPSIjMGIxNjMwIj48L2VsbGlwc2U+PC9nPjxlbGxpcHNlIGN4PSIxMjAiIGN5PSIxNTAiIHJ4PSIxNiIgcnk9IjMwIiBmaWxsPSIjMjc2REMzIj48L2VsbGlwc2U+PGNpcmNsZSBjeD0iMTIwIiBjeT0iMTE2IiByPSI5IiBmaWxsPSIjMjc2REMzIj48L2NpcmNsZT48Y2lyY2xlIGN4PSIxMjMiIGN5PSIxMTQiIHI9IjEuOCIgZmlsbD0iI2ZmZmZmZiI+PC9jaXJjbGU+PHBhdGggZD0iTTEyNywxMTIgbDksMyBsLTksMyB6IiBmaWxsPSIjZThkOWE4IiAvPjwvc3ZnPg==)

To change an output rather than the whole cell, or one that another cell
showed, give it an `id`:

``` r

display(peacock(), id = "bird")
update_display(peacock(spread = 1), id = "bird")
```

Outside a notebook,
[`display()`](https://paon.science/hera/dev/reference/display.md) prints
the object and
[`clear_output()`](https://paon.science/hera/dev/reference/display_data.md)
does nothing, so the same code still runs in a console.

## In a package

A package registers the same methods, with roxygen2’s `@exportS3Method`.
hera can be in `Suggests` rather than `Imports`: the methods are
registered when hera is loaded, which the kernel does when it starts.

``` r

#' @exportS3Method hera::mime_types
mime_types.peacock <- function(x) {
  c("text/plain", "image/svg+xml")
}

#' @exportS3Method hera::mime_bundle
mime_bundle.peacock <- function(x, mimetypes = mime_types(x), ...) {
  # as above
}
```

## Testing

Tests run outside a notebook.
[`local_mock_kernel()`](https://paon.science/hera/dev/reference/local_mock_kernel.md)
makes hera behave as in a kernel for the rest of a test, and records
what it publishes, as the frontend would receive it:

``` r

local({
  kernel <- local_mock_kernel()

  display(peacock(feathers = 5))

  output <- kernel$outputs()[[1]]
  print(output$type)
  print(output$data[["text/plain"]])
  print(substr(output$data[["image/svg+xml"]], 1, 40))
})
#> [1] "display_data"
#> [1] "<peacock> 5 feathers, tail fanned"
#> [1] "<svg xmlns=\"http://www.w3.org/2000/svg\" "
```

So a test of the package can be:

``` r

test_that("a peacock shows its feathers in notebooks", {
  kernel <- local_mock_kernel()

  display(peacock(feathers = 5))

  data <- kernel$outputs()[[1]]$data
  expect_equal(data[["text/plain"]], "<peacock> 5 feathers, tail fanned")
  expect_match(data[["image/svg+xml"]], "^<svg")
})
```

## Going further

- Representations are sent as JSON: strings, numbers and lists. Binary
  data, such as a PNG image, is base64 encoded.
- `metadata` holds options for the frontend, keyed by MIME type, for
  example `list("text/html" = list(isolated = TRUE))` to show HTML in an
  iframe of its own.
- A JupyterLab extension can define a MIME type of its own and draw it.
  An object can then be represented by its data rather than by a
  picture, with `text/plain` for the frontends without the extension.
