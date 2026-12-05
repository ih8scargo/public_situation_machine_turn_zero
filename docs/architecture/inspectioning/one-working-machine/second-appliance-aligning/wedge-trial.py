#!/usr/bin/env python3
"""Read-only geometry checks for Atlas Plates 03, 05, 06 and 09."""
import argparse
import hashlib
import json
import math
from pathlib import Path

SOURCE = 'docs/architecture/inspectioning/machine-atlas/third/measurements.json'
SOURCE_SHA256 = '7318d72b180ce53b513543024ffdc42f11b03a3c563cd22c166d5f97fe54bacd'


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def wall_vertices(normals, setback):
    """Intersections of adjacent supports with common positive setback."""
    unit_wall_vertices = []
    for a, b in zip(normals, normals[1:] + normals[:1]):
        factor = setback / (1 + dot(a, b))
        unit_wall_vertices.append(tuple(factor * (x + y) for x, y in zip(a, b)))
    return unit_wall_vertices


def accepted_card(corners, a, r):
    """Test a convex card against one closed square corner and an excluded disk."""
    if any(not (0 <= x <= a and 0 <= y <= a) for x, y in corners):
        return False

    def edge_distance(p, q):
        step = tuple(b - a for a, b in zip(p, q))
        t = min(1, max(0, -dot(p, step) / dot(step, step)))
        return math.hypot(*(a + t * d for a, d in zip(p, step)))

    return min(edge_distance(p, q) for p, q in zip(corners, corners[1:] + corners[:1])) >= r


def normalized_target(start, delta_x, aperture):
    return start - math.tau * delta_x / aperture


def tests(root):
    data = (root / SOURCE).read_bytes()
    assert hashlib.sha256(data).hexdigest() == SOURCE_SHA256, 'Stop: source revision differs'
    rooms = json.loads(data)['reinspection']['roomings']
    assert [r['id'] for r in rooms] == [f'ROOMING/{i:02}' for i in range(1, 9)]
    eye = (3.0, -3.0)
    bearings = []
    normals = []
    for room in rooms:
        edge = room['edge'][0], room['edge'][2]
        delta = tuple(a - b for a, b in zip(edge, eye))
        length = math.hypot(*delta)
        direction = tuple(a / length for a in delta)
        assert math.isclose(room['angle'], math.degrees(math.atan2(*direction)))
        assert distance(direction, (room['u'][0], room['u'][2])) < 1e-11
        assert math.isclose(length, room['limit'])
        for key, offset in [('first', 1.5), ('seam', 3.0)]:
            expected = tuple(origin + offset * n for origin, n in zip(eye, direction))
            assert distance(expected, (room[key][0], room[key][2])) < 1e-11
        bearings.append(room['angle'])
        normals.append(direction)
    gaps = [(a - b) % 360 for a, b in zip(bearings, bearings[1:] + bearings[:1])]
    assert not all(math.isclose(gap, 45) for gap in gaps)
    print('Source azimuths', ', '.join(f'{b:+.6f}°' for b in bearings))
    print('Adjacent signed steps', ', '.join(f'{g:.6f}°' for g in gaps))

    setback, door_half_width = 4.6, .42
    corners = wall_vertices(normals, setback)
    for i, point in enumerate(corners):
        assert all(dot(n, point) < setback + 1e-11 for n in normals)
        assert math.isclose(dot(normals[i], point), setback)
        assert math.isclose(dot(normals[(i + 1) % len(normals)], point), setback)
    minimum_wall_half_span = min(setback * math.tan(math.radians(gap / 2)) for gap in gaps)
    assert door_half_width < minimum_wall_half_span
    print(f'Plate 03 trial .42 half-width fits nearest tangent intersection at {minimum_wall_half_span:.6f}; no native jamb fitting')

    half_side, radius = 2.0, 1.8
    good_card = [(1.42, 1.42), (1.68, 1.42), (1.68, 1.68), (1.42, 1.68)]
    # All listed vertices are outside the disk, but the interior is clipped by its arc.
    bad_strip = [(1.09, 1.44), (1.44, 1.09), (1.50, 1.15), (1.15, 1.50)]
    assert all(math.hypot(*p) > radius for p in bad_strip)
    assert accepted_card(good_card, half_side, radius)
    assert not accepted_card(bad_strip, half_side, radius)
    assert not accepted_card([(-y, x) for x, y in good_card], half_side, radius)
    area = half_side**2 - math.pi * radius**2 / 4
    print(f'Plate 05 corner area {area:.7f}, diagonal depth {half_side*math.sqrt(2)-radius:.7f}, axis depth {half_side-radius:.7f}')
    print('Card control: vertices alone admit the crossing strip; full edge inspection refuses it')

    width = 640
    q_yt = normalized_target(0, -width / 8, width)
    q_xt = normalized_target(0, width / 8, width)
    azimuth = bearings[0] - math.degrees(q_yt)
    assert bearings[2] < azimuth < bearings[1]
    assert q_yt > 0 and q_xt < 0 and math.isclose(q_xt, -q_yt)
    assert math.isclose(normalized_target(q_yt, width / 8, width), 0)
    print(f'Plate 06 W/8 to YT passes Door 02 and stops between 02 and 03 at {azimuth:+.6f}°; signed reversal recovers the prior address')

    angle = math.radians(30)
    width, height = .30, .20
    bound_x = width * math.cos(angle) + height * math.sin(angle)
    bound_y = width * math.sin(angle) + height * math.cos(angle)
    available_x, available_y = 440, 280
    scale = min(available_x / bound_x, available_y / bound_y)
    assert math.isclose(bound_y * scale, available_y)
    assert bound_x * scale < available_x
    assert bound_y * (available_x / bound_x) > available_y
    print(f'Plate 09 trial rotation at +30° yields bounds {bound_x:.7f} × {bound_y:.7f}; containment permits {scale:.5f} px/extent, width-only clips')


def distance(a, b):
    return math.hypot(*(x - y for x, y in zip(a, b)))


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('repository', type=Path, help='root of the source repository')
    tests(parser.parse_args().repository)
