"""Reconstruct the reciprocal survey from pinned paths and render four plates."""
from decimal import Decimal, ROUND_HALF_UP
from hashlib import sha256
from html import escape
import json
from math import atan2, cos, degrees, dist, hypot, radians, sin
from pathlib import Path
import subprocess

OUT = Path(__file__).resolve().parent
ATLAS = "docs/architecture/inspectioning/one-working-machine"
HALL = "docs/engineering/hardening-appliance-hallway"
XXV = HALL + "/bill-xxii-janusite-atlas"
BASE = "23a82950f9a701bfd45e42263dedb5a55a058925"
TAIL = "e0dd924fb78a6050fd61a1d2a93a3d2d66e18c3c"
sources = {}


def read(commit, path):
    blob = subprocess.check_output(["git", "show", f"{commit}:{path}"], cwd=OUT)
    sources[path] = {"commit": commit, "sha256": sha256(blob).hexdigest()}
    return json.loads(blob)


def subtract(a, b):
    return [x - y for x, y in zip(a, b)]


def lerp(a, b, t):
    return [x + (y - x) * t for x, y in zip(a, b)]


def to_b(p):
    x, y, z = p
    return [x + 3, z + 5.02, .4 - y]


def to_a(p):
    x, y, z = p
    return [x - 3, .4 - z, y - 5.02]


def wedge(a, b):
    return a[0] * b[2] - a[2] * b[0]


def segments(path):
    return zip(path, path[1:])


civic = read(BASE, XXV + "/cr173-xxv/w-seam/evidence.json")["tunnel"]["curve"]["A"]
pieces = read(BASE, "docs/architecture/inspectioning/machine-atlas/third/conjoint/layering-zero.json")["pieces"]
layering = next(piece["paths"][0] for piece in pieces if piece["id"] == "snail:coil")
comparison = read("13697a8a7a3ff56a743c07811649b5fc4c50ce54", XXV + "/cr173-xxv/replatings/evidence.json")["plan"]
registry = read("c9c9aaf44af0367103dbbe109778af82d70c43f7", ATLAS + "/round-one/cr172.json")["bar"]
predecessor = read(TAIL, ATLAS + "/cr173-tail-b/handle/evidence.json")
replates = read(TAIL, ATLAS + "/cr173-tail-b/replatings/evidence.json")["sourceGeometry"]
w = read(TAIL, ATLAS + "/cr173-tail-b/w-seam/evidence.json")["geometry"]
survey = read(BASE, XXV + "/cr173-xxv/evidence.json")["Purchasing"]["eight"]
signed = read("cae6b71caddda7cd661166be46011cc7808d03ce",
              HALL + "/gobbs-groundward-standing/cr173-w-seam-cob-a-b.json")
net = signed["signedA_B"]["A"]["seam"]["netting"]
assert len(net["sections"]) == 4 and not any(row["finite_forward"] for row in net["sections"])
native = json.loads((OUT / "native.json").read_text())
helix = registry["continuous"][1]
chords = registry["registry_27_to_24"][1]["length"]

# Independently re-intersect the ordered source segments on A X/Z and B X/Y.
ENDPOINT_TOLERANCE = 1e-10


def planar_hits(first, second):
    for i, (a, b) in enumerate(segments(first)):
        u = subtract(b, a)
        for j, (c, d) in enumerate(segments(second)):
            v = subtract(d, c)
            offset = subtract(c, a)
            determinant = wedge(u, v)
            if abs(determinant) < 1e-12:
                continue
            t, s = wedge(offset, v) / determinant, wedge(offset, u) / determinant
            if all(-ENDPOINT_TOLERANCE <= k <= 1 + ENDPOINT_TOLERANCE for k in (t, s)):
                yield (i, j), (t, s)


def b_plan_chart(p):
    return [p[0], p[2], p[1]]


def index_hits(first, second):
    return {key: pair for key, pair in planar_hits(first, second)
            if all(ENDPOINT_TOLERANCE < value < 1 - ENDPOINT_TOLERANCE for value in pair)}


b_civic, b_layering = [list(map(to_b, path)) for path in (civic, layering)]
a_hits = index_hits(civic, layering)
b_hits = index_hits(list(map(b_plan_chart, b_civic)), list(map(b_plan_chart, b_layering)))
reverse_hits = index_hits(civic[::-1], layering[::-1])
reverse_b_hits = index_hits(list(map(b_plan_chart, b_civic[::-1])),
                            list(map(b_plan_chart, b_layering[::-1])))
