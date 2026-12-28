"""Compare the filed fold with every signed Card Rail and retain the missing admission."""
import argparse
import csv
import io
import itertools
import json
import math
import runpy
from pathlib import Path

ROOT = Path(__file__).resolve().parent
DATA = ROOT / "cr293-folded-square.json"
REGISTER = ROOT / "cr293-folded-square-admissions.csv"
G = runpy.run_path(str(ROOT / "cr293-eye-glass.py"))
add, sub, scale, dot, cross, unit, signed, vec = (
    G[key] for key in ("add", "sub", "scale", "dot", "cross", "unit", "signed", "vec")
)
EPS = 1e-9


def signed_plane(corners):
    origin = corners[0]
    normal = unit(cross(sub(corners[1], origin), sub(corners[-1], origin)))
    return origin, normal


def cut(segment, face):
    start, end = segment
    origin = face["points"][0]
    normal = face["normal"]
    offsets = [dot(sub(q, origin), normal) for q in segment]
    denominator = offsets[0] - offsets[1]
    if abs(denominator) <= EPS:
        return {"state": "coplanar" if abs(offsets[0]) <= EPS else "parallel", "distances": offsets}
    fraction = offsets[0] / denominator
    if fraction < -EPS or fraction > 1 + EPS:
        return {"state": "outside directed segment", "distances": offsets, "parameter": fraction}
    point = add(start, scale(sub(end, start), fraction))
    boundary = face["points"]
    margins = [
        dot(cross(unit(sub(finish, begin)), sub(point, begin)), normal)
        for begin, finish in zip(boundary, boundary[1:] + boundary[:1])
    ]
    margin = min(margins)
    state = "inside" if margin > EPS else "edge" if margin >= -EPS else "outside finite face"
    return {"state": state, "distances": offsets, "parameter": fraction,
            "inverse_parameter": 1 - fraction, "point": point, "edge_margin": margin}


def trajectory(native):
    results = {}
    for chart, states in native["folds"].items():
        chart_rows = {}
        for state in states:
            rows = {}
            previous_rail = None
            joints = []
            for card in native["cards"]:
                rail = card["signed"][chart]
                segment = rail["path"]
                if previous_rail:
                    joins = math.dist(previous_rail["path"][1], segment[0])
                    joints.append({"from": previous_rail["card"], "toward": rail["card"], "gap": joins})
                previous_rail = rail
                by_cell = {}
                for cell in state["cells"]:
                    comparisons = [dict(cut(segment, face), side=face["side"]) for face in cell["faces"]]
                    by_cell[cell["id"]] = comparisons
                finite_cuts = [
                    dict(hit, cell=cell) for cell, comparisons in by_cell.items() for hit in comparisons
                    if hit["state"] in ("inside", "edge")
                ]
                rows[str(card["ordinal"])] = {
                    "card": rail["card"], "interval": rail["interval"], "path": segment,
                    "inverse": segment[::-1], "ordered_extent": math.dist(*segment),
                    "source": rail["source"], "first_finite_faces": sorted(finite_cuts, key=lambda x: x["parameter"]),
                    "cells": by_cell, "eligible_receiver": None, "eligible_owner": None,
                    "recorded_cob_course": rail["cob_course"], "refused": rail["cob_refusal"],
                }
            chart_rows[str(state["angle"])] = {"cards": rows, "neighbor_joints": joints}
        results[chart] = chart_rows

    for angle in ("-1", "0", "1"):
        for card in native["cards"]:
            key = str(card["ordinal"])
            a = results["A"][angle]["cards"][key]
            b = results["B"][angle]["cards"][key]
            assert len(a["first_finite_faces"]) == len(b["first_finite_faces"])
            for hit_a, hit_b in zip(a["first_finite_faces"], b["first_finite_faces"]):
                assert hit_a["cell"] == hit_b["cell"]
                assert math.dist(signed([hit_a["point"]])["B"][0], hit_b["point"]) < EPS
            assert a["recorded_cob_course"] is None and b["recorded_cob_course"] is None
    return results


