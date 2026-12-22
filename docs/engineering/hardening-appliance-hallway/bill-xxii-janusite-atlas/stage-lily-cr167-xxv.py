"""Recover filed CR-167 comparison geometry without inventing a same-occurrence binding."""
import argparse
import json
from math import atan2, cos, degrees, radians, sin, sqrt
from pathlib import Path

TOL = 1e-9


def add(a, b):
    return tuple(x + y for x, y in zip(a, b, strict=True))


def sub(a, b):
    return tuple(x - y for x, y in zip(a, b, strict=True))


def mul(a, k):
    return tuple(x * k for x in a)


def dot(a, b):
    return sum(x * y for x, y in zip(a, b, strict=True))


def cross(a, b):
    x, y, z = a
    i, j, k = b
    return y * k - z * j, z * i - x * k, x * j - y * i


def norm(a):
    return sqrt(dot(a, a))


def unit(a):
    length = norm(a)
    if length < TOL:
        raise ValueError("singular direction")
    return mul(a, 1 / length)


def sign(p):
    x, y, z = p
    return x + 3, z + 5.02, .4 - y


def from_b(p):
    x, y, z = p
    return x - 3, .4 - z, y - 5.02


def rotate(v, axis, angle):
    turn = radians(angle)
    return add(add(mul(v, cos(turn)), mul(cross(axis, v), sin(turn))),
               mul(axis, dot(v, axis) * (1 - cos(turn))))


def incidence(origin, direction, corners):
    corner, right, _, top = corners
    edge_u, edge_v = sub(right, corner), sub(top, corner)
    normal = unit(cross(edge_u, edge_v))
    signed = dot(direction, normal)
    if abs(signed) < TOL:
        raise ValueError("ray parallel to receiver")
    t = dot(sub(corner, origin), normal) / signed
    point = add(origin, mul(direction, t))
    r = sub(point, corner)
    uu, uv, vv = dot(edge_u, edge_u), dot(edge_u, edge_v), dot(edge_v, edge_v)
    u, v = dot(r, edge_u), dot(r, edge_v)
    det = uu * vv - uv ** 2
    s, q = (vv * u - uv * v) / det, (uu * v - uv * u) / det
    margin = min(s * sqrt(uu), (1 - s) * sqrt(uu), q * sqrt(vv), (1 - q) * sqrt(vv))
    return {"t": t, "point": point, "uv": [s, q], "edge_margin": margin,
            "hit": t >= 0 and margin >= -TOL}


def refusal(action):
    try:
        action()
    except ValueError as error:
        return str(error)
    raise AssertionError("adverse control accepted")


def gallery(native):
    a, b = (native["views"][chart]["gallery"] for chart in ("A", "B"))
    compared = []
    errors = []
    for authority, row, reciprocal in zip(native["doors"], a["doors"], b["doors"], strict=True):
        assert authority["id"] == row["id"] == reciprocal["id"]
        start, target = authority["source_bearing"], authority["bearing"]
        axis = authority["signed_axis"]
        angle = degrees(atan2(dot(axis, cross(start, target)), dot(start, target)))
        assert abs(angle - authority["degrees"]) < TOL
        errors.extend([norm(sub(rotate(start, axis, angle), target)),
                       norm(sub(rotate(target, axis, authority["inverse_degrees"]), start))])
        forward = row["from_here"]
        for before, after in zip(forward, reciprocal["from_here"], strict=True):
            errors.append(norm(sub(before, from_b(after))))
        assert row["toward_here"] == forward[::-1]
        hit = incidence(forward[0], target, row["jamb"])
        errors.append(norm(sub(hit["point"], forward[-1])))
        assert hit["hit"]
        compared.append({"rooming": row["id"], "bearing": target, "yaw_degrees": angle,
                         "floor": row["floor"], "jamb": row["jamb"], "jamb_hit": hit,
                         "first_pocketing": forward[1], "mounted": authority["mounted"]})
    ordered = [(-door["yaw_degrees"]) % 360 for door in compared] + [360.0]
    gaps = [b - a for a, b in zip(ordered[:-1], ordered[1:], strict=True)]
    assert abs(sum(gaps) - 360) < TOL and max(gaps) - min(gaps) > 1
    assert max(errors) < TOL
    target = compared[0]["bearing"]
    wrong = incidence(a["doors"][0]["from_here"][0], target, a["doors"][1]["jamb"])
    assert not wrong["hit"]
    selected, other = native["views"]["A"]["prepared_two"], native["views"]["A"]["second_pocket"]
    assert norm(sub(compared[0]["first_pocketing"], selected["point"])) < TOL
    assert selected["source"] != other["source"]
    assert native["views"]["A"]["mounted_stage"] is None
    return {"roomings": compared, "yaw_gaps": gaps, "max_inverse_residual": max(errors),
            "wrong_rooming_jamb": wrong, "pocketing": selected, "separately_elected_guard_pocket": other,
            "pocket_to_jamb_gap": norm(sub(compared[0]["jamb_hit"]["point"], selected["point"])),
            "stage_mounted_transfer": None}


