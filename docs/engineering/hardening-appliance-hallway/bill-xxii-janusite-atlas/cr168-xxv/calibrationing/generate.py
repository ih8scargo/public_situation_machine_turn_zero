"""Independent source comparisons for the continuing CR-168 Platings."""
from hashlib import sha256
from html import escape
from math import dist, sqrt
from pathlib import Path
import json
import subprocess
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[5]
BASE = "2bc8260c507dc5e6b29bcbaa5a84f446fd64894d"
CORRECTIVE = "ecc6c8c3a5f17d244c808ec070cd138c5c544b7a"
GOBBS = "03e356429609ce12a2f623da522b338eae709c64"
URL = "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/"
SOURCES = {}


def read(commit, path):
    data = subprocess.check_output(["git", "show", f"{commit}:{path}"], cwd=ROOT)
    SOURCES[path] = {"commit": commit, "sha256": sha256(data).hexdigest(), "url": URL + commit + "/" + path}
    return data


def archive(name):
    return json.loads(read(BASE, (HERE.parents[1] / name).relative_to(ROOT).as_posix()))


def difference(a, b):
    return [x - y for x, y in zip(a, b)]


def advance(a, v, step=1):
    return [x + step * y for x, y in zip(a, v)]


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def norm(v):
    return sqrt(dot(v, v))


def unit(v):
    scale = norm(v)
    return [x / scale for x in v]


def b_vector(p):
    return [p[0], p[2], -p[1]]


def b_point(p):
    return advance([3, 5.02, .4], b_vector(p))


def reverse_frame(sample):
    # Tangent and oriented normal change sign under travel reversal;
    # the physical width direction stays fixed for this convention.
    return {"center": sample["center"], "tangent": [-x for x in sample["tangent"]],
            "width_dir": sample["across"], "normal": [-x for x in sample["up"]],
            "width": sample["width"], "height": sample["height"]}


def cut_z(line, z):
    a, b = line
    delta = difference(b, a)
    t = (z - a[2]) / delta[2]
    return {"point": advance(a, delta, t), "t": t, "finite": 0 <= t <= 1}


def nearest(point, line):
    a, b = line
    v = difference(b, a)
    t = dot(difference(point, a), v) / dot(v, v)
    return advance(a, v, min(1, max(0, t)))


def face_margin(point, corners):
    first = corners[0]
    sides = [difference(corners[i], first) for i in (1, 3)]
    distances = [dot(difference(point, first), unit(side)) for side in sides]
    return min(min(part, norm(side) - part) for side, part in zip(sides, distances))


PALETTE = {"ink": "#173849", "teal": "#14605e", "violet": "#534393",
           "red": "#a33e21", "quiet": "#52616d"}


