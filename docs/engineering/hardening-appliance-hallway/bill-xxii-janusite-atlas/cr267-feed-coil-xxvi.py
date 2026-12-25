"""Recalculate the CR-267 detached controls from the sealed native source."""
import json
import math
import re
import subprocess

SOURCE = "093c3e064aedf0f4f0185596164bf56363448cb5"
LIB = "lib/public_situation_machine_turn_zero"
EPS = 1e-10


def read(path):
    return subprocess.check_output(["git", "show", f"{SOURCE}:{path}"], text=True)


def add(a, b):
    return [x + y for x, y in zip(a, b)]


def sub(a, b):
    return [x - y for x, y in zip(a, b)]


def mul(v, k):
    return [x * k for x in v]


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def cross(a, b):
    return [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2],
            a[0] * b[1] - a[1] * b[0]]


def unit(v):
    return mul(v, 1 / math.hypot(*v))


def main():
    native = json.loads(read("priv/grounding/twentieth/lawful-relationings.json"))
    chart = native["chart"]
    basis = chart["basis"]
    assert abs(dot(cross(*basis[:2]), basis[2]) - 1) < EPS

    def rotate(v):
        return [dot(axis, v) for axis in zip(*basis)]

    def signed(p):
        return add(chart["table"], rotate(sub(p, chart["native"])))

    def inverse(p):
        return add(chart["native"], [dot(axis, sub(p, chart["table"])) for axis in basis])

    letter = json.loads(read("priv/grounding/eighteenth/civic-registration.json"))[
        "registration"]["inscription"]["letters"][0]
    first, next_sample = letter["samples"][:2]
    center = first["point"]
    tangent = unit(sub(next_sample["point"], center))
    edge = sub(*reversed(first["edges"]))
    across = unit(sub(edge, mul(tangent, dot(edge, tangent))))
    normal = cross(tangent, across)
    assert abs(dot(tangent, cross(across, normal)) - 1) < EPS
    doorway = read(f"{LIB}/workshop/one_cubical_doorway.ex")
    half = float(re.search(r"def unit_half_extent, do: ([0-9.]+)", doorway)[1])
    rim = [add(center, add(mul(across, u * half), mul(normal, v * half)))
           for u, v in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    assert all(math.dist(p, inverse(signed(p))) < EPS for p in rim)

    # A directed half turn around the source circle's normal, used only as a PRETEND control.
    turn_axis = [0, 0, 1]
    delta = [0.5, 0, 0]
    def half_turn(v, axis):
        return sub(mul(axis, 2 * dot(v, axis)), v)
    turned = half_turn(delta, turn_axis)
    assert math.dist(half_turn(turned, turn_axis), delta) < EPS
    assert math.dist(rotate(turned), half_turn(rotate(delta), rotate(turn_axis))) < EPS
    assert turned == [-0.5, 0, 0]

    # The cabinet winding and deployed prepared coil have distinct source frames.
    winding = read(f"{LIB}/workshop/snail_body.ex").split("defp winding(length)", 1)[1]
    turn_pitch = float(re.search(r"pitch = ([0-9.]+) /", winding)[1])
    radius = float(re.search(r"([0-9.]+) \* :math.cos\(t\)", winding)[1])
    pitch_per_rad = turn_pitch / (2 * math.pi)
    sweep = math.pi
    axis_rise = pitch_per_rad * sweep
    arc = sweep * math.hypot(radius, pitch_per_rad)
    chord = math.hypot(2 * radius, axis_rise)
    assert arc > chord and abs(arc / math.hypot(radius, pitch_per_rad) - sweep) < EPS

    witness = json.loads(read("docs/architecture/inspectioning/one-working-machine/operating-witness.json"))
    points = witness["assembly"]["coil"]
    datum = witness["datum"]
    pitch = sub(points[0], points[96])
    assert math.dist(pitch, [0, 1, 0]) < EPS
    for index in (0, 48, 96):
        p = points[index]
        assert math.dist(p, inverse(signed(p))) < EPS
    seat_offset = sub(points[48], datum["seat"])
    sacral_return = sub(datum["sacral"], points[48])
    assert math.dist(add(add(datum["seat"], seat_offset), sacral_return),
                     datum["sacral"]) < EPS
    measures = read(f"{LIB}/architecture/computatorium.ex")
    edge_extent = float(re.search(r"contiguous_square: ([0-9.]+)", measures)[1])
    diagonal_half = [edge_extent / 2, edge_extent / 2, 0]
    halves = [mul(diagonal_half, -1), diagonal_half]
    cubical_pitch = math.degrees(math.atan(1 / math.sqrt(2)))
    assert add(*halves) == [0, 0, 0]
    assert math.dist(rotate(halves[0]), mul(rotate(halves[1]), -1)) < EPS

    print(json.dumps({
        "source": SOURCE,
        "leading_cage": {"id": letter["id"], "A_center": center, "B_center": signed(center),
                         "A_axes": [tangent, across, normal],
                         "B_axes": list(map(rotate, [tangent, across, normal])),
                         "A_rim": rim, "B_rim": list(map(signed, rim))},
        "normalized_half_turn": {"A_from": delta, "A_to": turned,
                                 "B_from": rotate(delta), "B_to": rotate(turned)},
        "half_turn_workshop_coil": {"theta_rad": sweep, "radius": radius, "pitch_per_turn": turn_pitch,
                                    "rise": axis_rise, "arc": arc, "chord": chord},
        "aligned_square": {"center_to_corner": halves, "signed_B": list(map(rotate, halves)),
                           "full_chord": 2 * math.hypot(*diagonal_half),
                           "cubical_pitch_deg": cubical_pitch,
                           "offset_from_45_deg": cubical_pitch - 45},
        "prepared_coil": {"next_pitch_A": pitch, "next_pitch_B": rotate(pitch),
                          "seat_to_half_A": seat_offset, "seat_to_half_B": rotate(seat_offset),
                          "half_to_own_sacral_A": sacral_return,
                          "half_to_own_sacral_B": rotate(sacral_return)}
    }, indent=2))


if __name__ == "__main__":
    main()
