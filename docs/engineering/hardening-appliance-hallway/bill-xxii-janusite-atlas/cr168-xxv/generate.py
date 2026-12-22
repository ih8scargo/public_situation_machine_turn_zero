"""Regenerate the four reciprocal CR-168 plates and their numerical companion."""
from hashlib import sha256
from html import escape
from math import atan2, degrees, dist
from pathlib import Path
import json
import subprocess

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[4]
BRANCH_BASE = "195c477402f28bd8b2e15fd9648c67398e720631"
GITHUB = "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/"
SOURCES = {}


def load(file):
    path = (HERE.parent / file).relative_to(ROOT).as_posix()
    source = subprocess.check_output(["git", "show", f"{BRANCH_BASE}:{path}"], cwd=ROOT)
    SOURCES[file] = {"url": f"{GITHUB}{BRANCH_BASE}/{path}", "sha256": sha256(source).hexdigest()}
    return json.loads(source)


def to_b(point):
    x, y, z = point
    return x + 3, z + 5.02, .4 - y


def from_b(point):
    x, y, z = point
    return x - 3, .4 - z, y - 5.02


def vector(a, b):
    return [end - start for start, end in zip(a, b)]


def wire(points):
    return [points + points[:1]]


def box_edges(bounds):
    (x, y, z), (X, Y, Z) = bounds
    lower = [(x, y, z), (X, y, z), (X, y, Z), (x, y, Z)]
    upper = [(i, Y, k) for i, _, k in lower]
    return wire(lower) + wire(upper) + [list(pair) for pair in zip(lower, upper)]


INK = "#174d54"
SECOND = "#55539b"
WARN = "#a13c19"
MUTED = "#5c6b74"
BLUE = "#27669a"


