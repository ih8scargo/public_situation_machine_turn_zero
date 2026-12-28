"""Build the Station 28 source-addressed print edition without network access."""
import html
import json
import re
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[4]
DATA = json.loads((HERE / "atlas.json").read_text())
REPO = "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/"
BASE = DATA["executable"]
WEB = "lib/public_situation_machine_turn_zero_web/live/"
ARCH = "lib/public_situation_machine_turn_zero/architecture/"
LIVE = WEB + "at_rest_live.ex"
ORDINARY = WEB + "at_rest_live_ordinary.html.heex"
ENC = WEB + "at_rest_live_encompassing.html.heex"
JS = "assets/js/"
PRINT = REPO + "8546a78f65be33b3d2b2b75afe1bba437a362430/docs/correspondencing/cr292-general-geometry-machine-atlas-letter-i-all-eight-2026-12-27.md"
OLD = REPO + "a83f5f532ed71c135f54c2e1106e48e81ce440b9/docs/architecture/inspectioning/machine-atlas/cr290/README.md"


def e(value):
    return html.escape(str(value))


def source(path, label=None, line=None):
    suffix = f"#L{line}" if line else ""
    return f'<a href="{REPO}{BASE}/{path}{suffix}">{e(label or path)}</a>'


def table(headers, rows):
    head = "".join(f"<th scope='col'>{e(cell)}</th>" for cell in headers)
    body = "".join("<tr>" + "".join(f"<td>{cell}</td>" for cell in row) + "</tr>" for row in rows)
    return f"<table><thead><tr>{head}</tr></thead><tbody>{body}</tbody></table>"


def num(value):
    return format(value, ".12g")


def signed(point):
    return "(" + ", ".join(num(x) for x in point) + ")"


PLATES = [
    ("Whole Machine", "A", "Common entrance. A and B are signed Regards, with independent seated origins and qualified switches.", "encompassing_cards.ex"),
    ("ZERO and Sitting-In Room", "A", "Native ZERO Card origin and filed interval. Quiet Alcove, floor ONE DOWN UNDER, and governing CUBICAL appointment remain separately scoped.", "traversaling_purchase.ex"),
    ("Seated Human and COB", "A", "Groundward to fixed Seat. Signed Stanchion baseline is a comparison. Table support needs a separate occurrence.", "at_rest_stanchion.ex"),
    ("Horse Stanchion, Eye and Eye Bar", "A", "Reference line and signed Detent read independently of the Eye and Eye Bar. Finite receiver and mounting are held.", "at_rest_stanchion.ex"),
    ("Slate, Glass and Monitor", "A", "Finite Glass is distinct from the .04 CUBICAL opening. Eye-to-Glass and Glass-to-Table ONE require separate calibration.", "at_rest_receiving_course.ex"),
    ("Pointing Bar and held Square", "A", "Four registered Square frames furnish read-only directed corner comparisons. The first purchase and the proposed Bar need distinct identity.", "card_relationings.ex"),
    ("Wrist, Valve and Collar", "A", "Signed Valve–Collar gap and finite segment distance are distinct from a mounted receiver.", "at_rest_stanchion.ex"),
    ("SIX, Detents and RE-STEPPING", "A", "RE-STEPPING is one-way. Reciprocal Regarding does not step the Machine or spend the .01 reserve.", "at_rest_restep.ex"),
    ("Letter I at the Table", "A/B", "Four native I cage leaves are selectable. The PRINT gives no single Leaf address or same-occurrence material recipient.", "at_rest_stanchion.ex"),
    ("Voice, Letter Cage and Coil", "A/B", "Same authored Leaf read in both charts with separately resolved endpoints and inverse. No material receiver is attached.", "inscription_resolution.ex"),
    ("Road Material and RE-Scrolling", "A/B", "A separate Road producer and earlier evidence exist. A through-Letter-I retiming and retained string are unassessed.", "road_relationings.ex"),
    ("Circular Table and UPSTAGING", "A", "The native charted Table center and radius give a comparison. A bore, platform and current receiver each need their own source.", "at_rest_five_stations.ex"),
    ("Gallery, ROOMINGS and Doors", "A/B", "Prior ordinary Gallery EX-TENT kept the first receipt. See the sixteen registered directed Square identities below.", "rooming_fashion.ex"),
    ("Ten Motor Cards", "A/B", "Eleven boundaries define the single six-extent rail. The COB’s independent SIX remains a separate unbound operand.", "card_motor.ex"),
    ("NINTH and TENTH", "A/B", "The native downward Regarding is registered. TENTH is an output locality, with no additional Card.", "ninth_perch.ex"),
    ("APPROACH and TURN boundaries", "A/B", "The ordinary I readback used TURN ZERO. TURN ONE and TURN TWO need independent qualified traces.", "at_rest_restep.ex"),
    ("Ordinary Human screens", "A/B", "NINTH Measuring Diorama, Horse Stanchion and Letter Cage are ordinary affordances. No prescribed screen count.", None),
    ("Executive event ledger", "A/B", "Exact handler and client addresses are indexed below. Runtime disposition is recorded for the witnessed slice only.", None),
]

stanchion = DATA["letter_i"][0]["charts"]["A"]
numeric = stanchion["numerical"]
facts = {
    "B": "Card ZERO interval: " + signed(DATA["cards"][0]["charts"]["A"]["reading"]["interval"]),
    "C": "Groundward → Seat: " + " → ".join(map(signed, stanchion["line"])),
    "D": "Origin: " + signed(stanchion["frame"]["origin"]),
    "E": "ONE = 1.10(1−1/√2); incidence .009625; difference .000375",
    "G": "Signed plane gap " + num(numeric["signed_gap"]) + "; finite gap " + num(numeric["finite_gap"]),
    "H": "Whole .01 FOR Particularizing; same occurrence remains null",
    "I": "25 leaves; four I's; cage recipient and Table receiver are null",
    "J": "Cage return is TOWARD → FROM in each chart",
    "L": "Native radius " + num(stanchion["table"]["radius"]) + " world extents",
    "M": "4 × 4 = 16 directed identities; diagonal identities included",
    "N": "10 × .60 = 6 native rail extents; 20 signed Card faces",
    "O": "A downward vector " + signed(DATA["cards"][9]["charts"]["A"]["reading"]["ninth"]["direction"]),
    "P": "Witnessed TURN ZERO with Exact Return",
}


