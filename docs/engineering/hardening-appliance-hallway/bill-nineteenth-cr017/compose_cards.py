"""Render CR-017 source-comparison plates from the immutable held Git tree."""
import argparse
import html
import json
import math
import subprocess
from pathlib import Path

HELD = "cd260779fb16940173cfbdb7a62874ecf84a407d"
FILED = "priv/grounding/eighteenth/configurationings.json"
RELATIONS = "priv/grounding/twentieth/lawful-relationings.json"
VOLUME = "priv/grounding/twentieth/card-sources.json"
BASE_URL = "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/" + HELD
NAMES = "ZERO ONE TWO THREE FOUR FIVE SIX SEVEN EIGHT NINTH".split()
COLORS = ["#75d5ff", "#82ead0", "#f3c477", "#f2a5c2", "#b7adff",
          "#ffa98c", "#d4f397", "#f0b9ff", "#79dfec", "#fff0b8"]
PROJECTIONS = {
    "Oblique": lambda x, y, z: (x - .46 * z, -y + .26 * z),
    "Plan X/Z": lambda x, y, z: (x, z),
    "Elevation X/Y": lambda x, y, z: (x, -y),
    "Section Z/Y": lambda x, y, z: (z, -y),
}


def source(repo, path):
    return json.loads(subprocess.check_output(
        ["git", "-C", repo, "show", f"{HELD}:{path}"]
    ))


def world_map(chart, point, inverse=False):
    origin = chart["native"]
    table = chart["table"]
    basis = chart["basis"]
    if inverse:
        offset = [a - b for a, b in zip(point, table)]
        return [p + math.fsum(a * b for a, b in zip(axis, offset))
                for p, axis in zip(origin, basis)]
    offset = [a - b for a, b in zip(point, origin)]
    return [p + math.fsum(a * b for a, b in zip(axis, offset))
            for p, axis in zip(table, zip(*basis))]


def read_pairs(filing, relation):
    rows = filing["configuration"]
    accounts = {row["id"]: row for row in relation["cards"]}
    pairs = []
    maximum = 0.0
    assert len(rows) == len(accounts) == 20
    for ordinal in range(10):
        a, b = (next(row for row in rows
                     if row["ordinal"] == ordinal and row["course"] == course)
                for course in ("here", "across"))
        assert a["register"] == b["register"] == f"rail-line/{ordinal}"
        assert a["returnTo"] == b["id"] and b["returnTo"] == a["id"]
        assert a["paths"] == b["paths"] and a["across"] == b["across"]
        assert a["face"] != b["face"]
        for row, counterpart in ((a, b), (b, a)):
            account = accounts[row["id"]]
            assert account["reciprocal"] == counterpart["id"]
            assert row["boundary"] == [ordinal, ordinal + 1]
        for path, image in zip(a["paths"], b["across"], strict=True):
            for point, mapped in zip(path, image, strict=True):
                maximum = max(maximum, math.dist(world_map(relation["chart"], point), mapped),
                              math.dist(world_map(relation["chart"], mapped, True), point))
        pairs.append((a, b))
    assert maximum < 1e-12
    return pairs, accounts, maximum


def polyline(path, project, color, css):
    points = " ".join(f"{x:.4f},{y:.4f}" for x, y in (project(*p) for p in path))
    return f'<polyline class="{css}" stroke="{color}" points="{points}"/>'


