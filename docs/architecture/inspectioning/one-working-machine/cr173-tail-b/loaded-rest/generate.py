"""Generate source-addressed Tail B diagrams and the twelve-stage PRETEND ledger."""
import argparse
from hashlib import sha256
from html import escape
import json
from math import acos, degrees, dist, hypot
from pathlib import Path
import re
import subprocess

HERE = Path(__file__).resolve().parent
ATLAS = "docs/architecture/inspectioning/one-working-machine"
BASE = "e2fbce3b29406d558c7373b3f152c8ee60649b75"
TAIL = ATLAS + "/cr173-tail-b"
FORWARD = "181098b4f762f32d4c17982653cae22c556311ae"
XXVI = "088ed5ffd68dfdf939b82cb061ad76ecea2cbce8"
sources = {}


def read(revision, path):
    data = subprocess.check_output(["git", "show", f"{revision}:{path}"], cwd=HERE)
    sources[path] = {"revision": revision, "sha256": sha256(data).hexdigest()}
    return json.loads(data)


def to_b(p):
    return [p[0] + 3, p[2] + 5.02, .4 - p[1]]


def to_a(p):
    return [p[0] - 3, .4 - p[2], p[1] - 5.02]


def delta(a, b):
    return [y - x for x, y in zip(a, b)]


def lerp(a, b, fraction):
    return [x + fraction * (y - x) for x, y in zip(a, b)]


def paired(a):
    return {"A": a, "B": to_b(a), "AFromB": to_a(to_b(a))}


def project_table(a, b, center):
    parameter = (center[1] - a[1]) / (b[1] - a[1])
    point = lerp(a, b, parameter)
    radius = hypot(point[0] - center[0], point[2] - center[2])
    return {"t": parameter, "inverseT": 1 - parameter, "cut": paired(point),
            "radial": radius, "outerMargin": 1.50 - radius, "bore": .32,
            "finiteSegment": 0 <= parameter <= 1, "tableStock": .32 <= radius <= 1.50}


six = read(BASE, TAIL + "/six-through-five/evidence.json")
handle = read(BASE, TAIL + "/handle/evidence.json")
standing = read(BASE, TAIL + "/evidence.json")
detent = read(BASE, ATLAS + "/cr171-tail-b/evidence.json")["detents"]["historicalRail"]
gallery = read(BASE, ATLAS + "/cr168-tail-b/witness.json")
layer = read(XXVI, ATLAS + "/round-one/cr173-layering-zero.json")
cloth = read(FORWARD, ATLAS + "/round-one/cr173-re-platings.json")["pads"]
app = "93b55e5f68ff60c9950417eb110e2a65b72e90a0"

first = standing["firstTouch"]["observations"]
pointing = []
for row in first:
    quoted = re.search(r"A point \(([^)]*)\), B point \(([^)]*)\)", row["first"])
    if quoted:
        a, b = (list(map(float, part.split(", "))) for part in quoted.groups())
        assert dist(to_b(a), b) < 2e-6
        pointing.append({"input": row["input"], "monitorPoint": paired(a),
                         "publishedBRounded": b, "roundedChartError": dist(to_b(a), b),
                         "nativeOffsetText": row["first"]})
    else:
        pointing.append({"input": row["input"], "monitorPoint": None, "nativeOffsetText": row["first"]})

pointer = next(row["monitorPoint"]["A"] for row in pointing if row["input"] == "pointer")
eye = six["fixed"]["Eye"]
center = handle["sourceGeometry"]["table"]["center"]
table_cut = project_table(eye, pointer, center)
assert table_cut["t"] > 1 and table_cut["outerMargin"] < 0
reanchor = {"previousPointer": paired(pointer), "appointedWristPoint": paired(pointer),
            "coincidentOriginOnly": True, "wristBasis": None, "finiteAnatomicalReach": None,
            "wristToTableCenterA": delta(pointer, center), "wristToTableCenterB": delta(to_b(pointer), to_b(center)),
            "eyeToMonitorThroughTableExtension": table_cut}

