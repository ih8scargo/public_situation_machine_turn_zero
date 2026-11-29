"""Regenerate the Flat Atlas and an offline viewer from preserved World and fixture sources."""
import argparse
from hashlib import sha256
from html import escape, unescape
import json
import math
from pathlib import Path
import re
from urllib.request import urlopen

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]
BASELINE = "79cbe4ad5a653babd4a7674e35d29c19385166c3"
WORLD_DIGEST = "6ea7042baa2b983a17ebad2a6b14a1d68c2fb01adfa3b1a7d3962d15fee4f927"
RAIL = "flick-to-approach-v2"
COLORS = {"native": "#12656a", "proposal": "#a85116", "withheld": "#855258", "reference": "#647686"}


def load(relative):
    return json.loads((ROOT / relative).read_text())


def digest(relative):
    return sha256((ROOT / relative).read_bytes()).hexdigest()


def live_extract(url):
    with urlopen(url, timeout=10) as response:
        page = response.read().decode()
    def attribute(key):
        return json.loads(unescape(re.search(f'data-{key}="([^"]*)"', page)[1]))
    w, c, g = (attribute(key) for key in ("world", "comparisons", "groundward"))
    assert w["digest"] == c["world_digest"] == WORLD_DIGEST
    stocks = {p["id"]: p for p in w["stock"]}
    selected = [stocks[key] for key in ("cb:seat", "cb:table", "cb:monitor", "cb:glass", "cb:square-axle", "cb:seat-back")]
    def bounds(part):
        vertices = sum(part["faces"], [])
        return [[op(p[i] for p in vertices) for i in range(3)] for op in (min, max)]
    return {
        "baseline": BASELINE, "world": w["digest"], "rigid_six": w["six"]["digest"],
        "frozen": c["frozen_pose"]["digest"], "world_native_commit": w["native_commit"],
        "stock": {p["id"]: {"bounds": bounds(p), "revision": p["hash"]} for p in selected},
        "eight": w["eight"]["bounds"], "six": w["six"]["bounds"],
        "fixed": w["fixed"], "eye": w["cab"]["eye"], "aperture": w["cab"]["aperture"],
        "partitions": c["standing_partition"],
        "groundward": g, "rail": w["rail"]["samples"][:41],
        "rail_source": w["sources"]["Directed RAIL addresses.csv"],
        "rail_sample_count": len(w["rail"]["samples"]),
        "gallery": c["gallery"], "shared_edge": w["inspection"]["up_over"],
        "facets": [p for p in w["facets"] if 28 <= p["stations"][0] < 32],
        "seventh": w["seventh"]["regions"],
        "omissions": w["shell"]["omissions"],
        "bunting": {"source": w["bunting"]["curvature"]["version"],
                    "stations": w["bunting"]["stations"]},
    }


FIXTURE = "docs/visual-witnesses/snail-weave/two-woven-turns.json"
STAGE = "docs/architecture/inspectioning/stage-apron-rooming-witness.json"
MIX = "docs/architecture/inspectioning/mixing-chamber-witness.json"


def arc(t):
    # Native SnailBody.arc_point/1. Coordinates remain in the body chart.
    return [.85 * math.cos(3 * math.pi * t), -.55 - 1.5 * t, .85 * math.sin(3 * math.pi * t)]


def continuity_xy(point):
    return (100 + point[2] * 168, 143 - point[1] * 135)


def turns():
    state = load(FIXTURE)["state"]
    first, second = state["turns"]
    assert first["addresses"][-1] == second["addresses"][0]
    assert first["interval"][-1] == second["interval"][0]
    assert first["arc"] == second["arc"] and first["material"] == second["material"]
    assert math.dist(arc(first["interval"][1]), second["cubical"]["frame"]["point"]) < 1e-12
    held = [f for f in state["footings"] if f["turn"] in (first["id"], second["id"])]
    assert len(held) == 2 and all(f["material"] == first["material"] for f in held)
    assert all(math.dist(arc(turn["interval"][-1]), receipt["point"]) < 1e-12
               for turn, receipt in zip((first, second), held))
    opening = state["opening"]["from"]
    return {"source": FIXTURE, "sha256": digest(FIXTURE),
            "bodySource": "Workshop.SnailBody.arc_point/1", "FROM": opening,
            "turns": state["turns"], "footings": held,
            "reverse": list(reversed([first["addresses"][0], *second["addresses"]])),
            "returnOffice": "Regarding-only reverse readback; retained history and material",
            "sameOpeningFrom": state["opening"]["events"][0]["from"] == opening,
            "scope": "Bounded replay fixture; consequential live acquisition has its own route and receipt."}