def diagram(letter):
    """Source-coordinate miniatures. Captions below identify the projection."""
    if letter == "N":
        bars = "".join(
            f'<path d="M{42 + i * 56} 92v20"/><text x="{42 + i * 56}" y="134">{i * 0.6:.1f}</text>'
            for i in range(11)
        )
        return f'<g stroke="#316863"><path d="M42 102H602"/>{bars}</g>'
    if letter in {"I", "J"}:
        leaves = []
        for index, leaf in enumerate(DATA["letter_i"]):
            for chart, offset in (("A", 0), ("B", 8)):
                cage = leaf["charts"][chart]["cage"]
                start, end = [point["address"] for point in cage["endpoints"]]
                y = 63 + index * 23 + offset
                color = "#28685d" if chart == "A" else "#765e25"
                leaves.append(f'<path stroke="{color}" stroke-width="4" d="M{215 + 360 * start} {y}H{215 + 360 * end}"/>')
            leaves.append(f'<text x="30" y="{69 + index * 23}">{e(cage["office"]["word"])} · {cage["office"]["index"]}</text>')
        return "".join(leaves)
    if letter == "F":
        paths = []
        panels = [("A", 35), ("B", 345)]
        for chart, x0 in panels:
            paths.append(f'<text x="{x0}" y="72">Chart {chart} · X/Z plan · 19 px per extent</text>')
            for square in DATA["squares"][chart]:
                corners = square["corners"] + square["corners"][:1]
                points = " ".join(f"{x0 + 19 * x:.3f},{118 + 19 * z:.3f}" for x, _, z in corners)
                paths.append(f'<polyline points="{points}" fill="none" stroke="#28685d"/>')
        return "".join(paths)
    if letter in {"C", "D"}:
        paths = []
        for chart, x0 in (("A", 45), ("B", 330)):
            points = DATA["letter_i"][0]["charts"][chart]["line"]
            for axis, offset, label in ((2, 0, "X/Z plan"), (1, 120, "X/Y elevation")):
                coordinates = [(x0 + offset + 12 * p[0], 115 - 12 * p[axis]) for p in points]
                line = " ".join(f"{x:.3f},{y:.3f}" for x, y in coordinates)
                paths.append(f'<text x="{x0 + offset}" y="70">{chart} {label}</text><polyline points="{line}" fill="none" stroke="#28685d"/>')
                for x, y in coordinates:
                    paths.append(f'<circle cx="{x:.3f}" cy="{y:.3f}" r="2.8" fill="#28685d"/>')
        return "".join(paths)
    if letter == "L":
        radius = stanchion["table"]["radius"] * 28
        return f'<text x="35" y="85">Table-local plan · 28 px per world extent</text><circle cx="485" cy="108" r="{radius}" stroke="#28685d" fill="none"/><circle cx="485" cy="108" r="2" fill="#28685d"/>'
    return '<text x="30" y="112">Source and scope index · geometry sheet awaiting comparison</text>'


def plate(letter, title, chart):
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 650 177" role="img" aria-label="{e(title)}">'
        '<style>text{font:13px system-ui;fill:#172d2a;stroke:none}.plate-title{font-weight:700;font-size:18px}</style>'
        '<rect x=".5" y=".5" width="649" height="176" rx="5" fill="#fcfbf4" stroke="#719084"/>'
        f'<text class="plate-title" x="28" y="31">{letter} · {e(title)}</text>'
        f'<text x="28" y="52">Station 28 · {e(chart)} · signed source comparison</text>'
        f'{diagram(letter)}<text x="28" y="158">{e(facts.get(letter, "See text and exact source links."))}</text></svg>'
    )


events = {}
handler = re.compile(r'(?m)^  def handle_event\(\s*"([^"]+)"')
content = (ROOT / LIVE).read_text()
for match in handler.finditer(content):
    events.setdefault(match.group(1), []).append(content.count("\n", 0, match.start()) + 1)

client_files = [ORDINARY, ENC, JS + "at-rest-aperture.js", JS + "appliance-shell.js",
                JS + "at-rest-rooming-fashion.js", JS + "appliance-encompassing-cards.js",
                JS + "at-rest-pointer.js"]
client_files = [(path, (ROOT / path).read_text().splitlines()) for path in client_files if (ROOT / path).exists()]
executive = {
    "at-rest-encompassing-read": ("Signed elected Card, owner, TURN, geometry and receiver revision. CardMotor and CardRelationings supply comparison; Stanchion resolves Leaf.", "Both input orders witnessed. Stale and foreign refused. SHAKING OFF returns the enclosing view."),
    "at-rest-rooming-fashion": ("Current signed NINTH and Holding. Recognized owner needed for an EX-TENT election; delegate and change-office actions have their own branches.", "Inherited Gallery witness only. RoomingFashion and Grounding supply retained origins and preview. Original E read separately."),
    "ninth-pivot-reference": ("Action branches independently guard FIVE, Gallery Flooring and returning pivots.", "Inherited prospective comparison. Mounted recipient still held."),
    "at-rest-situation-pathway": ("Pathway request and cancel-preview have separate handler clauses.", "No same-occurrence Letter I replay in this loop."),
    "at-rest-docenting-sounding": ("Exact signed request through the SOUNDING route.", "Inherited refusal. No Letter I release."),
}

event_rows = []
for event, clauses in events.items():
    links = []
    for path, lines in client_files:
        links += [source(path, Path(path).name, index) for index, line in enumerate(lines, 1)
                  if f'"{event}"' in line]
    conditions, effect = executive.get(event, ("Branch inspection pending.", "Unassessed by this replay."))
    event_rows.append((f"<code>{e(event)}</code>", " · ".join(source(LIVE, line, line) for line in clauses),
                       " · ".join(links) or "No literal in selected client files.", e(conditions), e(effect)))

nav = " ".join(f'<a href="#plate-{name}">{name}</a>' for name in "ABCDEFGHIJKLMNOPQR")
plates_html = []
stack = []
for letter, (title, chart, note, path) in zip("ABCDEFGHIJKLMNOPQR", PLATES):
    svg = plate(letter, title, chart)
    stack.append(svg.replace("<svg ", f'<svg x="0" y="{177 * len(stack)}" ', 1))
    links = source(ARCH + path, "Exact producer") if path else source(ENC, "Ordinary template")
    plates_html.append(
        f'<article id="plate-{letter}"><h3>{letter} · {e(title)}</h3>{svg}<p>{e(note)}</p>'
        f'<p>{links} · <a href="#{"events" if letter == "R" else "ledger"}">Occurrence index</a> · <a href="#top">Entrance</a></p></article>'
    )
height = 177 * len(stack)
(HERE / "plates.svg").write_text(
    f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 650 {height}" role="img">'
    '<title>CR-292 Station 28 plates and source index A–R</title>' + "".join(stack) + "</svg>\n"
)

