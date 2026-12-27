"""Four static plates, with data from native.exs and solve.py. No live controls."""

import json, math, sys
from html import escape
from pathlib import Path
import numpy as np

root = Path(__file__).resolve().parent
out = root if len(sys.argv) == 1 else Path(sys.argv[1])
w, r = [json.loads((root / f).read_text()) for f in ("witness.json", "readings.json")]
a = np.array
ink = "#112f3b"
grey = "#46616b"
bg = "#f6f5ef"
teal = "#007469"
blue = "#2755a1"
gold = "#ad5906"
red = "#b03731"
lt = "#d7dfdc"
white = "#ffffff"


def text(x, y, label, sz=20, fill=ink, weight=400, anchor="start", mono=False):
    font = "DejaVu Sans Mono" if mono else "DejaVu Sans"
    put(
        f'<text x="{x}" y="{y}" font-family="{font}, sans-serif" fill="{fill}" font-weight="{weight}" font-size="{sz}" text-anchor="{anchor}">{escape(str(label))}</text>'
    )


def tag(x, y, v, col=grey):
    text(x, y, v, 16, col, 700)


def rect(x, y, W, H, fill=white):
    put(f'<rect x="{x}" y="{y}" width="{W}" height="{H}" rx="10" fill="{fill}"/>')


def path(points, col=ink, lw=2, fill="none", alpha=1, dash="none"):
    coords = " ".join(f"{x:.4f},{y:.4f}" for x, y in points)
    put(
        f'<polyline points="{coords}" fill="{fill}" fill-opacity="{alpha}" stroke="{col}" stroke-width="{lw}" stroke-linejoin="round" stroke-linecap="round" stroke-dasharray="{dash}"/>'
    )


def line(x, y, u, v, col=lt, lw=2):
    path([(x, y), (u, v)], col, lw)


def dot(pt, col=ink, rad=6, fill=white, sw=3):
    x, y = pt
    put(
        f'<circle cx="{x}" cy="{y}" r="{rad}" stroke="{col}" fill="{fill}" stroke-width="{sw}"/>'
    )


def start(n, ttl, sub):
    global o, put
    o = []
    put = o.append
    put(
        f'<svg xmlns="http://www.w3.org/2000/svg" width="1440" height="960" viewBox="0 0 1440 960" role="img"><title>{escape(ttl)}</title><desc>{escape(sub)}</desc>'
    )
    rect(0, 0, 1440, 960, bg)
    rect(40, 30, 54, 49, ink)
    text(67, 64, f"0{n}", 24, white, 700, "middle")
    text(114, 68, ttl, 39, ink, 700)
    text(42, 113, sub, 20, grey)
    tag(1170, 48, "CR–292   /   STATION 26")
    tag(1170, 74, "PROJECTIONING-ER MOBS", teal)


A = w["charts"]["A"]
R = r["charts"]["A"]


def arrow(p, q, col=ink, lw=3):
    d = a(q) - a(p)
    u = d / np.linalg.norm(d)
    n = a([-u[1], u[0]])
    path([p, q], col, lw)
    path([q - u * 11 + n * 5, q, q - u * 11 - n * 5], col, lw)


def finish(name, note):
    line(42, 875, 1398, 875)
    text(45, 919, "AT REST YELLOW    /    TURN ZERO", 16, gold, 700)
    text(1394, 919, note, 17, grey, 400, "end")
    put("</svg>")
    (out / (name + ".svg")).write_text("\n".join(o) + "\n")


def face(points, col, marks):
    path([*points, points[0]], col, 3, col, 0.065)
    for i in (0, 1):
        path([points[i], points[i + 2]], col, 1.5, dash="6 5")
    for p, label in zip(points, marks):
        dot(p, col, 14)
        text(p[0], p[1] + 5, label, 15, col, 700, "middle")
    dot(a(points).mean(axis=0), gold, 7)


