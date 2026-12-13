"""Reproduce the signed body, optics and Table comparisons from exact Git blobs."""

import argparse
from hashlib import sha256
import json
from math import sqrt
from pathlib import Path
import subprocess

BUILD = "46ba59f27e7cbfa360e59f9bb7956e0459abe55d"
PREDECESSOR = "7d7e51fffc7f998d36872704f04f62993b4ae2e5"
BODY = "docs/architecture/inspectioning/machine-atlas/third/human/body-witness.json"
SIXTEENTH = "docs/architecture/inspectioning/one-working-machine/sixteenth-approach.json"
FOLDER = "docs/engineering/hardening-appliance-hallway/one-appliance/central-ray/"


def read(commit, path):
    raw = subprocess.check_output(["git", "show", f"{commit}:{path}"])
    return json.loads(raw), {"commit": commit, "path": path, "sha256": sha256(raw).hexdigest()}


def add(a, b):
    return [x + y for x, y in zip(a, b)]


def subtract(a, b):
    return [x - y for x, y in zip(a, b)]


def multiply(a, scalar):
    return [scalar * x for x in a]


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def length(a):
    return sqrt(dot(a, a))


def vector_b(a):
    x, y, z = a
    return [x, z, -y]


def point_b(a):
    return add(vector_b(a), [3, 5.02, .4])


def point_record(a):
    return {"A": a, "B": point_b(a)}


def directed(origin, target):
    vector = subtract(target, origin)
    return {
        "origin": point_record(origin),
        "toward": point_record(target),
        "A": vector,
        "B": vector_b(vector),
        "side_YZ": vector[1:],
        "length": length(vector),
    }


def compare(first, second, side=False):
    p, q = first["origin"]["A"], second["origin"]["A"]
    u, v = first["A"], second["A"]
    if side:
        p, q, u, v = [0, *p[1:]], [0, *q[1:]], [0, *u[1:]], [0, *v[1:]]
    w = subtract(p, q)
    a, b, c, d, e = dot(u, u), dot(u, v), dot(v, v), dot(u, w), dot(v, w)
    denominator = a * c - b * b
    t, s = (b * e - c * d) / denominator, (a * e - b * d) / denominator
    eye = add(p, multiply(u, t))
    light = add(q, multiply(v, s))
    gap = subtract(light, eye)
    return {
        "eye_t": t,
        "light_t": s,
        "both_forward": t >= 0 and s >= 0,
        "eye": eye,
        "light": light,
        "gap_A": gap,
        "gap_B": vector_b(gap),
        "distance": length(gap),
    }


def ray_to_landmark(ray, landmark):
    origin, vector = ray["origin"]["A"], ray["A"]
    t = dot(subtract(landmark, origin), vector) / dot(vector, vector)
    foot = add(origin, multiply(vector, t))
    return {"t": t, "forward": t >= 0, "foot": point_record(foot),
            "distance": length(subtract(landmark, foot))}


def run():
    body, source_body = read(BUILD, BODY)
    sixteen, source_sixteen = read(BUILD, SIXTEENTH)
    embodiment, source_embodied = read(PREDECESSOR, FOLDER + "embodied.json")
    native, source_native = read(PREDECESSOR, FOLDER + "native.json")
    eye = body["landmarks"]["eye"]
    mouth = body["landmarks"]["mouth"]
    chest = body["landmarks"]["chest"]
    seat = embodiment["landmarks"]["seat"]["a"]
    table = embodiment["landmarks"]["nozzle_reference"]["a"]
    regard = sixteen["optics"]["regarding"]
    historical_light = sixteen["optics"]["light"]
    archived_eye = directed(regard["from"], regard["to"])
    archived_light = directed(historical_light["from"], historical_light["toward"])
    fixed = {
        role: directed(ray["origin"], add(ray["origin"], ray["direction"]))
        for role, ray in ((key, native["ordinary"][key]) for key in ("eye", "light"))
    }

    side_archived = compare(archived_eye, archived_light, side=True)
    eye_at_crossing = add(archived_eye["origin"]["A"], multiply(archived_eye["A"], side_archived["eye_t"]))
    light_at_crossing = add(archived_light["origin"]["A"], multiply(archived_light["A"], side_archived["light_t"]))
    side_archived["full_world_eye"] = point_record(eye_at_crossing)
    side_archived["full_world_light"] = point_record(light_at_crossing)
    side_archived["lateral_gap_A_X"] = light_at_crossing[0] - eye_at_crossing[0]
    true_archived = compare(archived_eye, archived_light)
    fixed_result = compare(fixed["eye"], fixed["light"])
    body_to_eye = directed(mouth, eye)
    seat_to_table = directed(seat, table)

    assert archived_eye["origin"]["A"] == eye
    assert body_to_eye["A"][1] > 0
    assert body_to_eye["A"][2] * seat_to_table["A"][2] < 0
    assert side_archived["distance"] < 1e-12 and true_archived["distance"] > .1
    assert not ray_to_landmark(fixed["light"], mouth)["forward"]
    assert fixed_result["distance"] > .1

    return {
        "sources": [source_body, source_sixteen, source_embodied, source_native],
        "landmarks": {key: point_record(point) for key, point in
                      (("mouth", mouth), ("eye", eye), ("chest", chest), ("seat", seat), ("table", table))},
        "comparisons": {"mouth_to_eye": body_to_eye, "chest_to_eye": directed(chest, eye),
                        "seat_to_table": seat_to_table, "table_to_seat": directed(table, seat)},
        "optics": {
            "historical": {"eye": archived_eye, "illumination": archived_light,
                           "in_side_view": side_archived, "in_world": true_archived,
                           "mouth_to_light": ray_to_landmark(archived_light, mouth)},
            "ordinary_fixed": {**fixed, "in_world": fixed_result,
                               "mouth_to_light": ray_to_landmark(fixed["light"], mouth)},
        },
        "same_occasion_region_receiver": None,
        "body_to_table_registration": None,
        "standing": "Read-only signed source comparisons. No Human-to-machine mounting, ray re-aim or material passage.",
    }


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path, nargs="?")
    args = parser.parse_args()
    data = json.dumps(run(), indent=2) + "\n"
    if args.output:
        args.output.write_text(data)
    else:
        print(data, end="")
