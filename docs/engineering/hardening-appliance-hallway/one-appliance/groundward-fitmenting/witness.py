"""Read exact public source blobs and regenerate the Groundward plate and registrations."""

from hashlib import sha256
from html import escape
import json
from math import dist, isclose, sqrt
from pathlib import Path
from subprocess import check_output

HERE = Path(__file__).resolve().parent
HALL = "docs/engineering/hardening-appliance-hallway/one-appliance"
MOTOR = "b5a093ede2c82f00075bffea89dd32de3b33a1fe"
FILING = "ff58e7c364ef9c820a8e3ee3c9c42103af450244"
FITTING = "b49ca547a5741a67f084b68fe8ea03a7d0e87a34"
GROUNDWARD = "2616907bbdabf92cdf5fbf7cc8e45f71d0cf933f"
STANDING = "36770e9886a209bc7c68ef74be2ba14b20419f56"
SQUARES = "2f9c07a70802981d419acefa84224573a6c09341"
MORPHOLOGY = "5668827f5d53455c433bc49660805ebef468d574"
TITLE = "THIS ONE LANDINGING FOR STANDING FROM UP UPON FROM HERE"
BLUE, GREEN, COPPER, RED, INK = "#175d9b", "#236a57", "#9c4b2b", "#a3303d", "#17263a"
SOURCES = {}


def source(name, revision, path, decode=json.loads):
    ref = f"{revision}:{path}"
    raw = check_output(["git", "show", ref], cwd=HERE)
    blob = check_output(["git", "rev-parse", ref], cwd=HERE, text=True).strip()
    SOURCES[name] = {"commit": revision, "path": path, "blob": blob,
                     "sha256": sha256(raw).hexdigest()}
    return decode(raw)


def subtract(a, b):
    return [x - y for x, y in zip(a, b)]


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def normal(points):
    a = subtract(points[1], points[0])
    b = subtract(points[2], points[1])
    cross = [a[1]*b[2] - a[2]*b[1], a[2]*b[0] - a[0]*b[2], a[0]*b[1] - a[1]*b[0]]
    return [component / sqrt(dot(cross, cross)) for component in cross]


def point_b(point):
    x, y, z = point
    return [x + 3, z + 5.02, 0.4 - y]


def inverse(point):
    x, y, z = point
    return [x - 3, 0.4 - z, y - 5.02]


def direction_b(vector):
    x, y, z = vector
    return [x, z, -y]


def line_offset(point, ends):
    start, stop = ends
    vector = subtract(stop, start)
    t = dot(subtract(point, start), vector) / dot(vector, vector)
    foot = [x + t * d for x, d in zip(start, vector)]
    return {"unbounded_axis_parameter": t, "unbounded_axis_distance": dist(point, foot),
            "inside_drawn_segment": 0 <= t <= 1}


