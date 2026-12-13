"""Regenerate the numerical ledger and sectional plates from pinned public witnesses."""

from hashlib import sha256
from html import escape
import json
from math import atan2, degrees, dist, hypot, isclose
from pathlib import Path
from subprocess import check_output

HERE = Path(__file__).resolve().parent
WORKSHOP = "63f93dff0c37c7924fcc2b0d530af121a9094e75"
GROUNDWARD = "2616907bbdabf92cdf5fbf7cc8e45f71d0cf933f"
GROUND = "docs/engineering/hardening-appliance-hallway/one-appliance/groundward-projectioning"
GEOMETRY = "docs/architecture/geometry/diagrams"
SOURCES = {}
INK = "#17263a"
BLUE = "#175d9b"
COPPER = "#9c4b2b"
GREEN = "#236a57"
RED = "#a3303d"
MUTED = "#526276"


def read(name, commit, path):
    revision = check_output(["git", "rev-parse", commit], cwd=HERE, text=True).strip()
    ref = f"{revision}:{path}"
    raw = check_output(["git", "show", ref], cwd=HERE)
    blob = check_output(["git", "rev-parse", ref], cwd=HERE, text=True).strip()
    SOURCES[name] = dict(commit=revision, path=path, blob=blob, sha256=sha256(raw).hexdigest())
    return json.loads(raw)


def a_to_b(point):
    x, y, z = point
    return (x + 3, z + 5.02, 0.4 - y)


def vector(start, end):
    return [b - a for a, b in zip(start, end)]


def plane_plot(origin, axes, scale, reference):
    return lambda p: (
        origin[0] + scale * (p[axes[0]] - reference[0]),
        origin[1] - scale * (p[axes[1]] - reference[1]),
    )


class Plate:
    def __init__(self, title, subtitle, height=650):
        self.svg = [
            f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1080 {height}" width="1080" height="{height}" role="img" aria-labelledby="title desc">',
            f'<title id="title">{escape(title)}</title><desc id="desc">{escape(subtitle)}</desc>',
            '<defs><marker id="arrow" markerWidth="9" markerHeight="9" refX="7" refY="4" orient="auto" markerUnits="userSpaceOnUse"><path d="M0 0 L8 4 L0 8" fill="none" stroke="context-stroke" stroke-width="1.5"/></marker></defs>',
            '<rect width="100%" height="100%" fill="#f5f4ef"/>',
        ]
        self.label(38, 48, title, size=30, weight=700)
        self.label(40, 77, subtitle, size=16, color=MUTED)

    def label(self, x, y, value, size=15, color=INK, weight=400):
        self.svg.append(
            f'<text x="{x:.2f}" y="{y:.2f}" fill="{color}" font-family="DejaVu Sans, sans-serif" '
            f'font-size="{size}" font-weight="{weight}">{escape(value)}</text>'
        )

    def panel(self, x, y, width, height, title):
        self.svg.append(
            f'<rect x="{x}" y="{y}" width="{width}" height="{height}" rx="12" '
            'fill="#fffefa" stroke="#d2d7dc"/>'
        )
        self.label(x + 23, y + 34, title, size=18, weight=700)

    def line(self, points, color=INK, width=2.5, dash=None, arrow=False, fill="none"):
        coordinate = " ".join(f"{x:.3f},{y:.3f}" for x, y in points)
        dashes = f' stroke-dasharray="{dash}"' if dash else ""
        marker = ' marker-end="url(#arrow)"' if arrow else ""
        self.svg.append(
            f'<polyline points="{coordinate}" fill="{fill}" stroke="{color}" stroke-width="{width}" '
            f'stroke-linejoin="round" stroke-linecap="round"{dashes}{marker}/>'
        )

    def dot(self, point, color=INK, radius=4, hollow=False):
        x, y = point
        fill = "#fffefa" if hollow else color
        self.svg.append(
            f'<circle cx="{x:.3f}" cy="{y:.3f}" r="{radius}" fill="{fill}" stroke="{color}" stroke-width="1.5"/>'
        )

    def notes(self, x, y, rows):
        for offset, row in enumerate(rows):
            self.label(x, y + 24 * offset, row, color=MUTED)

    def write(self, filename):
        (HERE / filename).write_text("\n".join(self.svg + ["</svg>", ""]), encoding="utf-8")