card_html = []
cells_by_card = {}
for cell in DATA["candidate_cells"]:
    cells_by_card.setdefault(cell["card"], []).append(cell)
for card in DATA["cards"]:
    faces = []
    for chart, face in card["charts"].items():
        filing, reading = face["filing"], face["reading"]
        start, end = reading["path"]
        faces.append((chart, e(filing["title"]), e(filing["office"]),
                      e(f'{signed(start)} → {signed(end)}'),
                      e(signed(reading["interval"])), e(filing["id"])))
    cells = table(("Chart", "Directed frame comparison", "Material occurrence"), [
        (cell["chart"], f'<a id="{e(cell["id"])}" href="#{e(cell["relation"])}">{e(cell["relation"])}</a>', "null")
        for cell in cells_by_card[card["id"]]
    ])
    card_html.append(f'<article class="card" id="{card["id"]}"><h3>{e(card["label"])}</h3>'
                     + table(("Chart", "Filed face", "Office", "Signed endpoints", "Rail interval", "Native ID"), faces)
                     + '<p>Choose an elected signed Card. The reciprocal view reads the other face and preserves acquired Standing. '
                       'Card endpoints and ordered Square comparisons are available in the same reply. '
                       'The independent COB course remains null. It requires its own signed endpoints and common receiver.</p>'
                     + f'<details class="cells"><summary>32 directed comparison cells</summary>{cells}</details></article>')

relation_html = []
for relation in DATA["relations"]:
    a = relation["charts"]["A"]
    relation_html.append((
        f'<a href="#{e(relation["id"])}" id="{e(relation["id"])}">{e(a["from"])} → {e(a["toward"])}</a>',
        f'{e(a["inverse"]["from"])} → {e(a["inverse"]["toward"])}',
        *(e(max(corner["inverse_residual"] for corner in relation["charts"][chart]["corners"])) for chart in ("A", "B")),
        "null · signed frame read only",
    ))

letter_rows = []
for leaf in DATA["letter_i"]:
    for chart, reading in leaf["charts"].items():
        cage = reading["cage"]
        start, end = cage["endpoints"]
        letter_rows.append((chart, e(cage["office"]["word"]), e(leaf["id"]),
                            e(f'{num(start["address"])} → {num(end["address"])}'),
                            e(" → ".join(map(signed, cage["return"]))),
                            "null · requires a same-occurrence recipient"))

u13 = json.loads((HERE / "u13-replay.json").read_text())
center_trial = u13["A"]["center"]["comparison"]
u13_plate = [
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 720 365" role="img" aria-labelledby="title">',
    '<title id="title">U13 signed comparison and 26/25 scalar trial</title>',
    '<style>text{font:13px system-ui;fill:#172d2a}.title{font-size:19px;font-weight:700}</style>',
    '<rect width="720" height="365" rx="5" fill="#fcfbf4"/>',
    '<text class="title" x="28" y="30">U13 CENTER · 26 Bar / 25 Letters</text>',
    '<text x="28" y="51">Common origin 0; increasing Bar coordinate to the right · 24 px per trial unit</text>',
    '<path d="M48 80H672" stroke="#172d2a"/>',
    '<path d="M60 90H660" stroke="#28685d" stroke-width="4"/>',
    '<path d="M348 90H372" stroke="#ac721a" stroke-width="7"/><path d="M360 64V107" stroke="#172d2a"/>',
    '<text x="40" y="125">0 / .5</text><text x="282" y="125">U13 12.5 → 13.5 · center 13</text>',
    '<text x="626" y="125">25.5 / 26</text>',
    '<text x="28" y="147">Letter interval at each end leaves HALF · equal-unit trial b = s + .5; inverse s = b − .5</text>'
]
for chart, panel_x, ordinate in [("A", 28, 1), ("B", 373, 2)]:
    readings = u13[chart]
    c = readings["center"]
    camera = readings["camera_comparison"]
    coordinates = [camera["fixed_camera"], camera["structural_table"], camera["finished_table"]]
    coordinates += [coord for tine in c["tines"] for coord in tine["endpoints"]]
    minimum_x = min(point[0] for point in coordinates) - 0.3
    origin_y = max(point[ordinate] for point in coordinates) + 0.1

    def svg_point(coords):
        return f"{panel_x + 18 * (coords[0] - minimum_x):.4f},{206 + 18 * (origin_y - coords[ordinate]):.4f}"

    def stroke(points, colour, dash=False):
        pattern = ' stroke-dasharray="4 3"' if dash else ""
        return f'<polyline points="{" ".join(map(svg_point, points))}" fill="none" stroke="{colour}"{pattern}/>'

    axis = "Y" if chart == "A" else "Z"
    u13_plate.append(f'<text x="{panel_x}" y="181">Chart {chart} · X/{axis} section · 18 px per world extent</text>')
    for tine in c["tines"]:
        u13_plate.append(stroke(tine["endpoints"], "#28685d"))
        u13_plate.append(stroke([camera["fixed_camera"], tine["endpoints"][-1]], "#ad741f", True))
    u13_plate.append(stroke([camera["fixed_camera"], camera["structural_table"]], "#172d2a"))
    for key, color in [("fixed_camera", "#172d2a"), ("finished_table", "#28685d")]:
        x, y = svg_point(camera[key]).split(",")
        u13_plate.append(f'<circle cx="{x}" cy="{y}" r="3" fill="{color}"/>')
u13_plate.append('<text x="28" y="339">Green · prepared tines. Black · fixed Camera to structural Table. Dashed · aimed comparison.</text>')
u13_plate.append('<text x="28" y="357">Signed source positions. Coincidence, obstructions and receiver support remain unqualified.</text></svg>')
(HERE / "u13-course.svg").write_text("".join(u13_plate) + "\n")

u13_visual = table(("Chart", "Civic Cage center", "Workshop center", "Camera", "Structural Table", "Finished Table"), [
    (chart, e(signed(row["center"]["cage_center"])), e(signed(row["center"]["center"])),
     *(e(signed(row["camera_comparison"][key])) for key in ("fixed_camera", "structural_table", "finished_table")))
    for chart, row in u13.items()
])
u13_winding = table(("Station", "Phase", "Winding", "Sample", "Elevation A", "Elevation B"), [
    (a["station"]["index"], f'{a["station"]["degrees"] % 360}°', a["station"]["winding"], a["station"]["sample"],
     e(num(a["signed_elevation"])), e(num(b["signed_elevation"])))
    for a, b in zip(u13["A"]["prepared_dial"], u13["B"]["prepared_dial"])
])
u13_framing = table(("Station", "A signed Y", "B signed Z", "Gauge", "Normalized U trial"), [
    (a["station"], num(a["ordinate"]), num(b["ordinate"]), a["gauge_address"], num(a["letter_trial"]))
    for a, b in zip(u13["A"]["center"]["framing"]["rows"], u13["B"]["center"]["framing"]["rows"])
])

