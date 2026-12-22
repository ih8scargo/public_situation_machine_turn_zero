"""Rebuild the finite XXVI Groundward comparison from the pinned native read."""
import argparse
import json
import math
from pathlib import Path
from xml.sax.saxutils import escape

EPS = 1e-9


def add(a, b):
    return [x + y for x, y in zip(a, b, strict=True)]


def scale(a, scalar):
    return [x * scalar for x in a]


def sub(a, b):
    return add(a, scale(b, -1))


def dot(a, b):
    return sum(x * y for x, y in zip(a, b, strict=True))


def cross(a, b):
    return [a[i - 2] * b[i - 1] - a[i - 1] * b[i - 2] for i in range(3)]


def unit(a):
    return scale(a, 1 / math.hypot(*a))


def mean(points):
    return [sum(items) / len(points) for items in zip(*points, strict=True)]


def yaw(a):
    return [a[2], a[1], -a[0]]


def inverse_yaw(a):
    return [-a[2], a[1], a[0]]


def rotate(point, origin, rotation=yaw):
    return add(origin, rotation(sub(point, origin)))


def elevation(a):
    return math.degrees(math.atan2(a[1], math.hypot(a[0], a[2])))


def signed_angle(a, b, normal):
    return math.degrees(math.atan2(dot(normal, cross(a, b)), dot(a, b)))


def plane_cut(segment, origin, normal):
    a, b = segment
    delta = sub(b, a)
    t = dot(normal, sub(origin, a)) / dot(normal, delta)
    return {"parameter": t, "point": add(a, scale(delta, t))}


def frame(probe):
    origin, *endpoints = probe
    basis = [sub(p, origin) for p in endpoints]

    def direction(a):
        return [dot(a, row) for row in zip(*basis, strict=True)]

    def point(a):
        return add(origin, direction(a))

    def inverse(b):
        return [dot(axis, sub(b, origin)) for axis in basis]

    assert abs(dot(basis[0], cross(basis[1], basis[2])) - 1) < EPS
    return point, direction, inverse


def ground_first(native, selected_wedge, quarter_step):
    ground = native["ground"]
    center, up = ground["center"], ground["normal"]
    radius = math.dist(center, native["human_circle"]["points"][0])
    depth = native["coil"]["stations"][0]["point"][1]
    lower, upper = 3, native["rail"]["roof"][1]
    outer = sub(native["human_circle"]["points"][0], center)
    posts = []
    for i in range(4):
        foot = add(center, outer)
        bend = add(foot, scale(up, depth))
        bearing = unit(cross(outer, up))
        posts.append({
            "id": f"W{i + 1}",
            "extension": [add(center, scale(up, depth)), bend],
            "ground_intersection": foot,
            "bend": bend,
            "post": [bend, add(foot, scale(up, upper))],
            "structural_table_exit": add(foot, scale(up, lower)),
            "plane": {
                "normal": unit(outer), "bearing": bearing,
                "corners": [
                    add(bend, scale(bearing, x)) if h == depth
                    else add(add(foot, scale(up, h)), scale(bearing, x))
                    for x, h in [(0, depth), (2, depth), (2, upper), (0, upper)]
                ],
            },
            "pretend_ray": unit(add(bearing, up)),
            "quarter_step": quarter_step,
        })
        outer = yaw(outer)
    selected = posts[selected_wedge - 1]
    return {
        "source_center": center, "fixed_post": native["fixed"]["post"], "posts": posts,
        "selected": selected, "radius": radius, "diameter": 2 * radius,
        "trial_depth": depth, "structural_table_level": lower, "roof": upper,
        "outer_rail_reference": native["rail"]["stations"][-1]["point"],
        "table_contact_stock_on_selected_axis": selected_wedge == 1,
        "region": {"base_y": lower, "top_y": upper, "height": upper - lower,
                   "inner_radius": None, "section_thickness": None, "mount": None},
    }


def projection_first(native):
    # Two native previews from one Eye. Bisect the signed Ground intersections.
    # Use the THERE reference and prospective FIVE for a separate COB trial.
    ground = native["ground"]
    center, up = ground["center"], ground["normal"]
    here, there = (native["bellows"][i] for i in (0, 3))
    slices = {}
    for name, section in [("HERE", here), ("THERE", there)]:
        cut = plane_cut(section["sight"], center, up)
        coordinates = [dot(sub(cut["point"], center), ground[key]) for key in ("u", "v")]
        slices[name] = {"source": section, "ground_cut": cut, "ground_coordinates": coordinates,
                        "inside_finite_ground": max(map(abs, coordinates)) <= 2}
    foot = mean([item["ground_cut"]["point"] for item in slices.values()])
    five = native["charts"]["A"]["five"]["prospective_five"]
    cob = sub(five, there["reference"])
    along = unit([cob[0], 0, cob[2]])
    normal = unit(cross(up, along))
    return {
        "slices": slices, "post": [foot, add(foot, scale(up, native["rail"]["roof"][1]))],
        "plane": {"normal": normal, "bearing": along, "origin": foot},
        "cob": [there["reference"], five], "source_five": native["charts"]["A"]["five"],
        "purchase": five, "purchase_elevation": elevation(cob),
        "purchase_azimuth": signed_angle(ground["u"], along, up),
        "return_elevation": elevation(scale(cob, -1)), "mounted_hand": None,
        "mounted_angle": None, "re_step_election": None,
        "native_prepared_vs_re_step": native["charts"]["A"]["reseating_purchase"],
        "first_missing_registration": (
            "A signed same-occurrence Bellows-to-Post transform and finite receiver tying "
            "the two sight previews to the native Post and a supported COB/FIVE purchase."
        ),
    }