retained = standing["guardedOwners"]
assert retained["b1"]["turn"] == 1 and retained["b2"]["turn"] == retained["bCurrentTurn"] == 2
assert retained["bTermsDiffer"] and retained["sameFilePathAfterB2"]
assert not retained["bRoadsDiffer"] and not retained["priorReaderStillResolves"]
assert retained["bTail1"] == retained["bTail2"]
hailing = handle["ordinaryHailing"]
assert hailing["exactReload"] and hailing["wrongRecipientRefused"] and hailing["withdrawnSelectionRefused"]
temporal = {
    "previous": {"turn": 1, "owner": "B", "term": "earlier authored TERM", "tail": retained["bTail1"]},
    "entered": {"turn": 2, "owner": "B", "term": "succeeding authored TERM", "tail": retained["bTail2"]},
    "termDistinct": retained["bTermsDiffer"], "oneFilePath": retained["sameFilePathAfterB2"],
    "roadDistinct": retained["bRoadsDiffer"], "previousReaderStillResolves": retained["priorReaderStillResolves"],
    "priorStoredExactly": retained["priorStoredExactly"], "aUnaffected": retained["aUnaffected"],
    "wrongOwnerRefused": retained["foreignMaterialRefused"], "staleRevisionRefused": retained["staleFileRevisionRefused"],
    "duplicateRefused": all(retained[k]["repeatRefused"] for k in ["b1", "b2"]),
    "wrongRecipientRefused": hailing["wrongRecipientRefused"],
    "withdrawnRefused": hailing["withdrawnSelectionRefused"], "sameOwnerHailingExactReturn": hailing["exactReload"],
    "nextConsequentialTurn": None,
}

rows = handle["native"]["transported"]["detachedPointTwo"]
assert len(handle["native"]["orderedCivicIdentities"]) == 25
spatial = []
for earlier, later in zip(rows, rows[1:]):
    assert earlier["interval"][1] == later["interval"][0]
    pair = {"boundary": earlier["interval"][1], "letters": [earlier["id"], later["id"]]}
    for mode in ["native", "projection"]:
        a = earlier[mode]["toward"]
        b = later[mode]["from"]
        # Each cap has the opposite winding on exit. Compare its full corner set.
        incoming, outgoing = later[mode]["faces"][0], earlier[mode]["faces"][1]
        rim_gap = max(max(min(dist(x, y) for y in to) for x in frm)
                      for frm, to in [(outgoing, incoming), (incoming, outgoing)])
        axes = [sum(i * j for i, j in zip(x, y)) for x, y in zip(a["basis"], b["basis"])]
        angle_changes = [degrees(acos(max(-1.0, min(1.0, cosine)))) for cosine in axes]
        distance = dist(a["origin"], b["origin"])
        assert distance < 1e-12, (mode, pair["boundary"], distance, rim_gap)
        pair[mode] = {"earlierToward": paired(a["origin"]), "laterFrom": paired(b["origin"]),
                      "originGap": distance, "rimGap": rim_gap, "basisAngleChangesDegrees": angle_changes,
                      "outgoingRimA": outgoing, "incomingRimA": incoming,
                      "outgoingRimB": list(map(to_b, outgoing)), "incomingRimB": list(map(to_b, incoming))}
    spatial.append(pair)

assert next(r for r in spatial if r["boundary"] == .52)["native"]["rimGap"] < 1e-12
assert next(r for r in spatial if r["boundary"] == .60)["native"]["rimGap"] > .20

collar_pair = cloth["Collar_transport"]
assert len(collar_pair["A"]["purchases"]) == len(collar_pair["B"]["purchases"]) == 4
assert all(dist(to_b(collar_pair["A"][k]), collar_pair["B"][k]) < 1e-12 for k in ["cup", "collar"])
assert all(abs(collar_pair[c]["inverseResidual"]) < 1e-12 for c in ["A", "B"])
net = six["gobbsNative"]["net"]
assert all(not trial["finite_forward"] for trial in net["sections"])
assert len(six["crossings"]) == 6 and six["recurrence"]["samples"] == 49