assert len(a_hits) == len(b_hits) == len(reverse_hits) == len(reverse_b_hits) == 6, (a_hits, b_hits, reverse_hits)
assert a_hits.keys() == b_hits.keys()

endpoint_controls = []
for (i, j), (t, s) in planar_hits(civic, layering):
    if (i, j) in a_hits:
        continue
    a0, b0 = lerp(*civic[i:i + 2], t), lerp(*layering[j:j + 2], s)
    endpoint_controls.append({"segments": [i, j], "parameters": [t, s], "A": [a0, b0],
                              "signedA": b0[1] - a0[1], "includedAsInterior": False})


crossings = []
for (i, j), (t, s) in a_hits.items():
    a = [lerp(*civic[i:i + 2], t), lerp(*layering[j:j + 2], s)]
    bt, bs = b_hits[i, j]
    b = [lerp(*b_civic[i:i + 2], bt), lerp(*b_layering[j:j + 2], bs)]
    reverse_i, reverse_j = len(civic) - 2 - i, len(layering) - 2 - j
    r, q = reverse_hits[reverse_i, reverse_j]
    rb, qb = reverse_b_hits[reverse_i, reverse_j]
    assert max(abs(rb + bt - 1), abs(qb + bs - 1)) < 1e-12
    reversed_points = [lerp(*civic[::-1][reverse_i:reverse_i + 2], r),
                       lerp(*layering[::-1][reverse_j:reverse_j + 2], q)]
    inverse = max(dist(x, y) for x, y in zip(a, reversed_points))
    chart_error = max(dist(x, to_a(y)) for x, y in zip(a, b))
    assert max(inverse, chart_error, abs(t + r - 1), abs(s + q - 1)) < 1e-12
    signed_a = a[1][1] - a[0][1]
    signed_b = b[1][2] - b[0][2]
    assert abs(signed_a + signed_b) < 1e-12 and abs(signed_a) > 0
    filed = next(row for row in comparison["all_crossings"]
                 if [row["segment_one"], row["segment_two"]] == [i, j])
    assert max(dist(x, y) for x, y in zip(a, filed["pair"]["A"])) < 1e-12
    remainder = abs(signed_a) - 4

    # Section is the vertical plane through the crossing normal to the local Civic plan direction.
    dx, _, dz = subtract(*civic[i:i + 2][::-1])
    span = hypot(dx, dz)
    normal = [dx / span, 0, dz / span]
    across = [-normal[2], 0, normal[0]]
    layer_direction = subtract(*layering[j:j + 2][::-1])
    along = sum(x * y for x, y in zip(normal, layer_direction))
    assert abs(along) > 1e-12
    angle = degrees(atan2(wedge(normal, layer_direction), along))
    other = j + 96 if j < 96 else j - 96
    assert (i, other) in a_hits
    crossings.append({
        "segments": [i, j], "tA": [t, s], "tB": [bt, bs],
        "inverseSegments": [reverse_i, reverse_j], "reversedParameters": [r, q],
        "reversedBParameters": [rb, qb],
        "A": a, "B": b, "AInverse": reversed_points,
        "inverseResidual": inverse, "chartResidual": chart_error,
        "signedA": signed_a, "signedB": signed_b, "separation": abs(signed_a),
        "remainderFOUR": remainder, "minusContinuous": remainder - helix,
        "minusThreeChords": remainder - chords,
        "layeringLocalChord": dist(*layering[j:j + 2]), "windingCompanion": other,
        "section": {"originA": a[0], "normalA": normal, "horizontalAxisA": across,
                    "verticalAxisA": [0, 1, 0], "tangentDifferenceDegrees": angle,
                    "CivicCutUV": [0, 0], "LayeringCutUV": [0, signed_a],
                    "physicalOutline": None, "sameOccurrenceCOB": None},
    })

groups = []
for row in crossings:
    point = [row["A"][0][0], row["A"][0][2]]
    group = next((g for g in groups if dist(g["APlanXZ"], point) < 1e-12), None)
    if group is None:
        group = {"APlanXZ": point, "pairs": []}
        groups.append(group)
    group["pairs"].append(row["segments"])
