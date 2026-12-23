"""Compare the exact native readback with the filed Workshop and transverse references."""
import json
import math
from pathlib import Path
import re
import subprocess
import sys

import numpy as np

PRIOR = "a358a0094f111db451b684bff080e6a872a6d625"
ROOT = "docs/engineering/hardening-appliance-hallway/one-appliance"
ROTATION = np.array([[1, 0, 0], [0, 0, 1], [0, -1, 0]])
SHIFT = np.array([3, 5.02, .4])


def git_file(checkout, rev, path):
    return subprocess.check_output(["git", "-C", checkout, "show", f"{rev}:{path}"], text=True)


def point_to_bar(point, ends):
    start, last = map(np.array, ends)
    step = last - start
    t = float((point - start) @ step / (step @ step))
    return t, float(np.linalg.norm(start + np.clip(t, 0, 1) * step - point))


def finite_pair(first, second):
    a, b = map(np.array, first)
    c, d = map(np.array, second)
    u, v = b - a, d - c
    matrix = np.column_stack((u, -v))
    x = np.linalg.lstsq(matrix, c - a, rcond=None)[0]
    distances = []
    if np.all((x >= 0) & (x <= 1)):
        distances.append(np.linalg.norm(a + u*x[0] - c - v*x[1]))
    distances.extend(point_to_bar(p, second)[1] for p in (a, b))
    distances.extend(point_to_bar(p, first)[1] for p in (c, d))
    return float(min(distances))


def signed_positions(raw):
    results = []
    for owner in raw["owners"]:
        charts = []
        for read in owner["charts"]:
            head, tail = (np.array(i["reference"]) for i in read["interim"])
            bars = {"registered": read["bar"]["endpoints"], "working": read["bar"]["working"]["endpoints"]}
            match = {}
            for name, line in bars.items():
                match[name] = dict(head=point_to_bar(head, line), tail=point_to_bar(tail, line),
                                   segment_minimum=finite_pair((head, tail), line))
            assert all(row["segment_minimum"] > 0 for row in match.values())
            assert math.isclose(finite_pair(*bars.values()), 1.3, abs_tol=1e-12)
            charts.append(dict(chart=read["chart"], bar_clearances=match,
                               entry=read["letter"]["geometry"]["projection"],
                               prefix_bar_gap=read["finite_prefix_bar"]["nearest"]["residual"],
                               letter_return_residual=read["letter"]["geometry"]["inverse_residual"],
                               letter_order_count=sum(map(len, read["letter"]["geometry"]["ordered_source"])),
                               hip_vertex=read["hip"]["sections"][0]["incidence"]["point"],
                               medium_in_plane_extent=read["medium"]["extent"],
                               binding=None))
        for name in ("registered", "working"):
            for key in ("head", "tail", "segment_minimum"):
                assert np.allclose(charts[0]["bar_clearances"][name][key], charts[1]["bar_clearances"][name][key])
        results.append(dict(owner=owner["owner"], charts=charts, stop=owner["stop"],
                            hailing=owner["hailing"], turn=owner["turn"], marks=owner["marks"],
                            file_exact=owner["same_owner_file_exact"], twist=owner["twist"]))
    return results


def source_controls(checkout, raw):
    json_at = lambda p: json.loads(git_file(checkout, PRIOR, f"{ROOT}/{p}/native.json"))
    offsets = []
    for row in json_at("roundabout-relief")["geometry"]["signed_offsets"]:
        a, b = np.array(row["six_anchor_a"]), np.array(row["four_roof_a"])
        delta = b - a
        assert np.allclose(ROTATION @ delta, row["delta_b"])
        assert math.isclose(np.linalg.norm(delta), math.sqrt(2))
        forward, back = row["pinned_wall_forward"], row["pinned_wall_reverse"]
        assert math.isclose(forward["parameter"] + back["parameter"], 1)
        assert np.allclose(forward["point"], back["point"])
        assert not forward["inside"] and not back["inside"]
        assert not any(hit["inside"] for hit in row["lower_ninth_fixed_eye"])
        offsets.append(row)
    trans = json_at("conjoint-surfacing")["transverse"]
    here, stage = [np.array(trans["sections"][key]["axes_a"]) for key in ("here", "staging")]
    raw_angle = lambda axis, x, y: math.degrees(math.atan2(axis @ np.cross(x, y), x @ y))
    assert math.isclose(raw_angle(here[0], here[1], stage[1]), 135)
    assert math.isclose(raw_angle(here[0], stage[1], here[1]), -135)
    cuts = trans["cut_at_a_x3_b_x6"]
    upper, lower = [np.diff(np.array([point["a"] for point in cuts[key]]), axis=0)[0]
                    for key in ("seated_upper", "seated_lower")]
    assert math.isclose(abs(raw_angle(here[0], upper, lower)), 180)
    t0, t1 = [[np.array(x["points"]) for x in row] for row in raw["triangles"]]
    assert np.allclose(t0[1], t1[1]) and np.allclose(t0[0][[0, 2, 3]], t1[0][[0, 2, 3]])
    assert np.allclose(np.linalg.norm(np.diff(t0[0], axis=0), axis=1),
                       np.linalg.norm(np.diff(t1[0], axis=0), axis=1))
    assert math.isclose(np.linalg.norm(t0[0][0]-t0[0][2]), 6*math.sqrt(2))
    # Compare independent reference choices using existing source displacement;
    # do not substitute a virtual reference for the native owner locality.
    seat, table = map(np.array, raw["regard_pose"]["neutral"]["points"])
    up = np.array([0, 1, 0])
    base = np.stack([seat, table])
    seat_only = np.stack([seat + up, table])
    table_only = np.stack([seat, table + up])
    assert np.array_equal(seat_only[1], base[1]) and np.array_equal(table_only[0], base[0])
    assert np.allclose(np.array(raw["regard_pose"]["moved"]["inverse"]), base)
    display = git_file(checkout, raw["build"], "assets/js/workshop/inspection.js")
    bitmap = json.loads("[" + re.search(r"\bE:\[([^]]+)\]", display)[1].replace("'", '"') + "]")
    return dict(offsets=offsets, wedge={"projectioning": 135, "reverse": -135, "regarding": 180},
                triangle_diagonal=6*math.sqrt(2), triangle_sides_retain_length=True,
                E_display_bitmap=bitmap, E_has_live_ordinary_registration=False,
                references=dict(baseline=base.tolist(),seat_only=seat_only.tolist(),table_only=table_only.tolist()))


if __name__ == "__main__":
    raw = json.loads(Path(sys.argv[1]).read_text())
    result = dict(build=raw["build"], exact_rows=raw["exact_rows"], owners=signed_positions(raw),
                  source_controls=source_controls(sys.argv[2], raw))
    print(json.dumps(result, indent=2))