# Status records distinguish what the Human proposes and what each existing source supports.
states = [
    ("I take seated Standing", "Human appointment and exact Seat source", "NINTH, Seat and prepared SIX",
     "The elected grip is taking seated Standing. I may withhold at this Seat.", "Mounted grip and its relation to the elected end"),
    ("I point TOWARD a Door", "Native first contact and separate controls in prior witness", "firstTouch and ROOMING/01 jamb",
     "I can regard TOUCH, SWIRL and Door as separately addressed. Keyboard carries no measured offset.", "Fresh phone SWIRL through the Door"),
    ("I TOUCH Pocketing", "Source producer and signed prospect", "native III pocket and ROOMING/01 prepared /01",
     "I can regard the prepared prospect. Pocketing TOUCH and the later DOWN sweep retain separate addresses.", "One continuous gesture that still binds both occurrences"),
    ("I regard the loaded Detent", "Human appointment and detached rail", "historical Rail progress 0, .50, 1",
     "The 90° state travels and the 180° state holds in the filed rail. Capture uses separate confirmation.", "An owner-local installed loaded Detent in the appointed path"),
    ("I PRETEND SCOOP DOWN UNDER", "Human appointment and finite adverse", "Camera presentation and four finite OAG sections",
     "I regard down and then TOWARD HERE. Four native neutral Tip cuts miss. The retained Tip read stays separate.", "A finite supported curved path joining the same crossing and COB Tip"),
    ("I pause in Understage", "Ordinary control or attributed witness", "Regarding Stands at NINTH and Understage Return",
     "I can withhold the next station. A paused Regard keeps the prior receipt.", "Material-loaded pause with a fitted receiving link"),
    ("I appoint Wrist where Pointer was", "Detached positional comparison", "the filed first-TOUCH Monitor point and TABLE finite cut",
     "I reuse the prior origin. The extension of that Eye-to-Monitor segment misses the Table stock.", "A signed anatomical basis and reachable occupied section"),
    ("I Fashion around TABLE and Doll", "Human appointment and prepared sources", "TABLE .32 bore, three holdings, Doll stand Storybooking",
     "I regard Center Bar, XT and YT separately. The triangular platter remains a proposed mount.", "A fitted platter, Wrist transmission and common supported pivot"),
    ("I regard one Character's reserved EX-TENT", "Exact fixture Caging and Human Cup appointment", "I12, U13 and I14 between Slate and Cup inquiries",
     "I keep the native and projected four-corner rims. U13's ordered interval has its own spatial extent.", "A source-registered Slate-to-Cup globular transition"),
    ("I PRETEND Airplane backs up", "Human appointment and established owner-local history", "B TURN 1 predecessor and TURN 2 current",
     "The Tail point and Road match while authored TERMS differ. An interval of space carries its own address.", "A backing path and finite Landinging for each Character"),
    ("I PRETEND Sail Cloth receives", "Human appointment and exact prepared Cloth transport", "Cup, Collar, U13, both Eyes, toes and aft 180°",
     "I keep the preceding loop through U13. The next receiving opportunity follows the predecessor.", "A same-occurrence signed Cloth rim, finite receiver and supported material"),
    ("I withhold or Return", "Exact ordinary Return and separately guarded RE-STEP", "owner-local receipt, Detent and Hailing guards",
     "I retain my File, TERM, TURN and standing Mark. Qualified RE-STEP has its own deliberate act.", "A loaded confirmed RE-STEP and actual carried 27 TO 24"),
]
ledger = []
for step, (title, status, source, regard, open_joint) in enumerate(states, start=1):
    ledger.append({"step": step, "firstPerson": title, "classification": status, "sourceAddress": source,
                   "regarding": regard, "firstUnregistered": open_joint, "owner": "B retained fixture",
                   "enteredTurn": 2, "fileReceiptEffect": "preserve existing receipt",
                   "standingCobMark": "retained", "humanMark": "separate prospective election",
                   "whenWithheld": "hold the preceding owner-local standing and source",
                   "consequentialTurn": None})