def circular_plate(study, projection):
    p = Plate(
        "Circular succession and the open recurring FOUR",
        "Workshop v9 · source chart in trial extents · FOUR → THREE → recurring FOUR",
    )
    p.panel(38, 105, 485, 397, "AROUND ABOUT · XZ plan of the reference")
    p.panel(539, 105, 503, 397, "Offset and curvature · XY projected section")
    plan = plane_plot((282, 316), (0, 2), 91, (3, -3))
    section = plane_plot((785, 379), (0, 1), 126, (3, 3))
    arc = study["reference_arc"]
    p.line(map(plan, arc), BLUE, 3)
    p.line(map(plan, arc[9:15]), BLUE, 3, arrow=True)
    p.line(map(plan, arc[40:46]), BLUE, 3, arrow=True)
    p.dot(plan(arc[0]), BLUE)
    p.label(205, 172, "0° · FROM +Z", color=BLUE)
    for ref, color, label, position in zip(
        study["references"], (GREEN, COPPER), ("90° · FOUR", "270° · THREE"), ((405, 344), (53, 344))
    ):
        p.dot(plan(ref["point"]), color, radius=6)
        p.label(*position, label, color=color, weight=700)
        p.line([section(ref["arc_point"]), section(ref["point"])], color, dash="4 6")
        p.dot(section(ref["point"]), color, radius=5)
    p.line([section(ref["arc_point"]) for ref in study["references"]], BLUE, 2, "6 7")
    p.line(map(section, study["points"]), COPPER, 3, arrow=True)
    p.label(574, 399, "THREE · Y3", color=COPPER, weight=700)
    p.label(921, 238, "FOUR · Y4", color=GREEN, weight=700)
    p.label(577, 327, ".60 gap", color=COPPER)
    p.label(924, 284, ".40 gap", color=GREEN)
    p.notes(560, 446, [
        "The source strip runs lower-to-upper on its own parameter.",
        f"Projectioning reads onto Z = {projection[2][3]:.2f}."
    ])
    p.notes(60, 448, ["The reference meets FOUR before THREE."])
    p.panel(38, 522, 1004, 94, "Recurring FOUR awaits a signed receiving face")
    p.notes(60, 584, ["The proposed terminal face has no assigned coordinate on this plate."])
    p.write("01-circular-succession.svg")


def tunnel_plate(course, passage):
    p = Plate(
        "Passaging Tunnels through the Gallery Door",
        "Two independent Workshop trials · projected course and XY opening sections · finite measurements in trial extents",
    )
    p.panel(38, 105, 518, 400, "v8 · Under-Seat to flat next PINNING")
    side = plane_plot((162, 400), (0, 1), 53, (2, 0))
    p.line(map(side, course["points"]), BLUE, 3)
    p.line(map(side, course["pin"]), GREEN, 4)
    p.dot(side(course["upper_loop"]["center"]), RED, 7, hollow=True)
    p.label(168, 192, "Upper-loop interference", color=RED)
    p.label(420, 174, "Flat PINNING", color=GREEN, size=13)
    p.label(90, 430, "Lower circuit", color=BLUE)
    p.label(255, 278, "Gallery departure", color=BLUE)
    p.notes(61, 455, [
        "XY projection of the full course and next flat line.",
        "Endpoint gap 0 · supported return attachment open."
    ])
    p.panel(572, 105, 470, 400, "v10 · Two finite sections at one opening")
    xy = plane_plot((807, 322), (0, 1), 129, (3, 2.4))
    p.line(map(xy, passage["door"]["frame_points"]), INK, 2)
    p.label(652, 194, "gallery-door:1 · Z −1.035", size=14)
    for branch, color in ((passage["incidence"][0], BLUE), (passage["incidence"][-1], COPPER)):
        for point in branch["inside_opening"]:
            p.dot(xy(point), color, radius=0.78)
    p.label(704, 261, "Outward +Z", color=BLUE)
    p.label(812, 407, "Return −Z", color=COPPER)
    p.notes(597, 451, ["Eight measured points · recurring four contacts open."])
    p.panel(38, 522, 1004, 98, "Tunnel lifecycle · R13–R15")
    p.notes(62, 583, ["Encounter → Footing / conditions → completed exit → readiness → BUTTONING → qualified RE-STEP"])
    p.write("02-passaging-tunnels.svg")


