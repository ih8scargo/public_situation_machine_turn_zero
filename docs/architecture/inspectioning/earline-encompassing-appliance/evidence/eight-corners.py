#!/usr/bin/env python3
"""Recalculate signed ray/rectangle intersections from exact published operands."""
from math import dist
from operator import sub
import json
import subprocess

HALL = "docs/engineering/hardening-appliance-hallway"
GAUGE = "e9c17c814b545384e4ae55fbd54d45a620de0997"
CORNERS = "bb26e6f9cee549fc21b832e7a869f404df358575"


def source(ref, path):
    return json.loads(subprocess.check_output(["git", "show", f"{ref}:{HALL}/{path}"]))


def minus(a, b):
    return list(map(sub, a, b))


def dot(a, b):
    return sum(x * y for x, y in zip(a, b, strict=True))


def cross(a, b):
    return [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]]


def intersect(corners, side, start, through):
    origin, across, _, up = corners[side]
    u = minus(across, origin)
    v = minus(up, origin)
    normal = cross(u, v)
    ray = minus(through, start)
    divisor = dot(normal, ray)
    if abs(divisor) < 1e-12:
        return {"parallel": True}
    t = dot(normal, minus(origin, start)) / divisor
    point = [x + t * y for x, y in zip(start, ray, strict=True)]
    displacement = minus(point, origin)
    uu, vv, uv = dot(u, u), dot(v, v), dot(u, v)
    a, b = dot(displacement, u), dot(displacement, v)
    determinant = uu * vv - uv * uv
    coords = [(a * vv - b * uv) / determinant, (b * uu - a * uv) / determinant]
    return {"t": t, "point": point, "uv": coords,
            "qualified": t > 0 and all(0 <= coordinate <= 1 for coordinate in coords)}


def main():
    gauge = source(GAUGE, "oscillationing-gauge/witness.json")
    geometry = source(CORNERS, "geometry-first/advancing.json")
    wall = gauge["UPSTANDING"]["prepared_only"]["corners"]
    footprint = source(CORNERS, "geometry-first/geometry.json")["pocket"]["footprint"]
    # The reciprocal A/B chart rotates X,Y,Z to X,Z,-Y around registered centers.
    reference = gauge["actual_opening_sections"][0]["center"]
    anchor_a = reference["A"]
    anchor_b = reference["B"]

    def to_b(point):
        dx, dy, dz = minus(point, anchor_a)
        return [anchor_b[0] + dx, anchor_b[1] + dz, anchor_b[2] - dy]

    pocket = {"A": footprint, "B": [to_b(point) for point in footprint]}
    planes = [section["corners"] for section in gauge["actual_opening_sections"]]
    result = []
    tolerance = 0.0
    for row in geometry["corners"]:
        for side in ("A", "B"):
            eye = row["Eye_origin"][side]
            vertex = row["boundary_vertex"][side]
            endpoint = row["bounded_optical_endpoint"][side]
            literal = intersect(planes[0], side, eye, vertex)
            assert not literal["qualified"]
            forward = [intersect(plane, side, eye, endpoint) for plane in planes]
            assert all(hit["qualified"] for hit in forward)
            beyond = [end + (end - start) / dist(eye, endpoint)
                      for start, end in zip(eye, endpoint, strict=True)]
            inverse = [intersect(plane, side, beyond, eye) for plane in planes]
            assert all(hit["qualified"] for hit in inverse)
            error = max(dist(hit["point"], back["point"]) for hit, back in zip(forward, inverse, strict=True))
            assert error < 1e-12
            tolerance = max(tolerance, error)
            pocket_eye = intersect(pocket, side, eye, endpoint)
            wall_eye = intersect(wall, side, eye, endpoint)
            pocket_light = intersect(pocket, side, row["independent_Light_origin"][side], endpoint)
            assert not pocket_eye["qualified"]
            assert not wall_eye["qualified"]
            assert dist(pocket_eye["uv"], row["Eye_to_optical_endpoint_against_prepared_SEVENTH"]["uv"]) < 1e-10
            result.append({"corner": row["corner"], "side": side, "native_face": row["native_face"],
                           "literal_front": literal, "bounded_forward": forward, "inverse_error": error,
                           "prepared_pocket_eye": pocket_eye, "prepared_pocket_light": pocket_light, "prepared_wall_eye": wall_eye})
    print(json.dumps({"source_revisions": [GAUGE, CORNERS], "max_round_trip": tolerance,
                      "readings": result}, indent=2))


if __name__ == "__main__":
    main()
