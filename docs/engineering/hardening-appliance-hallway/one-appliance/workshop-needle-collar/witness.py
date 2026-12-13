#!/usr/bin/env python3
"""Recover fixed source coordinates and render signed Inspectioning sections."""

import argparse
import hashlib
import json
import math
import os
import subprocess
from html import escape
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = next(path for path in HERE.parents if (path / ".git").exists())
HALL = "docs/engineering/hardening-appliance-hallway/one-appliance"
EXECUTABLE = "2d3b287e6b6fbe3f9aae5232ced46104ad6b9335"
GOBBS = "e1c80e1743bfa9758a4ae6e977c49b9e2292129c"
MOTOR = "b5a093ede2c82f00075bffea89dd32de3b33a1fe"
PAIRED = "2616907bbdabf92cdf5fbf7cc8e45f71d0cf933f"
INSPECTION = "docs/architecture/inspectioning"
TOLERANCE = 1e-12
SOURCES = {}


def git(*words):
    return subprocess.check_output(["git", *words], cwd=ROOT)


def source(label, revision, file):
    address = f"{revision}:{file}"
    raw = git("show", address)
    SOURCES[label] = {
        "commit": revision,
        "path": file,
        "blob": git("rev-parse", address).decode().strip(),
        "sha256": hashlib.sha256(raw).hexdigest(),
    }
    return raw


def sub(a, b):
    return [x - y for x, y in zip(a, b)]


def add(a, b):
    return [x + y for x, y in zip(a, b)]


def mul(a, scale):
    return [x * scale for x in a]


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def unit(a):
    return mul(a, 1 / math.hypot(*a))


def cross(a, b):
    x, y, z = a
    u, v, w = b
    return [y * w - z * v, z * u - x * w, x * v - y * u]


def point_b(p):
    x, y, z = p
    return [x + 3, z + 5.02, .4 - y]


def point_a(p):
    x, y, z = p
    return [x - 3, .4 - z, y - 5.02]


def direction_b(v):
    x, y, z = v
    return [x, z, -y]


def line_offset(point, segment):
    foot, tip = segment
    axis = unit(sub(tip, foot))
    delta = sub(point, foot)
    t = dot(delta, axis)
    extent = math.dist(foot, tip)
    return {
        "point_A": point, "point_B": point_b(point),
        "signed_axis_distance_from_lower_end": t,
        "normalized_parameter": t / extent,
        "axis_miss": math.hypot(*sub(delta, mul(axis, t))),
        "finite_segment_miss": math.dist(point, add(foot, mul(axis, max(0, min(t, extent))))),
        "inside_axial_interval": 0 <= t <= extent,
    }


def intersect(segment, face):
    origin, end = segment
    axis = unit(sub(end, origin))
    center, normal = face["point"], face["normal"]
    incidence = dot(axis, normal)
    t = dot(sub(center, origin), normal) / incidence
    point = add(origin, mul(axis, t))
    in_span = all(min(row[i] for row in face["vertices"]) - TOLERANCE <= point[i]
                  <= max(row[i] for row in face["vertices"]) + TOLERANCE for i in range(3))
    on_segment = -TOLERANCE <= t <= math.dist(origin, end) + TOLERANCE
    return {
        "incidence_A": incidence, "t": t, "point_A": point, "point_B": point_b(point),
        "inside_finite_face": in_span, "inside_directed_segment": on_segment,
        "finite_contact": in_span and on_segment,
    }


