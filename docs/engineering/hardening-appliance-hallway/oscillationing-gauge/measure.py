"""Recompute the paired signed Inspectioning from a native BEAM extract."""
import json
import math
import subprocess
import sys

ACCEPTED = "98d4c1040a9bc1f0f9d188003b0faec6ee75e169"
EPS = 1e-9


def add(a, b):
    return [x + y for x, y in zip(a, b)]


def sub(a, b):
    return [x - y for x, y in zip(a, b)]


def mul(a, s):
    return [s * x for x in a]


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def cross(a, b):
    return [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]]


def unit(a):
    return mul(a, 1 / math.hypot(*a))


def midpoint(a, b):
    return mul(add(a, b), .5)


def to_b(a):
    return add(vector_b(a), [3, 5.02, .4])


def vector_b(a):
    x, y, z = a
    return [x, z, -y]


def from_b(b):
    x, y, z = sub(b, [3, 5.02, .4])
    return [x, -z, y]


def pair(point):
    return {"A": point, "B": to_b(point)}


def axes(a):
    return {"A": a, "B": [vector_b(axis) for axis in a]}


def frame(corners):
    a, b, c, d = corners
    du, dv = sub(b, a), sub(d, a)
    assert abs(dot(du, dv)) < EPS and math.dist(c, add(b, dv)) < EPS
    basis = [unit(du), unit(dv), unit(cross(du, dv))]
    return {"dimensions": [math.hypot(*du), math.hypot(*dv)],
            "center": pair(midpoint(a, c)), "basis": axes(basis),
            "corners": {"A": corners, "B": list(map(to_b, corners))}}


def chart(rectangle, point):
    origin = rectangle["corners"]["A"][0]
    u, v, n = rectangle["basis"]["A"]
    width, height = rectangle["dimensions"]
    delta = sub(point, origin)
    return [dot(delta, u) / width, dot(delta, v) / height, dot(delta, n)]


def inside_uv(address):
    return all(EPS < x < 1 - EPS for x in address[:2])


def hit(rectangle, origin, toward):
    n = rectangle["basis"]["A"][2]
    delta = sub(toward, origin)
    signed = dot(n, delta)
    if abs(signed) <= EPS:
        return {"disposition": "parallel or coplanar", "signed": signed}
    t = dot(sub(rectangle["center"]["A"], origin), n) / signed
    point = add(origin, mul(delta, t))
    address = chart(rectangle, point)
    return {"t": t, "uv": address[:2], "interior": inside_uv(address), "point": pair(point),
            "signed": signed, "forward": t > EPS}


def address_point(rectangle, uv):
    a = rectangle["corners"]["A"][0]
    u, v, _ = rectangle["basis"]["A"]
    w, h = rectangle["dimensions"]
    return add(add(a, mul(u, w * uv[0])), mul(v, h * uv[1]))


def directed(from_point, toward, up, out, across):
    delta = sub(toward, from_point)
    horizontal = sub(delta, mul(up, dot(delta, up)))
    determinant = dot(across, cross(up, out))
    coefficients = [dot(delta, cross(up, out)) / determinant,
                    dot(across, cross(delta, out)) / determinant,
                    dot(across, cross(up, delta)) / determinant]
    rebuilt = add(add(mul(across, coefficients[0]), mul(up, coefficients[1])), mul(out, coefficients[2]))
    assert math.dist(delta, rebuilt) < EPS
    return {"from": pair(from_point), "toward": pair(toward), "A_delta": delta,
            "B_delta": vector_b(delta), "vertical_rise": dot(delta, up), "out_axis_projection": dot(delta, out),
            "ordered_Across_UP_OUT_coefficients": coefficients,
            "horizontal_extent": math.hypot(*horizontal), "extent": math.hypot(*delta),
            "unit": axes([unit(delta)])}


def reading(source, target, gauge_axis, held_eye):
    """Re-express fixed native points in a centered, source-bound optical read."""
    u, v, n = source["basis"]["A"]
    center = source["center"]["A"]
    toward_center = unit(sub(center, held_eye))
    facing = -1 if dot(n, toward_center) < 0 else 1
    flat_basis = [mul(u, facing), v, mul(n, facing)]
    delta = sub(target, center)
    # The orthographic read and native ray each carry their own depth and office.
    flat = [dot(delta, axis) for axis in flat_basis]
    back = add(center, [sum(a[i] * f for a, f in zip(flat_basis, flat)) for i in range(3)])
    point_off = add(target, mul(flat_basis[2], .5))
    contact_control = [dot(sub(point_off, center), axis) for axis in flat_basis]
    assert math.dist(back, target) < EPS and math.dist(contact_control[:2], flat[:2]) < EPS
    return {"source_center": pair(center), "held_eye": pair(held_eye), "bearing_to_face": axes([toward_center]),
            "flat_basis": axes(flat_basis), "flat_table_uv_depth": flat,
            "native_table_return_residual": math.dist(back, target),
            "same_optical_uv_control": [flat[:2], contact_control[:2]], "control_delta_in_depth": contact_control[2] - flat[2],
            "center_ray": hit(source, held_eye, center), "table_ray": hit(source, held_eye, target),
            "table_gauge": gauge_axis, "material_motion": 0, "native_turn_delta": 0}