def attachment_plate(ground, native, walking, waist):
    p = Plate(
        "Material attachments through the Machine Piece",
        "Exact groundward and Cloth comparison · A chart · prepared support and native refusals",
        height=730,
    )
    p.panel(38, 105, 532, 469, "Foot-Restinging · A sagittal YZ section")
    p.panel(586, 105, 456, 469, "Collar · A plan of signed Cloth purchases")
    section = plane_plot((155, 487), (2, 1), 108, (-3, 0))
    stock = [point["A"] for point in ground["reference"]["axle_stock"]]
    (_, lo_y, lo_z), (_, hi_y, hi_z) = stock
    axle = [(3, lo_y, lo_z), (3, hi_y, lo_z), (3, hi_y, hi_z), (3, lo_y, hi_z), (3, lo_y, lo_z)]
    p.line(map(section, axle), MUTED, 1.5, fill="#e2e7ec")
    p.line(map(section, native["reliable_six"]["path"]), BLUE, 3, arrow=True)
    p.dot(section(ground["reference"]["seat"]["A"]), GREEN)
    p.dot(section(native["valve"]["references"]["Station 24"]), RED, radius=6, hollow=True)
    p.label(168, 409, "Seat ONE · upper Axle .06 below", color=GREEN)
    p.label(183, 437, "Station 24 · margin −.15 (X=3.18)", color=RED)
    p.label(94, 508, "Square Axle", color=MUTED)
    p.label(381, 207, "Issued SEAM", color=BLUE)
    p.label(307, 313, "Reliable SIX 2.651370259", color=BLUE)
    foot = walking["swingingFoot"]["feet"][0]
    p.notes(61, 533, [
        f"Historical held Pedal area .0135 · swing gap {foot['allAnglePadRadialMargin']:.9f}.",
        "Fourth Leg requires an attached FROM and a loaded receiver.",
    ])
    plan = plane_plot((805, 345), (0, 2), 220, (2.42, -1.3))
    cloth = ground["collar_and_cloth"]
    for key, color, dash in (("vertices_before", BLUE, None), ("vertices_after", COPPER, "5 7")):
        points = [vertex["A"] for vertex in cloth[key]]
        p.line(map(plan, [points[0], points[1]]), color, width=3, dash=dash)
        for vertex in (points[0], points[1]):
            p.dot(plan(vertex), color, radius=3, hollow=bool(dash))
    p.dot(plan([2.25, 1.275, -1.425]), INK, radius=5)
    p.label(624, 409, "Registered Collar center")
    p.line([plan([2.25, 1.275, -1.425]), (762, 402)], MUTED, 1)
    p.label(610, 185, "TURN 1", color=BLUE, weight=700)
    p.label(697, 185, "TURN 2 · −1.25°", color=COPPER, weight=700)
    p.notes(610, 454, [
        "Two pairs coincide in plan. Their Y separation is .22.",
        "Long edge .96 · rigid transport inverse 4.44 × 10⁻¹⁶.",
        "Valve stroke is parallel to the Cloth plane.",
        "Loaded Sail Cloth deformationing remains open.",
    ])
    p.panel(38, 592, 1004, 100, "WAISTBAND and bodily COB · the continuing reference")
    stages = " → ".join(stage["office"] for stage in waist["transitions"])
    p.notes(62, 652, [stages, "COB ONWARD awaits the same terminal’s fitted entry, Roller Feet, continuing Line and exit."])
    p.write("03-material-attachments.svg")