start(
    1,
    "Which way is HERE?",
    "A half-turn changes which edge is up. Keep both origins, the four corners and the center available for the way back.",
)
rect(40, 142, 790, 394)
tag(66, 178, "01    /    A SINGLE SCREEN   ·   OPPOSITE READ AT 180°", teal)
for x, side, marks, col in [
    (208, "FROM HERE", "ABCD", teal),
    (660, "OVER ACROSS", "DCBA", blue),
]:
    pts = a([[x - 101, 444], [x + 101, 444], [x + 101, 242], [x - 101, 242]])
    face(pts, col, marks)
    text(x, 213, side, 17, col, 700, "middle")
    text(
        x,
        494,
        "u   /   v   /   n" if x == 208 else "u   /   −v   /   −n",
        19,
        col,
        700,
        "middle",
    )
arrow((352, 306), (512, 306), blue)
arrow((512, 380), (352, 380), teal)
text(431, 281, "carry the point", 17, blue, 600, "middle")
text(431, 413, "return it", 17, teal, 600, "middle")
text(431, 348, "5  ·  center", 17, gold, 700, "middle")
rect(849, 142, 551, 394)
tag(874, 178, "02    /    SIDE SECTION   ·   A   /   UP AND +Z", teal)


# True equal-axis section for the tilted square.
def yz(p):
    return (1006 + 74 * (p[2] + 3), 454 - 74 * p[1])


for i in (0, 1, 2, 3):
    path([(908, 454 - 74 * i), (1328, 454 - 74 * i)], lt, 1)
    text(895, 460 - 74 * i, i, 15, grey)
q = R["faces"]["common"]
p0, p1 = map(yz, q["four"][::2])
path([p0, p1], teal, 6)
for p in (p0, p1):
    dot(p, teal)
c = yz(q["center"])
p = yz(w["here"]["ground"])
arrow(p, c, gold)
dot(c, gold, 7)
dot(p, ink)
text(967, 484, "Ground", 17)
text(925, 276, "1.75 UP", 18, gold, 700)
text(1086, 364, "0.9125 OUT⊥", 17, gold, 700)
text(1042, 223, "4 × 4", 24, teal, 700)
text(1215, 253, "upper", 16, teal)
text(1215, 275, "edge", 16, teal)
text(1196, 483, "+Z  →", 17, grey)
rect(40, 554, 1360, 297)
tag(67, 592, "03    /    NEAR  →  REAR", blue)
for x, z, label in [(192, 0, "front"), (286, 1, "rear")]:
    line(x, 646, x, 748, blue, 6)
    dot((x, 697), blue)
    text(x, 631, label, 17, blue, 600, "middle")
arrow((178, 697), (102, 697), grey)
arrow((300, 697), (375, 697), grey)
text(237, 682, ".04", 17, ink, 700, "middle")
text(237, 781, "1.8 × 1.5   /   gap enlarged", 17, grey, 400, "middle")
text(237, 814, "−Z     outward     +Z", 18, ink, 700, "middle")
line(442, 582, 442, 824)
tag(468, 592, "04    /    WHICH RAY AT NINTH?", blue)
e = w["perch"]["optics"]["eye"]


def eye(p):
    return (494 + 54 * (p[2] + 3), 765 - 54 * (p[1] - 1.63))


for key in ("ninth", "ninthRear"):
    pts = R["faces"][key]["four"]
    path([eye(pts[0]), eye(pts[2])], ink, 4)
p = eye(e["from"])
arrow(p, eye(A["opening"]["eye"]["finite"]["point"]), red)
arrow(p, eye(e["hits"][1]["point"] + a([0, 0.38, 0.351])), teal)
dot(p, ink)
for hit in e["hits"][:2]:
    dot(eye(hit["point"]), teal, 4)
