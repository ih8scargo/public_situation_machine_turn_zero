"""Read the exact Fourth source and a reproduced gobs_inaugural browser report."""

import json
import math
from pathlib import Path
import sys


def read(path):
    return json.loads(Path(path).read_bytes())


def sub(a, b):
    return [x - y for x, y in zip(a, b, strict=True)]


def dot(a, b):
    return sum(x * y for x, y in zip(a, b, strict=True))


def unit(v):
    return [x / math.hypot(*v) for x in v]


def half_turn(point, pivot, axis):
    d = sub(point, pivot)
    return [c + 2 * ax * dot(axis, d) - x for c, ax, x in zip(pivot, axis, d)]


def center(points):
    return [sum(column) / len(points) for column in zip(*points)]


def rim_margins(points, opening):
    origin, east, _, north = opening[:4]
    edges = [sub(east, origin), sub(north, origin)]
    spans = [math.hypot(*edge) for edge in edges]
    coords = [[dot(sub(point, origin), unit(edge)) for edge in edges] for point in points]
    return [min(min(row[i], spans[i] - row[i]) for row in coords) for i in range(2)]


def close(a, b):
    return math.isclose(a, b, rel_tol=0, abs_tol=1e-9)


atlas = Path("docs/architecture/inspectioning/one-working-machine")
interval = read(atlas / "return-interval.json")
composition = read(atlas / "composition.json")
comparison = next(item for item in composition["poses"] if item["id"] == "return-material")
base_g = next(item for item in composition["things"] if item["id"] == "letter-g")
g_marks = {"reference": base_g["paths"][0]}
orientation = []
for candidate, key in zip(interval["candidates"], ("human", "machine"), strict=True):
    first, boundary, last = (candidate["frames"][i] for i in (0, 4, -1))
    alternative = next(item for item in comparison["alternatives"] if item["id"] == key)
    mark = alternative["overrides"]["letter-g"]["paths"][0]
    g_marks[key] = mark
    end = last["across"]
    assert close(dot(last["base"], end), -1)
    orientation.append({
        "case": key,
        "hand": candidate["hand"],
        "ordered_toe_boundary": {"purchase": boundary["purchase"], "origin": boundary["point"]},
        "from": {"purchase": first["purchase"], "tangent": first["tangent"], "transverse": first["across"], "normal": first["normal"]},
        "toward": {"purchase": last["purchase"], "tangent": last["tangent"], "transverse": end, "normal": last["normal"]},
        "end_dot_unrolled_transverse": dot(last["base"], end),
        "end_roll_degrees": math.degrees(last["roll"]),
        "G_first_mark": mark[0],
    })
assert len({tuple(mark[0]) for mark in g_marks.values()}) == 3

report = read(sys.argv[1])
views = []
for v in report["viewports"]:
    r = v["acquiredRibbon"]
    prep = r["preparation"]
    cap = prep["leadingCap"]
    axis = unit(prep["frame"]["basis"][0])
    base = rim_margins(cap, prep["opening"])
    assert all(close(a, b) for a, b in zip(base, map(min, zip(*prep["capRimMargins"]))))
    centered = rim_margins([half_turn(p, center(cap), axis) for p in cap], prep["opening"])
    assert all(close(a, b) for a, b in zip(base, centered))
    toe_anchored = rim_margins([half_turn(p, prep["toe"], axis) for p in cap], prep["opening"])
    last = r["joints"][-1]
    foot = last["finiteFootingProbe"]
    probe_point = last["footing"]["receiving"]
    receiver = foot["receiver"]
    local = [dot(sub(probe_point, receiver["center"]), axis) for axis in receiver["basis"]]
    clearance = [s - abs(x) for s, x in zip(receiver["halfSpans"], local)]
    assert all(close(a, b) for a, b in zip(clearance, foot["clearances"]))
    views.append({
        "viewport": [v["width"], v["height"]],
        "bearing_degrees": r["bearing"],
        "head": r["binding"]["authoredHead"],
        "section_id": r["source"]["id"],
        "developed_interval": r["binding"]["developedInterval"],
        "toe_depth_and_offset": [prep["toeNormalDepth"], prep["toeOffset"]],
        "cap_rim_margins": base,
        "cap_centered_half_turn_margins": centered,
        "cap_toe_pivot_half_turn_margins": toe_anchored,
        "foot_probe_local": local,
        "foot_probe_half_spans": receiver["halfSpans"],
        "foot_probe_margins": clearance,
        "max_section_inverse_residual": max(
            s["inverseResidual"] for j in r["joints"] for s in j["sectionReadings"]
        ),
        "authenticated_return": v["authenticatedReturnSameReceipt"],
    })

print(json.dumps({
    "build": report["build"],
    "archived_orientation": orientation,
    "reference_G_first_mark": g_marks["reference"][0],
    "reciprocal_G_material_geometry": "The archived readback alternative changes view without any Thing override.",
    "views": views,
}, indent=2, ensure_ascii=False))
