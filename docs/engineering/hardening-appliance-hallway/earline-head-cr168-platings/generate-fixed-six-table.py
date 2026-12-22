"""Regenerate the fixed SIX and ONE Table annotations from the filed operands."""
import json
from pathlib import Path

from generate import INK, MUTED, RED, TEAL, YELLOW, Sheet

BASIS = Path(__file__).with_name("fixed-six-table-evidence.json")
data = json.loads(BASIS.read_text())
arc, table = data["arc"], data["twoPivots"]
sheet = Sheet(
    "Fixed SIX and ONE Table",
    "Filed A04 arc and ordered detached Table pivots with separate edge and CENTER.",
    995,
)


def stroke(points, color, width=1.5, dashed=False):
    xy = " ".join(f"{x:.2f},{y:.2f}" for x, y in points)
    dash = ' stroke-dasharray="4 4"' if dashed else ""
    sheet.elements.append(
        f'<polyline points="{xy}" fill="none" stroke="{color}" stroke-width="{width}"{dash}/>'
    )


def mark(point, color, radius=4):
    x, y = point
    sheet.elements.append(f'<circle cx="{x:.2f}" cy="{y:.2f}" r="{radius}" fill="{color}"/>')


sheet.text(21, 94, "Source comparisons · EX-TENTS", 14, MUTED)
sheet.rectangle(18, 111, 354, 245, "#fff", "#b8d0d0", 7)
sheet.text(30, 138, "THREE · fixed reference", 17, INK, 700)
sheet.text(30, 161, "Filed A04 overlay spans +X to −Z", 13, MUTED)
origin = arc["finishCenter"]


def arc_projection(point):
    return 72 + 57 * (point[0] - origin[0]), 294 + 57 * (point[2] - origin[2])


for name, color in [("FOUR", YELLOW), ("EIGHT", "#608ab0"), ("SIX", TEAL)]:
    points = arc["variations"][name]["points"]
    stroke(list(map(arc_projection, points)), color, 2.6 if name == "SIX" else 1.35, name != "SIX")
stroke([(55, 294), (201, 294)], MUTED, 1)
stroke([(72, 311), (72, 176)], MUTED, 1)
mark(arc_projection(origin), INK, 3)
sheet.text(201, 299, "+X", 12, MUTED)
sheet.text(47, 180, "−Z", 12, MUTED)
sheet.text(221, 201, "SIX radius 1.50", 13, TEAL, 650)
sheet.text(221, 222, "25 quarter samples", 13)
sheet.text(221, 243, "FOUR −.50", 13, YELLOW)
sheet.text(221, 264, "EIGHT +.50", 13, "#305b83")
sheet.text(30, 336, "Original THREE arc metric and mounting open.", 13, MUTED)

sheet.text(21, 393, "ONE Table · ordered comparison", 17, INK, 700)
sheet.text(21, 417, "Signed A projections · recentered by panel", 13, MUTED)
titles = ["At rest", "1   UP OVER · first pivot", "2   UP AROUND ABOUT · carried axis"]
captions = ["Bar · separate native axis", "Historic +45° comparison", "Historic +90° comparison"]

for i, pose in enumerate(table["poses"]):
    y = 438 + i * 142
    cx, cy, cz = pose["center"]
    sheet.rectangle(18, y, 354, 130, "#fff", "#b8d0d0", 7)
    sheet.text(30, y + 23, titles[i], 15, INK, 650)

    def project(point):
        x, up, z = point
        return 192 + 31 * ((x - cx) + .48 * (z - cz)), y + 69 - 22 * ((up - cy) + .47 * (z - cz))

    stroke(list(map(project, pose["upperRim"])), TEAL)
    stroke(list(map(project, pose["upperBore"])), MUTED, 1.25)
    if i == 0:
        stroke(list(map(project, table["nativeBar"])), RED, 1.5, True)
    sheet.text(31, y + 121, captions[i], 12, RED if i == 0 else MUTED)
    mark(project(pose["edge"]), YELLOW, 4.3)
    mark(project(pose["center"]), INK, 4.3)

mark((29, 884), YELLOW)
sheet.text(41, 889, "Near edge", 14, YELLOW, 650)
mark((180, 884), INK)
sheet.text(192, 889, "CENTER in bore", 14, INK, 650)
sheet.text(22, 926, "Inverse undoes stage 2, then stage 1.", 14, MUTED)
sheet.text(22, 953, "Common Bar/Table/PITON mount unqualified.", 13, RED, 650)
sheet.text(22, 979, "AT REST YELLOW", 12, TEAL, 700)
sheet.save("fixed-six-table-pivots.svg")