def recover(seat):
    shaft = json.loads(source("Twentieth C stock", EXECUTABLE,
                              "priv/grounding/twentieth/twentieth-c-relationings.json"))["tongue"]["needle"]["shaft"]
    workshop = json.loads(source("Workshop Motor, Footings and Ribbon stations", EXECUTABLE,
                                 f"{INSPECTION}/one-working-machine/operating-witness.json"))
    source("Human reciprocal RE-STEPPING addendum", "c4c5c3b24465b634fcf3c82c76f1278ccd20e3bf",
           "docs/correspondencing/bill-seventeenth-reciprocal-re-stepping-addendum-2026-12-13.md")
    source("Native two-successor refusal and preservation", EXECUTABLE,
           "test/public_situation_machine_turn_zero/architecture/clasped_passage_test.exs")
    source("Human conjoint architectural closing addendum", "d7d44abbf865b92350f3c64c3a99ad0789c1f4ff",
           "docs/correspondencing/bill-seventeenth-conjoint-architectural-closing-addendum-2026-12-13.md")
    source("Original medium Human–Machine Piece settlement", "4db0819b3594be86d40b3811759c9773052d75e2",
           "docs/correspondencing/retreading-correspondencing-mobs.md")
    source("Earline's independent Square and Cloth qualification", "e66b017b75906216ebbf1c8856d06581057f3525",
           f"{INSPECTION}/earline-conjoint-atlas/qualification.md")
    motor = json.loads(source("Native AT REST posterior, Seat and sacral PITTONING", EXECUTABLE,
                              f"{INSPECTION}/one-working-machine/motor-witness.json"))["composition"]
    r62 = json.loads(source("R62 signed FIVE Regarding source", EXECUTABLE,
                            "docs/architecture/geometry/diagrams/tuple-excursion-inheritance-v1.json"))
    five = next(entry for entry in r62["entries"] if entry["id"] == "toybox:regarding-five")
    five = five["evidence"]["registered_stand"]
    ray = list(map(five.get, ["point", "through", "target"]))
    assert math.hypot(*cross(unit(sub(ray[1], ray[0])), unit(sub(ray[2], ray[0])))) < TOLERANCE
    first = workshop["assembly"]["transitions"][0]
    footings = workshop["assembly"]["footings"][:2]
    assert [p["station"] for p in footings] == first["footingStations"] == [12, 24]
    approach = [workshop["poses"][0]["from"], *[p["contact"] for p in footings], first["receiver"]]
    jumps = [math.dist(a, b) for a, b in zip(approach, approach[1:])]
    assert jumps[0] > jumps[1] > jumps[2]
    footing_sections = []
    for item in footings:
        face = item["platform"]
        edge = sub(face[1], face[0])
        across = sub(face[2], face[1])
        n = unit(cross(edge, across))
        center = mul(add(face[0], face[2]), .5)
        assert math.dist(center, item["contact"]) < TOLERANCE
        assert abs(math.hypot(*edge) - .25) < TOLERANCE and abs(math.hypot(*across) - .25) < TOLERANCE
        assert item["footprintMargin"] > 0 and all(abs(dot(n, sub(p, center))) < TOLERANCE for p in face)
        assert n == [0, -1, 0]
        footing_sections.append({"source": item["section"], "center_A": center, "center_B": point_b(center),
                                 "corners_A": face, "corners_B": list(map(point_b, face)),
                                 "ordered_normal_A": n, "ordered_normal_B": direction_b(n),
                                 "upward_support_normal_A": mul(n, -1), "phase_degrees": item["phase"],
                                 "prepared_footprint_margin": item["footprintMargin"], "mounted_support": None})
    route = workshop["route"]["ribbon"]
    lower, flap, upper = [item["point"] for item in route[15:18]]
    pin = json.loads(source("Signed Thirty-Third XT references", MOTOR,
                            f"{HALL}/constitutional-motor/signed-registerings.json"))["XT"]
    pivots = {
        "Groundward axis foot": pin["first"]["axis_foot"]["A"],
        "Lower Door surveyed anchor": pin["first"]["surveyed_lower_opening"]["A"],
        "Confirmed Door-side Pocketing": pin["second"]["confirmed_receiver"]["A"],
        "Surveyed Door threshold": pin["second"]["door_threshold"]["A"],
    }
    offsets = {name: line_offset(p, shaft) for name, p in pivots.items()}
    assert all(item["axis_miss"] > 1 and not item["inside_axial_interval"] for item in offsets.values())

    cushion = seat["phases"]["seat_taken"]["airCourse"]["cushionTrial"]
    pan = seat["phases"]["seat_taken"]["airCourse"]["seatPan"]
    loaded = seat["phases"]["seat_taken"]["airCourse"]["occupiedDisplacement"]
    contact = motor["contact"]
    sacral = motor["sacral"]
    assert abs(contact[1] - cushion[0][1]) < TOLERANCE and abs(contact[1] - pan[1][1]) < TOLERANCE
    assert all(cushion[0][i] < contact[i] < cushion[1][i] for i in (0, 2))
    posterior_offset = line_offset(contact, shaft)
    assert posterior_offset["finite_segment_miss"] > 1
    nearest = [cushion[0][0], shaft[0][1], cushion[1][2]]
    plan_delta = sub(nearest, shaft[0])
    clearance = math.hypot(*plan_delta)
    assert abs(clearance - 1.3104197800704935) < TOLERANCE and loaded is None

    stock_extent = math.dist(*shaft)
    lower_extent = math.dist(lower, flap)
    upper_extent = math.dist(flap, upper)
    valve = {"SIXTH toward Valve": intersect([upper, flap], route[16]),
             "SEVENTH toward Valve": intersect([lower, flap], route[16]),
             "native stock forward": intersect(shaft, route[16]),
             "native stock reverse": intersect(shaft[::-1], route[16])}
    assert [v["finite_contact"] for v in valve.values()] == [True, True, False, False]

    source("Human SEVENTH elevation appointment", "36513dcbb711cfb1cc5e28350d520916e5252a44",
           "docs/correspondencing/seventh-sail-cloth-elevation-appointmenting-2026-12-13.md")
    source("Prepared aperture and CUBICAL comparator", GOBBS,
           "docs/architecture/constitutional-invariants/round-seven-embodiment.md")
    prepared = [.5, math.sqrt(.5), .5]
    resolved = unit([1, 1, 1])
    elevation = lambda v: math.degrees(math.atan2(v[1], math.hypot(v[0], v[2])))
    def azimuth(v):
        return math.degrees(math.atan2(v[0], v[2]))

    prepared_el, resolved_el = map(elevation, [prepared, resolved])
    assert round(prepared_el, 9) == 45 and round(resolved_el, 9) == 35.264389683
    assert abs(azimuth(prepared) - azimuth(resolved)) < TOLERANCE
    pitch = resolved_el - prepared_el
    assert round(pitch, 9) == -9.735610317
    pitch_axis = unit(cross(prepared, resolved))
    angle = math.radians(-pitch)
    transported = add(mul(prepared, math.cos(angle)), mul(cross(pitch_axis, prepared), math.sin(angle)))
    assert math.dist(transported, resolved) < TOLERANCE

    original = json.loads(source("Original numbered Cloth and Cup", GOBBS,
                                 f"{INSPECTION}/convergence/witness.json"))["geometry"]["cloth"]
    points = original["four_points"]
    cup = original["cup_pivot"]
    rail = unit(sub(points[2], points[0]))
    rear = unit(sub(mul(add(points[0], points[2]), .5), cup))
    up = cross(rear, rail)
    assert dot(up, unit(sub(points[1], points[0]))) > 1 - TOLERANCE
    chord_center = mul(add(points[0], points[3]), .5)
    chord_direction = unit(sub(chord_center, sacral))
    chord_incidence = dot(chord_direction, rear)
    chord_span = math.dist(sacral, chord_center)
    assert abs(chord_incidence + .358597625) < 1e-9
    assert abs(chord_span - .878421880420) < TOLERANCE
    assert abs(dot(direction_b(chord_direction), direction_b(rear)) - chord_incidence) < TOLERANCE

    ray_axis = unit(sub(ray[-1], ray[0]))
    eye_to_four = math.dist(ray[0], ray[1])
    eye_to_three = math.dist(ray[0], ray[2])
    assert 0 < eye_to_four < eye_to_three
    assert max(math.dist(point_a(point_b(p)), p) for p in ray) < TOLERANCE

    paired = json.loads(source("Independent Groundward paired TURNs", PAIRED,
                               f"{HALL}/groundward-projectioning/measurements.json"))["collar_and_cloth"]
    turns = [[point["A"] for point in paired[name]] for name in ["vertices_before", "vertices_after"]]
    center = [2.25, 1.275, -1.425]
    rails = [unit(sub(p[1], p[0])) for p in turns]
    angles = [math.degrees(math.atan2(-p[2], p[0])) for p in rails]
    relative = math.degrees(math.atan2(dot(up, cross(*rails)), dot(*rails)))
    assert abs(relative - paired["relative_bearing"]) < TOLERANCE
    def rotate_y(point, degrees):
        x, y, z = sub(point, center)
        angle = math.radians(degrees)
        c, s = math.cos(angle), math.sin(angle)
        return add(center, [c*x + s*z, y, -s*x + c*z])

    before, after = turns
    forward = max(math.dist(rotate_y(a, relative), b) for a, b in zip(before, after))
    inverse = max(math.dist(rotate_y(b, -relative), a) for a, b in zip(before, after))
    chart_inverse = max(math.dist(point_a(point_b(p)), p) for p in before + after)
    assert max(forward, inverse, chart_inverse) < TOLERANCE
    normals = [unit(cross(sub(p[1], p[0]), sub(p[3], p[0]))) for p in turns]
    offsets_to_cloth = [dot(n, sub(lower, p[0])) for n, p in zip(normals, turns)]
    assert all(abs(dot(n, sub(upper, lower))) < TOLERANCE for n in normals)

    return {"sources": SOURCES,
            "common_material_attachment": {
                "appointment": "THIS ONE CONSTITUTIONING HUMAN–MACHINE PIECE",
                "human_continuations": [
                    "Pivot the Ray for Regarding and RE-STEP FROM THERE",
                    "Continue Fashioning and Stringing-Menting FROM YT TOWARD YT TOWARD HERE, FROM THERE"],
                "autonomous_material_succession": False,
                "native_seat_A": motor["seat"], "native_seat_B": point_b(motor["seat"]),
                "posterior_cushion_and_pan_face": posterior_offset,
                "supported_trial_interface_area": (cushion[1][0]-cushion[0][0])*(cushion[1][2]-cushion[0][2]),
                "actual_loaded_needle_C": None, "signed_loaded_axis": None,
                "occupied_compression_and_sweep": None},
            "appointed_seventh_elevation": {
                "prepared_PRETEND_degrees": 45, "Resolutioned_degrees": 35.264389683,
                "signed_elevation_difference_degrees": -9.735610317,
                "scope": "FOR Deformationing WITHIN SEVENTH, standing THROUGHBY the Sail Cloth upon RE-STEPPING",
                "prepared_cloth_width_and_height": [.96, .22],
                "matched_azimuth_reference": {
                    "prepared_direction_A": prepared, "Resolutioned_direction_A": resolved,
                    "prepared_direction_B": direction_b(prepared), "Resolutioned_direction_B": direction_b(resolved),
                    "azimuth_degrees_from_positive_Z_toward_positive_X": azimuth(prepared),
                    "right_hand_positive_pitch_axis_A": pitch_axis,
                    "right_hand_positive_pitch_axis_B": direction_b(pitch_axis),
                    "forward_rotation_degrees_about_axis": -pitch, "inverse_rotation_degrees_about_axis": pitch,
                    "angular_comparator_error": math.dist(transported, resolved)},
                "measured_loaded_mount": None,
                "per_TURN_accumulation": None},
            "reciprocal_course": {
                "workshop_A": approach, "workshop_B": list(map(point_b, approach)),
                "workshop_jumps": jumps, "workshop_axis_rotation_A": [first["axis"], first["angle"]],
                "footing_sources": [item["section"] for item in footings],
                "finite_footing_sections": footing_sections,
                "signed_approach_deltas_A": [sub(b, a) for a, b in zip(approach, approach[1:])],
                "signed_approach_deltas_B": [direction_b(sub(b, a)) for a, b in zip(approach, approach[1:])],
                "lily_pad_identity_and_bump_profile": None,
                "historic_five_ray_A": ray, "historic_five_ray_B": list(map(point_b, ray)),
                "historic_five_ray_direction_A": ray_axis, "historic_five_ray_direction_B": direction_b(ray_axis),
                "historic_eye_through_four_distance": eye_to_four,
                "historic_eye_toward_three_distance": eye_to_three,
                "historic_reciprocal_ray_A": ray[::-1], "historic_reciprocal_ray_B": list(map(point_b, ray[::-1])),
                "physical_wall_terminal_to_five_transform": None,
                "human_second_occasion": "SAME Pocketing, second PINNING FROM DOWN UNDER, discrete TURN",
                "clasped_fixture_second_occasion": "other Pocketing, indices 4 then 5, no material receipt",
                "native_same_pocketing_two_occasion_receipt": None},
            "needle": {"A": shaft, "B": list(map(point_b, shaft)), "extent": stock_extent,
                       "axis_A": [0, 1, 0], "axis_B": [0, 0, -1],
                       "seat_cushion_trial_A": cushion, "seat_pan_A": pan,
                       "closest_plan_delta_A": plan_delta, "plan_miss": clearance,
                       "common_Y": [1.20, 1.28], "loaded_center": None, "physical_axis": None,
                       "xt_checks": offsets},
            "mixing": {"centers_A": [lower, flap, upper],
                       "centers_B": [point_b(p) for p in [lower, flap, upper]],
                       "SIXTH_upper_extent": upper_extent, "SEVENTH_lower_extent": lower_extent,
                       "finite_valve": valve, "valve_face_A": route[16]["vertices"],
                       "stock_minus_lower": stock_extent - lower_extent,
                       "stock_minus_upper": stock_extent - upper_extent,
                       "lower_minimax_endpoint_error": (stock_extent - lower_extent) / 2,
                       "mounted_valve_to_collar": None},
            "cloth": {"archive_numbered_A": points, "archive_to_motor_indices": [0, 3, 1, 2],
                      "cyclic_archive_numbers": [1, 3, 4, 2], "cup_A": cup,
                      "proper_archival_A": [rail, up, rear],
                      "sacral_to_chord_axis": {"endpoints_A": [sacral, chord_center],
                                               "endpoints_B": list(map(point_b, [sacral, chord_center])),
                                               "directions_A": [chord_direction, mul(chord_direction, -1)],
                                               "directions_B": [direction_b(chord_direction), direction_b(mul(chord_direction, -1))],
                                               "span": chord_span,
                                               "signed_incidence_forward": chord_incidence,
                                               "signed_incidence_reverse": -chord_incidence,
                                               "inside_ordered_cloth": True, "mounted_axis": None},
                      "proper_archival_B_local": [mul(rail, -1), up, mul(rear, -1)],
                      "comparison_pivot_A": center, "turns_A": turns,
                      "turns_B": [list(map(point_b, turn)) for turn in turns],
                      "purchases_degrees_A": angles, "forward_degrees_about_positive_Y_A": relative,
                      "inverse_degrees_about_positive_Y_A": -relative,
                      "forward_degrees_about_positive_Z_B": -relative,
                      "forward_max_endpoint_error": forward, "inverse_max_endpoint_error": inverse,
                      "chart_inverse_max_endpoint_error": chart_inverse,
                      "edge_and_diagonal_lengths": [[math.dist(p[i], p[j])
                          for i, j in paired["ordered_edge_and_diagonal_pairs"]] for p in turns],
                      "cloth_normals_A": normals, "signed_valve_axis_to_cloth": offsets_to_cloth,
                      "loaded_deformation": None}}


