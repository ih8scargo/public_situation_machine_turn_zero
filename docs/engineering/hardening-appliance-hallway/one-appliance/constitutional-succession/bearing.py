"""Replay the exact archived connected pose transforms, without a served session."""

import json
import math
import subprocess

REV = "9f1e516ab3c96a2705d62ae606e34d84e4f9aeb1"
FILE = (
    "docs/engineering/bill-fifteen/thirty-second-compose-menting/"
    "circumambulating-convergence/evidence/bearing.json"
)


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def sub(a, b):
    return [x - y for x, y in zip(a, b)]


def add(a, b):
    return [x + y for x, y in zip(a, b)]


def transport(v, source_axes, target_axes):
    components = [dot(v, axis) for axis in source_axes]
    return [dot(components, row) for row in zip(*target_axes)]


def world_b(point):
    x, y, z = point
    return [x + 3, z + 5.02, .4 - y]


def direction_b(v):
    x, y, z = v
    return [x, z, -y]


def replay(row):
    a, b = row["terminal_a"], row["head_a"]
    source, target = row["source_basis_a"], row["receiving_basis_a"]
    source_b = list(map(direction_b, source))
    target_b = list(map(direction_b, target))
    eye = row["eye_origin_a"]
    moved = add(b, transport(sub(eye, a), source, target))
    restored = add(a, transport(sub(moved, b), target, source))
    moved_b = add(world_b(b), transport(sub(world_b(eye), world_b(a)), source_b, target_b))
    returned = math.dist(eye, restored)
    reciprocal = math.dist(world_b(moved), moved_b)
    u, v = source[0], target[0]
    angle = math.degrees(math.atan2(u[2] * v[0] - u[0] * v[2], dot(u, v)))

    assert abs(angle - row["rotation_about_A_UP_deg"]) < 1e-11
    assert math.dist(world_b(a), row["terminal_b"]) < 1e-12
    assert math.dist(world_b(b), row["head_b"]) < 1e-12
    assert row["terminal_recovered_as_next_predecessor"]
    assert row["installed_needle"] is None
    assert max(returned, reciprocal) < 1e-12

    return {
        "from_address": row["from_address"],
        "to_address": row["to_address"],
        "terminal_to_head_translation_a": sub(b, a),
        "signed_rotation_about_a_up": angle,
        "bearing_degrees": [row["from_bearing_deg"], row["to_bearing_deg"]],
        "seated_optical_elevation_degrees": row["seated_eye_elevation_deg"],
        "inverse_error": returned,
        "a_b_equivariance_error": reciprocal,
    }


data = json.loads(subprocess.check_output(["git", "show", f"{REV}:{FILE}"]))
print(json.dumps({
    "archive": f"{REV}:{FILE}",
    "executable": data["executable"],
    "cases": {key: replay(data[key]) for key in ("desktop", "portrait")},
}, indent=2, sort_keys=True))
