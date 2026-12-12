"""Draw the paired source section and synthetic receipt scene from exact 4401."""
from html import escape
import json
from pathlib import Path

data = json.loads(Path(__file__).with_name("origins.json").read_text())
origins = data["origins"]
rays = data["signed"]
change = data["before_after"]
frame = change["registered_transport"]["charts"]["A"]
out = [
    '<svg xmlns="http://www.w3.org/2000/svg" width="1160" height="640" viewBox="0 0 1160 640" role="img" aria-labelledby="title desc">',
    '<title id="title">Two ZERO,ZERO localities: fixed source section and synthetic RE-STEP</title>',
    '<desc id="desc">The left panel uses native A world Z and Y. The right panel uses a plan projection of the computational terminal and Head in A. No installed camera is plotted.</desc>',
    '<rect width="1160" height="640" fill="#fbfaf7"/>',
    '<path d="M 579 112 V 535 M 36 553 H 1124" fill="none" stroke="#aab9bb"/>',
]


def text(x, y, s, size=14, color="#243940"):
    out.append(f'<text x="{x}" y="{y}" font-family="DejaVu Sans,sans-serif" fill="{color}" font-size="{size}">{escape(s)}</text>')


def line(path, projection, color, dashed=False):
    xy = " ".join(f"{x:.3f},{y:.3f}" for x, y in map(projection, path))
    dash = ' stroke-dasharray="6 4"' if dashed else ""
    out.append(f'<polyline points="{xy}" fill="none" stroke="{color}" stroke-width="2" {dash}/>')


def point(p, projection, color, label, dx=8, dy=-8):
    x, y = projection(p)
    out.append(f'<circle cx="{x:.3f}" cy="{y:.3f}" r="5" fill="{color}"/>')
    text(x + dx, y + dy, label, 12, color)


def side(p):
    return 126 + (p[2] + 3.3) * 132, 482 - (p[1] - .4) * 114


def plan(p):
    return 674 + (p[0] - 2.8) * 168, 478 - (p[2] + 3.25) * 125


text(36, 49, "Two ZERO,ZERO localities", 29)
text(36, 77, "Exact 4401 source sections and an isolated computational RE-STEP", 14)
text(36, 127, "World A section (+Z right, +Y up)", 18)
text(612, 127, "Receipt transport in A plan (+X right, +Z up)", 18)
text(36, 151, "Independent X localities are projected into one section.", 12)
text(612, 151, "Fixed registers stay anchored. The small carried mark is a unit probe.", 12)
line(rays["chest_to_seam"]["a"], side, "#147075")
line(rays["chest_to_cage"]["a"], side, "#936320")
line(rays["chest_to_nozzle_reference"]["a"], side, "#915182", True)
line(rays["monitor_center_to_stock_lower_left"]["a"], side, "#527e65", True)
point(change["fixed_chest"], side, "#147075", "Chest landmark", -93, -10)
point(origins["monitor_stock_center"], side, "#147075", "SEAM / Monitor CENTER")
point(change["fixed_nozzle_reference"], side, "#915182", "Finished Table / Nozzle reference", 9, -9)
point(origins["cage"]["center"], side, "#936320", "Cage center")
point(rays["monitor_center_to_stock_lower_left"]["a"][1], side, "#527e65", "Stock lower-left (X also changes)", 9, 18)
text(36, 516, "Chest→SEAM 2.186892773  ·  Chest→Cage 1.580921471  ·  Stock half-diagonal 1.5", 12)

points = change["carried_unmounted_probe"]["A"]["probe"]
line([frame["terminal"], frame["head"]], plan, "#254c8c")
line([frame["terminal"], points[0]], plan, "#967a22", True)
line([frame["head"], points[1]], plan, "#967a22", True)
point(frame["terminal"], plan, "#254c8c", "TURN 1 · preceding terminal", -30, 25)
point(frame["head"], plan, "#254c8c", "TURN 2 · succeeding Head", 8, -11)
point(points[0], plan, "#967a22", "Before probe", -48, -12)
point(points[1], plan, "#967a22", "Carried probe", 8, -12)
point(change["fixed_chest"], plan, "#147075", "Fixed chest", -12, -12)
point(change["fixed_nozzle_reference"], plan, "#915182", "Fixed Table reference", -62, 20)
text(612, 516, "Signed Δ about A +Y: −1.25°  ·  A/B inverse verified  ·  mounted receipt absent", 12)
text(36, 582, "The √2 witness uses the full TWO local corner (−1,−1). The finite Pocketing corner and the actual stock lower-left differ.", 14)
text(36, 610, "Exact machine camera basis, optical aperture and CENTER-to-lower-left presentation calibration remain unregistered.", 13)
out.append("</svg>")
print("\n".join(out))