def receiving_plate(ninth):
    p = Plate(
        "Regarding FROM NINTH TOWARD FOUR",
        "Source sections · R62 recovery stock and native A/B offices · missing common Landing",
    )
    p.panel(38, 105, 310, 378, "FOUR · R62 Wall trial")
    p.panel(363, 105, 329, 378, "FIFTH · Table reference")
    p.panel(707, 105, 335, 378, "NINTH · Flat and opening")

    stock = ninth["wall"]["stock"]
    half_u, half_v, _ = stock["half"]
    plot = plane_plot((185, 268), (0, 1), 55, (0, 0))
    bounds = [(-half_u, -half_v), (half_u, -half_v), (half_u, half_v),
              (-half_u, half_v), (-half_u, -half_v)]
    p.line(map(plot, bounds), BLUE, 2, fill="#e7eff8")
    p.label(150, 262, "1.60 × 2.00", size=12, color=BLUE)
    p.notes(58, 360, ["Local XY stock profile.", "Z .45 / .55 · normals −Z / +Z.", "Mounted transform open."])

    table = ninth["table"]
    x, y, z = table["finished_a"]
    x_circle, y_circle, radius = 528, 260, 67
    p.dot((x_circle, y_circle), GREEN, radius, hollow=True)
    p.dot((x_circle, y_circle), GREEN)
    p.line([(x_circle, y_circle), (x_circle + radius, y_circle)], GREEN, arrow=True)
    p.label(548, 247, "r 1.5", size=13, color=GREEN)
    p.notes(385, 360, [
        f"Native XZ plan · Y {y:.2f}.",
        f"A center ({x:g}, {y:g}, {z:g}) · normal +Y.",
        "A→B gives normal −Z.",
        "FIFTH supported Landing open.",
    ])

    aperture = ninth["ninth"]["aperture_a"]
    flat = plane_plot((869, 260), (0, 1), 86, (3.79, 3.91))
    front, rear = aperture
    p.line(map(flat, front + [front[0]]), COPPER, fill="#f8ece0")
    p.label(800, 266, "1.70 × .74", color=COPPER, size=13)
    p.notes(729, 360, [
        f"A section Z {front[0][2]:g} / {rear[0][2]:g}.",
        "NINTH remains the Regard office.",
        "Regard both faces after Landing.",
    ])
    p.panel(38, 505, 1004, 111, "The directed material relation requires one qualified Landing")
    p.notes(61, 562, [
        "Wall face → signed RE-STEP → supported Surfacing / exact COB Landing → Regarding FROM NINTH.",
        "Carry the acquired record through the exact Return. Recurring FOUR stays open until the receiver is bound.",
    ])
    p.write("04-ninth-toward-four.svg")