def label(x, y, text, size=13, fill="#182e37", weight=400):
    return f'<text x="{x}" y="{y}" font-size="{size}" fill="{fill}" font-weight="{weight}">{escape(str(text))}</text>'


def points_line(points, office="native"):
    color = COLORS[office]
    encoded = " ".join(f"{x:.2f},{y:.2f}" for x, y in points)
    dashed = "" if office == "native" else ' stroke-dasharray="6 4"'
    return f'<polyline points="{encoded}" stroke="{color}" stroke-width="2" fill="none"{dashed}/>'


def dot(point, text, office="native", dx=8, dy=-7):
    x, y = point
    return f'<circle cx="{x:.2f}" cy="{y:.2f}" r="4" fill="{COLORS[office]}"/>' + label(x + dx, y + dy, text, 12)


def box(x, y, title, notes, office="native", width=251):
    height = 48 + 18 * len(notes)
    return (f'<rect x="{x}" y="{y}" width="{width}" height="{height}" rx="9" fill="#fff" stroke="{COLORS[office]}"/>'
            + label(x + 14, y + 24, title, 14, COLORS[office], 700)
            + "".join(label(x + 14, y + 46 + i * 18, note, 12) for i, note in enumerate(notes)))


def frame(num, title, subtitle, content, footer):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 880 425" role="img" aria-labelledby="title desc">'
            f'<title id="title">{escape(title)}</title><desc id="desc">{escape(subtitle)}</desc>'
            '<rect width="880" height="425" rx="14" fill="#f3f7f7"/>'
            '<g font-family="system-ui,sans-serif">'
            + label(25, 27, f"PUBLIC-SITUATION-MACHINE-   /   PLATE {num:02}", 12, COLORS["native"], 700)
            + label(25, 60, title, 26, weight=740) + label(25, 82, subtitle, 13)
            + '<path d="M25 96 H855 M25 383 H855" stroke="#adc0c3"/>'
            + content + label(25, 402, footer, 11)
            + "</g></svg>\n")


