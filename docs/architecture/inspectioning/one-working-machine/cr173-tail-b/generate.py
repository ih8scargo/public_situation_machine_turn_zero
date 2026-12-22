"""Derive the signed Tail B comparison courses and render the Round ONE Platings."""
import html
import json
import math
from pathlib import Path
import subprocess

OUT = Path(__file__).resolve().parent
NATIVE = "f7d7c5c5f5f10435bc5cc5517b46c80d0cd1f261"
PRIOR = "ea936d2e4a1cf64d4d0d261506b7db72f412687c"


def source(commit, path):
    return json.loads(subprocess.check_output(["git", "show", f"{commit}:{path}"]))


def add(a, b):
    return [x + y for x, y in zip(a, b)]


def sub(a, b):
    return [x - y for x, y in zip(a, b)]


def scale(v, s):
    return [x * s for x in v]


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def bpoint(p):
    x, y, z = p
    return [x + 3, z + 5.02, .4 - y]


def apoint(p):
    x, y, z = p
    return [x - 3, .4 - z, y - 5.02]


def point_xz(p):
    return [p[0], 0, p[2]]


previous = source(PRIOR, "docs/architecture/inspectioning/one-working-machine/cr171-tail-b/evidence.json")
survey = source(NATIVE, "priv/grounding/eighteenth/responsive-registration.json")
prior = source(PRIOR, "docs/architecture/inspectioning/one-working-machine/cr172-tail-b/evidence.json")
g, eye, w, five = previous["plan"]["G"], prior["touch"]["E"], previous["plan"]["W"], previous["plan"]["FIVE"]
ring = previous["plan"]["ringGround"]
table_y = survey["table"]["point"][1]
courses = []
for door in survey["doors"]:
    q = [sum(ordinates) / 4 for ordinates in zip(*door["points"])]
    d = door["bearing"]
    pin = add(g, scale(d, 1.5))
    near = min(range(len(ring)), key=lambda i: math.dist(pin, ring[i]))
    toward_left = sub(point_xz(q), point_xz(five))
    signed_transverse = dot(toward_left, [d[2], 0, -d[0]])
    run = dot(sub(q, pin), d)
    signed_down = sub(pin, q)
    foot_of_table = [q[0], table_y, q[2]]
    signed_up = sub(foot_of_table, q)
    regular = ring[near]
    sharp = [q, pin]
    reversed_b = [bpoint(p) for p in reversed(sharp)]
    inverse = [apoint(p) for p in reversed(reversed_b)]
    assert max(math.dist(x, y) for x, y in zip(sharp, inverse)) < 1e-12
    assert abs(math.dist(g, pin) - 1.5) < 1e-12
    assert abs(run - 3.1) < 1e-12
    courses.append({
        "door": door["id"], "bearing": d, "planBearingDegrees": math.degrees(math.atan2(d[0], d[2])),
        "signedGroundward": signed_down, "signedGroundwardB": sub(bpoint(pin), bpoint(q)),
        "signedDownDegreesFromHorizontal": math.degrees(math.atan2(signed_down[1], run)),
        "run": run, "finiteDoorCenter": q, "pin": pin, "ordered": sharp, "returnB": reversed_b,
        "inverseResidual": max(math.dist(x, y) for x, y in zip(sharp, inverse)),
        "tableComparison": foot_of_table, "signedUprightFromDoor": signed_up,
        "tableToDoorHeadGap": table_y - door["height"], "tableToDoorHeadGapApex": [q[0], door["height"], q[2]],
        "compatibleWithCommonFiveAndSamePlanBearing": abs(signed_transverse) < 1e-12,
        "signedTransverseFiveResidual": signed_transverse,
        "surveyProjectionResidual": math.dist(point_xz(q), add(g, scale(d, 4.6))),
        "nearestRegularIndex": near, "nearestRegularPoint": regular,
        "nearestRegularResidual": math.dist(pin, regular),
        "sourceWidthHeight": [door["width"], door["height"]], "mountedReceiver": None,
    })

