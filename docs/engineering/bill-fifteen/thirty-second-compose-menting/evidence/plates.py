"""Render four consistent signed views from the exact native and comparison records."""
import html
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
native = json.loads((ROOT / "evidence/native.json").read_text())
check = json.loads((ROOT / "evidence/comparisons.json").read_text())
body = native["bodyCases"][0]["body"]
one = native["bodyCases"][0]["proposedONE"]
two = native["proposedTWO"]
blue, gold, teal, rose, slate, violet = "#235c98", "#8d5918", "#167267", "#a04756", "#657487", "#6a55a4"


class Plate:
    def __init__(self, title, subtitle):
        self.lines = [f'''<svg xmlns="http://www.w3.org/2000/svg" width="940" height="590" viewBox="0 0 940 590" role="img" aria-labelledby="title">
<title id="title">{html.escape(title)}</title>
<style>
text{{font:13px system-ui,sans-serif;fill:#162b43}}.title{{font-size:25px;font-weight:700}}
.meta{{fill:#536277}}.section{{font-size:16px;font-weight:650}}.tick{{font:11px monospace;fill:#647589}}
.caption{{font-size:12px;font-weight:600;paint-order:stroke;stroke:white;stroke-width:3px}}
</style>
<defs><marker id="arrow" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="6" markerHeight="6" orient="auto"><path d="M0 0L10 5L0 10Z" fill="context-stroke"/></marker></defs>
<rect width="940" height="590" fill="#f0f4f8"/>''']
        self.text(25, 39, title, "title")
        self.text(25, 63, subtitle, "meta")

    def text(self, x, y, label, style=""):
        self.lines.append(f'<text x="{x:.2f}" y="{y:.2f}" class="{style}">{html.escape(str(label))}</text>')

    def box(self, x, y, w, h, stroke="#cdd8e5", fill="white", radius=8):
        self.lines.append(f'<rect x="{x:.2f}" y="{y:.2f}" width="{w:.2f}" height="{h:.2f}" rx="{radius}" stroke="{stroke}" fill="{fill}"/>')

    def path(self, points, color, dash=False, arrow=False, fill="none", width=2):
        path = " ".join(f"{x:.2f},{y:.2f}" for x, y in points)
        trail = ' stroke-dasharray="5 4"' if dash else ""
        end = ' marker-end="url(#arrow)"' if arrow else ""
        self.lines.append(f'<polyline points="{path}" stroke="{color}" stroke-width="{width}" fill="{fill}"{trail}{end}/>')

    def dot(self, point, color):
        self.lines.append(f'<circle cx="{point[0]:.2f}" cy="{point[1]:.2f}" r="4" fill="{color}" stroke="white"/>')

    def save(self, name):
        (ROOT / "plates" / name).write_text("\n".join(self.lines + ["</svg>"]) + "\n")

    def inset(self, x, y, h, title, lines):
        self.box(x, y, 310, h)
        self.text(x+15, y+25, title, "section")
        for index, line in enumerate(lines):
            self.text(x+15, y+51+index*21, line)


def plot(plate, left, bottom, scale, u0, u1, v0, v1, axes):
    def mapped(p):
        return left+(p[axes[0]]-u0)*scale, bottom-(p[axes[1]]-v0)*scale

    for u in range(u0, u1+1):
        x = left+(u-u0)*scale
        plate.path([(x,bottom), (x,bottom-(v1-v0)*scale)], "#e1e8f0", width=1)
        plate.text(x-7, bottom+17, u, "tick")
    for v in range(v0, v1+1):
        y = bottom-(v-v0)*scale
        plate.path([(left,y), (left+(u1-u0)*scale,y)], "#e1e8f0", width=1)
        plate.text(left-19,y+4,v,"tick")
    return mapped


def curve(plate, mapping, points, color, **options):
    plate.path([mapping(point) for point in points], color, **options)


def outline(plate, mapping, bounds, axes, color):
    (left, bottom), (right, top) = [(p[axes[0]], p[axes[1]]) for p in bounds]
    corners = [(left,bottom),(right,bottom),(right,top),(left,top),(left,bottom)]
    pts = [[0,0,0] for _ in corners]
    for point, (a,b) in zip(pts,corners):
        point[axes[0]],point[axes[1]] = a,b
    curve(plate,mapping,pts,color)