eight = json.loads((HERE / "roomings.json").read_text())
rooms = eight["rooms"]
door_table = table(("ROOMING", "H bearing", "M bearing", "Door distance", "Opening Pocketing"), [
    (r["door"], f'{r["survey"]["from_h"]:.6f}°', f'{r["survey"]["from_m"]:.6f}°',
     f'{r["survey"]["door_distance"]:.2f}', e(r["opening"]["receiver"] if r["opening"] else "Unset · no native receiver"))
    for r in rooms
])

def room_plan(point):
    return f"{350 + 30 * (point[0] - 3):.4f},{210 - 30 * (point[2] + 3):.4f}"

room_svg = [
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 700 470" role="img" aria-labelledby="room-title">',
    '<title id="room-title">Eight surveyed ROOMINGS and the native opening</title>',
    '<style>text{font:14px system-ui;fill:#172d2a}.rt{font-size:21px;font-weight:700}</style>',
    '<rect width="700" height="470" fill="#fcfbf4"/>',
    '<text class="rt" x="28" y="34">Eight surveyed ROOMINGS · Gallery plan</text>',
    '<text x="28" y="57">Native A plan · +X right, +Z up · 30 pixels per EX-TENT</text>',
]
for r in rooms:
    read = r["survey"]
    fore, threshold, door = map(room_plan, [read["first"], read["threshold"], read["center"]])
    bx, by = room_plan(r["boundary"]).split(",")
    dx, dy = door.split(",")
    room_svg.append(f'<path d="M350 210L{door}" stroke="#77908a"/>')
    room_svg.append(f'<path d="M395 195L{bx},{by}" stroke="#9d7940" stroke-dasharray="4 3"/>')
    for point, color in ((fore, "#1b604e"), (threshold, "#89a7a0"), (door, "#534a2f")):
        x, y = point.split(",")
        room_svg.append(f'<circle cx="{x}" cy="{y}" r="3.5" fill="{color}"/>')
    room_svg.append(f'<text x="{float(dx)+8}" y="{float(dy)+4}">{r["door"][-2:]}</text>')
    if r["opening"]:
        for stock in r["stock"]:
            a, b, _, _ = stock["footprint"]
            room_svg.append(f'<path d="M{room_plan(a)}L{room_plan(b)}" stroke="#22765d" stroke-width="4"/>')
room_svg += [
    '<text x="332" y="231">H</text><text x="400" y="187">M</text>',
    '<text x="28" y="402">Dark, pale and brown points · first approach 1.50, threshold 3.00, Door 4.60.</text>',
    '<text x="28" y="426">Solid · surveyed ray from H. Dashed · from M to the same EIGHT boundary mark.</text>',
    '<text x="28" y="450">Heavy green · filed ROOMING/01 prepared receiver planes. Physical support is unset.</text></svg>'
]
(HERE / "roomings.svg").write_text("".join(room_svg) + "\n")

standing = json.loads((HERE / "standing-geometry.json").read_text())
body_a = standing["charts"]["A"]["body"]["points"]
body_b = standing["charts"]["B"]["body"]["points"]
associations = {
    "groundward": "GROUND, TENTH",
    "seat": "TENTH",
    "sacral": "TENTH",
    "fixed-eye-bar-tip": "EYE-BAR",
    "table-camera": "TABLE reference"
}
body_table = table(("Source role", "Native A", "Signed B", "B → A residual", "Station 25 comparison"), [
    (e(a["id"]), e(signed(a["native"])), e(signed(b["signed"])), e(num(b["inverse_residual"])),
     e(associations.get(a["id"], "No row-specific correspondence assessed")))
    for a, b in zip(body_a, body_b)
])
plate_body = [
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 740 408" role="img" aria-labelledby="standing-title">',
    '<title id="standing-title">Standing Body, Glass and Table in signed charts</title>',
    '<style>text{font:13px system-ui;fill:#172d2a}.st{font-size:20px;font-weight:700}</style>',
    '<rect width="740" height="408" rx="5" fill="#fcfbf4"/>',
    '<text class="st" x="28" y="35">Standing Body · TWO–FIVE–TEN</text>',
    '<text x="28" y="61">Signed projected section · 35 px per native world extent · see raw positions in the ledger</text>'
]
for chart, x0, axes, offsets in [("A", 35, (2, 1), (3.6, 0)), ("B", 405, (1, 2), (-1.4, 6))]:
    read = standing["charts"][chart]

    def project(p):
        x = x0 + 35 * (p[axes[0]] + offsets[0])
        y = 325 - 35 * (p[axes[1]] + offsets[1])
        return f'{x:.3f},{y:.3f}'

    def line(points, color, weight=2, dash=""):
        return f'<polyline points="{" ".join(map(project, points))}" fill="none" stroke="{color}" stroke-width="{weight}" stroke-dasharray="{dash}"/>'

    plate_body.append(f'<text x="{x0}" y="90">Chart {chart} · {("Z/Y" if chart == "A" else "Y′/Z′")} projection</text>')
    for stock in read["native_stock"].values():
        for face in stock["faces"]:
            corners = face["corners"]
            plate_body.append(line(corners + corners[:1], "#788681"))
    plate_body.append(line(read["two"]["forward"], "#236555"))
    plate_body.append(line(read["five"]["cross_to_finished"], "#ad741f", dash="6 3"))
    plate_body.append(line([read["five"]["camera"], read["five"]["structural"]], "#654b83"))
    for place in read["body"]["points"]:
        x,y = project(place["signed"]).split(",")
        plate_body.append(f'<circle cx="{x}" cy="{y}" r="3" fill="#314a43"/>')
plate_body.extend([
    '<text x="28" y="361">Green · ordered Eye→Glass→Cross comparison. Dashed · separate Cross-to-Table comparison.</text>',
    '<text x="28" y="385">Purple · fixed Camera. Grey · native Seat-back and Glass. The fitted TENTH corners are unset.</text></svg>'
])
(HERE / "standing-geometry.svg").write_text("".join(plate_body) + "\n")