def read_seat():
    source("Native Seat Equalization", EXECUTABLE,
           "lib/public_situation_machine_turn_zero/architecture/seat_equalization.ex")
    assert git("diff", "--name-only", EXECUTABLE, "HEAD", "--", "lib", "priv", "config", "mix.exs") == b""
    script = """
    alias PublicSituationMachineTurnZero.Architecture.SeatEqualization, as: Seat
    Application.load(:public_situation_machine_turn_zero)
    rest = %{}
    taken = Seat.command(rest, "take_seat")
    puffed = Seat.command(taken, "puff_seat")
    left = Seat.command(puffed, "leave_seat")
    phases = %{at_rest: rest, seat_taken: taken, seat_taken_then_puffed: puffed, seat_left: left}
    IO.puts(Jason.encode!(Map.new(phases, fn {name, cards} -> {name, Seat.read(cards)} end)))
    """
    env = {**os.environ, "ERL_FLAGS": os.environ.get("ERL_FLAGS", "+S 4:4")}
    result = subprocess.check_output(
        ["elixir", "-pa", "_build/test/lib/*/ebin", "-e", script], cwd=ROOT, env=env)
    phases = json.loads(result)
    assert [(p["taken"], p["puffed"], p["equalized"]) for p in
            (phases[key] for key in ("at_rest", "seat_taken", "seat_taken_then_puffed", "seat_left"))
            ] == [(False, False, False), (True, False, False), (True, True, True), (False, True, False)]
    for phase in phases.values():
        assert phase["physicalTransmission"] is None
        assert phase["airCourse"] == phases["at_rest"]["airCourse"]
    return {"executable": EXECUTABLE, "phases": phases}


