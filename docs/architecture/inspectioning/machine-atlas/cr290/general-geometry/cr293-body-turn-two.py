#!/usr/bin/env python3
"""Recompute signed Hip bearings and one prepared .01 through the three Regardings."""
import argparse
from decimal import Decimal
import json
import math
from pathlib import Path
from runpy import run_path

PATH = Path(__file__).resolve()
ATLAS = PATH.parents[2]
EPS = 1e-9
geometry = run_path(str(PATH.with_name("cr293-through-center.py")))
load, sub, add, dot, unit, point_b, vector_b, back_b = (
    geometry[key] for key in ("load", "sub", "add", "dot", "unit", "point_b", "vector_b", "back_b")
)
UP = (0, 1, 0)


def signed_plan(vector):
    return (vector[0], 0, vector[2])


def angle(vector):
    return math.degrees(math.atan2(vector[0], vector[2]))


def pitch_about(point, axis_origin, degrees):
    x, y, z = sub(point, axis_origin)
    radians = math.radians(degrees)
    c, s = math.cos(radians), math.sin(radians)
    return add(axis_origin, (x, c * y - s * z, s * y + c * z))


def biological_pose(a, b, seat):
    pitch = a["pitch"]
    xt, sacral, yt = a["points"]
    expected = [pitch_about(point, sacral, pitch) for point in a["before"]]
    assert max(math.dist(x, y) for x, y in zip(a["points"], expected)) < EPS
    assert max(math.dist(x, point_b(y)) for x, y in zip(b["points"], a["points"])) < EPS
    assert max(math.dist(x, pitch_about(y, sacral, -pitch))
               for x, y in zip(a["before"], a["points"])) < EPS
    midpoint = add(xt, sub(yt, xt), .5)
    from_seat, from_sacral, hip = sub(midpoint, seat), sub(midpoint, sacral), sub(yt, xt)
    plan, signed_hip = signed_plan(from_seat), unit(hip)
    assert abs(math.hypot(*hip) - .35) < EPS
    original_plan_length = math.hypot(*plan)
    direction = unit(plan)
    before = add(plan, direction, -.01)
    after = add(plan, direction, .01)
    return {"pitch_A_about_positive_X": pitch, "XT_sacral_YT_A": a["points"],
            "XT_sacral_YT_B": b["points"], "midpoint_A": midpoint, "midpoint_B": point_b(midpoint),
            "hip_direction_A": signed_hip, "hip_direction_B": vector_b(signed_hip),
            "hip_direction_signed_up": dot(signed_hip, UP), "hip_plan_bearing_A": angle(hip),
            "signed_YT_rise": hip[1], "seat_to_midpoint_A": from_seat,
            "seat_to_midpoint_B": vector_b(from_seat), "sacral_to_midpoint_A": from_sacral,
            "plan_length": original_plan_length, "plan_bearing_A_from_plus_Z": angle(plan),
            "seat_vector_residual_vs_straight_point09_A": sub(plan, (0, 0, -.09)),
            "minus_point01_plan": before, "plus_point01_plan": after,
            "delta_from_point09": original_plan_length - .09,
            "minus_delta_from_point08": math.hypot(*before) - .08,
            "plus_delta_from_point10": math.hypot(*after) - .10,
            "native_inverse_A": a["returned"], "native_inverse_B": b["returned"]}


def horizontal_cut(begin, end, elevation, center, half_widths):
    segment = sub(end, begin)
    if abs(segment[1]) < EPS:
        return {"status": "parallel", "segment_up": segment[1]}
    t = (elevation - begin[1]) / segment[1]
    q = add(begin, segment, t)
    dx, _, dz = sub(q, center)
    margin = min(half_widths[0] - abs(dx), half_widths[1] - abs(dz))
    return {"t": t, "reverse_t": 1 - t, "point_A": q, "point_B": point_b(q),
            "finite_margin": margin, "in_bounds": margin >= 0, "on_segment": 0 <= t <= 1,
            "incidence_with_positive_UP": unit(segment)[1]}


