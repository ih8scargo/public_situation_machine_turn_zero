"""Draw the Head A Handle and Table companion plates from the measured Return."""
import importlib.util
import json
import math
from pathlib import Path

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location(
    "round_one_plate", HERE.parent / "earline-head-cr168-platings/generate.py")
ROUND_ONE = importlib.util.module_from_spec(spec)
spec.loader.exec_module(ROUND_ONE)
INK, MUTED, TEAL, YELLOW, RED = (
    ROUND_ONE.INK, ROUND_ONE.MUTED, ROUND_ONE.TEAL, ROUND_ONE.YELLOW, ROUND_ONE.RED)
BORDER = "#ccd8de"
DATA = json.loads((HERE / "evidence.json").read_text())
VIEW = DATA["ordinary"][0]
SEAM = DATA["nativeSeam"]


class Sheet(ROUND_ONE.Sheet):
    def panel(self, top, height):
        self.rectangle(18, top, 354, height, "#fff", BORDER, 8)

    def title_at(self, y, label, color=INK):
        self.text(30, y, label, 16, color, 680)

    def body(self, y, value, columns=40):
        self.paragraph(30, y, value, columns)

    def poly(self, points, color, closed=False, dash=False):
        points = [*points, points[0]] if closed else points
        for a, b in zip(points, points[1:]):
            self.line(*a, *b, color, dash)

    def mark(self, p, color):
        x, y = p
        self.elements.append(f'<circle cx="{x:.2f}" cy="{y:.2f}" r="3.5" fill="{color}"/>')

    def round_section(self, center, radius, color, dash=False):
        ring = [(center[0] + radius * math.cos(i * math.tau / 36),
                 center[1] + radius * math.sin(i * math.tau / 36)) for i in range(36)]
        self.poly(ring, color, closed=True, dash=dash)

    def save(self, name):
        (HERE / name).write_text("\n".join([*self.elements, "</svg>"]) + "\n")


def handle_table():
    h = DATA["handle"]
    q, p = h["directedSIX"]["A"]
    source = h["actualTable"]["finished_table"]
    sheet = Sheet("ONE Handle · ONE Table", "Seated plan and elevation of independent comparison stock.", 1292)
    sheet.text(22, 91, "Seated HERE · signed A-chart comparisons", 14, MUTED)
    sheet.panel(108, 295)
    sheet.title_at(136, "Plan X–Z · finished Table", TEAL)

    def plan(v):
        return 72 + 47 * (v[0] - 2), 285 - 47 * (v[2] + 2)

    sheet.round_section(plan(source), 47 * h["rimRadius"], TEAL)
    sheet.round_section(plan(source), 47 * h["boreRadius"], TEAL, dash=True)
    sheet.line(*plan([1.0, 2.4, -1.0]), *plan([5.0, 2.4, -1.0]), MUTED)
    sheet.line(*plan(h["W"]), *plan(h["closestStockBox"]), RED, True)
    sheet.mark(plan(q), YELLOW)
    sheet.mark(plan(source), TEAL)
    sheet.mark(plan(h["W"]), RED)
    sheet.text(72, 354, "SIX / seated X–Z address", 13, YELLOW, 630)
    sheet.text(108, 223, "W", 13, RED, 680)
    sheet.text(229, 211, "rim", 13, TEAL, 630)
    sheet.text(269, 291, ".32 bore", 13, TEAL, 630)
    sheet.text(30, 382, f'W → stock box ≥ {h["stockBoxGap"]:.6f}', 14, RED)
    sheet.panel(417, 220)
    sheet.title_at(445, "Elevation X–Y · Z addresses differ", TEAL)

    def elevation(v):
        return 61 + 52 * (v[0] - 2), 595 - 15 * v[1]

    sheet.poly([elevation(q), elevation(p)], YELLOW)
    sheet.mark(elevation(q), YELLOW)
    sheet.mark(elevation(p), YELLOW)
    sheet.mark(elevation([3, 1, -3]), INK)
    sheet.line(*elevation([4.5, 3.02, -2]), *elevation([7.5, 3.02, -2]), TEAL)
    sheet.text(123, 476, "P at Y 8.40", 13, YELLOW)
    sheet.text(121, 554, "Q at Y 2.40", 13, YELLOW)
    sheet.text(78, 608, "Seat", 13)
    sheet.text(212, 541, "Table at Y 3.02", 13, TEAL)
    sheet.panel(651, 258)
    sheet.title_at(679, "Signed finite Table cuts", RED)
    c = h["preparedTable"]
    sheet.body(707, f'At the separate prepared Table, t = {c["t"]:.6f}. Signed radial margin {c["rimMargin"]:.6f}.')
    sheet.body(778, "CENTER aim crosses the bore. Edge aim meets the rim. UP OVER +45°, then UP AROUND ABOUT +90° on the carried axis.")
    sheet.body(866, "Return −90°, then −45°. Common Handle support remains open.")
    sheet.panel(930, 324)
    sheet.title_at(958, "Retained plan · projected crossing", TEAL)
    inherited = DATA["retainedPlan"]

    def crop_plan(point):
        return 51 + 46 * (point[0] - 1), 1064 - 68 * (point[2] + 1)

    sheet.line(*crop_plan(inherited["ground"][0]), *crop_plan(inherited["ground"][1]), MUTED)
    route = [crop_plan(sample["center"]) for sample in inherited["bellows"]]
    sheet.poly(route, TEAL)
    for point in route:
        sheet.mark(point, TEAL)
    crossing = crop_plan(inherited["crossing"]["A"][0])
    sheet.mark(crossing, RED)
    sheet.text(158, 1011, "Bellows 0 → 3", 13, TEAL, 630)
    sheet.text(41, 1091, "Ground FOUR edge", 13, MUTED)
    sheet.text(173, 1082, "projected cut", 13, RED)
    sheet.body(1141, "At shared X–Z, Ground Y 0 and Bellows Y 2.40. Reverse retains −2.40.")
    sheet.body(1213, "A21/A22 source curves remain separate. Common spirograph mounting stays open.")
    sheet.save("handle-table.svg")