def compare_constructions(native, ground, projection):
    post = ground["selected"]
    foot = post["ground_intersection"]
    up = native["ground"]["normal"]
    reference = projection["purchase"]
    at_reference_height = plane_cut(
        [post["structural_table_exit"], add(post["structural_table_exit"], post["pretend_ray"])],
        reference, up
    )["point"]
    post_residual = sub(projection["post"][0], foot)
    ground_basis = post["plane"]["normal"], up, post["plane"]["bearing"]
    projected_basis = projection["plane"]["normal"], up, projection["plane"]["bearing"]
    return {
        "convention": "Projectioning minus Ground-first in A; positive azimuth about +Y.",
        "ground_candidate_at_five_height": at_reference_height,
        "post_delta": post_residual, "post_axis_angle": 0,
        "post_gap": math.hypot(*post_residual),
        "five_delta": sub(reference, at_reference_height),
        "five_plane_signed_gap": dot(post["plane"]["normal"], sub(reference, foot)),
        "plane_yaw": signed_angle(post["plane"]["normal"], projection["plane"]["normal"], up),
        "angle_delta": projection["purchase_elevation"] - elevation(post["pretend_ray"]),
        "ground_frame_hand": dot(ground_basis[0], cross(*ground_basis[1:])),
        "projection_frame_hand": dot(projected_basis[0], cross(*projected_basis[1:])),
        "purchased_load": None, "angular_datum_registered": None,
    }


def posture(native, point_b):
    body = native["body"]
    xt, yt = body["hips"]["left"], body["hips"]["right"]
    center = mean([xt, yt])
    # Trial rotation about the pair midpoint keeps the inter-hip segment rigid.
    theta = math.radians(-6)
    sin, cos = math.sin(theta), math.cos(theta)

    def tilt(p):
        x, y, z = sub(p, center)
        return add(center, [cos * x - sin * y, sin * x + cos * y, z])

    tilted = tilt(xt), tilt(yt)
    sacral = body["sacral"]
    shift = [sacral[0] - center[0], 0, sacral[2] - center[2]]
    centered = [add(p, shift) for p in tilted]
    delta = centered[1][1] - centered[0][1]
    assert delta > 0 and abs(delta - (tilted[1][1] - tilted[0][1])) < EPS
    assert abs(math.dist(*centered) - math.dist(xt, yt)) < EPS
    return {
        "native": body, "trial_about_A_plus_z_degrees": -6, "trial": tilted,
        "centering_translation": shift, "centered_A_XT_YT": centered,
        "centered_B_XT_YT": list(map(point_b, centered)), "YT_minus_XT": delta,
        "native_YT_minus_XT": yt[1] - xt[1], "appointment": "YT ready; awaiting seat and election",
        "appointed_amount": None, "hip_mount": None, "real_advances": 0,
    }


def pointing(native, previous, point_b, direction_b, inverse_b):
    chart = native["charts"]["A"]
    stick = chart["pointer"]
    arrow = unit(stick["delta"])
    tube = chart["tube"]
    normal = native["ground"]["normal"]
    anchors = [interval["from"] for interval in native["lily"]["intervals"]]
    arrows = [arrow, arrow]
    assert math.dist(anchors[0], anchors[1]) > 0
    trials = {}
    for group, leaves in [("as_drawn", previous["leaves"]), ("mirrored", previous["alternate_mirror"])]:
        trials[group] = {}
        for name, leaf in leaves.items():
            first, last = leaf["A"][0], leaf["A"][-1]
            trials[group][name] = {
                "endpoints": [first["center"], last["center"]],
                "pointing": arrows, "travel_tangents": [first["basis"][2], last["basis"][2]],
                "reverse_travel_tangents": [scale(last["basis"][2], -1), scale(first["basis"][2], -1)],
                "hand_indicator": leaf.get("hand_indicator"),
                "section_face_normals": [first["basis"][2], last["basis"][2]],
            }
    return {
        "stick": stick, "native_lily": native["lily"],
        "directions_A": arrows, "directions_B": list(map(direction_b, arrows)),
        "position_mount": None,
        "display_pad_anchors_A": anchors, "display_pad_anchors_B": list(map(point_b, anchors)),
        "display_pad_plane_normals_A": [normal, normal],
        "tube_endpoints_A": [tube[0], tube[-1]],
        "tube_endpoints_B": list(map(point_b, [tube[0], tube[-1]])),
        "tube_endpoint_travel_tangents_A": [unit(sub(tube[1], tube[0])), unit(sub(tube[-1], tube[-2]))],
        "tube_mount": native["tube_mount"], "tube_source": native["tube_source"],
        "reciprocal_stick_read_residual": max(math.dist(a, inverse_b(point_b(a))) for a in stick["endpoints"]),
        "reciprocal_native_tube_residual": max(math.dist(point_b(a), b) for a, b in zip(tube, native["charts"]["B"]["tube"], strict=True)),
        "same_direction_dot": dot(*arrows), "inverted_pad_control_dot": dot(arrow, scale(arrow, -1)),
        "reverse_travel_negates_pointing": False, "leaf_trials": trials,
        "fixture_note": "Workshop coordinates are displayed as unmounted trial anchors; no Workshop-to-Harbor transform.",
    }


