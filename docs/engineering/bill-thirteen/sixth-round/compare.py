"""Recompute Crossing distances from a Fifth browser capture."""
import json
import math
import sys


def minus(a, b):
    return [x - y for x, y in zip(a, b, strict=True)]


def cross(a, b):
    x, y, z = a
    u, v, w = b
    return [y * w - z * v, z * u - x * w, x * v - y * u]


with open(sys.argv[1], encoding="utf-8") as source:
    capture = json.load(source)

rows = []
for viewport in capture["viewports"]:
    ribbon = viewport["acquiredRibbon"]
    reading = ribbon["fifthReading"]
    crossing = reading["crossing"]
    center = crossing["center"]
    terminal = ribbon["tail"]["current"]["point"]
    pin = math.dist(center, terminal)
    assert math.isclose(pin, crossing["pinResidual"], abs_tol=1e-12)
    row = {"viewport": [viewport["width"], viewport["height"]], "terminal": terminal,
           "crossing": center, "terminal_distance": pin, "rays": {}}
    for name in ("eye", "projection"):
        ray = crossing[name]
        offset = minus(center, ray["origin"])
        unit = ray["direction"]
        assert math.isclose(math.hypot(*unit), 1, abs_tol=1e-12)
        miss = math.hypot(*cross(offset, unit))
        forward = math.fsum(a * b for a, b in zip(offset, unit, strict=True))
        assert math.isclose(miss, ray["centerResidual"], abs_tol=1e-12)
        assert math.isclose(forward, ray["forward"], abs_tol=1e-12)
        row["rays"][name] = {"distance": miss, "forward": forward, "plane_hit": ray["finite"]}
    row["centerline_hits"] = len(crossing["materialHits"])
    row["edge_hits"] = sum(map(len, crossing["materialEdgeHits"]))
    row["chart_inverse"] = reading["roundTrip"]
    row["gauge"] = {"available": reading["range"], "entered": reading["elected"]}
    assert row["centerline_hits"] == row["edge_hits"] == 0
    assert row["chart_inverse"] < 1e-12
    assert math.isclose(2 * reading["elected"], reading["range"], abs_tol=1e-12)
    rows.append(row)

print(json.dumps({"build": capture.get("build"), "courses": rows}, indent=2))
