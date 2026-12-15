# hera's logo

A peacock, Hera's emblem: Hera is the wife of Zeus, as hera is the
companion of xeus-r. The body is R's blue, the border is from Jupyter's
palette.

`peacock.py` draws the sticker as `peacock.svg`, with the name as text.
`outline.py` turns the name into outlines, in the Ubuntu font (Ubuntu Font
Licence), so that `logo.svg` looks the same everywhere. From this
directory:

```sh
python peacock.py
pixi exec -c conda-forge --spec font-ttf-ubuntu --spec fonttools --spec python \
  python outline.py
cp logo.svg ../../man/figures/logo.svg
pixi exec --spec librsvg \
  rsvg-convert -h 278 -o ../../man/figures/logo.png ../../man/figures/logo.svg
rm peacock.svg logo.svg
```