assert [len(group["pairs"]) for group in groups] == [2, 4]

repeat = [subtract(layering[k + 96], p) for k, p in enumerate(layering[:-96])]
repeat_error = max(dist(v, [0, -1, 0]) for v in repeat)
assert len(repeat) == 49 and repeat_error < 1e-12
ground = []
for i, (a, b) in enumerate(segments(civic)):
    if a[1] * b[1] < 0:
        t = -a[1] / (b[1] - a[1])
        ground.append({"segment": i, "t": t, "inverseT": 1 - t, "pointA": lerp(a, b, t)})
assert ground and ground[0]["segment"] == 6
marked = next(row for row in crossings if row["segments"] == [0, 114])
round9 = lambda x: Decimal(str(x)).quantize(Decimal(".000000001"), rounding=ROUND_HALF_UP)
residual_rounded_operands = round9(marked["separation"]) - Decimal(4) - round9(helix)

# Check native paths in both charts without fitting these controls to any crossing.
for mode in ["push", "pull"]:
    for a, b in zip(native["charts"]["A"][mode], native["charts"]["B"][mode]):
        assert len(a["path"]) == len(b["path"])
        assert max(dist(to_b(x), y) for x, y in zip(a["path"], b["path"])) < 1e-12
        assert dist(to_b(a["held"]), b["held"]) < 1e-12
assert abs(native["charts"]["B"]["opposedVsReversedPush"] - .5708925770883362) < 1e-12

pinning = [{"id": row["id"], "pin": row["matched_Groundward_pin"],
            "start": row["ground_reference"]["A"][0], "end": row["ground_reference"]["A"][1],
            "survey": row["bearing_survey_A"]} for row in survey]
pads = replates["pads"]
loop = replates["loop"]
stock = predecessor["sourceGeometry"]
cage = next(row for row in predecessor["native"]["transported"]["detachedPointTwo"] if row["index"] == 13)
flaps = w["seam"]["singleFlaps"]
def turn_about_w(point, angle):
    _, y0, z0 = w["fixed"]["W"]
    x, y, z = point
    c, s = cos(radians(angle)), sin(radians(angle))
    return [x, y0 + (y - y0) * c - (z - z0) * s, z0 + (y - y0) * s + (z - z0) * c]


leaf_controls = []
for flap in flaps:
    rest = w["seam"]["withholding"][flap["flap"]]
    held = w["seam"]["withholding"][flap["held"]]
    phase_errors = []
    for row in flap["sweep"]:
        angle = row["signedAngle"]
        actual = row["cornersA"]
        expected = [turn_about_w(point, angle) for point in rest]
        restored = [turn_about_w(point, -angle) for point in actual]
        phase_errors.append({
            "angle": angle, "pastFirstStock": row["beyondFirstStop"],
            "direct": max(dist(a, b) for a, b in zip(expected, actual)),
            "inverse": max(dist(a, b) for a, b in zip(restored, rest)),
            "chart": max(dist(to_b(a), b) for a, b in zip(actual, row["cornersB"])),
        })
    assert max(row[key] for row in phase_errors for key in ["direct", "inverse", "chart"]) < 1e-12
    angle = flap["contact"]["degrees"] * (-1 if flap["flap"] == "here" else 1)
    center = w["u13"]["originA"]
    leaf_controls.append({"flap": flap["flap"], "heldName": flap["held"],
                          "heldCornersA": held, "heldCornersB": list(map(to_b, held)),
                          "signedAngleAtStock": angle, "stock": flap["firstStock"],
                          "contactA": flap["contact"]["A"], "sweepResiduals": phase_errors,
                          "wronglyMovedU13": dist(turn_about_w(center, angle), center)})


