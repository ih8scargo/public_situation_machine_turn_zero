#!/usr/bin/env python3
"""Recompute the Gallery's signed Square offsets and detached Footing comparisons."""

import argparse
from decimal import Decimal
import json
import math
from pathlib import Path
from runpy import run_path

PATH = Path(__file__).resolve()
EPS = 1e-9
spec = run_path(str(PATH.with_name("cr293-through-center.py")))
load, add, sub, dot, unit, point_b, vector_b, back_b, coords, resolve = (
    spec[key] for key in ("load", "add", "sub", "dot", "unit", "point_b", "vector_b", "back_b", "coords", "resolve")
)


def paired(a, vector=False):
    return {"A": a, "B": (vector_b if vector else point_b)(a)}


def ray_cut(origin, direction, opening):
    u, v, n = opening["axes"]
    signed = dot(direction, n)
    assert abs(signed) > EPS
    distance = dot(sub(opening["center"], origin), n) / signed
    cross = add(origin, direction, distance)
    local = coords(cross, opening["center"], (u, v, n))
    boundaries = [coords(c, opening["center"], (u, v, n)) for c in opening["corners"]]
    margin = min(min(x - min(c[i] for c in boundaries), max(c[i] for c in boundaries) - x)
                 for i, x in enumerate(local[:2]))
    recovered = add(cross, direction, -distance)
    assert math.dist(origin, recovered) < EPS
    assert math.dist(cross, back_b(point_b(cross))) < EPS
    return {"origin": paired(origin), "cut": paired(cross), "travel": distance, "u_v_normal": local,
            "signed_dot_with_filed_normal": signed, "finite_margin": margin,
            "positive_finite_hit": distance > EPS and margin > EPS, "inverse": paired(recovered)}


def axes_from_square(world):
    low, high = world["eight"]
    vx = sub((high[0], low[1], low[2]), low)
    vz = sub((low[0], low[1], high[2]), low)
    assert math.hypot(*vx) == math.hypot(*vz) == 8
    return unit(add(vx, vz)), unit(sub(vx, vz))


def foot(corners):
    bottom = sorted(corners, key=lambda p: p[1])[:2]
    return add(bottom[0], sub(bottom[1], bottom[0]), .5)


def closure_grid(pockets, frame, *, closing=1.750, following_opening=1.800):
    # Each movement is a detached lift from the named lower edge centre.
    originals = [foot(item["corners"]) for item in pockets]
    controls = [("below", -.005, -.005), ("first reaches", 0, -.005),
                ("second reaches", -.005, 0), ("both reach", 0, 0),
                ("first beyond", .005, -.005), ("second beyond", -.005, .005),
                ("both beyond", .005, .005)]
    grid = []
    u, up, n = frame["axes"]
    for name, a, b in controls:
        landed = [(p[0], closing + d, p[2]) for p, d in zip(originals, (a, b))]
        signed_gaps = [closing - p[1] for p in landed]
        at_or_beyond = [v <= EPS for v in signed_gaps]
        assert math.dist(vector_b(up), (0, 0, -1)) < EPS

        restored = [(p[0], original[1], p[2]) for p, original in zip(landed, originals)]
        assert all(math.dist(p, q) < EPS for p, q in zip(originals, restored))
        grid.append({"case": name, "footings": list(map(paired, landed)),
                     "signed_gap_to_current_ceiling": signed_gaps,
                     "alternatives": {"either_reaches": any(at_or_beyond), "both_reach": all(at_or_beyond),
                                      "both_exactly_on_boundary": all(abs(v) <= EPS for v in signed_gaps)},
                     "next_opening_intervals": [following_opening - p[1] for p in landed],
                     "back_to_lower_edges": list(map(paired, restored)), "actual_COB_mark": None})
    first_alternative_only = grid[1]["alternatives"]
    assert first_alternative_only["either_reaches"] and not first_alternative_only["both_reach"]
    independent = {"change_closure_only": {"closure": 1.755, "opening": following_opening},
                   "change_following_opening_only": {"closure": closing, "opening": 1.805}}
    return {"current_closing_trial": closing, "following_opening_trial": following_opening,
            "following_opening_minus_closure": following_opening - closing,
            "fixed_reference": "native Door axes; 1.750 coincides numerically with independent ceiling datum",
            "marked_reference": "detached lower-edge centers, signed A UP / B -Z′", "cases": grid,
            "independent_settings": independent, "loaded_contact": None, "closure_elected": None,
            "prepared_COB_source": "ResponsiveApproach.cob_base/2", "actual_COB_mark": None,
            "actual_next_Stitching": None, "joint_rule_admitted": None}