def two_zeroes():
    sheet = Sheet("TWO ZEROES · one Stitch", "Human-appointed leaf offices and native single-edge refusal.", 960)
    sheet.text(22, 91, "Proposed leaf office · existing AKIMBO", 14, MUTED)
    sheet.panel(111, 315)
    sheet.title_at(139, "Preceding loop THROUGH U13", TEAL)
    for y, label, sub in [
        (171, "FIRST ZERO · HEAD UP · I11", "First EYE · Leading and Trailing"),
        (238, "Common Stitch · U13 at .50", "Preceding loop continues THROUGH"),
        (309, "SECOND ZERO · TAIL UP FOR DOWN", "Second EYE · Leading and Trailing"),
    ]:
        sheet.rectangle(30, y - 15, 330, 51, "#f3f6f7", BORDER, 5)
        sheet.text(43, y + 3, label, 14, TEAL, 680)
        sheet.text(43, y + 24, sub, 13)
    sheet.line(195, 208, 195, 222, TEAL)
    sheet.line(195, 275, 195, 293, TEAL)
    sheet.body(373, "Prior Stitch furnishes the loop. Next Stitch takes Purchase through it and furnishes its own opening.")
    sheet.panel(442, 142)
    sheet.title_at(470, "Four civic Toe offices", YELLOW)
    sheet.body(498, "I11 Trailing .44 → I16 Leading .60. Chord gap 1.094464459, misses U13 by .508107037.")
    sheet.body(562, "Authored I26 → I27 has its own marks.")
    sheet.panel(600, 207)
    sheet.title_at(628, "Elect one edge from rest", RED)
    for i, side in enumerate(("left", "right")):
        case = DATA["electionControls"][side]["refusedCross"]
        y = 659 + 62 * i
        sheet.text(30, y, f'{side.capitalize()} extends · opposite held', 14, INK, 640)
        sheet.text(30, y + 22, f'First sample {max(case["fold_degrees"]):.3f}° · miss {case["corner_error"]:.9f}', 13, RED)
    sheet.text(30, 788, "Both withheld is a complete state.", 14, TEAL)
    sheet.body(848, f'Standing COB Tip Y {SEAM["marks"]["cob"]["tip"][1]:.2f}. Four native extended roots miss. Needle, Doll and physical leaf rims stay open.')
    sheet.save("two-zeroes.svg")


