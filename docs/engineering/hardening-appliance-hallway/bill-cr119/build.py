#!/usr/bin/env python3
"""Generate landscape technical plates, PNG previews, and the ordered Atlas."""
import argparse
from base64 import b64encode
from concurrent.futures import ThreadPoolExecutor
from html import escape
import importlib.util
import json
import math
from pathlib import Path
import subprocess
import tempfile
import textwrap

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]
OUT = HERE / "plates"
REVISION = "96eb5dbade46124b034eeecd3903d37177200d1f"
REPO = "https://github.com/ih8scargo/public_situation_machine_turn_zero"
EXPECTED = [
    f"{group}{ordinal:02}"
    for group, count in zip("ABCDEFG", [6, 10, 6, 6, 6, 6, 8])
    for ordinal in range(1, count + 1)
]
TEAL, AMBER, ROSE, YELLOW = "#176d70", "#9b5a17", "#ac4460", "#835900"
INK, MUTED = "#152633", "#425966"
BASE, PAPER = "#edf2ef", "#fafbf7"
CAMERAS = {
    "axon": ((.7071067812, 0, -.7071067812), (-.4082482905, .8164965809, -.4082482905)),
    "plan": ((1, 0, 0), (0, 0, -1)),
    "front": ((1, 0, 0), (0, 1, 0)),
    "side": ((0, 0, 1), (0, 1, 0)),
    "profile": ((0, 0, 1), (0, 1, 0)),
    "display": ((1, 0, 0), (0, -1, 0)),
}
VIEWS = {
    "axon": "ORTHOGRAPHIC AXON · U=(X−Z)/√2, V=(−X+2Y−Z)/√6",
    "plan": "PLAN · +X RIGHT / −Z UP · LOOK −Y",
    "front": "ELEVATION · +X RIGHT / +Y UP · LOOK −Z",
    "side": "SECTION / ELEVATION · +Z RIGHT / +Y UP · LOOK +X",
    "profile": "PROFILE · +Z RIGHT / +Y UP · LOOK +X",
    "display": "NATIVE DISPLAY · +x RIGHT / +y DOWN · SCREEN COORDINATES",
}
DASH = {AMBER: ' stroke-dasharray="8 5"', ROSE: ' stroke-dasharray="4 5"'}


def add(a, b):
    return [x + y for x, y in zip(a, b)]


def sub(a, b):
    return [x - y for x, y in zip(a, b)]


def mul(a, value):
    return [x * value for x in a]


def norm(a):
    return math.sqrt(sum(x * x for x in a))


def p3(point):
    return [*point, 0] if len(point) == 2 else point


def project(point, view):
    return tuple(sum(a * b for a, b in zip(p3(point), axis)) for axis in CAMERAS[view])


def load(path):
    return json.loads(Path(path).read_text())


def native(path):
    return load(ROOT / path)


def poly(points, color=TEAL, width=2, fill=False):
    return {"points": points, "color": color, "width": width, "fill": fill}


def label(point, value, color=INK):
    return (point, value, color)


def ring(center, radius, axes=(0, 2)):
    points = []
    for step in range(65):
        angle = math.tau * step / 64
        delta = [0.0, 0.0, 0.0]
        delta[axes[0]], delta[axes[1]] = radius * math.cos(angle), radius * math.sin(angle)
        points.append(add(center, delta))
    return points


def box(lo, hi):
    points = [[x, y, z] for x in (lo[0], hi[0]) for y in (lo[1], hi[1]) for z in (lo[2], hi[2])]
    return [[a, b] for i, a in enumerate(points) for b in points[i+1:] if sum(x != y for x, y in zip(a, b)) == 1]


def panel(title, paths, view="axon", labels=(), **kwargs):
    return dict(title=title, paths=paths, view=view, labels=labels, **kwargs)


def chart_text(x, y, value, size=12, color=INK, weight=400, mono=False, anchor="start"):
    face = "DejaVu Sans Mono" if mono else "DejaVu Sans"
    return (
        f'<text x="{x:.2f}" y="{y:.2f}" font-family="{face}" font-size="{size}" '
        f'font-weight="{weight}" fill="{color}" text-anchor="{anchor}">{escape(str(value))}</text>'
    )