def arrangements(pockets, frame):
    first, second = pockets
    origin = first["center"]
    u, _, n = first["basis"]
    layout = []
    width1, width2 = [math.dist(item["corners"][0], item["corners"][1]) for item in pockets]
    assert abs(width1 - .30) < EPS and abs(width2 - width1) < EPS
    delta = sub(second["center"], first["center"])
    normal_separation = abs(dot(delta, n))
    assert abs(normal_separation - 1.7280350850198267) < EPS
    for name, desired in (("WITHIN", origin), ("ALONGSIDE WITH", add(origin, u, (width1 + width2) / 2))):
        translation = sub(desired, second["center"])
        presented = {**second, "center": desired, "corners": [add(p, translation) for p in second["corners"]]}
        inverse = [add(p, translation, -1) for p in presented["corners"]]
        assert all(math.dist(p, q) < EPS for p, q in zip(inverse, second["corners"]))
        a, b = ([coords(p, origin, first["basis"]) for p in item["corners"]] for item in (first, presented))
        widths = [(min(p[0] for p in q), max(p[0] for p in q)) for q in (a, b)]
        lateral_overlap = min(w[1] for w in widths) - max(w[0] for w in widths)
        same_plane = all(abs(p[2]) < EPS for p in b)
        assert same_plane
        if name == "WITHIN":
            assert abs(lateral_overlap - width1) < EPS
        else:
            assert abs(lateral_overlap) < EPS
        layout.append({"arrangement": name, "first_source": first["id"], "second_source": second["id"],
                       "fixed_first": paired(first["center"]), "trial_second": paired(desired),
                       "second_translation": paired(translation, vector=True),
                       "reverse_translation": paired(add((0, 0, 0), translation, -1), vector=True),
                       "source_plane_separation": normal_separation,
                       "projected_width_overlap": lateral_overlap,
                       "detached_fit": "coincident boundaries; zero inset" if name == "WITHIN" else "one shared lateral edge",
                       "physical_support": None, "footing_closure_opening": closure_grid([first, presented], frame)})
    return layout


