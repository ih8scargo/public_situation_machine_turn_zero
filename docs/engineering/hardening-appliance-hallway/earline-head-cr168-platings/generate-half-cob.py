"""Regenerate the Head A HALF and COB Tip Platings from their source evidence."""

import json
from pathlib import Path

from generate import INK, MUTED, RED, TEAL, YELLOW, Sheet

DATA = json.loads(Path(__file__).with_name("half-cob-evidence.json").read_text())
PANEL = "#ffffff"
EDGE = "#bcced1"


def panel(sheet, top, height):
    sheet.rectangle(18, top, 354, height, PANEL, EDGE, 6)


def label(sheet, x, y, value, ink=INK):
    sheet.text(x, y, value, 13, ink, 650)


def point(sheet, p, ink=INK):
    x, y = p
    sheet.rectangle(x - 3.5, y - 3.5, 7, 7, ink, radius=3.5)


def line(sheet, a, b, ink=INK, dashed=False):
    sheet.line(*a, *b, ink, dashed)


def route(sheet, points, ink=INK, dashed=False):
    for a, b in zip(points, points[1:]):
        line(sheet, a, b, ink, dashed)


def standing(sheet, y):
    label(sheet, 22, y, "AT REST YELLOW · Head A · Archway S", TEAL)


half = Sheet("Groundward and the HALFs",
             "Groundward metrology and the separate archived and translated HALF courses.", 730)
half.text(22, 90, "Chart A · +Z toward Monitor · EX-TENTS", 14, MUTED)
panel(half, 112, 173)
G, Z, rim, bar = DATA["halves"]["ground"]["A"]
x = lambda p: 47 + 143 * (p[2] - G[2])
for start, end, paint in ((G, Z, MUTED), (Z, rim, TEAL), (rim, bar, YELLOW)):
    line(half, (x(start), 180), (x(end), 180), paint)
for p, tag, dx, row in ((G, "G", -5, 160), (Z, "ZERO", -18, 160),
                        (rim, "Rim", -11, 208), (bar, "Bar plane", -30, 160)):
    point(half, (x(p), 180))
    label(half, x(p) + dx, row, tag)
label(half, 227, 160, "+.50", TEAL)
label(half, 285, 207, "+.50", YELLOW)
half.paragraph(28, 239, "At y=0 the second HALF ends on the Bar plane. K itself is 1.10 above it.")
panel(half, 303, 217)
label(half, 30, 331, "Filed HERE path · y=1.00")
p0, joint, last = DATA["halves"]["filedPrepared"]["A"]
plan = lambda p: (68 + 138 * (p[0] - p0[0]), 368 - 120 * (p[2] - p0[2]))
line(half, plan(p0), plan(joint), TEAL)
line(half, plan(joint), plan(last), YELLOW)
for p in (p0, joint, last):
    point(half, plan(p))
label(half, 79, 371, "Seat")
label(half, 84, 408, "−Z · .50 HERE", TEAL)
label(half, 153, 432, "+X · .50 OVER ACROSS", YELLOW)
half.paragraph(30, 466, "ONE developed extent. Endpoint chord .707107. Reverse retraces +Z after −X.")
label(half, 22, 557, "Separate working PINNING HALF")
half.paragraph(22, 581, "+Z from Seat to z=−2.50. A translation (+.10 Y, +1.50 Z) places its end at K.")
half.paragraph(22, 638, "The carried point joining these offices has no installed transport witness.")
standing(half, 704)
half.save("halves-groundward.svg")

tip = Sheet("COB Tip Purchasing",
            "The proposed allowance, native CR-074 reservations, terminal Pointer and finite R58 control.", 900)
tip.text(22, 90, "Proposed account · EX-TENTS", 14, MUTED)
panel(tip, 111, 160)
label(tip, 28, 141, ".10 HERE", TEAL)
label(tip, 261, 141, ".10 OVER ACROSS", YELLOW)
cursor = 34
for amount, paint in zip(DATA["tip"]["proposedAllocations"], (TEAL, RED, MUTED, RED, YELLOW)):
    span = amount * 214
    tip.rectangle(cursor, 155, span, 14, paint)
    cursor += span
label(tip, 28, 199, ".09 + .01 + 1.30 + .01 + .09 = 1.50")
tip.paragraph(28, 226, "Each .01 lies WITHIN its .10 allowance. Across axes, the fit is still open.")
panel(tip, 287, 162)
label(tip, 28, 317, "CR-074 · native across +X")
tip.paragraph(28, 345, ".90 − (.01 HERE + .01 OVER ACROSS) = .88. The producer leaves the tip patch unregistered.")
tip.paragraph(28, 404, "The separate Valve delta is (+.88, −.01, −1.62) in A.")
panel(tip, 467, 171)
label(tip, 28, 497, "Prepared .50 Pointer · local tangent")
line(tip, (39, 530), (350, 530), MUTED)
line(tip, (344, 530), (350, 530), RED)
point(tip, (39, 530))
point(tip, (350, 530), RED)
label(tip, 28, 553, "Anchor")
label(tip, 212, 553, "Terminal .01 → tip", RED)
tip.paragraph(28, 582, "Exact Return clears this comparison. Finite oriented tip surfaces, local owners and mounted carry remain open.")
panel(tip, 654, 172)
label(tip, 28, 684, "R58 · finite Table receiving face")
cx, cy = 100, 735
corners = DATA["tip"]["R58TailFace"]["localCorners"]
profile = [(cx + 900 * width, cy - 900 * up) for width, up, _ in corners]
route(tip, profile + profile[:1], TEAL)
point(tip, (cx, cy), TEAL)
label(tip, 170, 728, ".12 across · .02 UP", TEAL)
label(tip, 170, 752, "±.01 UP → zero along +Z", RED)
tip.paragraph(28, 788, "Actual COB Tip identity and support are still open.")
standing(tip, 870)
tip.save("tip-purchasing.svg")

