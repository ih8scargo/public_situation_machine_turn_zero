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
<a href="atlas.json">Machine-readable operands and 320 cells</a> · <a href="#letter-i">Exact Letter I boundary</a> · <a href="#events">Executive events</a></p></header>
<nav aria-label="A through R">{nav}</nav>
<p class="scope">The assessed denominator covers 10 Cards, 20 signed faces, 16 unique ordered Square comparisons, and 320 response cells. The whole-Machine denominator and cross-office reconciliation remain unassessed. Index-only sheets mark geometry still due.</p>
<section><h2>Platings A–R</h2><div class="two">{''.join(plates_html)}</div></section>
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