regard = []
for i in range(8):
    theta = i * math.pi / 4
    sample = add(w, [.5 * math.cos(theta), .5 * math.sin(theta), 0])
    assert abs(math.dist(w, sample) - .5) < 1e-12
    regard.append({"index": i, "angle": i * 45, "sample": sample,
                   "a": sub(sample, w), "b": sub(bpoint(sample), bpoint(w)),
                   "returnA": apoint(bpoint(sample)), "inPriorReliableFace": -1.6 <= sample[1] <= 2.4})

intervals = [0, .5, 2, 2.5]
names = ["LARGE", "MEDIUM", "LITTLE"]
a = [{"office": name, "from": low, "toward": high, "interval": high - low}
     for name, low, high in zip(names, intervals, intervals[1:])]
b = [{"office": row["office"], "from": row["toward"], "toward": row["from"],
      "interval": -row["interval"]} for row in reversed(a)]
assert sum(r["interval"] for r in a + b) == 0
assert all(not row["compatibleWithCommonFiveAndSamePlanBearing"] for row in courses)
assert len(courses) == 8
measurements = {
    "native": NATIVE, "prior": PRIOR,
    "regarding": {"G": g, "Eye": eye, "W": w, "ProjectedW": point_xz(w),
                  "referenceA": sub(w, eye), "referenceB": sub(bpoint(w), bpoint(eye)), "samples": regard},
    "purchasing": {"commonFive": five, "tableHeight": table_y, "courses": courses},
    "inverse": {"calibrationSource": "GroundwardUpstanding.calibration/0", "a": a, "b": b,
                "physicalDetents": None, "pairedTone": None, "tailReferenceReceipt": None},
}
evidence_path = OUT / "evidence.json"
evidence = json.loads(evidence_path.read_text()) if evidence_path.exists() else {}
evidence["geometry"] = measurements
evidence_path.write_text(json.dumps(evidence, indent=2) + "\n")

BG, WHITE, GREEN, AMBER, BLUE = "#122025", "#e4edef", "#a4edb1", "#ffcd7d", "#96d8fb"


def txt(x, y, label, size=19, color=WHITE):
    return f'<text x="{x}" y="{y}" fill="{color}" font-size="{size}">{html.escape(label)}</text>'


def line(x1, y1, x2, y2, color=WHITE, dash=""):
    return f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="{color}" stroke-width="2" {dash}/>'


def dot_svg(x, y, color):
    return f'<circle cx="{x}" cy="{y}" r="5" fill="{color}"/>'


def render(file, name, caption, elements):
    page = [
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 860 550" role="img" aria-labelledby="title desc">',
        f'<title id="title">{html.escape(name)}</title><desc id="desc">{html.escape(caption)}</desc>',
        f'<rect width="860" height="550" fill="{BG}"/>',
        '<g font-family="system-ui, sans-serif">',
        txt(32, 52, name, 32), txt(33, 86, caption, 18, BLUE), line(33, 106, 827, 106, "#50676f"),
        *elements,
        line(33, 495, 827, 495, "#50676f"),
        txt(33, 525, "EARLINE FROM HERE, FROM HERE · TAIL B · CR-173 · ROUND ONE", 16, GREEN),
        "</g></svg>",
    ]
    (OUT / file).write_text("\n".join(page) + "\n")


def regard_plot():
    elements = [txt(53, 157, "Appointed W in the Monitor plane", 22), txt(53, 462, "Detached .50 comparison radius", 16)]
    cx, cy = 220, 320
    elements.extend([line(70, cy, 370, cy, AMBER), dot_svg(cx, cy, WHITE), txt(cx+12, cy-9, "W")])
    for r in regard:
        x, y, _ = r["a"]
        px, py = cx+190*x, cy-190*y
        color = GREEN if r["inPriorReliableFace"] else AMBER
        elements.extend([line(cx, cy, px, py, "#50676f"), dot_svg(px, py, color),
                         txt(px+7, py-7, str(r["angle"])+"°", 15, color)])
    for y, text in [(165, "E→W A (0, +.77, +2)"), (205, "E→W B (0, +2, −.77)"),
                    (245, "21.0567° bodily centerward reference"),
                    (300, "Ground TWO · Eye remains fixed"),
                    (347, "First Touch retains its particular UV"),
                    (392, "Civic face, literal NEAR and Glass"),
                    (422, "have their own source and ownership.")]:
        elements.append(txt(425, y, text))
    return elements