def clearance(native, previous):
    comparison = previous["comparison"]
    keyboard = previous["native"]["charts"]["A"]["cage"]["slate"]["corners"]
    low_x, low_y, z = keyboard[0]
    high_x, high_y, _ = keyboard[2]

    def margin(point):
        x, y, _ = point
        return min(x - low_x, high_x - x, y - low_y, high_y - y)

    def keyboard_cut(a, b):
        return plane_cut([a, b], [low_x, low_y, z], [0, 0, 1])

    rows = previous["leaves"]["issuing"]["A"]
    rails = []
    for i in range(4):
        pairs = zip(rows[:-1], rows[1:], strict=True)
        cuts = [keyboard_cut(a["corners"][i], b["corners"][i]) for a, b in pairs]
        cut = next(cut for cut in cuts if 0 <= cut["parameter"] <= 1)
        rails.append({**cut, "margin": margin(cut["point"])})
    retained = comparison["keyboard_corner_crossings_sampled"]
    assert max(abs(a["margin"] - b["margin"]) for a, b in zip(rails, retained, strict=True)) < EPS
    chord_cut = keyboard_cut(rows[0]["center"], rows[-1]["center"])
    assert abs(margin(chord_cut["point"]) - comparison["keyboard_center_straight"]["margin"]) < EPS
    slit = previous["slit"]["A"]
    root = rows[0]["corners"]
    slit_margin = min(min(p[0] - slit[0][0], slit[2][0] - p[0],
                          p[1] - slit[0][1], slit[2][1] - p[1]) for p in root)
    assert abs(slit_margin - previous["slit"]["minimum_root_margin"]) < EPS
    section = comparison["keyboard_section_at_crossing"]
    center_margin = margin(section["center"])
    assert abs(center_margin - comparison["keyboard_center_curved"]["margin"]) < EPS
    out = {}
    for chart, reference in native["charts"].items():
        course = reference["native_leaves"]
        cuts = {}
        for face in ("front", "rear"):
            cut = course["hands"]["directed"]["returning"]["finite"][f"seat_back_{face}"]
            count = sum(any(hit["inside"] for hit in track) for track in cut["four_corner_tracks"])
            assert count == 2 and not any(hit["inside"] for hit in cut["center"])
            cuts[face] = {
                "center": cut["center"], "four_corner_tracks": cut["four_corner_tracks"],
                "inside_tracks": count, "voicing_intersections": course["comparison"]["voicing_seat_back"][face],
            }
        out[chart] = cuts
    assert sum(r["margin"] < 0 for r in rails) == 2
    return {
        "XXVI": {"slit": previous["slit"], "issuing_widths": previous["leaves"]["issuing"]["widths"],
                 "returning_widths": previous["leaves"]["returning"]["widths"],
                 "rear_transverse": comparison["behind_seat_transverse"],
                 "slate_center_chord": comparison["keyboard_center_straight"],
                 "slate_center_curved": comparison["keyboard_center_curved"],
                 "slit_retested_margin": slit_margin, "retested_curved_margin": center_margin,
                 "slate_rails": rails, "worst_rail_margin": min(r["margin"] for r in rails),
                 "stock_rail_intersections": comparison["fixed_stock_rail_intersections"]},
        "Gobbs_native_matching_fixture": out,
        "occupied_passage": None, "supported_load": None,
    }


def custody(previous):
    a = previous["addresses"]
    assert [r["address"] for r in a["rows"]] == list(range(1, 32))
    assert sum(r["position"] is not None for r in a["rows"]) == 1
    assert a["reciprocal_debit"] == 0
    return a