class Sheet:
    def __init__(self, number, title, subtitle):
        self.title = title
        self.parts = []
        self.text(17, 28, f"CR-168  /  XXV-{number}  ·  ROUND ONE", 14, "teal", 700)
        self.text(17, 60, title, 24, "ink", 700)
        self.text(17, 84, subtitle, 14)
        self.y = 101

    def text(self, x, y, value, size=14, color="ink", weight=400):
        self.parts.append(f'<text x="{x:.2f}" y="{y:.2f}" font-size="{size}" font-weight="{weight}" '
                          f'fill="{PALETTE[color]}">{escape(value)}</text>')

    def note(self, title, lines):
        self.text(17, self.y + 20, title, 16, "teal", 700)
        for i, line in enumerate(lines):
            self.text(17, self.y + 42 + i * 20, line)
        self.y += 57 + 20 * len(lines)

    def view(self, title, paths, project, labels=(), height=193):
        self.parts.append(f'<rect x="12" y="{self.y}" width="336" height="{height}" rx="9" fill="#e9f0ef"/>')
        self.text(22, self.y + 21, title, 14, "teal", 700)
        xs, ys = zip(*(project(point) for path, _, _ in paths for point in path))
        sx = max(xs) - min(xs)
        sy = max(ys) - min(ys)
        scale = min(278 / max(sx, .001), (height - 53) / max(sy, .001))
        center = (min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2

        def display(point):
            x, y = project(point)
            return 180 + (x - center[0]) * scale, self.y + (height + 24) / 2 - (y - center[1]) * scale

        for path, color, dotted in paths:
            coords = [display(point) for point in path]
            if len(coords) == 1:
                x, y = coords[0]
                self.parts.append(f'<circle cx="{x:.2f}" cy="{y:.2f}" r="3.2" fill="{PALETTE[color]}"/>')
                continue
            points = " ".join(f"{x:.2f},{y:.2f}" for x, y in coords)
            dash = ' stroke-dasharray="4 3"' if dotted else ""
            self.parts.append(f'<polyline points="{points}" fill="none" stroke="{PALETTE[color]}" '
                              f'stroke-width="1.8" stroke-linejoin="round"{dash}/>')
        for label, point, dx, dy in labels:
            x, y = display(point)
            self.text(x + dx, y + dy, label, 12, "ink", 700)
        self.y += height + 12

    def save(self, name):
        content = "\n".join(self.parts)
        (HERE / name).write_text(
            f'<svg xmlns="http://www.w3.org/2000/svg" width="360" height="{self.y}" '
            f'viewBox="0 0 360 {self.y}" role="img" aria-labelledby="title">\n'
            f'<title id="title">{escape(self.title)}</title>\n'
            f'<rect width="360" height="{self.y}" fill="#fbfaf3"/>\n'
            f'<g font-family="system-ui, sans-serif">\n{content}\n</g>\n</svg>\n'
        )


def loop(points, color="violet", dashed=False):
    return (points + points[:1], color, dashed)


def axes(point, origin, across, normal):
    delta = difference(point, origin)
    return dot(delta, across), dot(delta, normal)


def side(p):
    return p[2], p[1]


def front(p):
    return p[0], p[1]


command = "docs/correspondencing/conjoint-cr168-round-one-calibrationing-three-bumps-ribbon-passageway-2026-12-21.md"
assert b"continues STRAIGHT AHEAD" in read(CORRECTIVE, command)
arch = "lib/public_situation_machine_turn_zero/architecture/"
read(GOBBS, arch + "collar_registration.ex")
register = read(GOBBS, arch + "groundward_upstanding.ex")
assert b"stations: [0, 1, 4, 5]" in register
assert b"bound_intervals: nil" in read(GOBBS, arch + "at_rest_receiving_course.ex")

relation = json.loads(read(GOBBS, "priv/grounding/twentieth/twentieth-c-relationings.json"))
needle = relation["tongue"]["needle"]["shaft"]
gauge_axes = {key: [relation["direction"][key][part] for part in ("from", "toward")]
              for key in ("up", "out")}
historical = archive("cr154-xxv-plates/native-probe.json")
leaves = archive("two-leaves-cr164-xxv.json")
carriage = archive("same-material-cr163-xxv.json")
optics = archive("airiness-gauge-cr165-xxv.json")
toes = archive("toe-curvature-cr166-xxv.json")
stage = archive("stage-lily-cr167-xxv.json")
fields = ("xtToXt", "xtTowardYt", "ytToXt", "ytTowardYt")
collar = {chart: historical["charts"][chart]["collar"] for chart in ("A", "B")}
if len(sys.argv) > 1:
    exact = json.loads(Path(sys.argv[1]).read_text())
    assert exact["build"] == "277d9cbadd44247c5246e97564394be628b4db94"
    for chart, previous in collar.items():
        actual = exact["charts"][chart]["collar"]
        for key in fields:
            assert all(dist(a, b) < 1e-12 for a, b in zip(previous[key], actual[key]))
        assert dist(previous["pinning"]["terminal"], actual["pinning"]["terminal"]) < 1e-12
        assert exact["charts"][chart]["bar"] == historical["charts"][chart]["bar"]
        assert exact["charts"][chart]["seam"] == historical["charts"][chart]["seam"]

for current in collar.values():
    assert all(abs(dist(*current[k]) - 6) < 1e-12 for k in fields)
    assert current["ytToXt"] == current["xtTowardYt"][::-1]
    assert current["ytTowardYt"][0] == current["pinning"]["terminal"]
for key in fields:
    assert all(dist(b_point(a), b) < 1e-12 for a, b in zip(collar["A"][key], collar["B"][key]))

opening = collar["A"]["xtToXt"][0]
terminal = collar["A"]["ytTowardYt"][0]
colors = ["teal", "violet", "violet", "red"]

s = Sheet("05", "Collar and THREE Bumps", "SIX EX-TENTS · reciprocal station offices")
for chart, projector in [("A", lambda p: (p[0] - .45 * p[2], p[1] + .25 * p[2])),
                         ("B", lambda p: (-p[0] + .45 * p[1], -p[2] + .25 * p[1]))]:
    lines = collar[chart]
    s.view(f"{chart} · signed Collar comparison", [(lines[k], c, i == 2) for i, (k, c) in enumerate(zip(fields, colors))],
           projector, [("P", lines[fields[0]][0], -12, 5), ("T", lines[fields[3]][0], 6, 7),
                       ("XT", lines[fields[0]][1], -16, 14), ("YT", lines[fields[1]][1], 6, 1)])
s.note("Separate signed routes", [
    "Teal · P → P+6X  /  XT TO XT",
    "Violet · P → P+6Y  /  XT TOWARD YT",
    "Reverse · P+6Y → P  /  YT TOWARD XT",
    "Rust · T → T+6Y  /  YT TOWARD YT",
    f"P to terminal T: {dist(opening, terminal):.3f} EX-TENTS.",
])
s.note("Nominal stations · ONE–THREE–ONE", [
    "0→1 · 0–.50 · Large / Big",
    "1→4 · .50–2.00 · Medium",
    "4→5 · 2.00–2.50 · Little",
    "Rotate the view, preserve endpoint office.",
    "Keep Groundward ONE and Bar FOUR.",
    "Loaded Seat Cushion ledger remains open.",
])
s.save("xxv-05-circuit.svg")

planes = leaves["native"]["planes"]
mouth = leaves["native"]["points"]["mouth"]
slate = carriage["cage_slate"]["slate_point_a"]
bar = historical["charts"]["A"]["bar"]
seam = historical["charts"]["A"]["seam"]
incoming = [mouth, slate]
bar_plane = cut_z(incoming, bar[0][2])
closest_bar = nearest(bar_plane["point"], bar)
bar_gap = dist(bar_plane["point"], closest_bar)
assert bar_gap > 1
assert face_margin(slate, planes["slate"]) > 0
# The independently filed Cage→Slate direct comparison has positive separation
# and cannot fit the opening under the filed .04-vs-.015 clearance condition.
cage = carriage["cage_slate"]
assert cage["mounted_passage"] is None and cage["ribbon_minus_opening"] > 0
assert not bar_plane["finite"]
reverse = cut_z(incoming[::-1], bar[0][2])
assert dist(bar_plane["point"], reverse["point"]) < 1e-12
assert abs(bar_plane["t"] + reverse["t"] - 1) < 1e-12

samples = leaves["leaves"]["ISSUING FORTH"]["paired"]["A"]
selected = [samples[i] for i in (0, 20, 40)]
section_rows = [{"forward": sample, "reverse": reverse_frame(sample),
                 "chart_B": {"center": b_point(sample["center"]),
                             "tangent": b_vector(sample["tangent"]),
                             "width_dir": b_vector(sample["across"]),
                             "normal": b_vector(sample["up"])}} for sample in selected]
s = Sheet("06", "Straight incoming Ribbon", "Corrective PRINT · mounted fit remains open")
s.view("A elevation · +Z right, +Y up",
       [([mouth, slate], "teal", False), ([slate, bar_plane["point"]], "teal", True),
        (bar, "red", False), loop(planes["slate"]), ([cage["opening_a"]], "quiet", False),
        (needle, "violet", False), ([relation["seam"]["throat"]], "quiet", False)],
       side, [("Mouth", mouth, -45, 3), ("Cage", cage["opening_a"], 6, 3),
              ("Slate", slate, 8, -7), ("Bar", bar[0], 8, 13), ("Needle", needle[-1], -38, -6)])
s.view("A at Monitor · +X right, +Y up",
       [loop(planes["slate"]), (bar, "red", False), (seam, "quiet", True),
        ([bar_plane["point"]], "teal", False), ([bar_plane["point"], closest_bar], "red", True)],
       front, [("projected ray", bar_plane["point"], 7, -4), ("Bar", bar[0], 8, -6)])
s.view("B at Monitor · −XB right, −ZB up",
       [loop([b_point(p) for p in planes["slate"]]),
        ([b_point(p) for p in bar[::-1]], "red", False),
        ([b_point(p) for p in [closest_bar, reverse["point"]]], "red", True),
        ([b_point(reverse["point"])], "teal", False)],
       lambda p: (-p[0], -p[2]),
       [("return cut", b_point(reverse["point"]), 7, -4), ("Bar", b_point(bar[-1]), 6, -6)])
s.note("Two candidate contacts checked", [
    f"Slate centre · +{face_margin(slate, planes['slate']):.3f} face margin.",
    f"Straight extension · Bar MISS {bar_gap:.3f}.",
    f"Cage clearance shortage · {cage['ribbon_minus_opening']:.3f}.",
    "Reverse recovers the cut and flips travel.",
    "Elected Line + same authored ID absent.",
    "Native bound_intervals stays empty.",
])
for station, sample in zip(("Issued start", "Middle", "Issued end"), selected):
    origin, across, normal = [sample[k] for k in ("center", "across", "up")]
    s.view(f"Trial · {station} · width {sample['width']:.3f}",
           [loop(sample["corners"]), ([sample["left"], sample["right"]], "teal", False)],
           lambda p: axes(p, origin, across, normal), height=105)
s.note("Signed section disposition", [
    "Trial frames · width, normal and tangent.",
    "Their source is CR-164 prepared geometry.",
    "Incoming correction · straight ahead.",
    "Needle, S-E-A-M and Bar mount open.",
    "Later rotation, angle and hand unassigned.",
])
s.save("xxv-06-passage.svg")

matrix = optics["seat_and_perch"]
owner_a = matrix["charts"]["A"]
wall = matrix["longhouse_wall"]
up0 = [owner_a["eye"], owner_a["optical_hits"][-1]]
up1 = [wall["perch"], wall["target"]]
assert abs(dist(up0[-1], up1[-1]) - wall["distinct_from_opening"]) < 1e-12
doll = toes["specimen"]["rows"][0]
toe_line = [toe["point"] for toe in doll["toes"]]
v = difference(*toe_line[::-1])
guide_proj = advance(toe_line[0], v, dot(difference(doll["guide"], toe_line[0]), v) / dot(v, v))
off_chord = dist(doll["guide"], guide_proj)
assert abs(2 * off_chord - doll["half_turn_guide_residual"]) < 1e-12

s = Sheet("07", "UP receivers and Doll", "OAG · UP BY and OUT BY stay distinct")
rays = [(up0, "teal", False), (up1, "violet", False),
        ([matrix["doll_forward"]["point"]], "red", False), ([wall["from_perch"]["point"]], "red", False)]
s.view("A signed receivers · +Z right, +Y up", rays, side,
       [("Eye", up0[0], 4, 7), ("NINTH", up0[-1], 7, 2),
        ("Perch", up1[0], -37, 4), ("Wall", up1[-1], 8, 5)])
s.view("B reverse · +YB right, −ZB up",
       [([b_point(p) for p in path[::-1]], c, d) for path, c, d in rays],
       lambda p: (p[1], -p[2]), [("UP BY", b_point(up0[-1]), 7, 2), ("Wall", b_point(up1[-1]), 8, 5)])
s.view("OAG axes A · +Z right, +Y up",
       [(gauge_axes["up"], "teal", False), (gauge_axes["out"], "violet", False)],
       side, [("UP BY", gauge_axes["up"][-1], 6, 1),
              ("OUT BY", gauge_axes["out"][-1], 7, 1)])
s.note("Independent finite refusals", [
    f"Receiver separation · {wall['distinct_from_opening']:.3f}.",
    f"NINTH Doll MISS  {matrix['doll_forward']['edge_margin']:.3f} / {matrix['doll_inverse']['edge_margin']:.3f}.",
    f"Wall Doll MISS  {wall['from_perch']['edge_margin']:.3f} both ways.",
    "UP BY · named receiver comparisons.",
    "OUT BY · independent Gauge direction.",
])
s.view("Doll specimen · two Toes and guide",
       [(toe_line, "teal", False), ([guide_proj, doll["guide"]], "red", True), ([doll["guide"]], "red", False)],
       side, [("Lead", toe_line[0], -28, 5), ("Trail", toe_line[1], 5, 4), ("Guide", doll["guide"], 5, -2)])
s.note("Off-chord witness", [
    f"Specimen guide offset · {off_chord:.3f}.",
    f"Half-turn guide error · {2 * off_chord:.3f}.",
    "Historical specimen gives no loaded lock.",
    "Whole Guide 90° and local normal 101.25°",
    "have separate axes and support evidence.",
])
s.save("xxv-07-receivers.svg")

evidence = {
    "sources": SOURCES, "collar": collar, "axis_units": "EX-TENTS",
    "planned_incoming": {"straight": True, "incoming_twist_degrees": 0, "later_twist": None,
                         "mounted_transform": None, "clearance": None},
    "stations": [[0, 1, 0, .5], [1, 4, .5, 2], [4, 5, 2, 2.5]],
    "measurements": {"PIN_to_terminal": dist(opening, terminal), "slate_center_margin": face_margin(slate, planes["slate"]),
                     "monitor_plane_forward": bar_plane, "monitor_plane_reverse": reverse,
                     "nearest_bar_point": closest_bar, "bar_gap": bar_gap, "bar": bar, "seam": seam,
                     "needle": needle, "distinct_seam_throat": relation["seam"]["throat"],
                     "cage_minus_ribbon_margin": -cage["ribbon_minus_opening"], "bound_intervals": None,
                     "body_landmarks": leaves["native"]["points"], "both_A_references":
                         {"operational_eye": owner_a["eye"], "independent_filed_A":
                          archive("cr168-xxv/evidence.json")["seated"]["independent_local_filed"]["A"]},
                     "spatial_sections": section_rows},
    "receivers": {"A": [up0, up1], "B_reverse": [[b_point(p) for p in route[::-1]] for route in (up0, up1)],
                  "finite_controls": matrix, "gauge_axes_A": gauge_axes, "Doll_specimen": doll, "guide_off_chord": off_chord,
                  "guide_half_turn": 2 * off_chord, "guide_mounted": None,
                  "local_guide_normal_comparison_degrees": stage["connected"]["historical_loop_to_near_normal_angle"]},
}
(HERE / "evidence.json").write_text(json.dumps(evidence, indent=2, ensure_ascii=False) + "\n")
