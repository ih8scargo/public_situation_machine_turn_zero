"""Draw the four Head A source annotations from the signed evidence."""
import importlib.util
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location(
    "round_one_plate", HERE.parent / "earline-head-cr168-platings/generate.py")
round_one = importlib.util.module_from_spec(spec)
spec.loader.exec_module(round_one)
INK, MUTED, RED, TEAL, YELLOW = (
    round_one.INK, round_one.MUTED, round_one.RED, round_one.TEAL, round_one.YELLOW)

DATA = json.loads((HERE / "evidence.json").read_text())
PALE = "#ccd8de"


class Sheet(round_one.Sheet):
    def save(self, filename):
        (HERE / filename).write_text("\n".join([*self.elements, "</svg>"]) + "\n")

    def panel(self, y, height):
        self.rectangle(18, y, 354, height, "#ffffff", PALE, 8)

    def heading(self, y, label, color=INK):
        self.text(30, y, label, 16, color, 680)

    def note(self, y, value):
        self.paragraph(30, y, value, 41)

    def point(self, x, y, fill):
        self.elements.append(f'<circle cx="{x:.2f}" cy="{y:.2f}" r="3.3" fill="{fill}"/>')

    def path(self, points, color, dashed=False):
        for a, b in zip(points, points[1:]):
            self.line(*a, *b, color, dashed)

    def key(self, y, label, color, dashed=False):
        self.line(30, y - 5, 50, y - 5, color, dashed)
        self.text(59, y, label)


def preceding_loop():
    civic = DATA["civic"]
    sheet = Sheet("Preceding loop THROUGH", "Three discrete material states and a separate raw civic Toe section.", 789)
    sheet.text(22, 91, "Human-appointed order · geometry open", 14, MUTED)
    states = [
        ("Prior Stitch", "Prior Stitch furnishes the preceding loop. Keep the same particular Stringing and its previous mark."),
        ("Retained loop THROUGH U13", "The loop passes THROUGH the invariant common Stitch. Its finite opening and signed section await evidence."),
        ("Succeeding Stitch", "The next Stitch takes Purchase through that retained opening and furnishes its own successor opening."),
    ]
    for index, (label, description) in enumerate(states):
        y = 111 + index * 114
        sheet.panel(y, 103)
        sheet.heading(y + 25, f"{index + 1}  {label}", TEAL if index == 1 else INK)
        sheet.note(y + 49, description)
        if index < 2:
            sheet.line(196, y + 104, 196, y + 113, TEAL)
    sheet.panel(465, 190)
    sheet.heading(491, "Four civic Toes · Y–Z section")
    sheet.text(30, 513, "X = 1.1 for all four Toe marks", 13, MUTED)

    def point(p):
        return 54 + 177 * (p[2] - 1.8), 623 - 76 * p[1]

    toes = [point(p) for p in civic["toes"].values()]
    sheet.path(toes, YELLOW, True)
    for (x, y), label, offset in zip(toes, ("I11 L", "I11 T", "I16 L", "I16 T"), (19, -11, 22, -12)):
        sheet.point(x, y, YELLOW)
        sheet.text(x - 17, y + offset, label, 12)
    sheet.text(122, 639, f'Inner Toe gap {civic["innerGap"]:.9f}', 13, YELLOW, 630)
    sheet.note(688, "This chord is a contrary control. The mounted Needle, both EYES and the same Letter/Doll support stay open.")
    sheet.note(754, "Retain earlier material when reading back.")
    sheet.save("preceding-loop.svg")


