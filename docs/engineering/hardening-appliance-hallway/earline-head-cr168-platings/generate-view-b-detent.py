"""Generate Head A's source-only View B and Detent sheets."""
import json
from pathlib import Path

from generate import INK, MUTED, RED, TEAL, YELLOW, Sheet

DATA = json.loads(Path(__file__).with_name("view-b-detent-evidence.json").read_text())


def mark(sheet, x, y, color):
    sheet.rectangle(x - 3, y - 3, 6, 6, color, radius=3)


bearing = Sheet("View B and Bearing",
    "World A side section, distinct VIEW order and a finite Monitor conic control.", 882)
bearing.text(22, 90, "World A · signed Y–Z · unequal scales", 14, MUTED)
bearing.rectangle(18, 104, 354, 322, "#fff", "#bacbd2", 7)
scale = 27
def section(point):
    _, y, z = point
    return 90 + 73 * (z + 3), 372 - scale * y

g = DATA["native"]["ground"]["center"]
seat = DATA["native"]["seat"]
trial = DATA["bearingTrial"]["A"]
upper, pin = trial["line"]
x, y = section(g)
sx, sy = section(seat)
hx, hy = section(upper)
px, py = section(pin)
mx, _ = section(DATA["native"]["monitor"]["center"])
bearing.line(41, y, 341, y, MUTED)
bearing.line(mx, 282, mx, 400, YELLOW)
bearing.line(hx, hy, px, py, TEAL)
bearing.line(px, py, x, y, RED, True)
bearing.line(x, y, sx, sy, INK)
for point, color in [(g, INK), (seat, INK), (upper, TEAL), (pin, TEAL)]:
    mark(bearing, *section(point), color)
bearing.text(101, hy + 3, "YT TOWARD XT · prepared reference", 13, TEAL, 650)
bearing.text(103, py + 4, "PIN P · finite end", 13, TEAL, 650)
bearing.text(103, sy + 4, "Seat ONE", 13)
bearing.text(103, y - 7, "Groundward axle foot", 13)
bearing.text(mx + 8, 275, "Monitor", 13, YELLOW, 650)
bearing.text(32, 408, "Dashed extension · 2.4 EX-TENTS", 13, RED)

bearing.text(22, 465, "VIEW A · FIVE–SIX–NINE", 15, TEAL, 650)
bearing.text(22, 492, "VIEW B · SIX–FIVE–NINE", 15, TEAL, 650)
bearing.paragraph(22, 520, "Same held NINTH center through the signed chart. VIEW order and owner remain distinct.")

bearing.text(22, 592, "Square OVER Circle · fixed Eye control", 16, INK, 650)
bearing.rectangle(35, 622, 139, 138, "#fff", "#bacbd2", 3)
points = DATA["viewAndCircle"]["perspectiveControl"]["finiteProfileA"]
for first, last in zip(points, points[1:]):
    def image_point(point):
        return 35 + 34.75 * (point[0] - 1), 622 + 34.5 * (2.4 - point[1])
    bearing.line(*image_point(first), *image_point(last), TEAL)
bearing.paragraph(186, 644, "Ground Circle radius 1.50. Fixed Eye gives an open conic on the Monitor.", columns=23)
bearing.paragraph(22, 796, "This finite projection is a control. The mounted VIEW B Circle remains open.")
bearing.text(22, 854, "A/B inverse preserves the original source.", 13, MUTED)
bearing.save("view-b-bearing.svg")

detent = Sheet("RE-CLASPING and Detent",
    "The historical mechanical stops, current native guard and held same-occurrence contacts.", 848)
detent.text(22, 90, "Separate source records and authorities", 14, MUTED)

for y, title, lines, color in [
    (115, "Intermediate notch", ["Candidate view bearing or crossing event.", "90° travel in the drawer does not hold."], TEAL),
    (228, "Historical 180° Detent", ["Coupled purchases reach full travel.", "Mechanical travel holds. Regard stays free.", "Deliberate Release permits Return."], TEAL),
    (361, "Prospective C1 → C2", ["S-E-A-M exit → transverse Bar entry.", "Straight incoming Ribbon, one elected Line,", "one tracked owner-local occurrence."], YELLOW),
    (494, "Current native RE-CLASPING", ["Dry PRETEND displays No TURN.", "Originating Face A needs current LOCK,", "authorized source and deliberate confirmation."], TEAL),
]:
    detent.rectangle(18, y, 354, 112 if len(lines) == 3 else 93, "#fff", "#bacbd2", 6)
    detent.text(30, y + 27, title, 17, color, 650)
    for i, line in enumerate(lines):
        detent.text(30, y + 52 + 19 * i, line, 13, INK)
detent.text(22, 649, "First opening · prospective", 16, INK, 650)
detent.text(22, 678, "Second confirmation · same Pocketing", 15, INK, 650)
detent.paragraph(22, 707, "Historical sequence. A later native receipt has its own guard and authority.")
detent.text(22, 783, "Two contacts and common detent join held", 14, RED, 650)
detent.save("reclasp-detent.svg")