def apertures(native):
    views = native["views"]
    output = {}
    for chart in ("A", "B"):
        chart_data = views[chart]
        eye = chart_data["bodily_ray"]
        cuts = {}
        for name in ("wall", "literal_near", "ninth_near", "ninth_far"):
            face = chart_data["aperture"][name]
            hit = incidence(eye["origin"], eye["direction"], face["corners"])
            reverse = incidence(hit["point"], mul(eye["direction"], -1), face["corners"])
            native_hit = face["eye_cut"]
            assert norm(sub(native_hit["point"], hit["point"])) < TOL
            assert norm(sub(hit["point"], reverse["point"])) < TOL and abs(reverse["t"]) < TOL
            assert hit["hit"] == native_hit["inside"]
            cuts[name] = {**hit, "source": face["source"]}
        output[chart] = cuts
    for name, a in output["A"].items():
        assert norm(sub(from_b(output["B"][name]["point"]), a["point"])) < TOL
    face = views["A"]["aperture"]["ninth_near"]["corners"]
    singular = refusal(lambda: incidence(face[0], (0, 0, 1), [face[0], face[0], face[2], face[3]]))
    state = views["A"]["aperture"]["wall_to_near"]
    assert state["supported_transform"] is None
    return {"cuts": output, "singular": singular, "wall_vs_literal": state,
            "wall_to_literal_center_gap": norm(state["center_delta"])}


def lily(native):
    historic = native["heritage_lily"]
    a, b = (native["views"][chart]["groundward"]["lily"] for chart in ("A", "B"))
    assert historic["mapping"] is None and a["transport_to_historical_pads"] is None
    errors = []
    for index, interval in enumerate(historic["intervals"]):
        vector = sub(interval["toward"], interval["from"])
        errors.extend([norm(sub(vector, interval["delta"])),
                       norm(add(vector, interval["return"])),
                       abs(norm(vector) - interval["chord"])])
        start, end = interval["addresses"]
        assert [end, start] == interval["reverse_addresses"]
        for point, reciprocal in zip(a["intervals"][index], b["intervals"][index], strict=True):
            errors.append(norm(sub(point, from_b(reciprocal))))
    assert max(errors) < TOL
    p, q = a["lily_points"]
    paired_words = ["FOUR", "THREE", "THREE", "FOUR"]
    return {"historical_intervals": historic["intervals"], "historical_to_civic_transport": None,
            "historical_vectors_dot": dot(*(unit(row["delta"]) for row in historic["intervals"])),
            "appointed_pair_dot": dot(unit(p["pointing"]), unit(q["pointing"])),
            "opposed_control_dot": dot(unit(p["pointing"]), mul(unit(q["pointing"]), -1)),
            "ordered_pad_gap": norm(sub(p["point"], q["point"])),
            "civic_pads": [p, q], "maximum_residual": max(errors),
            "spoken_order_each_here": paired_words,
            "reverse_is_same_word_order": paired_words == paired_words[::-1],
            "proposed_numeric_subdivisions": [0.28, 0.28, 0.14, 0.14, 7, 2],
            "sqrt8_arithmetic": sqrt(8), "physical_subdivision_binding": None}