def hip_fitment(poses, stock):
    positive = poses[0]
    xt, _, yt = positive["XT_sacral_YT_A"]
    floor, roof = stock["cb:seat"]["bounds"]
    center = add(floor, sub(roof, floor), .5)
    width = ((roof[0] - floor[0]) / 2, (roof[2] - floor[2]) / 2)
    section = horizontal_cut(xt, yt, 1.230, center, width)
    assert section["in_bounds"] and section["on_segment"]
    reverse = horizontal_cut(yt, xt, 1.230, center, width)
    assert math.dist(section["point_A"], reverse["point_A"]) < EPS
    assert abs(reverse["t"] - section["reverse_t"]) < EPS
    assert math.dist(section["point_A"], back_b(section["point_B"])) < EPS
    seat_face = horizontal_cut(xt, yt, roof[1], center, width)
    assert not seat_face["on_segment"]
    cases = {}
    for name, thickness in (("point01", .01), ("point04", .04)):
        cuts = [horizontal_cut(xt, yt, 1.23 + shift * thickness / 2, center, width)
                for shift in (-1, 1)]
        cases[name] = {"normal_separation": thickness,
                       "infinite_axis_separation": thickness / abs(positive["hip_direction_signed_up"]),
                       "both_on_finite_line": all(r["on_segment"] and r["in_bounds"] for r in cuts), "cuts": cuts}
    assert cases["point01"]["both_on_finite_line"] and not cases["point04"]["both_on_finite_line"]
    neutral_yt = poses[1]["XT_sacral_YT_A"][2]
    neutral_sacral = poses[1]["XT_sacral_YT_A"][1]
    _, pivot_y, pivot_z = sub(neutral_yt, neutral_sacral)
    enter_angle = math.degrees(math.atan2(pivot_y, pivot_z))
    point = pitch_about(neutral_yt, neutral_sacral, enter_angle)
    plus45 = poses[2]["XT_sacral_YT_A"][2]
    assert abs(point[1] - roof[1]) < EPS and all(lo <= q <= hi for lo, q, hi in zip(floor, point, roof))
    assert all(lo < q < hi for lo, q, hi in zip(floor, plus45, roof))
    return {"detached_receiver": "native Seat X/Z footprint shifted to 1.230; current support NIL",
            "1.230": section, "reverse": reverse, "stock_Seat_top_1.100": seat_face,
            "vertical_gap_to_Seat_top": 1.230 - roof[1], "detached_faces": cases,
            "neutral_1.230": horizontal_cut(poses[1]["XT_sacral_YT_A"][0],
                                            poses[1]["XT_sacral_YT_A"][2], 1.230, center, width),
            "counterpitch_1.230": horizontal_cut(poses[2]["XT_sacral_YT_A"][0],
                                                 poses[2]["XT_sacral_YT_A"][2], 1.230, center, width),
            "+X_counterpitch_YT_Seat_entry": {"angle_deg": enter_angle, "point_A": point,
                                            "point_B": point_b(point), "plus45_inside": plus45,
                                            "prepared_point_sweep_only": True},
            "actual_same_owner_1.230_receiver": None, "mounted_support": None}


