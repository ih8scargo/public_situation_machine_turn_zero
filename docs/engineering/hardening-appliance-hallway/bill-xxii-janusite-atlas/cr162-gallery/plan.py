"""Render the two signed CR-162 plan views from the reproducible native packet."""
from html import escape
import json
from pathlib import Path
from xml.etree import ElementTree

folder = Path(__file__).resolve().parent
data = json.loads((folder / "evidence.json").read_text())
svg = ['<svg xmlns="http://www.w3.org/2000/svg" width="1250" height="730" viewBox="0 0 1250 730" role="img" aria-labelledby="title desc">',
       '<title id="title">CR-162 reciprocal Gallery plan</title>',
       '<desc id="desc">Two equal-scale signed plans, B first then A, show the eight surveyed axes with distinct approach thresholds and finite jambs, the fixed landmarks, and a separate historical ROUNDABOUT path shared by both views. The worked ROOMING/01 read reverses station order. The Handle stands along UP, out of the plan.</desc>',
       '<defs><marker id="arrow" markerWidth="8" markerHeight="8" refX="6" refY="3" orient="auto" markerUnits="userSpaceOnUse"><path d="M0 0 L6 3 L0 6" fill="none" stroke="#005d62" stroke-width="1.4"/></marker></defs>',
       '<rect width="1250" height="730" fill="#f6f5ef"/>',
       '<style>text{font-family:system-ui,sans-serif;fill:#162b31}.title{font-size:30px;font-weight:700}.panel{font-size:20px;font-weight:700}.small{font-size:13px}.note{font-size:14px}.label{font-size:13px;font-weight:650;paint-order:stroke;stroke:#fcfcf8;stroke-width:4px;stroke-linejoin:round}</style>']


def label(x, y, text, style="label", anchor="start"):
    svg.append(f'<text x="{x:.2f}" y="{y:.2f}" class="{style}" text-anchor="{anchor}">{escape(text)}</text>')


def line(points, stroke, width, dash="", arrow=False):
    vertices = " ".join(f"{x:.2f},{y:.2f}" for x, y in points)
    marker = ' marker-end="url(#arrow)"' if arrow else ''
    pattern = f' stroke-dasharray="{dash}"' if dash else ''
    svg.append(f'<polyline points="{vertices}" fill="none" stroke="{stroke}" stroke-width="{width}"'
               f' stroke-linecap="round" stroke-linejoin="round"{pattern}{marker}/>')


def dot(x, y, radius, fill, stroke="none"):
    svg.append(f'<circle cx="{x:.2f}" cy="{y:.2f}" r="{radius}" fill="{fill}" stroke="{stroke}"/>')


label(35, 49, "Reciprocal Gallery plan", "title")
label(36, 79, "The same eight surveyed courses and fixed structure, read B first and then A.", "note")
scale = 45
for index, chart in enumerate(("B", "A")):
    panel_x = 35 + 600 * index
    origin_x, origin_y = panel_x + 291, 366
    svg.append(f'<rect x="{panel_x}" y="106" width="580" height="501" rx="12" fill="#fcfcf8" stroke="#c8d2cb"/>')
    label(panel_x + 16, 137, f"{chart} FROM its own HERE", "panel")
    label(panel_x + 16, 161, "+X′ right, +Y′ up   ·   UP is −Z′" if chart == "B" else "+X right, +Z up   ·   UP is +Y", "small")

    frame = data["references"][chart]
    eye = frame["bodies"]["a"]["here"]["eye"]
    depth = 1 if chart == "B" else 2

    def project(p):
        return origin_x + scale * (p[0] - eye[0]), origin_y - scale * (p[depth] - eye[depth])

    def world(p):
        x, y, z = p
        return [x + 3, z + 5.02, .4 - y] if chart == "B" else p

    table_min, table_max = data["fixed"]["table"]["bounds"]
    x1, y1 = project(world(table_min))
    x2, y2 = project(world(table_max))
    svg.append(f'<rect x="{min(x1,x2):.2f}" y="{min(y1,y2):.2f}" width="{abs(x2-x1):.2f}" height="{abs(y2-y1):.2f}" fill="#f4e6c9" stroke="#b49b63"/>')
    label(max(x1, x2) - 9, min(y1, y2) + 20, "Fixed Table", anchor="end")

    for edge in ("near", "far"):
        line([project(p) for p in frame["aperture"][edge]], "#b58133", 2, "4 4")
    nx, ny = project(frame["aperture"]["far"][1])
    label(nx + 6, ny - 11, "NINTH")
    two = [project(p) for p in frame["two"]["opening"]]
    line(two + [two[0]], "#a87330", 3)
    wx, wy = project(world(data["fixed"]["civic_two"]))
    dot(wx, wy, 4, "#a87330")
    label(wx - 8, wy + 17, "Civic TWO", anchor="end")
    a, b = data["fixed"]["screen"]["bounds"]
    line([project(world([a[0], a[1], a[2]])), project(world([b[0], b[1], b[2]]))], "#6c5749", 1.3, "3 3")

    historical = data["historical_roundabout"][chart]
    for path in historical["paths"]:
        line([project(p) for p in path["points"]], "#8366a6", 2.4, "5 4")
    gate = [project(p) for p in historical["door_boundary"]]
    line(gate, "#8366a6", 3)
    hx, hy = project(historical["paths"][0]["points"][0])
    dot(hx, hy, 3.2, "#8366a6")

    for course in data["courses"]:
        row = course[chart.lower()]
        worked = row["id"].endswith("/01")
        color = "#005d62" if worked else "#647e85"
        start, first, threshold = (project(p) for p in row["outward"])
        finite = project(row["finite"]["point"])
        line([start, first, threshold], color, 2.2 if worked else 1.25, arrow=worked)
        if worked:
            offset = [(x + 7, y + 6) for x, y in (threshold, first, start)]
            line(offset, color, 1.5, "3 3", arrow=True)
        line([threshold, finite], color, 1.35, "4 4")
        jamb = [project(p) for p in row["opening"]]
        line(jamb + [jamb[0]], color, 3)
        dot(*first, 3.6 if worked else 2.3, "#fcfcf8", color)
        dot(*threshold, 4 if worked else 2.7, color)
        fx, fy = finite
        label(fx + (10 if fx >= origin_x else -10), fy + (-7 if fy < origin_y else 15),
              row["id"][-3:], anchor="start" if fx >= origin_x else "end")

    dot(origin_x, origin_y, 5, "#162b31")
    label(origin_x + 12, origin_y + (26 if chart == "B" else 18), f"{chart} Eye / Seat / Q / P in plan")
    ax, ay = panel_x + 24, 579
    line([(ax, ay), (ax + scale, ay)], "#162b31", 1.6)
    line([(ax, ay - 4), (ax, ay + 4)], "#162b31", 1.6)
    line([(ax + scale, ay - 4), (ax + scale, ay + 4)], "#162b31", 1.6)
    label(ax + scale + 9, ay + 4, "1 EX-TENT", "small")
    label(panel_x + 559, 585, "CAMERA VIEW INDEPENDENT", "small", "end")

label(36, 641, "Survey    ○ 1.50 first point   ● 3.00 threshold   ━ 4.60 finite jamb", "note")
label(36, 670, "Purple dashed   historical ROUNDABOUT and return through gallery-door:1", "note")
label(36, 699, "Worked /01   solid approaches Eye → first → threshold. Offset dotted arrow is the recipient’s reverse read.", "note")
svg.append("</svg>")
out = "\n".join(svg) + "\n"
ElementTree.fromstring(out)
(folder / "reciprocal-plan.svg").write_text(out)