def arithmetic(native):
    rigid = native["folds"]["A"][1]
    folded = native["folds"]["A"][2]
    origin, u, v = rigid["origin"], *rigid["basis"][:2]
    controls = []
    # Use points filed on the same hinge, and the original unit-square diagonal.
    for here, across in ((3, 4), (4, 3), (1, 1)):
        entry = origin
        corner = add(entry, scale(u, here))
        toward = add(corner, scale(v, across))
        length = math.dist(entry, toward)
        controls.append({
            "legs": [here, across], "squared": here**2 + across**2, "diagonal": length,
            "path": signed([entry, corner, toward]), "signed_inverse": signed([toward, corner, entry]),
            "admission": None,
        })
    [three_four, four_three, diagonal] = controls
    assert abs(three_four["diagonal"] - 5) < EPS and abs(four_three["diagonal"] - 5) < EPS
    assert abs(diagonal["diagonal"] - math.sqrt(2)) < EPS
    a = folded["diagonals"]["a"]["legs"]
    end_to_end = math.dist(a[0][0], a[-1][-1])
    return {
        "prepared_comparisons_on_original_chart": controls,
        "folded_diagonal_A": {"ordered_legs": [signed(leg) for leg in a],
                              "leg_lengths": [math.dist(*leg) for leg in a],
                              "developed": sum(math.dist(*leg) for leg in a),
                              "chord": end_to_end, "face_admission": None},
    }


def show_crossing(native, ledger):
    out = {}
    for chart, crossing in native["crossings"].items():
        original = native["folds"][chart][1]
        folded = native["folds"][chart][2]
        origin, normal = signed_plane(crossing["corners"])
        up = [0, 1, 0] if chart == "A" else vec([0, 1, 0])
        meeting = folded["diagonals"]["a"]["legs"][0][-1]
        controls = {}
        for label, q in {"fixed_reference": original["before"][0], "X_at_crease": meeting,
                         "moving_tip": folded["upper_right"]["signed"]}.items():
            d = sub(q, crossing["point"])
            controls[label] = {"point": q, "normal_depth": dot(sub(q, origin), normal),
                               "UP_OVER": dot(d, up), "from_center": d}
        out[chart] = {
            "source": crossing["source"], "crossing_center": crossing["point"], "normal": normal,
            "ordered_corners": crossing["corners"], "controls": controls,
            "installed_crossing_receipt": crossing["receipt"], "JOINED_I": None, "actual_Tail": None,
            "first_eligible_receiving_face": None,
            "first_detached_Rail_incidence": next(
                (card["first_finite_faces"][0] for card in ledger[chart]["1"]["cards"].values()
                 if card["first_finite_faces"]), None),
        }
    return out