def picture(title, lines, bounds, projection, arrow=None):
    project = PROJECTIONS[projection]
    points = [project(*p) for path in bounds for p in path]
    x, y = zip(*points)
    size = max(max(x) - min(x), max(y) - min(y))
    x0, y0 = (min(x) + max(x) - size) / 2, (min(y) + max(y) - size) / 2
    inset = size * .08
    viewbox = f"{x0-inset:.5f} {y0-inset:.5f} {size+2*inset:.5f} {size+2*inset:.5f}"
    length = .5
    scale_y = y0 + size
    scale = (f'<path class="scale" d="M {x0:.5f} {scale_y:.5f} h {length}"/>'
             f'<text x="{x0:.5f}" y="{scale_y-inset*.22:.5f}" '
             f'font-size="{size*.035:.4f}">0.5 source unit</text>')
    figures = "".join(polyline(path, project, color, css) for path, color, css in lines)
    if arrow:
        start, end = (project(*p) for p in arrow)
        dx, dy = end[0] - start[0], end[1] - start[1]
        distance = math.hypot(dx, dy)
        if distance > 1e-12:
            ux, uy = dx / distance, dy / distance
            tip = min(size * .065, distance * .33)
            ex, ey = end
            figures += (
                f'<path class="bearing" d="M {start[0]:.4f} {start[1]:.4f} '
                f'L {ex:.4f} {ey:.4f} m {tip*(-ux+.45*uy):.4f} {tip*(-uy-.45*ux):.4f} '
                f'l {tip*(ux-.45*uy):.4f} {tip*(uy+.45*ux):.4f} '
                f'l {tip*(-ux-.45*uy):.4f} {tip*(-uy+.45*ux):.4f}"/>'
            )
    return (f'<figure><svg role="img" aria-label="{html.escape(title)}" viewBox="{viewbox}">'
            f'{figures}{scale}</svg><figcaption>{html.escape(projection)}</figcaption></figure>')


def facing(row, account, chart, bounds, color):
    side = "A" if row["course"] == "here" else "B"
    contour = row["face"]
    path = row["paths"]
    arrow = (account["from"], account["toward"])
    if side == "B":
        contour = [world_map(chart, p) for p in contour]
        path = row["across"]
        arrow = tuple(world_map(chart, p) for p in arrow)
    outline = contour + [contour[0]]
    lines = [(p, color, "strand") for p in path] + [(outline, color, "face")]
    diagrams = "".join(picture(f'{row["title"]} · {side} · {name}', lines, bounds, name, arrow)
                       for name in PROJECTIONS)
    origin, end = arrow
    def coords(point):
        return ", ".join(f"{value:.6g}" for value in point)

    detail = {
        "id": row["id"],
        "source": row["source"],
        "filing": row["filing"],
        "profile": row["profile"],
        "probeInterval": row["probeInterval"],
        "permanentStockLength": row["permanentStockLength"],
        "anchoredTurnIndex": row["anchoredTurnIndex"],
        "registeredBearing": account,
        "shownPaths": path,
        "shownPerimeter": contour,
    }
    return (
        f'<article><h3>{side} · {html.escape(row["title"])}</h3>'
        f'<p><code>{html.escape(row["id"])}</code></p>'
        f'<p>{html.escape(row["office"])}. {html.escape(row["standing"])}.</p>'
        f'<p><strong>{html.escape(account["bearing"])}</strong> '
        f'<code>[{coords(origin)}] → [{coords(end)}]</code></p>'
        f'<div class="drawings">{diagrams}</div>'
        f'<details><summary>Exact paths, perimeter and references</summary><pre>'
        f'{html.escape(json.dumps(detail, indent=2))}'
        '</pre></details></article>'
    )