def purchase_plot():
    def chart(p):
        return 230 + 27*(p[0]-g[0]), 315 - 27*(p[2]-g[2])
    elements = [txt(47, 149, "Plan through fixed Groundward G", 21)]
    for i, r in enumerate(courses):
        x, y = chart(r["finiteDoorCenter"])
        px, py = chart(r["pin"])
        elements.extend([line(*chart(g), x, y, "#5f7278"), dot_svg(px, py, BLUE),
                         dot_svg(x, y, GREEN), txt(x+8, y+4, f"{i+1:02}", 16)])
    fx, fy = chart(five)
    elements.extend([dot_svg(fx, fy, AMBER), txt(fx+9, fy+6, "FIVE", 17, AMBER)])
    for y, text in [(158, "Eight survey axes · Ring radius 1.50"), (202, "Door midpoint → pin: run 3.10"),
                    (242, "Signed DOWN: −18.296218°"), (298, "Door head to Table: +.97"),
                    (343, "All eight miss exact common FIVE"),
                    (374, "collinearity on their survey axes."),
                    (428, "First missing support: source-bound"),
                    (458, "FIVE → particular finite mounting.")]:
        elements.append(txt(465, y, text))
    return elements


def inverse_plot():
    elements = []
    for i, (rows, heading) in enumerate(((a, "A · Furnishing"), (b, "B · Approaching"))):
        y = 173 + 109*i
        elements.append(txt(52, y, heading, 23, BLUE))
        for j, r in enumerate(rows):
            x = 52 + j*265
            elements.append(txt(x, y+41, f"{r['office']}  {r['from']:g} → {r['toward']:g}", 19))
    elements.extend([txt(52, 360, "A furnishes AWAY and re-zippers TOWARD HERE. B may elect LITTLE."),
                     line(52, 385, 807, 385, "#50676f"),
                     txt(52, 413, "OAG · Synthetic control", 20, BLUE),
                     txt(52, 444, "Bar +3  r .952879443   ·   COB Gauge  r .960422047"),
                     txt(52, 470, "Two compared readings. Same-occurrence carry and Tone held.", 17, AMBER)])
    return elements


def custody_plot():
    elements = []
    for x, heading, rows in [
        (53, "A · Furnishing", ["A’s own ROOMING and Table", "Own File and furnished Traversaling", "Source and prior Tail standing held"]),
        (452, "B · Approaching", ["B’s own ROOMING and File", "Hailing at FIVE → prospective Regard", "Withhold or elect supported RE-STEP"]),
    ]:
        elements.append(txt(x, 162, heading, 24, BLUE))
        elements.extend(txt(x, 210+41*i, text, 18) for i, text in enumerate(rows))
    elements.extend([line(53, 338, 806, 338, "#50676f"),
                     txt(53, 385, "Existing owner checks distinguish authorization from same-looking geometry."),
                     txt(53, 429, "A Tail and B Tail retain separate identities and source histories.", 19, AMBER),
                     txt(53, 462, "Each discrete TURN requires its own receipt.", 17, GREEN)])
    return elements


render("regarding.svg", "Monitor-centered Regard", "Fixed bodily reference and eight detached controls", regard_plot())
render("purchasing.svg", "Eight Groundward purchases", "Plan-derived pins, signed DOWN receiver and separate Table comparison", purchase_plot())
render("inverse.svg", "Inverse Detents", "Ordered signed calibration · presented offices · independent owners", inverse_plot())
render("custody.svg", "TWO Tails ALONGSIDE WITH", "Owner-local File, Hailing, Return and separately elected RE-STEP", custody_plot())