def detached_head_controls():
    witness = json.loads((ROOT / "cr293-water-table-native.json").read_text())["operands"]
    original = {
        "owner": "synthetic-A", "holding": "same synthetic /01", "file": "synthetic-I",
        "file_revision": "pre-draft revision", "occasion": "eligible onset",
        "phase": "first eligible Issuing", "frame": "original synthetic A basis",
        "first": "independent /01 FIRST", "touch": {"mode": "unmeasured-command", "offset": None},
    }
    keys = ("owner", "holding", "file", "file_revision", "occasion", "phase", "frame")

    def bind(standing, requested, trusted_sample, prior=None):
        if not all(requested.get(key) == standing[key] for key in keys):
            return "refused stale, foreign or wrong phase", prior
        if prior is not None:
            return "original directed pin", prior
        mark = requested["authored_mark"]
        if not mark.strip() or trusted_sample is None or not all(
            trusted_sample.get(key) == standing[key] for key in keys
        ) or trusted_sample.get("producer") != "fixture owner Wheel before pivot":
            return "authored text kept, directed HEAD NIL", None
        return "detached binding only", {
            **{key: standing[key] for key in keys}, "authored_mark": mark,
            "first": standing["first"], "touch": standing["touch"],
            "original": trusted_sample["original"], "unit": trusted_sample["unit"],
            "basis": [trusted_sample["unit"], [0, 1, 0], cross(trusted_sample["unit"], [0, 1, 0])],
        }

    request = {**original, "authored_mark": "I"}
    samples = [
        {**original, "producer": "fixture owner Wheel before pivot",
         "unit": witness[key]["direction_A"], "original": witness[key]["original"]}
        for key in ("heading_alpha", "heading_beta")
    ]
    alpha, beta = [bind(original, request, sample)[1] for sample in samples]
    assert alpha["unit"] != beta["unit"] and alpha["touch"] == beta["touch"]
    controls = {
        "alpha": ("detached binding only", alpha), "beta": ("detached binding only", beta),
        "no_sample": bind(original, request, None),
        "white_space": bind(original, {**request, "authored_mark": " "}, samples[0]),
        "camera_instead_of_Wheel": bind(original, request, {**samples[0], "producer": "Camera"}),
        "stale": bind(original, {**request, "file_revision": "older revision"}, samples[0]),
        "pause": bind(original, {**request, "phase": "paused"}, samples[0]),
        "foreign_owner": bind(original, {**request, "owner": "synthetic-B"}, samples[0]),
        "foreign_sample": bind(original, request, {**samples[0], "owner": "synthetic-B"}),
        "duplicate": bind(original, request, samples[0], alpha),
        "edit_same_occasion": bind(original, {**request, "authored_mark": "Í"}, samples[1], alpha),
        "later_wrap_and_reverse": bind(original, request, {**samples[0], "unit": scale(samples[0]["unit"], -1)}, alpha),
        "withhold_and_BACK": bind(original, {**request, "phase": "withhold/BACK"}, None, alpha),
    }
    assert all(controls[key][1] is None for key in
               ("no_sample", "white_space", "camera_instead_of_Wheel", "stale", "pause", "foreign_owner", "foreign_sample"))
    assert all(controls[key][1] == alpha for key in
               ("duplicate", "edit_same_occasion", "later_wrap_and_reverse", "withhold_and_BACK"))
    return {
        "standing": "Detached acceptance model. Injected Gallery vectors test equality and distinction only.",
        "native_directed_HEAD": None, "controls": controls,
    }


def scope_controls():
    return {
        "135_degrees": {
            "appointed": True, "physical_axis": None, "signed_origin": None, "signed_stops": None,
            "magnitude_controls": [
                {"trial": angle, "within_reference_magnitude": abs(angle) <= 135,
                 "installed_I_admitted": False}
                for angle in (0, 134.999, 135, 135.001, 270, 360)
            ],
        },
        "separate_dial_references": [{"degrees": degrees, "axis": None, "origin": None, "sign": None}
                                     for degrees in (270, 32)],
        "RE_STEPPING": {"eligible_direction": None, "candidate_forward": "withhold",
                        "reverse": "refuse election without the owning exact receiver and directed FIRST"},
        "WEDGING_and_Scissoring": {"forward_and_inverse": "prepared native +1 and −1 fold states",
                                   "loaded_motion": None},
        "paired_Tails": "A/B point transport only. B /05 owes its own directed FIRST and held Tail.",
        "eligible_squeeze": {"HERE": None, "OVER_ACROSS": None},
        "U13": {"civic_center": [15, 3, 0], "actual_ordered_Toes": None,
                "actual_angular_extent": None, "consequential_receipt": None},
    }