ground_a = standing["charts"]["A"]["groundward_reciprocal"]
ground_b = standing["charts"]["B"]["groundward_reciprocal"]
reciprocal = standing["reciprocal_roomings"]
adjustments = reciprocal["adjustments"]
room_a = reciprocal["charts"]["A"]
material = standing["material_comparison"]
ground_table = table(("Source comparison", "Read", "Required joint"), [
    ("Candidate SIX + SIX", f'Joined edge centered at {signed(ground_a["groundward"]["common_center"])}. Eye projection {signed(ground_a["groundward"]["eye_projection"])}.',
     "Common I through the joined center needs its own actual fitted axis."),
    ("Native SIX and transverse trial", "H-centered width overhangs fixed SIX by 1.50. M-centered offsets from H are −1.50 and +4.50. Groundward FOUR diagonal is 4√2.",
     "The elected transverse face needs an ordered support intersection."),
    ("ROOMING/01 ↔ /05", f'M exchanges shell cuts with residual {num(adjustments["shell_residual"])}. Centers miss by {num(adjustments["door_center_residual"])}. Local H adjustment is {num(adjustments["local_adjustment"])}°.',
     "ROOMING/05 needs its own directed source and then its own successor."),
    ("Eye-height rays", f'Jamb misses {num(-room_a["reversed_five_from_h"]["jamb_margin"])} from H and {num(-room_a["reversed_five_from_turned_h"]["jamb_margin"])} from turned H.',
     f'The fixed Camera trial cuts outside at UV {signed(room_a["turned_five_camera_aim"]["uv"])}.'),
    ("Assembly Ribbon 24 → 27 → 30", f'Plan separation about H {num(material["plan_separation_about_h_from_positive_x"])}° from +X toward +Z; Seat yaw of 24 misses 30 by {num(material["mismatch_to_30"])}.',
     "Same-course section rotation requires a qualified receiver. Its axis is separate from Seat yaw, chart C, plan M, local H surveying and Camera aim.")
])
cap_table = table(("CAP pair", "Groundward → top A", "Groundward → top B", "Native ordinate"), [
    (e(a["id"] + " ↔ " + b["id"]), e(" → ".join(map(signed, a["forward"]))),
     e(" → ".join(map(signed, b["forward"]))), e(f'{a["extent"]:.3f}'))
    for a, b in zip(ground_a["cap"]["columns"], ground_b["cap"]["columns"])
])
landmark_table = table(("Archived ID", "Elevation", "A point", "A yaw R", "B point C", "B yaw C ∘ R"), [
    (e(key), e(num(a["groundward_elevation"])), e(signed(a["signed"])),
     e(signed(a["signed_yaw"])), e(signed(b["signed"])), e(signed(b["signed_yaw"])))
    for key, a in ground_a["historical_body"]["landmarks"].items()
    for b in [ground_b["historical_body"]["landmarks"][key]]
])
seat_a, seat_b = (standing["charts"][chart]["seat_contact"] for chart in ["A", "B"])
seat_table = table(("Archived side", "Ordered contact in A", "Ordered contact in B", "Finite neutral Pan area"), [
    (side, e(" → ".join(map(signed, patch["corners"]))),
     e(" → ".join(map(signed, seat_b["patches"][side]["corners"]))), e(num(patch["finite_contact_area"])))
    for side, patch in seat_a["patches"].items()
])
seat_door_table = table(("Elected ROOMING", "Reversed bearing", "Jamb margin", "Finite trial", "Owner-local opening"), [
    (row["door"], row["opposite"], e(num(row["charts"]["A"]["jamb_margin"])),
     "entry" if row["finite_entry"] else "miss", e(row["opening"] or "NIL"))
    for row in standing["door_height_trials"]
])
seat_max = seat_a["prepared"]["maximum"]

closing_a, closing_b = (standing["charts"][chart]["closing_register"] for chart in ["A", "B"])
seated_routes = table(("FROM", "TOWARD", "Parent turn", "Signed A local offset", "Own opening", "Inverse residual"), [
    (e(row["from"].replace("_", " ")), e(row["toward"]),
     e(num(row["charts"]["A"]["ordered"]["parent_degrees"])),
     e(signed(row["charts"]["A"]["ordered"]["local_offset"])),
     e(row["available"]["opening"]["receiver"] if row["available"]["opening"] else row["available"]["refusal"]),
     e(num(row["charts"]["A"]["ordered"]["inverse_residual"])))
    for row in standing["seated_rooming_routes"]
])
def flooring_plate(floor, chart):
    depth, up = (2, 1) if chart == "A" else (1, 2)
    eight = floor["computatorium"]

    def outline(points, axes, dx, dy):
        return " ".join(f"{dx + 15 * point[axes[0]]:.2f},{dy + 15 * point[axes[1]]:.2f}" for point in points)

    plan = [f'<polygon points="{outline(eight["floor"], (0, depth), 30, 150)}" stroke="#155952" fill="#e2eadc"/>']
    for trial, color in [(floor["here"], "#ad501b"), (floor["over_across_trial"], "#8e621b")]:
        plan.append(f'<polygon points="{outline(trial, (0, depth), 30, 150)}" stroke="{color}" fill="none" stroke-width="2"/>')
    lo, hi = floor["enclosing_six"]
    walls = [lo, [lo[0], lo[1], hi[2]], hi, [hi[0], hi[1], lo[2]]]
    if chart == "B":
        walls = [lo, [lo[0], hi[1], lo[2]], hi, [hi[0], lo[1], hi[2]]]
    plan.append(f'<polygon points="{outline(walls, (0, depth), 30, 150)}" stroke="#656880" fill="none" stroke-dasharray="6 4"/>')
    plan.append(f'<polyline points="{outline(eight["seam"], (0, depth), 30, 150)}" stroke="#155952" stroke-dasharray="4 3" fill="none"/>')

    post = standing["charts"][chart]["closing_register"]["post"]["forward"]
    level = standing["charts"][chart]["closing_register"]["ceiling"]["proposed_fifth_point"]
    dx, dy = (365, 185) if chart == "A" else (290, 63)
    def section(points):
        return " ".join(f"{dx + 15 * p[depth]:.2f},{dy - 15 * p[up]:.2f}" for p in points)

    section_lines = []
    for points, color in [(eight["floor"][:2], "#155952"), (eight["ceiling"][1:3], "#155952"), (post, "#60467e")]:
        if points[0][depth] == points[-1][depth] and points is not post:
            end = eight["ceiling"][-1] if points[0] in eight["ceiling"] else eight["floor"][-1]
            points = [points[0], end]
        section_lines.append(f'<polyline points="{section(points)}" stroke="{color}" stroke-width="2" fill="none"/>')
    px, py = section([level]).split(",")
    section_lines.append(f'<circle cx="{px}" cy="{py}" r="4" fill="#ad501b"/>')
    return f"""<svg viewBox="0 0 570 285" role="img" aria-label="Chart {chart} floor plan and longitudinal section">
    <rect width="570" height="285" rx="8" fill="#f5f3e9"/>
    <text x="18" y="23" fill="#155952">Chart {chart} · signed plan</text>
    {''.join(plan)}
    <text x="245" y="23" fill="#155952">Signed section · floor, ceiling and Post</text>
    {''.join(section_lines)}
    <text x="245" y="226" fill="#155952">Violet · native Post. Ochre point · trial 1.750.</text>
    <text x="18" y="263" fill="#155952">Green · native EIGHT and split. Dashed violet · fixed SIX. Ochre · local FOUR outlines.</text>
    </svg>"""