def offsets(native, origin, point_b, direction_b, context):
    stations = [s["point"] for s in native["coil"]["stations"][0:11:2]]
    start = stations[0]
    increment = scale(native["coil"]["next_pitch"], 0.25)
    assert math.dist(increment, sub(stations[1], rotate(start, origin))) < EPS
    state, zero = start, start
    inherited = [0, 0, 0]
    records = []
    last = "W0"
    for i, observed in enumerate(stations[1:], 1):
        before = state
        rotated = rotate(before, origin)
        zero = rotate(zero, origin)
        applied = yaw(inherited)
        state = add(rotated, increment)
        cumulative = add(applied, increment)
        reversed_point = rotate(sub(state, increment), origin, inverse_yaw)
        assert math.dist(state, observed) < EPS and math.dist(reversed_point, before) < EPS
        assert math.dist(state, add(zero, cumulative)) < EPS
        current = f"W{i}"
        records.append({
            **context, "id": current, "parent": last, "appointed_quarter": i,
            "phase_before_degrees": 90 * (i - 1),
            "phase_after_degrees": 90 * i,
            "phase_after_modulo_degrees": 90 * i % 360,
            "before_A": before, "before_B": point_b(before),
            "inherited_offset_A": inherited, "rotated_inherited_offset_A": applied,
            "new_offset_A": increment, "new_offset_B": direction_b(increment),
            "new_offset_in_rotating_local_A_axes": inverse_yaw(increment),
            "rotated_before_A": rotated, "after_A": state, "after_B": point_b(state),
            "zero_offset_after_A": zero, "cumulative_displacement_A": cumulative,
            "cumulative_displacement_B": direction_b(cumulative),
            "horizontal_radius": math.hypot(state[0] - origin[0], state[2] - origin[2]),
            "height": state[1], "world_radial_direction_A": unit([state[0]-origin[0], 0, state[2]-origin[2]]),
            "trigger": "explicit local comparison navigation to this saved row; native offset trigger NIL",
            "order": "rotate about Ground Post foot, then add a vector in the common chart",
            "sampled_native_A": observed, "sample_residual": math.dist(state, observed),
            "inverse_A": reversed_point, "inverse_residual": math.dist(before, reversed_point),
        })
        last, inherited = current, cumulative

    current = state
    for _ in records:
        current = rotate(sub(current, increment), origin, inverse_yaw)
    wrong_origin = add(origin, [0.25, 0, 0])
    wrong = start
    wrong_errors = []
    for row in records:
        wrong = add(rotate(wrong, wrong_origin), increment)
        wrong_errors.append(math.dist(wrong, row["after_A"]))
    trial = [0.25, 0, 0]
    world_after = add(rotate(start, origin), trial)
    local_before = rotate(add(start, trial), origin)
    assert math.dist(current, start) < EPS and math.dist(world_after, local_before) > EPS
    return {
        "baseline": start, "rows": records, "reverse_to_baseline": current,
        "reverse_to_baseline_residual": math.dist(current, start),
        "restore": {"select_row": "W0", "saved_A": start, "writes": 0},
        "wrong_origin": wrong_origin, "wrong_origin_residuals": wrong_errors,
        "noncommuting_control": {"trial_offset": trial, "world_after": world_after,
                                 "local_before": local_before, "gap": math.dist(world_after, local_before)},
        "duplicate_navigation": {"selected_row": "W2", "second_read_additional_offset": 0},
        "inferred_offsetting_the_offsetting": "R(inherited) + new",
        "inferred_setting_off_the_offsetting": "select a finite saved comparison by its index",
        "native_setting_off_the_offsetting": None,
    }


def gallery_model(path, native, result):
    ground = result["ground_first"]
    origin = ground["source_center"]
    radius = ground["radius"]
    lines = ["# CR-164 Groundward Gallery | PRETEND | chart A, EX-TENT | y up"]
    index = 1

    def draw(name, points, face=False):
        nonlocal index
        lines.append(f"o {name}")
        lines.extend("v " + " ".join(f"{value:.9f}" for value in point) for point in points)
        prefix = "f" if face else "l"
        lines.append(f"{prefix} " + " ".join(map(str, range(index, index + len(points)))))
        index += len(points)

    def rim(y):
        return [[origin[0] + radius * math.cos(i * math.tau / 64), y,
                 origin[2] - radius * math.sin(i * math.tau / 64)] for i in range(65)]

    draw("Finite_Ground", native["ground"]["boundary"])
    draw("Native_Post", ground["fixed_post"])
    draw("Wedding_Ring_at_Table_level", rim(ground["structural_table_level"]))
    draw("Wedding_Ring_at_SIX_roof", rim(ground["roof"]))
    draw("Native_coil_witness", [s["point"] for s in native["coil"]["stations"]])
    for post in ground["posts"]:
        draw(f"{post['id']}_typebar", post["extension"] + post["post"][1:])
        draw(f"{post['id']}_perpendicular_section", post["plane"]["corners"], face=True)
    lo, hi = native["table_stock"]["bounds"]
    draw("Native_Table_top", [[x, hi[1], z] for x, z in
                              [(lo[0], lo[2]), (hi[0], lo[2]), (hi[0], hi[2]), (lo[0], hi[2])]], face=True)
    draw("Native_Monitor", native["monitor"]["corners"], face=True)
    for name, reading in result["projection_first"]["slices"].items():
        draw(f"Bellows_{name}", reading["source"]["opening"])
        draw(f"Bellows_{name}_sight", reading["source"]["sight"])
    draw("PRETEND_COB_to_FIVE", result["projection_first"]["cob"])
    draw("Native_macaroni", native["charts"]["A"]["tube"])
    pointer = result["pointing"]
    for i, p in enumerate(pointer["tube_endpoints_A"], 1):
        draw(f"Tunnel_end_{i}_independent_pointer", [p, add(p, scale(pointer["directions_A"][i-1], 0.5))])
    path.write_text("\n".join(lines) + "\n")