text(659, 659, "aimed", 17, teal, 700)
text(659, 685, "two hits", 17, teal)
text(629, 772, "straight miss", 17, red, 700)
text(492, 814, "Eye 1.63   /   section at true scale", 17, grey)
line(882, 582, 882, 824)
tag(908, 592, "05    /    KEEP THE TWO VIEWS APART", blue)
for i, t in enumerate(
    [
        "Table Camera from (6, 6, −2)",
        "toward the inclined center.",
        "Perch view uses a separate opening.",
        "A successful aim leaves the other",
        "owner’s HERE and grant outstanding.",
    ]
):
    text(908, 638 + i * 39, t, 19, ink if i < 3 else gold, 600 if i in (0, 2) else 400)
finish(
    "here",
    "Screen comparison only    /    SIX + SIX = TWELVE    /    EIGHT Flat over across    /    no second owner inferred",
)

start(
    2,
    "How much of ONE can I see?",
    "Keep XT ZERO where it is. Turn the YT bearing from UP toward perpendicular OUT. The shortfall is measured vertically.",
)
rect(40, 142, 647, 709)
tag(66, 181, "01    /    FIXED PIVOT   ·   NORMALIZED SECTION", teal)
zero = a([140.0, 663.0])


def proj(deg):
    t = math.radians(deg)
    return zero + 386 * a([math.sin(t), -math.cos(t)])


tip = proj(45)
path([proj(x) for x in range(91)], lt, 3)
path([proj(0), [tip[0] + 98, proj(0)[1]]], grey, 1.5, dash="4 6")
path([zero, tip, [tip[0], zero[1]], zero], teal, 1, teal, 0.07)
arrow(zero, zero + [0, -415], ink)
arrow(zero, zero + [427, 0], ink)
path([zero, proj(22.5)], blue, 2, dash="7 6")
path([zero, tip], teal, 5)
path([tip, [tip[0], zero[1]]], teal, 2, dash="6 6")
path([tip, [510, tip[1]]], grey, 1.5, dash="5 6")
for p, col in ((proj(0), ink), (proj(22.5), blue), (tip, teal), (zero, gold)):
    dot(p, col, 7)
path([[490, 277], [502, 277], [502, tip[1]], [490, tip[1]]], gold, 3)
text(516, 329, ".292893", 22, gold, 700)
text(516, 356, "UP left", 17, gold)
text(124, 230, "UP", 18, ink, 700)
text(113, 283, "1", 19, ink, 700, "end")
text(299, 316, "22½°", 17, blue, 700)
text(114, 396, ".7071", 17, teal, 700, "end")
path([(140, tip[1]), tip], teal, 1.5, dash="4 6")
text(393, 455, "45°", 20, teal, 700)
text(290, 454, "ONE", 21, teal, 700)
text(91, 704, "XT ZERO", 18, gold, 700)
text(413, 699, ".7071", 17, teal, 700, "middle")
text(562, 699, "OUT⊥", 18, ink, 700, "middle")
text(67, 760, "At M = 1.10 only if the scale is compatible", 20, ink, 600)
text(67, 804, ".777817459 UP  +  .322182541 left  =  1.10", 20, gold, 700)
rect(704, 142, 696, 709)
tag(733, 181, "02    /    THREE REFERENCE FACES   ·   ACTUAL HELD", teal)
text(734, 215, "Aiming at each center hits. Equal UP and OUT⊥ misses.", 19)
for i, (key, label) in enumerate(
    [
        ("near_actual", "Gallery  →  Near front"),
        ("down_under_originating_actual", "Ground  →  inclined Square"),
        ("down_under_upstanding_actual", "Reliable HERE  →  NINTH"),
    ]
):
    trial = R["offices"][key]["trials"]
    hit = trial["equal"]
    u, v = hit["uv"]
    y = 243 + 166 * i
    line(732, y, 1370, y)
    text(733, y + 36, label, 21, ink, 700)
    text(733, y + 70, "center run   %.6f" % trial["center"]["parameter"], 18, teal, 600)
    text(733, y + 99, "45° plane    %.6f" % hit["parameter"], 18, red, 600)
    text(733, y + 129, "UV    (%.6f,  %.6f)" % (u, v), 17, grey, 400, mono=True)
    x = 1151

    def uv(a1, b1):
        return (x + 107 * a1, y + 144 - 107 * b1)

    facepts = [uv(*p) for p in [(0, 0), (1, 0), (1, 1), (0, 1), (0, 0)]]
    path(facepts, teal, 2, teal, 0.07)
    path([uv(0.5, 0.5), uv(u, v)], red, 1.5, dash="4 6")
    dot(uv(0.5, 0.5), teal, 6)
    dot(uv(u, v), red, 6)