def sections(report):
    art = ['''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1200 2025" aria-labelledby="title description">
<title id="title">Workshop Needle–Collar signed sectional plates</title>
<desc id="description">Four panels distinguish measured stock and Cushion, appointed directed Standing, finite Valve witnesses, and paired Collar and Cloth purchases. A fifth section shows the historical approach and appointed reciprocal succession. A sixth section shows the appointed SEVENTH elevation. A conjoint closing plate relates all six through the Constitutioning Human–Machine Piece.</desc>
<style>
  text {font: 15px system-ui, sans-serif; fill: #c7d4df}
  .title {font-size: 29px; font-weight: 650; fill: #f4fafc}
  .heading {font-size: 19px; font-weight: 650; fill: #f4fafc}
  .label {font-size: 14px}
  .key {font-size: 12px; letter-spacing: 1px; fill: #c3b0ff}
  .amber {fill: #ffd18e}
  .mint {fill: #9aefd4}
  .blue {fill: #a8c6ff}
</style>
<defs><marker id="arrow" markerWidth="8" markerHeight="8" refX="7" refY="4" orient="auto" viewBox="0 0 8 8"><path d="M 0 0 L 8 4 L 0 8 z" fill="#a8c6ff"/></marker></defs>
<rect width="1200" height="2025" fill="#121a23"/>''']

    def text(x, y, phrase, style="label"):
        art.append(f'<text x="{x}" y="{y}" class="{style}">{escape(phrase)}</text>')

    def line(p, q, color="#a8c6ff", width=2, dash="", arrow=False):
        x, y = p
        u, v = q
        marker = ' marker-end="url(#arrow)"' if arrow else ''
        art.append(f'<path d="M{x:.3f},{y:.3f} L{u:.3f},{v:.3f}" stroke="{color}" '
                   f'stroke-width="{width}" stroke-dasharray="{dash}" fill="none"{marker}/>')

    def rect(x, y, width, height, fill, stroke="#3c5064", radius=6):
        art.append(f'<rect x="{x:.3f}" y="{y:.3f}" width="{width:.3f}" height="{height:.3f}" '
                   f'fill="{fill}" stroke="{stroke}" rx="{radius}"/>')

    def dot_at(p, color="#a8c6ff", r=4):
        x, y = p
        art.append(f'<circle cx="{x:.3f}" cy="{y:.3f}" r="{r}" fill="{color}"/>')

    def box(x, y, title, detail):
        rect(x, y, 552, 358, "#1a2531", radius=14)
        text(x+20, y+33, title, "heading")
        text(x+20, y+58, detail, "key")

    blue, amber, mint, gray = "#a8c6ff", "#ffd18e", "#9aefd4", "#76899e"
    text(40, 47, "Workshop Needle–Collar", "title")
    text(40, 76, "Signed sections • A native machine frame • B(x, y, z) = (x+3, z+5.02, .4−y)")
    box(40, 105, "1  AT REST", "A PLAN  /  +X RIGHT, +Z UP  /  MEASURED")
    box(608, 105, "2  Taking Seat → qualified RE-STEP", "DIRECTED EXTENT  /  SYMBOLIC C  /  NO WORLD PLACEMENT")
    box(40, 479, "3  Mixing and Valve", "A ELEVATION  /  +Y UP  /  SIGNED INCIDENCE")
    box(608, 479, "4  Collar and Sail Cloth", "A ELEVATION + XZ RAIL  /  TWO PREPARED PURCHASES")

    def plan(p):
        return (107 + 110*(p[0]-2.1), 200 - 100*(p[2]+1.4))

    n = report["needle"]
    a = plan(n["seat_cushion_trial_A"][0])
    b = plan(n["seat_cushion_trial_A"][1])
    rect(a[0], b[1], b[0]-a[0], a[1]-b[1], "#294640", mint, 2)
    stock = plan(n["A"][0])
    corner = plan(add(n["A"][0], n["closest_plan_delta_A"]))
    line(stock, corner, gray, 2, "5 4")
    dot_at(stock, amber, 6)
    dot_at(corner, mint, 4)
    text(143, 199, "Registered .35 shaft", "amber")
    text(164, 273, "1.310420")
    text(263, 367, "Prepared Cushion footprint", "mint")
    line((434, 345), (472, 345), arrow=True)
    line((434, 345), (434, 307), arrow=True)
    text(478, 350, "+X")
    text(441, 315, "+Z")
    text(60, 424, "Common Y interval .08 extents. Finite shapes remain apart.")
    text(60, 446, "Pan also measured below the prepared Cushion, at Y=1.04–1.10.")

    for x, heading, direction in [(735, "Seat taken", 0), (974, "Elected RE-STEP", -1)]:
        text(x-68, 200, heading, "mint" if direction else "label")
        line((x, 221), (x, 373), blue, 3, "7 5")
        dot_at((x, 221))
        dot_at((x, 373))
        dot_at((x, 297), amber, 6)
        text(x+12, 302, "C • Cushion", "amber")
        text(x-58, 263, "HALF")
        text(x-58, 342, "HALF")
        if direction:
            line((x+135, 367), (x+135, 228), arrow=True)
            text(x+88, 212, "+u")
            text(x+74, 350, "ONE")
    text(631, 424, "C±.5u survives either election. Reverse swaps directed ends.")
    text(631, 446, "DOWN engagement appointed. Occupied travel and C unmeasured.")

    my = lambda y: 771 - 265*(y - .9)
    lower, flap, upper = report["mixing"]["centers_A"]
    for val in [lower, flap, upper]:
        y = my(val[1])
        line((225, y), (323 if val == flap else 289, y), gray if val != flap else mint, 1.5)
        dot_at((274, y), mint)
    line((274, my(lower[1])), (274, my(flap[1])+6), arrow=True)
    line((274, my(upper[1])), (274, my(flap[1])-6), arrow=True)
    line((115, my(n["A"][0][1])), (115, my(n["A"][1][1])), amber, 4)
    text(60, 580, ".35 stock", "amber")
    text(295, my(upper[1])+5, "UPSTANDING  1.47")
    text(332, my(flap[1])+5, "VALVE  1.19", "mint")
    text(296, my(lower[1])+5, "ONWARD  .92")
    text(184, 650, ".28 | −1")
    text(184, 742, ".27 | +1")
    text(60, 805, "Stock/flap plane t = −.01 (+Y), +.36 (−Y from upper end).")
    text(60, 826, "X/Z omitted here. Both stock intersections miss the finite face.")

    def purchase(p):
        x, y, z = p
        return (881 + 290*(x-2.4), 666 - 255*(y-1.275) - 30*(z+1.3))

    cloth = report["cloth"]
    for turn, color, dash in [(cloth["turns_A"][0], blue, "5 3"), (cloth["turns_A"][1], mint, "")]:
        drawn = [purchase(p) for p in turn]
        for p, q in zip(drawn, drawn[1:] + drawn[:1]):
            line(p, q, color, 2, dash)
            dot_at(p, color)
    for index, (p, d) in enumerate(zip(cloth["turns_A"][1], [(-25, 18), (8, 15), (9,-8), (-24,-8)])):
        x, y = purchase(p)
        text(x+d[0], y+d[1], f"/{cloth['cyclic_archive_numbers'][index]}", "mint")
    text(632, 715, "TURN 1  +50.710593°", "blue")
    text(632, 735, "TURN 2  +49.460593°", "mint")
    text(632, 759, "Forward −1.25° about A +Y / B −Z • inverse +1.25°")
    text(632, 782, "Edges .96 and .22 • diagonals .984886 • all four purchases.")
    text(632, 805, "Elevation uses an oblique Z component to expose the signed rail.")
    text(632, 826, "Purchased pose and inverse measured. Loaded Cloth response open.")
    rect(40, 853, 1120, 258, "#1a2531", radius=14)
    text(60, 884, "5  Approach, PINNING and reciprocal Return", "heading")
    text(60, 908, "A YZ SECTION  /  HISTORICAL APPROACH AND APPOINTED MATERIAL OCCASIONS", "key")
    course = report["reciprocal_course"]
    def approach_section(p):
        return (100 + 305*(p[2]+2.09), 1070 - 126*(p[1]-1.1))

    drawn = list(map(approach_section, course["workshop_A"]))
    for p, q in zip(drawn, drawn[1:]):
        line(p, q, blue, 2, arrow=True)
        dot_at(p)
    dot_at(drawn[-1], mint)
    text(60, 1093, "AT REST")
    text(230, 1021, ".999114 → /12")
    text(258, 977, ".616885 → /24")
    text(411, 940, "Framing 2", "mint")
    text(411, 963, "+Y up / +Z right")
    text(600, 942, "FIRST • open Pocketing, Head UP, INTERIM TAIL prospective", "blue")
    text(600, 969, "SECOND • SAME Pocketing, Tail confirmed FROM DOWN UNDER", "mint")
    text(600, 996, "Discrete TURN retained • prior Regarding pose restored")
    text(600, 1026, "FIVE ray reads THROUGH FOUR TOWARD THREE.")
    text(600, 1053, "Terminal Wall Camera appointed. Physical transform open.", "amber")
    text(600, 1081, "Footing candidates plotted. Actual lily-pad identity open.")
    rect(40, 1127, 1120, 260, "#1a2531", radius=14)
    text(60, 1158, "6  SEVENTH · Collar through Sail Cloth", "heading")
    text(60, 1183, "SIGNED ELEVATION  /  COMMON AZIMUTH COMPARATOR  /  HUMAN APPOINTMENTING", "key")
    x, y = 100, 1350
    line((x, y), (364, y), gray, 1)
    for deg, name, color, dash, offset in [
            (45, "45° prepared PRETEND", blue, "6 4", -9),
            (35.264389683, "35.264389683° Resolutioned", mint, "", 16)]:
        a = math.radians(deg)
        end = (x+177*math.cos(a), y-177*math.sin(a))
        line((x, y), end, color, 3, dash)
        dot_at(end, color)
        text(end[0]+15, end[1]+offset, name, "blue" if dash else "mint")
    text(292, 1370, "Horizontal run")
    text(585, 1229, "−9.735610317° signed elevation difference", "mint")
    text(585, 1257, "45° local azimuth gives a signed comparator and inverse.")
    text(585, 1286, "Collar takes on Deformationing THROUGHBY the Cloth.")
    text(585, 1314, "Four material purchases • prepared .96 × .22 stock.")
    text(585, 1345, "Loaded axis, deformation and occupied passage remain open.", "amber")
    art.append('<g id="conjoint">')
    rect(40, 1402, 1120, 547, "#1a2531", radius=14)
    text(60, 1437, "Conjoint closing plate", "heading")
    text(60, 1462, "THIS ONE CONSTITUTIONING HUMAN–MACHINE PIECE  /  COMMON MATERIAL ATTACHMENT", "key")

    # The diagram exposes constitutional dependencies without implying distances between them.
    rect(400, 1489, 400, 53, "#293647", blue)
    text(428, 1512, "CONSTITUTIONING HUMAN • seated FROM HERE", "blue")
    text(428, 1533, "Originating Standing and elected material course")
    line((530, 1542), (311, 1582), arrow=True)
    line((670, 1542), (867, 1582), arrow=True)
    rect(70, 1585, 450, 65, "#202e3e", blue)
    text(89, 1611, "Pivot the Ray for Regarding")
    text(89, 1635, "Human RE-STEPs FROM THERE.", "blue")
    rect(680, 1585, 450, 65, "#202e3e", blue)
    text(699, 1611, "Continue Fashioning and Stringing-Menting")
    text(699, 1635, "FROM YT TOWARD YT TOWARD HERE, FROM THERE.", "blue")
    line((320, 1650), (510, 1685), arrow=True)
    line((880, 1650), (690, 1685), arrow=True)
    rect(315, 1688, 570, 80, "#293647", blue)
    text(334, 1712, "Upon distinct Human election and qualification", "blue")
    text(334, 1734, "First opens Pocketing and stands Head UP • second confirms Tail")
    text(334, 1756, "SAME Pocketing • FROM DOWN UNDER • discrete TURN • pose Return")

    for x, title, recovered, missing in [
            (60, "Seat and Needle  /  1–2", ".35 stock, Pan, posterior and Cushion", "Loaded C, signed axis and both XTs"),
            (430, "Mixing, Collar, Cloth · 3, 4, 6", "Finite Valve and four .96 × .22 purchases", "Loaded Collar axis and receiving frame"),
            (800, "Approach and Wall · 5", "Finite /12, /24; FIVE → FOUR → THREE", "Actual pad support, bump and Wall pose")]:
        rect(x, 1795, 340, 99, "#1a2531", gray)
        text(x+13, 1819, title, "heading")
        text(x+13, 1848, recovered, "mint")
        text(x+13, 1874, missing, "amber")
        line((600, 1769), (x+170, 1791), gray, 1.3)
    text(60, 1924, "Appointed sequence in blue • recovered finite witnesses in green • operative Qualificationing in amber.")
    art.append("</g>")
    text(40, 1989, "Read with evidence.json for signed A/B points, exact sources and finite-contact refusals.")
    art.append("</svg>")
    return "\n".join(art) + "\n"


