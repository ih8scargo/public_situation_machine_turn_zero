#!/usr/bin/env python3
"""Reconstruct the signed, detached CR-293 centered ONE and .04 S-E-A-M."""

import argparse
import json
import math
from pathlib import Path

PATH = Path(__file__).resolve()
ATLAS = PATH.parents[2]
EPS = 1e-9


def load(path):
    return json.loads(path.read_text())


def sub(a, b):
    return tuple(x - y for x, y in zip(a, b))


def add(a, b, scale=1.):
    return tuple(x + scale * y for x, y in zip(a, b))


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def cross(a, b):
    x, y, z = a
    i, j, k = b
    return (y * k - z * j, z * i - x * k, x * j - y * i)


def unit(v):
    return tuple(x / math.hypot(*v) for x in v)


def vector_b(v):
    x, y, z = v
    return (x, z, -y)


def point_b(p):
    return add(vector_b(p), (3, 5.02, .40))


def back_b(p):
    x, y, z = p
    return (x - 3, .40 - z, y - 5.02)


def coords(point, origin, basis):
    return tuple(dot(sub(point, origin), axis) for axis in basis)


def resolve(local, origin, basis):
    for component, axis in zip(local, basis):
        origin = add(origin, axis, component)
    return origin


def box_candidates(points, stock):
    """Conservative witness for the whole oriented member, not only its axis."""
    lower, upper = zip(*[(min(axis), max(axis)) for axis in zip(*points)])
    return [key for key, part in stock.items()
            if all(a <= d and c <= b for a, b, c, d in zip(lower, upper, *part["bounds"]))]


def measure_arrival(path, center, basis):
    local = [coords(point, center, basis) for point in path]
    intervals = [(min(a[2], b[2]), max(a[2], b[2]))
                 for a, b in zip(local, local[1:])
                 if max(map(abs, a[:2] + b[:2])) < EPS]
    assert len(intervals) == 1, "The filed terminal segment is the only collinear segment"
    lo, hi = intervals[0]
    return {"developed": sum(math.dist(a, b) for a, b in zip(path, path[1:])),
            "chord": math.dist(path[0], path[-1]), "in_center_frame": local,
            "straight_shared_interval": [lo, hi],
            "overlap_with_HERE": max(0., min(0., hi) - max(-.5, lo)),
            "overlap_with_OVER_ACROSS": max(0., min(.5, hi) - max(0., lo)),
            "first_path_point_from_axis": math.hypot(*local[0][:2])}