def gallery_plate(path, native, result):
    ground = result["ground_first"]
    projection = result["projection_first"]
    pointers = result["pointing"]
    s = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1200 933" role="img" aria-labelledby="title">',
         '<title id="title">CR-164 Groundward Gallery signed comparison</title>',
         '<style>text{font:14px sans-serif;fill:#24363a}.title{font:bold 32px sans-serif}.head{font:bold 19px sans-serif}.sub{font:14px sans-serif;fill:#435b5b}.bearing{font:bold 14px sans-serif;fill:#15675f}.warn{fill:#9d432d}</style>',
         '<defs><marker id="arrow" markerWidth="8" markerHeight="8" refX="6" refY="3" orient="auto"><path d="M0 0 L6 3 L0 6" fill="none" stroke="#15675f"/></marker></defs>',
         '<rect width="1200" height="933" fill="#f1eee6"/>']

    def label(x, y, value, style=""):
        s.append(f'<text x="{x}" y="{y}" class="{style}">{escape(value)}</text>')

    def panel(x, y, title, note):
        s.append(f'<rect x="{x}" y="{y}" width="564" height="386" rx="14" fill="#fffdf7" stroke="#d7d7c8"/>')
        label(x + 22, y + 32, title, "head")
        label(x + 22, y + 56, note, "sub")

    def draw(project, points, color, *, fill="none", dash="", arrow=False):
        coords = " ".join(f"{x:.2f},{y:.2f}" for x, y in map(project, points))
        end = ' marker-end="url(#arrow)"' if arrow else ""
        s.append(f'<polyline points="{coords}" fill="{fill}" stroke="{color}" '
                 f'stroke-width="2.4" stroke-dasharray="{dash}"{end}/>')

    def mark(project, point, label_text, color="#15675f", dx=8, dy=-7):
        x, y = project(point)
        s.append(f'<circle cx="{x:.2f}" cy="{y:.2f}" r="4" fill="{color}"/>')
        label(x + dx, y + dy, label_text, "bearing" if color == "#15675f" else "warn")

    label(32, 51, "Groundward Gallery and Wedding Ring", "title")
    label(34, 79, "Bill Green XXVI · Traversaling Seat Bearinging Archway · PRETEND · Chart A / EX-TENT", "sub")
    panel(24, 105, "Ground plan", "Ground y = 0 · +X right, −Z up · four signed quarters")
    plan = lambda p: (105 + 58 * (p[0] - 1), 410 + 54 * (p[2] + 1))
    draw(plan, native["ground"]["boundary"], "#a0a594", fill="#eef1e9")
    draw(plan, native["human_circle"]["points"] + native["human_circle"]["points"][:1], "#15675f")
    lo, hi = native["table_stock"]["bounds"]
    draw(plan, [[x, 0, z] for x, z in [(lo[0], lo[2]), (hi[0], lo[2]), (hi[0], hi[2]),
                                      (lo[0], hi[2]), (lo[0], lo[2])]], "#8b6446", fill="#efe2cf")
    for row in ground["posts"]:
        draw(plan, row["extension"], "#15675f", dash="5 3")
        mark(plan, row["ground_intersection"], row["id"])
    draw(plan, [ground["selected"]["ground_intersection"],
                add(ground["selected"]["ground_intersection"], scale(ground["selected"]["plane"]["bearing"], 2))],
         "#15675f", arrow=True)
    mark(plan, ground["source_center"], "CENTER")
    mark(plan, [6.18, 0, -1.86], "Table", "#9d432d")
    label(46, 461, "Radius 1.50 · +90° about +Y takes +X toward −Z.", "sub")

    panel(612, 105, "Cutaway from below", "Oblique view · typebars reach out from CENTER below Ground")
    below = lambda p: (868 + 68 * (p[0] - 3) + 28 * (p[2] + 3),
                       320 + 32 * (p[2] + 3) - 52 * p[1])
    draw(below, native["ground"]["boundary"], "#a0a594", dash="7 4")
    for row in ground["posts"]:
        draw(below, row["extension"], "#b16442")
        draw(below, [row["bend"], add(row["ground_intersection"], [0, 1.8, 0])], "#15675f")
        mark(below, row["bend"], row["id"] + " bend", "#9d432d")
    mark(below, add(ground["source_center"], [0, ground["trial_depth"], 0]), "under CENTER", "#9d432d", dy=16)
    label(634, 461, "Bend y = −1.00 follows the first coil level as a trial depth.", "sub")

    panel(24, 510, "Full-height longitudinal section", "Projection along +Z · Ground, Seat, Monitor and Table identified")
    side = lambda p: (83 + 58 * (p[0] - 1), 825 - 26 * p[1])
    chosen = ground["selected"]
    height_box = [[1.5, 3, 0], [4.5, 3, 0], [4.5, 6, 0], [1.5, 6, 0], [1.5, 3, 0]]
    draw(side, height_box, "#15675f", fill="#e0eee5")
    draw(side, [[1, 0, 0], [7.5, 0, 0]], "#919b88")
    draw(side, ground["fixed_post"], "#354d50", dash="5 3")
    draw(side, chosen["post"], "#15675f")
    draw(side, chosen["extension"], "#b16442")
    draw(side, [lo, [hi[0], lo[1], lo[2]], hi, [lo[0], hi[1], hi[2]], lo], "#b16442")
    mark(side, native["seat"], "Seat")
    mark(side, native["monitor"]["center"], "Monitor")
    mark(side, native["table"], "Table top", "#9d432d")
    mark(side, ground["outer_rail_reference"], "EIGHT")
    mark(side, [1.68, 6, 0], "SIX roof")
    label(46, 878, "W1 meets the Table’s near edge at the structural level y = 3.", "sub")

    panel(612, 510, "Both Lily Pads and both tunnel ends", "Fixed Chart A · same marked pointing · travel reads both ways")
    pad = lambda p: (916 + p[0] * 93, 666 - 90 * (p[1] + 0.7) + 20 * p[2])
    for i, p in enumerate(pointers["display_pad_anchors_A"], 1):
        dx, dz = [0.125, 0, 0], [0, 0, 0.125]
        corners = [add(add(p, scale(dx, x)), scale(dz, z)) for x, z in
                   [(-1, -1), (1, -1), (1, 1), (-1, 1), (-1, -1)]]
        draw(pad, corners, "#15675f", fill="#e0eee5")
        draw(pad, [p, add(p, scale(pointers["directions_A"][0], 0.5))], "#15675f", arrow=True)
        mark(pad, p, f"Pad {i}", dy=22)
    tunnel = lambda p: (716 + 91 * (p[0] - 3.5), 779 - 23 * (p[1] - 3.1) + 12 * (p[2] + 1.09))
    draw(tunnel, native["charts"]["A"]["tube"], "#b16442")
    for i, p in enumerate(pointers["tube_endpoints_A"], 1):
        draw(tunnel, [p, add(p, scale(pointers["directions_A"][0], 0.5))], "#15675f", arrow=True)
        mark(tunnel, p, f"End {i}", dy=20)
    stick = pointers["stick"]["endpoints"]
    stick_view = lambda p: (701 + 95 * (p[0] - 3), 670 - 90 * (p[1] - 2.4) + 20 * (p[2] + 1))
    draw(stick_view, stick, "#15675f", arrow=True)
    mark(stick_view, stick[0], "Little stick", dy=22)
    label(634, 878, "Lily Pad anchors shown detached. Workshop-to-Harbor mount is NIL.", "sub")
    label(31, 919, "Signed comparison only. Native roof and Table boundary are surveyed. The full-height Ring envelope is PRETEND.", "sub")
    s.append("</svg>")
    path.write_text("\n".join(s) + "\n")