def tenth_plate(witness, world_paths):
    groups = (
        ("Seated support and one COB", "#86ead3", "strand",
         ("ground_to_seat", "table_to_cob")),
        ("S-E-A-M, Bar and retained NINTH", "#f3c477", "strand",
         ("working_seam", "transverse_bar", "ninth", "reliable_seam")),
        ("Needle and prepared receiver", "#ffa98c", "strand",
         ("needle_shaft", "translated_half", "pocket_receiver", "tail_course")),
        ("Eye, Light and Pointingable comparisons", "#7bc9ff", "across",
         ("eye", "light", "point_out", "cob_to_cross_comparison")),
        ("Historical Cloth, column and material", "#d7b6ff", "across",
         ("historical_cloth", "historical_cup_connector", "historical_wheel_cap",
          "historical_material")),
    )
    polygons = {"pocket_receiver", "historical_cloth"}
    panels = []
    both = [witness["pathsA"], witness["pathsB"]]
    bounds = [paths[name] for paths in both for _, _, _, names in groups for name in names]
    for side, paths in zip(("A", "B"), both):
        lines = []
        for _, color, css, names in groups:
            for name in names:
                path = paths[name]
                lines.append((path + [path[0]] if name in polygons else path, color, css))
        diagrams = "".join(picture(f"TENTH · {side} · {view}", lines, bounds, view)
                           for view in PROJECTIONS)
        panels.append(f'<article><h3>{side} · This one corresponding COB</h3>'
                      f'<div class="drawings">{diagrams}</div></article>')
    plan = witness["plan"]
    axis = witness["pathsA"]["historical_plan_axis"]
    plan_geometry = [(path, "#658198", "context") for path in world_paths]
    plan_geometry += [(plan["corners"], "#f3c477", "strand"), (axis, "#7bc9ff", "across")]
    plan_panel = picture("World EIGHT floor diagonal and separate historical center ray",
                         plan_geometry, world_paths + [axis], "Plan X/Z")
    key = "".join(f'<li style="color:{color}">{label}</li>' for label, color, _, _ in groups)
    return f'''<section id="tenth" style="--card:#86ead3">
<h2>TENTH · This one corresponding COB</h2>
<p>The companion stands alongside all ten primary Cards and their twenty facings. These are two readings
of source geometry. Solid lines mark held source operands, including prepared comparison geometry.
Dashed lines keep optical and historical comparisons distinct. The Return identifies the finite joints that still require fitting.</p>
<ul class="key">{key}</ul>
<div class="facings">{''.join(panels)}</div>
<h3>Earlier Groundward plan · World EIGHT</h3>
<p>The floor diagonal is {plan["extent"]:.9f} source extents. The dashed historical center ray runs
through Structural THREE and leaves the finite Monitor. These measure the World footprint and the historical optical direction, respectively.</p>
<div class="plan-panel">{plan_panel}</div>
<p><a href="tenth.md">TENTH source Return and receiving boundaries</a> ·
<a href="tenth-witness.json">Addressed A/B operands and offline witness</a></p></section>'''