assert len(pinning) == 8 and len(cage["native"]["faces"]) > 0
assert all(len(face) == 4 for face in cage["native"]["faces"])
evidence = {
    "sources": sources, "crossings": crossings, "projectedPointGroups": groups, "groundCrossings": ground,
    "endpointTolerance": ENDPOINT_TOLERANCE, "endpointControls": endpoint_controls,
    "recurrence": {"samples": len(repeat), "offsetA": [0, -1, 0], "maxResidual": repeat_error},
    "measures": {"humanRoundedOperandsResidual": str(residual_rounded_operands),
                 "exactRoundedResidual": str(round9(marked["minusContinuous"])),
                 "continuousZERO": helix, "sampledZERO": chords,
                 "continuousMinusChords": helix - chords, "continuousVII": registry["continuous"][0],
                 "sampledVII": registry["registry_27_to_24"][0]["length"],
                 "assembledRibbon": registry["registry_27_to_24"][2]["length"],
                 "archivedPhase": registry["filed_phase"], "marks": registry["marks_layering"],
                 "mountedOrientation": registry["mounted_orientation"],
                 "sameOccurrenceCOB": registry["same_occurrence_cob"]},
    "perCrossingElectionStatus": {"appliesTo": [r["segments"] for r in crossings],
                                  "pushAndPull": "separate native comparisons, no registered transfer",
                                  "withheld": "preserve both prior offices, supports and Mark",
                                  "mountedSweep": None, "loadedInterference": None,
                                  "candidateStitchOpenings": None, "pairedSIXandFIVE": None},
    "pinning": pinning, "pads": pads, "u13": loop, "fixed": w["fixed"],
    "fixedB": w["fixedB"], "toeArcs": stock["leafs"]["detachedToeTrial"],
    "stockStops": leaf_controls,
    "borrowedSectionControls": stock["detachedBorrowedSection"], "table": stock["table"],
    "u13NativeAndDetachedCage": cage,
    "gobbsNative": {"net": net, "marks": signed["signedA_B"]["A"]["seam"]["marks"],
                    "wallCatchControl": signed["wallCatchControl"]},
    "priorOrdinary": {
        "build": predecessor["ordinaryViewport"]["build"],
        "BPortrait": predecessor["ordinaryViewport"]["checks"][0],
        "hailingSameOwner": predecessor["ordinaryHailing"]["exactReload"],
        "wrongRecipientRefused": predecessor["ordinaryHailing"]["wrongRecipientRefused"],
        "withdrawnRefused": predecessor["ordinaryHailing"]["withdrawnSelectionRefused"],
    },
}
path = OUT / "evidence.json"
if path.exists() and (layout := json.loads(path.read_text()).get("staticLayout")):
    evidence["staticLayout"] = layout
path.write_text(json.dumps(evidence, indent=2) + "\n")

INK = "#182b38"
BLUE = "#225d9e"
GREEN = "#07695c"
AMBER = "#8b460a"
GREY = "#526678"
GRID = "#cbd6dd"
PAPER = "#f6fafb"


def label(x, y, text, size=20, color=INK):
    return (f'<text x="{x}" y="{y}" fill="{color}" font-size="{size}">'
            f'{escape(str(text))}</text>')


def trace(points, color, width=2, dash="", closed=False):
    tag = "polygon" if closed else "polyline"
    coords = " ".join(f"{x:.2f},{y:.2f}" for x, y in points)
    stroke = f' stroke-dasharray="{dash}"' if dash else ""
    return (f'<{tag} points="{coords}" fill="none" stroke="{color}" '
            f'stroke-width="{width}" stroke-linejoin="round"{stroke}/>')


def dot(x, y, color, r=4, hollow=False):
    fill = PAPER if hollow else color
    return f'<circle cx="{x:.2f}" cy="{y:.2f}" r="{r}" fill="{fill}" stroke="{color}" stroke-width="2"/>'


def guide(a, b, color=GRID):
    return trace([a, b], color, 1)


def sheet(name, title, description, items, height):
    out = [
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 760 {height}" role="img" aria-labelledby="title desc">',
        f'<title id="title">{escape(title)}</title><desc id="desc">{escape(description)}</desc>',
        f'<rect width="760" height="{height}" fill="{PAPER}"/>',
        '<g font-family="system-ui,sans-serif">',
        label(30, 52, title, 35),
        label(31, 86, description, 20, GREY),
        guide((30, 106), (730, 106)), *items,
        guide((30, height - 55), (730, height - 55)),
        label(31, height - 24, "EARLINE FROM HERE, FROM HERE · TAIL B · CR-173 ROUND ONE", 17, GREEN),
        "</g></svg>",
    ]
    (OUT / name).write_text("\n".join(out) + "\n")


def b_plot(p):
    return [295 + 67 * (p[0] - 6), 376 - 67 * (p[1] - 2.02)]