def generate(w, t):
    stage, mix = load(STAGE), load(MIX)
    assert stage["worldDigest"] == w["world"] and mix["native_world_digest"] == w["world"]
    zero, foot, seat = w["fixed"]["zero_one"]
    eye = w["eye"]
    table = stage["standing"]["table"]
    plan = lambda p: (258 + 29 * p[0], 240 - 19 * p[2])
    side = lambda p: (347 + 55 * p[2], 340 - 91 * p[1])
    plates = []
    def put(name, title, subtitle, body, footer):
        svg = frame(len(plates) + 1, title, subtitle, body, footer)
        (HERE / "plates" / f"{name}.svg").write_text(svg)
        plates.append((name, title))

    rect = lambda a, b: [a, [b[0], a[1], a[2]], b, [a[0], b[1], b[2]], a]
    body = ""
    for boundary, color in [(w["eight"], "reference"), (w["six"], "native")]:
        body += points_line(list(map(plan, rect(*boundary))), color)
    for item in w["groundward"]["references"]:
        if item["id"] in ("HERE", "NEXT", "human-circle"):
            poly = item["points"]
            body += points_line(list(map(plan, poly + [poly[0]])), "proposal")
    body += dot(plan(zero), "ZERO", dy=16) + dot(plan(seat), "Seat above axle foot", dx=-144, dy=-12)
    body += dot(plan(table), "Table THREE") + label(388, 150, "NEXT · +Z")
    body += label(273, 331, "HERE · −Z")
    body += dot(plan([3, 0, -1.5]), "Place FOR", "proposal", dx=-80, dy=-11)
    body += box(545, 115, "Place FOR / Human FROM", ["Place · bounded Groundward candidate", "Human · situated signed standing", "HERE/NEXT · separate Ground charts"], width=290)
    body += box(545, 235, "Retained boundaries", ["EIGHT: 8 × 8 × 8", "SIX: 6 × 6 × 6", "Diagram plan uses X horizontally, +Z up"], width=290)
    put("01-here", "Where is HERE FROM HERE?", "World plan. Ground squares and reserved material are different witnesses.", body, "World → atlas:EIGHT, room:SIX, Groundward HERE / NEXT · local origin remains inspectable")

    start, shared, end = t["turns"][0]["interval"][0], t["turns"][0]["interval"][-1], t["turns"][1]["interval"][-1]
    segments = [[continuity_xy(arc(lo + (hi - lo) * i / 32)) for i in range(33)] for lo, hi in [(start, shared), (shared, end)]]
    body = points_line(segments[0]) + points_line(segments[1])
    body += dot(continuity_xy(arc(start)), "FROM address 0", dx=-60)
    body += dot(continuity_xy(arc(shared)), "Shared seam", dx=12, dy=14)
    body += dot(continuity_xy(arc(end)), "TURN 2 end 2.716760788", dx=-85, dy=20)
    body += box(414, 125, "Same source and opening FROM", ["TURN 1 · 0 → 1.358380394", "TURN 2 · 1.358380394 → 2.716760788", "Return · reverse the addresses"], width=388)
    body += box(414, 249, "Body chart, Z horizontal / Y up", ["Native arc: snail-radial-arc-v1", "Continuation and original holder survive", "Rehearsal only · live records remain distinct"], "withheld", 388)
    put("02-continuity", "ZEROETH Bearinging and the two TURNs", "Ordered body-space replay with a shared seam and an exact return itinerary.", body, "Two woven TURNs fixture → immutable FROM and material · reverse reading carries no new acquisition")

    body = dot(side(eye), "Eye at TWO") + dot(side(seat), "Seat ONE") + dot(side(zero), "ZERO")
    body += points_line([side(eye), side([3, 2.4, w["aperture"]["z"][1]])])
    body += points_line([side(seat), side(foot)], "proposal")
    body += box(448, 112, "Eye WEDGING", ["Origin (3, 1.63, −3)", "Regarding licenses visual selection."], width=371)
    body += box(448, 210, "Mouth WEDGING and Needle", ["Word authorship has its own directed source.", "Measured Eye–Mouth insertion corridor YELLOW.", "Glass Wall belongs to relinquishment inquiry."], "withheld", 371)
    put("03-time", "The Current Local Moment and Time", "Native Eye/Seat section versus still-unfitted Mouth, Needle and Glass Wall offices.", body, "Y is up, Z right · ray appointment, holding Time, Tail and RE-ZIPPERING require separate witnesses")

    body = box(39, 135, "THIS ONE CONSTITUTIONING HUMAN", ["Situated FROM, Seat and Eye are references.", "Human appointment, authored meaning and Time."], width=345)
    body += box(496, 135, "THIS ONE TERRESTRIAL COMPUTER", ["Actual computer and Groundward presentation.", "Pretend cabinet and relay keep their own addresses."], width=345)
    body += points_line([(210, 237), (210, 285), (440, 285), (665, 285), (665, 237)], "proposal")
    body += label(322, 322, "Situationing Staging TOWARD Landinging", 14, COLORS["proposal"], 700)
    put("04-weddinginging", "Weddinginging and the conjointing", "Office diagram derived from the separate Human, monitor and relay witnesses.", body, "Diagram lanes are relational · no mounted common frame or account-based operation is claimed")

    body = ""
    for i, f in enumerate(stage["fold"]):
        origin = 93 + i * 160
        flat = lambda p: (origin + 40 * p[0], 204 - 36 * p[1] - 60 * p[2])
        body += points_line(list(map(flat, [f["hinge"][0], f["tip"], f["hinge"][1], f["hinge"][0]])))
        body += label(origin - 8, 244, f"{math.degrees(f['t']*math.pi/2):g}°")
    body += box(72, 261, "Native inspection sequence", ["Invitation / pull → appointed COB → first PUFFING", "Later admitted Pointing and second PUFFING have separate sources."], width=724)
    put("05-opening", "Grand Opening through the Stage Apron", "Five frames of the existing diagonal fold. Draw-space angle is a comparison.", body, "Coming Aboard compose() plus the Stage Apron witness · door, square and inaugural RE-STEP await linkage")

    body = ""
    for x, marker in [(65, "ON · native Ground half"), (460, "UPON · transverse candidate")]:
        body += points_line([(x, 280), (x + 220, 280), (x + 220, 122), (x, 122), (x, 280)])
        body += points_line([(x + 110, 122), (x + 110, 280)], "reference")
        body += label(x + 13, 147, "FOUR", 14) + label(x + 123, 147, "FOUR", 14)
        body += label(x, 310, marker, 14, weight=700)
    body += points_line([(171, 266), (215, 222), (215, 165)], "proposal")
    body += label(225, 215, "45° + 45° · source comparison", 12, COLORS["proposal"])
    body += label(460, 338, "NINE · reciprocal Regarding around retained source", 12)
    put("06-quadrangling", "THE LAWFUL QUADRANGLING MENTING", "Two equal halves and a signed transverse relation. The orange bend is an annotated comparison.", body, "X and Z partitions retain independent sides · no NINTH material Segmentationing is inferred")

    r = w["rail"]
    plot = lambda p: (364 + 158 * (p[0] - 3), 300 - 105 * (p[2] + 2.62))
    body = points_line([plot(p["point"]) for p in r[:14]])
    body += points_line([plot(p["point"]) for p in r[13:]], "withheld")
    body += dot(plot(r[0]["point"]), "/000", dx=-39) + dot(plot(r[10]["point"]), "/010") + dot(plot(r[13]["point"]), "/013", dy=17)
    body += dot(plot(r[40]["point"]), "/040")
    body += box(42, 111, "Human trace", ["/000 → /010, recoverable reverse", "Connected visible chords only."], width=265)
    body += box(42, 239, "Independent COB", ["/000 → /013 admitted observer", "/014 onward not qualified here."], "withheld", 263)
    put("07-railway", "Snail House Railway Station", "Developed source addresses projected into XZ. Overlap in plan leaves the directed join open.", body, "Native RAIL is independent of Gallery, v12 ribbon and material or Constitutional RAIL")

    points = mix["collar"]["cloth_four_points"]
    cup = mix["collar"]["cup_pivot"]
    body = dot(side(cup), "Cup pivot", dx=-80)
    body += "".join(dot(side(p), f"Y {p[1]:.2f} / Z {p[2]:.2f}", dy=14 if i % 2 else -8) for i, p in enumerate(points[:2]))
    body += dot(side(eye), "TWO", dx=7)
    body += points_line([side(eye), side(seat), side(foot)], "proposal")
    body += box(435, 115, "Rearward reach / twist YELLOW", ["Sailcloth Z −3.49 · Cup Z −3.69", "Seat-level DOWN keeps Ground separate."], width=389)
    body += box(435, 224, "Basin envelope comparison", ["0.46720 gross / 0.35512 selected free", "UP pointing and projected gathering need a receiver.", "R58 incoming and onward share /62."], "withheld", 389)
    put("08-sail-basin", "Sailcloth, reciprocal sweep and Basin", "YZ section of independent source landmarks and a held reception inquiry.", body, "PITTONING and finite Eye/Mouth Needle admission have no demonstrated joint carrying law")

    body = points_line([(82, 208), (402, 208)]) + dot((82, 208), "Corner pivot", dy=-14) + dot((242, 208), "Central SEAM", dy=-14)
    body += points_line([(82, 208), (195, 321)], "proposal") + points_line([(82, 208), (195, 95)], "withheld")
    body += label(151, 231, "Door half") + label(288, 231, "Fixed half")
    body += box(447, 120, "Embodied witness", ["Wall 2 units · door 1 unit (normalized).", "Open sign is recorded at the actual door.", "Sensor aperture has its own restricted office."], "proposal", 367)
    body += box(447, 242, "Next standing comparison", ["Advance whole standing TOWARD Table 1.5.", "Retain current-turn door, seam and authority."], "withheld", 367)
    put("09-sandwich", "Sandwich Shoppe · door, SEAM and sensor", "Dimensionless reference wall with opposed sign controls. No observed shop pose is asserted.", body, "Door aperture and observationary aperture remain separately scoped · no counter or deployment")

    body = box(45, 134, "Folder File FROM", ["Organizes source revision and WEDGING.", "Retain original membership and scope."])
    body += box(315, 134, "File File TOWARD", ["Particular authored material and receiver.", "Return reads the same indexed record."])
    body += box(585, 134, "RE-ZIPPERING", ["Separate securing and qualified receipt.", "The installed receiver remains YELLOW."], "withheld")
    body += points_line([(170, 240), (170, 269), (710, 269), (710, 240)], "proposal")
    body += label(232, 318, "Permission → options readback → Human appointment → TURN", 14, weight=700)
    put("10-records", "Folder File, File File and Computationaling", "Record relations from the paired succession and current staging witness.", body, "Arrows show dependency · prospective placement gives no material charge or operational permission")

    html_view(plates, t)


