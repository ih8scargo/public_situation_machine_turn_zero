"""Generate Head A source Platings from the sealed native comparisons."""
import json
from math import cos, radians, sin
from pathlib import Path

from generate import INK, MUTED, RED, TEAL, YELLOW, Sheet

DATA = json.loads(Path(__file__).with_name("two-centers-evidence.json").read_text())
ground, monitor, _projected = DATA["nativeCircles"]


def stroke(sheet, points, paint, dash=False):
    coords = " ".join(f"{x:.2f},{y:.2f}" for x, y in points)
    dashes = ' stroke-dasharray="4 4"' if dash else ""
    sheet.elements.append(
        f'<polyline points="{coords}" fill="none" stroke="{paint}" stroke-width="1.6"{dashes}/>'
    )


def mark(sheet, xy, paint, radius=4):
    x, y = xy
    sheet.rectangle(x - radius, y - radius, radius * 2, radius * 2, paint, radius=radius)


plate = Sheet("Two CENTERs and Crossing",
    "Separate native circle planes, common reference endpoint W, and the finite groundward miss.", 822)
plate.text(22, 90, "World A · side section · EX-TENTS", 14, MUTED)
plate.rectangle(18, 107, 354, 332, "#fff", "#bcced1", 6)


def side(point):
    _, y, z = point
    return 199 + 62 * (z + 3), 240 - 46 * y


eye, W = monitor["a"]["ray"]
_, P = ground["a"]["ray"]
G = ground["a"]["fixed"]
K = monitor["a"]["fixed"]
ground_cut = ground["a"]["before"]["forward"]["point"]
_, gy = side(G)
kx, ky = side(K)
plate.line(43, gy, 344, gy, MUTED)
plate.line(kx, 131, kx, 293, MUTED)
section = DATA["registeredProjectioningCrossing"]["sectionAtX3A"]
stroke(plate, list(map(side, section)), "#8c83a5", True)
plate.text(240, 248, "Ground", 11, MUTED)
plate.text(192, 278, "Dashed violet · native FOUR section", 11, MUTED)
stroke(plate, list(map(side, [eye, W])), TEAL)
stroke(plate, list(map(side, [W, P])), YELLOW)
stroke(plate, list(map(side, [P, ground_cut])), RED, True)
for point, color in [(G, TEAL), (K, YELLOW), (W, TEAL), (eye, TEAL), (P, YELLOW), (ground_cut, RED)]:
    mark(plate, side(point), color)
plate.text(228, 123, "W · common endpoint", 12, TEAL, 700)
plate.text(117, 159, "Fixed Eye", 12, TEAL)
plate.text(94, 180, "Sacral P", 12, YELLOW)
plate.text(277, 205, "K · Bar plane", 12, YELLOW)
plate.text(157, 258, "G · Ground", 12, TEAL, 650)
plate.text(31, 277, "Extended MISS", 12, RED, 650)
plate.line(38, 159, 38, 135, MUTED)
plate.line(38, 159, 61, 159, MUTED)
plate.text(30, 130, "+Y", 11, MUTED)
plate.text(65, 163, "+Z", 11, MUTED)
plate.text(26, 316, "Across ends at W (t=1). Down starts at W.", 13, INK, 600)
plate.paragraph(26, 340, "Down stays in FOUR. Its extended cut misses grounded HERE by .015385.")
plate.text(26, 400, "FOUR cuts K. It stays .723912 above Ground.", 13, INK, 650)
plate.text(26, 421, "Common mounted receiver open", 13, RED, 650)

plate.text(22, 471, "Original rims · own plane in each panel", 16, INK, 650)
for item, x, detail, caption, color in [
    (ground, 18, "G · Ground plane", "radius 1.50", TEAL),
    (monitor, 200, "K · Monitor plane", "radius 2.00", YELLOW),
]:
    plate.rectangle(x, 487, 172, 186, "#fff", "#bcced1", 6)
    plate.text(x + 11, 512, detail, 14, color, 650)
    center = item["a"]["fixed"]
    axis = 2 if item is ground else 1
    positions = [(x + 86 + 27 * (p[0] - center[0]), 578 - 27 * (p[axis] - center[axis]))
                 for p in item["rim"]]
    stroke(plate, positions, color)
    mark(plate, (x + 86, 578), color, 3)
    plate.text(x + 11, 655, caption, 13, MUTED)
plate.paragraph(22, 712, "The Ground rim stops .50 short of the common supporting-plane line.")
plate.paragraph(22, 770, "Same A/B sources. HEAD/TAIL mounting held.")
plate.save("two-centers-crossing.svg")

one = Sheet("STANDING UP BY ONE",
    "Stationary Ground, axle, and Seat with the conditional carried ZERO and distinct movement offices.", 828)
one.text(22, 92, "World A · candidate −90° about +X", 14, MUTED)
one.rectangle(18, 109, 354, 237, "#fff", "#bcced1", 6)
Q = DATA["quarterTurn"]
zero, mid, seat, opposite = Q["posesA"]
origin = Q["pivotA"]


def map_yz(q):
    return 149 + 103 * (q[2] - origin[2]), 225 - 83 * (q[1] - origin[1])


points = [map_yz([origin[0], origin[1] + sin(radians(i)), origin[2] + cos(radians(i))])
          for i in range(91)]
stroke(one, list(map(map_yz, [origin, zero])), MUTED)
stroke(one, list(map(map_yz, [origin, seat])), INK)
stroke(one, points, TEAL)
for p, color in [(origin, INK), (zero, INK), (mid, TEAL), (seat, TEAL), (opposite, RED)]:
    mark(one, map_yz(p), color)
one.text(35, 142, "Seat ONE", 13, TEAL, 650)
one.text(223, 158, "Carried ZERO", 13, TEAL, 650)
one.text(251, 248, "WORLD ZERO", 13, INK, 650)
one.text(44, 231, "Axle foot G", 13)
one.text(160, 310, "+90° gives DOWN", 13, RED, 650)
one.line(53, 309, 53, 285, MUTED)
one.line(53, 309, 78, 309, MUTED)
one.text(45, 280, "+Y", 11, MUTED)
one.text(82, 313, "+Z", 11, MUTED)
one.text(22, 390, "ONE · shared extent, separate offices", 16, INK, 650)
one.paragraph(22, 414, "WORLD ZERO to G is one along −Z. G to Seat is one along +Y. The inverse returns the carried point only.")
one.text(22, 502, "HEAD holds · TAIL may advance", 16, INK, 650)
one.paragraph(22, 527, "Elect one movement on the same COB. A conflicting or duplicate request supplies no qualified passage.")
one.text(22, 610, "Prospective opening → same Pocketing", 15, INK, 650)
one.paragraph(22, 636, "Second Confirmationing needs its own Holding, material, finite seating and release guards.")
one.paragraph(22, 714, "Native CLICK belongs to a qualified receipt. Mounted ZERO carry and C1/C2 stay open.")
one.text(22, 799, "ROUND ONE · AT REST YELLOW", 13, TEAL, 650)
one.save("upstanding-one.svg")
