"""Read the prior exact Engineering operands and check bounded NINTH and Wall comparisons."""
import json
from math import atan2, cos, degrees, hypot, pi, sin, sqrt
from pathlib import Path

root = Path(__file__).resolve().parent.parent
terminal = json.loads((root / "terminal-tunnel/recovery.json").read_text())
stage = json.loads((root / "view-b-remainders/staging.json").read_text())


def add(a, b):
    return [x + y for x, y in zip(a, b, strict=True)]


def scale(a, factor):
    return [factor * x for x in a]


def sub(a, b):
    return add(a, scale(b, -1))


def dot(a, b):
    return sum(x * y for x, y in zip(a, b, strict=True))


def cross(a, b):
    x, y, z = a
    s, t, u = b
    return [y * u - z * t, z * s - x * u, x * t - y * s]


def unit(a):
    return scale(a, 1 / hypot(*a))


def opposite_point(value):
    x, y, z = value
    return [x + 3, z + 5.02, .4 - y]


def opposite_vector(value):
    x, y, z = value
    return [x, z, -y]


def pair(a):
    b = opposite_point(a)
    assert hypot(*sub(a, [b[0] - 3, .4 - b[2], b[1] - 5.02])) < 1e-12
    return {"a": a, "b": b}


def direction_pair(a):
    return {"a": a, "b": opposite_vector(a)}


def axes(face):
    a, b, _, d = face
    h, w = sub(b, a), sub(d, a)
    u, v = unit(h), unit(w)
    return a, u, v, cross(u, v), hypot(*h), hypot(*w)


def incidence(origin, ray, face):
    a, u, v, normal, width, height = axes(face)
    alignment = dot(normal, ray)
    if abs(alignment) < 1e-10:
        return None
    t = dot(sub(a, origin), normal) / alignment
    point = add(origin, scale(ray, t))
    u, v = dot(sub(point, a), u), dot(sub(point, a), v)
    margin = min(u, width - u, v, height - v)
    return {"t": t, "point": point, "uv": [u / width, v / height], "margin": margin,
            "forward_interior": t > 1e-10 and margin > 0}


def paired_cast(origin, ray, face):
    a = incidence(origin, ray, face)
    b = incidence(opposite_point(origin), opposite_vector(ray), [opposite_point(p) for p in face])
    if a is None:
        assert b is None
    else:
        assert abs(a["t"] - b["t"]) < 1e-11
        assert hypot(*sub(opposite_point(a["point"]), b["point"])) < 1e-11
        assert a["forward_interior"] == b["forward_interior"]
    return {"a": a, "b": b}


def leg(start, end, receiver):
    ray = unit(sub(end, start))
    cast = paired_cast(start, ray, receiver)
    return {"origin": pair(start), "target": pair(end), "direction": direction_pair(ray),
            "distance": hypot(*sub(end, start)), "incidence": cast}


flat = next(face for face in terminal["standings"] if face["id"] == "flat")
ninth = terminal["ninth"]["a"]
from_eye = stage["optics"]["eye"]["A"]["origin"]
target = stage["selected"]["plane"]["center"]
target_face = stage["selected"]["plane"]["corners"]
ninth_face = [p["a"] for p in flat["corners"]]
outward = flat["basis"]["a"][-1]
sign = add(ninth, scale(outward, .5))
arrive = leg(from_eye, ninth, ninth_face)
approach = leg(ninth, target, target_face)
reciprocal = leg(target, ninth, ninth_face)
direct_control = leg(sign, target, ninth_face)
assert all(x["incidence"]["a"]["forward_interior"] for x in (arrive, approach, reciprocal))
assert direct_control["incidence"]["a"]["t"] < 0