def html_view(plates, t):
    options = "".join(f'<option value="plates/{name}.svg">{escape(title)}</option>' for name, title in plates)
    points = [t["turns"][0]["cubical"]["frame"]["point"], *(f["point"] for f in t["footings"])]
    data = json.dumps({"addresses": t["reverse"][::-1], "from": t["FROM"],
                       "markers": [continuity_xy(point) for point in points], "material": t["turns"][0]["material"], "arc": t["turns"][0]["arc"]})
    (HERE / "viewer.html").write_text('''<!doctype html>
<html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Machine Atlas</title>
<style>
body{margin:auto;max-width:58rem;padding:1.3rem;background:#11252c;color:#f0f6f4;font:1rem/1.55 system-ui,sans-serif}
h1,h2{line-height:1.1}a{color:#b3e8db}select,button{font:inherit;padding:.35rem .6rem;border-radius:.45rem}
.plate{position:relative;margin:1rem 0}
img{display:block;width:100%;height:auto;border-radius:.7rem}
.marker{position:absolute;width:1.2em;height:1.2em;border:2px solid #a85116;border-radius:50%;transform:translate(-50%,-50%);pointer-events:none}
section{background:#19343d;border:1px solid #42636b;padding:1rem;margin-block:1rem;border-radius:.65rem}
output{display:block;overflow-wrap:anywhere;margin-top:.55rem}label{display:block;margin:.5rem 0}
</style><body>
<h1>Machine Atlas</h1>
<p>Choose a Flat plate and inspect its source in the atlas registers.</p>
<label for="plate">Flat plate</label>
<select id="plate">''' + options + '''</select>
<div class="plate"><img src="plates/01-here.svg" id="image" alt="Where is HERE FROM HERE?">
<span class="marker" id="marker" aria-hidden="true" hidden></span></div>
<section><h2>Return ALONG THROUGH the two TURNs</h2>
<p>The same opening FROM, material and source arc are retained as you read the addresses in either direction.</p>
<label for="address">Developed address</label><input id="address" type="range" min="0" max="2" step="1" value="0">
<button id="reverse" type="button" aria-pressed="false">Read in return order</button>
<output id="record" aria-live="polite"></output></section>
<p><a href="second/viewer.html">Second Inspectioning viewer</a> · <a href="README.md">Plate index and Human procedure</a> · <a href="continuity.json">Exact TURN records</a> ·
<a href="source-world.json">World source subset</a></p>
<script>
const data = ''' + data + ''';
const plate = document.getElementById("plate");
const image = document.getElementById("image");
const address = document.getElementById("address");
const reverse = document.getElementById("reverse");
const record = document.getElementById("record");
const marker = document.getElementById("marker");
plate.addEventListener("change", () => {
  image.src = plate.value;
  image.alt = plate.selectedOptions[0].text;
  show();
});
function show(){
  const returning = reverse.getAttribute("aria-pressed") === "true";
  const index = Number(address.value);
  const slot = returning ? 2 - index : index;
  const [x, y] = data.markers[slot];
  marker.style.left = (100 * x / 880) + "%";
  marker.style.top = (100 * y / 425) + "%";
  marker.hidden = plate.selectedIndex !== 1;
  record.textContent = data.addresses[slot].toFixed(9) + " · " + ["Opening seam","Shared seam","TURN 2 terminal"][slot] +
    " · " + (returning ? "Reciprocal Regarding" : "Forward reading") +
    " · FROM " + data.from.here + " · " + data.arc + " · " + data.material;
}
reverse.addEventListener("click", () => {
  reverse.setAttribute("aria-pressed", String(reverse.getAttribute("aria-pressed") !== "true"));
  address.value = 2-Number(address.value);
  show();
});
address.addEventListener("input", show);
show();
</script></body></html>''')


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--live", help="Extract and pin matching World from the running Diorama")
    args = parser.parse_args()
    extract = HERE / "source-world.json"
    if args.live:
        extract.write_text(json.dumps(live_extract(args.live), indent=2, ensure_ascii=False) + "\n")
    w = json.loads(extract.read_text())
    assert w["world"] == WORLD_DIGEST
    t = turns()
    (HERE / "continuity.json").write_text(json.dumps(t, indent=2, ensure_ascii=False) + "\n")
    generate(w, t)
