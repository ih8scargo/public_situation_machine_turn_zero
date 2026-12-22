"""Generate the Machine Atlas Round ONE SVGs and historical crosswalk."""
import argparse
import csv
from html import escape
from itertools import product
import json
from math import dist, sqrt
from pathlib import Path
import subprocess
from textwrap import wrap

REPO = "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/"
SEAL = "b97e6730c5febbf6179318cc4e7e4c1e5b199d40"
STAGE_SEAL = "03e356429609ce12a2f623da522b338eae709c64"
COMPOSITION = "docs/architecture/inspectioning/one-working-machine/composition.json"
OPERATING = COMPOSITION.replace("composition.json", "operating-witness.json")
HALL = "docs/engineering/hardening-appliance-hallway/"
BILL = HALL + "bill-xxii-janusite-atlas/"
STAGE = "8e4722065c24a93de0e7d1af321cbb5b335952c2"
ORIGINAL = "e8a74e8e9149d04d3e90a0b3ab2ef94102abcf1a"
FITMENT = "54d9cbbe0df27897b76172fb728bc93ed4f879c1"
SNAIL = "1658f3de3d36a23268c67e0e1ddfe239ae9c590c"
SEAM = "87ed16f55015016e6226cdcfd8f8eb8a23115216"
TOE = "4ca208b77ef8247c3c0f6090d7fcc8dd46ee961b"
PALETTE = {"source": "#176357", "comparison": "#235880", "hold": "#ac4629",
           "reference": "#67645c", "focus": "#674480"}
X, Y, Z = (1, 0, 0), (0, 1, 0), (0, 0, 1)
ISO = ((1/sqrt(2), 0, -1/sqrt(2)), (1/sqrt(6), 2/sqrt(6), 1/sqrt(6)))


def git(*args):
    return subprocess.check_output(["git", *args], text=True)


def from_git(ref, path):
    return json.loads(git("show", ref + ":" + path))


def link(ref, path):
    return REPO + ref + "/" + path


def dot(a, b):
    return sum(x*y for x, y in zip(a, b))


def cross(a, b):
    u, v, w = a
    x, y, z = b
    return [v*z-w*y, w*x-u*z, u*y-v*x]


def add(a, b):
    return [x+y for x, y in zip(a, b)]


def sub(a, b):
    return [x-y for x, y in zip(a, b)]


def mul(a, factor):
    return [x*factor for x in a]


def fmt(numbers, places=3):
    return "(" + ", ".join(format(x, f".{places}f").rstrip("0").rstrip(".") or "0" for x in numbers) + ")"


def box_edges(bounds):
    for axis in range(3):
        for sides in product((0, 1), repeat=2):
            left = list(sides)
            right = list(sides)
            left.insert(axis, 0)
            right.insert(axis, 1)
            yield [[bounds[choice[i]][i] for i in range(3)] for choice in (left, right)]


def source_paths(part, section=None):
    for shape in part["shapes"]:
        kind = shape["kind"]
        if kind == "globe":
            continue  # The filed COB's meridian paths already carry its measured silhouette.
        points = shape["points"]
        if section is None:
            if kind == "box":
                yield from box_edges(points)
            else:
                yield points + points[:1] if kind == "face" else points
        else:
            axis, position = section
            if kind == "box":
                if points[0][axis] <= position <= points[1][axis]:
                    indices = [i for i in range(3) if i != axis]
                    corners = []
                    for l, r in ((0, 0), (1, 0), (1, 1), (0, 1), (0, 0)):
                        corner = [position]*3
                        corner[indices[0]] = points[l][indices[0]]
                        corner[indices[1]] = points[r][indices[1]]
                        corners.append(corner)
                    yield corners
            else:
                span = points + points[:1] if kind == "face" else points
                hits = []
                for a, b in zip(span, span[1:]):
                    da, db = a[axis]-position, b[axis]-position
                    if abs(da) < 1e-10 and abs(db) < 1e-10:
                        yield [a, b]
                    elif da*db <= 0:
                        hits.append(add(a, mul(sub(b, a), da/(da-db))))
                if kind == "face" and len(hits) > 1:
                    yield hits
                else:
                    yield from ([p] for p in hits)


def extent(bounds):
    return sub(bounds[1], bounds[0])