def build():
    motor = source("Thirty-Third signed Motor", MOTOR, f"{HALL}/constitutional-motor/signed-registerings.json")
    filing = source("Earline's two-Holding native replay", FILING,
                    "docs/architecture/inspectioning/earlene-groundward-filing/native.json")
    old = source("Groundward FOUR and closing Framing", STANDING,
                 f"{HALL}/constitutional-succession/standing.json")
    squares = source("Three native FOUR faces", SQUARES,
                     f"{HALL}/three-squares-optical/squares-4400.json")["reliable_squares"]
    wall = source("Wall, Table and NINTH source section", FITTING,
                  f"{HALL}/historical-fitmenting/ninth-native.json")
    native = source("Groundward Valve and actual-operation holds", GROUNDWARD,
                    f"{HALL}/groundward-projectioning/native.json")
    ground = source("Groundward and Collar numerical Return", GROUNDWARD,
                    f"{HALL}/groundward-projectioning/measurements.json")
    morphology = source("Human title and agent names", MORPHOLOGY,
                        "giraffe/PSM-MORPHOLOGY-AND-AGENT-RULES.md", bytes.decode)
    assert TITLE in morphology and "Earline (E-A-R-L-I-N-E" in morphology

    groundwork = old["groundward"]
    corners = [corner["ground"] for corner in groundwork["corners"]]
    upright = [corner["nominal"] for corner in groundwork["corners"]]
    monitor = squares["monitor"]["square"]["a"]
    assert all(isclose(p[2], -1) for p in upright + monitor)
    common_lo = max(min(p[1] for p in panel) for panel in (upright, monitor))
    common_hi = min(max(p[1] for p in panel) for panel in (upright, monitor))
    width = min(max(p[0] for p in panel) for panel in (upright, monitor)) - max(
        min(p[0] for p in panel) for panel in (upright, monitor))
    assert isclose(width * (common_hi - common_lo), 8)
    reliable = squares["here"]["center"]
    framing = old["closure"]["named_offices"]
    assert [frame["key"] for frame in framing] == ["floor", "acquiredCeiling",
                                                        "approachingFloor", "nextApproachingCeiling"]
    ceiling, floor = framing[1:3]
    assert ceiling["a"]["center"] == floor["a"]["center"]
    assert sorted(ceiling["a"]["corners"]) == sorted(floor["a"]["corners"])
    assert ceiling["a"]["normal"] == [-x for x in floor["a"]["normal"]]
    inverse_error = max(dist(c, inverse(point_b(c))) for c in corners + upright + monitor)
    assert inverse_error < 1e-12

    pin = motor["XT"]
    shaft = [point["A"] for point in pin["native_shaft"]["ends"]]
    assert isclose(dist(*shaft), 0.35)
    shaft_axis = subtract(shaft[1], shaft[0])
    shaft_axis = [v / dist(*shaft) for v in shaft_axis]
    addresses = {
        "Groundward axis foot": pin["first"]["axis_foot"]["A"],
        "Lower-door surveyed anchor": pin["first"]["surveyed_lower_opening"]["A"],
        "Confirmed Door-side Pocketing": pin["second"]["confirmed_receiver"]["A"],
        "Surveyed Door threshold": pin["second"]["door_threshold"]["A"],
    }
    offsets = {name: line_offset(point, shaft) for name, point in addresses.items()}
    assert all(x["unbounded_axis_distance"] > 0 for x in offsets.values())
    assert pin["first"]["mounted_pinning"] is None and pin["second"]["mounted_pinning"] is None

    collar = ground["collar_and_cloth"]
    valve = native["valve"]
    valve_origin, valve_direction = (valve["route"][k] for k in ("origin", "direction"))
    cloth = []
    for turn, label in ((1, "vertices_before"), (2, "vertices_after")):
        points = [point["A"] for point in collar[label]]
        n = normal(points)
        parallel = dot(n, valve_direction)
        signed_offset = dot(n, subtract(valve_origin, points[0]))
        assert abs(parallel) < 1e-12 and abs(signed_offset) > 1e-12
        cloth.append({"turn": turn, "points_A": points, "points_B": [point_b(p) for p in points],
                      "normal_A": n, "normal_B": direction_b(n),
                      "valve_axis_dot_normal": parallel, "signed_valve_to_cloth_plane": signed_offset})
    assert valve["installed_actuation"] is None and valve["native_margin"] < 0 < valve["relieved_margin"]
    files = filing["replay"]["files"]
    assert filing["isolated_holdings"] == 2
    assert files["provenance_discontinuity"] and files["immutable_earlier_turn"]
    assert files["turn_one_bound_file"] == files["draft_origin"]["id"]
    assert files["turn_two_bound_file"] == files["different_current_selector"]["id"] != files["draft_origin"]["id"]
    assert files["verified_cabinet_turns"] == [1, 2]
    return {
        "source_inventory": SOURCES,
        "geometry": ground["geometry"],
        "here_here": {
            "grounded_HERE": {"center_A": groundwork["center"], "corners_A": corners,
                              "corners_B": [point_b(p) for p in corners]},
            "reliable_HERE": {"center_A": reliable, "corners_A": squares["here"]["square"]["a"]},
            "grounded_to_reliable_center_displacement_A": subtract(reliable, groundwork["center"]),
            "nominal_upright": {"center_A": groundwork["nominal_center"], "corners_A": upright,
                                "scope": "Historical +90 degree XT comparison"},
            "monitor": {"center_A": squares["monitor"]["center"], "corners_A": monitor},
            "upright_monitor_comparison": {"center_offset_A": subtract(groundwork["nominal_center"], squares["monitor"]["center"]),
                                           "coplanar_overlap_Y": [common_lo, common_hi],
                                           "coplanar_overlap_area": width * (common_hi - common_lo)},
            "ceiling_successor_floor": {"center_A": ceiling["a"]["center"],
                                        "receiving_normal_ceiling_A": ceiling["a"]["normal"],
                                        "receiving_normal_floor_A": floor["a"]["normal"],
                                        "receiving_normal_ceiling_B": ceiling["b"]["normal"],
                                        "receiving_normal_floor_B": floor["b"]["normal"],
                                        "same_geometrical_corners": True,
                                        "actual_acquired": old["closure"]["synthetic_receipt"]["actualAcquired"]},
            "A_B_inverse_error": inverse_error,
        },
        "landinging": {"appointed_title": TITLE, "historical_storybooking_radius": 1.5,
                       "historical_center_A": groundwork["center"], "CI_001_bounded_reference_radius": 4,
                       "volumetric_six": groundwork["six"], "eight_segmentationings": True,
                       "installed_EN_Throning_Wheel": None},
        "needle_and_XT": {"native_shaft_A": shaft, "native_shaft_B": [point_b(p) for p in shaft],
                          "native_shaft_axis_A": shaft_axis, "native_shaft_axis_B": direction_b(shaft_axis),
                          "native_shaft_length": dist(*shaft),
                          "appointed_relative_increment_per_qualified_TURN": -0.125,
                          "address_comparisons": offsets, "mounted_axis": None,
                          "mounted_first_XT": None, "mounted_second_XT": None},
        "mixing_collar_cloth": {"mixing_course_developed": ground["groundward"]["separate_mixing_valve"]["developed"],
                                "pan_native_margin": valve["native_margin"],
                                "pan_detached_relief_margin": valve["relieved_margin"],
                                "valve_route": valve["route"], "cloth_sections": cloth,
                                "relative_collar_degrees": collar["relative_bearing"],
                                "rigid_inverse_residual": collar["transport_inverse_residual"],
                                "mounted_valve_to_collar": None, "loaded_cloth_deformation": None},
        "wall_to_surfacing": {"stock_in_its_own_chart": wall["wall"], "native_table": wall["table"],
                              "ninth": wall["ninth"], "directed_installed_transform": None,
                              "qualified_bodily_landing": None, "recurring_FOUR": None},
        "provenance": {"draft_origin": files["draft_origin"], "different_selector": files["different_current_selector"],
                       "TURN_1_bound_file": files["turn_one_bound_file"], "TURN_2_bound_file": files["turn_two_bound_file"],
                       "prior_turn_preserved": files["immutable_earlier_turn"], "cabinet_verified_turns": files["verified_cabinet_turns"]},
    }