def build(native, previous, wedge):
    ground = ground_first(native, wedge, 90)
    projection = projection_first(native)
    comparison = compare_constructions(native, ground, projection)
    point_b, direction_b, inverse_b = frame(native["charts"]["B"]["basis_probe"])
    pads = pointing(native, previous, point_b, direction_b, inverse_b)
    hips = posture(native, point_b)
    addresses = custody(previous)
    origin = ground["source_center"]
    context = {
        "build": native["build"], "source": native["coil"]["source"],
        "reference_origin_A": origin, "reference_origin_B": point_b(origin),
        "chart_A_axes": {"u": [1, 0, 0], "up": [0, 1, 0], "v": [0, 0, -1]},
        "chart_B_axes": [direction_b(d) for d in ([1, 0, 0], [0, 1, 0], [0, 0, -1])],
        "units": "EX-TENT and degrees", "mode": "PRETEND read-only comparison",
        "TURN_before": 0, "TURN_after": 0, "authority": "CR-164 Groundward supplement; inspection",
        "seated": False, "explicit_election": False, "native_trigger": None,
        "material_debit": 0, "selected_address": 1,
        "selected_occurrence": addresses["rows"][0]["identity"],
        "occurrence_custody": "/addresses/rows/0", "material_account": "/addresses",
        "ground_intersection_post_and_plane": "/ground_first/posts",
        "lily_and_tunnel_pointing": "/pointing", "hip_levels": "/posture",
        "bellows_and_five": "/projection_first", "angular_residuals": "/comparison",
    }
    comparison["B"] = {
        "post_delta": direction_b(comparison["post_delta"]),
        "five_delta": direction_b(comparison["five_delta"]),
        "ground_candidate_at_five_height": point_b(comparison["ground_candidate_at_five_height"]),
        "projection_candidate_FIVE": point_b(projection["purchase"]),
        "projection_post": list(map(point_b, projection["post"])),
        "plane_yaw_about_signed_up": comparison["plane_yaw"],
        "elevation_difference_about_signed_ground": comparison["angle_delta"],
    }
    offset = offsets(native, origin, point_b, direction_b, context)
    for row in offset["rows"]:
        row["displayed_post_index"] = row["appointed_quarter"] % 4
        row["ground_intersection_post_and_plane"] += f'/{row["displayed_post_index"]}'
    assert pads["reciprocal_native_tube_residual"] < EPS
    return {
        "sources": {"build": native["build"], "entering_checkpoint": "43037f322c4c7b1529bfc7cec62959cc84a07ff5",
                    "native_leaf_behavior": "145c5d81d9ade6d46987c4893b3da9cc84d216b0",
                    "authority": "72ee1139a42c24b9ea28d735d7d25f0d584f348e",
                    "XXVI_previous": previous["executable"], "geometry_revision": native["geometry_revision"]},
        "ground_first": ground, "projection_first": projection, "comparison": comparison,
        "angles": {"axes_A_X_up_Z": [[1, 0, 0], [0, 1, 0], [0, 0, 1]],
                   "quarter": 90, "pretend_projection": [0, 1, 1], "pretend_elevation": elevation([0, 1, 1]),
                   "cubical_diagonal": [1, 1, 1], "cubical_elevation": elevation([1, 1, 1])},
        "pointing": pads, "posture": hips, "clearance": clearance(native, previous), "offsets": offset,
        "addresses": addresses, "native_guards": {
            "without_current_lock": native["empty_sweep_guard"],
            "without_current_four_prospect": native["empty_surface_guard"],
            "seat_and_explicit_election_required_by_appointment": True,
            "successful_sweep_executed": False, "owner_writes": 0,
        },
    }