class Plate:
    width = 500

    def __init__(self, code, title, status):
        self.title = title
        self.code = code
        self.elements = []
        self.text(24, 35, f"{code}   |   THE MACHINE ATLAS   ·   ROUND ONE", "k")
        self.y = self.lines(title, 24, 79, "h", 26, 34) + 9
        self.y = self.lines(status, 24, self.y, "status", 41, 21) + 14

    def text(self, x, y, text, css="copy"):
        self.elements.append(f'<text class="{css}" x="{x:.2f}" y="{y:.2f}">{escape(str(text))}</text>')

    def lines(self, words, x, y, css, chars, pitch):
        for line in wrap(words, width=chars, break_long_words=False, break_on_hyphens=False):
            self.text(x, y, line, css)
            y += pitch
        return y

    def note(self, name, words, style="text"):
        self.text(24, self.y, name, "label" if style == "text" else "status")
        self.y = self.lines(words, 24, self.y+26, "copy", 48, 23) + 10

    def rect(self, x, y, w, h, css):
        self.elements.append(f'<rect class="{css}" x="{x:.2f}" y="{y:.2f}" width="{w:.2f}" height="{h:.2f}"/>')

    def poly(self, points, color, size=2, dashed=False):
        if len(points) == 1:
            x, y = points[0]
            self.elements.append(f'<circle cx="{x:.2f}" cy="{y:.2f}" r="4" fill="{color}"/>')
            return
        xy = " ".join(f"{x:.2f},{y:.2f}" for x, y in points)
        dash = ' stroke-dasharray="5 4"' if dashed else ""
        self.elements.append(f'<polyline points="{xy}" fill="none" stroke="{color}" stroke-width="{size}"{dash}/>')

    def drawing(self, title, groups, plane, height=274, metric=True):
        self.text(24, self.y, title, "label")
        self.y += 13
        top = self.y
        self.rect(24, top, 452, height, "frame")
        u, v = plane
        paths = [(label, style, [[dot(p, u), dot(p, v)] for p in path])
                 for label, style, lines in groups for path in lines if path]
        points = [p for _, _, path in paths for p in path]
        x0, y0 = (min(p[i] for p in points) for i in range(2))
        x1, y1 = (max(p[i] for p in points) for i in range(2))
        s = min(408/max(x1-x0, 0.01), (height-55)/max(y1-y0, 0.01))
        x_margin = 24 + (452-s*(x1-x0))/2
        y_top = top + 15 + (height-51-s*(y1-y0))/2

        for label, style, path in paths:
            mapped = [(x_margin+s*(x-x0), y_top+s*(y1-y)) for x, y in path]
            self.poly(mapped, PALETTE[style], 1.6 if style == "reference" else 2.3, style == "hold")
        if metric:
            bar = 1 if 40 <= s <= 225 else (2 if s < 40 else .1)
            canvas_y = top + height - 18
            self.poly([(43, canvas_y), (43+bar*s, canvas_y)], "#1f3830", 2)
            self.text(55+bar*s, canvas_y+5, str(bar) + (" EX-TENT" if bar == 1 else " EX-TENTS"), "small")
        self.y += height+28
        names = [(label, style) for label, style, paths in groups if paths]
        for i, (label, style) in enumerate(names):
            x = 24 + (i % 2)*228
            y = self.y + (i//2)*23
            self.poly([(x, y-5), (x+16, y-5)], PALETTE[style], 3, style == "hold")
            self.text(x+23, y, label, "small")
        self.y += ((len(names)+1)//2)*23 + 20

    def shell(self, reading):
        view = reading["viewport"]
        coords = reading["panes"]
        W, H = view["width"], view["height"]
        scale = min(450/W, 480/H)
        offset = 24+(452-W*scale)/2
        top = self.y
        self.rect(offset, top, W*scale, H*scale, "frame")
        for office, css in (("canvas", "viewport"), ("things", "control"), ("comeAboard", "control"),
                             ("understage", "control")):
            region = coords[office]
            if not region or not region["visible"]:
                continue
            x, y, w, h = region["box"]
            visible_h = max(0, min(h, H-y))
            self.rect(offset+x*scale, top+y*scale, w*scale, visible_h*scale, css)
            if visible_h > 22:
                label = {"canvas": "Square Aperture", "things": "Things", "comeAboard": "Come Aboard",
                         "understage": "Understage"}[office]
                lower = 45 if office == "canvas" else 9
                label_text = label if w*scale >= 107 else ("Aboard" if office == "comeAboard" else label)
                self.text(offset+x*scale+9, top+y*scale + 13+lower, label_text, "small")
        lock = reading.get("nativeDisclosedLock")
        if lock and lock["visible"]:
            x, y, w, h = lock["box"]
            self.rect(offset+x*scale, top+y*scale, w*scale, h*scale, "disclosed")
            self.text(offset+x*scale+8, top+y*scale+13, "Disclosed LOCK", "small")
        self.y += H*scale + 34

    def finish(self, folder, source):
        start = (
            f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 500 {int(self.y)+58}" '
            'width="500" role="img" aria-labelledby="title">\n'
            f'<title id="title">{escape(self.code+" "+self.title)}</title>\n'
            '<style>text{font-family:system-ui,sans-serif;fill:#18342b}'
            '.h{font-size:31px;font-weight:750}.k{font-size:13px;font-weight:700;letter-spacing:1px}'
            '.status{font-size:17px;font-weight:720;fill:#8a381e}.label{font-size:20px;font-weight:720}'
            '.copy{font-size:17px}.small{font-size:14px;font-weight:570}'
            '.frame{fill:#fbfaf2;stroke:#a6a99c}.viewport{fill:#ebf0e5;stroke:#176357}'
            '.control{fill:#e8edf4;stroke:#235880}.disclosed{fill:#fff5ec;stroke:#ac4629;stroke-dasharray:4 3}</style>\n'
            '<rect width="100%" height="100%" fill="#f6f1e5"/>\n'
        )
        self.elements.append(f'<path d="M24 {self.y-4:.2f}H476" stroke="#89948b"/>')
        self.lines(source, 24, self.y+19, "small", 57, 18)
        (folder / (self.code + ".svg")).write_text(start + "\n".join(self.elements) + "\n</svg>\n")


def data(native, ordinary):
    stage = from_git(STAGE, BILL+"cr167-stage/evidence.json")
    legacy = from_git(SEAL, COMPOSITION)
    operating = from_git(SEAL, OPERATING)
    historic_parts = {p["id"]: p for p in legacy["things"]
                      if p["id"] in {"rp-computer", "pp-computer", "voice", "inkwell", "needle", "glass"}}
    return {
        "native": native, "stage": stage, "ordinary": ordinary,
        "historical_parts": historic_parts,
        "operating": {"frames": operating["assembly"]["frames"][:3],
                      "poses": [{key: p[key] for key in ("id", "index", "from", "toward", "operation", "acquired", "receipt")}
                                for p in operating["poses"]],
                      "source": OPERATING},
        "sources": {
            "marble_executable": "a23f16bccab4db793e5b18be0d6f7c94f27b726b",
            "stage_executable": "277d9cbadd44247c5246e97564394be628b4db94",
            "sealed_read": native["seal"],
            "stage_connected_return": link(STAGE_SEAL, HALL+"gobbs-groundward-standing/stage-cr167-xxxvi.md"),
            "composition": link(SEAL, COMPOSITION), "historical_framings": link(SEAL, OPERATING),
            "stage": link(STAGE, BILL+"cr167-stage/evidence.json"),
            "toe": link(TOE, BILL+"cr166-toes/evidence.json"),
            "sampling": link(SEAL, "lib/public_situation_machine_turn_zero/architecture/at_rest_scene.ex"),
        }
    }


def figures(m, folder):
    n, cage, stage = m["native"], m["historical_parts"], m["stage"]
    parts, four = n["things"], n["FOUR"]
    published = []

    def finish(p, source=None):
        p.finish(folder, source or "Native scene " + n["seal"][:8] + " · measurements and sources in the Atlas")
        published.append(p.code)

    def group(label, style, *names, cut=None):
        return label, style, [path for name in names for path in source_paths(parts[name], cut)]

    def historical(label, style, *keys):
        return label, style, [path for key in keys for path in cage[key]["paths"]]

    body = group("Seat / square axle", "source", "seat", "seat-axle")
    eye = group("Eye FOR Regarding", "focus", "regarding-eye")
    light = group("Independent Light", "comparison", "projectioning-light")
    seat = n["frame"]["seat"]
    real_pretend = historical("RP cabinet reference", "hold", "rp-computer")
    pretend_pretend = historical("PP volume reference", "hold", "pp-computer")
    groups = [
        group("Native EIGHT / SIX", "reference", "eight", "six"),
        group("NINTH / seated stock", "source", "ninth-perch", "seat", "seat-axle", "here"),
        group("Gallery / Table", "comparison", "gallery-floor", "table", "ROOMING/01", "groundward-cylinder"),
        group("COB / separate Doll", "focus", "cob", "doll-source"),
        real_pretend, pretend_pretend,
    ]
    p = Plate("A01-whole", "Whole Machine at rest", "SIGNED AXONOMETRIC · NATIVE AND FILED REFERENCES")
    p.drawing("Native A · orthographic axonometric", groups, ISO)
    p.note("Three Terrestrial Computers", "REAL REAL is the ordinary device wherever the Human operates. REAL PRETEND belongs below the Seat. PRETEND PRETEND projects from UP OVER ACROSS.")
    p.note("Mounting", "Dashed cabinet and volume are earlier placement references. No ordinary device is drawn inside the virtual world.", "hold")
    finish(p)

    p = Plate("A02-groundward", "Groundward plan", "NATIVE A · X/Z · EX-TENT")
    envelope = parts["eight"]["shapes"][0]["points"]
    p.drawing("X →    Z ↑", groups[:4], (X, Z))
    p.note("Datum and full stock", f"EIGHT bounds {fmt(envelope[0])} to {fmt(envelope[1])}. The Seat is A {fmt(seat)}.")
    p.note("Fixed plan", "Roundabout Gallery retains the eight source bearings. See C01 for the Floor, Door and the particular Pocketing.")
    finish(p)

    p = Plate("A03-elevation", "Side elevation", "NATIVE A · Z/Y · EX-TENT")
    p.drawing("Z →    Y ↑", [body, eye, light, group("NINTH / Table", "comparison", "ninth-perch", "table"),
                             group("Groundward rail", "reference", "rail"), real_pretend], (Z, Y))
    axle = parts["seat-axle"]["shapes"][0]["points"]
    p.note("Square axle and Eye", f"Axle bounds {fmt(axle[0])} to {fmt(axle[1])}. Eye at A {fmt(n['optics']['eye']['origin'])}.")
    p.note("Ground and Ceiling", "Ground and Ceiling retain different offices. Occupied, loaded passage needs its own finite support.")
    finish(p)

    p = Plate("A04-transverse", "Through the Seat axle", "FINITE TRANSVERSE SECTION · PLANE Z = −3.000")
    cut = (2, -3.0)
    p.drawing("X →    Y ↑", [group("Seat / cushion", "source", "seat", "seat-cushion", cut=cut),
                             group("Square axle", "focus", "seat-axle", cut=cut),
                             group("Mixing outline cuts", "hold", "mixing-down-under", cut=cut),
                             ("Groundward / Eye", "comparison", [[n["frame"]["groundward"]], [n["frame"]["eye"]]])], (X,Y))
    p.note("Sectioned stock", f"Axle transverse full width {extent(axle)[0]:.2f} EX-TENT. Seat stock and cushion share the section plane.")
    p.note("Open joint J168-01", "Source cuts do not furnish occupied support. Recover shared ordered mounting faces and clearances.", "hold")
    finish(p)

    p = Plate("A05-underside", "Under the Seat", "UNDERSIDE PROJECTION · X / −Z · EX-TENT")
    p.drawing("X →    −Z ↑    view from below", [body, group("Seat underside", "comparison", "seat-underside"),
             group("Mixing Region", "hold", "mixing-down-under"), real_pretend,
             group("Cylinder opening", "focus", "groundward-cylinder")], (X, (0,0,-1)))
    p.note("Role and source", "The REAL PRETEND office stands DOWN UNDER the Seat. Its historical cabinet carries a .80 × .73 × .80 envelope and .20 square bore.")
    p.note("Bore × axle", "The .12 square axle and .20 cabinet bore belong to different registered sections. Their fitted alignment and load remain open.", "hold")
    finish(p, "Native b97e6730 and its composition.json cabinet reference")

    base, *axes = n["b_probe"]
    axes = [sub(axis, base) for axis in axes]
    def to_b(point):
        return add(base, [sum(axes[i][j]*point[i] for i in range(3)) for j in range(3)])
    def to_a(point):
        return [dot(sub(point, base), axis) for axis in axes]
    signed_groups = [group("HERE / NINTH", "source", "here", "ninth-perch"),
                     group("Seat / Doll", "focus", "seat", "doll-source"),
                     group("Surveyed ROOMING/01", "comparison", "ROOMING/01")]
    def transform(gs):
        return [(label, style, [[to_b(p) for p in path] for path in paths]) for label, style, paths in gs]
    residual = max(dist(p,to_a(to_b(p))) for _,_,paths in signed_groups for path in paths for p in path)
    assert abs(dot(cross(axes[0],axes[1]),axes[2])-1) < 1e-12
    assert residual < 1e-11
    p = Plate("A06-reciprocal", "Reciprocal signed views", "SAME NATIVE OCCURRENCE · PROPER AXIS TRANSPORT")
    p.drawing("A · X →  Z ↑", signed_groups, (X,Z), height=182)
    p.drawing("B · X →  Y ↑", transform(signed_groups), (X,Y), height=182)
    p.note("Points and vectors", "A→B points (x+3, z+5.02, .40−y). Vectors (dx,dz,−dy). Determinant +1.")
    p.note("Independent origins", "Chart B of this source is a coordinate reading. The other Tuple Ship owns its separately saved TWO and authority.")
    finish(p)

    p = Plate("B01-seat", "Seated Arrangementing", "FIXED BODY DATUM · INDEPENDENT REGARDING")
    hips = n["frame"]["hips"]
    p.drawing("X →    Y ↑    body and stock", [body,
             ("Left XT / right YT hips", "comparison", [[hips["left"], hips["right"]]]),
             ("ZERO / Seat / sacral", "focus", [[n["frame"][k] for k in ("groundward","seat","sacral")]]),
             ("Eye / Voicing", "source", [[n["frame"]["eye"]], [cage["voice"]["anchor"]]])], (X,Y))
    p.note("Sacral and hip pair", f"Sacral {fmt(n['frame']['sacral'])}. Both hips y=1.18. Hip separation {dist(hips['left'],hips['right']):.3f} EX-TENT.")
    p.note("U13 comparison", "Component Center (15,3,0). The N18→U13 LOCK has its own 135° trial. Supported tines and elected HERE receiver remain unbound.")
    finish(p, "Native b97e6730 and signed CR-167 body and U13 operands")

    room = stage["roomings"][0]
    p = Plate("C01-gallery", "Gallery to Pocketing 1", "EIGHT UNEQUAL ROOMINGS · ROOMING/01 SELECTED COMPARISON")
    rooms = [("Surveyed Floor wedges", "reference", [r["floor"] for r in stage["roomings"]]),
             ("Eight bearings", "source", [[n["frame"]["eye"], r["threshold"]] for r in stage["roomings"]]),
             ("ROOMING/01 Door", "hold", [room["door_corners"][:2]]),
             ("Particular Pocketing", "focus", [[room["pocket"]["center"]]])]
    p.drawing("Native A · X →    Z ↑", rooms, (X,Z))
    for i in range(0,8,2):
        p.text(24,p.y, " / ".join(r["id"][-2:]+"  "+f"{r['degrees']:.2f}°" for r in stage["roomings"][i:i+2]),"small")
        p.y+=20
    p.y+=8
    p.note("Particular Stage office", "Pocketing 1 presents upon the Situationing Stage through ROOMING/01. The surveyed Door is .84 × 2.05 EX-TENTS.")
    p.note("J168-02 · Beyond threshold", "The Eye meets the farther Door at parameter 1.533333 on the extended line. Its Near Aperture rear-face margin is −1.501667.", "hold")
    finish(p, "CR-167 signed source order · 8e472206 · native ROOMING survey")

    p = Plate("D01-puffing", "PUFFING and the authored mark", "RECORDED FIRST PUFF · PREPARED MATERIAL SECTIONS")
    p.drawing("Native A · X →    Z ↑", [group("Cage / Mixing", "source", "letter-cage","mixing-down-under"),
             historical("Inkwell / Needle", "focus","inkwell","needle"),
             historical("Voicing / Glass", "comparison","voice","glass")], (X,Z), height=233)
    p.note("Original order", "Human FROM HERE and original Square → reserve Toy Box → First PUFF → possibility extent → COB FROM WITHIN and ALONGSIDE WITH.")
    p.note("J168-04 · Same mark", "Glass tracing, Quilling and Doll correspondence retain one authored occurrence. Actual issuing-to-carrier and finite flat presentation remain open.")
    finish(p, "First PUFFING witness, native Cage and earlier material registers")

    e = m["stage"]["right_angle"]["specimen"]
    p = Plate("E01-toes", "COB, Doll and the Toe pair", "WORKSHOP R · ORDERED TOE PAIR · GLOBAL GUIDE MOUNT HELD")
    toe_points = [t["point"] for t in n["material"]["toes"]]
    p.drawing("Local workshop slice · Z →    Y ↑", [("Two Toe centers", "source",[toe_points]),
              ("Separate guiding loop","comparison",[n["material"]["guide"]]),
              ("Native guide station","focus",[[e["guide"]]])], (Z,Y), height=211)
    p.note("Leading then Trailing", f"Addresses 1/120 and 1/30. Center chord {dist(*toe_points):.6f}. The guide carries orientation and is a separate non-stitch.")
    p.note("J168-05 · Roll and custody", f"30° free roll moves the guide {e['guide_shift_30_deg']:.6f} EX-TENT while both Toes stay fixed. The whole Bearinging mount is open.")
    p.note("M10 purchase", "Doll establishes purchase THERE. The Human pulls HERE while the original WHAT FOR stays fixed.")
    p.note("Native adverse witness", "Doll housing MISS −3.168151. Retained A Head-to-Road gap 2.274817. Same material must stand before COB returns ALONGSIDE WITH.", "hold")
    finish(p, "JANUSITE native R · CR-166 same-source Return and CR-167 guide study")

    p = Plate("F01-motion", "Motor facings and return", "TWENTY RECORDED FACES · NO MOTOR TURN")
    for i in range(0,20,2):
        pair_faces = n["faces"][i:i+2]
        p.text(24, p.y, f"{i//2}    " + "  |  ".join(row["source"]["id"].split("/")[-2]+"/"+row["source"]["id"].split("/")[-1]
                                                      for row in pair_faces), "small")
        p.y += 21
    p.y += 18
    c = n["helix"]["stations"]
    p.drawing("Prepared helix side · Z →    Y ↑",
              [("17 prepared stations","source",[[r["point"] for r in c]]),
               ("Fixed Seat / Eye","focus",[[n["frame"]["seat"],n["frame"]["eye"]]])], (Z,Y), height=179)
    p.note("J168-06 · Separate native rails", "The Motor face, Footings, Bar/OAG and prepared helix keep separate addresses. The ordered Ladder or Rail does not license continuation.")
    p.note("Two Gauge receivers", "UP and DOWN keep their signed A04 addresses. The acquired Gauge-to-Road joint stays open. See J168-06.")
    finish(p, "CardMotor.face/2 · degrees and placements from HelicalNext.reference/0")

    p = Plate("G01-restep", "ONE explicit RE-STEP", "EXISTING CROSS GUARD · FINITE NEAR APERTURE REFUSAL")
    for index, (title, note) in enumerate([
        ("AT REST / Regard", "Elect the prospective ROOMING and particular Pocketing."),
        ("Separate Cross LOCK", "Recheck current packet, authored File, owner and address. Geometry can refuse."),
        ("Deliberate sweep", "Upper 600-square band y≤108. Down ≥32 and greater than lateral motion."),
        ("Held confirmation", "Face A lock and source must match. Held release refuses. Receipt stays separate."),
        ("Return / RE-CLASP", "Release or reload restores the eligible entering view. No TURN is inferred.")
    ], 1):
        p.note(f"{index:02d}  {title}", note, "hold" if index==4 else "text")
    paths = m["stage"]["comparison_paths"]["paths"]
    p.drawing("Overhead and side trial · Z →    Y ↑", [
        ("Overhead route", "source", [paths["overhead"]["a"]]),
        ("Lateral route", "comparison", [paths["side"]["a"]]),
        ("Near slice", "hold", [stage["near"]["aperture"]["upper"][:3]]),
    ], (Z,Y), height=155)
    p.note("J168-07 · Refused", "Both trials miss finite Near Aperture. Keyboard, pointer and touch held. A post-sweep mobile Release tap left LOCK set until reload.", "hold")
    p.note("Signed Lily order", "FOUR / THREE / THREE / FOUR each way. The two .28 references retain open units. Bar motion leaves FOR/FOUR and the additional U unresolved.")
    finish(p, "AtRestRestep, sealed Stage and the independent held mobile control")

    p = Plate("H01-wharf", "Hailing Marble at FIVE", "AUTHORIZED REGARDING · RECEIPT SEPARATE")
    p.drawing("Native A · X →    Y ↑", [
        ("FIVE from local Table", "source", [[parts["table"]["origin"],n["five"]]]),
        ("Prepared elevator", "comparison", [[q["point"] for q in n["helix"]["stations"]]]),
        ("Common Screen line FOUR", "hold", [stage["four_screen"]["boundary_A"]]),
        ("Originating seated Eye", "focus", [[n["frame"]["eye"]]]),
    ], (X,Y), height=212)
    p.note("Object, Hailing, phase", "A guarded Marble presents an authorized Hailing at FIVE. Voluntary selection can regard its Pocketing. The SEVENTH phase is a distinct source.")
    p.note("J168-08 · Teacher and Student", "Both keep their own File and terms. The selected offer and separate receipt are held by existing authorization. The signed Wharf receiver mount remains open.")
    finish(p, "Sealed Marble · prepared Elevator · signed XXV FOUR common line")

    for index, reading in enumerate(m["ordinary"],1):
        orientation = reading["orientation"]
        code = "I01-portrait" if orientation=="portrait" else "I02-landscape"
        p = Plate(code, "NINTH in "+orientation, "MEASURED ORDINARY BOUNDS · TURN ZERO")
        p.shell(reading)
        x,y,w,h = reading["panes"]["canvas"]["box"]
        V = reading["viewport"]
        clipped = max(0,y+h-V["height"])
        p.note("Viewport and square", f"{V['width']} × {V['height']} CSS px. Canvas {w:.0f} × {h:.0f} at ({x:.1f}, {y:.1f}). Square residual {reading['canvasSquareResidual']:.3f} px.")
        msg = ("The canvas lies within the entering viewport." if not clipped else
               f"The lower {clipped:.1f} px lie below the entering viewport. Scroll is needed for the full Square.")
        p.note("Visible office", msg+" Come Aboard and the Things entry sit at the measured positions.")
        lock = reading.get("nativeDisclosedLock")
        if lock and lock["visible"]:
            p.note("Separate disclosure", "Opening Come Aboard reveals the prepared Cross LOCK. Understage and Gauge are absent in this entered synthetic TURN 0 profile.")
        else:
            p.note("Separate controls", "LOCK, Sweep, RE-CLASP and Gauge are outside this entering view. Later phases and accepted fitment need separate captures.")
        p.note("J168-09 · Human Regarding", "This is a plate of measured DOM bounds. CSS leaves the Square intact here. Human Using remains a separate appointment.")
        finish(p, "Existing " + reading["build"][:8] + " appliance · synthetic native capture")
    return residual, published


def crosswalk(folder):
    entries = []
    def index(label, ref, path, status, current, reason, source_url=None):
        entries.append((label, status, current, reason, source_url or link(ref,path)))

    original_root = "docs/architecture/inspectioning/machine-atlas/"
    for path in git("ls-tree","-r","--name-only",ORIGINAL,original_root).splitlines():
        if path.endswith(".svg"):
            section = ("III" if "/third/" in path else "II" if "/second/" in path else "I")
            index("Atlas "+section+" · "+Path(path).stem, ORIGINAL,path,"retained","",
                  "Exact earlier scope carries as a source or adverse control.")
    fit = HALL+"bill-xx-fitment-atlas/"
    available = set(git("ls-tree","-r","--name-only",FITMENT,fit).splitlines())
    manifest = from_git(FITMENT,fit+"plates.json")
    replaced = {"A01":"A01-whole","A02":"A02-groundward","A03":"A03-elevation","A04":"A04-transverse",
                "A06":"A06-reciprocal","A01-r2":"A01-whole"}
    for entry in manifest["inherited"]+manifest["current"]:
        key = entry["id"]
        path = fit+"plates/"+key+".svg"
        if path not in available:
            path = fit+"plates.json"
        if key in replaced:
            index("CR-119 "+key,FITMENT,path,"replaced",replaced[key],
                  "Updated native source in the entrance. Earlier dimensions and joint controls remain archived.", entry.get("svg"))
        else:
            index("CR-119 "+key,FITMENT,path,"retained","","Retains its historical section and evidence.", entry.get("svg"))
    index("CR-119 inherited interactive entrance", FITMENT, fit+"index.html", "retired","",
          "The Round ONE entrance presents static Platings. The prior browsable edition remains available.")
    snail = ["rooms","frame","roof","motion","views","sweep","devices"]
    for i, name in enumerate(snail,1):
        index("CR-121 "+str(i).zfill(2),SNAIL,BILL+"house-xxvi-"+name+".svg","retained","",
              "Prepared or synthetic control, with its original source and open attachment.")
    for i in range(1,17):
        slug = "plate-"+str(i).zfill(2)+".svg"
        index("CR-153 "+str(i).zfill(2),SEAM,BILL+"finite-seam-cr153/"+slug,"retained","",
              "Carries the earlier finite SEAM, signed comparison and adverse geometry at exact scope.")
    for label,current,path in [
        ("Current verified U13 loaded seat", "B01-seat", "u13-mount-readback-cr150-xxvi.md"),
        ("Actual Pocketing and Near Aperture join","C01-gallery","situationing-stage-cr167-xxvi.md"),
        ("Guide-to-same-authored Letter and Doll","E01-toes","two-toe-stitchings-cr166-xxvi.md"),
        ("Distinct owner and Wharf receiver fit","H01-wharf","hailing-marble-cr166-xxv.md"),
        ("Mounted interface / Steering Wheel","I01-portrait","situationing-stage-cr167-xxvi.md"),
    ]:
        ref = TOE if path.startswith("two-toe") else STAGE
        index(label,ref,BILL+path,"missing",current,"The related plate marks the open operand and carries the negative witness.")
    companions = [
        ("XXV reciprocal", "51c7a88980505b9fa23f544ea172f5e4c112ae94", BILL+"cr168-xxv/",
         [("xxv-01-whole.svg","A06-reciprocal"), ("xxv-02-gallery.svg","C01-gallery"),
          ("xxv-03-seated.svg","B01-seat"), ("xxv-04-re-step.svg","G01-restep")]),
        ("Earline Head A", "06f90083739987a7e6408535f9379e9830eda2ed", HALL+"earline-head-cr168-platings/",
         [("aperture-portrait.svg","I01-portrait"), ("aperture-landscape.svg","I02-landscape"),
          ("stage-and-guard.svg","G01-restep")]),
        ("Earline Tail B", "49195b7f769bf475b5d81d4dffd8e0cf2a9f2636",
         "docs/architecture/inspectioning/one-working-machine/cr168-tail-b/",
         [("rooming-and-stage.svg","C01-gallery"), ("near-far-ninth.svg","I02-landscape"),
          ("owner-local-lesson.svg","H01-wharf"), ("restep-return.svg","G01-restep")]),
    ]
    for office, ref, directory, files in companions:
        for file, current in files:
            index(office+" · "+file,ref,directory+file,"retained",current,
                  "Current independent Round ONE companion. Its signed source and custody stay intact.")
    with (folder/"crosswalk.csv").open("w",newline="") as f:
        writer=csv.writer(f,lineterminator="\n")
        writer.writerow(("plate_or_missing_view","status","round_one_plate_id","reason","immutable_source"))
        writer.writerows(entries)
    return {kind:sum(row[1]==kind for row in entries) for kind in ("retained","replaced","retired","missing")}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("native",type=Path)
    parser.add_argument("ordinary",type=Path)
    parser.add_argument("--out",type=Path,default=Path(__file__).parent)
    cli=parser.parse_args()
    cli.out.mkdir(exist_ok=True,parents=True)
    evidence=data(json.loads(cli.native.read_text()),json.loads(cli.ordinary.read_text()))
    evidence["max_inverse_residual"], evidence["published_plates"] = figures(evidence,cli.out)
    evidence["crosswalk_count"] = crosswalk(cli.out)
    (cli.out/"measurements.json").write_text(json.dumps(evidence,sort_keys=True,separators=(",",":"))+"\n")