def shell(plate, mapping, item, color):
    curve(plate,mapping,item["front"]+[item["front"][0]],color)
    curve(plate,mapping,item["rear"]+[item["rear"][0]],color,dash=True)
    for a,b in zip(item["front"],item["rear"]):
        curve(plate,mapping,[a,b],color,width=1)


def mark(plate, mapping, point, label, color, dx=8, dy=-10):
    x,y=mapping(point)
    plate.dot((x,y),color)
    if label:
        plate.text(x+dx,y+dy,label,"caption")


a=Plate("A · The seated Human and the ONE Aperture",
        "World A plan · +X right, +Z up · native body and source-bound opening comparisons")
a.box(25,88,548,453)
m=plot(a,100,481,73,1,7,-4,1,(0,2))
outline(a,m,native["world"]["stock"]["cb:seat"]["bounds"],(0,2),slate)
outline(a,m,native["world"]["stock"]["cb:seat-back"]["bounds"],(0,2),rose)
shell(a,m,two,gold)
curve(a,m,one["corners"]+[one["corners"][0]],blue,width=4)
curve(a,m,native["workingSeam"],slate,dash=True)
curve(a,m,[body["eye"]["origin"],check["opticalChain"]["centeredNativeEyeAtTWO"]["point"]],blue,arrow=True)
curve(a,m,native["preparedPointingable"]["outComparison"],violet,arrow=True)
for hip in body["hips"].values():
    mark(a,m,hip,None,rose)
mark(a,m,body["eye"]["origin"],"Seated Eye · hip pair below",blue,17,20)
mark(a,m,two["centerOfFront"],"TWO facing center",gold,9,-7)
mark(a,m,native["registeredCross"]["point"],"TWO Cross datum",violet,-113,-16)
mark(a,m,two["lowerLeftXT"],"XT lower-left",gold,10,15)
a.inset(599,88,154,"ONE · aperture-local front",[
    "Corners at (±.5, ±.5); n = −Z at rest",
    "Eye and sacral rays resolve the center",
    "XT/YT bodily span and Seat remain native",
    "The visible pointer is a source comparison"
])
a.inset(599,260,165,"Distinct source judgments",[
    "ONE center Z = −2.288269",
    "TWO Cross and working SEAM at Z = −1",
    "Working SEAM sits at Y = 1.1",
    "The center Eye ray misses the TWO face",
    "The operative Bobbining endpoint is open"
])
a.text(25,563,"Blue ONE is an Engineering fit comparison. Gold TWO depth is a checked receiving-side operand.","meta")
a.save("a-seated-aperture.svg")

b=Plate("B · One T specimen at the signed S-E-A-M",
        "Detached axial section · signed depth relative to Z = −1 · native specimen, no material receipt")
columns=[(0,"HERE"),(1,"First incidence"),(2,"Partial passage"),(3,"Through"),
         (4,"Trailing edge"),(5,"OVER ACROSS"),(6,"Withdrawal"),(7,"Exact Return")]
