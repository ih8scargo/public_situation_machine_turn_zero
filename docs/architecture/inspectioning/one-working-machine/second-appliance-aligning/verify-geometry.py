"""Reproduce static aligning comparisons without running the appliance."""

import argparse
import json
import math
from pathlib import Path

ATLAS = Path(__file__).resolve().parent.parent


def dot(first, second):
    return sum(a * b for a, b in zip(first, second))


def delta(end, start):
    return tuple(b - a for a, b in zip(start, end))


def plus(start, vector, scale=1):
    return tuple(a + scale * b for a, b in zip(start, vector))


def world_to_view(yaw, pitch):
    c, s = math.cos(math.radians(yaw)), math.sin(math.radians(yaw))
    k, t = math.cos(math.radians(pitch)), math.sin(math.radians(pitch))
    return ((c, 0, s), (-t * s, k, t * c), (-k * s, -t, k * c))


def hits_plane(eye, sightline, plane_z):
    step = (plane_z - eye[2]) / sightline[2]
    return plus(eye, sightline, step)


def rounded(values):
    return [round(value, 9) for value in values]


def results():
    composition = json.loads((ATLAS / "composition.json").read_text())
    things = {thing["id"]: thing for thing in composition["things"]}
    center = composition["center"]
    monitor = things["monitor"]["frame"]["origin"]
    bar = things["seam"]["paths"][0]
    registered_eye = things["eye"]["frame"]["origin"]
    registered_seat = things["seat"]["frame"]["origin"]

    # Independently evaluate the frozen default perspective, including center choice.
    frame = world_to_view(-34, -18)
    eye = plus(center, frame[2], 20)
    sightline = tuple(-value for value in frame[2])
    hit = hits_plane(eye, sightline, monitor[2])
    bar_center = tuple((a + b) / 2 for a, b in zip(*bar))
    miss = math.dist(hit, bar_center)
    assert hit[0] > max(p[0] for p in bar)
    assert miss > .6
    assert math.isclose(math.dist(eye, center), 20)
    assert all(math.isclose(dot(row, row), 1) for row in frame)
    assert all(abs(dot(frame[i], frame[j])) < 1e-12 for i, j in [(0, 1), (0, 2), (1, 2)])

    # R05 order in a local FOUR chart, with UP before screen Y inversion.
    read_down = (1 / math.sqrt(2), -1 / math.sqrt(2))
    screen_right = (1 / math.sqrt(2), 1 / math.sqrt(2))
    corners = [(-2, 2), (2, -2)]
    endpoints = [(dot(screen_right, point), dot(read_down, point)) for point in corners]
    assert all(abs(x) < 1e-12 for x, _ in endpoints)
    assert endpoints[0][1] < 0 < endpoints[1][1]
    assert math.isclose(math.dist(*endpoints), 4 * math.sqrt(2))
    assert endpoints[::-1][0][1] > endpoints[::-1][1][1]  # Deliberate wrong-way swap
    fold_tip = (.5, .5, -1 / math.sqrt(2))
    assert math.isclose(math.dist((.5, .5, 0), fold_tip), 1 / math.sqrt(2))

    perch = (4.5, 8, 0)
    upper_opening = (4.5, 6.5, 1.5)
    perch_vector = delta(upper_opening, perch)
    assert math.isclose(math.dist(perch, upper_opening), 1.5 * math.sqrt(2))
    slate = things["gallery-door"]["frame"]["origin"]
    forced_start = plus(slate, perch_vector, (8 - slate[1]) / perch_vector[1])
    assert forced_start[2] < -6.5
    # Deterministic Regarding distance, independent of any authority or installation.
    # Test a native Seat cushion facet about the exact seat origin.
    patch = things["seat"]["paths"][0]
    local = [delta(point, registered_seat) for point in patch]
    # At this sample use the world-oriented front view, k = 51*20 and h=w=0.36*390.
    k, frame_half, near = 51 * 20, .36 * 390, .12
    required = max(z + max(near, k * abs(x) / frame_half, k * abs(y) / frame_half) for x, y, z in local)
    def fits(distance):
        return all(
            distance - z >= near
            and k * abs(x) / (distance - z) <= frame_half + 1e-9
            and k * abs(y) / (distance - z) <= frame_half + 1e-9
            for x, y, z in local
        )
    assert fits(required + 1e-8)
    assert not fits(required - 1e-3)

    return {
        "composition_revision": composition["revision"],
        "local_four": {"side": 4, "directed_screen_endpoints": [rounded(p) for p in endpoints]},
        "normalized_apron_trial_tip": rounded(fold_tip),
        "default_oblique": {
            "camera_yaw_pitch_degrees": [-34, -18],
            "center": center,
            "eye": rounded(eye),
            "central_ray": rounded(sightline),
            "native_monitor_center": monitor,
            "native_bar_x_bounds": [bar[0][0], bar[1][0]],
            "ray_hit_at_monitor_z": rounded(hit),
            "bar_center_miss": round(miss, 9),
        },
        "separate_perch_trial": {
            "from": perch, "toward": upper_opening, "vector": perch_vector,
            "forced_old_slate_start": rounded(forced_start),
        },
        "seat_facet_fit_trial": {
            "registered_embodied_eye": registered_eye, "anchor": registered_seat,
            "pixel_square": 390, "pixel_half_budget": frame_half,
            "k": k, "native_points": patch, "minimum_front_offset": round(required, 9),
            "shortened_by": .001, "shortened_offset_refused": True,
        },
    }


parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--print", action="store_true", help="print the measured comparison")
args = parser.parse_args()
measures = results()
if args.print:
    print(json.dumps(measures, indent=2))
else:
    reference = Path(__file__).with_name("geometry-measurements.json")
    assert json.loads(json.dumps(measures)) == json.loads(reference.read_text()), "frozen measures differ"
    print("Centered direction, oblique bar miss, PERCH substitution, fold and native facet fit verified.")