line(732, 741, 1370, 741)
text(733, 779, "Only the first plane falls within a unit run.", 20, ink, 700)
text(733, 815, "Each office still needs its owner’s pivot map and face.", 18, grey)
finish(
    "one",
    "Green dot    /    aimed center          Red dot    /    equal bearing outside the finite face          UV plots normalized",
)

start(
    3,
    "Can I follow this very E?",
    "The /02 writer issued one E in a local example. Follow the extent first. The letter studies below have their own source addresses.",
)
rect(40, 142, 1360, 341)
tag(
    65,
    178,
    "01    /    ONE ORIGINAL   ·   MARK 1   ·   EXTENT [0, 1]   ·   LOCAL TURN 0 → 1",
    teal,
)
for i, item in enumerate(A["material"]["crossing"]["faces"]):
    x = 228 + 308 * i
    col = teal if i == 0 else gold

    def pixel(uv):
        return (x + 195 * (uv[0] - 0.5), 318 - 195 * (uv[1] - 0.5))

    frame = [pixel(uv) for uv in [(0, 0), (1, 0), (1, 1), (0, 1), (0, 0)]]
    path(frame, lt, 2, bg)
    pts = [pixel(p["uv"]) for p in item]
    path([*pts, pts[0]], col, 2, col, 0.09)
    for pt in pts:
        dot(pt, col, 4)
    text(x, 327, "E", 27, col, 700, "middle")
    text(
        x,
        452,
        ["depth 0   /   on Screen", "depth 1   /   off Screen"][i],
        18,
        col,
        700,
        "middle",
    )
arrow((343, 318), (418, 318), grey)
line(727, 202, 727, 452)
tag(768, 226, "SAME UV     /     DIFFERENT DEPTH", blue)
text(768, 270, "Both span .375 to .625 in u and v.", 23, ink, 700)
text(768, 313, "The outline follows the four issued corners.", 19)
text(768, 345, "E labels the extent on each face.", 19)
text(768, 393, "The Stage reader retains the Road identity.", 19, teal, 700)
text(768, 427, "No elected glyph placement or Detent receipt.", 19, gold, 700)
rect(40, 500, 727, 351)
tag(66, 538, "02    /    FILED E3   ·   THE   /   STAGE STUDY ONLY", blue)
for seg in A["e"]["face_on"]:
    path([a([201, 679]) + a(p) * [200, -200] for p in seg], blue, 8)
arrow((338, 680), (431, 680), grey)


def stage(p):
    u, v, z = a(p) - a(A["e"]["frame_origin"])
    return [572 + u * 98 + v * 178, 679 - u * 174 + z * 79 + v * 23]


for seg in A["e"]["paths"]:
    path([stage(p) for p in seg], teal, 8)
text(201, 804, "face-on strokes", 18, blue, 600, "middle")
text(572, 804, "spatial paths", 18, teal, 600, "middle")
rect(785, 500, 615, 351)
tag(811, 538, "03    /    E BEARING   ·   DEVELOPED LENGTH", teal)
t = A["turning"]
u = 835 + 522 * t["developed_to_e"] / 2
line(835, 624, u, 624, teal, 9)
line(u, 624, 1357, 624, blue, 9)
for x, lab in ((835, "start"), (u, "E"), (1357, "ZERO")):
    dot((x, 624), gold, 6)
    text(x, 600, lab, 17, ink, 700, "middle")