def operands(native, body):
    fixed = native["fixed"]
    h = fixed["eye"]
    offset = native["plan"]["half_vector"]
    m = add(h, offset)
    diagonals = axes_from_square(native["stock"])
    components = tuple(dot(offset, v) for v in diagonals)
    assert abs(components[0] - math.sqrt(2)) < EPS
    assert abs(components[1] - 1 / math.sqrt(2)) < EPS
    recovered = add(add((0, 0, 0), diagonals[0], components[0]), diagonals[1], components[1])
    assert math.dist(recovered, offset) < EPS
    result = []
    for row in native["rows"]:
        frame = row["opening"]
        d = row["bearing"]
        original = ray_cut(h, d, frame)
        centred = ray_cut(m, d, frame)
        assert math.dist(original["cut"]["A"], row["current_opening_from_H"]["point"]) < EPS
        assert original["positive_finite_hit"]
        existing_centred = row["current_opening_from_M"].get("point")
        if existing_centred is not None:
            assert math.dist(centred["cut"]["A"], existing_centred) < EPS
        target = centred["cut"]["A"]
        variants = {}
        for name, origin in (("existing", m), ("omitted", h), ("reversed", add(h, offset, -1)),
                             ("doubled", add(h, offset, 2)),
                             ("plus_diagonal_only", add(h, diagonals[0], components[0]))):
            witness = ray_cut(origin, d, frame)
            residual = sub(witness["cut"]["A"], target)
            variants[name] = {**witness, "residual_vs_existing_M": paired(residual, vector=True),
                              "signed_lateral": dot(residual, frame["axes"][0])}
        assert abs(variants["reversed"]["signed_lateral"] - 2 * variants["omitted"]["signed_lateral"]) < EPS
        assert abs(variants["doubled"]["signed_lateral"] + variants["omitted"]["signed_lateral"]) < EPS
        # Reciprocal direction and opposite surveyed Door are distinct source checks.
        reversed_course = ray_cut(original["cut"]["A"], add((0, 0, 0), d, -1), frame)
        assert abs(reversed_course["travel"]) < EPS
        result.append({"door": row["door"], "bearing": paired(d, vector=True),
                       "door_basis": [paired(v, vector=True) for v in frame["axes"]],
                       "door_origin": paired(frame["center"]), "pivot": paired(row["pivot"]),
                       "native_Seat_pivot_yaw_from_01": row["theta_from_01"],
                       "surveyed_seated_ray": original, "reversed_incidence_on_same_face": reversed_course,
                       "Square_offset_controls": variants, "opposite_survey": row["opposite"],
                       "fixed_Seat_eye_post_and_Table_camera": fixed,
                       "moving_seated_direction": paired(d, vector=True),
                       "moving_Table_aim": [paired(p["table"]["forward"], vector=True) for p in row["pockets"]],
                       "prepared_opening_receivers": row["native_receivers"],
                       "arrangements_detached": arrangements(row["pockets"], frame)})
    excess = Decimal(str(body["negative_pitch_excess_above_point04"]))
    delta = Decimal(str(body["neutral_delta"]))
    tenfold = 10 * (excess - delta)
    full = Decimal(".005") - tenfold
    filed = Decimal(".000011270560")
    return {"native_readiness_build": native["build"],
            "Square_frame": {"source": "filed EIGHT bounds, plan edge lengths 8 and 8", "basis": diagonals,
                             "diagonal_coordinates": components, "H_A": h, "M_A": m,
                             "H_B": point_b(h), "M_B": point_b(m), "offset": paired(offset, vector=True),
                             "inverse": paired(add(m, offset, -1))},
            "rows": result,
            "1.275": {"neutral_delta_from_compiled_source": str(delta), "pitch_excess_from_compiled_source": str(excess),
                      "difference": str(excess - delta), "tenfold_comparison": str(tenfold),
                      "each_remaining_full_source_decimal": str(full),
                      "both_full_source_decimal": str(2 * full),
                      "each_PRINT_display": str(filed), "both_PRINT_display": str(2 * filed),
                      "HERE_trial": str(Decimal("1.270") + tenfold),
                      "OVER_ACROSS_trial": str(Decimal("1.280") - tenfold),
                      "arithmetic_midpoint": "1.275", "physical_joint": None, "geographic_tenfold_binding": None,
                      "point04_centers": ["1.250", "1.275"], "normal_trial_overlap": ".015",
                      "STEP_above_band_1.325": "refused",
                      "same_point01_address": [".495", ".505"], "included_in_preceding": [".455", ".545"],
                      "succeeding_shoulders": [[".450", ".495"], [".505", ".550"]]},
            "inherited_mounts": body["inherited"]}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--native", type=Path)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    target = PATH.with_suffix(".json")
    if not args.check and args.native is None:
        parser.error("an exact native read is required to generate the ledger")
    native = load(args.native) if args.native else load(target)["native"]
    body = load(PATH.with_name("cr293-body-turn-two.json"))
    value = json.dumps({"native": native, "controls": operands(native, body)},
                       ensure_ascii=False, sort_keys=True, indent=2) + "\n"
    if args.check:
        assert target.read_text() == value
        print("CR-293 all eight signed transforms, Footing controls and 1.275 verified")
    else:
        target.write_text(value)


if __name__ == "__main__":
    main()