def curved_fitment(row):
    p, d = row["center"], row["direction"]
    here = add(p, d, -.5)
    across = add(p, d, .5)
    finite = {}
    for size in (.01, .04):
        cuts = []
        for side in (-1, 1):
            plane = p[1] + side * size / 2
            hit = horizontal_cut(here, across, plane, p, (2, 2))
            assert hit["on_segment"] and hit["in_bounds"]
            hit["outward_incidence"] = side * hit["incidence_with_positive_UP"]
            hit["axial_from_P"] = hit["t"] - .5
            cuts.append(hit)
        finite[str(size)] = {"cuts": cuts, "normal": size,
                             "along_line": math.dist(cuts[0]["point_A"], cuts[1]["point_A"])}
    assert abs(finite["0.01"]["along_line"] - .0145212393168124) < EPS
    assert abs(finite["0.04"]["along_line"] - .0580849572672496) < EPS
    reverse = horizontal_cut(across, here, p[1] + .005, p, (2, 2))
    assert math.dist(reverse["point_A"], finite["0.01"]["cuts"][1]["point_A"]) < EPS
    outside = horizontal_cut(add(here, (1, 0, 0), 2.01), add(across, (1, 0, 0), 2.01), p[1], p, (2, 2))
    grazing = horizontal_cut(add(p, UP, .1), add(add(p, UP, .1), (1, -.00001, 0)), p[1] + .005, p, (2, 2))
    parallel = horizontal_cut(p, add(p, (1, 0, 0)), p[1] + .005, p, (2, 2))
    assert not outside["in_bounds"] and not grazing["on_segment"] and parallel["status"] == "parallel"

    pin_trials = {}
    for height in (1.17, 1.23, 1.245, 1.25, 1.255, 1.27, 1.275, 1.32):
        axial = (height - p[1]) / d[1]
        pin_trials[str(height)] = {"axial": axial, "within_centered_ONE": -.5 <= axial <= .5,
                                   "centered_line_A": add(p, d, axial), "vertical_through_P_A": (p[0], height, p[2]),
                                   "ceiling_offset": 1.75 - height}
    assert not pin_trials["1.17"]["within_centered_ONE"]
    assert abs(pin_trials["1.17"]["axial"] - .546753285) < EPS
    return {"P_A": p, "d_A": d, "P_B": point_b(p), "d_B": vector_b(d),
            "n_A": row["square_normal"], "n_B": vector_b(row["square_normal"]),
            "d_dot_n": dot(d, row["square_normal"]), "finite_sections": finite,
            "controls": {"reversed": reverse, "outside": outside, "grazing": grazing, "parallel": parallel},
            "pin_trials": pin_trials, "actual_pin": None, "actual_Road_face": None}


def readiness(occasion):
    half, base, one_sided = map(Decimal, (".045", ".090", ".005"))
    parent = ("synthetic ROOMING/02 FIRST TOUCH", occasion, "curved terminal prepared comparison")
    item = {"name": "prepared centered .01 on the same parent", "parent": parent,
            "source_addresses": [".495", ".500", ".505"],
            "signed_halves": ["−.005", "+.005"], "amount": ".010", "actual_receipt": None}
    within = 2 * (Decimal(".040") + one_sided)
    along_with = base + 2 * one_sided
    assert within == base and along_with == Decimal(".100")
    assert 2 * (Decimal(".025") + Decimal(".015") + one_sided) == base
    assert 2 * (Decimal(".015") + one_sided) == Decimal(".040")
    baseline = {"retained_prepared_Purchase": item, "actual_Road": None, "consequential_TURN": 0}
    def eligible(supplied_parent, prior_inclusions):
        return supplied_parent == parent and prior_inclusions == 0
    assert eligible(parent, 0)
    assert not eligible(("foreign", *parent[1:]), 0)
    assert not eligible((parent[0], occasion + 1, parent[2]), 0)
    assert not eligible(parent, 1)
    return {"ready_at_ZERO": ["ZERO", "ONE", "TWO"], "entered": baseline, "back": baseline,
            "ONE_WITHIN": {"same_item": item, "preceding_total_inclusive": str(within),
                           "adjustment_to_total_for_included_item": "0",
                           "adjoining": [".040", ".005", ".005", ".040"],
                           "same_SEAM_physical_stock_count": 1},
            "TWO_ALONG_WITH": {"same_item": item, "succeeding_comparison_excludes_item": str(base),
                               "sum_with_same_item": str(along_with), "extra_material_spent": "0"},
            "nested_axial": [".455", ".480", ".495", ".500", ".505", ".520", ".545"],
            "coincident_identity_changes": {"owner_substitution": "refuse",
                                             "occasion_substitution": "refuse",
                                             "duplicate_expenditure": "refuse"},
            "actual_identity_through_Road_and_Stitching": None,
            "adjoining_half": str(half)}