def centered(path, transverse, stock):
    center = tuple(path[-1])
    d = unit(sub(center, path[-2]))
    assert abs(dot(d, transverse)) < EPS
    basis = (tuple(transverse), cross(d, transverse), d)
    assert dot(cross(*basis[:2]), d) > 1 - EPS
    line = [add(center, d, t) for t in (-.5, 0, .5)]
    prior = [center, add(center, d, 1)]
    assert abs(math.dist(line[0], line[2]) - 1) < EPS
    assert math.dist(add(line[0], sub(line[2], line[0]), .5), center) < EPS
    assert all(abs(math.dist(point, center) - .5) < EPS for point in (line[0], line[2]))
    for address, point in zip((-.5, 0, .5), line):
        assert math.dist(resolve((0, 0, address), center, basis), point) < EPS
        assert math.dist(back_b(point_b(point)), point) < EPS

    half_width = .02
    face_names = ("HERE cap", "OVER ACROSS cap", "−v lateral", "+u lateral", "+v lateral", "−u lateral")
    index_orders = ((0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5),
                    (2, 3, 7, 6), (3, 0, 4, 7))
    corners = [(u, v, w) for w in (-half_width, half_width)
               for u, v in ((-.02, -.02), (.02, -.02), (.02, .02), (-.02, .02))]
    vertices = [resolve(corner, center, basis) for corner in corners]
    faces = []
    for name, order in zip(face_names, index_orders):
        quad = [vertices[index] for index in order]
        n = unit(cross(sub(quad[1], quad[0]), sub(quad[2], quad[0])))
        assert abs(math.dist(quad[0], quad[1]) - .04) < EPS
        signed_quad = list(map(point_b, quad))
        signed_normal = unit(cross(sub(signed_quad[1], signed_quad[0]), sub(signed_quad[2], signed_quad[0])))
        assert math.dist(signed_normal, vector_b(n)) < EPS
        faces.append({"face": name, "ordered_vertices_A": quad, "ordered_vertices_B": signed_quad,
                      "outward_A": n, "outward_B": signed_normal, "incidence_outward": dot(d, n)})
    assert abs(faces[0]["incidence_outward"] + 1) < EPS
    assert abs(faces[1]["incidence_outward"] - 1) < EPS
    arrival = measure_arrival(path, center, basis)
    assert arrival["overlap_with_HERE"] > .02 and arrival["overlap_with_OVER_ACROSS"] < EPS
    assert abs(arrival["developed"] - .5) < EPS

    snapshot = {"points_A": line, "points_B": list(map(point_b, line)), "directed_basis_A": basis,
                "directed_basis_B": list(map(vector_b, basis)),
                "marks_in_order": ["HALF FOR HERE", "Purchasing Point THROUGH CENTER", "HALF FOR OVER ACROSS"],
                "authored_material_markings": None}
    sending = {"office": "UP FOR PRETENDING FROM THERE", "line": snapshot}
    changed_office = {**sending, "office": "FROM DOWN UNDER"}
    recovered = {**changed_office, "office": sending["office"]}
    assert recovered == sending and sending["line"] == changed_office["line"]
    reversed_directed_bearing = dot(d, unit(sub(line[0], line[2])))
    reflected_square = dot(cross(basis[0], tuple(-x for x in basis[1])), d)
    projected_depth = coords(add(center, d, .04), center, basis)
    assert reversed_directed_bearing < -1 + EPS and reflected_square < -1 + EPS and projected_depth[2] > .02
    return {
        "tag": "THE LAWFUL QUADRANGLING MENTING",
        "P_A": center, "P_B": point_b(center), "d_A": d, "d_B": vector_b(d),
        "centered_positions": [-.5, 0, .5],
        "earlier_forward_ONE_A": prior, "earlier_forward_ONE_B": list(map(point_b, prior)),
        "old_midpoint_error": math.dist(add(center, d, .5), center),
        "shared_span_with_forward_control": .5, "entering_HALF": arrival,
        "SEAM": {"extent": .04, "axial_faces": [-.02, .02], "faces": faces,
                 "incoming_cap_crossing_A": add(center, d, -.02),
                 "incoming_cap_crossing_B": point_b(add(center, d, -.02)),
                 "conservative_stock_box_candidates": box_candidates(vertices, stock),
                 "actual_mount": None},
        "centered_line_stock_box_candidates": box_candidates(line, stock),
        "prepared_office_change": {"before": sending, "after": changed_office, "back": recovered,
                                    "live_RESTEP": None},
        "adverse": {"reversed_line_dot": reversed_directed_bearing,
                    "reflected_frame_determinant": reflected_square,
                    "same_projection_wrong_depth_in_frame": projected_depth,
                    "wrong_depth_inside_SEAM": False}
    }