def relationing_comparisons(native):
    def carry(point, source, target):
        relative = sub(point, source["center"])
        result = target["center"]
        for source_axis, target_axis in zip(source["basis"], target["basis"]):
            result = add(result, scale(target_axis, dot(relative, source_axis)))
        return result

    records = {}
    for chart, binding in native["relationings"].items():
        assert len(binding["relations"]) == 16 and binding["mounting"] is None
        frames = {entry["id"]: entry for entry in binding["squares"]}
        positions = [item["point"] for item in native["cubical"][chart]["positions"]]
        assert len(positions) == 17
        rows = []
        for index, relation in enumerate(binding["relations"]):
            source, target = [frames[relation[key]] for key in ("from", "toward")]
            circuit = positions[index:index+2]
            for card in native["cards"]:
                rail = card["signed"][chart]["path"]
                carried = [carry(p, source, target) for p in rail]
                restored = [carry(p, target, source) for p in carried]
                inverse_error = max(math.dist(a, b) for a, b in zip(rail, restored))
                assert inverse_error < EPS
                assert abs(math.dist(*circuit) - 1) < EPS
                rows.append({
                    "relationing": [source["id"], target["id"]], "ordinal": card["ordinal"],
                    "rail_image": carried, "rail_image_gap": max(math.dist(a, b) for a, b in zip(rail, carried)),
                    "frame_inverse_residual": inverse_error, "circuit_address": index,
                    "circuit_endpoints": circuit, "circuit_extent": math.dist(*circuit),
                    "direct_forward_max_gap": max(math.dist(a, b) for a, b in zip(circuit, rail)),
                    "direct_reverse_max_gap": max(math.dist(a, b) for a, b in zip(circuit[::-1], rail)),
                    "circuit_vs_rail_extent_difference": math.dist(*circuit) - math.dist(*rail),
                })
        records[chart] = rows
    return records


def finite_section(native):
    samples = {}
    for chart, rows in native["section"].items():
        original = native["folds"][chart][1]
        normal = original["basis"][2]
        center = native["crossings"][chart]["point"]
        signed_up = [0, 1, 0] if chart == "A" else vec([0, 1, 0])
        samples[chart] = {}
        for row in rows:
            tip = row["upper_right"]["signed"]
            offset = sub(tip, center)
            depth = dot(normal, offset)
            laid_flat = sub(tip, scale(normal, depth))
            samples[chart][str(row["angle"])] = {
                "projected": laid_flat, "signed_depth": depth, "distance_to_FIVE": math.dist(center,tip),
                "UP_relative_to_FIVE": dot(offset, signed_up), "tip": tip,
            }
        plus, minus = [samples[chart][sign] for sign in ("90", "-90")]
        assert math.dist(plus["projected"], minus["projected"]) < EPS
        assert abs(plus["signed_depth"] - math.sqrt(8)) < EPS
        assert abs(minus["signed_depth"] + math.sqrt(8)) < EPS
    # Solve the detached positive moving corner's earlier world Y=0 crossing.
    base = native["folds"]["A"][1]
    v, n = base["basis"][1:]
    center = native["crossings"]["A"]["point"]
    lo, hi = 0.0, math.pi / 2
    for _ in range(60):
        mid = (lo+hi)/2
        height = center[1] + 2*math.cos(mid)*v[1] + math.sqrt(8)*math.sin(mid)*n[1]
        if height > 0:
            lo = mid
        else:
            hi = mid
    nearest = {}
    for chart, crossing in native["crossings"].items():
        target = crossing["point"]
        options = []
        for card in native["cards"]:
            start, end = card["signed"][chart]["path"]
            axis = sub(end, start)
            t = min(1, max(0, dot(sub(target, start), axis) / dot(axis, axis)))
            point = add(start, scale(axis, t))
            options.append({"ordinal": card["ordinal"], "parameter": t, "point": point,
                            "signed_delta": sub(point, target), "gap": math.dist(target, point)})
        nearest[chart] = min(options, key=lambda option: option["gap"])
    two = [3, 2.4, -1]
    return {"comparisons": samples, "nearest_filed_Rail_to_FIVE": nearest, "TWO_comparison": signed([two]),
            "FIVE_minus_TWO": sub(center, two),
            "unsupported_detached_corner_Y_zero_degrees": math.degrees((lo+hi)/2),
            "whole_COB_ground_clearance": None}


