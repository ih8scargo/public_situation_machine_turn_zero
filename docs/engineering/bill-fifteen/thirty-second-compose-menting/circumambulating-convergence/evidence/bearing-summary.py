"""Publish only the addressed geometry of the private synthetic TURN 2→3 record."""
import json
import math
from pathlib import Path
import sys


def diff(a, b):
    return [x - y for x, y in zip(a, b)]


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def transpose(a):
    return list(map(list, zip(*a)))


def multiply(a, b):
    return [[dot(row, column) for column in transpose(b)] for row in a]


def point_b(p):
    x, y, z = p
    return [x + 3, z + 5.02, 0.4 - y]


def vector_b(p):
    x, y, z = p
    return [x, z, -y]


def determinant(m):
    a, b, c = m
    return (a[0] * (b[1] * c[2] - b[2] * c[1])
            - a[1] * (b[0] * c[2] - b[2] * c[0])
            + a[2] * (b[0] * c[1] - b[1] * c[0]))


def compare(view):
    acquired = view["acquired"]
    before, after = acquired["needles"]["from"], acquired["needles"]["toward"]
    b7, bh = before["basis"], after["basis"]
    r = multiply(transpose(bh), b7)
    assert abs(determinant(r) - 1) < 1e-12
    inverse = transpose(r)
    mapped_basis = multiply(r, transpose(b7))
    assert max(abs(mapped_basis[i][j] - bh[j][i]) for i in range(3) for j in range(3)) < 1e-12
    assert max(abs(multiply(inverse, r)[i][j] - (i == j)) for i in range(3) for j in range(3)) < 1e-12
    shift = diff(after["point"], before["point"])
    head = view["twoArrows"]["acquired"]["head"]["prospectivePinning"]
    eye = head["rays"]["eye"]
    ray = eye["direction"]
    slip = diff(shift, [dot(shift, ray) * v for v in ray])
    angle = math.degrees(math.atan2(r[0][2], r[2][2]))
    delta = acquired["bearing"] - view["preceding"]["bearing"]
    assert abs(angle - delta) < 1e-12
    prior_ray = diff(before["point"], eye["origin"])
    pitch = lambda v: math.degrees(math.atan2(v[1], math.hypot(v[0], v[2])))
    assert max(abs(x) for x in diff(view["twoArrows"]["prospective"]["head"]["precedingPinning"]["point"],
                                    after["point"])) < 1e-12
    assert view["twoArrows"]["prospective"]["head"]["precedingPinning"]["predecessor"]["turn"] == 3
    assert acquired["needles"]["acquired"] is None
    return {
        "from_address": before["address"], "to_address": after["address"],
        "terminal_a": before["point"], "head_a": after["point"],
        "terminal_b": point_b(before["point"]), "head_b": point_b(after["point"]),
        "source_basis_a": b7, "receiving_basis_a": bh, "attitude_rotation_a": r,
        "head_translation_a": shift, "head_translation_b": vector_b(shift),
        "eye_origin_a": eye["origin"],
        "eye_unit_direction_a": ray, "eye_unit_direction_b": vector_b(ray),
        "direction_cross_track": math.hypot(*slip),
        "from_bearing_deg": view["preceding"]["bearing"],
        "to_bearing_deg": acquired["bearing"], "optical_signed_bearing_deg": head["signedBearing"],
        "signed_delta_deg": delta, "rotation_about_A_UP_deg": angle,
        "seated_eye_elevation_deg": [pitch(prior_ray), pitch(ray)],
        "terminal_recovered_as_next_predecessor": True, "installed_needle": None
    }


private = json.loads(Path(sys.argv[1]).read_text())
desktop, portrait = (compare(private["viewports"][width]) for width in ("1180", "390"))
assert abs(desktop["signed_delta_deg"]) < 1e-12
assert portrait["signed_delta_deg"] < -1
print(json.dumps({"executable": private["build"], "desktop": desktop, "portrait": portrait}, indent=2))