def draw(data):
    p = []
    def element(tag, content="", **attributes):
        args = " ".join(f'{key.replace("_","-")}="{escape(str(value),quote=True)}"'
                        for key, value in attributes.items())
        p.append(f"<{tag} {args}>{escape(content)}</{tag}>")

    def label(x, y, value, size=15, fill=INK, weight=400):
        element("text", value, x=x, y=y, fill=fill, font_family="DejaVu Sans, sans-serif",
                font_size=size, font_weight=weight)

    def panel(x, y, title):
        element("rect", x=x, y=y, width=490, height=288, rx=13, fill="#fffefa", stroke="#cbd5df")
        label(x+22, y+35, title, 18, weight=700)

    def line(points, color, dash="none"):
        element("polyline", points=" ".join(f"{x:.2f},{y:.2f}" for x,y in points),
                fill="none", stroke=color, stroke_width=2.5, stroke_dasharray=dash)

    p.append('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1080 760" width="1080" height="760" role="img" aria-labelledby="title">')
    element("title", "Groundward Fitmenting · signed conjoint sections", id="title")
    element("rect", width="100%", height="100%", fill="#f5f4ef")
    label(40, 48, "Groundward Fitmenting · signed conjoint sections", 30, weight=700)
    label(41, 76, "Pinned A source sections in extents · B coordinates and independent holds in the numerical packet")

    panel(40, 103, "HERE HERE · Groundward and elevated FOUR")
    label(65, 168, "XZ plan at Groundward · center A (3, 0, −3)")
    origin_x, origin_y, scale = 202, 258, 35
    plane = lambda p: (origin_x + scale*(p[0]-3), origin_y - scale*(p[2]+3))
    square = data["here_here"]["grounded_HERE"]["corners_A"]
    line([plane(q) for q in square + [square[0]]], BLUE)
    for radius, color, dash in ((1.5, COPPER, "none"), (4, GREEN, "5 6")):
        # Insets use half scale for the CI-001 reference circle so its label fits the panel.
        offset = 0 if radius == 1.5 else 191
        factor = scale if radius == 1.5 else 22
        element("circle", cx=origin_x+offset, cy=origin_y, r=radius*factor, fill="none",
                stroke=color, stroke_width=2.5, stroke_dasharray=dash)
    label(73, 350, "FOUR + r1.5 source", 14, BLUE)
    label(330, 360, "CI-001 · Ø8 comparison", 14, GREEN)
    label(65, 377, "Elevated Reliable HERE center is +2.4 A Y.", 14)

    panel(550, 103, "SIX framing · opposed boundary offices")
    for i, (level, note, color) in enumerate([
        (12,"Next ceiling · receiving −Y",COPPER),
        (6,"Previous ceiling −Y / successor floor +Y",BLUE),
        (0,"Grounding Flooring · receiving +Y",GREEN),
    ]):
        y = 180 + 68*i
        line([(575,y),(670,y)],color)
        label(692,y+5,f"Y {level} · {note}",14,color)
    label(575, 372, "Y6 corners coincide. A physical successor needs its own receipt.", 14)

    panel(40, 410, "Needle, Mixing Region and turned Cloth")
    n = data["needle_and_XT"]
    label(65, 478, f"Native Needle shaft {n['native_shaft_length']:.2f} · +Y in A / −Z in B.", 15, BLUE)
    label(65, 510, "The two spatial XT mounts and the Needle zero stay open.")
    m = data["mixing_collar_cloth"]
    label(65, 548, f"Mixing route {m['mixing_course_developed']:.2f} · Pan margin {m['pan_native_margin']:.2f}.", 15, RED)
    label(65, 578, f"Relative Collar {m['relative_collar_degrees']:.2f}° · four rigid purchases.", 15, COPPER)
    gaps = [abs(v["signed_valve_to_cloth_plane"]) for v in m["cloth_sections"]]
    label(65, 609, f"Valve axis parallel to Cloth · gaps {gaps[0]:.6f}, {gaps[1]:.6f}.", 14)
    label(65, 645, "Loaded deformationing requires a finite attachment and load.", 14)

    panel(550, 410, "Wall → supported FIFTH → NINTH Regard")
    for x, title, color in ((620,"R62 Wall",BLUE),(787,"FIFTH",GREEN),(943,"NINTH",COPPER)):
        element("circle", cx=x, cy=526, r=10, fill="#fffefa", stroke=color, stroke_width=3)
        label(x-33, 564, title, 14, color)
    line([(633,526),(771,526)],RED,"4 7")
    line([(800,526),(930,526)],INK,"4 7")
    label(576, 610, "Measure Wall-to-Surfacing on the same bodily Landing.", 15)
    label(576, 642, "Regard FROM NINTH afterwards. Recurring FOUR stays open.", 14)
    label(42, 728, "The plate carries named source operands and adverse controls. Its sections have independent scales.", 14)
    p.append("</svg>")
    (HERE / "sections.svg").write_text("\n".join(p) + "\n", encoding="utf-8")


if __name__ == "__main__":
    result = build()
    (HERE / "registrations.json").write_text(
        json.dumps(result, ensure_ascii=False, indent=2, sort_keys=True)+"\n", encoding="utf-8")
    draw(result)
