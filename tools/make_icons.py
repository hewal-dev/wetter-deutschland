import math, sys, os
out = sys.argv[1]
DEFS = '''<defs>
<radialGradient id="sun" cx="40%" cy="35%" r="70%"><stop offset="0" stop-color="#fff176"/><stop offset="0.55" stop-color="#ffc107"/><stop offset="1" stop-color="#ff8f00"/></radialGradient>
<linearGradient id="cloud" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffffff"/><stop offset="1" stop-color="#dfe6ef"/></linearGradient>
<linearGradient id="dark" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#b9c3d0"/><stop offset="1" stop-color="#8794a6"/></linearGradient>
<linearGradient id="storm" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#8f86b8"/><stop offset="1" stop-color="#5d5687"/></linearGradient>
<linearGradient id="moon" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#fff8d6"/><stop offset="1" stop-color="#f2d675"/></linearGradient>
</defs>'''

def cloud(dx=0, dy=0, s=1.0, fill="url(#cloud)", stroke="#8a98ab"):
    d = "M20,50 H46 A10,10 0 0 0 47,30 A14,14 0 0 0 20,28 A11,11 0 0 0 20,50 Z"
    return f'<g transform="translate({dx},{dy}) scale({s})"><path d="{d}" fill="{fill}" stroke="{stroke}" stroke-width="2" stroke-linejoin="round"/></g>'

def sun(cx, cy, r, rays=True):
    parts = []
    if rays:
        for i in range(8):
            a = i * math.pi / 4
            x1, y1 = cx + math.cos(a) * (r + 4), cy + math.sin(a) * (r + 4)
            x2, y2 = cx + math.cos(a) * (r + 10), cy + math.sin(a) * (r + 10)
            parts.append(f'<line x1="{x1:.1f}" y1="{y1:.1f}" x2="{x2:.1f}" y2="{y2:.1f}" stroke="#ffa000" stroke-width="3.5" stroke-linecap="round"/>')
    parts.append(f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="url(#sun)" stroke="#f57c00" stroke-width="1.5"/>')
    return "".join(parts)

def moon(cx, cy, r):
    # Sichel: Kreis minus versetzter Kreis
    return (f'<path d="M{cx+r*0.35:.1f},{cy-r:.1f} A{r},{r} 0 1 0 {cx+r:.1f},{cy+r*0.4:.1f} '
            f'A{r*0.8:.1f},{r*0.8:.1f} 0 0 1 {cx+r*0.35:.1f},{cy-r:.1f} Z" fill="url(#moon)" stroke="#d4b23c" stroke-width="1.5" stroke-linejoin="round"/>')

def drops(xs, y, color="#2f8fff"):
    return "".join(f'<path d="M{x},{y} q-3.5,6 0,8 q3.5,-2 0,-8 z" fill="{color}" stroke="{color}" stroke-width="1.5" stroke-linejoin="round" transform="rotate(15 {x} {y+4})"/>' for x in xs)

def flake(x, y, r=4.5, color="#ffffff", edge="#6f7d90"):
    # Weiße Flocke mit dunklem Rand: hebt sich von Regen (blau) ab und bleibt auf heller wie dunkler Leiste sichtbar
    arms = [(x - math.cos(i * math.pi / 3) * r, y - math.sin(i * math.pi / 3) * r,
             x + math.cos(i * math.pi / 3) * r, y + math.sin(i * math.pi / 3) * r) for i in range(3)]
    s = []
    for stroke, width in ((edge, 4.2), (color, 2.2)):
        for x1, y1, x2, y2 in arms:
            s.append(f'<line x1="{x1:.1f}" y1="{y1:.1f}" x2="{x2:.1f}" y2="{y2:.1f}" stroke="{stroke}" stroke-width="{width}" stroke-linecap="round"/>')
    return "".join(s)

def svg(body):
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" width="64" height="64">{DEFS}{body}</svg>\n'

icons = {
    "clear-day": sun(32, 32, 14),
    "clear-night": moon(30, 32, 18),
    "partly-cloudy-day": sun(24, 24, 10) + cloud(4, 6, 0.95),
    "partly-cloudy-night": moon(28, 22, 15) + cloud(4, 6, 0.95),
    "cloudy": cloud(4, -10, 0.8, "url(#dark)", "#6f7d90") + cloud(2, 6, 0.92),
    "fog": cloud(0, -6, 1.0) + "".join(f'<line x1="{x1}" y1="{y}" x2="{x2}" y2="{y}" stroke="#a4afbe" stroke-width="3.5" stroke-linecap="round"/>' for x1, x2, y in [(10, 46, 50), (18, 54, 57)]),
    "wind": "".join([
        '<path d="M6,24 H38 a7,7 0 1 0 -7,-7" fill="none" stroke="#3fbfc4" stroke-width="4" stroke-linecap="round"/>',
        '<path d="M6,34 H48 a7,7 0 1 1 -7,7" fill="none" stroke="#26a5ab" stroke-width="4" stroke-linecap="round"/>',
        '<path d="M12,44 H30" fill="none" stroke="#3fbfc4" stroke-width="4" stroke-linecap="round"/>']),
    "rain": cloud(0, -10, 1.0, "url(#dark)", "#6f7d90") + drops([20, 31, 42], 46),
    "sleet": cloud(0, -10, 1.0, "url(#dark)", "#6f7d90") + drops([20, 42], 46) + flake(31, 52, 4.5),
    "snow": cloud(0, -10, 1.0) + flake(20, 50) + flake(32, 56) + flake(44, 50),
    "hail": cloud(0, -10, 1.0, "url(#dark)", "#6f7d90") + "".join(f'<circle cx="{x}" cy="{y}" r="3.6" fill="#ffffff" stroke="#5aa9e6" stroke-width="2"/>' for x, y in [(20, 49), (32, 55), (44, 49)]),
    "thunderstorm": cloud(0, -10, 1.0, "url(#storm)", "#4a4470") + '<path d="M34,40 L24,54 H32 L28,63 L42,47 H34 L38,40 Z" fill="#ffd600" stroke="#f57f17" stroke-width="1.5" stroke-linejoin="round"/>',
}
os.makedirs(out, exist_ok=True)
for name, body in icons.items():
    open(os.path.join(out, name + ".svg"), "w").write(svg(body))
# Wassertropfen und Sonne klein für Kennzahlen
open(os.path.join(out, "drop.svg"), "w").write(svg('<path d="M32,8 C22,24 16,32 16,40 a16,16 0 0 0 32,0 C48,32 42,24 32,8 Z" fill="#2f8fff" stroke="#1565c0" stroke-width="2"/>'))
open(os.path.join(out, "sun-small.svg"), "w").write(svg(sun(32, 32, 13)))
print(sorted(os.listdir(out)))
