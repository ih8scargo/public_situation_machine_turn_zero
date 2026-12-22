"""Render the CR-172 Tail B plates from the signed local evidence."""
from importlib.util import module_from_spec, spec_from_file_location
import json
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
sys.dont_write_bytecode = True
spec = spec_from_file_location("atlas_style", HERE.parent / "cr168-tail-b" / "generate.py")
style = module_from_spec(spec)
spec.loader.exec_module(style)
style.HERE = HERE
BLUE, GOLD, GRID, INK, MUTED, RUST = (
    style.BLUE, style.GOLD, style.GRID, style.INK, style.MUTED, style.RUST
)
DATA = json.loads((HERE / "evidence.json").read_text())


class Plate(style.Sheet):
    def __init__(self, code, title, subtitle, height):
        super().__init__(code, title, subtitle, height)
        self.parts[5] = self.parts[5].replace("CR-168", "CR-172")


def touch():
    touch_data = DATA["touch"]
    s = Plate("OFFSET · TAIL B", "First Touch and the OFFSET",
              "Portrait screen sample · reliable Monitor comparison", 903)
    s.rect(20,114,350,325,stroke=GRID,curve=4)

    def plane(p):
        x,y,z=p
        return 52+65*(x-1),171+54*(2.4-y)
    s.rect(52,171,260,216,"#e0eee5",BLUE,4)
    s.text(33,143,"Reliable Monitor · y=2.40 at the upper seam",13,BLUE,720)
    s.path([(52,279),(312,279)],GRID,dash="4 4")
    for row in touch_data["monitorOffers"]:
        s.dot(plane(row["A"]),GOLD if row["withinReliable"] else RUST,2.8,"#faf9f3")
    w=plane(touch_data["W"])
    s.dot(w,GOLD,4.4)
    s.text(w[0]+12,w[1]+17,"W · fixed",12,GOLD,740)
    portrait=touch_data["screen"][0]["probes"]
    for index,label,color,dx,dy in [
        (0,"Face center",BLUE,7,4),(2,"Off-center",BLUE,6,-7),(4,"Opposite",GOLD,-61,4),
        (5,"Outside",RUST,-23,-9),(6,"Landscape",MUTED,5,16)
    ]:
        p=plane(portrait[index]["reliableMonitor"]["receiverA"])
        s.dot(p,color,3.4,"#faf9f3")
        s.text(p[0]+dx,p[1]+dy,label,12,color,700)
    s.text(32,420,"Eight gold/red points are hypothetical offsets at W.",12,MUTED)

    uv=portrait[2]["reliableMonitor"]["UV"]
    s.note(461,"First Touch · capture and source face",[
        f'Off-center portrait UV ({uv[0]:.6f}, {uv[1]:.6f}).',
        "The finite NEAR pane misses that same ray.",
        "The overlay receives W’s displayed position.",
        "The native SWIRL keeps screen samples only."
    ],BLUE)
    s.note(608,"Selectioning, prospective LOCK and Return",[
        "Portrait Door tap failed after drawn SWIRL.",
        "Focus then Space delivered the Door.",
        "Mouse click and keyboard Enter also delivered",
        "in their own fresh sessions. No Confirmation."
    ],RUST)
    s.lines(22,774,[
        "Fixed Eye→W = (0,+.77,+2) in A.",
        "The measured camera ray has a different origin.",
        "Resize and return preserve the same source."
    ],13,MUTED,22)
    s.finish("touch.svg")


def halves():
    d=DATA["halves"]
    s=Plate("HALFs · TAIL B", "Two HALF relations",
            "Groundward in B · native Card section beside it", 884)
    s.rect(20,114,350,183,stroke=GRID,curve=5)
    s.text(33,139,"B +Y′ · common Groundward level",13,BLUE,700)
    yy=218
    xs=[52,188,256,324]
    s.path([(x,yy) for x in xs],BLUE,2.5)
    for x,text in zip(xs,["G","WORLD ZERO","Rim","W↓"]):
        s.dot((x,yy),BLUE,4.2)
        s.text(x,yy+25,text,12,BLUE,740,"middle")
    s.text(106,201,"ONE",13,INK,720)
    s.text(207,201,"HALF",13,GOLD,720)
    s.text(276,201,"HALF",13,GOLD,720)
    s.text(32,275,"Return runs −.50, −.50 along the same line.",13,MUTED)

    s.rect(20,319,350,254,stroke=GRID,curve=5)
    s.text(33,344,"Native Card HALF sections · Y′/Z′ cut",13,BLUE,700)

    def p(point):
        _,y,z=point
        return 310+61*(y-4.02),375+62*(z+2)
    for index, row in enumerate(d["nativeHalfSections"]):
        points=[p(point) for point in row["trace"]["B"]]
        color=BLUE if index%2==0 else GOLD
        s.path(points,color,2.2)
        s.dot(points[0],color,3)
        if index==len(d["nativeHalfSections"])-1:
            s.dot(points[-1],color,3)
    s.text(35,546,"Five native sampled .50 sections · ordered Returns.",12,MUTED)
    s.note(595,"A common material HALF still needs a joint",[
        "Both signed source courses return exactly.",
        "The radial OAG increments .50 + .50 give ONE.",
        "A shared number supplies no physical transfer.",
        "R58 local UP projects zero on Groundward."
    ],GOLD)
    s.lines(22,759,[
        "Directed C1→C2 remains an open same-mark fit.",
        "The prior .015 Needle and clearance stay separate."
    ],13,MUTED,22)
    s.finish("halves.svg")


