#!/usr/bin/env python3
"""Sign the /01 finite placement and pre-reference it without claiming a received File."""
import argparse
import json
import math
from pathlib import Path
from runpy import run_path

PATH = Path(__file__).resolve()
EPS = 1e-9
base = run_path(str(PATH.with_name("cr293-through-center.py")))
load, sub, add, dot, cross, unit, coords, resolve, point_b, vector_b, back_b = (
    base[key] for key in ("load", "sub", "add", "dot", "cross", "unit", "coords", "resolve",
                          "point_b", "vector_b", "back_b")
)


def cut(origin, endpoint, frame, reverse_winding=False):
    direction = sub(endpoint, origin)
    u, v, n = frame["axes"]
    normal = n if not reverse_winding else tuple(-a for a in n)
    projection = dot(direction, normal)
    if abs(projection) < EPS:
        return {"classification": "parallel"}
    t = dot(sub(frame["center"], origin), normal) / projection
    point = add(origin, direction, t)
    address = coords(point, frame["center"], (u, v, n))
    locals_ = [coords(p, frame["center"], (u, v, n)) for p in frame["corners"]]
    margin = min(min(address[i] - min(row[i] for row in locals_),
                     max(row[i] for row in locals_) - address[i]) for i in (0, 1))
    classification = "prepared finite interior" if 0 < t <= 1 + EPS and margin > EPS else "finite MISS"
    assert math.dist(origin, add(point, direction, -t)) < EPS
    assert math.dist(point, back_b(point_b(point))) < EPS
    return {"classification": classification, "segment_parameter": t, "finite_margin": margin,
            "signed_incidence": dot(unit(direction), normal), "address": address, "point_A": point,
            "point_B": point_b(point), "back_A": add(point, direction, -t),
            "back_B": point_b(add(point, direction, -t))}


def box_cut(start, end, bounds):
    enter, leave = 0., 1.
    for x, d, lo, hi in zip(start, sub(end, start), *bounds):
        if abs(d) < EPS:
            if not lo <= x <= hi:
                return None
            continue
        a, b = sorted(((lo - x) / d, (hi - x) / d))
        enter, leave = max(enter, a), min(leave, b)
    return (enter, leave) if enter <= leave else None


def flat(center, right, up):
    left = add(center, right, -2)
    xt = add(left, up, -2)
    assert math.dist(add(xt, up, 2), left) < EPS
    assert math.dist(add(left, right, 2), center) < EPS
    normal = unit(cross(right, up))
    points = [xt, add(xt, right, 4), add(add(xt, right, 4), up, 4), add(xt, up, 4)]
    return {"I_through_CENTER_A": center, "I_through_CENTER_B": point_b(center),
            "LEFT_A": left, "LEFT_B": point_b(left), "XT_A": xt, "XT_B": point_b(xt),
            "axes_A": [right, up, normal], "axes_B": list(map(vector_b, (right, up, normal))),
            "ordered_FOUR_A": points, "ordered_FOUR_B": list(map(point_b, points)),
            "exact_back_to_I": add(add(xt, up, 2), right, 2)}


def yaw(point, pivot, degrees):
    x, y, z = sub(point, pivot)
    a = math.radians(degrees)
    return add(pivot, (math.cos(a) * x + math.sin(a) * z, y, -math.sin(a) * x + math.cos(a) * z))


