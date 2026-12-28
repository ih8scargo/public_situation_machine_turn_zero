#!/usr/bin/env python3
"""Check the detached CR-293 HALF, receiving frame and ONE reference change."""

import argparse
import json
import math
from pathlib import Path

PATH = Path(__file__).resolve()
EPS = 1e-9
STOCK = PATH.parents[2] / "source-world.json"


def load(path):
    return json.loads(path.read_text())


def subtract(a, b):
    return tuple(x - y for x, y in zip(a, b))


def advance(origin, direction, distance):
    return tuple(x + distance * d for x, d in zip(origin, direction))


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def vector_b(vector):
    x, y, z = vector
    return (x, z, -y)


def point_b(point):
    return advance(vector_b(point), (3, 5.02, .40), 1)


def face_cut(origin, direction, length, center, inward, up, across, half_width):
    offset = subtract(center, origin)
    incidence = dot(direction, inward)
    if abs(incidence) < EPS:
        return {"status": "parallel", "incidence": incidence}
    travel = dot(offset, inward) / incidence
    contact = advance(origin, direction, travel)
    lateral = subtract(contact, center)
    uv = (dot(lateral, up), dot(lateral, across))
    if incidence < 0:
        status = "wrong entry side"
    elif travel <= EPS or travel > length + EPS:
        status = "outside directed travel"
    elif max(map(abs, uv)) > half_width + EPS:
        status = "outside finite face"
    else:
        status = "detached contact"
    return {"status": status, "incidence": incidence, "travel": travel,
            "contact": contact, "face_uv": uv}


def stock_hits(start, finish, stock, half_size=0):
    """Slab test for a centerline, or a translating axis-aligned trial cube."""
    direction = subtract(finish, start)
    hits = []
    for label, bounds in stock.items():
        lo, hi = bounds["bounds"]
        enter, leave = 0., 1.
        for point, delta, lower, upper in zip(start, direction, lo, hi):
            lower -= half_size
            upper += half_size
            if abs(delta) < EPS:
                if not lower <= point <= upper:
                    break
                continue
            near, far = sorted(((lower - point) / delta, (upper - point) / delta))
            enter, leave = max(enter, near), min(leave, far)
        else:
            if enter <= leave:
                hits.append({"stock": label, "entry_fraction": enter, "exit_fraction": leave})
    return sorted(hits, key=lambda hit: hit["entry_fraction"])