def register_csv(native, ledger, relationings):
    buffer = io.StringIO(newline="")
    writer = csv.writer(buffer, lineterminator="\n")
    writer.writerow(["chart", "cell", "side", "card", "ordinal", "rail interval", "entry", "exit",
                     "extent", "detached finite comparison at +1 degree", "nearest edge margin",
                     "compared face parameter", "inverse entry", "inverse exit", "current receiver",
                     "current owner", "adjacent refusal", "authority", "source square", "target square", "transported Rail entry",
                     "transported Rail exit", "frame inverse residual", "separate circuit interval address",
                     "circuit entry", "circuit exit", "circuit extent", "circuit minus Rail extent",
                     "circuit forward endpoint gap", "circuit reverse endpoint gap"])
    vector = lambda p: " ".join(f"{x:.12g}" for x in p)
    for chart, cell_index, ordinal in itertools.product(("A", "B"), range(16), range(10)):
        cell = native["folds"][chart][2]["cells"][cell_index]
        card = ledger[chart]["1"]["cards"][str(ordinal)]
        relation = relationings[chart][10*cell_index + ordinal]
        read = card["cells"][cell["id"]]
        near = min((item for item in read if "edge_margin" in item),
                   key=lambda item: abs(item["edge_margin"]), default={})
        writer.writerow([chart, cell["id"], cell["side"], card["card"], ordinal,
                         vector(card["interval"]), vector(card["path"][0]), vector(card["path"][1]),
                         f'{card["ordered_extent"]:.12g}', " | ".join(x["state"] for x in read),
                         near.get("edge_margin", "NIL"), near.get("parameter", "NIL"),
                         vector(card["inverse"][0]), vector(card["inverse"][1]), "NIL", "NIL",
                         "No separately authorized receiver in this exact source occurrence",
                         card["refused"], *relation["relationing"], vector(relation["rail_image"][0]),
                         vector(relation["rail_image"][1]), relation["frame_inverse_residual"],
                         relation["circuit_address"], vector(relation["circuit_endpoints"][0]),
                         vector(relation["circuit_endpoints"][1]), relation["circuit_extent"],
                         relation["circuit_vs_rail_extent_difference"], relation["direct_forward_max_gap"],
                         relation["direct_reverse_max_gap"]])
    return buffer.getvalue()


def main():
    cli = argparse.ArgumentParser()
    cli.add_argument("--capture", type=Path)
    cli.add_argument("--check", action="store_true")
    args = cli.parse_args()
    native = json.loads(args.capture.read_text().splitlines()[-1]) if args.capture else json.loads(DATA.read_text())["native"]
    ledger = trajectory(native)
    inherited = json.loads((ROOT / "cr293-eight-roomings.json").read_text())
    previous = {f"{row['chart']}/{row['ordinal']}": row["rail"] for row in inherited["native_nav_readbacks"]}
    for card in native["cards"]:
        for chart, row in card["signed"].items():
            assert row["cob_course"] is previous[f"{chart}/{card['ordinal']}"]["cob_course"] is None
    comparisons = relationing_comparisons(native)
    csv_text = register_csv(native, ledger, comparisons)
    for states in ledger.values():
        for reading in states.values():
            for card in reading["cards"].values():
                card.pop("cells")
    output = {
        "native": native, "transport": "C(x,y,z)=(x+3,z+5.02,.4−y), inverse (X−3,.4−Z,Y−5.02)",
        "arithmetic": arithmetic(native), "signed_Rail": ledger, "crossings": show_crossing(native, ledger),
        "retained_wobbling": inherited["native_prepared_contraption_and_wobbling"]["wobble"],
        "prior_raw_COB_Rail": previous, "limits": scope_controls(),
        "detached_head_boundary": detached_head_controls(),
        "signed_section": finite_section(native),
        "relationings_and_circuit": comparisons,
    }
    outputs = {DATA: json.dumps(output, indent=1, sort_keys=True) + "\n",
               REGISTER: csv_text}
    for path, content in outputs.items():
        if args.check:
            assert path.read_text() == content, path
        else:
            path.write_text(content)


if __name__ == "__main__":
    main()
