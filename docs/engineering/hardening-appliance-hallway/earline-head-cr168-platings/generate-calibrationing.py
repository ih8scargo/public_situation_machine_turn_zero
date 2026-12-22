"""Generate the two continuing CR-168 Head A plates from the filed readback."""
import json
from math import hypot
from pathlib import Path

from generate import INK, MUTED, RED, TEAL, YELLOW, Sheet

DATA = json.loads(Path(__file__).with_name("calibrationing.json").read_text())


def arrow(sheet, start, stop, color, dashed=False):
    x0, y0 = start
    x, y = stop
    dx, dy = x - x0, y - y0
    run = hypot(dx, dy)
    ux, uy = dx / run, dy / run
    sheet.line(x0, y0, x, y, color, dashed)
    for side in (-1, 1):
        sheet.line(x, y, x - 9 * ux - side * 4 * uy, y - 9 * uy + side * 4 * ux, color)


sheet = Sheet("Calibrationing and Collar",
              "Nominal Bump order and four distinct signed Collar office lines from the sealed native source.",
              684)
sheet.text(22, 92, "Nominal station intervals", 15, INK, 650)
positions = [0, *DATA["nominal"]["boundaries"]]
stations = DATA["nominal"]["stations"]
for i, (name, color) in enumerate([("BIG", TEAL), ("MEDIUM", "#22547c"), ("LITTLE", YELLOW)]):
    x = 28 + 132 * positions[i]
    width = 132 * (positions[i + 1] - positions[i])
    sheet.rectangle(x, 114, width, 30, color)
    sheet.text(x + 6, 134, name, 12, "#fff", 700)
for boundary, station in zip(positions, stations):
    x = 28 + 132 * boundary
    sheet.text(x - (17 if station == 5 else 3), 168, f"{station}  /  {boundary:g}", 12, MUTED)
sheet.paragraph(22, 198, "ONE–THREE–ONE half-section groups. Loaded lengths and cushion ledger open.")
sheet.text(22, 257, "Signed native A projection", 17, INK, 650)
sheet.text(22, 281, "Vertical Y and horizontal X − 0.4Z", 13, MUTED)

lines = DATA["native"]["A"]["lines"]
def project(p):
    x,y,z = p
    return 96 + 30 * ((x - 3) - .4 * (z + 3)), 465 - 24 * (y - 2.4)

for key, color in (("xtToXt", TEAL), ("xtTowardYt", "#22547c"), ("ytToXt", RED),
                   ("ytTowardYt", YELLOW)):
    points = [project(p) for p in lines[key]]
    if key == "ytToXt":
        points = [(x-8,y) for x,y in points]
    arrow(sheet, *points, color, key == "ytToXt")
sheet.text(30, 329, "P+6Y", 13, MUTED)
sheet.text(70, 483, "P", 14, INK, 700)
sheet.text(105, 492, "T", 14, YELLOW, 700)
sheet.text(278, 459, "P+6X", 14, TEAL, 700)
sheet.text(145, 354, "T+6Y", 14, YELLOW, 700)
sheet.text(22, 527, "P = (3, 2.4, −3)", 14, MUTED)
t=DATA["native"]["A"]["terminal"]
sheet.text(22, 551, f"T = ({t[0]:.6f}, {t[1]:g}, {t[2]:.6f})".replace("-", "−"), 14, MUTED)
sheet.paragraph(22, 583, "All four lines are SIX EX-TENTS in A and B. Dashed return is offset for legibility.")
sheet.paragraph(22, 635, "Groundward ONE, presentation Bar FOUR and Collar SIX keep their own sources.")
sheet.save("calibrationing.svg")

ribbon = Sheet("Ribbonating Passageway",
    "Ordered source and proposal offices with two unlocated finite contact conditions. Schematic only.", 725)
ribbon.text(22, 90, "Ordered inquiry · no mounted coordinates", 14, MUTED)
rows = [
    ("CUBICAL Letter Cage", "Recover one authored File and TERM."),
    ("BOBBINING STRINGING", "Keep CHAINING and the ONE Handle distinct."),
    ("Needle through bodily Slate", "PRETEND mounting near the Voicing region."),
    ("S-E-A-M to transverse Bar", "Straight ahead into the Bar."),
    ("Projectioning Crossing", "Same-occurrence receiver and return open."),
]
for i,(title,note) in enumerate(rows):
    y=108+i*73
    ribbon.rectangle(22,y,346,56,"#fff","#bacbd2",5)
    ribbon.text(34,y+23,title,16,INK,650)
    ribbon.text(34,y+44,note,13,MUTED)
    if i<len(rows)-1:
        arrow(ribbon,(42,y+57),(42,y+71),TEAL,True)
ribbon.text(22,499,"First unsupported material joint",16,RED,650)
ribbon.paragraph(22,523,"Two ordered, finite, directed contacts on one elected Line and same occurrence.")
ribbon.paragraph(22,578,"At every section file tangent, width and oriented normal with clearance and return.")
ribbon.paragraph(22,632,"Incoming twist withdrawn. Later twist, angle and hand remain unappointed.")
ribbon.text(22,698,"Native bound_intervals is NIL.",13,MUTED)
ribbon.save("ribbon-contact.svg")