items = [
    label(31, 144, "B PLAN · X / Y", 22),
    label(495, 146, "Civic Tunnel", 22, BLUE),
    label(495, 182, "Layering ZERO coil", 22, GREEN),
    label(495, 218, "Eight surveyed Ground pins", 18, GREY),
    label(495, 250, "HERE and THERE Lily Pads", 18, GREY),
]
for pad_name in ["here", "there"]:
    items.append(trace([b_plot(to_b(p)) for p in pads[pad_name]["corners"]], GRID, 2, "7 6", True))
for pin in pinning:
    items.append(guide(b_plot(to_b(pin["start"])), b_plot(to_b(pin["end"])), GREY))
    items.append(dot(*b_plot(to_b(pin["end"])), GREY, 3))
items.extend([trace(list(map(b_plot, b_layering)), GREEN, 3),
              trace(list(map(b_plot, b_civic)), BLUE, 3)])
# Three Civic addresses share two plan points.
for a, pair_label, offset in [(crossings[0], "0 : 18 / 114", (14, -15)),
                              (crossings[2], "7 : 6 / 102", (13, 26)),
                              (crossings[4], "25 : 6 / 102", (-142, -14))]:
    x, y = b_plot(a["B"][0])
    if a["segments"][0] != 25:
        items.append(dot(x, y, AMBER, 6))
    items.append(label(x + offset[0], y + offset[1], pair_label, 19, AMBER))
items.append(dot(*b_plot(to_b(endpoint_controls[0]["A"][0])), AMBER, 5, hollow=True))
items.extend([label(495, 322, "Two shared plan points", 18, AMBER),
              label(495, 354, "Open circle · winding vertex", 18, AMBER),
              label(495, 422, "49 repeated coil samples", 18, GREEN),
              label(495, 452, "Separated by 96 addresses", 18),
              label(495, 482, "A elevation drops 1.00", 18),
              label(31, 553, "SIX is the fixed length reference. The six interior crossings count addresses.", 18),
              label(31, 583, "FIVE is the appointed Purchasing Surfacing. A local mount remains open.", 18)])
sheet("plan.svg", "Layering ZERO from B", "Signed source plan · 35 Civic and 145 Layering samples", items, 670)