def frame_pair(source_a, toward_a, scope):
    return {"source": paired(source_a), "toward": paired(toward_a), "scope": scope,
            "signedA": delta(source_a, toward_a), "signedB": delta(to_b(source_a), to_b(toward_a))}


jamb = gallery["rooming"]["doors"][0]
u13_rim = next(r for r in rows if r["index"] == 13)
seat = six["fixed"]["Seat"]
marked_reference = [
    frame_pair(*handle["sourceGeometry"]["handle"]["a"], "prepared SIX, not measured grasp"),
    frame_pair(to_a(jamb["jamb"][0]), to_a(jamb["jamb"][1]), "one signed edge of the particular jamb"),
    frame_pair(to_a(jamb["prospects"][0]["corners"][0]), to_a(jamb["prospects"][0]["corners"][1]),
               "prepared /01 prospect edge, no DOWN occurrence mapped"),
    {"scope": "historical rail coordinates only", "rail": detent["rehearsalRail"],
     "signedA": None, "signedB": None},
    frame_pair(*net["directed_tip"], "neutral standing Tip section, not a Scoop path"),
    frame_pair(seat, seat, "fixed Seat datum through Understage Pause and Return"),
    frame_pair(pointer, pointer, "proposed common origin, orientation and supported reach unregistered"),
    frame_pair(center, [center[0] + 1.50, center[1], center[2]], "Table center to its +X radial rim"),
    frame_pair(u13_rim["native"]["from"]["origin"], u13_rim["native"]["toward"]["origin"],
               "native U13 reservation endpoints, projection kept separately"),
    frame_pair(retained["bTail1"]["point"], retained["bTail2"]["point"],
               "coincident recorded Tail point at distinct owner-local authored TERMS"),
    frame_pair(collar_pair["A"]["cup"], collar_pair["A"]["collar"], "prepared Cup to Collar only"),
    frame_pair(seat, seat, "fixed Seat datum with exact entering and returned owner-local standing"),
]
for row, reference in zip(ledger, marked_reference):
    row["signedComparison"] = reference


parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--ordinary", type=Path, help="verified comparative native browser output")
args = parser.parse_args()
result_file = HERE / "evidence.json"
previous = json.loads(result_file.read_text()) if result_file.exists() else {}
fresh = json.loads(args.ordinary.read_text()) if args.ordinary else previous.get("currentOrdinary")
if fresh:
    assert fresh["build"] == app
    assert all(x["paused"]["nextDisabled"] and x["paused"]["exactReturn"] for x in fresh["checks"])
    assert fresh["ownerRevisionIndependence"]

