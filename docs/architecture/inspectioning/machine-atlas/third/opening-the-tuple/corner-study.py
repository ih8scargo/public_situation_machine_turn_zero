"""Detached signed corner comparison. Reads the archived World without modifying it."""

import json
from math import atan2, degrees, dist, isclose, sqrt
from pathlib import Path


def read(path):
    return json.loads(path.read_text(encoding="utf-8"))


def add(a, b):
    return tuple(x + y for x, y in zip(a, b))


def sub(a, b):
    return tuple(x - y for x, y in zip(a, b))


def scale(v, factor):
    return tuple(x * factor for x in v)


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def hit_box(origin, ray, lower, upper):
    enter, leave = 0.0, 1.0
    for point, delta, lo, hi in zip(origin, ray, lower, upper):
        if isclose(delta, 0.0, abs_tol=1e-12):
            if not lo <= point <= hi:
                return None
        else:
            entry, exit_ = sorted(((lo - point) / delta, (hi - point) / delta))
            enter, leave = max(enter, entry), min(leave, exit_)
            if enter > leave:
                return None
    return enter


third = Path(__file__).resolve().parents[1]
world = read(third.parent / "source-world.json")
standing = read(third / "standing-witness.json")
references = read(third / "reference-plates/measurements.json")
assert world["world"] == references["world"]
original = json.dumps(world, sort_keys=True)

eye = world["eye"]
cab = world["aperture"]
right, bottom, near = cab["x"][1], cab["y"][0], cab["z"][1]
corner = (right, bottom, near)
edge = (cab["x"][0], bottom, near)
lo_u = cab["x"][0] - right
hi_v = cab["y"][1] - bottom
q = 1 / sqrt(2)
u = (1, 0, 0)
v = (0, q, q)
n = (0, -q, q)
frame = (u, v, n)
four_min, four_max = standing["fourTrial"]


def to_world(local):
    return add(corner, add(scale(u, local[0]), add(scale(v, local[1]), scale(n, local[2]))))


def to_chart(point):
    return tuple(dot(sub(point, corner), axis) for axis in frame)


def intersects(aim):
    ray = sub(aim, eye)
    t = dot(sub(corner, eye), n) / dot(ray, n)
    point = add(eye, scale(ray, t))
    return t, point, to_chart(point)


assert isclose(degrees(atan2(v[2], v[1])), 45, abs_tol=1e-12)
assert dot(sub(eye, corner), n) < 0
assert dist(to_world((lo_u, 0, 0)), edge) < 1e-12
polygon = [to_world((s, t, 0)) for s, t in [(lo_u, 0), (0, 0), (0, hi_v), (lo_u, hi_v)]]
inverse_error = max(dist(point, to_world(to_chart(point))) for point in [eye, *polygon])
assert inverse_error < 1e-12

# Intersection with the retained FOUR trial, in the same signed chart.
four_u = (max(lo_u, four_min[0] - right), min(0, four_max[0] - right))
four_v = (
    max(0, (four_min[1] - bottom) / q, (four_min[2] - near) / q),
    min(hi_v, (four_max[1] - bottom) / q, (four_max[2] - near) / q),
)
target_uv = (-0.9, 0.5)
assert four_u[0] < target_uv[0] < four_u[1]
assert four_v[0] < target_uv[1] < four_v[1]
target = to_world((*target_uv, 0))
t, point, local = intersects(target)
assert isclose(t, 1) and dist(point, target) < 1e-12

ray = sub(target, eye)
cab_hits = [add(eye, scale(ray, (z - eye[2]) / ray[2])) for z in cab["z"]]
assert all(
    cab["x"][0] < x < cab["x"][1] and cab["y"][0] < y < cab["y"][1]
    for x, y, _ in cab_hits
)
stock = {
    "Glass": hit_box(eye, ray, *references["glassBounds"]),
    "monitor": hit_box(eye, ray, *references["monitorBounds"]),
}
assert 0 < stock["Glass"] < stock["monitor"] < t

# The old centered Flat ray is an independent control, not our proposed aim.
_, original_hit, original_local = intersects(standing["door"])
assert original_local[1] > hi_v

# Opposed read keeps +V, reverses U and N, and therefore keeps a proper frame.
opposed_basis = (scale(u, -1), v, scale(n, -1))
opposed_coordinates = [dot(sub(point, corner), axis) for axis in opposed_basis]
recovered = corner
for axis, value in zip(opposed_basis, opposed_coordinates):
    recovered = add(recovered, scale(axis, value))
assert dist(point, recovered) < 1e-12

assert json.dumps(world, sort_keys=True) == original
print(json.dumps({
    "source_world": world["world"],
    "retained_rigid_six": world["rigid_six"],
    "frozen_pose": world["frozen"],
    "corner": corner,
    "hinge_edge_endpoint": edge,
    "chart_U_V_N": frame,
    "bounds_U_V": [(lo_u, 0), (0, hi_v)],
    "bounds_in_FOUR_U_V": [four_u, four_v],
    "polygon": polygon,
    "eye": eye,
    "target": point,
    "source_field_plane_cab_hits": cab_hits,
    "native_obstructions_nearest_first": [
        [name, add(eye, scale(ray, t_hit))] for name, t_hit in stock.items()
    ],
    "old_flat_aim_hits_unbounded_plane": original_hit,
    "old_flat_aim_U_V_N": original_local,
    "inverse_residual": inverse_error,
    "authority": "detached optical placement comparison; no physical clearance or Standing"
}, indent=2))
