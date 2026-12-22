"""Build a detached signed CR-167 plate from native and historical operands."""
import json
import sys
from math import atan2, cos, degrees, dist, radians, sin, sqrt
from pathlib import Path


def add(a, b):
    return [x + y for x, y in zip(a, b)]


def sub(a, b):
    return [x - y for x, y in zip(a, b)]


def scale(a, k):
    return [x * k for x in a]


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def cross(a, b):
    x, y, z = a
    i, j, k = b
    return [y*k - z*j, z*i - x*k, x*j - y*i]


def norm(a):
    return sqrt(dot(a, a))


def unit(a):
    return scale(a, 1 / norm(a))


def center(points):
    return [sum(axis) / len(points) for axis in zip(*points)]


def rotate(vector, axis, angle):
    return add(add(scale(vector, cos(angle)), scale(cross(axis, vector), sin(angle))),
               scale(axis, dot(axis, vector) * (1 - cos(angle))))


def hit(corners, origin, toward):
    a, b, _, d = corners
    u, v = sub(b, a), sub(d, a)
    normal = unit(cross(u, v))
    leg = sub(toward, origin)
    slope = dot(leg, normal)
    if abs(slope) < 1e-12:
        return {"parameter": None, "disposition": "parallel or coplanar"}
    t = dot(sub(a, origin), normal) / slope
    p = add(origin, scale(leg, t))
    x, y = dot(sub(p, a), unit(u)), dot(sub(p, a), unit(v))
    margin = min(x, y, norm(u)-x, norm(v)-y)
    return {"parameter": t, "point": p, "uv": [x / norm(u), y / norm(v)],
            "signed_margin": margin, "finite_face": margin >= -1e-12,
            "finite_segment": margin >= -1e-12 and 0 <= t <= 1}