def render(repo):
    filing = source(repo, FILED)
    relation = source(repo, RELATIONS)
    registered = source(repo, VOLUME)
    chart = relation["chart"]
    witness = json.loads(Path(__file__).with_name("tenth-witness.json").read_text())
    assert witness["held"] == HELD
    assert len(witness["cards"]) == 20
    pairs, accounts, residual = read_pairs(filing, relation)
    volume = registered["volume"]["paths"]
    cage = filing["things"]["cage"]["paths"]
    bounds = volume + cage + [path for a, b in pairs for path in a["paths"] + b["across"]]
    overlays = [(path, "#658198", "context") for path in volume + cage]
    overlays += [(a["paths"][0], COLORS[i], "strand") for i, (a, _) in enumerate(pairs)]
    overlays += [(b["across"][0], COLORS[i], "across") for i, (_, b) in enumerate(pairs)]
    tenth = tenth_plate(witness, registered["computatorium"]["paths"])
    anchors = " ".join(f'<a style="--card:{color}" href="#card-{i}">{name}</a>'
                       for i, (name, color) in enumerate(zip(NAMES, COLORS)))
    drawings = "".join(picture(f"Common registration · {name}", overlays, bounds, name)
                       for name in PROJECTIONS)
    sections = "".join(
        f'<section id="card-{i}" style="--card:{COLORS[i]}"><h2>{NAMES[i]} · {a["register"]}</h2>'
        '<p><a href="#tenth">Regard TENTH alongside this Card</a></p><div class="facings">'
        + facing(a, accounts[a["id"]], chart, bounds, COLORS[i])
        + facing(b, accounts[b["id"]], chart, bounds, COLORS[i])
        + '</div></section>'
        for i, (a, b) in enumerate(pairs)
    )
    return f'''<!doctype html>
<html lang="en">
<head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>CR-017 · Ten Motor Cards</title>
<style>
:root{{color-scheme:dark;--ink:#e9edf3;--muted:#afbdcc;--surface:#131e2c}}
*{{box-sizing:border-box}} body{{margin:0;background:#0b1420;color:var(--ink);font:16px/1.55 system-ui,sans-serif}}
main{{width:min(110rem,100%);margin:auto;padding:clamp(1rem,4vw,4rem)}} a{{color:#bfe7ff}}
h1{{font-size:clamp(2rem,5vw,4rem);line-height:1.08;margin:.25rem 0 1rem}}
h2{{font-size:clamp(1.4rem,3vw,2.25rem);border-bottom:1px solid #364656;padding-bottom:.45rem}}
h3{{margin:.15rem 0;color:var(--card,#e9edf3)}} p{{max-width:80ch}} .meta,figcaption{{color:var(--muted)}}
nav{{display:flex;gap:.5rem;flex-wrap:wrap;margin:1.5rem 0}}
.key{{display:flex;flex-wrap:wrap;gap:.5rem 1.5rem;padding-left:1.25rem}} .plan-panel{{max-width:32rem}}
nav a{{border:1px solid #405160;padding:.35rem .65rem;border-radius:.35rem;color:var(--card)}}
section{{margin:3rem 0}} .facings,.drawings{{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:.75rem}}
article{{min-width:0;background:var(--surface);padding:1rem;border:1px solid #283b4a;border-radius:.6rem}}
figure{{text-align:center;margin:0}} svg{{display:block;width:100%;background:#0c1725;border-radius:.3rem}}
svg polyline,svg path{{fill:none;stroke-width:1.2;vector-effect:non-scaling-stroke}}
svg text{{fill:#c3cbd4}} .scale{{stroke:#9cacbf}} .face{{stroke-width:2.2}} .strand{{opacity:.66}}
.across{{stroke-dasharray:5 4}} .context{{opacity:.62}} .bearing{{stroke:#fff;stroke-width:1.45}}
code,pre{{font: .86rem/1.5 ui-monospace,monospace;overflow-wrap:anywhere}}
pre{{white-space:pre-wrap;max-height:22rem;overflow:auto}} summary{{cursor:pointer;color:#d7e9fc}}
@media(max-width:57rem){{.facings{{grid-template-columns:1fr}}}}
@media print{{:root{{color-scheme:dark}}body{{print-color-adjust:exact}}section,article{{break-inside:avoid}}}}
</style></head>
<body><main><header><p class="meta">Glorious Thirty-Fourth Composementing · CR-017 and CR-019</p>
<h1>Ten Motor Cards</h1>
<p>Twenty reciprocal facings read from held <code>{HELD[:8]}</code>.
The plates retain source coordinates; each panel has its own scale bar. White arrows mark the filed Bearings.
A filed Bearing, including THREE’s ALONG THROUGH, grants no Stitching Needle or material transfer.</p>
<p><a href="README.md">Opening Return and fitment ledger</a> ·
<a href="{BASE_URL}/{FILED}">Filed configurations</a> ·
<a href="{BASE_URL}/{RELATIONS}">Signed Relationings</a> ·
<a href="{BASE_URL}/{VOLUME}">CUBICAL source</a></p></header>
<nav aria-label="Motor Cards">{anchors} <a style="--card:#86ead3" href="#tenth">TENTH · alongside</a></nav>
<section><h2>Common three-dimensional registration</h2>
<p>Solid paths show native A strands and dashed paths their filed B chart images. Muted lines show
the CUBICAL source volume and Letter Cage. Coincidence in projection alone carries no fitment.
Every paired path sample passed the signed A/B inverse; maximum residual {residual:.3g} source units.</p>
<div class="drawings">{drawings}</div></section>
{tenth}
{sections}
</main></body></html>
'''


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--repo", default=".")
    parser.add_argument("--output", type=Path, default=Path(__file__).with_name("plates.html"))
    args = parser.parse_args()
    args.output.write_text(render(args.repo), encoding="utf-8")