text(911, 659, "2 − √2", 18, teal, 700, "middle")
text(1173, 659, "√2", 18, blue, 700, "middle")
for i, s in enumerate(A["samples"]):
    x = 863 + i * 114
    yes = s["read"]["meeting"]
    dot((x, 739), teal if yes else grey, 9, teal if yes else white)
    text(
        x,
        713,
        ["touch", "rest", "+ .001", "repeat", "reverse"][i],
        16,
        ink,
        600,
        "middle",
    )
text(
    1093,
    796,
    "One strict forward meeting in the sweep control.",
    18,
    ink,
    600,
    "middle",
)
finish(
    "passage",
    "A legible study can be staged for comparison. A mounted crossing still requires the same authorized occurrence.",
)

start(
    4,
    "What counted as a visit?",
    "One TERM can take several TURNS. These are public lesson fixtures. Keep the recorded decision, including a decline or a return.",
)
rect(40, 142, 1360, 447)
tag(67, 181, "01    /    AUTHOR’S TWO TERMS   ·   ORDER C A B", teal)
for i, phrase in enumerate(r["lesson"]):
    text(
        66 + i * 477,
        227,
        ("1     [14–25]     " if not i else "2     [28–38]     ") + phrase,
        23,
        ink,
        700,
    )
dot((1071, 219), teal, 7, teal)
text(1089, 225, "visit", 17, grey)
dot((1193, 219), grey, 7)
text(1210, 225, "decision only", 17, grey)
for j, route in enumerate(w["lesson"]["routes"]):
    y = 289 + 81 * j
    tag(68, y + 6, ["DIRECT", "DECLINE", "RETURN", "REVISIT"][j], blue)
    for i, s in enumerate(route):
        x = 248 + i * 134
        if i:
            arrow((x - 116, y), (x - 16, y), lt, 2)
        col = (
            teal
            if s["visit"]
            else gold
            if s["decision"] in ["decline", "cancel"]
            else grey
        )
        dot((x, y), col, 9, col if s["visit"] else white)
        label = s["decision"] + dict(
            start=" 1", resume=" 1", enter=" ↗", **{"continue": " 2"}
        ).get(s["decision"], "")
        text(x, y + 32, label, 17, col, 700, "middle")
rect(40, 608, 699, 245)
tag(66, 645, "02    /    THE CONDITION AND ITS RESULT", teal)
for i, v in enumerate(
    [
        "Help opens a choice. Enter visits the comparison.",
        "Resume returns to the exact mark at 14.",
        "A separate seated test returns only after passage.",
        "Touch, reverse, stale and empty stay unevaluated.",
    ]
):
    text(66, 693 + 39 * i, v, 19, ink if i < 2 else grey)
rect(757, 608, 643, 245)
tag(782, 645, "03    /    ROAD TO FINITE GAUGE    ·    /02", blue)
res = R["ticks_at_reference_only"]["forward"]["residual"]
line(810, 731, 1346, 731, red, 3)
dot((810, 731), blue, 7)
dot((1346, 731), teal, 7)
text(792, 700, "Road", 17, blue, 700)
text(1366, 700, "Gauge", 17, teal, 700, "end")
text(1083, 707, "+%.9f" % res, 24, red, 700, "middle")
text(1083, 779, "Nearest filed gap   /   zero finite contacts", 19, ink, 600, "middle")
text(
    1083,
    819,
    "A tick moves the reading. Arrival remains held.",
    18,
    grey,
    400,
    "middle",
)
finish(
    "turns",
    "Synthetic traces only    /    4 courses    /    20 decisions    /    no visitor history or owner grants",
)