def measurements():
    v8 = read("v8 course", WORKSHOP, f"{GEOMETRY}/gallery-course-v8-witness.json")
    v9 = read("v9 succession", WORKSHOP, f"{GEOMETRY}/three-four-v9-witness.json")
    v10 = read("v10 sections", WORKSHOP, f"{GEOMETRY}/double-passage-v10-witness.json")
    rejected = read("v10 sightline control", WORKSHOP, f"{GEOMETRY}/double-passage-rejected-sightline.json")
    ground = read("Sixteenth numerical Return", GROUNDWARD, f"{GROUND}/measurements.json")
    native = read("Sixteenth native Replay", GROUNDWARD, f"{GROUND}/native.json")
    walking = read("held Pedal", "87dd01be3da2642c9e2b6872530d2072d04e1d0b",
                   "docs/engineering/bill-fifteen/thirty-second-compose-menting/bounded-conjoint-fitments/evidence/walking.json")
    waist = read("WAISTBAND sections", "72a9edca538e91a61faef0db0a810024332101e6",
                 "docs/engineering/hardening-appliance-hallway/one-appliance/three-squares-optical/postures.json")["waist"]
    ninth = read("NINTH exact native replay", "970eac47",
                 "docs/engineering/hardening-appliance-hallway/one-appliance/historical-fitmenting/ninth-native.json")
    assert dist(a_to_b(ninth["ninth"]["flat_a"]), ninth["ninth"]["flat_b"]) < 1e-12
    assert dist(a_to_b(ninth["table"]["finished_a"]), ninth["table"]["finished_b"]) < 1e-12
    study, passage = v9["three_four"], v10["double_passage"]
    center_x, center_z = 3, -3
    encounters = [
        {
            "id": ref["id"],
            "angle_degrees": round(degrees(atan2(ref["point"][0] - center_x, ref["point"][2] - center_z)) % 360, 12),
            "reference_gap": dist(ref["point"], ref["arc_point"]),
        }
        for ref in study["references"]
    ]
    assert [item["angle_degrees"] for item in encounters] == [90, 270]
    assert v8["clearance"]["loop_to_departure_interference"] and not v8["gallery_course"]["actual_join"]
    assert rejected["sightline"]["course_interference"] and not passage["sightline"]["course_interference"]
    assert passage["quadranglementing"]["appointed_four_points"] is None
    counts = {}
    door = passage["door"]
    for branch in passage["incidence"]:
        points = branch["inside_opening"]
        assert all(door["x"][0] <= x <= door["x"][1]
                   and door["y"][0] <= y <= door["y"][1]
                   and isclose(z, door["plane_z"]) for x, y, z in points)
        counts[branch["source"]] = len(points)
    assert list(counts.values()) == [4, 0, 4]
    delta = ground["fourth_leg_candidate"]["file_delta"]
    displacement = vector(delta["from"]["A"], delta["toward"]["A"])
    chord = dist(delta["from"]["A"], delta["toward"]["A"])
    assert isclose(chord, delta["chord"])
    residuals = {
        name: dist(record["delta_A"], displacement)
        for name, record in ground["fourth_leg_candidate"]["source_based_tests"].items()
    }
    assert min(residuals.values()) > 1.54
    cloth = ground["collar_and_cloth"]
    before, after = ([point["A"] for point in cloth[key]] for key in ("vertices_before", "vertices_after"))
    length_change = max(abs(dist(before[i], before[j]) - dist(after[i], after[j]))
                        for i, j in cloth["ordered_edge_and_diagonal_pairs"])
    inverse = max(dist(a_to_b(point["A"]), point["B"])
                  for stage in ("vertices_before", "vertices_after") for point in cloth[stage])
    assert length_change < 1e-12 and inverse < 1e-12
    assert all(case["exact_return"] and case["reverse_writer_refused"] for case in native["detached"])
    assert all(foot["contact"] is None for foot in native["body"]["feet"])
    assert native["pending_phase"]["opened"] is False and native["valve"]["installed_actuation"] is None
    result = {
        "sources": SOURCES,
        "v8": {"endpoint_gap": v8["gallery_course"]["endpoint_gap"], "loop_interference": True},
        "v9": {"encounters": encounters, "recurring_four": None},
        "v10": {"door": door, "opening_edge_count_by_branch": counts, "appointed_contacts": None},
        "fourth_leg": {
            "file_displacement": displacement, "file_chord": chord,
            "off_down_degrees": degrees(atan2(hypot(displacement[0], displacement[2]), -displacement[1])),
            "directed_residuals": residuals, "native_contacts": [None] * len(native["body"]["feet"]),
        },
        "collar": {"edge_or_diagonal_max_change": length_change, "ab_max_residual": inverse,
                   "transport_inverse": cloth["transport_inverse_residual"],
                   "relative_bearing": cloth["relative_bearing"], "loaded_deformation": None},
        "waistband": {"panel_count": len(waist["panels"]),
                      "max_ab_inverse": max(panel["inverse_residual"] for panel in waist["panels"])},
        "regardings": {"exact_return": [case["exact_return"] for case in native["detached"]], "pending_opened": False},
    }
    (HERE / "measurements.json").write_text(
        json.dumps(result, indent=2, sort_keys=True, ensure_ascii=False) + "\n", encoding="utf-8"
    )
    circular_plate(study, v9["interpolation_projection"]["matrix"])
    tunnel_plate(v8["gallery_course"], passage)
    attachment_plate(ground, native, walking, waist)
    receiving_plate(ninth)


if __name__ == "__main__":
    measurements()