for i,(j,label) in enumerate(columns):
    row=check["crossing"]["phases"][j]
    x0=25+224*(i % 4)
    y0=89+166*(i // 4)
    b.box(x0,y0,214,155)
    b.text(x0+12,y0+24,label,"section")
    mid=x0+107
    toX=lambda z: mid+212*z
    b.path([(mid,y0+36),(mid,y0+106)],slate,dash=True,width=1)
    lo,hi=row["distances"]
    b.box(toX(lo),y0+44,toX(hi)-toX(lo),54,teal,"#d2eee8",0)
    b.path([(toX(lo),y0+66),(toX(hi),y0+66)],teal,arrow=True)
    b.path([(toX(hi),y0+86),(toX(lo),y0+86)],rose,arrow=True)
    if row["incidence"]:
        b.dot((mid,y0+65),gold)
    order=row["wholeSideOrder"]
    b.text(x0+12,y0+118,f"{lo:+.4f} … {hi:+.4f}","tick")
    b.text(x0+12,y0+139," → ".join(order) if order else "Contact / mixed side","caption")
b.box(25,425,886,108)
b.text(40,449,"Fixed source direction and reciprocal endpoint order","section")
b.text(40,473,"The forward vector stays +.085 Z. Reading the same endpoints in reverse gives −.085 Z.")
b.text(40,495,"The lower sweep clears the modeled stock. At Y = 2.4 the same specimen intersects Monitor and Glass.")
b.text(40,517,"Touch, partial and trailing-boundary states have no whole-side order. The full rear geometry returns exactly.")
b.text(25,561,"The plotted line is the registered working SEAM control. The distinct mounted ONE→Crossing joint is still open.","meta")
b.save("b-reciprocal-wedging.svg")

c=Plate("C · The T standing FOR STANDING",
        "Source-addressed draft · face-local T shape and exact World A comparison of the two anchors")
c.box(25,87,322,390)
c.text(41,113,"TWO face-local chart","section")
square=(80,162,200,200)
c.box(*square,gold,"#fbf2e4",0)
c.box(165,252,30,20,slate,"#dce7ee",0)
c.dot((180,262),slate)
c.text(194,257,"Receiver / Head","caption")
c.dot((80,362),gold)
c.text(65,387,"Lower-left XT","caption")
first=two["centerOfFront"]
def local(p):
    q=[p[i]-first[i] for i in range(3)]
    u,v,_=two["basis"]
    return 180+100*sum(x*y for x,y in zip(q,u)),262-100*sum(x*y for x,y in zip(q,v))
for face in check["placement"]["reference"]:
    c.path([local(p) for p in face+[face[0]]],teal,fill="#c7ece4",width=1)
c.text(41,428,"Same-address T mark on the prepared chart")
c.text(41,449,"Display specimen with native letter ancestry","meta")

c.box(368,87,543,390)
c.text(384,113,"World A plan of the reference and prepared faces","section")
cc=plot(c,459,414,68,3,8,-4,0,(0,2))
curve(c,cc,two["front"][:2],gold)
stage=native["preparedT"]["proposal"]["plane"]
s=stage["basis"][0]
pts=[[stage["center"][i]+sign*s[i] for i in range(3)] for sign in (-1,1)]
curve(c,cc,pts,teal)
mark(c,cc,first,"Common C · distinct Head office",slate,11,8)
mark(c,cc,check["placement"]["nativeFrom"],"Reference XT",gold,10,15)
mark(c,cc,check["placement"]["preparedFrom"],"Prepared XT",teal,14,-10)
c.text(25,518,"PRETENDING FOR PRETENDING · synthetic draft, explicit source and prepared STAGING geometry.","meta")
c.text(25,541,"PRETENDING FOR REAL · actual acquired pose awaits a qualified Phase V and its exact receipt.","meta")
c.save("c-prepared-t.svg")

d=Plate("D · EIGHT, SIX, TWO and ONE",
        "World A native enclosure and Engineering comparisons · shared metric axes, differentiated datums")
d.box(25,87,570,445)
dd=plot(d,79,478,45,0,9,-7,2,(0,2))
outline(d,dd,native["world"]["eight"],(0,2),slate)
outline(d,dd,native["world"]["six"],(0,2),teal)
shell(d,dd,two,gold)
curve(d,dd,one["corners"]+[one["corners"][0]],blue,width=4)
curve(d,dd,[[.5,0,-2.5],[8.5,0,-2.5]],slate,dash=True)
for member in native["ninth"]["supports"][:2]:
    outline(d,dd,member["bounds"],(0,2),violet)
mark(d,dd,body["eye"]["origin"],"Seated HERE",blue,-60,19)
d.inset(614,87,205,"Native boundaries",[
    "EIGHT x .5…8.5 · y 0…8 · z −6.5…1.5",
    "SIX x 1.5…7.5 · y 0…6 · z −5.5….5",
    "Shell division at z = −2.5",
    "Both stand on Ground y = 0",
    "Centers differ by 1 extent in Y",
    "Violet · mounted NINTH stiles"
])
d.inset(614,309,170,"Particular STAGING",[
    "Gold · chosen TWO front and depth",
    "Blue · ONE near the seated Eye",
    "Their frames come from separate sources",
    "The historical cutaway has its own chart",
    "Native III retains its separate entry"
])
d.text(25,562,"The candidate TWO overlaps the Monitor and NINTH right stile as an occupied-volume control.","meta")
d.save("d-enclosing-context.svg")