class Plate:
    def __init__(self, number, title, subtitle):
        self.number = number
        self.title = title
        self.elements = []
        self.y = 29
        self.text(19, self.y, f"CR-168 / XXV-{number}  ·  ROUND ONE", 14, INK, 700)
        self.text(19, 65, title, 27, "#132837", 700)
        self.text(19, 88, subtitle, 14)
        self.y = 109

    def text(self, x, y, value, size=15, color="#263c4a", weight=400):
        self.elements.append(f'<text x="{x:.2f}" y="{y:.2f}" font-size="{size}" '
                             f'fill="{color}" font-weight="{weight}">{escape(value)}</text>')

    def panel(self, label, lines):
        self.text(20, self.y + 18, label, 17, INK, 700)
        for index, line in enumerate(lines):
            self.text(20, self.y + 41 + index * 21, line)
        self.y += 55 + 21 * len(lines)

    def drawing(self, title, shapes, project, labels=(), *, shared=None, height=187):
        # Each view uses one isotropic scale. The SVG Y inversion is display-only.
        points = [project(p) for path, _, _ in shapes for p in path]
        extents = points if shared is None else shared
        xs, ys = zip(*extents)
        dx, dy = max(xs) - min(xs), max(ys) - min(ys)
        scale = min(285 / dx, (height - 48) / dy)
        center_x, center_y = (min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2
        top = self.y
        self.elements.append(f'<rect x="13" y="{top}" width="334" height="{height}" rx="9" fill="#eaf1f2"/>')
        self.text(23, top + 22, title, 14, INK, 700)

        def display(point):
            px, py = project(point)
            return 180 + (px - center_x) * scale, top + (height + 22) / 2 - (py - center_y) * scale

        for path, color, dash in shapes:
            coordinates = [display(point) for point in path]
            if len(coordinates) == 1:
                x, y = coordinates[0]
                self.elements.append(f'<circle cx="{x:.3f}" cy="{y:.3f}" r="3.6" fill="{color}"/>')
            else:
                points_str = " ".join(f"{x:.3f},{y:.3f}" for x, y in coordinates)
                dash_attr = ' stroke-dasharray="5 4"' if dash else ""
                self.elements.append(f'<polyline points="{points_str}" fill="none" stroke="{color}" '
                                     f'stroke-width="1.8" stroke-linejoin="round"{dash_attr}/>')
        for label, point, offset in labels:
            x, y = display(point)
            self.text(x + offset[0], y + offset[1], label, 12, "#112f40", 700)
        self.y += height + 13

    def write(self, name, description):
        height = self.y + 10
        body = "\n  ".join(self.elements)
        (HERE / name).write_text(
            f'<svg xmlns="http://www.w3.org/2000/svg" width="360" height="{height}" '
            f'viewBox="0 0 360 {height}" role="img" aria-labelledby="title desc">\n'
            f'  <title id="title">{escape(self.title)}</title>\n'
            f'  <desc id="desc">{escape(description)}</desc>\n'
            f'  <rect width="360" height="{height}" fill="#fbfaf5"/>\n'
            f'  <g font-family="system-ui, sans-serif">\n  {body}\n  </g>\n</svg>\n'
        )


def draw_paths(paths, color, candidate=False):
    return [(path, color, candidate) for path in paths]


def ground(point):
    return point[0], -point[2]


def underside(point):
    return -point[0], -point[2]


def elevation(point):
    return point[2], point[1]


def axon(point):
    x, y, z = point
    return .8660254037844386 * (x - z), y + .5 * (x + z)


def chart_b(point):
    return point[1], -point[2]


house = load("house-xxvi.json")
measured = load("stage-lily-cr167-xxv.json")
forward = load("cr167-stage/evidence.json")
seated = load("seated-yaw-cr162-xxv.json")
body_model = load("gallery-handle-cr161-xxv.json")
reseating = load("reseating-cr160-xxv.json")
gallery = measured["gallery"]
fixed = forward["fixed"]
squares = house["squares"]

# A documentary overlay. Keep the historic register and newer measured sources
# separately identified, including where the table poses differ.
whole = {
    "HERE Ground": squares["groundedHere"],
    "Monitor reference": squares["monitor"],
    "Stage precedent": squares["stage"],
    "HERE reliable": squares["reliableHere"],
    "Cylinder face": forward["cylinder"]["points"],
}
geometry = draw_paths(wire(whole["HERE Ground"]), INK)
geometry += draw_paths(wire(whole["Monitor reference"]) + wire(whole["HERE reliable"]), BLUE)
geometry += draw_paths(wire(whole["Stage precedent"]), WARN, True)
geometry += draw_paths(wire(whole["Cylinder face"]) + box_edges(house["table"][0]["bounds"]), SECOND)
geometry += draw_paths(wire(house["roundabout"]["sail"]), MUTED, True)
geometry += draw_paths([[fixed["groundward"], fixed["seat"], fixed["eye"]], [house["roof"]["perch"]]], INK)

plate = Plate("01", "Whole Machine", "Common stock in signed views  ·  A datum")
plate.drawing("Axonometric · inherited and measured", geometry, axon,
              [("NINTH", house["roof"]["perch"], (5, 2)), ("Seat", fixed["seat"], (7, 9))])
plate.drawing("Groundward plan · +X right, −Z up", geometry, ground)
plate.drawing("Underside · −X right, −Z up", geometry, underside)
plate.drawing("Section projection · +Z right, +Y up", geometry, elevation,
              [("NINTH", house["roof"]["perch"], (5, 1))])
b_geometry = [([to_b(p) for p in path], color, dashed) for path, color, dashed in geometry]
plate.drawing("Reciprocal section · +YB right, −ZB up", b_geometry, chart_b)
sizes = [dist(*pair) for pair in zip(whole["HERE Ground"], whole["HERE Ground"][1:] + whole["HERE Ground"][:1])]
plate.panel("Datum and offices", [
    f"HERE Ground edge {sizes[0]:.2f} EX-TENTS · Y=0",
    "REAL REAL · Human’s ordinary device",
    "REAL PRETEND · under Seat / Cylinder",
    "PRETEND PRETEND · main Projectioning",
    "Blue · Monitor and reliable HERE",
    "Violet · Table and Cylinder stock",
    "Dashed · inherited Stage and Harbor Sail",
])
plate.panel("XXV-01 · YELLOW", [
    "Measure the seated support / receiver.",
    "Machine chart inverse preserves stock.",
    "Independent owner B keeps its own pose.",
    "XXVI / XXV · qualify the finite receiver.",
])
plate.write("xxv-01-whole.svg", "Common datum for the Monitor, HERE Squares, historical Stage, "
            "Table bounding stock, Cylinder face, Seat and NINTH in transverse and reciprocal projections.")

plate = Plate("02", "Groundward Gallery", "Eight native bearings  ·  ROOMING/01")
rooms = gallery["roomings"]
origin = fixed["groundward"]
room_shapes = []
room_labels = []
for index, room in enumerate(rooms, 1):
    point = room["jamb_hit"]["point"]
    room_shapes += draw_paths([room["floor"], [origin, point]], SECOND if index == 1 else MUTED)
    room_labels.append((str(index), point, (4, -4)))
pocket = gallery["pocketing"]["point"]
room_shapes += draw_paths([[pocket]], WARN)
plate.drawing("Ground plan A · +X right, −Z up", room_shapes, ground, room_labels, height=290)
plate.drawing("Reverse plan B · −XB right, −YB up",
              [([to_b(p) for p in path], color, dash) for path, color, dash in room_shapes],
              lambda point: (-point[0], -point[1]),
              [(label, to_b(p), offset) for label, p, offset in room_labels], height=290)
bearings = [degrees(atan2(room["bearing"][2], room["bearing"][0])) for room in rooms]
gaps = [(b - a) % 360 for a, b in zip(bearings, bearings[1:] + bearings[:1])]
assert max(abs(a - b) for a, b in zip(gaps, gallery["yaw_gaps"])) < 1e-10
assert abs(sum(gaps) - 360) < 1e-10
wrong = gallery["wrong_rooming_jamb"]
jamb = rooms[0]["jamb_hit"]
plate.panel("Forward gaps, 01 through 08", [
    "  /  ".join(f"{value:.2f}°" for value in gaps[:4]),
    "  /  ".join(f"{value:.2f}°" for value in gaps[4:]),
    f"/01 Door · finite margin +{jamb['edge_margin']:.2f}",
    f"Wrong /02 Door · margin {wrong['edge_margin']:.3f}",
    f"Prepared /01 → Door · {dist(pocket, jamb['point']):.2f} EX-TENTS",
])
plate.panel("XXV-02 · YELLOW at /01", [
    "Burnt orange · prepared /01 Pocketing.",
    "Survey Floor, Door and Stage together.",
    "XXVI / XXV · recover the supported pose.",
    "Native Folder File is owner-local.",
])
plate.write("xxv-02-gallery.svg", "The unequal wedge bearings and finite ROOMING/01 Door in the same "
            "geometry charts. The reverse viewing chart B preserves the Door margin.")

plate = Plate("03", "Seated Arrangementing", "U13 and local support  ·  EX-TENTS")
u13_a = forward["u13"]["a"]
u13_b = forward["u13"]["b"]
tines = [tine["endpoints"] for tine in u13_a["tines"]]
b_tines = [tine["endpoints"] for tine in u13_b["tines"]]
plate.drawing("U13 · A transverse X/Y source", draw_paths(tines, INK) + [([u13_a["center"]], WARN, False)],
              lambda p: (p[0], p[1]), [("left", tines[0][1], (7, 2)), ("right", tines[1][1], (-32, 2))])
plate.drawing("U13 · B transformed stock, X/−Z",
              draw_paths(b_tines, INK) + [([u13_b["center"]], WARN, False)],
              lambda p: (p[0], -p[2]), [("left", b_tines[0][1], (7, 2)), ("right", b_tines[1][1], (-32, 2))])
hips = measured["routes"]["hips"]
body = [[fixed["groundward"], fixed["seat"], fixed["eye"]], [fixed["zero"], fixed["sacral"]],
        [hips["native"]["XT"], hips["native"]["YT"]]]
prepared = [hips["prepared"]["XT"], hips["prepared"]["YT"]]
plate.drawing("Seat reference · +X right, +Y up",
              draw_paths(body, INK) + draw_paths([prepared], WARN, True),
              lambda p: (p[0], p[1]),
              [("Eye", fixed["eye"], (5, 1)), ("P", fixed["sacral"], (6, 1)),
               ("Ground", fixed["groundward"], (6, 1)), ("Seat", fixed["seat"], (6, 6))])
view_paths = [[seated["baseline"][owner]["filed"][part] for part in ("eye", "center")] for owner in ("A", "B")]
plate.drawing("Independent filed views · local operands",
              draw_paths([view_paths[0]], BLUE) + draw_paths([view_paths[1]], SECOND),
              elevation,
              [("A Eye", view_paths[0][0], (-32, 13)), ("B Eye", view_paths[1][0], (4, -7))])
rays = body_model["a"]["body"]
ray_geometry = [[ray["origin"], [a + b for a, b in zip(ray["origin"], ray["direction"])]]
                for ray in (rays["eye"], rays["light"], rays["sacralRay"])]
plate.drawing("Eye, Light and sacral · +Z / +Y",
              draw_paths([ray_geometry[0]], BLUE) + draw_paths([ray_geometry[1]], SECOND)
              + draw_paths([ray_geometry[2]], INK),
              elevation, [(label, path[0], (5, -5)) for label, path in
                          zip(("Eye", "Light", "P"), ray_geometry)])
plate.panel("Signed checks", [
    f"U13 tine span {dist(*tines[0]):.2f} · each tine",
    "A chart → B chart preserves parity +1.",
    f"Native hips Y={hips['native']['XT'][1]:.2f} · each side.",
    f"Dashed YT lift +{hips['prepared']['difference']:.2f} · prepared.",
    "P is sacral. Eye and Light stay distinct.",
])
plate.panel("XXV-03 · YELLOW at support", [
    "Recover loaded Seat/Table attachment.",
    "XXVI / XXV · seat and U13 finite survey.",
    "Both A references remain separately filed.",
    "Owner-local B keeps its filed Eye/center.",
])
plate.write("xxv-03-seated.svg", "Same two U13 tines in reciprocal signed views, the sacral and seated "
            "points, the adverse lift comparator, and the two independent filed View operands.")

plate = Plate("04", "Explicit RE-STEP", "Prepared and guarded occurrences kept apart")
near = measured["near"]["cuts"]
neutral = [fixed["eye"], near["A"]["ninth_far"]["point"]]
cut_labels = [("Wall", near["A"]["wall"]["point"], (3, -8)),
              ("literal", near["A"]["literal_near"]["point"], (-19, -9)),
              ("NINTH", near["A"]["ninth_near"]["point"], (13, 2))]
faces = forward["near"]["aperture"]
face_bounds = faces["a_bounds"]
near_shapes = draw_paths([neutral], INK) + draw_paths(box_edges(face_bounds), SECOND)
near_shapes += draw_paths([[value["point"]] for value in near["A"].values()], WARN)
plate.drawing("Neutral Eye · +Z right, +Y up", near_shapes, elevation, cut_labels)
stage_frames = measured["guarded"]["signed_selected_plane"]
plane_a = stage_frames["A"]
edge = vector(plane_a[0], plane_a[1])
span = dist(plane_a[0], plane_a[1])


def face_a(p):
    return (p[0] * edge[0] + p[2] * edge[2]) / span, p[1]


def face_b(p):
    span_pos, up = face_a(from_b(p))
    return -span_pos, up


for chart, projector in (("A", face_a), ("B", face_b)):
    plane = stage_frames[chart]
    plate.drawing(f"/02 LOCK face · {chart} " + ("forward" if chart == "A" else "reverse"),
                  draw_paths(wire(plane), SECOND),
                  projector, [(str(i), p, (6, 2)) for i, p in enumerate(plane, 1)], height=153)
plate.panel("Ordered course and exact Return", [
    "AT REST → Regarding → /02 LOCK",
    "→ deliberate down → isolated TURN 1",
    f"{measured['guarded']['count']} synthetic marks · Face A",
    "Upward, wrong owner and B refused.",
    "Distinct retained 17/31 · zero debit.",
])
pads = measured["lily"]["civic_pads"]
pad_shapes = draw_paths([[p["point"]] for p in pads], INK)
pad_shapes += draw_paths([[p["point"], [a + b for a, b in zip(p["point"], p["pointing"])]] for p in pads], INK)
plate.drawing("Civic Lily Pads · signed Groundward", pad_shapes, ground,
              [(str(i), p["point"], (4, 13)) for i, p in enumerate(pads, 1)], height=145)
plate.panel("Paired reversal · developing course", [
    "FOUR–THREE–THREE–FOUR / same",
    f"Civic separation {dist(*(p['point'] for p in pads)):.3f} EX-TENTS",
    "Return swaps Pad addresses and order.",
    "Workshop /24→/12 and /48→/36",
    ".28/.28 and FOR/FOUR · binding open.",
])
alternatives = [record["a"] for record in forward["comparison_paths"]["paths"].values()]
plate.drawing("Detached comparison · +Z / +Y",
              draw_paths([alternatives[0]], BLUE, True)
              + draw_paths([alternatives[1]], SECOND, True),
              elevation, [("Wheel", alternatives[0][1], (4, -7)),
                          ("Racetrack", alternatives[1][1], (4, 15))])
plate.panel("XXV-04 · YELLOW at Near receiver", [
    f"Wall {near['A']['wall']['edge_margin']:.3f} · literal {near['A']['literal_near']['edge_margin']:.3f} · NINTH {near['A']['ninth_near']['edge_margin']:.3f}",
    f"Vertical {measured['connected']['routes']['vertical']['developed']:.3f} · lateral {measured['connected']['routes']['lateral']['developed']:.3f}",
    "Candidate traversals · finite cuts absent.",
    "XXVI / XXV · fit support and the /02",
    "face to the same appointed occurrence.",
])
plate.write("xxv-04-re-step.svg", "Neutral finite aperture refusals, the reciprocal selected synthetic "
            "plane and guard order, exact retained Return and independent Lily Pad reversal.")

points = [p for path, _, _ in geometry for p in path]
points += [p for path, _, _ in room_shapes for p in path]
points += stage_frames["A"] + [p for path in tines for p in path]
residual = max(dist(point, from_b(to_b(point))) for point in points)
joint_residual = max(dist(to_b(a), b) for a, b in zip(stage_frames["A"], stage_frames["B"]))
tine_residual = max(dist(to_b(a), b) for left, right in zip(tines, b_tines) for a, b in zip(left, right))
assert max(residual, joint_residual, tine_residual) < 2e-14
assert all(a["hit"] is False and abs(a["edge_margin"] - near["B"][key]["edge_margin"]) < 1e-12
           for key, a in near["A"].items())
assert measured["additional_browser"]["touch"]["refused_upward"]
assert measured["guarded"]["count"] == 31
assert house["units"].startswith("EX-TENTS")
result = {
    "revision": BRANCH_BASE,
    "sources": SOURCES,
    "source_checkpoints": {
        "historic_whole": house["native"], "guarded_forward_export": forward["build"],
        "signed_return_export": measured["build"], "connected_candidate": measured["connected"]["build"],
        "independent_filed_views": seated["build"], "reseating": reseating["executable"],
    },
    "chart": {
        "A_to_B_matrix": [[1, 0, 0], [0, 0, 1], [0, -1, 0]],
        "A_to_B_offset": [3, 5.02, .4], "determinant": 1,
        "max_round_trip": residual, "selected_plane_residual": joint_residual,
        "u13_tine_residual": tine_residual, "unit": "EX-TENT",
    },
    "whole": {"contours_A": whole, "point_datum": fixed, "edge_lengths": sizes,
              "table_bounds_A": house["table"][0]["bounds"], "historic_sail_A": house["roundabout"]["sail"], "ninth_perch_A": house["roof"]["perch"],
              "mount_stock": None},
    "gallery": {"rooms_A": rooms, "signed_yaw_gaps_deg": gaps, "wrong_room_jamb_A": wrong,
                "prepared_01_A": pocket, "door_gap": dist(pocket, jamb["point"])},
    "seated": {"U13_A": tines, "U13_B": b_tines, "hips": hips, "body_A": body,
               "eye_light_sacral_unit_display_A": ray_geometry, "independent_local_filed": {owner: seated["baseline"][owner]["filed"] for owner in ("A", "B")},
               "signed_acquired_receiving": {
                   chart: {name: reseating[f"acquired_{chart}"][name] for name in ("center", "basis")}
                   for chart in ("A", "B")
               }},
    "re_step": {"neutral_cut_A_B": near, "separate_near_stock_A_bounds": face_bounds,
                "synthetic_guard": measured["guarded"], "guarded_touch": measured["additional_browser"]["touch"],
                "civic_pads": pads, "civic_gap": dist(*(pad["point"] for pad in pads)),
                "historical_intervals": measured["lily"]["historical_intervals"],
                "bar": measured["bar"]["poses"], "detached_paths": forward["comparison_paths"]["paths"], "connected_candidate": measured["connected"]},
}
(HERE / "evidence.json").write_text(json.dumps(result, indent=2, ensure_ascii=False) + "\n")
