"""Independent finite comparisons of archived points and the exact native read."""

import json
import math
import sys
from pathlib import Path


def subtract(a, b):
    return [x - y for x, y in zip(a, b)]


def add(a, b):
    return [x + y for x, y in zip(a, b)]


def scale(vector, amount):
    return [component * amount for component in vector]


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def cross(a, b):
    x, y, z = a
    u, v, w = b
    return [y * w - z * v, z * u - x * w, x * v - y * u]


def unit(vector):
    return scale(vector, 1 / math.hypot(*vector))


def point_b(point):
    x, y, z = point
    return [x + 3, z + 5.02, 0.4 - y]


def point_a(point):
    x, y, z = point
    return [x - 3, 0.4 - z, y - 5.02]


def frame(corners):
    left, right, _, upper, *_ = corners
    u, v = subtract(right, left), subtract(upper, left)
    return left, u, v, unit(cross(u, v))


def finite_crossing(start, end, corners):
    origin, u, v, normal = frame(corners)
    direction = subtract(end, start)
    incidence = dot(direction, normal)
    if abs(incidence) < 1e-12:
        return {"incidence": incidence, "parameter": None, "hit": False}
    parameter = dot(subtract(origin, start), normal) / incidence
    point = add(start, scale(direction, parameter))
    local = subtract(point, origin)
    coordinates = [dot(local, u) / dot(u, u), dot(local, v) / dot(v, v)]
    return {"point": point, "incidence": incidence, "parameter": parameter,
            "uv": coordinates, "hit": 0 <= parameter <= 1 and all(0 <= x <= 1 for x in coordinates)}


def volume_interval(start, end, bounds):
    low, high = bounds
    direction = subtract(end, start)
    first, last = 0.0, 1.0
    for p, delta, lo, hi in zip(start, direction, low, high):
        if abs(delta) < 1e-12:
            if not lo <= p <= hi:
                return None
            continue
        t1, t2 = sorted(((lo - p) / delta, (hi - p) / delta))
        first, last = max(first, t1), min(last, t2)
    return [first, last] if first <= last else None


def projection(point, corners):
    origin, _, _, normal = frame(corners)
    distance = dot(subtract(point, origin), normal)
    projected = add(point, scale(normal, -distance))
    return {"signed_gap": distance, "crossing": finite_crossing(point, projected, corners),
            "inverse_residual": math.dist(point, add(projected, scale(normal, distance)))}


def read(path):
    return json.loads(Path(path).read_text())


native, archive = map(read, sys.argv[1:3])
monitor = native["seam"]["reliable"]["monitor"]["corners"]
[lx, _, lz], [hx, top, hz] = native["table"]["cb:table"]["bounds"]
table = [[lx, top, lz], [lx, top, hz], [hx, top, hz], [hx, top, lz]]
ground = native["medium"]["groundward"]
axle = native["owners"]["b"]["charts"]["A"]["axle"]["axle"]["foot"]
assert axle == ground

body = {}
for name, start in archive["landmarks"].items():
    old = archive["reciprocalLandmarks"][name]
    historical = [2 * axle[0] - start[0], start[1], 2 * axle[2] - start[2]]
    assert math.dist(old, historical) < 1e-10
    signed = point_b(start)
    targets = {"table": table, "monitor": monitor}
    comparisons = {}
    for name_of_plane, corners in targets.items():
        a = projection(start, corners)
        b = projection(signed, list(map(point_b, corners)))
        assert a["crossing"]["hit"] == b["crossing"]["hit"]
        assert math.isclose(a["signed_gap"], b["signed_gap"], abs_tol=1e-10)
        comparisons[name_of_plane] = {"A": a, "B": b}
    body[name] = {"point": start, "axle_offset": subtract(start, axle), "signed": signed,
                  "archived_half_turn": old, "inverse_residual": math.dist(point_a(signed), start),
                  "ground_elevation": start[1] - ground[1], "projections": comparisons}

projection_native = native["owners"]["b"]["charts"]["A"]["gallery"]["projection"]
slices = []
for row in projection_native["slices"]:
    start, end = row["sight"]
    # Replay the filed ray through the registered receiver plane beyond the exhibition endpoint.
    extended = add(start, scale(subtract(end, start), 2))
    targets = {"opening": row["opening"], "reliable_monitor": monitor}
    comparisons = {name: finite_crossing(start, extended, bounds) for name, bounds in targets.items()}
    for crossing in comparisons.values():
        if crossing["parameter"] is not None:
            crossing["parameter"] *= 2
            crossing["incidence"] /= 2
            crossing["hit_on_filed_segment"] = crossing.pop("hit") and 0 <= crossing["parameter"] <= 1
    for name, bounds in targets.items():
        forward = comparisons[name]
        reverse = finite_crossing(extended, start, bounds)
        assert abs(forward["parameter"] / 2 + reverse["parameter"] - 1) < 1e-10
        assert math.dist(forward["point"], reverse["point"]) < 1e-10
    slices.append({"degrees": row["angle"], "sight": row["sight"], "normal": frame(row["section"])[3],
                   "post_section": row["post_section"], "crossings_t_in_filed_sight": comparisons,
                   "stock_intervals_t_in_filed_sight": {
                       tag: [2 * t for t in interval]
                       for tag, item in native["table"].items()
                       if (interval := volume_interval(start, extended, item["bounds"])) is not None}})
post = projection_native["post"]
for row in projection_native["slices"]:
    origin, _, _, normal = frame(row["section"])
    assert all(abs(dot(subtract(point, origin), normal)) < 1e-10 for point in post)
assert math.dist(unit(cross(*(row["normal"] for row in slices))), projection_native["post_axis"]) < 1e-10 or math.dist(
    unit(cross(*(row["normal"] for row in slices))), scale(projection_native["post_axis"], -1)) < 1e-10

owners = {}
for owner, row in native["owners"].items():
    charts = {}
    for chart, view in row["charts"].items():
        origins = view["origins"]
        charts[chart] = {
            "sail": view["sail"], "cup": view["cup"], "crossing": view["crossing"],
            "axle": view["axle"]["axle"],
            "origins": {office: origins[office] for office in ("human", "machine")},
            "gallery": {key: view["gallery"][key] for key in ("origin", "levels", "elevations", "hips")},
            "gallery_wedgings": [
                {key: wedge[key] for key in ("id", "source", "normal", "mount", "comparison")}
                for wedge in view["gallery"]["wedgings"]
            ],
        }
    owners[owner] = {key: row[key] for key in ("turns", "cloth", "cupping")}
    owners[owner]["charts"] = charts

evidence = {
    "build": native["build"], "authoritative_rows_equal": native["authoritative_rows_equal"],
    "owners": owners, "bunting": native["bunting"], "medium": native["medium"], "valve": native["valve"],
    "body": body, "archived_contact_patches": archive["contactPatches"],
    "bellows": {"slices": slices, "post_A": post, "post_axis_A": projection_native["post_axis"],
                "fifth_A": projection_native["fifth"], "fifth_drop_A": projection_native["fifth_drop"],
                "drop_to_post": math.hypot(*projection_native["fifth_drop_residual"])},
}
Path(sys.argv[3]).write_text(json.dumps(evidence, indent=2) + "\n")
