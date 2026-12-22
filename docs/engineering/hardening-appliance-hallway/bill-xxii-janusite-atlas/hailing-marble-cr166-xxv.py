"""Reverse the finite, source-bound Hailing comparison without fitting a Marble or a mount."""
import argparse
import json
from math import acos, degrees, dist
from pathlib import Path

TOL = 1e-9


def add(a, b):
    return tuple(x + y for x, y in zip(a, b, strict=True))


def sub(a, b):
    return tuple(x - y for x, y in zip(a, b, strict=True))


def mul(v, k):
    return tuple(x * k for x in v)


def dot(a, b):
    return sum(x * y for x, y in zip(a, b, strict=True))


def cross(a, b):
    ax, ay, az = a
    bx, by, bz = b
    return ay * bz - az * by, az * bx - ax * bz, ax * by - ay * bx


def unit(v):
    return mul(v, 1 / dist(v, (0, 0, 0)))


def sign(point):
    x, y, z = point
    return x + 3, z + 5.02, .4 - y


def unsigned(point):
    x, y, z = point
    return x - 3, .4 - z, y - 5.02


def screen(points):
    corner, next_corner, _, last = points
    origin = mul(add(corner, points[2]), .5)
    edges = sub(next_corner, corner), sub(last, corner)
    axes = tuple(unit(edge) for edge in edges)
    assert abs(dot(*axes)) < TOL
    return origin, (*axes, unit(cross(*axes))), tuple(dist(edge, (0, 0, 0)) / 2 for edge in edges)


def express(point, frame):
    origin, axes, _ = frame
    return tuple(dot(sub(point, origin), axis) for axis in axes)


def recover(local, frame):
    origin, axes, _ = frame
    for value, axis in zip(local, axes, strict=True):
        origin = add(origin, mul(axis, value))
    return origin


def common(first, second):
    if dist(first[0], second[0]) >= TOL:
        raise ValueError("same elected Screen centre required")
    raw_axis = cross(first[1][2], second[1][2])
    if dist(raw_axis, (0, 0, 0)) < TOL:
        raise ValueError("use finite coplanar comparison for this pair")
    axis = unit(raw_axis)
    if axis[1] < 0:
        axis = mul(axis, -1)
    half_span = min(span / abs(dot(axis, direction))
                    for _, axes, spans in (first, second)
                    for span, direction in zip(spans, axes[:2], strict=True)
                    if abs(dot(axis, direction)) > TOL)
    return [add(first[0], mul(axis, direction * half_span)) for direction in (1, -1)]


def cut(from_point, toward, frame):
    local_start = express(from_point, frame)
    local_end = express(toward, frame)
    parameter = -local_start[2] / (local_end[2] - local_start[2])
    point = add(from_point, mul(sub(toward, from_point), parameter))
    u, v, normal = express(point, frame)
    assert abs(normal) < TOL
    margin = min(span - abs(value) for span, value in zip(frame[2], (u, v), strict=True))
    return {"t": parameter, "point": point, "margin": margin}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("geometry", "paired", "prepared", "guard", "browser", "output"):
        parser.add_argument(name, type=Path)
    options = parser.parse_args()
    geometry, paired, prepared, guard, browser = (
        json.loads(getattr(options, name).read_text())
        for name in ("geometry", "paired", "prepared", "guard", "browser")
    )
    a, b = paired["a"], paired["b"]
    assert a["turn"] == 1 and a["phase"]["office"] == "new-aperture"
    assert b["turn"] == 0 and b["phase"]["office"] == "prepared"
    assert a["term"] != b["term"] and a["order"] != b["order"]
    assert guard["turnsBefore"] == [1, 0] and guard["turnsAfter"] == [2, 0]
    assert guard["formerGrantRefused"] and guard["receiverUnchanged"]
    assert prepared["foreign_profile_refused"] and prepared["stale_receiver_guard_refused"]
    assert paired["mounted"] is None and prepared["elected_receipt"] is None
    fa, fb = screen(a["screen"]), screen(b["screen"])
    boundary = common(fa, fb)
    assert paired["shared"]["kind"] == "line" and paired["shared"]["area"] == 0
    errors = [dist(got, known) for got, known in zip(boundary, paired["shared"]["boundary"], strict=True)]
    ub = screen(prepared["receiver"]["receiver"]["corners"])
    for point in (*boundary, *a["screen"], *b["screen"]):
        pa = express(point, fa)
        pb = express(point, fb)
        errors.extend((dist(point, recover(pa, fa)), dist(point, recover(pb, fb)),
                       dist(point, unsigned(recover(express(sign(point), ub), ub)))))
    assert max(errors) < TOL
    wrong_basis = max(dist(point, recover(express(point, fa), fb)) for point in a["screen"])
    assert wrong_basis > .1
    shifted_frame = (add(fb[0], mul(fb[1][0], .04)), fb[1], fb[2])
    try:
        common(fa, shifted_frame)
    except ValueError as error:
        shifted_refusal = str(error)
    else:
        raise AssertionError("substituted centre admitted")
    five, target = geometry["five"], fa[0]
    forward, reverse = cut(five, target, fb), cut(target, five, fb)
    assert dist(forward["point"], reverse["point"]) < TOL
    assert abs(forward["t"] + reverse["t"] - 1) < TOL
    gallery = geometry["helical_roundabout"]
    station = min(range(len(gallery)), key=lambda index: dist(gallery[index], target))
    assert geometry["build"] == browser["build"]
    assert browser["noStandingChange"]
    result = {
        "build": geometry["build"], "wharf": geometry["wharf"],
        "phases": {"issuing_turn": a["turn"], "issuing": a["phase"],
                   "receiving_turn": b["turn"], "receiving": b["phase"]},
        "five": {"A": five, "B": sign(five)},
        "prepared_two": {"A": target, "B": sign(target), "B_basis": ub[1],
                         "owner_here_B": prepared["receiver"]["here"]["point"]},
        "screens": {"origin_distance": dist(fa[0], fb[0]),
                    "normal_angle_degrees": degrees(acos(dot(fa[1][2], fb[1][2]))),
                    "boundary_A": boundary, "boundary_B": [sign(p) for p in boundary],
                    "span": dist(*boundary), "area": paired["shared"]["area"],
                    "maximum_inverse_residual": max(errors), "substituted_basis_error": wrong_basis,
                    "shifted_receiver": shifted_refusal},
        "five_two_comparison": {"forward": forward, "reverse": reverse, "chord": dist(five, target),
                                "mounted_transform": paired["mounted"]},
        "independent_elevator_reference": {
            "roundabout_sample_count": len(gallery), "nearest_sample": station,
            "nearest_point": gallery[station], "separation": dist(gallery[station], target),
            "rail_destination": geometry["helical_rail"]["destination"]["point"],
            "rail_count": geometry["helical_rail"]["count"],
        },
        "guards": {"before_saved_two_geometry_refused": prepared["no_receiver_refused"],
                   "stale_guard_refused": prepared["stale_receiver_guard_refused"],
                   "foreign_refused": prepared["foreign_profile_refused"],
                   "former_grant_refused": guard["formerGrantRefused"],
                   "receiving_cards_held": guard["receiverUnchanged"],
                   "retained_author_observation": guard["retainedObservation"],
                   "before_entry_gap": prepared["before_entry_gap"]},
        "ordinary": browser
    }
    options.output.write_text(json.dumps(result, indent=2) + "\n")


if __name__ == "__main__":
    main()
