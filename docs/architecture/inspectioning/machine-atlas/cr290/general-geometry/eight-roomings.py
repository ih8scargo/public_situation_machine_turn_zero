"""Reconcile the native eight Roomings read and render its signed Atlas plate."""

import argparse
import json
import math
from decimal import Decimal
from html import escape
from pathlib import Path

ROOT = Path(__file__).parent
DATA = ROOT / "eight-roomings.json"
PLATE = ROOT / "eight-roomings.svg"
TOL = 1e-9


def add(a, b):
    return [x + y for x, y in zip(a, b)]


def sub(a, b):
    return [x - y for x, y in zip(a, b)]


def bearing(vector):
    return math.degrees(math.atan2(vector[0], vector[2]))


def signed(point):
    x, y, z = point
    return [x + 3, z + 5.02, .40 - y]


def signed_vector(vector):
    x, y, z = vector
    return [x, z, -y]


def rotate(vector, angle):
    x, y, z = vector
    c, s = math.cos(angle), math.sin(angle)
    return [c * x + s * z, y, -s * x + c * z]


def wrap(degrees):
    return (degrees + 180) % 360 - 180


def derive(data):
    rows = data["rows"]
    h = data["grounding"]["origin"]
    m = [4.5, 0, -2.5]
    seat = rows[0]["seat"]["A"]
    opening, successor = (row["center"] for row in rows[0]["candidates"])
    local = sub(successor, opening)
    body = data["body"]["A"]["0"]
    hips = {side: bearing(sub(point, body["sacral"])) for side, point in body["hips"].items()}
    angles = [math.radians(row["rotation"]["degrees"]) for row in rows]
    assert len(rows) == 8
    assert [len(row["live_registry"]) for row in rows] == [2] + [0] * 7
    assert data["feet"]["interference"]["reason"] == "occupied_common_aperture_contact"

    def transport(point, first, second):
        return add(seat, rotate(sub(point, seat), angles[second] - angles[first]))

    paired = []
    for i, row in enumerate(rows):
        survey = row["survey"]
        first, second = row["candidates"]
        cut = row["bearings"]["cut"]["point"]
        center = row["bearings"]["door_center"]
        # Survey distances are along the plan. The point heights have their own datum.
        extents = [math.hypot(point[0] - h[0], point[2] - h[2])
                   for point in (survey["first"], survey["threshold"], center)]
        assert math.dist(extents, [1.5, 3, 4.6]) < TOL
        view_h = bearing(survey["bearing"])
        view_m = bearing(sub(cut, m))
        assert abs(wrap(view_h - row["bearings"]["entered_azimuth"])) < TOL
        assert abs(wrap(view_m - row["bearings"]["centered_azimuth"])) < TOL
        assert abs(wrap(view_m - (45 - 45 * i))) < TOL
        parent = transport(opening, 0, i)
        turned_local = rotate(local, angles[i])
        composed = add(parent, turned_local)
        assert math.dist(parent, first["center"]) < TOL
        assert math.dist(composed, second["center"]) < TOL
        back = transport(sub(composed, turned_local), i, 0)
        outside = sum(point["outside"] for point in second["eight_plan"])
        left, low, high, _ = second["footprint"]
        assert abs(math.dist(left, low) - .30) < TOL
        assert abs(math.dist(low, high) - .20) < TOL
        assert abs(math.dist(first["center"], second["center"]) - math.dist(opening, successor)) < TOL
        assert abs(second["pretend"]["opening_margins"]["lateral"] - .27) < TOL
        assert (outside == 4) == (i == 3)
        paired.append({
            "id": row["id"], "H_azimuth": view_h, "M_azimuth": view_m,
            "H_minus_M": wrap(view_h - view_m), "survey_plan_extents": extents,
            "H_minus_sacral_hip_azimuth": {side: wrap(view_h - angle) for side, angle in hips.items()},
            "parent_to_first_A": sub(parent, opening),
            "parent_to_first_B": signed_vector(sub(parent, opening)),
            "local_first_to_second_A": turned_local, "local_first_to_second_B": signed_vector(turned_local),
            "composed_A": composed, "composed_B": signed(composed),
            "back_to_entered_first_A": back, "back_to_entered_first_B": signed(back),
            "return_residual": math.dist(back, opening),
            "wrong_order_residual": math.dist(transport(add(opening, turned_local), 0, i), composed),
            "second_corners_outside_eight_plan": outside,
            "second_shell_margin": second["shell_margin"],
            "occupied": None, "mounted_support": None
        })

    from_one_via_two = transport(transport(successor, 0, 1), 1, 2)
    direct_three = transport(successor, 0, 2)
    assert math.dist(from_one_via_two, direct_three) < TOL

    point = successor
    for _ in range(128):
        for earlier, later in [(0, 1), (1, 2), (2, 1), (1, 0)]:
            point = transport(point, earlier, later)
    assert math.dist(point, successor) < TOL

    offsets_here_one = [sub(point, opening) for point in (opening, successor)]
    offsets_here_two = [sub(point, successor) for point in (opening, successor)]
    assert all(math.dist(add(point, successor), original) < TOL
               for point, original in zip(offsets_here_two, (opening, successor)))
    references = [row["antecedent"] for row in rows[0]["candidates"]]

    return {
        "unit": "native EX-TENT; angular entries in degrees",
        "chart_B": "point (x+3,z+5.02,.40−y), displacement (x,z,−y)",
        "H": h, "M_plan": m, "origin_hip_azimuth": hips, "rows": paired,
        "composition": {
            "via_two_history": ["ROOMING/01", "ROOMING/02", "ROOMING/03"],
            "direct_history": ["ROOMING/01", "ROOMING/03"],
            "via_two_A": from_one_via_two, "direct_A": direct_three,
            "geometric_residual": math.dist(from_one_via_two, direct_three),
            "round_trips": 128, "drift_A": sub(point, successor),
            "qualification": "registered rigid Regarding trial, no material occurrence merged"
        },
        "pretend_rereference": {
            "source_ids": references, "before_roles": ["HERE", "successor"],
            "trial_roles": ["ONE DOWN UNDER", "HERE"],
            "native_vectors_from_first_A": offsets_here_one,
            "native_vectors_from_second_A": offsets_here_two,
            "native_vectors_from_second_B": [signed_vector(v) for v in offsets_here_two],
            "material_transfer": None, "installed_down_under_displacement": None,
            "meaning": "Change of reference labels on the same two source points. The negative prior vector conveys no physical vertical drop."
        },
        "independent_scale": 1.10 * (1 - 1 / math.sqrt(2)),
        "numerical": {
            "collar_signed": "-0.490233987", "collar_half_complement": "0.009766013",
            "glass_absolute_incidence": "0.009625",
            "collar_minus_glass": str(Decimal(".5") - abs(Decimal("-.490233987")) - Decimal(".009625")),
            "two_opening_widths": "0.08", "separate_candidate": "0.07909655886952328",
            "width_minus_candidate": str(Decimal(".08") - Decimal(".07909655886952328")),
            "fold_two_steps": .20, "fold_conditional_orthogonal_chord": math.hypot(.1, .1)
        },
    }


