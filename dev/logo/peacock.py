import math
W, H = 520, 600
def hexpts(s, cx=260, cy=300):
    pts = [(260, 0), (520, 150), (520, 450), (260, 600), (0, 450), (0, 150)]
    return " ".join(f"{cx+(x-cx)*s:.1f},{cy+(y-cy)*s:.1f}" for x, y in pts)

ox, oy = 260, 345   # where the tail feathers meet, behind the body
def pol(r, deg):     # deg: 0 = straight up, positive to the right
    a = math.radians(deg)
    return ox + r * math.sin(a), oy - r * math.cos(a)

parts = []
# the fan behind the feathers
R = 228
x0, y0 = pol(R, -104); x1, y1 = pol(R, 104)
parts.append(f'<path d="M{ox},{oy} L{x0:.1f},{y0:.1f} A{R},{R} 0 1 1 {x1:.1f},{y1:.1f} Z" fill="url(#fan)"/>')
# shafts and barbs
for deg in [d for d in range(-100, 101, 4)]:
    x, y = pol(R - 6, deg)
    parts.append(f'<line x1="{ox}" y1="{oy}" x2="{x:.1f}" y2="{y:.1f}" stroke="#7fd6a4" stroke-width="1" opacity="0.35"/>')

def eye(r, deg, s):
    x, y = pol(r, deg)
    g = f'<g transform="translate({x:.1f},{y:.1f}) rotate({deg}) scale({s})">'
    g += '<ellipse cx="0" cy="0" rx="21" ry="26" fill="#b8901c"/>'
    g += '<ellipse cx="0" cy="2" rx="18" ry="22" fill="#1f9a72"/>'
    g += '<ellipse cx="0" cy="3" rx="12.5" ry="15.5" fill="#d9b23a"/>'
    g += '<ellipse cx="0" cy="4" rx="11" ry="13.5" fill="#2f73c8"/>'
    g += '<ellipse cx="0" cy="5.5" rx="6" ry="7.5" fill="#0b1630"/>'
    return g + '</g>'
# outer row, then inner row staggered
for deg in range(-96, 97, 16):
    parts.append(eye(200, deg, 1.0))
for deg in range(-88, 89, 16):
    if abs(deg) > 10:
        parts.append(eye(140, deg, 0.8))

# body, neck and head
B = "#276DC3"
parts.append(f'<path d="M{ox-38},{oy+70} C{ox-44},{oy+10} {ox-22},{oy-30} {ox-12},{oy-62} C{ox-10},{oy-80} {ox-14},{oy-96} {ox-8},{oy-112} C{ox},{oy-126} {ox+16},{oy-122} {ox+16},{oy-106} C{ox+16},{oy-92} {ox+10},{oy-80} {ox+12},{oy-62} C{ox+22},{oy-30} {ox+44},{oy+10} {ox+38},{oy+70} C{ox+20},{oy+88} {ox-20},{oy+88} {ox-38},{oy+70} Z" fill="url(#body)"/>')
# wings folded at the sides
parts.append(f'<path d="M{ox-36},{oy+66} C{ox-58},{oy+30} {ox-50},{oy-6} {ox-26},{oy-14} C{ox-30},{oy+20} {ox-28},{oy+46} {ox-20},{oy+76} Z" fill="#c9a96b" opacity="0.9"/>')
parts.append(f'<path d="M{ox+36},{oy+66} C{ox+58},{oy+30} {ox+50},{oy-6} {ox+26},{oy-14} C{ox+30},{oy+20} {ox+28},{oy+46} {ox+20},{oy+76} Z" fill="#c9a96b" opacity="0.9"/>')
hx, hy = ox + 4, oy - 112
parts.append(f'<path d="M{hx+12},{hy-2} L{hx+24},{hy+3} L{hx+12},{hy+7} Z" fill="#e8d9a8"/>')  # beak
parts.append(f'<ellipse cx="{hx+3}" cy="{hy-1}" rx="5" ry="3.6" fill="#ffffff"/>')       # face mark
parts.append(f'<circle cx="{hx+4}" cy="{hy-1}" r="2" fill="#0b1630"/>')                  # eye
for dx, h in [(-8, 30), (0, 36), (8, 30), (-15, 22), (15, 22)]:
    tx, ty = hx + dx * 1.3, hy - 12 - h
    parts.append(f'<line x1="{hx}" y1="{hy-12}" x2="{tx:.1f}" y2="{ty:.1f}" stroke="#6fa8ec" stroke-width="1.6"/>')
    parts.append(f'<circle cx="{tx:.1f}" cy="{ty:.1f}" r="4" fill="#6fa8ec"/>')

svg = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}">
  <title>hera</title>
  <defs>
    <clipPath id="inner"><polygon points="{hexpts(0.935)}"/></clipPath>
    <linearGradient id="bg" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#17294a"/>
      <stop offset="1" stop-color="#0a1326"/>
    </linearGradient>
    <radialGradient id="fan" cx="{ox}" cy="{oy}" r="{R}" gradientUnits="userSpaceOnUse">
      <stop offset="0.15" stop-color="#0f5c4a"/>
      <stop offset="0.75" stop-color="#1b7a5e"/>
      <stop offset="1" stop-color="#2a9d8f"/>
    </radialGradient>
    <linearGradient id="body" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#3f8ae0"/>
      <stop offset="1" stop-color="#1c4f96"/>
    </linearGradient>
  </defs>
  <polygon points="{hexpts(1)}" fill="#F37726"/>
  <polygon points="{hexpts(0.935)}" fill="url(#bg)"/>
  <g clip-path="url(#inner)">
{chr(10).join("    " + p for p in parts)}
  </g>
  <text x="260" y="527" text-anchor="middle" font-family="Helvetica Neue, Helvetica, Arial, sans-serif" font-size="92" font-weight="600" letter-spacing="3" fill="#ffffff">hera</text>
</svg>
'''
open("peacock.svg", "w").write(svg)