tunnel = terminal["tunnel"]
pin = tunnel["proposed_offset"]["tail"]["a"]
rooming = tunnel["wall"]["rooming_ray"]["toward"]["a"]
reference = [-1 / sqrt(2), 1 / sqrt(2), 0]
reverse = scale(reference, -1)
rolled_u = [0, 0, 1]
rolled_v = cross(reference, rolled_u)
pinned = [p["a"] for p in tunnel["wall"]["pinned"]["corners"]]
harbor = [p["a"] for p in tunnel["wall"]["harbor"]["face"]]
# Published triangular reservation measured around its bounding rectangle center.
outline = [[-.06, -.04], [0, .04], [.06, -.04]]
quarter_sections = []
for angle in [0, pi / 2, pi]:
    u = add(scale(rolled_u, cos(angle)), scale(rolled_v, sin(angle)))
    v = add(scale(rolled_v, cos(angle)), scale(rolled_u, -sin(angle)))
    assert hypot(*sub(cross(u, v), reference)) < 1e-12
    points = [add(pin, add(scale(u, s), scale(v, t))) for s, t in outline]
    corners = [paired_cast(point, reference, pinned) for point in points]
    quarter_sections.append({
        "degrees": degrees(angle), "ordered_axes": [direction_pair(k) for k in [u, v, reference]],
        "section": [pair(p) for p in points], "pinned_plane_rays": corners,
        "least_forward_t": min(cast["a"]["t"] for cast in corners),
        "least_edge_margin": min(cast["a"]["margin"] for cast in corners)
    })

a, u_wall, v_wall, normal_wall, width, height = axes(pinned)
center = paired_cast(pin, reference, pinned)
center_in_plane = center["a"]["point"]
center_margin = center["a"]["margin"]
# Bound all intermediate orientations by carrying the circumscribed circle along the bearing
# onto the comparison plane. Thickness parallel to the ray changes t, not landing UV.
radius = hypot(.06, .04)
c = dot(normal_wall, reference)
envelope = [radius * hypot(*sub(axis, scale(normal_wall, dot(axis, reference) / c)))
            for axis in [u_wall, v_wall]]
all_roll_bound = center_margin - max(envelope)
assert all_roll_bound > 0
assert all(cast["least_edge_margin"] > 0 and cast["least_forward_t"] > 0 for cast in quarter_sections)
assert not paired_cast(pin, reverse, pinned)["a"]["forward_interior"]
assert not paired_cast(pin, reference, harbor)["a"]["forward_interior"]

bend_axis = cross(rooming, reference)
bend_angle = degrees(atan2(hypot(*bend_axis), dot(rooming, reference)))
print(json.dumps({
    "inscription_comparison": {
        "scope": "NINTH center and prior signed SEVENTH prepared receiver, synthetic TURN 1 source",
        "eye_through_ninth": arrive, "ninth_toward_seventh": approach, "seventh_toward_ninth": reciprocal,
        "direct_displaced_sign_to_seventh_ninth_control": direct_control,
        "seventh_source": stage["held"]["aperture"], "seventh_bearing_degrees": stage["selected"]["bearing"],
        "seventh_station": stage["station"]
    },
    "opening_slice_comparison": {
        "scope": "R80 reservation triangle at prior Tail as bounded datum; no physical mounted correspondence",
        "bearing_degrees_in_A_XT_UP": 135, "through": direction_pair(reference),
        "opposite_sightline": direction_pair(reverse), "bend_from_rooming_degrees": bend_angle,
        "bend_axis": direction_pair(unit(bend_axis)), "sheet": [.12, .08, .02],
        "explicit_roll_sections": quarter_sections, "finite_pinned_plane_center": center,
        "finite_pinned_plane_reversed": paired_cast(pin, reverse, pinned),
        "harbor_comparison": paired_cast(pin, reference, harbor),
        "pinned_plane_point": pair(center_in_plane),
        "edge_margin_all_rolls_lower_bound": all_roll_bound,
        "directed_extent_toward_three": tunnel["proposed_offset"]["extent"],
        "actual_mounted_throat": None, "actual_swept_clearance": None
    }
}, indent=2))