def bar(native):
    filed = native["bar"]
    seam = filed["axis"]
    axis = unit(sub(seam[1], seam[0]))
    center = mul(add(*seam), .5)
    rows = []
    errors = []
    for pose in filed["poses"]:
        for raw, presented, inverse in zip(filed["initial_face"], pose["points"], pose["inverse"], strict=True):
            recovered = add(center, rotate(sub(presented, pose["grip"]), axis, -pose["fold"]))
            errors.extend([norm(sub(raw, recovered)), norm(sub(raw, inverse))])
        rows.append({"station": pose["station"], "fold": pose["fold"], "grip": pose["grip"]})
    left, right = filed["split"]["stations"]
    assert (left, right) == (-1, 1)
    common, differential = (left + right) / 2, (right - left) / 2
    assert (common - differential, common + differential) == (left, right)
    assert max(errors) < TOL
    counterexample = max(norm(sub(a, b))
                         for a, b in zip(filed["split"]["corners"], filed["equal"]["corners"], strict=True))
    assert counterexample > .1
    assert filed["pretend_pair"]["elected"] is None
    return {"source": filed["source"], "axis": seam, "native_contacts": filed["native"],
            "poses": rows, "maximum_inverse_residual": max(errors),
            "common_differential": [common, differential], "exchanged": [common, -differential],
            "split_vs_equal_gap": counterexample, "split_corners": filed["split"]["corners"],
            "paired_line_elected": None, "native_refusal": filed["pretend_pair"]["refusal"]}


def box_intersection(points, bounds):
    low, high = bounds
    for a, b in zip(points[:-1], points[1:], strict=True):
        t_min, t_max = 0, 1
        for source, target, lo, hi in zip(a, b, low, high, strict=True):
            delta = target - source
            if abs(delta) < TOL:
                if not lo <= source <= hi:
                    break
            else:
                entrance, exit_ = sorted(((lo - source) / delta, (hi - source) / delta))
                t_min, t_max = max(entrance, t_min), min(exit_, t_max)
                if t_min > t_max:
                    break
        else:
            return {"t": t_min, "point": add(a, mul(sub(b, a), t_min))}
    return None


def paths_and_guide(native):
    seat = native["floor_source"]["stock"]["cb:seat"]["bounds"]
    seat_back = native["floor_source"]["stock"]["cb:seat-back"]["bounds"]
    paths = {row["id"]: row["points"] for row in native["workshop"]["sections"]}
    selected = {"UNDER": paths["under-curve"], "UP": paths["gallery-departure"],
                "UPPER_LOOP": paths["upper-loop"], "SIDE_RETURN": paths["around-course"]}
    courses = {}
    for name, points in selected.items():
        forward = sum(norm(sub(b, a)) for a, b in zip(points[:-1], points[1:], strict=True))
        reverse = sum(norm(sub(b, a)) for a, b in zip(points[:0:-1], points[-2::-1], strict=True))
        assert abs(forward - reverse) < TOL
        ranges = [[min(p[i] for p in points), max(p[i] for p in points)] for i in range(3)]
        courses[name] = {"points": points, "developed": forward, "ranges": ranges,
                         "seat_cut": box_intersection(points, seat),
                         "seat_back_cut": box_intersection(points, seat_back)}
    a = native["views"]["A"]
    workshop_normal = a["shared_workshop_guide"]["frame"]["normal"]
    ray = a["bodily_ray"]["direction"]
    up = (0, 1, 0)
    whole_candidate = unit(cross(up, ray))
    guide = {"Ray_to_Groundward_Up_degrees": degrees(atan2(norm(cross(ray, up)), dot(ray, up))),
             "section_comparison_normal": whole_candidate, "specimen_normal": workshop_normal,
             "specimen_vs_section_degrees": degrees(atan2(norm(cross(whole_candidate, workshop_normal)),
                                                         dot(whole_candidate, workshop_normal))),
             "upper_gallery_loop": native["workshop"]["upper_loop"],
             "same_occurrence_mount": a["shared_workshop_guide"]["mounting"]}
    return {"courses": courses, "guide": guide, "registered_bodily_ground": native["seats"],
            "perch": native["readable_perch"], "hips": a["groundward"]["hips"],
            "registered_workshop_join": native["workshop"]["actual_join"]}


