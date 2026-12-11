"""Plot the native references and the detached sample in explicitly separate charts."""
from html import escape
from json import loads
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
old = loads((ROOT.parent / "evidence/native.json").read_text())
source = loads((ROOT / "evidence/native.json").read_text())
test = loads((ROOT / "evidence/comparisons.json").read_text())

ink, ribbon, blue, light, gold, stop, violet = (
    "#304358", "#22695d", "#1e609b", "#984e20", "#886114", "#a43f50", "#6b53a3"
)
svg = ['''<svg xmlns="http://www.w3.org/2000/svg" width="1140" height="810" viewBox="0 0 1140 810" role="img" aria-labelledby="title desc">
<title id="title">The issued RIBBON and the available CUBICAL TWO</title>
<desc id="desc">A World A plan includes the Seat, issuing references, available TWO and independent Eye and Light. A separate local section shows a finite Ribbon and a historical T crossing the working SEAM.</desc>
<style>
text{font:14px system-ui,sans-serif;fill:#182f46}.title{font-weight:720;font-size:26px}
.head{font-weight:700;font-size:17px}.note{font-size:12px;fill:#526478}
.tick{font:11px monospace;fill:#66788b}.label{font-size:12px;font-weight:650;paint-order:stroke;stroke:white;stroke-width:3px}
</style>
<rect width="1140" height="810" fill="#eff4f8"/>''']


def text(x, y, label, style=""):
    svg.append(f'<text x="{x:.2f}" y="{y:.2f}" class="{style}">{escape(str(label))}</text>')


def box(x, y, w, h, fill="white"):
    svg.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="10" fill="{fill}" stroke="#ccd9e5"/>')


def line(points, color, width=2, dash=False, fill="none"):
    vertices = " ".join(f"{x:.2f},{y:.2f}" for x, y in points)
    dashed = ' stroke-dasharray="5 4"' if dash else ""
    svg.append(f'<polyline points="{vertices}" fill="{fill}" stroke="{color}" stroke-width="{width}"{dashed}/>')


def projected(points, map_point, color, width=2, dash=False, fill="none"):
    line([map_point(p) for p in points], color, width, dash, fill)


def dot(pos, color, map_point, name, dx, dy):
    x, y = map_point(pos)
    svg.append(f'<circle cx="{x:.2f}" cy="{y:.2f}" r="4" fill="{color}" stroke="white"/>')
    text(x + dx, y + dy, name, "label")


def footprint(bounds, transform, color, fill):
    (x, _, z), (xx, _, zz) = bounds
    projected([[x,0,z], [xx,0,z], [xx,0,zz], [x,0,zz], [x,0,z]], transform, color, 1, fill=fill)


def key(x, y, color, caption, dash=False):
    line([(x,y-5),(x+22,y-5)], color, 3, dash)
    text(x+31, y, caption)


text(25, 40, "The issued RIBBON and the available CUBICAL TWO", "title")
text(25, 65, "Supplemental Plate E · one apparatus, with the registered plan and detached passage shown in their own charts", "note")
box(25, 86, 610, 490)
box(654, 86, 460, 490)
text(43, 116, "World A · seated apparatus and prepared Road", "head")
text(43, 138, "Plan X/Z · signed source datums and exact tested TWO orientation", "note")
text(675, 116, "Finite BRIDGE and T · signed S-E-A-M", "head")
text(675, 138, "Detached Z/Y section at the centered crossing · native stock retained", "note")

plan = lambda p: (94 + (p[0]-1.5)*92, 491 - (p[2]+3.5)*81)
for x in range(2, 8):
    projected([[x,0,-3.5],[x,0,.35]], plan, "#e2eaf2", 1)
    tick_x, _ = plan([x,0,0])
    text(tick_x-5, 511, x, "tick")
for z in range(-3, 1):
    projected([[1.5,0,z],[7.2,0,z]], plan, "#e2eaf2", 1)
    _, tick_y = plan([0,0,z])
    text(72,tick_y+4,z,"tick")

world, eye = old["world"], source["issue"]["eyeRay"]
for name in ("cb:seat-back", "cb:seat", "cb:square-axle", "cb:monitor", "cb:glass"):
    footprint(world["stock"][name]["bounds"], plan, stop if name in ("cb:monitor","cb:glass") else ink, "#f0e3e6")
for s in old["ninth"]["supports"][:2]:
    footprint(s["bounds"], plan, violet, "#edebf7")

