"""Render paired signed sections from the published JANUSITE measurements."""

import json
import sys
from html import escape
from pathlib import Path

base = Path(__file__).parent
report = json.loads((base / "meld.json").read_text())
collar = json.loads((base / "collar.json").read_text())


def reciprocal(p):
    x, y, z = p
    return x + 3, z + 5.02, 0.4 - y


def label(x, y, value, style="small"):
    return f'<text x="{x}" y="{y}" class="{style}">{escape(value)}</text>'


def trace(points, project, style, loop=False):
    points = [*points, points[0]] if loop else points
    coords = " ".join(f"{x:.3f},{y:.3f}" for x, y in map(project, points))
    return f'<polyline class="{style}" points="{coords}"/>'


def dot(point, project, style):
    x, y = project(point)
    return f'<circle cx="{x:.3f}" cy="{y:.3f}" r="4" class="{style}"/>'


def page(title, detail, content, footer, height=490):
    return f"""<svg xmlns="http://www.w3.org/2000/svg" width="960" height="{height}" viewBox="0 0 960 {height}" role="img" aria-labelledby="title description">
  <title id="title">{escape(title)}</title>
  <desc id="description">{escape(detail)}</desc>
  <style>
    text {{font-family: sans-serif; fill:#172b3d}} .title {{font-size:27px; font-weight:bold}} .heading {{font-size:18px; font-weight:bold}} .small {{font-size:14px}}
    .panel {{fill:#f7fafc; stroke:#b6c6d0}} polyline {{fill:none; stroke-width:2.4; stroke-linejoin:round}}
    .outer {{stroke:#465c73; stroke-dasharray:5 4}} .inner {{stroke:#176e88}} .six {{stroke:#8c572b; stroke-dasharray:3 4}}
    .road {{stroke:#176e88; stroke-width:3.2}} .toes {{stroke:#bb6036; stroke-dasharray:4 3}} .guide {{stroke:#7961a2}}
    .center {{fill:#176e88}} .mark {{fill:#bb6036}} .head {{fill:#0d7c65; stroke:white; stroke-width:1.2}}
  </style>
  <rect width="960" height="{height}" fill="#ffffff"/>
  {label(24,44,title,"title")}
  {label(24,74,detail)}
  {content}
  {''.join(label(24, height - 54 + 23*i,text) for i,text in enumerate(footer))}
</svg>
"""


def panel(x0, name, axis_note):
    return f'<rect x="{x0}" y="102" width="440" height="310" class="panel"/>' + label(x0+16,130,name,"heading") + label(x0+16,153,axis_note)


def footings():
    footing = report["footing"]
    mouth = footing["interfaces"][1]
    content = ""
    for x0, name, convert, axes in [(24, "A · native mouth", lambda x:x, (0,2)),
                                   (496, "B · reciprocal mouth", reciprocal, (0,1))]:
        origin = convert(footing["entry"])
        def project(p):
            q = convert(p)
            return x0 + 220 + 420*(q[axes[0]]-origin[axes[0]]), 268 - 420*(q[axes[1]]-origin[axes[1]])
        note = "X →  ·  Z ↑  ·  entry +Y" if name.startswith("A") else "X →  ·  Y ↑  ·  entry −Z"
        content += panel(x0,name,note)
        content += trace(mouth["outside"],project,"outer",True)+trace(mouth["opening"],project,"inner",True)
        content += dot(footing["entry"],project,"center")
        content += label(x0+16,377,"Blue finite mouth .30 × .20 · dashed outside .38 × .28")
        content += label(x0+16,399,"Lower and upper faces bound the .08 axial trial.")
    return page("Common Footing boundary · same finite mouth", "Prepared Ceiling → approaching Flooring, with opposed receiving normals", content,
                ["Geometric coincidence is exact in this source. Installed Door-to-mouth support and a loaded fit remain held.",
                 "Continuous straight sweep: ALONGSIDE clears its trial; the posed FROM WITHIN pair intersects."], 490)


def letters():
    s = collar["original_witness"]
    first = s["first_letter"]
    content = ""
    for x0, name, convert, axes in [(24,"A · original ROOM trial",lambda x:x,(2,1)),
                                   (496,"B · same specimen returned",reciprocal,(1,2))]:
        def plot(p):
            z = convert(p)
            baseline = convert(s["points"][0])
            return (x0 + 200 + 85*(z[axes[0]]-baseline[axes[0]]),
                    320 - (1 if name.startswith("A") else -1)*115*(z[axes[1]]-baseline[axes[1]]))
        note = "Z →  ·  Y ↑  ·  source order" if name.startswith("A") else "Y →  ·  −Z ↑  ·  reverse direction"
        content += panel(x0,name,note)
        route = s["points"]
        guide = s["guide"]
        # Show only the first letter interval to keep its upper guides and stitches inspectable.
        toes = [x["point"] for x in first["toes"]]
        top = first["top_candidate"]
        if name.startswith("B"):
            toes = list(reversed(toes))
            route = list(reversed(route[:5]))
            guide = list(reversed(guide[:5]))
        content += trace(route[:5],plot,"road")+trace(guide[:5],plot,"guide")
        content += trace(toes,plot,"toes")+trace(first["loop"],plot,"guide",True)
        content += dot(top,plot,"head")+"".join(dot(p,plot,"mark") for p in toes)
        content += label(x0+14,378,"Blue Road · dashed orange Toes · green proposed head")
        content += label(x0+14,399,"Purple guide and loop · actual head contact held")
    return page("One addressed Letter · independent line geometry", "Projected comparison of one physical-model specimen, with native length and sources retained",content,
                ["The original upper guide/loop and elected letter-top point have .32 minimum centerline gap in this specimen.",
                 "The contemporary 25 Letter intervals and the separate authored IN-Stringing-Mentings keep their own ledger."],490)


if sys.argv[1:] == ["footing"]:
    print(footings(),end="")
elif sys.argv[1:] == ["letters"]:
    print(letters(),end="")
else:
    raise SystemExit("Usage: python3 plates.py footing|letters")