def bounds(p):
    pts = [project(v, p["view"]) for line in p["paths"] for v in line["points"]]
    pts.extend(project(v, p["view"]) for v, _, _ in p["labels"])
    if not pts:
        return (-.5, -.5, .5, .5)
    xs, ys = zip(*pts)
    return min(xs), min(ys), max(xs), max(ys)


def dimensions(p, rect):
    xmin, ymin, xmax, ymax = bounds(p)
    _, _, width, height = rect
    return min((width - 72) / max(xmax - xmin, 0.12), (height - 99) / max(ymax - ymin, 0.12))


def draw_panel(p, rect, shared=None):
    x, y, width, height = rect
    view = p["view"]
    xmin, ymin, xmax, ymax = bounds(p)
    scale = shared or dimensions(p, rect)
    cx, cy = x + width / 2, y + height / 2 + 10

    def transform(point):
        u, v = project(point, view)
        return cx + (u - (xmin + xmax) / 2) * scale, cy - (v - (ymin + ymax) / 2) * scale

    body = [f'<rect x="{x}" y="{y}" width="{width}" height="{height}" rx="9" fill="{PAPER}" stroke="#cbd8d3"/>']
    body.append(chart_text(x + 15, y + 24, p["title"], 14, INK, 700))
    lens = p.get("axes", VIEWS[view])
    body.append(chart_text(x + 15, y + 43, lens, 9, MUTED, mono=True))
    if p.get("screenshot"):
        href = b64encode((ROOT / p["screenshot"]).read_bytes()).decode("ascii")
        body.append(
            f'<image x="{x+16}" y="{y+52}" width="{width-32}" height="{height-68}" '
            f'preserveAspectRatio="xMidYMid meet" xlink:href="data:image/png;base64,{href}"/>'
        )
        return "".join(body)
    if not p["paths"]:
        body.append(chart_text(cx, cy, "SOURCE SECTION UNAVAILABLE", 16, YELLOW, 700, anchor="middle"))
    for line in p["paths"]:
        pts = line["points"]
        if not pts:
            continue
        color = line["color"]
        if len(pts) == 1:
            u, v = transform(pts[0])
            body.append(f'<circle cx="{u:.3f}" cy="{v:.3f}" r="{line["width"] + 1.6}" fill="{color}"/>')
            continue
        pos = " ".join(f"{u:.3f},{v:.3f}" for u, v in map(transform, pts))
        tag = "polygon" if line["fill"] else "polyline"
        fill = color if line["fill"] else "none"
        body.append(f'<{tag} points="{pos}" fill="{fill}" fill-opacity=".09" stroke="{color}"{DASH.get(color, "")} stroke-width="{line["width"]}" stroke-linejoin="round"/>')
    for point, value, color in p["labels"]:
        tx, ty = transform(point)
        right = tx > cx + width * .19
        direction = -1 if right else 1
        body.append(f'<path d="M{tx:.2f},{ty:.2f} l{direction*12},-13" stroke="{color}" fill="none"/>')
        body.append(chart_text(tx + direction * 14, ty - 15, value, 10, color, 650, anchor="end" if right else "start"))
    possible = [100, 50, 20, 10] if view == "display" else [4, 2, 1, .5, .25, .1, .05, .01]
    length = next((n for n in possible if n * scale <= 97), possible[-1])
    sx, sy = x + 15, y + height - 22
    end = sx + scale * length
    body.append(f'<path d="M{sx},{sy-4}v8 M{sx},{sy}H{end:.2f} M{end:.2f},{sy-4}v8" stroke="{INK}" fill="none"/>')
    body.append(chart_text(end + 8, sy + 4, f"{length:g} {'screen u' if view == 'display' else p.get('units','extent')}", 10, MUTED, mono=True))
    return "".join(body)