evidence = {
    "sources": sources, "nativeExecutable": app, "stages": ledger,
    "standing": {name: paired(six["fixed"][name]) for name in ["Seat", "Eye", "W", "Sacral", "Lhip", "Rhip", "U13"]},
    "firstTouch": pointing, "attributedFirstTouchResults": [{k: r[k] for k in ["input", "cancelled", "staleRefusal",
        "materialRetained", "swirlAndSeparateDoor"]} for r in first], "wristReanchor": reanchor,
    "rooming": {"surveyed": len(gallery["rooming"]["doors"]), "sample": gallery["rooming"]["doors"][0]},
    "loadedDetent": {"humanAppointment": "loaded OVER ACROSS at rest", "historicalRail": detent,
                     "presentMountedDetent": None}, "ownerLocalTime": temporal,
    "guardedHailing": {"verifiedPriorInputs": [r["method"] for r in hailing["evidence"]],
                       "twoSaved": hailing["savedTwo"], "wrongRecipient": hailing["wrongRecipientRefused"],
                       "withdrawn": hailing["withdrawnSelectionRefused"]},
    "caging": {"fixtureOrderedIdentities": handle["native"]["orderedCivicIdentities"],
               "source": handle["native"]["source"], "sampledIntervals": [r["interval"] for r in rows],
               "successiveSpatialBoundaries": spatial,
               "fixtureDoesNotProveUniversalCount": True,
               "rimFixture": next(r for r in rows if r["index"] == 13),
               "installedHingeOrSailClothSection": None},
    "cloth": {"fittings": cloth["Cloth_source"], "preparedReference": collar_pair,
              "angleOffices": cloth["angle_offices"], "actualMount": cloth["actual_mount"],
              "priorLoop": six["u13"], "stockStops": six["stockStops"],
              "finiteSectionControls": six["borrowedSectionControls"], "pairedReceiver": None},
    "netting": {"neutral": net, "retainedGobbs": {"roleIssue": 7968784873,
        "A": [5.321871898, 2.15, -.600286629], "planeT": .180573258, "reverseT": .819426742,
        "fourFiniteMisses": True}, "civicGround": six["groundCrossings"],
        "standingAndProspectiveMarks": six["gobbsNative"]["marks"],
        "wallCatchControl": six["gobbsNative"]["wallCatchControl"]},
    "inheritedComparison": {"twoPlanPoints": six["projectedPointGroups"], "signedSections": six["crossings"],
        "windingRecurrence": six["recurrence"], "endpointControls": six["endpointControls"],
        "phase": six["measures"]["archivedPhase"], "pins": six["pinning"], "pads": six["pads"],
        "table": handle["sourceGeometry"]["table"], "nearEye": handle["sourceGeometry"]["oldEye"],
        "squaresAndEnclosure": layer["enclosure"]},
    "priorOrdinary": handle["ordinaryViewport"], "currentOrdinary": fresh,
}
for recorded_check in ["staticLayout", "focusedTests"]:
    if recorded_check in previous:
        evidence[recorded_check] = previous[recorded_check]
result_file.write_text(json.dumps(evidence, indent=2) + "\n")

PAPER = "#f7faf9"
INK = "#173240"
BLUE = "#285e91"
GREEN = "#0a6654"
AMBER = "#8f4810"
LINE = "#aabfc1"


def text(x, y, label, size=22, color=INK):
    return f'<text x="{x}" y="{y}" fill="{color}" font-size="{size}">{escape(str(label))}</text>'


def trace(points, color=BLUE, width=2, dash="", closed=False):
    tag = "polygon" if closed else "polyline"
    coords = " ".join(f"{x:.2f},{y:.2f}" for x, y in points)
    pattern = f' stroke-dasharray="{dash}"' if dash else ""
    return f'<{tag} points="{coords}" fill="none" stroke="{color}" stroke-width="{width}"{pattern}/>'


def point(p, color=GREEN, open_point=False):
    x, y = p
    fill = PAPER if open_point else color
    return f'<circle cx="{x:.2f}" cy="{y:.2f}" r="5" fill="{fill}" stroke="{color}" stroke-width="2"/>'


def rule(y):
    return trace([(30, y), (730, y)], LINE, 1)


def sheet(file, title, subtitle, items, height):
    svg = [
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 760 {height}" role="img" aria-labelledby="title desc">',
        f'<title id="title">{escape(title)}</title><desc id="desc">{escape(subtitle)}</desc>',
        f'<rect width="760" height="{height}" fill="{PAPER}"/>',
        '<g font-family="system-ui,sans-serif">',
        text(30, 51, title, 35), text(31, 85, subtitle, 20, BLUE), rule(105),
        *items, rule(height - 54),
        text(31, height - 23, "EARLINE FROM HERE, FROM HERE · TAIL B · CR-173 ROUND ONE", 18, GREEN),
        "</g></svg>",
    ]
    (HERE / file).write_text("\n".join(svg) + "\n")