def make_evidence(native, historical, wharf):
    base, *basis = native["chart_probe"]
    basis = [sub(vec, base) for vec in basis]

    def b(p):
        return add(base, [sum(p[i] * basis[i][j] for i in range(3)) for j in range(3)])

    def a(p):
        return [dot(sub(p, base), axis) for axis in basis]

    eye = native["body"]["eye"]
    near = native["aperture"]["aperture"]
    roomings = []
    for room in native["roomings"]:
        survey, door, pocket = room["survey"], room["door"], room["pocket"]
        threshold, first, bearing = [survey[key] for key in ("threshold", "first", "bearing")]
        corners = survey["points"]
        near_hits = {face: hit(near[face], eye, threshold) for face in ("lower", "upper")}
        door_hit = hit(corners, eye, threshold)
        other = hit([b(q) for q in corners], b(eye), b(threshold))
        assert dist(door_hit["point"], a(other["point"])) < 1e-10
        roomings.append({
            "id": survey["id"], "bearing": bearing, "center": door["pretend"]["opening"]["center"],
            "degrees": degrees(atan2(bearing[0], bearing[2])) % 360,
            "near_cuts": near_hits, "door_cut": door_hit,
            "door_corners": corners, "door_corners_b": [b(q) for q in corners],
            "floor": survey["floor"], "floor_source": survey["floorSource"],
            "threshold": threshold, "first": first, "pocket": pocket, "mounted": door["mounted"],
            "forward": {"A": [eye, first, threshold], "B": [b(eye), b(first), b(threshold)]},
            "return_A": [threshold, first, eye],
        })
    for before, after in zip(roomings, roomings[1:] + roomings[:1]):
        d = (after["degrees"] - before["degrees"] + 180) % 360 - 180
        before["inverse_order_delta_degrees"] = -d
        before["survey_order_delta_degrees"] = d
    assert len(roomings) == 8 and abs(sum(r["survey_order_delta_degrees"] for r in roomings)) > 359

    four = native["four"]
    frame = four["guide"]
    hinge = frame["origin"]
    axis = unit(frame["axis"])
    q = four["here"]["corners"]
    tested = {}
    for angle in (-90, 90):
        turned = [add(hinge, rotate(sub(p, hinge), axis, radians(angle))) for p in q]
        restored = [add(hinge, rotate(sub(p, hinge), axis, -radians(angle))) for p in turned]
        tested[str(angle)] = {"a": turned, "b": [b(p) for p in turned],
                              "ordered_monitor_residual": max(dist(p, v) for p, v in zip(turned, four["monitor"]["corners"])),
                              "inverse": max(dist(p, v) for p, v in zip(q, restored))}
    assert tested["-90"]["ordered_monitor_residual"] < 1e-11
    assert tested["90"]["ordered_monitor_residual"] > 7.9
    toe0, toe1 = [toe["point"] for toe in native["specimen"]["toes"]]
    chord = unit(sub(toe1, toe0))
    away = sub(native["specimen"]["guide"], toe0)
    freed_guide = add(toe0, rotate(away, chord, radians(30)))
    specimen = dict(native["specimen"], toe_chord=dist(toe0, toe1),
                    guide_shift_30_deg=dist(freed_guide, native["specimen"]["guide"]))

    start, finish = native["cylinder"]["threshold"], roomings[0]["door_cut"]["point"]
    transverse = unit(cross([0, 1, 0], sub(finish, start)))
    half_width = dist(*roomings[0]["door_corners"][:2]) / 2
    paths = {}
    for label, detour in (("overhead", [0, 1, 0]), ("side", transverse)):
        # Same endpoints and input thickness; a single explicit diagnostic deflection.
        midpoint = add(center([start, finish]), scale(detour, half_width))
        forward = [start, midpoint, finish]
        path_hits = []
        for i, (p, v) in enumerate(zip(forward, forward[1:])):
            for face in ("lower", "upper"):
                reading = hit(near[face], p, v)
                if reading["parameter"] is not None and 0 <= reading["parameter"] <= 1:
                    path_hits.append(dict(reading, segment=i, face=face))
        paths[label] = {"a": forward, "b": [b(p) for p in forward], "return_a": forward[::-1],
                        "length": dist(start, midpoint) + dist(midpoint, finish), "cuts": path_hits}

    pads = []
    for pad in historical["assembly"]["footings"]:
        corners = pad["platform"]
        origin = center(corners)
        pads.append({"id": pad["id"], "station": pad["index"], "parent": pad["parent"],
                     "platform_a": corners, "center_a": origin, "center_b": b(origin),
                     "width": dist(corners[0], corners[1])})
    courses = []
    for p, v in zip(pads[::2], pads[1::2]):
        vector = sub(v["center_a"], p["center_a"])
        courses.append({"from": p["id"], "toward": v["id"], "stations": [p["station"], v["station"]],
                        "a": [p["center_a"], v["center_a"]], "b": [p["center_b"], v["center_b"]],
                        "forward": vector, "return": scale(vector, -1), "chord": norm(vector)})
    reading = [4, 3, 3, 4]
    labels = ("over-across", "toward-here")
    occurrences = [{"occurrence": label, "roles": reading,
                    "ordered_slots": [f"{label}/{i}" for i in range(1, 5)],
                    "extent": None, "elected": None} for label in labels]
    assert occurrences[0]["ordered_slots"] != occurrences[1]["ordered_slots"]
    screen = wharf["screens"]
    assert abs(dist(*screen["boundary_A"]) - 4) < 1e-12
    assert dist(a(screen["boundary_B"][0]), screen["boundary_A"][0]) < 1e-12

    spellings = ["THIS ONE MACHINE FOR EVERY ONE", "THIS ONE MACHINE FOUR EVERY ONE"]
    typography = [{"text": text, "letters": sum(c.isalpha() for c in text),
                   "word4": text.split()[3]} for text in spellings]
    assert [row["letters"] for row in typography] == [25, 26]
    assert len(native["native_civic"]) == 25
    assert native["native_civic"][12]["letter"] == "U"
    tracked = [*near["upper"], *q, *four["seam"], eye, native["body"]["sacral"],
               *[p for r in roomings for p in r["door_corners"]]]
    roundtrip = max(dist(p, a(b(p))) for p in tracked)

    return {"build": native["build"], "geometry_revision": native["geometry_revision"],
            "fixed": native["body"], "cylinder": native["cylinder"], "roomings": roomings,
            "near": native["aperture"], "guard": native["guard"],
            "right_angle": {"axis": frame, "four": four, "tested": tested, "specimen": specimen,
                            "seat_separation_from_hinge_plane": hinge[1] - eye[1], "mounted": None},
            "comparison_paths": {"detour_extent": half_width, "paths": paths},
            "u13": native["u13"], "prepared_helix": native["prepared_helix"],
            "four_screen": screen, "lily_pads": {"pads": pads, "archive_courses": courses,
                                                 "spoken_occurrences": occurrences, "paired_28_units": None,
                                                 "stick_A": [0, sqrt(.5), sqrt(.5)],
                                                 "stick_B": [0, sqrt(.5), -sqrt(.5)]},
            "bar": {"source": native["bar"], "states": native["bar_states"], "civic": native["native_civic"],
                    "spellings": typography, "same_occurrence_map": None},
            "max_signed_return_residual": roundtrip}