hips = Sheet("Sacral PITTONING and hips",
             "Native anatomical marks beside the signed down course, normal projection and far-side miss.", 824)
hips.text(22, 90, "Chart A · EX-TENTS", 14, MUTED)
panel(hips, 110, 217)
label(hips, 30, 137, "Top view · native Hip points")
seat, left, P, right, K, W, G = DATA["body"]["points"]["A"]
xz = lambda p: (196 + 430 * (p[0] - 3), 184 - 430 * (p[2] + 3))
route(hips, [xz(left), xz(P), xz(right), xz(left)], TEAL)
for p in (left, P, right, seat):
    point(hips, xz(p), TEAL if p != seat else INK)
label(hips, 283, 239, "Left Hip", TEAL)
label(hips, 42, 225, "Right Hip", TEAL)
label(hips, 209, 263, "P")
label(hips, 209, 181, "Seat / G in plan")
hips.paragraph(30, 287, "Hip span .35. Both hips y=1.18, P y=1.10. Loaded support held.")
panel(hips, 344, 336)
label(hips, 30, 372, "Side section · +Z right, +Y up")
side = lambda p: (55 + 69 * (p[2] + 5.02), 574 - 64 * p[1])
_, cut, alternate = DATA["residual"]["worldCut"]["A"]
line(hips, (45, 574), (351, 574), MUTED)
route(hips, [side(W), side(P)], TEAL)
route(hips, [side(P), side(cut)], RED, True)
route(hips, [side(P), side(K)], YELLOW)
route(hips, [side(P), side(G)], INK, True)
for p, ink in ((W, TEAL), (P, TEAL), (K, YELLOW), (G, INK), (cut, RED)):
    point(hips, side(p), ink)
label(hips, 338, 421, "W", TEAL)
label(hips, 339, 503, "K", YELLOW)
label(hips, 157, 500, "P", TEAL)
label(hips, 199, 593, "G")
label(hips, 28, 596, "MISS", RED)
hips.paragraph(30, 627, "Actual cut z=−5.015385. Detached P gives z=−5.00. The .015385 is at the far side.")
hips.paragraph(22, 726, "P→K is +2.175 Z at fixed height. W→P starts higher. P→G has both Y and Z.")
standing(hips, 793)
hips.save("sacral-hips.svg")

room = Sheet("ROOMING and the Table",
             "Independent ROOMING, height interval, support section and receiver span.", 726)
room.text(22, 90, "Chart A · registered and detached measures", 14, MUTED)
panel(room, 110, 191)
label(room, 28, 140, "Y intervals · shared midpoint 1.75")
sx = lambda y: 51 + 189 * (y - 1)
for ii, (bounds, paint) in enumerate(((DATA["rooming"]["originalInterval"], TEAL),
                                     (DATA["rooming"]["candidateInterval"], YELLOW))):
    row = 178 + 57 * ii
    a, b = map(sx, bounds)
    line(room, (a, row), (b, row), paint)
    point(room, (a, row), paint)
    point(room, (b, row), paint)
    label(room, a - 13, row + 21, f"{bounds[0]:.2f}", paint)
    label(room, b - 13, row + 21, f"{bounds[1]:.2f}", paint)
line(room, (sx(1.75), 166), (sx(1.75), 249), MUTED, True)
label(room, 28, 284, "2 × 1.75 = 3.50 · HALF of FOUR + 1.50")
panel(room, 318, 153)
label(room, 28, 348, "ROOMING/02 · surveyed threshold and floor")
room.paragraph(28, 376, "The source has a reversible local Table comparison. The working Table top is independently at y=3.02.")
room.paragraph(28, 436, "Retain the rim, bore and fixed Seat.")
panel(room, 489, 166)
label(room, 28, 520, "Two UP receivers · separate 3D span")
room.paragraph(28, 548, "The measured span 3.506434717 differs from 3.50 by .006434717 EX-TENT.")
room.paragraph(28, 605, "The Doll misses stand. No installed correspondence follows from the arithmetic.")
standing(room, 696)
room.save("rooming-table.svg")

sequence = Sheet("ONE COB · elected phases",
                "Before, holding, advance and return with exact source boundaries and refusal.", 769)
sequence.text(22, 90, "Same occurrence · one elected movement", 14, MUTED)
for top, heading, copy, color in (
    (111, "Before · HEAD Holding", "Register the particular HALF, both CENTERs, W and the occupied finite tip receiver. Preserve original owner and source revision.", TEAL),
    (242, "During · retain support and release", "UP OVER about the Bar precedes UP AROUND ABOUT through the carried Table. One Human election. Read the supported intermediate hold.", INK),
    (373, "Advance · TAIL DOWN UNDER", "Return toward W, sacral P and Groundward Standing with both Hip points held. The mounted frame changing the HALF office is open.", YELLOW),
    (504, "Return · prove inverse and refusal", "Read C2 then C1 on the same elected Line. Both are unbound. Keep the straight Ribbon and the inherited 1.315151 Bar MISS.", RED),
):
    panel(sequence, top, 118)
    label(sequence, 30, top + 28, heading, color)
    sequence.paragraph(30, top + 53, copy)
sequence.paragraph(22, 652, "−90° through G carries a ZERO copy to Seat. This candidate and dry RE-CLASP supply no installed fold or acquired Ground.")
standing(sequence, 741)
sequence.save("half-sequence.svg")