flooring_plates = "".join(flooring_plate(standing["charts"][chart]["rooming_floor_trials"], chart) for chart in ("A", "B"))
source_joins = table(("Sheet", "Join", "Prepared witness", "First missing"), [
    (e(row["sheet"]), e(row["id"]), e(row["witness"]), e(row["first_missing"]))
    for row in standing["charts"]["A"]["rooming_joins"]["rows"]
])
closing_glass = table(("Native Glass Z", "Signed A cut", "Signed B cut", "Vertical shortfall"), [
    (e(num(a["native_z"])), e(signed(a["cut"]["point"])), e(signed(b["cut"]["point"])), e(num(a["shortfall"])))
    for a, b in zip(closing_a["ceiling"]["glass"], closing_b["ceiling"]["glass"])
])
closing_order = table(("ROOMING", "Parent angle", "Correct-order residual", "Wrong-order residual", "Directed opening"), [
    (e(door), e(num(row["charts"]["A"]["parent_degrees"])), e(num(row["charts"]["A"]["inverse_residual"])),
     e(num(row["charts"]["A"]["wrong_order_residual"])), e(row["opening"]["receiver"] if row["opening"] else "NIL"))
    for door, row in standing["ordered_rooming_inverse"].items()
])

ground_svg = [
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 720 370" role="img" aria-labelledby="ground-title">',
    '<title id="ground-title">Groundward candidate plan and native finite Door comparisons</title>',
    '<style>text{font:13px system-ui;fill:#183833}.title{font-size:20px;font-weight:700}</style>',
    '<rect width="720" height="370" rx="6" fill="#fcfbf4"/>',
    '<text x="22" y="32" class="title">Groundward SIX + SIX · fixed envelopes · reciprocal Doors</text>',
    '<text x="22" y="53">Native A plan · +X right · +Z down · 20 px per EX-TENT</text>'
]


def ground_point(p):
    return f"{110+20*p[0]:.3f},{207+20*p[2]:.3f}"


def ground_line(points, stroke, dash=""):
    points_svg = " ".join(map(ground_point, points))
    ground_svg.append(f'<polyline points="{points_svg}" fill="none" stroke="{stroke}" stroke-width="2" stroke-dasharray="{dash}"/>')


for name, color in [("here", "#257564"), ("next", "#257564"), ("four", "#ae752a")]:
    corners = ground_a["groundward"][name]["corners"]
    ground_line(corners + corners[:1], color)
for name, color in [("native_six", "#695186"), ("native_eight", "#52666b")]:
    (x0, _, z0), (x1, _, z1) = ground_a["groundward"][name]
    ground_line([[x0, 0, z0], [x1, 0, z0], [x1, 0, z1], [x0, 0, z1], [x0, 0, z0]], color, "4 3")
ground_line(room_a["shell_cuts"], "#52666b", "2 4")
ground_line(room_a["door_centers"], "#933b52", "2 4")
for face in room_a["faces"]:
    ground_line(face["corners"], "#933b52")
for label, coord in [("H", adjustments["h"]), ("M", adjustments["m"]), ("T", adjustments["t"]),
                     ("Common center", ground_a["groundward"]["common_center"])]:
    x, y = map(float, ground_point(coord).split(","))
    ground_svg.append(f'<circle cx="{x}" cy="{y}" r="3" fill="#183833"/><text x="{x+7}" y="{y-7}">{label}</text>')
ground_svg.extend([
    '<text x="350" y="108" fill="#257564">Green · candidate HERE and NEXT</text>',
    '<text x="350" y="133" fill="#ae752a">Ochre · Groundward FOUR</text>',
    '<text x="350" y="158">Dashed purple / grey · fixed native SIX / EIGHT</text>',
    '<text x="350" y="183">Red · the two finite Door traces in plan</text>',
    '<text x="350" y="231">H · Horse Stanchion</text>',
    '<text x="350" y="256">M · native envelope center</text>',
    '<text x="350" y="281">T · Table Camera plan</text>',
    '<text x="22" y="353">The M half-turn exchanges shell cuts. The red Door traces require their own finite incidence.</text></svg>'
])
(HERE / "groundward-reciprocal.svg").write_text("".join(ground_svg) + "\n")