def render(data):
    rows = data["rows"]
    measures = data["derived"]["rows"]
    g = data["grounding"]
    out = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1200 1110" role="img" aria-labelledby="title desc">',
           '<title id="title">Eight Roomings · Station 25 signed plan and section</title>',
           '<desc id="desc">Both signed plans with fixed Horse Stanchion and Table Camera. Section compares eight Door rays and reserved Pocketings. Rooming Four exceeds the EIGHT plan boundary at its second trial face.</desc>',
           '<style>text{font:14px sans-serif;fill:#213836}.title{font:bold 30px sans-serif}.heading{font:bold 18px sans-serif}.muted{fill:#405b54}.small{font:12px sans-serif}.door{stroke:#7b2226;stroke-width:3}.course{stroke:#6b8378;stroke-dasharray:3 5}.plan{fill:#f9f8ed;stroke:#2b5142}.six{fill:none;stroke:#818356;stroke-dasharray:5 4}.section{stroke:#a3aaa0}.bad{fill:#a32936}.good{fill:#17584d}</style>',
           '<rect width="1200" height="1110" fill="#f2f1e4" />']

    def label(x, y, value, css=""):
        out.append(f'<text x="{x:.2f}" y="{y:.2f}" class="{css}">{escape(str(value))}</text>')

    def line(a, b, css):
        out.append(f'<line x1="{a[0]:.2f}" y1="{a[1]:.2f}" x2="{b[0]:.2f}" y2="{b[1]:.2f}" class="{css}" />')

    def circle(p, color, size=4, fill=None):
        out.append(f'<circle cx="{p[0]:.2f}" cy="{p[1]:.2f}" r="{size}" fill="{fill or color}" stroke="{color}" stroke-width="1.6" />')

    def frame(low, high, project, css):
        a, b = project(low), project(high)
        out.append(f'<rect x="{a[0]:.2f}" y="{b[1]:.2f}" width="{b[0]-a[0]:.2f}" height="{a[1]-b[1]:.2f}" class="{css}" />')

    label(34, 46, "Eight Roomings · signed Gallery survey", "title")
    label(34, 72, "Bill Green XXVI · Station 25 · AT REST YELLOW · TURN ZERO", "muted")
    label(34, 95, "Survey Door, EIGHT plan cut, and prepared first and second face. Native EX-TENT.", "small")
    for chart, center_x in [("A", 313), ("B", 864)]:
        label(center_x - 229, 125, f"{chart} chart · " + ("+X right / +Z up" if chart == "A" else "+X′ right / +Y′ up"), "heading")

        def project(point):
            native = point if chart == "A" else signed(point)
            center = [4.5, 0, -2.5] if chart == "A" else signed([4.5, 0, -2.5])
            vertical = 2 if chart == "A" else 1
            return center_x + 38 * (native[0] - center[0]), 346 - 38 * (native[vertical] - center[vertical])

        frame(*g["eight"], project, "plan")
        frame(*g["six"], project, "six")
        origin = project(g["origin"])
        middle = project(data["derived"]["M_plan"])
        camera = project(g["table_axis"]["invariant_camera"])
        for r in rows:
            a, b, _, _ = [project(point) for point in r["survey"]["points"]]
            end = project(r["bearings"]["cut"]["point"])
            line(origin, end, "course")
            line(a, b, "door")
            circle(end, "#73875a", 2.8)
            first, second = r["candidates"]
            circle(project(first["center"]), "#17584d", 3.5)
            exterior = any(point["outside"] for point in second["eight_plan"])
            circle(project(second["center"]), "#a32936" if exterior else "#17584d", 4.5, "#f2f1e4")
            p = project(r["bearings"]["door_center"])
            label(p[0] + 7, p[1] - 7, r["id"][-2:], "small")
        for key, point, shift in [("H", origin, -18), ("M", middle, 8), ("Camera", camera, 8)]:
            circle(point, "#243d56", 4)
            label(point[0] + shift, point[1] + 13, key, "small")

    label(43, 565, "Section along each surveyed H ray", "heading")
    label(43, 589, "All rows share the same section scale. Face center y=1.63 · Door height 2.05 · Table structural height 3.", "small")
    label(43, 609, "Solid green · first plane      Open green · prepared second plane      Red open · outside EIGHT      Green tick · EIGHT plan cut", "small")
    for i, (row, measure) in enumerate(zip(rows, measures)):
        y = 652 + i * 46
        def section(distance, height):
            return 180 + distance * 97, y - height * 14
        label(48, y - 8, f"ROOMING/{i+1:02}", "small")
        line(section(0, 0), section(8.35, 0), "section")
        line(section(4.60, 0), section(4.60, 2.05), "door")
        line(section(3, 0), section(3, 2.05), "course")
        cut = row["bearings"]["cut"]["distance"]
        line(section(cut, 0), section(cut, 1.4), "six")
        for face in row["candidates"]:
            mark = section(face["extent"], face["center"][1])
            second = face["ordinal"] == 2
            color = "#a32936" if second and measure["second_corners_outside_eight_plan"] else "#17584d"
            circle(mark, color, 4, "#f2f1e4" if second else color)
        label(1005, y - 12, f"H {measure['H_azimuth']:+.3f}°", "small")
        label(1095, y - 12, f"M {measure['M_azimuth']:+.0f}°", "small")

    label(43, 1047, "Along H: 1.50 first approach · 3.00 threshold · 4.60 Door center · 3.228035 prepared second face.", "small")
    label(43, 1068, "ROOMING/04 second face is 0.678525 EX-TENT past the EIGHT cut. Its four corners are outside.", "small bad")
    label(43, 1089, "One native two-face registry belongs to ROOMING/01. Mounted support and material acquisition remain held.", "small")
    out.append("</svg>")
    return "\n".join(out) + "\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--capture", type=Path)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    data = json.loads((args.capture or DATA).read_text().splitlines()[-1])
    data["derived"] = derive(data)
    encoded = json.dumps(data, ensure_ascii=False, sort_keys=True, separators=(",", ":")) + "\n"
    output = render(data)
    if args.check:
        assert DATA.read_text() == encoded and PLATE.read_text() == output
    else:
        DATA.write_text(encoded)
        PLATE.write_text(output)
    print("8 signed Roomings · 16 prepared faces · 1 native owner-local two-face registry")
    print(json.dumps(data["derived"]["composition"], ensure_ascii=False))


if __name__ == "__main__":
    main()
