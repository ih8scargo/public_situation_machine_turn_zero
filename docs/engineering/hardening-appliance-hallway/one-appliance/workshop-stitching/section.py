"""Draw the analytical Seat section and plan from the signed ledger."""
from html import escape
import json
from pathlib import Path

d = json.loads(Path(__file__).with_name("stitch.json").read_text())
seat = d["axle_and_seat"]
passage = d["bearing_and_passage"]
tail = d["tail_and_regarding"]
parts = [
    '<svg xmlns="http://www.w3.org/2000/svg" width="1120" height="680" viewBox="0 0 1120 680" role="img" aria-labelledby="t d">',
    '<title id="t">Traversaling Seat and MIXING REGION, signed section and plan</title>',
    '<desc id="d">Two orthogonal views of the signed data. U3 clears the selected stock while the vertical probe meets the Pan. The Post, sacral datum, trial hip patches and held Tail retain their own coordinates.</desc>',
    '<rect width="1120" height="680" fill="#fbfaf7"/>',
]


def text(x, y, message, size=14, color="#25353c"):
    parts.append(f'<text x="{x}" y="{y}" fill="{color}" font-family="DejaVu Sans,sans-serif" font-size="{size}">{escape(message)}</text>')


def path(points, projection, color, width=2, dashed=False, fill="none"):
    coords = " ".join(f"{x:.3f},{y:.3f}" for x, y in map(projection, points))
    dash = ' stroke-dasharray="6 4"' if dashed else ""
    parts.append(f'<polyline points="{coords}" fill="{fill}" stroke="{color}" stroke-width="{width}"{dash}/>')


def point(p, projection, color, radius=4):
    x, y = projection(p)
    parts.append(f'<circle cx="{x:.3f}" cy="{y:.3f}" r="{radius}" fill="{color}"/>')


def box(bounds, horizontal, vertical, projection, color, fill):
    lo, hi = bounds
    vertices = []
    for x, y in ((lo[horizontal], lo[vertical]), (hi[horizontal], lo[vertical]),
                 (hi[horizontal], hi[vertical]), (lo[horizontal], hi[vertical]),
                 (lo[horizontal], lo[vertical])):
        p = [0, 0, 0]
        p[horizontal], p[vertical] = x, y
        vertices.append(p)
    path(vertices, projection, color, 1.5, fill=fill)


def elevation(p):
    return 64 + (p[2] + 3.5) * 288, 513 - p[1] * 260


def plan(p):
    return 859 + (p[0] - 3) * 365, 183 + (p[2] + 3.4) * 370


text(36, 47, "Traversaling Seat and MIXING REGION", 28)
text(36, 75, "World A source geometry projected into two planes. Heights, depths and contact phases retain their measured offices.", 14)
text(36, 117, "Sagittal projection (+Z right, +Y up)", 19)
text(624, 117, "Seat plan (+X right, +Z down)", 19)
text(36, 142, "Separate X sections.", 12)
text(624, 142, "Patches at Pan top. Square markers indicate the tested rear-lower corners.", 12)
parts.append('<path d="M 574 102 V 536 M 36 548 H 1084" stroke="#bcc4c1" fill="none"/>')

box([[2.6, .12, -3.4], [3.4, .85, -2.6]], 2, 1, elevation, "#788c89", "#e3ece7")
box([[2.94, 0, -3.06], [3.06, .94, -2.94]], 2, 1, elevation, "#627887", "#b6c8d5")
box(seat["cushion_trial"], 2, 1, elevation, "#860f60", "#ecdce8")
box(seat["pan"], 2, 1, elevation, "#324a51", "#85979b")
path([seat["post"]["a"][0], [3, 1.36, -3]], elevation, "#385476", 1.5, True)
path(seat["groundward_zero_to_seated_one"]["a"], elevation, "#6a5037", 1, True)
path(passage["u3"]["a"], elevation, "#0b734f", 3)
path(passage["vertical"]["a"], elevation, "#af463e", 2, True)
path([[3.18, .92, -3.02], [3.18, 1.47, -3.02]], elevation, "#af463e", 1.6, True)
point([3.18, 1.04, -3.02], elevation, "#af463e")
point(seat["seated_one_to_sacral"]["a"][1], elevation, "#693880")
point(seat["post"]["a"][0], elevation, "#385476")
point(tail["nearest_six_to_upper_axle_edge"]["a"][0], elevation, "#bc6b09")
point(passage["u3"]["a"][1], elevation, "#0b734f")
text(366, 166, "U3 fore-oblique", 13, "#0b734f")
text(267, 205, "Vertical control", 13, "#af463e")
text(65, 195, "Cushion trial", 12, "#860f60")
text(65, 225, "Sacral depth .75", 12, "#693880")
text(313, 249, "Pan", 12)
text(234, 284, "Station 24", 12, "#af463e")
text(223, 306, "Local edge candidate", 12, "#9c4d06")
text(101, 429, "MIXING survey", 13)
text(200, 506, "Post / Axle", 12, "#385476")
text(485, 524, "World ZERO", 12, "#6a5037")

box(seat["pan"], 0, 2, plan, "#324a51", "#eef3f1")
box(seat["cushion_trial"], 0, 2, plan, "#905777", "none")
for hip, color in zip(seat["hips"], ("#975319", "#28668b")):
    rect = hip["trial_contact_vertices_a"]
    path([*rect, rect[0]], plan, color, 2, fill="#f6e2ba" if hip["side"] == "XT" else "#d4ebf5")
    contact, corner = hip["contact_to_rear_lower_corner"]["a"]
    path([contact, corner], plan, color, 1.2, True)
    point(contact, plan, color)
    x, y = plan(corner)
    parts.append(f'<rect x="{x-4:.2f}" y="{y-4:.2f}" width="8" height="8" fill="{color}"/>')
point(seat["seated_one_to_sacral"]["a"][1], plan, "#693880")
point(seat["seated_one_to_sacral"]["a"][0], plan, "#385476")
text(664, 196, "YT rear corner", 12, "#28668b")
text(993, 196, "XT rear corner", 12, "#975319")
text(889, 263, "Sacral", 12, "#693880")
text(871, 343, "Seat ONE", 12, "#385476")
text(635, 482, "Each contact patch .12 × .12, area .0144.", 13)
text(635, 504, "The anatomical center is .08 above its trial patch.", 13)
text(635, 526, "The footprint map locates the corners; loaded corner contact is held.", 13)

text(36, 582, "Signed joins retained for inspection", 17)
text(36, 610, "Axle edge contact at t=1  ·  Tail separation 1.593165094  ·  Cushion/Pan fore-oblique clear in its tested scope", 13)
text(36, 633, "Floor→Door local −90° about +Z, lower jamb +.64 UP  ·  Cage center→embodied comparison inverse available", 13)
text(36, 656, "Numbers and source custody in stitch.json, native.json and the Workshop inheritance register.", 12, "#52676c")
parts.append("</svg>")
print("\n".join(parts))