def assemble(native, wire, earlier):
    a, b = native["A"], native["B"]
    eye = a["eye"]
    source = wire["native"]["rows"][0]
    first = source["pockets"][0]
    original_frame = {"center": first["center"], "axes": first["basis"], "corners": first["corners"]}
    draft_local = (.06, .02, .03)
    proposed = resolve(draft_local, first["center"], first["basis"])
    assert math.dist(proposed, a["first"]["center"]) < EPS
    assert math.dist(coords(proposed, first["center"], first["basis"]), draft_local) < EPS
    assert math.dist(point_b(proposed), b["first"]["center"]) < EPS
    proposal_face = {"center": proposed, "axes": first["basis"], "corners": a["first"]["outline"]}
    aperture = {**source["opening"], "corners": a["native_receiver"]}
    # Source target, shifted target and actual Door occupy separate depths on the ray.
    proposal_hit = cut(eye, proposed, proposal_face)
    original_cut = cut(eye, proposed, original_frame)
    receiver = cut(eye, proposed, aperture)
    normal_direction = unit(sub(proposed, eye))
    assert proposal_hit["classification"] == "prepared finite interior"
    assert receiver["segment_parameter"] > 1 and receiver["finite_margin"] > 0
    beyond = add(eye, sub(proposed, eye), receiver["segment_parameter"] + 1)
    extension = cut(eye, beyond, aperture)
    reverse = cut(beyond, eye, aperture)
    inverted = cut(eye, beyond, aperture, reverse_winding=True)
    assert math.dist(extension["point_A"], reverse["point_A"]) < EPS
    assert abs(extension["signed_incidence"] + inverted["signed_incidence"]) < EPS
    outside_endpoint = add(proposed, first["basis"][0], .20)
    outside = cut(eye, outside_endpoint, proposal_face)
    assert outside["finite_margin"] < 0
    farther = add(proposed, normal_direction, .25)
    assert math.dist(unit(sub(farther, eye)), normal_direction) < EPS
    assert abs(math.dist(proposed, farther) - .25) < EPS
    stock = wire["native"]["stock"]["stock"]
    veiling = {key: box_cut(eye, proposed, item["bounds"]) for key, item in stock.items()
               if key in ("cb:monitor", "cb:glass", "cb:seat-back", "cb:seat", "cb:table")}

    table = native["five_table"]
    r_table = unit(sub(table["endpoint"][1], table["endpoint"][0]))
    eye_five = earlier["pivots"]
    eye_r, eye_u = eye_five["basis_after_A"]
    table_flat = flat(table["purchase"], r_table, table["up"])
    eye_flat = flat(eye_five["trial_anchor"]["A"][0], eye_r, eye_u)
    receiving_flat = flat(source["opening"]["center"], *source["opening"]["axes"][:2])
    double_shift = add(table_flat["LEFT_A"], table["signed_left"])
    assert abs(math.dist(double_shift, table_flat["LEFT_A"]) - 2) < EPS
    assert math.dist(table["midpoint"][0], table_flat["LEFT_A"]) < EPS
    off_axis = (1, 2.4, -1)
    per_door = []
    for door in wire["native"]["rows"]:
        held = yaw(off_axis, door["pivot"], door["theta_from_01"])
        assert math.dist(yaw(held, door["pivot"], -door["theta_from_01"]), off_axis) < EPS
        per_door.append({"door": door["door"], "source": door["opening"]["source"],
                         "basis": door["opening"]["axes"], "door_own_prepared_OPENING": door["native_receivers"],
                         "local_LEFT_XT": flat(door["opening"]["center"], *door["opening"]["axes"][:2]),
                         "world_corner_A_held": off_axis, "world_corner_B_held": point_b(off_axis),
                         "wrong_whole_plan_rotation_displacement": math.dist(held, off_axis),
                         "own_File_source_and_first_Square_binding": None})
    return {"synthetic_native": native, "registered_parent_record": "Separate existing Folder/File and trial Gallery parent on entering build",
            "one": {"local": draft_local, "point_A": proposed, "point_B": point_b(proposed),
                    "direction_A": normal_direction, "direction_B": vector_b(normal_direction),
                    "source_outline": original_frame, "recorded_trial_footing": a["first"]["footprint"]["point"],
                    "finite_proposed_face": proposal_hit, "finite_original_pocket_plane": original_cut,
                    "finite_Gallery_Door_on_segment": receiver, "Door_extended_ray": extension,
                    "Door_extension_inverse": reverse, "reversed_winding": inverted, "outside": outside,
                    "same_projection_wrong_depth_A": farther, "native_stock_on_segment": veiling,
                    "actual_authorized_receiving_side_and_support": None, "actual_Pin_HEAD_tangent": None},
            "PRE_REFERENCING": {"01_receiving_normalized_Flat": receiving_flat, "05_Table": table_flat,
                                "05_Eye": eye_flat, "05_Table_native_endpoint_trial": table,
                                "double_shift_displacement": math.dist(double_shift, table_flat["LEFT_A"]),
                                "relative_Table_and_Eye_right_angle": math.degrees(math.acos(dot(r_table, eye_r)))},
            "all_doors": per_door,
            "physical": {"Understage_BOW_seam_order": None, "CUBICAL_mount": None,
                         "Figure_EIGHT_material_passage": None, "loaded_Footing": None}}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--native", type=Path)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    target = PATH.with_suffix(".json")
    if not args.check and not args.native:
        parser.error("--native supplies the exact compiled read when generating")
    native = load(args.native) if args.native else load(target)["synthetic_native"]
    assert native["build"] == "011661e9953c9809b88e5d212f0d09acb69ac87d"
    record = assemble(native, load(PATH.with_name("cr293-wire-gallery.json")),
                      load(PATH.with_name("cr293-gallery-bearings.json")))
    value = json.dumps(record, indent=2, sort_keys=True, ensure_ascii=False) + "\n"
    if args.check:
        assert target.read_text() == value
        print("CR-293 File, finite /01 comparison, two /05 pivots and all-eight source returns verified")
    else:
        target.write_text(value)


if __name__ == "__main__":
    main()