def bar():
    d=DATA["bar"]
    s=Plate("BAR · TAIL B", "27 TO 24 remains offered",
            "Three source courses · fixed Seat throughout", 889)
    for i,(top,source,name) in enumerate([
        (113,d["fixedSIX"],"Fixed SIX · .765763209 developed"),
        (239,d["layer"],"Layering ZERO · .296177535 developed"),
        (365,d["assembly"],"Assembly Ribbon · .306476164 chords")
    ]):
        s.rect(20,top,350,107,stroke=GRID,curve=5)
        s.text(33,top+21,name,13,[BLUE,GOLD,RUST][i],740)
        lengths=source["lengths"]
        total=sum(lengths)
        ends=[42+303*sum(lengths[:n])/total for n in range(4)]
        s.path([(x,top+56) for x in ends],GRID,2.0)
        for j,x in enumerate(ends):
            s.dot((x,top+56),[BLUE,GOLD,RUST][i],3.8)
            s.text(x,top+81,str(24+j),13,INK,700,"middle")
    s.note(493,"Different sources, separate from ONE",[
        "Each 27→24 returns in its own coordinates.",
        "Occupied Station 24 remains −.15.",
        "Authored e, SPACE, I, I keep their own order."
    ],BLUE)
    s.note(615,"Three archived native phases",[
        "Prepared .20 at TURN 2.",
        "Filed .20 at TURN 3; carried fraction 0.",
        "No same-occurrence new COB mark or THUNK."
    ],RUST)
    s.lines(22,771,[
        "First qualified RE-STEP and second",
        "Confirmationing retain separate guards."
    ],13,MUTED,22)
    s.finish("bar.svg")


def footing():
    f=DATA["foothold"]
    s=Plate("FOOTING · TAIL B", "The Groundward remainder",
            "B · signed extension and finite common-center test", 874)
    s.rect(20,114,350,271,stroke=GRID,curve=5)
    s.text(32,140,"Signed W → P → Groundward section",13,BLUE,720)

    def plot(p):
        _,y,z=p
        return 65+61*(z+5.5),340-76*y
    seq=[f["W"],f["P"],f["X"]]
    s.path([plot(p) for p in seq[:2]],BLUE,2.4)
    s.path([plot(p) for p in seq[1:]],RUST,2.1,dash="4 4")
    s.path([plot([3,0,-5.5]),plot([3,0,-1])],GRID,1)
    for p,tag,dx,dy in [
        (f["W"],"W",9,4),(f["P"],"P",9,4),(f["X"],"X",-1,-11),
        ([3,0,-4.5],"Rim",9,-8),([3,0,-5.5],"World SIX",-15,20)
    ]:
        x,y=plot(p)
        s.dot((x,y),BLUE if tag in ("W","P") else RUST,3.4)
        s.text(x+dx,y+dy,tag,12,INK,720)

    s.note(404,"Groundward extension · actual P stays fixed",[
        "Forward t = 24/13 · from P back −11/13.",
        "Grounded HERE −1/65 · World SIX +63/130.",
        "Far Landinging −67/130 · HALF ±1/65.",
        "Detached +1/120 depth closes the edge miss."
    ],BLUE)
    s.note(549,"Common-aperture R12 Footing trial",[
        "Radius .75, width .16 and thickness .04.",
        "Trial 2 meets trial 1 at both segments 0.",
        "The accepted first specimen stays in place."
    ],RUST)
    s.lines(22,697,[
        "Separate Seat-to-Spiral connector:",
        "65 vertices · 64 unequal sampled intervals.",
        "Its 1.981919164 developed prefix preserves",
        "the analytic positive spiral from zero."
    ],13,MUTED,22)
    s.finish("footing.svg")


if __name__ == "__main__":
    touch()
    halves()
    bar()
    footing()