def reconstruct(native, prior, stock):
    a27, a28, b28 = (native[key] for key in ("opening_A27", "taking_up_A28", "comparison_B28"))
    here, inherited, there = (tuple(point) for point in reversed(a27["halves"]["inverse"]))
    compiled = prior["curved_HALF"]["native_commissioned_HALF_chain"]["resulting_prepared_ONE"]
    assert [here, inherited, there] == [tuple(point["A"]) for point in compiled["path"]]
    assert a27["occasion"] == a28["occasion"] == b28["occasion"]
    assert a27["door"] == a28["door"] == b28["door"] == "ROOMING/02"
    assert all(a27[key] == a28[key] for key in ("seat", "bar", "reference", "source", "camera", "halves"))
    assert all(row[key] is None for row in (a27, a28, b28)
               for key in ("actual", "authored_i", "material_step", "receiving_face"))
    assert all(row["halves"][key] is None for row in (a27, a28, b28) for key in ("road", "entered_half"))
    assert native["exact_native_back_A27"] and native["exact_withhold_reclasp_back_A28"]
    assert native["stale_refused"] and native["foreign_refused"]
    assert native["fourth_YT_preview_returned"] and all(yield_ is None for yield_ in native["all_actual_yields"])

    length = math.dist(inherited, there)
    inward = tuple(delta / length for delta in subtract(there, inherited))
    up, across = (0, 1, 0), (0, 0, 1)
    width = .125
    end = advance(there, inward, 1.)
    assert length == .5
    assert math.dist(here, inherited) == .5
    assert math.dist(there, end) == 1.
    receiver = face_cut(inherited, inward, length, there, inward, up, across, width)
    stitch = face_cut(there, inward, 1, end, inward, up, across, width)
    fixed = face_cut(here, inward, 1.5, end, inward, up, across, width)
    wrong_side = face_cut(end, tuple(-d for d in inward), 1, there, inward, up, across, width)
    wrong_depth = face_cut(inherited, inward, length, advance(there, inward, .01),
                           inward, up, across, width)
    reciprocal = face_cut(point_b(inherited), vector_b(inward), length, point_b(there),
                          vector_b(inward), vector_b(up), vector_b(across), width)
    assert receiver["status"] == stitch["status"] == reciprocal["status"] == "detached contact"
    assert fixed["status"] == "outside finite face" and fixed["face_uv"] == (0, .5)
    assert wrong_side["status"] == "wrong entry side"
    assert wrong_depth["status"] == "outside directed travel"
    assert math.dist(reciprocal["contact"], point_b(receiver["contact"])) < EPS

    ordered = (here, inherited, there, end)
    basis = (inward, up, across)
    local = [tuple(dot(subtract(point, there), axis) for axis in basis) for point in ordered]
    assert local[2] == (0, 0, 0) and local[3] == (1, 0, 0)
    assert all(math.dist(advance(advance(advance(there, inward, s), up, v), across, w), point) < EPS
               for (s, v, w), point in zip(local, ordered))
    assert max(math.dist(point_b(point), native_point) for point, native_point in
               zip(reversed(ordered[:3]), b28["halves"]["inverse"])) < EPS
    assert advance(advance(end, inward, -1), inward, -length) == inherited

    curved = prior["curved_HALF"]["native_curved_HALF_comparison"]
    curved_start, curved_next = (point["A"] for point in curved["first"]["points"][:2])
    curved_hits = stock_hits(curved_start, curved_next, stock)
    curved_first = curved["stock_face_crossings"][0]["retained_cut"]
    assert curved_hits[0]["stock"] == "cb:monitor" and curved_hits[0]["entry_fraction"] == 0
    assert abs(curved_hits[0]["exit_fraction"] - curved_first["parameter"]) < EPS
    prepared_stock = [stock_hits(a, b, stock) for a, b in zip(ordered, ordered[1:])]
    padded_stock = [stock_hits(a, b, stock, .05) for a, b in zip(ordered, ordered[1:])]
    assert not any(prepared_stock)
    assert padded_stock[0][0]["stock"] == "cb:seat" and padded_stock[0][0]["entry_fraction"] == 0

    wall = prior["drawbridge"]["wall_hinge"]
    endpoints = [wall[number]["hinge_point"] for number in ("5", "4")]
    wall_sweep = prior["drawbridge"]["wall_sweep_interference"]
    for field, angle in (("entry", "signed_angle_A_Z_entry"), ("departure", "signed_angle_A_Z_departure")):
        radians = math.radians(wall_sweep[angle])
        hinge = endpoints[1]["A"]
        point = advance(hinge, (-math.sin(radians), math.cos(radians), 0), 1.63)
        assert math.dist(point, wall_sweep[field]["A"]) < EPS
    return {
        "native_fixture": native,
        "native_record_scope": "27 and 28 are station addresses from one synthetic owner and original FIRST TOUCH. They supply no Road contact.",
        "actual": {"hinge_endpoints": None, "road_receiver": None, "supported_entering_HALF": None,
                   "received_point": None, "loaded_sweep": None, "ONE_origin": None, "stitching_purchase": None},
        "first_missing": "Same-owner finite directed Road receiver at the terminal of the entering HALF, with surviving preceding Purchase and loaded support in the same occurrence.",
        "detached_PRETEND": {
            "roles": ["original FROM HERE", "inherited HALF end", "candidate THERE", "Stitching test face center"],
            "path_A": ordered, "path_B": [point_b(point) for point in ordered],
            "HERE_HALF": {"developed": .5, "chord": .5, "tangent_A": (0, 0, -1), "tangent_B": (0, -1, 0)},
            "entering_ACROSS_HALF": {"developed": length, "chord": length, "tangent_A": inward,
                                     "tangent_B": vector_b(inward)},
            "receiver_full_width": 2 * width, "inward_normal_A": inward, "inward_normal_B": vector_b(inward),
            "allowed_side_signed_distance": dot(subtract(inherited, there), inward),
            "receiver_A": receiver, "receiver_B": reciprocal, "ONE_from_THERE": stitch,
            "fixed_origin_refusal": fixed, "reverse_side_refusal": wrong_side, "depth_refusal": wrong_depth,
            "frame_basis_A": basis, "frame_basis_B": [vector_b(axis) for axis in basis],
            "point_coordinates_from_THERE": local, "back_A": ordered[::-1],
            "back_B": [point_b(point) for point in reversed(ordered)],
            "actual_ORIGIN_OR_SUPPORT": None
        },
        "stock": {
            "centerline_AABB_hits": prepared_stock,
            "trial_cube_HALF_side": .05,
            "trial_cube_AABB_hits": padded_stock,
            "curved_origin_A": curved_start, "curved_first_stock": curved_hits[0],
            "curved_first_exit": curved_first["point"],
            "curved_and_seated_joint_distance": curved["curved_vs_groundward_joint_distance"],
            "historical_Wall_trial_axis_endpoints": endpoints,
            "historical_Wall_trial_obstruction": wall_sweep,
            "intermediate_comparison": prior["drawbridge"]["quadratic_midpoint_trials"][0],
            "nearest_finite_Cloth_purchase": prior["curved_HALF"]["retained_finite_Sailcloth_gap"],
            "generous_fixed_origin_Cloth_shortfall": prior["curved_HALF"]["hypothetical_straight_reach_with_both_halves_shortfall"]
        },
        "Bellows": {
            "prepared_Glass_parameters": [
                {"degrees": row["angle"], "HERE": row["Glass_HERE"]["parameter"],
                 "THERE": row["Glass_THERE"]["parameter"]} for row in prior["Bellows"]["prepared_slices"]
            ],
            "three_actual_offices": prior["Bellows"]["three_actual_offices"],
            "fourth_YT": "PRETEND only. The native comparison at 1.32 returns to the same 36-degree filed slice."
        },
        "entering_ordinary": {
            "route": "/machine/at-rest",
            "build": native["build"],
            "seal": "4bd5d1048caa0d59bbfc2f31d2c9db1460865f8d",
            "immediate_backout": "0f060a2fe4777e528f7a036c986ec5180991afe2",
            "immediate_backout_seal": "1a5fa45cc615029a5013615e4c091954829fb37b",
            "completed_Drawbridge_evidence": "cr293-drawbridge-ordinary.json",
            "new_HALF_and_ONE_browser_witness": None
        }
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    parser.add_argument("--native", type=Path, help="exact successor native fixture JSON")
    args = parser.parse_args()
    if not args.check and not args.native:
        parser.error("--native is required when writing the ledger")
    target = PATH.with_suffix(".json")
    prior = load(PATH.with_name("cr293-drawbridge.json"))
    native = load(args.native) if args.native else load(target)["native_fixture"]
    assert native["build"] == "cea38e4369b313af2f4eaf72f8e05163a5827d22"
    result = reconstruct(native, prior, load(STOCK)["stock"])
    serial = json.dumps(result, indent=2, sort_keys=True, ensure_ascii=False) + "\n"
    if args.check:
        assert target.read_text() == serial, "HALF FROM THERE ledger differs"
        print("CR-293 HALF FROM THERE: signed contact, stock refusal and exact inverse verified")
    else:
        target.write_text(serial)


if __name__ == "__main__":
    main()