def formatted(data):
    return json.dumps(data, indent=2, sort_keys=True, ensure_ascii=False) + "\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--native", action="store_true", help="rerun Seat Equalization from compiled test BEAMs")
    parser.add_argument("--ordinary", type=Path, help="include isolated ordinary witness JSON")
    parser.add_argument("--check", action="store_true", help="compare without writing")
    args = parser.parse_args()
    native_file = HERE / "native.json"
    native = json.loads(native_file.read_text()) if native_file.exists() else {}
    if args.native:
        native.update(read_seat())
    else:
        source("Native Seat Equalization", EXECUTABLE,
               "lib/public_situation_machine_turn_zero/architecture/seat_equalization.ex")
    if args.ordinary:
        ordinary = json.loads(args.ordinary.read_text())
        assert ordinary["build"] == EXECUTABLE and len(ordinary["cases"]) == 3
        assert all(case["exactABAReturn"] and case["held"] for case in ordinary["cases"])
        native["ordinary_isolated"] = ordinary
    report = recover(native)
    outputs = {native_file: formatted(native), HERE / "evidence.json": formatted(report),
               HERE / "sections.svg": sections(report)}
    for path, value in outputs.items():
        if args.check:
            assert path.read_text() == value, f"Replay differs at {path.name}"
        else:
            path.write_text(value)
    print("Signed Seat, Needle, XT, Valve and four-purchase Cloth checks passed.")


if __name__ == "__main__":
    main()
