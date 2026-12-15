"""Draws pkgdown/assets/feathers-light.svg and feathers-dark.svg: peacock feathers that run down the
right of the site's pages, as the honeycomb of rhythm's site does.

The colours are those of the logo (dev/logo/peacock.py), mixed with the
page's background, light or dark, so that text stays readable over them. The tile repeats down the page: no feather crosses its top
or bottom edge.

    python3 dev/site/feathers.py
"""

import math
import random

W, H = 700, 1600

LOGO = {
    "shaft": "#7fd6a4",
    "barb": "#2a9d8f",
    "eye": ["#1f9a72", "#d9b23a", "#2f73c8", "#0b1630"],  # outer to pupil
}

# The page backgrounds: Bootstrap's white, and the logo's navy in dark mode.
BACKGROUNDS = {"light": "#ffffff", "dark": "#0b1630"}

# How much of each colour of the logo shows over the background.
STRENGTH = {"shaft": 0.40, "barb": 0.26, "eye": [0.22, 0.32, 0.28, 0.30]}


def mix(colour, background, strength):
    c = [int(colour[i : i + 2], 16) for i in (1, 3, 5)]
    b = [int(background[i : i + 2], 16) for i in (1, 3, 5)]
    m = [round(b[i] + (c[i] - b[i]) * strength) for i in range(3)]
    return "#" + "".join(f"{v:02x}" for v in m)


def quad(p0, p1, p2, t):
    return tuple((1 - t) ** 2 * a + 2 * (1 - t) * t * b + t ** 2 * c for a, b, c in zip(p0, p1, p2))


def tangent(p0, p1, p2, t):
    d = tuple(2 * (1 - t) * (b - a) + 2 * t * (c - b) for a, b, c in zip(p0, p1, p2))
    n = math.hypot(*d)
    return d[0] / n, d[1] / n


EYE_T = 0.84  # where the eye sits along the shaft


def half_width(t, length):
    """The vane: wispy and narrow along the shaft, widest at the eye, and
    rounded past it, to the tip."""
    widest = length * 0.13
    if t <= EYE_T:
        return length * 0.03 + (widest - length * 0.03) * (t / EYE_T) ** 2.2
    u = (t - EYE_T) / (1 - EYE_T)
    return widest * math.sqrt(max(0.0, 1 - u ** 2))


def feather(colours, x, y, deg, length, bend=0.06):
    """A feather from its base (x, y), pointing deg degrees from straight up."""
    a = math.radians(deg)
    ux, uy = math.sin(a), -math.cos(a)  # along the shaft
    px, py = -uy, ux  # across it
    tip = (x + ux * length, y + uy * length)
    ctrl = (x + ux * length / 2 + px * bend * length, y + uy * length / 2 + py * bend * length)
    base = (x, y)

    # Barbs: sparse and wispy along the shaft, dense around the eye. They
    # point towards the tip, the more so along the shaft.
    wisps, vane = [], []
    t = 0.04
    while t < 0.995:
        sx, sy = quad(base, ctrl, tip, t)
        tx, ty = tangent(base, ctrl, tip, t)
        nx, ny = -ty, tx
        half = half_width(t, length)
        lean = 1.1 if t < EYE_T - 0.12 else 0.35
        for side in (-1, 1):
            ex = sx + side * nx * half + tx * half * lean
            ey = sy + side * ny * half + ty * half * lean
            (wisps if t < EYE_T - 0.12 else vane).append(f"M{sx:.1f},{sy:.1f}L{ex:.1f},{ey:.1f}")
        t += (9 if t < EYE_T - 0.12 else 3.5) / length

    parts = [
        f'<path d="{"".join(wisps)}" stroke="{colours["barb"]}" stroke-width="1" fill="none"/>',
        f'<path d="{"".join(vane)}" stroke="{colours["barb"]}" stroke-width="1.2" fill="none"/>',
        f'<path d="M{x:.1f},{y:.1f} Q{ctrl[0]:.1f},{ctrl[1]:.1f} {tip[0]:.1f},{tip[1]:.1f}" '
        f'stroke="{colours["shaft"]}" stroke-width="2" fill="none"/>',
    ]

    # The eye, on top of the vane.
    ex, ey = quad(base, ctrl, tip, EYE_T)
    tx, ty = tangent(base, ctrl, tip, EYE_T)
    rot = math.degrees(math.atan2(tx, -ty))
    s = length / 400
    e = colours["eye"]
    g = f'<g transform="translate({ex:.1f},{ey:.1f}) rotate({rot:.1f}) scale({s:.3f})">'
    g += f'<ellipse rx="30" ry="38" fill="{e[0]}"/>'
    g += f'<ellipse cy="3" rx="21" ry="27" fill="{e[1]}"/>'
    g += f'<ellipse cy="5" rx="17" ry="21" fill="{e[2]}"/>'
    g += f'<ellipse cy="7" rx="9" ry="11" fill="{e[3]}"/>'
    parts.append(g + "</g>")
    return "\n".join(parts)


# Feathers lean left, as if fanned out from the right of the page. Base,
# angle and length of each.
layout = [
    (560, 470, -28, 420),
    (420, 760, -12, 380),
    (600, 1080, -34, 470),
    (380, 1470, -8, 430),
    (640, 1560, -22, 330),
]

for theme, background in BACKGROUNDS.items():
    colours = {
        "shaft": mix(LOGO["shaft"], background, STRENGTH["shaft"]),
        "barb": mix(LOGO["barb"], background, STRENGTH["barb"]),
        "eye": [mix(c, background, k) for c, k in zip(LOGO["eye"], STRENGTH["eye"])],
    }
    body = "\n".join(feather(colours, *f) for f in layout)
    svg = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}">
{body}
</svg>
'''
    with open(f"pkgdown/assets/feathers-{theme}.svg", "w") as f:
        f.write(svg)