def layout(item):
    n = len(item["panels"])
    if n == 1:
        return [(42, 126, 1120, 526)]
    if n == 2:
        return [(42, 126, 550, 526), (612, 126, 550, 526)]
    return [(42 + i % 2 * 570, 126 + i // 2 * 268, 550, 252) for i in range(n)]


def svg(item):
    out = ['<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="1204" height="850" viewBox="0 0 1204 850">']
    out.append(f'<title>{escape(item["id"]+" · "+item["title"])}</title><desc>{escape(item["finding"])}</desc>')
    out.append(f'<rect width="1204" height="850" fill="{BASE}"/><path d="M0,2H1204" stroke="{TEAL}" stroke-width="4"/>')
    out.append(chart_text(42, 31, f'MACHINE ATLAS  /  CR-119  /  {item["family"].upper()}', 12, TEAL, 700, mono=True))
    out.append(chart_text(42, 76, item["title"], 32, INK, 700))
    out.append(chart_text(1162, 76, item["id"], 33, TEAL, 700, mono=True, anchor="end"))
    out.append(chart_text(42, 105, item["pose"], 13, MUTED))
    rects = layout(item)
    scales = {
        key: min(dimensions(panel, r) for panel, r in zip(item["panels"], rects) if panel.get("scale") == key)
        for key in {p.get("scale") for p in item["panels"]} - {None}
    }
    out.extend(draw_panel(p, r, scales.get(p.get("scale"))) for p, r in zip(item["panels"], rects))
    out.append(chart_text(42, 681, "NOTICINGMENTING", 12, YELLOW if item["yellow"] else TEAL, 700, mono=True))
    for i, line in enumerate(textwrap.wrap(item["finding"], width=135)[:3]):
        out.append(chart_text(42, 703 + i * 16, line, 13, INK))
    for i, line in enumerate(textwrap.wrap(item["office"], width=158)[:2]):
        out.append(chart_text(42, 760 + i * 14, line, 11, MUTED))
    out.append(f'<path d="M42,796H1162" stroke="#cbd8d3"/>')
    legend = [(TEAL, "REGISTERED SOURCE"), (AMBER, "PREPARED COMPARISON"), (ROSE, "ADVERSE / LIMIT"), (YELLOW, "YELLOW JOINT")]
    for i, (color, title) in enumerate(legend):
        x = 42 + i * 169
        out.append(f'<path d="M{x},816h18" stroke="{color}" stroke-width="3"{DASH.get(color, "")}/>')
        out.append(chart_text(x + 23, 820, title, 9, color, 700, mono=True))
    source = item["source"][0]
    url = source if source.startswith("https://") else f"{REPO}/blob/{REVISION}/{source}"
    out.append(f'<a xlink:href="{escape(url, quote=True)}">{chart_text(1162,820,"SOURCE · "+item.get("revision",REVISION[:8]),10,TEAL,700,mono=True,anchor="end")}</a>')
    out.append("</svg>")
    return "\n".join(out) + "\n"


def gallery(items):
    figures = []
    groups = []
    for item in items:
        ident, title = item["id"], item["title"]
        figures.append(
            f'<article id="{ident}"><a href="plates/{ident}.svg"><img loading="lazy" src="plates/{ident}.png" alt="{escape(title)}"></a>'
            f'<h2>{ident} · {escape(title)}</h2><p>{escape(item["finding"])}</p>'
            f'<p class="formats"><a href="plates/{ident}.svg">Vector SVG</a> <a href="plates/{ident}.png">PNG</a></p></article>'
        )
        if ident.endswith("01"):
            groups.append(f'<a href="#{ident}">{escape(item["family"])}</a>')
    pdf_link = '<a href="atlas.pdf">Print Atlas PDF</a> · ' if len(items) == 48 else ""
    (HERE / "index.html").write_text(f"""<!doctype html>
<html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>CR-119 · Machine Atlas</title>
<style>
*{{box-sizing:border-box}}body{{margin:0;color:{INK};background:{BASE};font:16px/1.55 system-ui,sans-serif}}
header{{border-top:5px solid {TEAL};padding:48px max(5vw,18px) 22px}}h1{{font-size:clamp(2rem,5vw,4rem);line-height:1.02;margin:12px 0 16px}}
.kicker{{font:600 13px monospace;letter-spacing:.08em;color:{TEAL}}}p{{max-width:75ch}}a{{color:#0a5b60;text-underline-offset:3px}}
nav{{display:flex;flex-wrap:wrap;gap:10px 18px;margin-top:20px}}main{{padding:10px max(5vw,18px) 48px;display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,390px),1fr));gap:18px}}
article{{background:{PAPER};border:1px solid #cbd8d3;border-radius:9px;overflow:hidden}}img{{width:100%;height:auto;display:block}}h2{{font-size:1.08rem;margin:12px 16px 0}}article p{{margin:8px 16px 14px}}.formats{{font-size:.9rem;display:flex;gap:16px}}
</style>
<header><div class="kicker">BILL GREEN THE TWENTIETH · CR-119</div><h1>The Machine Atlas</h1>
<p>{len(items)} plates · Signed source at <code>{REVISION[:8]}</code> · Open any image to inspect its exact local evidence.</p>
<p>{pdf_link}<a href="evidence.md">Evidence and status</a> · <a href="reflections.md">Engineering Reflectioning</a></p>
<nav aria-label="Plate families">{"".join(groups)}</nav></header><main>{"".join(figures)}</main></html>
""", encoding="utf-8")


def export_images(items):
    def render(p):
        file = OUT / (p["id"] + ".svg")
        file.write_text(svg(p), encoding="utf-8")
        subprocess.run(
            ["inkscape", str(file), "--export-width=1500", f"--export-filename={file.with_suffix('.png')}"],
            check=True, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE
        )
    with ThreadPoolExecutor(max_workers=4) as executor:
        list(executor.map(render, items))


def book(items):
    from reportlab.pdfgen import canvas
    from pypdf import PdfReader, PdfWriter

    with tempfile.TemporaryDirectory() as work:
        tmp = Path(work)
        contents = tmp / "contents.pdf"
        cover = canvas.Canvas(str(contents), pagesize=(842, 595))
        cover.setTitle("CR-119 · The Machine Atlas")
        cover.setFillColor(TEAL)
        cover.rect(0, 590, 842, 5, fill=1, stroke=0)
        cover.setFont("Helvetica-Bold", 27)
        cover.drawString(42, 543, "The Machine Atlas")
        cover.setFont("Helvetica", 12)
        cover.drawString(42, 520, f"CR-119   |   Bill Green the Twentieth   |   Signed baseline {REVISION[:8]}")
        cover.drawString(42, 499, "Contents   |   48 primary plates   |   Native extent units")
        for index, item in enumerate(items):
            col, row = divmod(index, 24)
            x, y = 42 + col * 396, 466 - row * 17
            cover.setFillColor(TEAL)
            cover.setFont("Helvetica-Bold", 10)
            cover.drawString(x, y, item["id"])
            cover.setFillColor(INK)
            cover.setFont("Helvetica", 10)
            cover.drawString(x+36, y, item["title"])
            cover.drawRightString(x+364, y, str(index+2))
        cover.save()

        def vector(item):
            file = OUT / (item["id"] + ".svg")
            path = tmp / (item["id"] + ".pdf")
            subprocess.run(["inkscape", str(file), f"--export-filename={path}"], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)
            return path

        with ThreadPoolExecutor(max_workers=4) as executor:
            pages = list(executor.map(vector, items))
        writer = PdfWriter()
        writer.append(contents)
        for i, (page, item) in enumerate(zip(pages, items), 1):
            sheet = PdfReader(page).pages[0]
            sheet.scale_to(842, 595)
            writer.add_page(sheet)
            writer.add_outline_item(f'{item["id"]} · {item["title"]}', i)
        writer.add_metadata({"/Title": "CR-119 · The Machine Atlas", "/Author": "Bill Green the Twentieth"})
        with (HERE / "atlas.pdf").open("wb") as result:
            writer.write(result)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--only", nargs="+", help="Render a coherent interim subset")
    args = parser.parse_args()
    spec = importlib.util.spec_from_file_location("plate_courses", HERE / "plate-courses.py")
    courses = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(courses)
    items = courses.plates()
    (HERE / "antecedents.json").write_text(json.dumps(courses.antecedents(), indent=2, ensure_ascii=False) + "\n")
    chosen = [x for x in items if not args.only or x["id"] in args.only]
    ids = [p["id"] for p in chosen]
    assert ids and ids == [x for x in EXPECTED if x in (args.only or EXPECTED)], ids
    OUT.mkdir(exist_ok=True)
    export_images(chosen)
    gallery(chosen)
    (HERE / "plate-index.json").write_text(json.dumps([{k:v for k,v in p.items() if k != "panels"} for p in chosen], indent=2, ensure_ascii=False) + "\n")
    if not args.only:
        book(chosen)
    print(f"Rendered {len(ids)} plates")


if __name__ == "__main__":
    main()