def seated_swing(source, walls, eye):
    """Sweep a camera bearing around held UP, preserving the whole native scene."""
    aim = unit(sub(source["center"]["A"], eye))
    theta = math.atan2(aim[0], aim[2])
    corner_angles = [math.atan2(p[0] - eye[0], p[2] - eye[2]) for p in source["corners"]["A"]]
    half_window = min(theta - min(corner_angles), max(corner_angles) - theta)
    entry = {"eye": pair(eye), "source_center": source["center"], "native_bearing": axes([aim])}
    world = [p for face in walls.values() for p in face["corners"]["A"]]
    across = math.hypot(aim[0], aim[2])
    rows = []
    for fraction in (-1.05, -.5, 0, .5, 1.05):
        angle = theta + half_window * fraction
        look = [across * math.sin(angle), aim[1], across * math.cos(angle)]
        right = unit(cross([0, 1, 0], look))
        v_axes = [right, cross(look, right), look]
        projections = [[dot(sub(p, eye), axis) for axis in v_axes] for p in world]
        recovered = [add(eye, [sum(axis[i] * coordinate for axis, coordinate in zip(v_axes, q))
                               for i in range(3)]) for q in projections]
        inverse = max(math.dist(p, q) for p, q in zip(world, recovered))
        in_face = hit(source, eye, add(eye, look))
        assert inverse < EPS
        rows.append({"degrees_from_entry": math.degrees(angle - theta), "bearing": axes([look]),
                     "eye": pair(eye), "face_hit": in_face, "maximum_scene_inverse_error": inverse})
    assert all(row["face_hit"]["interior"] for row in rows[1:4])
    assert any(not row["face_hit"]["interior"] for row in (rows[0], rows[-1]))
    restored = json.loads(json.dumps(entry))
    assert restored == entry
    return {"entry": entry, "readings": rows, "return": restored, "exact_entry": restored == entry}


def ring_separation(vertical_segment, center, radius):
    a, b = vertical_segment
    assert abs(a[0] - b[0]) < EPS and abs(a[2] - b[2]) < EPS
    horizontal = [a[0] - center[0], 0, a[2] - center[2]]
    r = math.hypot(*horizontal)
    at_y = min(max(center[1], min(a[1], b[1])), max(a[1], b[1]))
    segment_point = [a[0], at_y, a[2]]
    ring_point = add(center, mul(horizontal, radius / r))
    return {"gap": math.dist(segment_point, ring_point), "radial_minus_radius": r - radius,
            "plane_gap": at_y - center[1], "nearest_on_centerline": pair(segment_point),
            "nearest_on_circle": pair(ring_point)}


