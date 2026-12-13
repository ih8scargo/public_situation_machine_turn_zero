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
ADDENDUM = "e73e28047e1e7081a348e7ec924443a9e9ef76f7"
WEDGE = "be3cb1038315d5f27bd6cfc4151cbeedcae4213f"
RAYS = "0a8664af1188c96aacd1cd9cd0334813c72f784d"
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


def directed_span(start, stop):
    delta = subtract(stop, start)
    return {"start_A": start, "stop_A": stop, "forward_A": delta,
            "forward_B": direction_b(delta), "return_A": subtract(start, stop),
            "return_B": direction_b(subtract(start, stop)), "length": dist(start, stop)}


def build_attachment(ground, ground_center):
    appointment = source("Human Groundward attachment Addendum", ADDENDUM,
                         "docs/correspondencing/bill-seventeenth-pittoning-groundward-attachment-addendum-2026-12-12.md",
                         bytes.decode)
    assert "THROUGH the File File" in appointment and "both directed Resolutionings" in appointment
    wedge = source("Embodied PITTONING and three WEDGES", WEDGE,
                   f"{HALL}/embodied-wedge-tail/measurements.json")
    optical = source("Finite Eye and Projectioning Rays", RAYS, f"{HALL}/central-ray/results.json")
    body = wedge["body"]
    landmarks = wedge["landmarks"]
    localities = {"sacral": body["pinning"], "XT hip": landmarks["Lhip"], "YT hip": landmarks["Rhip"]}
    assert isclose(dist(localities["XT hip"]["A"], localities["YT hip"]["A"]), 0.35)
    axial_origin = ground["groundward"]["Rail_Line_origin_to_axle_foot"]["from"]["A"]
    candidates = {"World ZERO": axial_origin, "Groundward foot": ground_center,
                  "REAL PRETEND source point": ground["computering"]["rp-computer"]["position"]["A"]}
    lines = {name: directed_span(localities["sacral"]["A"], point) for name, point in candidates.items()}

    optics = optical["optics"]
    named = [("ordinary fixed Eye", "registered Crossing"),
             ("Sixteenth seated issuance", "stock screen center"),
             ("independent Projectioning", "registered Crossing")]
    pairs = {}
    for name, receiver in named:
        ray = optics[name]
        incidence = ray["surfaces"][receiver]
        start, stop = ray["origin_A"], incidence["A"]["point"]
        assert dist(point_b(start), ray["origin_B"]) < 1e-12
        assert dist(point_b(stop), incidence["B"]["point"]) < 1e-12
        pairs[name] = {"receiver": receiver, "chart": incidence, **directed_span(start, stop)}
    receiver = wedge["receiver"]["prepared_and_appended_in_detached_scope"]["A"]
    prepared = {
        "Eye": directed_span(landmarks["eye"]["A"], receiver),
        "Light": directed_span(ground["computering"]["main-projection"]["position"]["A"], receiver),
    }
    apparent = ground["projectioning"]["apparent_crossing"]
    historical = wedge["angular_account"]["wedges"][0]
    for name in ("eye", "light"):
        hit = apparent["full_world_" + name]["A"]
        ray = historical[name + "_direction"]["A"]
        t = apparent[name + "_t"]
        start = subtract(hit, [t * component for component in ray])
        pairs["historical " + name] = directed_span(start, hit)
    assert isclose(dist(pairs["historical eye"]["stop_A"], pairs["historical light"]["stop_A"]),
                   wedge["angular_account"]["historical_X_gap_at_apparent_crossing"])
    for name, key in (("Eye", "eye_direction"), ("Light", "light_direction")):
        ray = wedge["angular_account"]["wedges"][2][key]["A"]
        span = prepared[name]
        assert dist([component / span["length"] for component in span["forward_A"]], ray) < 1e-12
    return {"three_PITTONING_localities": localities, "modeled_contact_patches": body["contact_patches"],
            "historical_hip_fan": body["fan_archived"], "sacral_directed_comparison_chords": lines,
            "groundward_file_world_coordinate": None, "physical_folder_attachment": None,
            "wedges": wedge["angular_account"], "directed_optical_comparisons": pairs,
            "prepared_pair_to_pocketing_and_inverse": prepared,
            "prepared_pair_extent_scope": "Detached Eye and Light each reach the appointed receiver at t=1.",
            "mounted_eye_socket_extents": None, "mounted_sixth_to_seventh_and_return": None,
            "consequential_re_clasping_readiness": None}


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
    attachment = build_attachment(ground, groundwork["center"])
    return {
        "source_inventory": SOURCES,
        "groundward_attachment": attachment,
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

    p.append('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1080 1068" width="1080" height="1068" role="img" aria-labelledby="title">')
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
    panel(40, 717, "Groundward plan · three PITTONING points")
    attachment = data["groundward_attachment"]
    body_plan = lambda p: (253 + 62*(p[0]-3), 856 - 62*(p[2]+3))
    element("circle", cx=253, cy=856, r=93, fill="none", stroke=GREEN, stroke_width=2)
    hip_order = ["sacral", "XT hip", "YT hip", "sacral"]
    landmarks = attachment["three_PITTONING_localities"]
    line([body_plan(landmarks[key]["A"]) for key in hip_order], COPPER)
    for key, location in landmarks.items():
        x, y = body_plan(location["A"])
        element("circle", cx=x, cy=y, r=3.5, fill=COPPER)
    for label_x, label_y, key, color in ((116,879,"YT hip", COPPER),
          (320,879,"XT hip", COPPER), (322,926,"sacral", COPPER)):
        x, y = body_plan(landmarks[key]["A"])
        line([(x,y),(label_x+7,label_y-9)], color, "3 5")
        label(label_x,label_y,key,14,color)
    x, y = body_plan(attachment["sacral_directed_comparison_chords"]["World ZERO"]["stop_A"])
    line([body_plan(landmarks["sacral"]["A"]),(x,y)],BLUE,"4 4")
    element("circle",cx=x,cy=y,r=3.5,fill=BLUE)
    label(x+11,y-3,"World ZERO",14,BLUE)
    label(65,977,"XZ plan · r1.5 circle · Folder has no World point.",14)

    panel(550, 717, "Signed A plan · directed Eye and Light")
    optical_plan = lambda p: (748 + 50*(p[0]-3), 940 - 50*(p[2]+3))
    pairs = attachment["directed_optical_comparisons"]
    for key, color, dash in (("Sixteenth seated issuance", BLUE, "none"),
          ("independent Projectioning", RED, "5 5"),
          ("historical eye", COPPER, "3 4"), ("historical light", COPPER, "none")):
        ray = pairs[key]
        start, stop = [optical_plan(ray[c]) for c in ("start_A", "stop_A")]
        line([start,stop],color,dash)
        for x, y in (start, stop):
            element("circle",cx=x,cy=y,r=4,fill=color)
    for key, ray in attachment["prepared_pair_to_pocketing_and_inverse"].items():
        start, stop = [optical_plan(ray[c]) for c in ("start_A", "stop_A")]
        line([start,stop],GREEN,"none" if key == "Eye" else "3 5")
        for x, y in (start, stop):
            element("circle",cx=x,cy=y,r=3,fill=GREEN)
    label(576,806,"Issued THREE",14,BLUE)
    label(576,837,"Closed Light exterior",14,RED)
    label(844,871,"Prepared Pocketing",14,GREEN)
    label(844,927,"Historical side crossing",14,COPPER)
    label(576,977,"B preserves the signed angles and the exact inverse.",14)
    label(42, 1038, "The plate carries named source operands and adverse controls. Its sections have independent scales.", 14)
    p.append("</svg>")
    (HERE / "sections.svg").write_text("\n".join(p) + "\n", encoding="utf-8")


if __name__ == "__main__":
    result = build()
    (HERE / "registrations.json").write_text(
        json.dumps(result, ensure_ascii=False, indent=2, sort_keys=True)+"\n", encoding="utf-8")
    draw(result)