def plan():
    data = DATA["plan"]
    sheet = Sheet("Projectioning Crossing", "Plan of separately sourced curves and a depth check at the projected crossing.", 980)
    sheet.text(22, 91, "Chart A · X–Z · unequal plot scales", 14, MUTED)
    sheet.panel(110, 342)

    def plan_point(p):
        return 53 + 49 * p[0], 312 - 34 * p[2]

    def closed(points):
        return [plan_point(p) for p in [*points, points[0]]]

    for x in (1, 3, 5):
        px = plan_point([x, 0, 0])[0]
        sheet.line(px, 136, px, 431, PALE)
        sheet.text(px - 4, 445, str(x), 12, MUTED)
    for z in (2, 0, -2, -3):
        py = plan_point([0, 0, z])[1]
        sheet.line(73, py, 346, py, PALE)
        sheet.text(36, py + 4, str(z), 12, MUTED)
    # The square extends beyond the displayed region. Its long sides end at the frame.
    sq = data["ground"]
    truncated = [sq[0], sq[1], [5, 0, -3.4], [1, 0, -3.4]]
    ground = [plan_point(p) for p in truncated]
    sheet.path([ground[3], *ground[:3]], MUTED)
    sheet.path([ground[3], *ground[:3]], YELLOW, True)
    sheet.path(closed(data["THERE"]), RED, True)
    centers = [plan_point(s["center"]) for s in data["bellows"]]
    sheet.path(centers, TEAL)
    for x, y in centers:
        sheet.point(x, y, TEAL)
    cross_x, cross_y = plan_point(data["crossing"]["A"][0])
    sheet.point(cross_x, cross_y, RED)
    sheet.text(cross_x - 68, cross_y - 14, "crossing", 13, RED, 650)
    sheet.text(324, 442, "X", 12, MUTED)
    sheet.text(36, 133, "Z", 12, MUTED)
    sheet.key(481, "Ground FOUR and HERE project together", YELLOW, True)
    sheet.key(505, "Prepared THERE · projected edge", RED, True)
    sheet.key(529, "Bellows centerline · stations 0 through 3", TEAL)
    sheet.panel(551, 153)
    sheet.heading(578, "Signed ordinate at the crossing", TEAL)
    sheet.note(605, f'X = {data["crossing"]["A"][0][0]:.6f}, Z = −1. Ground y = 0, Bellows y = 2.40. Ground-first ΔY = +2.40. Reverse ΔY = −2.40.')
    sheet.note(680, "This projection supplies no common joint.")
    sheet.note(734, "No common spirograph is fitted here.")
    sheet.panel(758, 191)
    sheet.heading(784, "Fixed reference · SIX at THREE", TEAL)
    arc = data["referenceAtTHREE"]

    def arc_point(p):
        return 43 + 55 * (p[0] - 6), 817 + 55 * (-2 - p[2])

    sheet.path([arc_point(p) for p in arc["points"]], TEAL)
    sheet.point(*arc_point(arc["start"]), TEAL)
    sheet.point(*arc_point(arc["end"]), TEAL)
    sheet.text(113, 811, "0°", 12, TEAL)
    sheet.text(39, 919, "90°", 12, TEAL)
    sheet.paragraph(149, 823, f'Filed quarter reference. Radius {arc["radius"]:.2f}, arc {arc["analytic_length"]:.6f}.', 24)
    sheet.paragraph(149, 897, "Original THREE metric and transform open.", 25)
    sheet.save("plan.svg")