items = [label(31, 140, "A ELEVATION · signed gaps    |    B DEPTH has opposite sign", 20)]
vertical = 24
for n, row in enumerate(crossings):
    x = 30 + 357 * (n % 2)
    y = 173 + 186 * (n // 2)
    civic_y = y + 60
    layer_y = civic_y - vertical * row["signedA"]
    center = x + 208
    independent = AMBER if row["segments"] == [0, 114] else GREEN
    c, l = row["segments"]
    items.extend([label(x, y, f"Civic {c} / Layering {l}", 22, independent),
                  guide((center, y + 30), (center, y + 169)),
                  guide((center - 27, civic_y), (center + 27, civic_y), BLUE),
                  guide((center - 27, layer_y), (center + 27, layer_y), GREEN),
                  dot(center, civic_y, BLUE), dot(center, layer_y, GREEN),
                  label(x, y + 45, f"A {row['signedA']:+.6f}", 18, BLUE),
                  label(x, y + 75, f"B {row['signedB']:+.6f}", 18, GREEN),
                  label(x, y + 105, f"|A| − FOUR {row['remainderFOUR']:+.6f}", 17),
                  label(x, y + 135, f"Minus ZERO {row['minusContinuous']:+.6f}", 17, AMBER),
                  guide((x, y + 173), (x + 335, y + 173))])
items.extend([label(31, 752, "Local vertical sections through shared plan position · centerline samples", 18),
              label(31, 780, "All six pairs are depth-separated. Finite inner boundaries are still open.", 18, AMBER)])
sheet("sections.svg", "Six depth sections", "Pairs ordered by Civic segment, then Layering segment", items, 860)


def normalize_chart(paths, box):
    x0, y0, width, height = box
    xs = [p[0] for p in paths]
    ys = [p[1] for p in paths]
    xmin, ymin, xmax, ymax = min(xs), min(ys), max(xs), max(ys)
    return lambda x: [x0 + width * (x[0] - xmin) / (xmax - xmin),
                      y0 - height * (x[1] - ymin) / (ymax - ymin)]


nb = native["charts"]["B"]
controls = nb["push"] + nb["pull"]
chart = normalize_chart([p for f in controls for p in f["path"]], (59, 365, 306, 186))
items = [label(31, 143, "B BAR COMPARISON · X / Y", 22)]
for mode, color in [("push", BLUE), ("pull", GREEN)]:
    for phase in nb[mode]:
        items.append(trace(list(map(chart, phase["path"])), GREY if phase["station"] == 0 else color,
                           3 if abs(phase["station"]) == 3 else 1.25,
                           "4 4" if abs(phase["station"]) < 3 else ""))
    items.append(dot(*chart(nb[mode][-1]["held"]), color, 6))
items.extend([
    label(420, 167, "+27° PUSH · FROM", 22, BLUE),
    label(420, 201, "−27° PULL · TOWARD", 22, GREEN),
    label(420, 247, "0.570893 from reversed PUSH", 18, AMBER),
    label(420, 278, "Each own inverse restores", 18),
    label(420, 309, "0.60 issued · 0.40 re-rolled", 18),
    label(31, 415, "WITHHOLD · ZERO states, both Hip anchors and standing COB Mark", 18, GREEN),
    label(31, 451, "HERE-only stock stops at Seat-back (−15.154°).", 19, AMBER),
    label(31, 482, "Monitor-only stock stops at the cabinet Bar (+35.059°).", 19, AMBER),
    label(31, 524, "Bar traces and stock stops retain separate frames at all six crossings.", 18),
    label(31, 552, "The common held-end → finite opening relation remains open.", 18, AMBER),
])
sheet("elections.svg", "Independent PUSH and PULL", "Withheld zero, signed station steps and exact inverse", items, 635)


def toe_plot(p):
    return [64 + 199 * (p[2] - 1.65), 402 - 141 * p[1]]


items = [label(31, 141, "Civic Toe arcs · detached A depth and elevation", 22)]
for index, trial in enumerate(stock["leafs"]["detachedToeTrial"]):
    samples = [toe_plot(row["outerTrialA"]) for row in trial["samples"]]
    items.append(trace(samples, [BLUE, GREEN][index], 2, "5 4"))
for toe in loop["toes"]:
    x, y = toe_plot(toe["A"])
    is_inner = (toe["ordinal"], toe["kind"]) in [(11, "trailingToe"), (16, "leadingToe")]
    color = BLUE if toe["ordinal"] == 11 else GREEN
    items.append(dot(x, y, color, 5, hollow=is_inner))
inner = [toe_plot(t["A"]) for t in loop["toes"]
         if (t["ordinal"], t["kind"]) in [(11, "trailingToe"), (16, "leadingToe")]]
items.extend([trace(inner, GREY, 1, "5 4"), dot(*toe_plot(w["u13"]["originA"]), AMBER, 6),
              label(41, 447, "I11 and I16 · four distinct Toes", 18),
              label(41, 476, "U13 · .50 Stitch and .52 boundary", 18, AMBER),
              label(41, 505, "Inner civic gap 1.094464", 18, GREY)])
for mode, center, color in [("native", [477, 312], BLUE), ("projection", [641, 312], GREEN)]:
    body = cage[mode]
    origin = body["from"]["origin"]
    for face in body["faces"]:
        points = []
        for point in face:
            x, y, z = subtract(point, origin)
            points.append([center[0] + 79 * x + 43 * z, center[1] - 77 * y - 25 * z])
        items.append(trace(points, color, 1.5, closed=True))
    items.append(dot(*center, color, 3))
items.extend([label(422, 185, "One authored U13 Cage", 20),
              label(420, 402, "Native rim", 18, BLUE),
              label(570, 402, "Projected rim", 18, GREEN),
              label(420, 446, "Four corners per section", 18),
              label(420, 476, ".04 Quadrangling-Menting", 18, GREY),
              label(420, 505, ".04 physical Table stock", 18, AMBER),
              label(31, 555, "Preceding loop → THROUGH common Stitch → succeeding opening", 20, GREEN),
              label(31, 588, "Both EYE offices and the separate physical mounts remain in view.", 18),
              label(31, 620, "Borrowed section +.03 centered. Four native Tip cuts remain MISS.", 18, AMBER)])
sheet("stitch.svg", "Two ZEROES through U13", "Held Stitch, independent Toe arcs and same-address Caging", items, 700)