two = old["proposedTWO"]
projected(two["front"] + [two["front"][0]], plan, gold, 2)
projected(two["rear"] + [two["rear"][0]], plan, gold, 2, True)
for a, b in zip(two["front"],two["rear"]):
    projected([a,b],plan,gold,1)
one = old["bodyCases"][0]["proposedONE"]["corners"]
projected(one + [one[0]],plan,blue,4)
projected(old["workingSeam"], plan, ink, 1, True)
cross = old["registeredCross"]["point"]
issue = source["issue"]
projected([eye["origin"], [3,1.63,-.63]],plan,blue,2)
projected(issue["projectioningRay"]["path"],plan,light,2,True)
projected(test["issuingTrial"]["rootChord"],plan,stop,2,True)
projected(issue["opening"],plan,stop,1)
projected(source["road"]["path"],plan,ribbon,3)
projected(old["preparedPointingable"]["outComparison"],plan,violet,3)
dot(cross,violet,plan,"Two Cross datum",12,-9)
dot(eye["origin"],blue,plan,"Seat and Eye",13,17)
dot(issue["openingCenter"],stop,plan,"Reserved lip",10,-13)
dot(two["centerOfFront"],gold,plan,"Prepared receiver",14,-10)
dot(two["lowerLeftXT"],gold,plan,"XT",11,13)
text(45, 543, "The prepared Road approaches the receiver on the HERE side.", "note")

phase = test["coupon"]["phases"][3]
delta = phase["translation"]
section = lambda p:(855 + (p[2]+1)*225, 475-(p[1]-.74)*250)
for y_axis in (1.0,1.5,2.0):
    _, y_line=section([0,y_axis,0])
    line([(690,y_line),(1088,y_line)],"#e2eaf2",1)
    text(675,y_line+4,f"{y_axis:g}","tick")
sx, _ = section([0,0,-1])
line([(sx,154),(sx,476)],ink,1,True)
text(sx+9,169,"S-E-A-M z = −1","label")
projected([[0,1.5,-1.01],[0,2.0,-1.01],[0,2.0,-.99],[0,1.5,-.99],[0,1.5,-1.01]],section,stop,2,fill="#f1cad2")
projected([[0,1.75,-1.034],[0,2.0,-1.034],[0,2.0,-1.025],[0,1.75,-1.025],[0,1.75,-1.034]],section,light,2,fill="#f9ded1")
text(sx+15,196,"Monitor and Glass above the sweep","note")
for lower, upper in zip(test["coupon"]["sections"],test["coupon"]["sections"][1:]):
    perimeter = [lower[0],upper[0],upper[3],lower[3],lower[0]]
    points = [[x,y,z+delta] for x,y,z in perimeter]
    projected(points,section,ribbon,2,fill="#ccece3")
for face_group in test["distal"]["facesAtZero"]:
    group = [[x,y,z+delta] for x,y,z in face_group]
    for i in range(0,len(group),4):
        face=group[i:i+4]
        projected(face+[face[0]],section,gold,1,fill="#dbb67b")
projected(phase["path"],section,ribbon,2)
dot(phase["centerIncidences"][0]["point"],ribbon,section,"Ribbon center incidence",-130,24)
terminal = [x + (delta if i == 2 else 0) for i,x in enumerate(test["distal"]["couponTerminal"])]
dot(terminal,ribbon,section,"Distal T contact",15,26)
text(675, 520, "Through · whole-stock signed interval −.403764 … +.403764", "note")
text(675, 542, "Reciprocal t = .889651 from the other end of the same section.", "note")

box(25, 599, 1089, 174)
key(46,633,blue,"Seated Eye and compared ONE")
key(46,663,light,"Mouth-to-Slate Projectioning Light",True)
key(46,693,stop,"Trial Mouth-to-lip link and protected stock",True)
key(46,723,violet,"Cross-centered Pointingable comparison and NINTH")
key(46,753,gold,"Available TWO boundary and historical T")
text(620,633,"Finite tests in cubic extents","head")
text(620,663,"Occupied TWO control · Monitor .007565150 · right stile .028800000")
text(620,693,"Lower RIBBON + T sweep · clear of all compared stock")
text(620,723,"Raised RIBBON · Monitor .000148535 · Glass .000066507")
text(620,753,"Issued lip trial refuses · mounted section thickness remains open")

(ROOT / "plate-e-issued-ribbon.svg").write_text("\n".join(svg + ["</svg>"]) + "\n")