def main(n):
    shell = n["shell"]
    perch, line, land, needle = (shell[k] for k in ("perch", "line", "land", "wedging_needle"))
    eye = perch["groundward"]["eye"]
    needle = needle["needle"]
    finished = n["things"]["table"]["registration"]["finished_table"]
    structural = n["things"]["table"]["registration"]["structural_table"]
    rail_foot, rail_table, rail_roof = [line["rail"][i]["point"] for i in (0, 3, 6)]
    up = n["axes"]["up"]
    out = n["axes"]["out"]
    across = n["axes"]["across"]
    table_read = directed(eye, finished, up, out, across)
    center_packet = {key: pair(value) for key, value in {
        "Eye": eye, "NINTH": perch["origin"], "structural_table": structural, "finished_table": finished,
        "Rail_foot": rail_foot, "Rail_at_structural_Table_level": rail_table, "Rail_at_SIX_roof": rail_roof,
        "SIX_axis_foot": land["base"], "SIX_axis_roof": land["top"],
        "WEDGING_SEAM_center": n["reliable"]["guide"]["origin"], "COB": line["original"],
        "Table_Camera": n["things"]["table"]["registration"]["invariant_camera"],
        "Projectioning_Cross": n["things"]["projectioning-cross"]["origin"]}.items()}

    def committed_json(path):
        return json.loads(subprocess.check_output(["git", "show", f"{ACCEPTED}:{path}"], text=True))

    refs = committed_json("docs/architecture/constitutional-invariants/ninth-geometry-witness.json")["gauge"]
    marks = {}
    for d in refs["references"]:
        p = d["overlay"][12]
        assert abs(math.dist(p, finished) - d["radius"]) < EPS
        marks[str(d["bearing"])] = {"r": d["radius"], "variance": d["variance"], "mark_12": pair(p),
                                    "from_Eye": directed(eye, p, up, out, across)}

    support_marks = []
    for point in n["table_support_marks"]:
        foot = sub(point, structural)
        projection = [point[0], finished[1], point[2]]
        address = math.degrees(math.atan2(-foot[2], foot[0])) % 360
        assert abs(math.dist(projection, finished) - marks["6"]["r"]) < EPS
        support_marks.append({"point": pair(point), "angle_in_Table_chart": address, "normal_gap_to_finished_arc": point[1] - finished[1],
                              "projection_to_finished_circle": pair(projection)})
    assert math.dist(support_marks[-1]["projection_to_finished_circle"]["A"], marks["6"]["mark_12"]["A"]) < EPS

    radii = [(key, finished, data["r"]) for key, data in marks.items()]
    radii.extend([("SIX_base", land["base"], land["diameter"] / 2),
                  ("SIX_roof", land["top"], land["diameter"] / 2),
                  ("Table_bore", finished, math.dist(finished, n["things"]["table"]["shapes"][1]["points"][0]))])
    needle_gaps = {segment: {key: ring_separation(needle[segment], center, radius) for key, center, radius in radii}
                   for segment in ["shaft", "route", "blocked"]}
    assert all(r["gap"] > 0 for group in needle_gaps.values() for r in group.values())
    cob = {}
    for key, center, radius in radii:
        d = ring_separation([line["original"]] * 2, center, radius)
        cob[key] = {"center_to_curve": d["gap"], "sphere_to_curve": d["gap"] - line["radius"]}
    rail_roof_gap = ring_separation([rail_roof] * 2, land["top"], land["diameter"] / 2)
    assert abs(rail_roof_gap["plane_gap"]) < EPS and rail_roof_gap["gap"] > EPS

    front, back = map(frame, perch["aperture"])
    eighth = frame(perch["eighth"])
    readable = frame(perch["readable"]["corners"])
    assert math.dist(front["dimensions"], [1.70, .74]) < EPS
    opening_square_w = min(front["dimensions"])
    c = front["center"]["A"]
    half = opening_square_w / 2
    mount_u, mount_v, _ = readable["basis"]["A"]
    opening_u, opening_v, _ = front["basis"]["A"]
    corners = [add(add(c, mul(opening_u, a * half)), mul(opening_v, b * half))
               for a, b in [(-1,-1), (1,-1), (1,1), (-1,1)]]
    opening_square = frame(corners)
    known_target = perch["eighth_reference"]
    known_ray = [hit(s, eye, known_target) for s in [front, back, eighth]]
    assert all(h["forward"] and h["interior"] for h in known_ray)
    native_slices = {f["id"]: frame(f["principal"]) for f in n["historic_openings"]}

    reverse_origin = add(known_target, unit(sub(known_target, eye)))
    reverse = [hit(s, reverse_origin, eye) for s in [eighth, back, front]]
    assert all(h["forward"] and h["interior"] for h in reverse)

    corners_read = []
    for name, a, b in [("lower-left", -1,-1), ("lower-right", 1,-1),
                       ("upper-right", 1,1), ("upper-left", -1,1)]:
        # Labels are local to the mounted reader: +u is -World X.
        flat_out = unit(add(mul(mount_u, a), mul(mount_v, b)))
        front_half = add(c, mul(flat_out, half / math.sqrt(2)))
        surface_hits = [hit(s, eye, front_half) for s in [front, back, eighth]]
        gallery_hits = {k: hit(f, eye, front_half) for k, f in native_slices.items()}
        admitted = all(h["forward"] and h["interior"] for h in surface_hits)
        end = surface_hits[-1]["point"]["A"]
        back_origin = add(end, unit(sub(end, eye)))
        variation_reverse = [hit(s, back_origin, eye) for s in [eighth, back, front]]
        for outbound, inbound in zip(surface_hits, reversed(variation_reverse)):
            assert math.dist(outbound["point"]["A"], inbound["point"]["A"]) < EPS
        match = [k for k, h in gallery_hits.items() if h.get("forward") and h.get("interior")]
        assert not match
        corners_read.append({"corner": name, "flat_compass_degrees": math.degrees(math.atan2(b, a)) % 360,
                             "flat_out": axes([flat_out]), "flat_in": axes([mul(flat_out, -1)]),
                             "trial_front_half": pair(front_half), "eye_ray": axes([unit(sub(front_half, eye))]),
                             "front_back_eighth": surface_hits, "eighth_back_front": variation_reverse, "optical_quadrant": admitted,
                             "gallery_principal_hits": gallery_hits, "assigned_native_slice": None})

    boundary = [hit(front, eye, p) for p in front["corners"]["A"]]
    assert all(h["forward"] and not h["interior"] for h in boundary)
    gauge_point = n["reliable"]["guide"]["origin"]
    reliable = {key: frame(n["reliable"][key]["corners"]) for key in ["here", "monitor", "staging"]}
    w = n["things"]["projectioning-crossing"]
    reliable["historical_crossing"] = frame(w["registration"]["corners"])
    for k, r in reliable.items():
        uv = chart(r, gauge_point)
        r["guide_normal_depth"] = uv[2]
        r["guide_on_finite_boundary"] = abs(uv[2]) < EPS and all(-EPS <= x <= 1 + EPS for x in uv[:2]) and not inside_uv(uv)
        r["guide_interior"] = abs(uv[2]) < EPS and inside_uv(uv)
        r["table"] = chart(r, finished)
    assert all(reliable[k]["guide_on_finite_boundary"] for k in ["here", "monitor", "staging"])
    assert reliable["historical_crossing"]["guide_interior"]

    room_source = n["things"]["ROOMING/01"]
    room = frame(room_source["shapes"][0]["points"])
    upstanding = frame(n["prepared_upstanding"]["preparedThere"]["corners"])

    low, high = land["bounds"]
    # Boundaries of the cubical SIX source, kept distinct from its native circular rings.
    walls = {}
    for name, start, end in [
        ("+X", [high[0], low[1], high[2]], [high[0], low[1], low[2]]),
        ("-X", [low[0], low[1], low[2]], [low[0], low[1], high[2]]),
        ("+Z", [low[0], low[1], high[2]], [high[0], low[1], high[2]]),
        ("-Z", [high[0], low[1], low[2]], [low[0], low[1], low[2]])]:
        lift = [0, high[1] - low[1], 0]
        r = frame([start, end, add(end, lift), add(start, lift)])
        r["native_center_ray"] = hit(r, eye, r["center"]["A"])
        r["table"] = chart(r, finished)
        walls[name] = r
    assert all(r["dimensions"] == [6.0, 6.0] for r in walls.values())
    assert all(abs(r["table"][2]) > EPS for r in walls.values())

    origin_uv = n["ninth_footprint"]["initial"]
    extent_uv = n["ninth_footprint"]["extent"]
    footprint = [address_point(readable, add(origin_uv, mul_corner)) for mul_corner in
                 [[0,0], [extent_uv[0],0], extent_uv, [0,extent_uv[1]]]]
    in_plane = frame(footprint)

    inverse = max(math.dist(from_b(to_b(p)), p) for r in [front, back, eighth, room, upstanding, *walls.values()]
                  for p in r["corners"]["A"])
    assert inverse < EPS
    return {
        "executable": ACCEPTED, "geometry_revision": shell["revision"], "centers": center_packet,
        "native_directions": axes([up, out, n["axes"]["across"]]), "Eye_to_finished_Table": table_read,
        "Eye_to_structural_Table": directed(eye, structural, up, out, across),
        "finished_Table_to_EIGHT_half": n["half"], "Table_reference_arcs": marks,
        "Table_support_marks": support_marks,
        "Gauge_return_antecedent": n["gauge"], "Needle": needle, "Needle_to_rims": needle_gaps, "COB_to_rims": cob,
        "Rail_to_SIX_roof_ring": rail_roof_gap, "radius_COB": line["radius"],
        "SIX_envelope_square_faces": walls, "actual_opening_sections": [front, back, eighth],
        "NINTH_readable_plate": {**readable, "thickness": perch["readable"]["thickness"]},
        "NINTH_opening_inscribed_trial": opening_square,
        "NINTH_waistband_inscription_footprint_trial": in_plane, "NINTH_disjoint_plate_opening": readable["corners"]["A"][0][0] < perch["aperture"][0][0][0],
        "known_eye_opening_ray": known_ray, "known_reverse": reverse,
        "exact_boundary_refusals": boundary, "corners": corners_read, "native_gallery_squares": native_slices,
        "reliable_S_E_A_M_squares": reliable,
        "fixed_eye_read": reading(room, finished, table_read, eye), "ROOMING_01_finite_face": room,
        "seated_swing": seated_swing(room, walls, eye),
        "UPSTANDING": {"prepared_only": upstanding, "seated_Eye_to_Table": hit(upstanding, eye, finished),
                      "seam_source": n["reliable"]["seam"], "mounted": None},
        "SEVENTH_original": n["seventh"], "same_opening_SEVENTH_binding": None, "inverse_max": inverse,
        "inherited_NINTH_pitch_reference": n["join"]
    }


if __name__ == "__main__":
    print(json.dumps(main(json.load(sys.stdin)), indent=2, sort_keys=True))
