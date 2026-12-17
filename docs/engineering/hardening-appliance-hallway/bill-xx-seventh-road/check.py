"""Check the filed Road using an independent bounded two-parameter minimization."""
import argparse
import json
import math
from pathlib import Path


def add(x, y):
    return [a + b for a, b in zip(x, y)]


def sub(x, y):
    return [a - b for a, b in zip(x, y)]


def scale(x, r):
    return [r * a for a in x]


def dot(x, y):
    return sum(a * b for a, b in zip(x, y))


def norm(x):
    return math.sqrt(dot(x, x))


def cross(x, y):
    return [x[1] * y[2] - x[2] * y[1], x[2] * y[0] - x[0] * y[2], x[0] * y[1] - x[1] * y[0]]


def clamp(x):
    return min(1, max(0, x))


def nearest(p, q, a, b):
    """Evaluate the rectangle's four edges and its interior stationary point."""
    u, v, w = sub(q, p), sub(b, a), sub(p, a)
    uu, uv, vv = dot(u, u), dot(u, v), dot(v, v)
    uw, vw = dot(u, w), dot(v, w)
    trial = [(0, clamp(vw / vv)), (1, clamp((vw + uv) / vv))]
    if uu == 0:
        trial.append((0, 0))
    else:
        trial.extend([(clamp(-uw / uu), 0), (clamp((uv - uw) / uu), 1)])
    determinant = uu * vv - uv * uv
    if determinant > 1.0e-14 * uu * vv:
        t, s = (uv * vw - vv * uw) / determinant, (uu * vw - uv * uw) / determinant
        if 0 <= t <= 1 and 0 <= s <= 1:
            trial.append((t, s))
    return min((norm(sub(add(p, scale(u, t)), add(a, scale(v, s)))), t, s) for t, s in trial)


def hits(path, corners):
    a, b, _, d = corners
    u, v = sub(b, a), sub(d, a)
    normal = cross(u, v)
    normal = scale(normal, 1 / norm(normal))
    found = []
    for i, (p, q) in enumerate(zip(path, path[1:])):
        direction = sub(q, p)
        signed = dot(normal, direction)
        if abs(signed) <= 1.0e-9:
            continue
        t = dot(sub(a, p), normal) / signed
        point = add(p, scale(direction, t))
        offset = sub(point, a)
        coordinates = [dot(offset, u) / dot(u, u), dot(offset, v) / dot(v, v)]
        if -1.0e-9 <= t <= 1 + 1.0e-9 and all(1.0e-9 < x < 1 - 1.0e-9 for x in coordinates):
            found.append({"segment": i, "parameter": t, "uv": coordinates, "point": point, "signed": signed})
    return found


def check(row, chart):
    def sign(point):
        delta = sub(point, chart["native"])
        return [
            chart["table"][i] + sum(t * axis[i] for t, axis in zip(delta, chart["basis"]))
            for i in range(3)
        ]

    path = row["road_path"]
    corners = row["opening_corners"]
    output = {}
    for name in ("seam", "bar"):
        edges = row[f"{name}_edges"]
        result = min(
            (distance, index, t, s)
            for index, (p, q) in enumerate(zip(path, path[1:]))
            for distance, t, s in [nearest(p, q, *edges)]
        )
        distance, i, t, s = result
        assert distance > 0
        assert math.isclose(distance, row[name]["nearest"]["residual"], abs_tol=1e-9)
        assert math.isclose(distance, row[f"b_{name}"]["nearest"]["residual"], abs_tol=1e-9)
        output[name] = {"distance": distance, "road_segment": i, "road_t": t, "guide_s": s}

    opening = hits(path, corners)
    reciprocal = hits(list(map(sign, path)), list(map(sign, corners)))
    expected = row["opening"]
    assert len(opening) == len(reciprocal) == len(expected) == len(row["b_opening"]) == 1
    a, b = opening[0], reciprocal[0]
    assert a["segment"] == expected[0]["segment"] == b["segment"]
    assert abs(a["parameter"] - 1) < 1.0e-9
    assert abs(b["parameter"] - 1) < 1.0e-9
    assert norm(sub(sign(a["point"]), b["point"])) < 1.0e-9
    assert row["exact_needle_retained"] and row["complete_tail_preserved"] and row["changed_head"]
    assert row["carried"] == 0 and row["staged"] == 0.2
    assert all(value is None for value in row["issued"].values())
    return {"station": row["station"], **output, "opening_A": a, "opening_B": b, "issued": row["issued"]}


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("inputs", type=Path)
    parser.add_argument("chart_file", type=Path)
    args = parser.parse_args()
    source = json.loads(args.inputs.read_text())
    chart = json.loads(args.chart_file.read_text())["chart"]
    assert source["elected"]["same_needle_reference"]
    assert source["elected"]["prior_pin_preserved"]
    rows = [check(row, chart) for row in source["continued"]]
    assert [row["station"] for row in rows] == [-1, 1]
    print(json.dumps({"continued": rows, "separate_election": source["elected"]}, indent=2))


if __name__ == "__main__":
    main()