def inscription():
    titles = ("THIS ONE MACHINE FOR EVERY ONE", "THIS ONE MACHINE FOUR EVERY ONE",
              "THIS ONE MACHINE FOR EVERYONE")
    rows = []
    for title in titles:
        sizes = [len(word) for word in title.split()]
        letters = "".join(title.split())
        middle = len(letters) // 2
        center = letters[middle:middle + 1] if len(letters) % 2 else letters[middle - 1:middle + 1]
        rows.append({"print": title, "word_lengths": sizes, "letters": len(letters), "center": center})
    assert [row["letters"] for row in rows] == [25, 26, 25]
    assert [row["center"] for row in rows] == ["N", "NE", "N"]
    return rows


def connected(native, replay, lesson):
    assert native["build"] == replay["build"] == lesson["build"]
    packet = native["views"]["A"]["connected_stage"]
    b = native["views"]["B"]["connected_stage"]
    for a_door, b_door in zip(packet["stage"]["doors"], b["stage"]["doors"], strict=True):
        assert a_door["id"] == b_door["id"] and a_door["sector"] == b_door["sector"]
        for x, y in zip(a_door["jamb"], b_door["jamb"], strict=True):
            assert norm(sub(x, from_b(y))) < TOL
    assert packet["computers"]["real_real"]["point"] is None
    assert packet["stage"]["mounted_pocket"] is None and packet["reciprocal"]["actual_binding"] is None
    face = packet["opening"]["near"]
    eye = native["views"]["A"]["bodily_ray"]
    cut = incidence(eye["origin"], eye["direction"], face)
    assert not cut["hit"] and abs(cut["t"] - packet["opening"]["eye"]["finite"]["parameter"]) < TOL
    old = native["views"]["A"]["shared_workshop_guide"]["frame"]
    old_plane = unit(cross(old["tangent"], old["transverse"]))
    near_normal = packet["opening"]["normal"]
    angle = degrees(atan2(norm(cross(old_plane, near_normal)), dot(old_plane, near_normal)))
    assert abs(angle - packet["guide"]["historical_comparison_angle"]) < TOL
    routes = {}
    for name, route in packet["courses"].items():
        path = route["path"]
        length = sum(norm(sub(y, x)) for x, y in zip(path[:-1], path[1:], strict=True))
        assert abs(length - route["length"]) < TOL and route["occupied"] is None
        hits = []
        for order, (start, end) in enumerate(zip(path[:-1], path[1:], strict=True)):
            for office in ("near", "far"):
                try:
                    hit = incidence(start, sub(end, start), packet["opening"][office])
                except ValueError:
                    continue
                if 0 <= hit["t"] <= 1:
                    hits.append({"segment": order, "face": office, **hit})
        assert len(hits) == len(route["crossings"])
        for observed, filed in zip(hits, route["crossings"], strict=True):
            assert norm(sub(observed["point"], filed["point"])) < TOL
            assert observed["hit"] == (filed["result"] == "hit")
        routes[name] = {"developed": length, "cuts": hits}
    assert lesson["lessons"]["bothRetained"]
    replayed = []
    for row in replay["retained"]:
        assert row["exactReturnAndReload"] and row["incrementalDebit"] == 0
        assert row["stagePlate"]["lilyPlate"] and row["stagePlate"]["studentPlate"]
        replayed.append({"chart": row["first"], "marks": row["marks"]})
    assert replayed == [{"chart": "B", "marks": 17}, {"chart": "A", "marks": 31}]
    return {"build": native["build"], "near_eye": cut, "historical_loop_to_near_normal_angle": angle,
            "routes": routes, "historical_inter_interval_gap": packet["reciprocal"]["gap"],
            "stage_placement": None, "pad_bar_material_binding": None,
            "retained_exact_replay": replayed, "connected_same_source_lesson_retained": True}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("native", "guarded", "ordinary", "output"):
        parser.add_argument(name, type=Path)
    parser.add_argument("--touch", type=Path)
    parser.add_argument("--lesson", type=Path)
    parser.add_argument("--marble", nargs=2, type=Path)
    parser.add_argument("--connected", nargs=3, type=Path)
    args = parser.parse_args()
    n, g, o = [json.loads(p.read_text()) for p in (args.native, args.guarded, args.ordinary)]
    assert n["build"] == g["build"] == o["build"]
    trace = g["result"]["trace"]
    assert g["result"]["turn"] == 1 and g["result"]["marks"]["count"] == 31
    assert g["otherOwnerRemainedAtEnteringStanding"]
    marks = g["result"]["marks"]["marks"]
    assert len({mark["identity"] for mark in marks}) == len(marks)
    lanes = [{"chart": row["first"], "marks": row["marks"], "reciprocal_debit": row["incrementalDebit"],
              "return_and_reload": row["exactReturnAndReload"]} for row in o["retained"]]
    assert [(row["chart"], row["marks"]) for row in lanes] == [("B", 17), ("A", 31)]
    assert all(row["reciprocal_debit"] == 0 and row["return_and_reload"] for row in lanes)
    browser = {}
    if args.touch:
        touch = json.loads(args.touch.read_text())
        assert touch["build"] == n["build"] and touch["otherOwnerRemainedAtEnteringStanding"]
        assert touch["result"]["turn"] == 1 and touch["result"]["marks"]["count"] == 31
        browser["touch"] = {"separate_synthetic_owner": True, "refused_upward": True,
                            "confirmed_downward_turn": 1, "marks": 31}
    if args.lesson:
        lesson = json.loads(args.lesson.read_text())
        assert lesson["build"] == n["build"] and lesson["sameAppointedSourceAndPocketing"]
        assert lesson["noStandingChange"] and lesson["ordinaryReturnClearsSelectionAndFocus"]
        browser["lesson"] = lesson
    if args.marble:
        browser["marble"] = []
        for path, saved in zip(args.marble, (True, False), strict=True):
            lanes = json.loads(path.read_text())
            assert lanes["build"] == n["build"] and lanes["savedTwo"] == saved
            assert lanes["wrongRecipientRefused"] and lanes["withdrawnSelectionRefused"] and lanes["exactReload"]
            assert all(case["exactReturn"] and case["repeatNoReceipt"] for case in lanes["evidence"])
            browser["marble"].append({"saved_two": saved, "exact_reload": True,
                                      "wrong_recipient_and_withdrawal_refused": True,
                                      "methods": [case["method"] for case in lanes["evidence"]]})
    result = {"build": n["build"], "gallery": gallery(n), "near": apertures(n), "lily": lily(n),
              "bar": bar(n), "routes": paths_and_guide(n), "inscriptions": inscription(),
              "native_gate": n["gate"], "guarded": {
                  "count": len(marks), "synthetic_turn": g["result"]["turn"],
                  "other_owner_at_entering_standing": g["otherOwnerRemainedAtEnteringStanding"],
                  "trace_steps": len(trace), "address": g["result"]["address"],
                  "signed_selected_plane": g["result"]["signedCorners"],
                  "file_scope": g["result"]["marks"]["source"]["descriptor"]["scope"],
              }, "ordinary": lanes, "additional_browser": browser}
    if args.connected:
        result["connected"] = connected(*(json.loads(p.read_text()) for p in args.connected))
    args.output.write_text(json.dumps(result, indent=2) + "\n")


if __name__ == "__main__":
    main()