def readout(path, result):
    # One self-contained reader. Fragment/query-free controls work from file://.
    data = {
        "baseline": result["offsets"]["baseline"], "rows": result["offsets"]["rows"],
        "posts": result["ground_first"]["posts"], "pointers": result["pointing"]["directions_A"],
        "hips": result["posture"]["centered_A_XT_YT"], "projection": result["projection_first"],
        "addresses": result["addresses"]["rows"], "comparison": result["comparison"],
    }
    encoded = json.dumps(data, sort_keys=True, separators=(",", ":")).replace("<", r"\u003c")
    html = """<!doctype html>
<html lang="en">
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>CR-164 · Groundward Gallery readout</title>
<style>
:root{color-scheme:light;color:#24363a;background:#f1eee6;font:16px/1.55 system-ui,sans-serif}
body{max-width:75rem;margin:auto;padding:1.5rem} h1{font-size:clamp(1.8rem,4vw,2.5rem);line-height:1.15}
a{color:#165c52} button,select{font:inherit;padding:.6rem;background:#fffdf7;color:inherit;border:1px solid #69827d;border-radius:.4rem}
button:disabled{opacity:.48} button:focus-visible,select:focus-visible,a:focus-visible{outline:3px solid #9d432d;outline-offset:3px}
nav{display:flex;gap:.6rem;flex-wrap:wrap} section,details{padding:1rem;margin:1rem 0 0;border:1px solid #d7d7c8;border-radius:.65rem;background:#fffdf7}
section h2{margin-top:0} dl{display:grid;grid-template-columns:minmax(9rem,1fr) minmax(0,2fr);gap:.25rem .9rem}
dd{margin:0;font-variant-numeric:tabular-nums;overflow-wrap:anywhere} pre{white-space:pre-wrap;overflow-wrap:anywhere;font-size:.87rem}
</style>
<main>
<h1>Groundward Gallery and Wedding Ring</h1>
<p>Bill Green XXVI · PRETEND comparison · TURN 0</p>
<p><a href="gallery.svg">Signed drawings</a> · <a href="gallery.obj">3D section</a> · <a href="evidence.json">Machine-readable evidence</a></p>
<nav aria-label="Prepared quarter history">
<button id="prev">Predecessor</button>
<label>Comparison <select id="quarter">
<option value="0">W0 · saved baseline</option><option value="1">W1 · 90°</option>
<option value="2">W2 · 180°</option><option value="3">W3 · 270°</option>
<option value="4">W4 · 360°</option><option value="5">W5 · 450°</option>
</select></label>
<button id="next">Next comparison</button><button id="restore">Restore baseline</button>
</nav>
<p id="status" role="status"></p>
<section><h2>Offset in signed Chart A / EX-TENT</h2><dl id="state"></dl></section>
<section><h2>Appointed Wedging</h2>
<label>Inspect section <select id="wedge"><option>W1</option><option>W2</option><option>W3</option><option>W4</option></select></label>
<dl id="geometry"></dl>
<details><summary>Signed sections, Bellows slices and FIVE</summary><pre id="cross"></pre></details>
</section>
<details><summary>ONE selected address and other THIRTY reserved</summary><pre id="addresses"></pre></details>
</main>
<script id="evidence" type="application/json">__EVIDENCE__</script>
<script>
const byId = id => document.getElementById(id);
const data = JSON.parse(byId("evidence").textContent);
const quarter = byId("quarter");
const wedge = byId("wedge");
const vector = v => v ? v.map(n => n.toFixed(6)).join(", ") : "NIL";
function rows(id, values) {
  const list = byId(id);
  list.replaceChildren();
  for (const [label, value] of values) {
    const term = document.createElement("dt");
    const detail = document.createElement("dd");
    term.textContent = label;
    detail.textContent = value;
    list.append(term, detail);
  }
}
function render() {
  const i = Number(quarter.value);
  const current = data.rows[i - 1];
  byId("prev").disabled = i === 0;
  byId("next").disabled = i === data.rows.length;
  byId("status").textContent = i ? current.id + " · TURN 0 · zero material debit" : "Saved baseline · TURN 0";
  rows("state", [
    ["Parent", current?.parent ?? "NIL"], ["Before A", vector(current?.before_A)],
    ["Inherited offset A", vector(current?.inherited_offset_A)], ["New offset A", vector(current?.new_offset_A)],
    ["After A", vector(current?.after_A ?? data.baseline)], ["After B", vector(current?.after_B)],
    ["Cumulative offset", vector(current?.cumulative_displacement_A)], ["Zero-offset control", vector(current?.zero_offset_after_A)],
    ["Exact inverse", vector(current?.inverse_A)], ["Trigger", current?.trigger ?? "Restore the saved comparison"],
    ["Seated / elected", "No / No"],
  ]);
  const post = data.posts[wedge.selectedIndex];
  rows("geometry", [
    ["Ground intersection", vector(post.ground_intersection)], ["Bend", vector(post.bend)],
    ["Post top", vector(post.post[1])], ["Perpendicular plane normal", vector(post.plane.normal)],
    ["XT / YT elevations", data.hips.map(p => p[1].toFixed(6)).join(" / ")],
    ["Two Lily Pad directions", data.pointers.map(vector).join(" / ")],
    ["Prospective FIVE", vector(data.projection.purchase)],
    ["First missing registration", data.projection.first_missing_registration],
  ]);
  byId("cross").textContent = JSON.stringify({post, projection: data.projection, residuals_for_W1: data.comparison}, null, 2);
}
function select(value) {
  quarter.value = String(value);
  render();
}
byId("prev").addEventListener("click", () => select(Number(quarter.value) - 1));
byId("next").addEventListener("click", () => select(Number(quarter.value) + 1));
byId("restore").addEventListener("click", () => select(0));
quarter.addEventListener("change", render);
wedge.addEventListener("change", render);
byId("addresses").textContent = data.addresses.map(row => [
  row.address, row.glyph, row.position ? "selected reference" : "reserved", row.identity
].join(" · ")).join("\\n");
render();
</script>
"""
    path.write_text(html.replace("__EVIDENCE__", encoded))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("native", type=Path, help="signed no-start native JSON")
    parser.add_argument("prior", type=Path, help="previous XXVI CR-164 evidence.json")
    parser.add_argument("--output", type=Path, help="directory to write evidence.json, SVG and OBJ")
    parser.add_argument("--wedge", type=int, choices=range(1, 5), default=1)
    parser.add_argument("--quarter", type=int, choices=range(6), help="inspect predecessor, present and next")
    args = parser.parse_args()
    native = json.loads(args.native.read_text())
    result = build(native, json.loads(args.prior.read_text()), args.wedge)
    if args.output:
        args.output.mkdir(parents=True, exist_ok=True)
        (args.output / "evidence.json").write_text(json.dumps(result, indent=2, sort_keys=True) + "\n")
        gallery_plate(args.output / "gallery.svg", native, result)
        gallery_model(args.output / "gallery.obj", native, result)
        readout(args.output / "readout.html", result)
    if args.quarter is not None:
        offset = result["offsets"]
        rows = [{"id": "W0", "after_A": offset["baseline"], "authority": "saved comparison"}] + offset["rows"]
        index = args.quarter
        neighborhood = {key: rows[i] if i in range(len(rows)) else None for key, i in
                        [("predecessor", index - 1), ("present", index), ("next", index + 1)]}
        print(json.dumps({"quarter": neighborhood, "selected_section": result["ground_first"]["selected"],
                          "comparison": result["comparison"]}, indent=2))
    elif not args.output:
        parser.error("choose --output or --quarter")


if __name__ == "__main__":
    main()
