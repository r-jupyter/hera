import os, re, sys
from fontTools.ttLib import TTFont
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
font = TTFont(os.path.join(os.environ["CONDA_PREFIX"], "fonts", "Ubuntu-M.ttf"))
gs, cmap, upm = font.getGlyphSet(), font.getBestCmap(), font["head"].unitsPerEm
text, size, spacing, cx, base = "hera", 84, 3, 260, 494
s = size / upm
widths = [gs[cmap[ord(c)]].width * s for c in text]
total = sum(widths) + spacing * (len(text) - 1)
x = cx - total / 2
pen = SVGPathPen(gs)
for c, w in zip(text, widths):
    gs[cmap[ord(c)]].draw(TransformPen(pen, (s, 0, 0, -s, x, base)))
    x += w + spacing
path = f'<path d="{pen.getCommands()}" fill="#ffffff"/>'
svg = open("peacock.svg").read()
svg = re.sub(r"<text .*?</text>", path, svg, flags=re.S)
open("logo.svg", "w").write(svg)