def build(native, previous, drawbridge, stock_world):
    stock = stock_world["stock"]
    curved = centered(native["curved_path"], native["square_monitor"]["basis"][0], stock)
    seated = centered(native["seated_path"][1:], native["square_here"]["basis"][2], stock)
    assert math.dist(curved["P_A"], native["curved_terminal"]) < EPS
    assert math.dist(curved["d_A"], native["signed_forward_A"]) < EPS
    assert math.dist(curved["d_B"], native["signed_forward_B"]) < EPS
    assert seated["entering_HALF"]["overlap_with_HERE"] == .5
    assert not curved["SEAM"]["conservative_stock_box_candidates"]
    assert not seated["SEAM"]["conservative_stock_box_candidates"]

    foot, seat = (tuple(p) for p in native["chart_A_stanchion"])
    assert [foot, seat] == [tuple(p) for p in stock_world["fixed"]["zero_one"][1:]]
    across = tuple(native["square_here"]["basis"][0])
    up = unit(sub(seat, foot))
    pose = {"foot_A": foot, "seat_A": seat, "axis_A": up, "basis_A": (across, up, cross(across, up)),
            "foot_B": point_b(foot), "seat_B": point_b(seat), "axis_B": vector_b(up)}
    assert max(math.dist(point_b(point), signed) for point, signed in
               zip((foot, seat), native["chart_B_stanchion"])) < EPS
    candidate_change = {**pose, "foot_A": add(foot, across, .01), "seat_A": add(seat, across, .01)}
    assert math.dist(pose["foot_A"], candidate_change["foot_A"]) > EPS
    assert dot(pose["axis_A"], candidate_change["axis_A"]) == 1
    assert dot(pose["axis_A"], across) == 0
    return {
        "entering_native": native, "curved_sending_frame": curved, "seated_sending_frame": seated,
        "Horse_Stanchion": {"before": pose, "isolated_after": pose, "back": pose,
                            "position_residual": 0, "orientation_angle_deg": 0,
                            "translation_only_refusal": candidate_change,
                            "orientation_only_refusal": {"retained_foot": foot, "proposed_axis": across,
                                                         "angle_deg": 90},
                            "installed_owner_mount": None},
        "PINNING": {"range": [1.17, 1.32], "SIXTH": 1.23, "SEVENTH": 1.32, "trial": 1.275,
                    "trial_reference": "prepared COB tip, fixed plan and chosen ordinate",
                    "prospective_A": native["pin_preview"], "prospective_B": point_b(native["pin_preview"]),
                    "trial_to_curved_P_distance": math.dist(native["pin_preview"], curved["P_A"]),
                    "actual_pin": None},
        "stock_and_mounted": {
            "curved_parent_first_stock": previous["stock"]["curved_first_stock"],
            "curved_parent_first_exit": previous["stock"]["curved_first_exit"],
            "trial_Wall_hinge": previous["stock"]["historical_Wall_trial_axis_endpoints"],
            "Wall_Seat_conflict": previous["stock"]["historical_Wall_trial_obstruction"],
            "loaded_trial_cube_AABB_hits": previous["stock"]["trial_cube_AABB_hits"],
            "actual_hinge_endpoints": None, "actual_loaded_sweep": None,
            "actual_Road_receiver": None, "actual_preceding_Purchase": None, "actual_Stitching": None,
            "intermediate": previous["stock"]["intermediate_comparison"]},
        "Bellows": {"finite_comparisons": previous["Bellows"]["prepared_Glass_parameters"],
                    "actual": drawbridge["Bellows"]["three_actual_offices"],
                    "fourth_YT_PRETEND": drawbridge["Bellows"]["fourth_YT_before_after"]},
        "immediate_backout": "cea38e4369b313af2f4eaf72f8e05163a5827d22"
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    parser.add_argument("--native", type=Path)
    args = parser.parse_args()
    if not args.check and not args.native:
        parser.error("--native supplies the exact entering witness when generating data")
    target = PATH.with_suffix(".json")
    native = load(args.native) if args.native else load(target)["entering_native"]
    assert native["build"] == "81302a558185ba4ff9c4ec209cb824b12f8a2e12"
    assert native["exact_native_return"] and native["controlling_occasion_retained"]
    assert all(native[k] is None for k in ("actual_pin", "road_receipt", "genuine_restep"))
    evidence = build(native, load(PATH.with_name("cr293-half-from-there.json")),
                     load(PATH.with_name("cr293-drawbridge.json")), load(ATLAS / "source-world.json"))
    result = json.dumps(evidence, sort_keys=True, indent=2, ensure_ascii=False) + "\n"
    if args.check:
        assert target.read_text() == result, "THROUGH CENTER ledger differs"
        print("CR-293 THROUGH CENTER: signed endpoints, .04 faces, fixed pose and BACK verified")
    else:
        target.write_text(result)


if __name__ == "__main__":
    main()
