"""Portrait Fitmenting before and projection-only fit from measured geometry."""
import json
from pathlib import Path
from xml.sax.saxutils import escape

root = Path(__file__).resolve().parent
data = json.loads((root / "layout.json").read_text())
case = next(r["cases"]["threeShifted"] for r in data
            if r["profile"] == "refused" and r["viewport"] == [390,844])
p = case["projection"]
r = case["aperture"]
css = """
svg{background:#142b28;fill:#edf2e9;font:17px system-ui,sans-serif}
text{paint-order:stroke;stroke:#142b28;stroke-width:3px;stroke-linejoin:round}
.title{font-size:30px;font-weight:700}.head{font-size:21px;font-weight:650}
.muted{fill:#b3ccc3}.gold{fill:#f3c682}.mint{fill:#88ddc1}.rose{fill:#ffada8}
"""
body = []


def label(x,y,value,cls=""):
    body.append(f'<text x="{x}" y="{y}" class="{cls}">{escape(value)}</text>')


def polygon(points, stroke, fill, width=2, dash=""):
    coords=" ".join(f"{x:.2f},{y:.2f}" for x,y in points)
    body.append(f'<polygon points="{coords}" stroke="{stroke}" fill="{fill}" stroke-width="{width}" {dash}/>')


def box(rect, project, stroke, fill, dashed=False):
    a,b,c,d = (rect[k] for k in ("left","right","top","bottom"))
    polygon([project(p) for p in [(a,c),(b,c),(b,d),(a,d)]], stroke,fill,
            dash='stroke-dasharray="4 5"' if dashed else "")


def hull(points):
    points=sorted(set(map(tuple,points)))
    def half(seq):
        out=[]
        for p in seq:
            while len(out)>1:
                a,b=out[-2:]
                if (b[0]-a[0])*(p[1]-a[1])-(b[1]-a[1])*(p[0]-a[0])>0:
                    break
                out.pop()
            out.append(p)
        return out
    return half(points)[:-1]+half(reversed(points))[:-1]


label(36,49,"THREE · Table and SEAM · encompassing Regard","title")
label(36,80,"390 × 844 Chromium portrait · same entered native data and camera", "muted")
for panel, cid in [(0,"Before"),(650,"After")]:
    origin_x,origin_y=62+panel,161
    def xy(p): return [origin_x + .85*(p[0]-r["left"]),origin_y + .85*(p[1]-r["top"])]
    label(36+panel,124,"4395 · refused, after +48 px DOWN" if not panel else "Projection-only fit · calculated","head")
    box(r,xy,"#91a79e","#1c3531")
    if panel:
        box(p["whole_fit"]["inset"],xy,"#658783","none",True)
    for name,color,fill in [("EIGHT","#87d4c2","#183e38"),("SIX","#aacbad","#26463d"),("FOUR","#f3c682","#4d4636")]:
        polygon([xy(s) for s in hull(p[f"outlines{cid}"][name])],color,fill)
    if not panel:
        note=next(x for x in case["layout"]["signs"] if x["id"]=="shell-ninth")
        box(note,xy,"#ffada8","#50413e")
        label(100,383,"NINTH panel","rose")
        label(36,570,"19 / 19 sampled Table and SEAM points intercepted","rose")
        label(36,598,"Source contour extends 87.0 px below the square.","muted")
    else:
        x,y=xy(p["afterTable"])
        body.append(f'<circle cx="{x}" cy="{y}" r="5" fill="#f3c682"/>')
        body.append(f'<path d="M{x} {y}L{origin_x+362} 285L{origin_x+385} 285" fill="none" stroke="#f3c682" stroke-width="2"/>')
        label(origin_x+390,291,"THREE · source","gold")
        label(686,570,"12 px inner margin with the same source identity.","mint")
        label(686,598,"Illustrated OUTSIDE Sign and String stand FOR fitting.","muted")
label(36,650,"EIGHT outline · mint   /   SIX bound · pale green   /   reliable HERE FOUR · gold", "muted")
svg='\n'.join(['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1300 680" role="img" aria-labelledby="title desc">',
 '<title id="title">Encompassing Regard before and after a projected fit</title>',
 '<desc id="desc">The measured refused portrait contour protrudes below the square with the NINTH panel over the Table. The calculated common fit keeps the same geometry within an inset box, with the proposed Sign outside.</desc>',
 f'<style>{css.strip()}</style>',*body,'</svg>',''])
(root/"whole-regard.svg").write_text(svg)