page = f"""<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Machine Atlas · CR-292 Letter I</title><style>
:root {{color:#172d2a;background:#f6f5ed;font:16px/1.55 system-ui,sans-serif}} body {{margin:auto;max-width:80rem;padding:1.6rem}}
h1,h2,h3 {{font-family:Georgia,serif;line-height:1.15;color:#173e35}} h1 {{font-size:clamp(2.2rem,7vw,4rem);margin:.5rem 0}}
a {{color:#155952}} nav {{display:flex;flex-wrap:wrap;gap:.65rem;align-items:center;margin:1.4rem 0}} nav a {{display:inline-block;padding:.2rem .55rem;border:1px solid #789388}}
table {{display:block;overflow:auto;border-collapse:collapse;width:100%;font-size:.88rem}} td,th {{padding:.45rem .65rem;text-align:left;vertical-align:top;border-bottom:1px solid #bcc6ba;overflow-wrap:anywhere}}
section {{margin:2.2rem 0}} article {{margin:1.3rem 0;min-width:0}} summary {{cursor:pointer}} .two {{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,29rem),1fr));gap:1rem 2rem}} svg {{max-width:100%;height:auto}}
:target {{outline:2px solid #af7f30;outline-offset:4px}} code {{overflow-wrap:anywhere}} .scope {{background:#e9eee1;border-left:4px solid #54786c;padding:.8rem 1rem}}
@media print {{:root {{background:white;font-size:10pt}} body {{padding:0}} nav {{display:none}} .two {{display:block}} article {{break-inside:avoid}} .card {{break-inside:auto}} table {{display:table}} thead {{display:table-header-group}} tr {{break-inside:avoid}}
details.cells {{display:none}}}} </style></head><body id="top">
<header><p>Gobbs FROM HERE · Station 28 · AT REST YELLOW · TURN ZERO</p>
<h1>Machine Atlas · Letter I</h1><p>Integrated executive source and ordinary readback at <code>{BASE}</code>.</p>
<p><a href="{PRINT}">Human PRINT</a> · <a href="{OLD}">Retained earlier Atlas</a> · <a href="plates.svg">SVG sheets</a> ·
<a href="atlas.json">Machine-readable operands and 320 cells</a> · <a href="#seated-rooming-paths">CR-293 seated ROOMING paths</a> · <a href="#closing-register">CR-292 Closing Register</a> · <a href="#seat-contact">Seat contact and Fifth Point</a> · <a href="#groundward-reciprocal">Groundward and ROOMING/01–/05</a> · <a href="#standing-geometry">Standing Body and TWO–FIVE–TEN</a> · <a href="#eight-roomings">Eight ROOMINGS, J and Footings</a> · <a href="#u13-center">U13 Center and prepared dial</a> · <a href="#letter-i">Exact Letter I boundary</a> · <a href="#events">Executive events</a></p></header>
<nav aria-label="A through R">{nav}</nav>
<p class="scope">The assessed denominator covers 10 Cards, 20 signed faces, 16 unique ordered Square comparisons, and 320 response cells. The whole-Machine denominator and cross-office reconciliation remain unassessed. Index-only sheets mark geometry still due.</p>
<section><h2>Platings A–R</h2><div class="two">{''.join(plates_html)}</div></section>
<section id="seated-rooming-paths"><h2>CR-293 · Eight ROOMINGS from the seated Eye</h2>
<p>From WITHIN, choose a Door and use <strong>Regard ROOMING FROM WITHIN</strong>. Previous, Next and Opposite move through the surveyed read from the fixed Seat, Eye Bar, Sacral and Camera references. Withhold retains the proposed geometry for comparison. BACK recovers the entering selection and view. Select an eligible Door separately for Pocketing.</p>
{seated_routes}
<p>The Computatorium signed EIGHT provides an 8 × 8 floor and ceiling with two 4 × 8 trial halves. The Groundward FOUR overlaps the fixed native SIX in 14 of 16 square EX-TENTS. The opposite working FOUR starts 0.50 beyond that face. Independent reciprocal support and installed RE-STEPPING faces remain unset.</p>
{flooring_plates}
{source_joins}
<p>The ordinary Gallery keeps the signed depth plan and the selected Pocketing label visible through ONE → TWO → ONE → Door. Camera clipping is displayed separately from the unchanged world coordinates.</p>
<p>The <a href="standing-geometry.json">signed ledger</a> retains both chart readings, ordered rotation and displacement, the fixed references, finite Door, proposed mark, wrong-order inverse and missing physical YT offset. The ordinary Card shows the paired Hip .04 rises and separate civic displacement, paired Flooring candidates, and letter I, numeral 1, letter O, numeral 0, + and E in their registered offices. The physical Ribbon pin and the supported returning Light remain open.</p></section>
<section id="closing-register"><h2>CR-292 Closing Register · two CUBICAL frames</h2>
<p>The two candidate SIX frames share the ordered face at Z=0. The geometric ledger distinguishes its four candidate edges from the native Post foot and roof and the fixed native SIX envelope. The upper candidate center is (3,1.750,0). The direct Eye line misses both finite Glass faces; reversing its coordinates only recovers the reference line. Actual returning Light needs its own measured, supported receiver and origin. <a href="standing-geometry.json">Signed exact coordinates and inverse</a> · <a href="#plate-C">Groundward and Seat</a> · <a href="#plate-E">Glass</a> · <a href="#plate-M">Gallery</a> · <a href="#plate-N">Motor Cards</a></p>
{closing_glass}
<p>The Gallery removes the local displacement first, then undoes the parent rotation. The wrong-order column applies the same operands in reverse order as an adverse control. ROOMING/05 needs its own directed first receiver.</p>
{closing_order}</section>
<section id="seat-contact"><h2>Seat contact Squares · Fifth Point · U13</h2>
<p>From <a href="#plate-N">Motor Cards</a>, read TWO, FIVE or NINE and open Registered Body → Seat contact Squares, Fifth Point and U13. The archived anatomical sides preserve their ordered winding. The neutral finite projection lies within the native Seat Pan. Load, pressure and owner-local support remain unset.</p>
{seat_table}
<p>The prepared maximum at {seat_max["degrees"]}° is {num(seat_max["elevation"])} above its own course datum. Civic U13 displays 14. The lower corner rays compare the native CAP, Glass and inclined FOUR. The mounted Fifth Point, supported W/M S-E-A-M and fitted TENTH need their own authenticated occurrence. <a href="#u13-center">U13 source, reserve and other heights</a> · <a href="standing-geometry.json">Signed endpoints, incidence, 15 segments and archived Hand and Head poses</a></p>
<h3>Opposite rays at Eye height</h3>
<p>The rays originate at the Table Camera plan and use seated Eye height. The Gallery reports each finite comparison with its own directed opening status.</p>
{seat_door_table}</section>
<section id="groundward-reciprocal"><h2>Groundward, Seat-back CAP and ROOMING/01–/05</h2>
<p>From NINTH → Motor Cards, elect TWO, FIVE or NINE and unfold Registered Body. From the Gallery, regard ROOMING/01 or /05 and elect signed A/B. <a href="standing-geometry.json">Signed operands, both senses, finite rays and inverse</a> · <a href="groundward-reciprocal.svg">Native plan plate</a></p>
{ground_table}
<p>CAP top has four native corner elevations, 1.750 each, with independently addressable signed coordinates. A UP is +Y and B UP is −Z′. The inclined FOUR center shares that elevation and has a distinct depth. The four appointed roles and owner-local mates remain raw NIL.</p>
{cap_table}
<details><summary>29 historical landmark elevations and signed yaw</summary>{landmark_table}</details>
<p>Return to <a href="#plate-C">Groundward and Seat</a>, <a href="#plate-H">SIX</a>, <a href="#plate-I">Letter I</a>, <a href="#plate-M">Gallery</a>, <a href="#plate-N">Motor Cards</a>, <a href="#plate-O">NINTH and TENTH</a> or <a href="#eight-roomings">all eight ROOMINGS</a>.</p></section>
<section id="standing-geometry"><h2>Standing Body · signed A/B and TWO–FIVE–TEN</h2>
<p>The recognized ordinary Measuring Diorama exposes this source readback on Card TWO, FIVE and NINE through the existing signed Card event. Chart B is a signed view of the shared Body. Independent B point authorship remains unset. The recovered archival TWENTY-NINE landmarks carry the earlier same-Seat yaw. The JSON lists all 29 IDs and both coordinates with exact-coordinate candidates. Their association to the current signed Body and the actuarial occurrences remains unset. The native body stock has 15 segments, 30 endpoint instances and 20 unique exact coordinates. Readable offices below have their own sources.</p>
{body_table}
<p>The Station 25 sample has 29 occurrence rows and 12 executive rows. These comparisons annotate the Body readback. The unregistered ALCOVE, GLASS, POINTING-BAR, JOINED-I and COB-RAIL joins retain raw NIL. A finite optical read at Glass does not join it to the through-passing receiver. The whole-Machine denominator remains unset.</p>
{table(("Office", "Registered", "Unset and required trigger"), [
    ("TWO", "Existing finite Eye→Glass→Cross, signed UV, forward parameter, normal and reverse", "Mounted path needs same owner’s retained P, actual ray and finite receiver."),
    ("FIVE", "Independent Cross-to-finished Table, structural datum, fixed Camera and circular extent", "Supported receiving needs a measured same-occurrence fit."),
    ("TENTH", "Native ZERO, Human, Voice and THROUGH read from the existing Card reference", "Fitted corners and supported transform need their own signed inscription.")
])}
<p><a href="standing-geometry.svg">Signed standing plate</a> · <a href="standing-geometry.json">Raw points, faces, occurrence scope and holds</a> · <a href="#plate-I">Return to the Letter and Table plate</a></p></section>
<section id="eight-roomings"><h2>Eight ROOMINGS · signed Door survey</h2>
{door_table}
<p><a href="roomings.svg">Plan SVG</a> · <a href="roomings.json">Full-precision survey, signed source frames and composed inverse</a> · <a href="#plate-M">Return to Gallery Plate M</a></p>
<p>On the ordinary Gallery view, regard any surveyed Door from the fixed seated reference or fixed Table Camera. A separate signed POOFING uses the elected Door’s own registered first receiver. Seven opening initializers are unset. Their carried stock remains a transported comparison. ROOMING/01’s second receiver is filed separately from its current occupation. No third receiver was found; further capacity requires its own finite placement and predecessor.</p>
<p>The inverse removes the local slot displacement before undoing the parent ROOMING rotation. The source table retains both the via-TWO and direct paths to THREE. The exact J pin stays unset until the same signed XT→YT terminal P, ordered receiver, U13 swing and finite HERE accept. The protected Bell and SOUNDING sequence has its separate guards.</p></section>
<section id="u13-center"><h2>U13 CENTER · 26/25 continuation</h2>
<p>Station 28 reads civic U13 with displayed ordinal 14. The +1 names the succeeding one-based boundary in the display convention. The same glyph ID addresses the original Cage. The appointed centers share .50, while the equal-unit placement and two end HALFs are a scalar trial. The installed ordered signed measure remains unset. Furnish the signed Bar and Letter endpoints, unit calibration, perpendicular Square axes, held center, finite incidence and same receiver through an eligible signed request.</p>
<p><a href="u13-course.svg">Signed SVG with fixed Camera and aimed trial Rays</a> · <a href="u13-replay.json">U13 machine-readable source read</a> · <a href="#plate-I">Return to Plate I</a></p>
{u13_visual}
<h3>Prepared Framing and reciprocal coordinates</h3>{u13_framing}
<p>u = .50 + (h − 1.405)/10; h = 1.405 + 10(u − .50). The interval width .04 is normalized. The .04 CUBICAL opening has physical axes. Gauge address, Coil sample 42 and the 180° alignment and 90° lift retain the native AtRestFiveStations.gauge source and await the same signed installed axis, pitch, phase and supported Gauge.</p>
<h3>Prepared dial</h3>{u13_winding}
<p>The ordinary NINTH selector sends the elected station through <code>at-rest-encompassing-read</code>. The registered HelicalNext returns a prepared signed point and inverse. The selected Cage can remain in the same Card reply. The Gallery exact limit sends the unrounded decimal using <code>at-rest-rooming-fashion</code>, under the existing signed owner/ROOMING and Road guards. This is a separate prospective Road capacity.</p></section>
<section id="letter-i"><h2>Letter I and the exact boundary</h2>
<p>Ordinary NINTH → Measuring Diorama → Primary Motor Card NINE → FROM the Horse Stanchion → Letter Cage. Pointer A-first and touch B-first read all four I leaves. The PRINT leaves the native Leaf address open. Signed comparison can return in either chart. Material passage stops at the absent same-occurrence Cage recipient and Table receiver.</p>
{table(("Chart", "Word", "Leaf", "Native address FROM → TOWARD", "Inverse endpoints", "Recipient"), letter_rows)}
<p>{source(ARCH + "at_rest_stanchion.ex", "Native Stanchion")} · {source(ENC, "Served control")} · <a href="#top">Entrance</a></p></section>
<section id="ledger"><h2>Directed Square ledger</h2>
<p>All 16 registered ordered identities apply to the read-only Card response in both charts. Each maps four corresponding corners and returns to FROM via the inverse. The 320 cells count responses, with no material transfer or historical occurrence inferred. World-extent Euclidean inverse residuals are computed from the actual endpoints and native bases. Full precision, raw points, mapped points and deltas are in the machine-readable table.</p>
{table(("Relation", "Inverse", "Max residual A", "Max residual B", "Mounting"), relation_html)}
<p>Scoped counts: 16 applicable, 16 registered as comparisons, 0 unregistered in this defined subset. Mounting remains null for all 16, a simultaneous classification. Whole-Machine applicable and unregistered counts remain unknown. A zero residual is numeric, a false refusal/hold flag is Boolean when present, null is unset and an absent row was outside the covered census.</p>
<h2>Ten ordered Motor Cards</h2>{''.join(card_html)}</section>
<section id="events"><h2>Executive handler census</h2>
<p>{len(events)} distinct literal LiveView event names in {sum(map(len, events.values()))} handler clauses. This census covers the selected Elixir module. The client column locates quoted literals in the selected templates and JavaScript. Dynamic events, other LiveViews, persistence and independent replay remain open. Literal matches are source evidence. Worked outcomes are named separately in the ledger.</p>
{table(("Event", "Server clauses", "Client literals in selected files", "Trigger / producer / guard", "Result / refusal / Return"), event_rows)}
<p><a href="#top">Entrance</a></p></section></body></html>
"""
(HERE / "index.html").write_text(page)