def plate(e):
    room = e["roomings"][0]
    q = e["right_angle"]["four"]
    pad = e["lily_pads"]
    series = [
        ("Groundward Gallery plan", "x →  z ↑   floor wedges and measured centerlines",
         (0, 2), [(r["floor"], "#8eaaa0") for r in e["roomings"]] +
         [([e["fixed"]["eye"], r["threshold"]], "#40685c") for r in e["roomings"]] +
         [(room["door_corners"][:2], "#bb532c"), (room["forward"]["A"], "#bb532c"),
          ([e["fixed"]["seat"], e["fixed"]["sacral"], *e["fixed"]["hips"].values()], "#50488e")]),
        ("ROOMING/01 → Pocketing 1", "x →  y ↑   finite surveyed Door / Near Aperture",
         (0, 1), [(room["door_corners"] + room["door_corners"][:1], "#bb532c"),
          (e["near"]["aperture"]["upper"] + e["near"]["aperture"]["upper"][:1], "#40685c"),
          ([e["fixed"]["eye"], room["door_cut"]["point"]], "#8c5738"),
          ([room["pocket"]["center"]], "#50488e")]),
        ("Fixed Eye and the signed quarter", "z →  y ↑   HERE / Monitor / candidate paths",
         (2, 1), [(q["here"]["corners"], "#40685c"), (q["monitor"]["corners"], "#50488e"),
          (e["right_angle"]["tested"]["90"]["a"], "#9e8a70"),
          (e["comparison_paths"]["paths"]["overhead"]["a"], "#bb532c"),
          (e["comparison_paths"]["paths"]["side"]["a"], "#7a6849"),
          ([e["fixed"]["sacral"], e["fixed"]["seat"], e["fixed"]["eye"]], "#202720")]),
        ("Inherited pads and independent FOUR", "x →  y ↑   pad pairs / Bar / Wharf common line",
         (0, 1), [(p["platform_a"] + p["platform_a"][:1], "#8eaaa0") for p in pad["pads"]] +
         [(p["a"], "#40685c") for p in pad["archive_courses"]] +
         [(e["bar"]["source"]["endpoints"], "#50488e"), (e["four_screen"]["boundary_A"], "#bb532c")]),
    ]
    lines = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1080 680" role="img" aria-labelledby="title">',
             '<title id="title">CR-167 Situationing Stage signed comparison plates</title>',
             '<rect width="1080" height="680" fill="#eee9df"/>',
             '<style>text{font:15px system-ui;fill:#22332a}.head{font:700 19px system-ui}</style>']
    for i, (title, label, (x, y), paths) in enumerate(series):
        left, top = 12 + 534 * (i % 2), 12 + 334 * (i // 2)
        points = [p for path, _ in paths for p in path]
        lo_x, lo_y = min(p[x] for p in points), min(p[y] for p in points)
        span = min(452 / (max(p[x] for p in points)-lo_x),
                   218 / (max(p[y] for p in points)-lo_y))
        lines.extend([f'<rect x="{left}" y="{top}" width="522" height="320" rx="10" fill="#fffdf6" stroke="#acaa9b"/>',
                      f'<text class="head" x="{left+16}" y="{top+30}">{title}</text>',
                      f'<text x="{left+16}" y="{top+298}">{label}</text>'])
        for path, color in paths:
            mapped = [(left + 31 + (p[x]-lo_x)*span, top + 264 - (p[y]-lo_y)*span) for p in path]
            value = " ".join(f"{px:.2f},{py:.2f}" for px, py in mapped)
            lines.append(f'<polyline points="{value}" fill="none" stroke="{color}" stroke-width="2.2"/>')
            for px, py in mapped[::max(1, len(mapped)-1)]:
                lines.append(f'<circle cx="{px:.2f}" cy="{py:.2f}" r="3" fill="{color}"/>')
    return "\n".join([*lines, "</svg>", ""])


if __name__ == "__main__":
    native_path, archive_path, screens_path = map(Path, sys.argv[1:4])
    result = make_evidence(*(json.loads(p.read_text()) for p in (native_path, archive_path, screens_path)))
    out = Path(sys.argv[4]) if len(sys.argv) > 4 else Path(__file__).parent
    out.mkdir(parents=True, exist_ok=True)
    (out / "evidence.json").write_text(json.dumps(result, indent=2) + "\n")
    (out / "plate.svg").write_text(plate(result))