# B's planar distances share a scale. Only established source segments are plotted.
def b_plan(p):
    return [304 + 51 * (p[0] - 6), 363 - 51 * (p[1] - 2.02)]


items = [text(32, 143, "B PLAN · X / Y", 22)]
for pad in ["here", "there"]:
    items.append(trace([b_plan(to_b(p)) for p in six["pads"][pad]["corners"]], LINE, 1.3, "6 5", True))
for pin in six["pinning"]:
    a, b = (b_plan(to_b(pin[k])) for k in ["start", "end"])
    items.extend([trace([a, b], BLUE, 1.6), point(b, BLUE)])
for p, color in [(six["fixed"]["Seat"], GREEN), (pointer, AMBER), (center, BLUE), (six["fixed"]["U13"], GREEN)]:
    items.append(point(b_plan(to_b(p)), color))
door = gallery["rooming"]["doors"][0]
items.append(trace(list(map(b_plan, door["jamb"])), AMBER, 5))
items.extend([text(32, 186, "Eight Groundward pins", 19, BLUE),
              text(32, 220, "Two Lily Pad frames", 19),
              text(490, 146, "ROOMING/01", 21, AMBER),
              text(490, 181, "Particular Door jamb", 19, AMBER),
              text(490, 216, "Monitor first TOUCH", 19, AMBER),
              text(490, 249, "Seat and held SIX", 19, GREEN),
              text(490, 282, "U13 remains fixed", 19, GREEN),
              rule(465),
              text(32, 502, "1  I take seated Standing. I can withhold.", 21),
              text(32, 536, "2  I point TOWARD a Door. TOUCH and SWIRL have separate sources.", 18),
              text(32, 570, "3  I regard Pocketing. The later DOWN sweep is a second occurrence.", 18),
              text(32, 605, "4  The filed Detent travels at 90° and holds at 180°.", 19, GREEN)])
sheet("seated.svg", "Seated grip and prepared Detent", "Particular Door, first contact and B's own retained standing", items, 685)

# Detached A elevation of the actual Eye-to-Monitor line and its Table-plane extension.
def yz(p):
    return [53 + 130 * (p[2] + 3.2), 410 - 94 * (p[1] - 1.25)]


cut = table_cut["cut"]["A"]
tip_start, tip_end = net["directed_tip"]
items = [text(32, 140, "A Y / Z SECTION · source projection and distinct Tip control", 21),
         trace([yz(eye), yz(pointer)], BLUE, 3), trace([yz(pointer), yz(cut)], AMBER, 2, "6 5"),
         trace([yz([6, 3.02, -3.50]), yz([6, 3.02, -.50])], LINE, 1.3),
         trace([yz(tip_start), yz(tip_end)], GREEN, 3),
         point(yz(eye), BLUE), point(yz(pointer), BLUE), point(yz(cut), AMBER, True),
         point(yz(tip_end), GREEN), text(95, 374, "Eye", 19, BLUE),
         text(277, 298, "Pointer origin", 19, BLUE),
         text(405, 234, "TABLE plane", 20),
         text(434, 269, "t 1.198416 · extended line", 18, AMBER),
         text(434, 301, "Rim margin −2.707404", 18, AMBER),
         text(434, 333, "Wrist basis remains open", 18),
         text(160, 487, "Standing neutral COB TIP", 19, GREEN),
         text(421, 434, "OAG · four finite opening MISSes", 18, AMBER),
         text(421, 465, "Neutral t 3.98 · retained t .180573", 18),
         rule(514),
         text(32, 551, "5  I PRETEND SCOOP down under and bring up TOWARD HERE.", 19),
         text(32, 585, "6  I pause Understage. The prior receipt can stay held.", 19, GREEN),
         text(32, 619, "7  I appoint the Wrist where the Pointer was.", 19),
         text(32, 653, "8  I regard three separate holds, TABLE and the Doll Stand.", 19)]