def section():
    sample = DATA["section"]
    sheet = Sheet("Finite section and refusal", "Detached Tip entrance contrasted with fixed-ray wall and first adverse stock.", 1075)
    sheet.text(22, 91, "Chart A · signed Y–Z optical section", 14, MUTED)
    sheet.panel(111, 237)
    sheet.heading(138, "Traveling Eye → W entrance")
    ray = sample["EyeToW"]["reverseFromCut"]["A"][::-1]
    cut = sample["EyeToW"]["pointA"]

    def yz(point):
        return 66 + 107 * (point[2] + 3), 279 - 97 * (point[1] - 1.63)

    sheet.line(*yz([0, 2.09, cut[2]]), *yz([0, 2.71, cut[2]]), TEAL)
    sheet.path([yz(p) for p in ray], INK)
    sheet.point(*yz(ray[0]), INK)
    sheet.point(*yz(cut), TEAL)
    sheet.text(46, 304, "Eye", 13, INK, 650)
    sheet.text(251, 212, "finite cut", 13, TEAL, 650)
    sheet.text(30, 328, "Sight line and Tip ray are separate.", 14)
    sheet.panel(362, 174)
    sheet.heading(389, "Detached Tip · finite entry only", TEAL)
    sheet.note(415, f'Entrance t = 1. Centered midpoint patch margin +{sample["midpointMargin"]:.6f}.')
    sheet.note(466, f'First fixed corner meets the wall at t = {sample["earliestCornerWall"]["t"]:.6f}. Center ray hits at {sample["centerWall"]["angleDegrees"]:.6f}°.')
    sheet.panel(550, 150)
    sheet.heading(578, "Single-flap sweeps · same AT REST", YELLOW)
    for y, heading, key in [(606, "HERE", "HERE"), (632, "Monitor", "Monitor")]:
        witness = sample["motions"][key]
        sheet.text(30, y, f'{heading}  {witness["travel"]:.6f}° · {witness["stock"]}', 14)
    sheet.text(30, 661, "Opposite held. Both may be withheld.", 14)
    sheet.note(734, "Mounted clearance and both contacts remain open.")
    sheet.panel(773, 278)
    sheet.heading(802, "ONE Table · two ordered pivots", TEAL)
    sheet.text(30, 829, "UP OVER +45° about transverse +X", 14)
    sheet.text(30, 852, "↓  carry the second axis with the Table", 14, MUTED)
    sheet.text(30, 875, "UP AROUND ABOUT +90° on carried axis", 14)
    sheet.text(30, 898, "Reverse  −90°, then −45°", 14, MUTED)
    sheet.line(30, 918, 359, 918, PALE)
    sheet.text(30, 943, "CENTER aim crosses the .32-radius bore.", 14)
    sheet.text(30, 966, "Edge aim meets the nominal rim.", 14)
    sheet.note(997, "The 12° line misses Table stock. Supported Bar and Table mount remains open.")
    sheet.save("section.svg")


def ninth():
    sheet = Sheet("Ordinary NINTH Return", "Measured square aperture and restoration on desktop and two phone viewports.", 835)
    sheet.text(22, 91, "Same selected source · Chromium", 14, MUTED)
    names = ["Desktop keyboard", "Portrait touch", "Landscape touch"]
    for i, (name, row) in enumerate(zip(names, DATA["ordinary"])):
        y = 110 + i * 154
        sheet.panel(y, 142)
        vw, vh = row["viewport"]
        left, top, width, _ = row["aperture"]
        scale = min(102 / vw, 103 / vh)
        x = 33 + (102 - vw * scale) / 2
        yp = y + 20
        sheet.rectangle(x, yp, vw * scale, vh * scale, "#e4ebef", "#788e9b", 2)
        visible = min(width, vh - top)
        sheet.rectangle(x + left * scale, yp + top * scale, width * scale,
                        visible * scale, "#b5d9d7", TEAL)
        if visible < width:
            sheet.line(x + left * scale, yp + vh * scale,
                       x + (left + width) * scale, yp + vh * scale, YELLOW, True)
        sheet.text(148, y + 33, name, 16, INK, 680)
        sheet.text(148, y + 58, f"{vw} × {vh} viewport", 14)
        sheet.text(148, y + 82, f"{width:g} × {width:g} CSS px", 14, TEAL)
        sheet.text(148, y + 107, "Scroll for lower edge" if visible < width else "Square visible in full", 13, MUTED)
    sheet.panel(573, 226)
    sheet.heading(601, "View and source read back exactly", TEAL)
    sheet.note(629, "Curved Netting 0 → 1 → 0. Atlas Return, then close Registered architecture for ordinary NINTH.")
    sheet.note(705, "Selection and TURN 0 held on the unfiled fixture. Source supports BACK ARROW retention. Authored deletion was untested.")
    sheet.save("ninth.svg")


preceding_loop()
plan()
section()
ninth()