def assemble(native):
    a, b = native["reads"]
    assert math.dist(a["seat"], back_b(b["seat"])) < EPS
    assert all(row["original_back_equal"] and row["road_receipt"] is None and row["actual_COB"] is None
               for row in (a, b))
    poses = [biological_pose(aa, bb, a["seat"]) for aa, bb in zip(a["datum"], b["datum"])]
    neutral = poses[1]
    delta = neutral["delta_from_point09"]
    assert abs(delta - .002476858445) < EPS
    print_witness = load(PATH.with_name("cr293-through-center.json"))
    draw = load(PATH.with_name("cr293-drawbridge.json"))
    rows = load(PATH.with_name("cr293-gallery-bearings.json"))["bearing_rows"]
    roomings = [next(row for row in rows if row["room"] == address) for address in ("ROOMING/01", "ROOMING/05")]
    u, v = (r["unit_direction_A"] for r in roomings)
    resultant = add(add((0, 0, 0), u, .045), v, .045)
    assert abs(math.hypot(*resultant) - .011881989418) < EPS
    return {"native_entering": native, "body": poses,
            "neutral_delta": delta, "symmetric_comparison": delta / 2,
            "delta_after_subtract_add_point01": [neutral["minus_delta_from_point08"], neutral["plus_delta_from_point10"]],
            "negative_pitch_excess_above_point04": poses[0]["signed_YT_rise"] - .04,
            "hip_receiver": hip_fitment(poses, load(ATLAS / "source-world.json")["stock"]),
            "curved_receiver": curved_fitment(a), "readiness": readiness(native["occasion"]),
            "ROOMINGS": {"bearings_from_plus_Z": [r["bearing"]["from_plus_Z_to_plus_X"] for r in roomings],
                         "reversed_05_separation": math.degrees(math.acos(-dot(u, v))),
                         "resultant_A": resultant, "resultant_B": vector_b(resultant),
                         "resultant_length": math.hypot(*resultant), "owner_mounts": None},
            "span_countercontrols": {"filed_curved_overlap": print_witness["curved_sending_frame"]["entering_HALF"]["overlap_with_HERE"],
                                     "curved_shortfall_vs_point045": .045 - .032629955,
                                     "succeeding_PRINT_interval": .055312777,
                                     "PRINT_interval_excess": .055312777 - .045,
                                     "remaining_after_point010": .055312777 - .045 - .010,
                                     "succeeding_interval_same_owner_binding": None},
            "CUBICAL": {"ten_point09": .9, "ten_point01": .1, "combined": 1,
                        "structural_Table_and_letter_scale_mount": None},
            "inherited": {"hinge_endpoints": None, "loaded_sweep": None,
                          "Wall_Seat_adverse": print_witness["stock_and_mounted"]["Wall_Seat_conflict"],
                          "THREE_actual_Bellows": draw["Bellows"]["three_actual_offices"],
                          "YT_PRETEND": draw["Bellows"]["fourth_YT_before_after"]}}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--native", type=Path)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    target = PATH.with_suffix(".json")
    if not args.check and args.native is None:
        parser.error("--native supplies the exact entering witness")
    native = load(args.native) if args.native else load(target)["native_entering"]
    assert native["build"] == "901a44e96e7cf1273101d68d0ddd0aca0a58029d"
    value = json.dumps(assemble(native), indent=2, sort_keys=True, ensure_ascii=False) + "\n"
    if args.check:
        assert target.read_text() == value
        print("CR-293 body bearings, finite faces, one .01 and BACK verified")
    else:
        target.write_text(value)


if __name__ == "__main__":
    main()