sheet("scoop.svg", "SCOOP, pause and the Wrist", "Finite Table refusal and the distinct OAG comparison", items, 731)

items = [text(32, 142, "Spatial reservation · ordered normalized intervals", 22)]
for i, row in enumerate(rows):
    x = 38 + 97 * i
    color = GREEN if row["index"] == 13 else BLUE
    items.extend([trace([(x, 203), (x+88, 203)], color, 6), text(x, 184, f"I{row['index']}", 20, color),
                  text(x, 241, f"{row['interval'][0]:.2f}", 18, color)])
items.extend([text(691, 241, ".68", 18, BLUE), rule(262)])

for n, (address, color) in enumerate([(.52, GREEN), (.60, AMBER)]):
    pair = next(r for r in spatial if r["boundary"] == address)
    midpoint = pair["native"]["earlierToward"]["A"]
    slide_x = 193 + 354 * n
    for rim, style in [("outgoingRimA", ""), ("incomingRimA", "5 4")]:
        points = []
        for x, y, z in pair["native"][rim]:
            dx, dy, dz = delta(midpoint, [x, y, z])
            points.append((slide_x + 106 * dx + 39 * dz, 369 - 99 * dy - 43 * dz))
        items.append(trace(points, color if style else BLUE, 2, style, True))
    issues = "Same origin and rim" if n == 0 else "Same origin · .238058 native rim offset"
    items.extend([point((slide_x, 369), color), text(36 + n * 355, 299, f"Boundary {address:.2f}", 22),
                  text(36 + n * 355, 461, issues, 18, color)])
items.extend([rule(485), text(32, 522, "9  I regard the interval for a Character. This fixture has 25 identities.", 19),
              text(32, 558, "10  I PRETEND Airplane backs up. Terms and space remain separate.", 19),
              text(32, 598, "B TURN 1 → 2 · different TERMS, same File path and Tail point", 20, GREEN),
              text(32, 632, "Earlier receipt preserved · old-revision reader refused", 19, AMBER)])
sheet("reservation.svg", "Character and TERM", "Separate spatial rims and owner-local temporal succession", items, 712)

items = [text(32, 143, "Prepared Cup-to-Collar relation · B elevation X / depth", 21),
         text(32, 178, "Four Cloth corners · .96 × .22 · +50.710593°", 20, GREEN)]
mode = collar_pair["B"]


def cloth_plot(p):
    return [267 + 103 * (p[0] - 5.25), 325 + 99 * (p[2] + .875)]


items.append(trace(list(map(cloth_plot, mode["purchases"])), BLUE, 1.75, "", True))
items.append(trace(list(map(cloth_plot, mode["transported"])), GREEN, 1.75, "", True))
items.extend([point(cloth_plot(mode["cup"]), BLUE), point(cloth_plot(mode["collar"]), GREEN),
              text(485, 239, "Prepared Cup source", 21, BLUE), text(485, 273, "Prepared Collar return", 21, GREEN),
              text(485, 314, "Inverse residual 0", 19),
              text(485, 351, "Loaded connection open", 19, AMBER), rule(430),
              text(32, 471, "I11 HEAD UP · I16 TAIL UP FOR DOWN · both EYE offices", 20),
              text(32, 507, "Preceding loop → held U13 .50 → succeeding opening beyond .52", 19, GREEN),
              text(32, 544, "11  I PRETEND the succeeding Cloth receives through the earlier loop.", 18),
              text(32, 578, "12  I withhold or Return. RE-STEP requires its own qualification.", 19),
              text(32, 616, ".20 prepared · .20 filed · zero carried   |   both Marks retain office", 19, AMBER)])
sheet("cloth.svg", "Sail Cloth receives the loop", "Prepared Valve–Collar scope and successive receiving at U13", items, 695)