def caging():
    c = DATA["caging"]["cages"]["inscription-letter-13"]
    sheet = Sheet("Same Letter · CUBICAL Cage", "Three ordered sections of one prepared Letter with separate projection chart.", 1064)
    sheet.text(22, 91, "I13  /  .48 → .52  /  ordered rim corners", 14, MUTED)

    def chart(key, top, label, color):
        sheet.panel(top, 170)
        sheet.title_at(top + 27, label, color)
        frames = c[key]["frames"]
        for index, local in enumerate(frames):
            x, y = 76 + index * 119, top + 98
            r = local["rim"]["A"]
            center = local["origin"]
            # Frame-local view along the tangent. Every corner is numbered in
            # producer order, with route position displayed separately.
            _, across, normal = local["basis"]
            coords = []
            for point in r:
                delta = [a - b for a, b in zip(point, center)]
                dot = lambda axis: sum(a * b for a, b in zip(delta, axis))
                coords.append((x + 25 * dot(across), y - 25 * dot(normal)))
            sheet.poly(coords, color, closed=True)
            for number, (px, py) in enumerate(coords, 1):
                sheet.text(px - 2, py + (13 if number in (1, 2) else -6), str(number), 11, color)
            sheet.mark((x, y), color)
        sheet.text(52, top + 144, "Leading", 13, MUTED)
        sheet.text(178, top + 144, "Middle", 13, MUTED)
        sheet.text(286, top + 144, "Trailing", 13, MUTED)
        sheet.line(117, top + 98, 153, top + 98, color)
        sheet.line(237, top + 98, 273, top + 98, color)

    chart("preparedNative", 114, "Prepared native frame", TEAL)
    chart("preparedProjection", 297, "Prepared projection frame", YELLOW)
    sheet.panel(482, 167)
    sheet.title_at(509, "Locked Bar comparison · station ±1", TEAL)
    road = DATA["locks"]["from"]["road"]
    sheet.text(30, 537, f'Source course   {road["source_length"]:.9f}', 14)
    sheet.text(30, 561, f'Displayed prefix  {road["unscrolled"]:.9f}', 14)
    sheet.text(30, 585, f'Re-rolled extent  {road["re_rolled"]:.9f}', 14)
    sheet.text(30, 618, "Separate held ends · each has its own inverse.", 13, MUTED)
    sheet.body(683, "The 25 source Letters retain their addresses. This prepared Caging comparison carries no newly acquired material.")
    sheet.body(761, "Smallest missing relation: signed contact from the supported grip through Table into this same Cage frame.")
    sheet.panel(837, 184)
    sheet.title_at(864, "Detached I13 section controls", RED)
    cuts = DATA["caging"]["detachedSection"]["cuts"]
    sheet.text(30, 892, f'Centered cut t {cuts["center"]["forward"]["t"]:.2f} · interior', 14, TEAL)
    sheet.text(30, 918, f'Over edge margin {cuts["overEdge"]["forward"]["margin"]:+.2f} · refused', 14, RED)
    sheet.text(30, 944, f'Short segment t {cuts["short"]["forward"]["t"]:.2f} · refused', 14, RED)
    sheet.text(30, 970, "Tangent and degenerate rims refuse.", 14, RED)
    sheet.save("caging.svg")


def ninth_return():
    sheet = Sheet("Seated NINTH · Exact Return", "Chromium desktop and touch measurements with the native portrait overflow.", 824)
    sheet.text(22, 91, "Same ordinary source · TURN 0", 14, MUTED)
    rows = [
        (DATA["ordinary"][0], "Desktop keyboard and pointer"),
        (DATA["ordinary"][2], "Portrait touch"),
        (DATA["ordinary"][3], "Landscape touch"),
    ]
    for i, (row, label) in enumerate(rows):
        y = 111 + 137 * i
        sheet.panel(y, 123)
        w, h = row["before"]["viewport"]
        square, opened = row["before"]["square"][2], row["opened"]["square"][2]
        detail = row["opened"]["detail"][2]
        sheet.title_at(y + 27, label)
        sheet.text(30, y + 51, f'{w} × {h} viewport · square {square:g} → {opened:g}', 14)
        scale = 296 / max(w, detail)
        sheet.rectangle(30, y + 64, w * scale, 7, BORDER)
        sheet.rectangle(30, y + 77, detail * scale, 7, RED if detail > w else TEAL)
        sheet.text(30, y + 107, f'Opened detail {detail:.2f} CSS px', 13, RED if detail > w else TEAL)
    sheet.panel(526, 245)
    sheet.title_at(555, "From my Seat · existing controls", TEAL)
    sheet.body(582, "LEFT or RIGHT → reciprocal Regard → AKIMBO AT REST. Exact Return restores the entering NINTH view.")
    sheet.body(655, "Portrait document widened to 659 px. Layout refusal stays visible.")
    sheet.body(721, "Authored BACK ARROW remains a separate witness. Acquired Mark stayed empty.")
    sheet.save("ninth-return.svg")


handle_table()
two_zeroes()
caging()
ninth_return()
