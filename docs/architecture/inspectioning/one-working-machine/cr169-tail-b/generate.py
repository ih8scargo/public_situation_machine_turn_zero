"""Generate the three linked signed CR-169 Tail B views."""
from importlib.util import module_from_spec, spec_from_file_location
import json
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
sys.dont_write_bytecode = True
spec = spec_from_file_location("first_plates", HERE.parent / "cr168-tail-b" / "generate.py")
style = module_from_spec(spec)
spec.loader.exec_module(style)
style.HERE = HERE
Sheet, project = style.Sheet, style.projection
BLUE, GOLD, GRID, INK, MUTED, RUST = (
    style.BLUE, style.GOLD, style.GRID, style.INK, style.MUTED, style.RUST
)
D = json.loads((HERE / "evidence.json").read_text())


class Plate(Sheet):
    def __init__(self, code, title, sub, height):
        super().__init__(code,title,sub,height)
        self.parts[5]=self.parts[5].replace("CR-168","CR-169")


def ground_plan():
    s=Plate("PLAN · TAIL B","EIGHT stand · ONE elected","B · survey and eight Ring rises",868)
    s.rect(20,114,350,327,"#f0f3eb",GRID,5)
    G=D["groundOriginB"]
    def plan(p):
        return (188+24*(p[0]-G[0]),264-24*(p[1]-G[1]))
    s.path([plan(x[0]) for x in D["ringB"]],GOLD,1.8,"none",True)
    for a in D["ringB"]:
        s.dot(plan(a[0]),GOLD,3.3,"#faf9f3")
    for i,row in enumerate(D["rows"]):
        x,y=plan(row["postB"][0])
        s.path([plan(G),(x,y)],GRID,1)
        s.path([plan(p) for p in row["jambB"][:2]],BLUE,2)
        s.dot((x,y),BLUE,3.4)
        s.text(x+.18*(x-188),y+.18*(y-264)+4,f"{i+1:02d}",13,INK,700,"middle")
    row=D["rows"][0]
    s.path([plan(p) for p in row["sightlineB"]],BLUE,3)
    s.path([plan(row["postB"][0]),plan(row["ringBaseB"])],RUST,2,dash="5 4")
    f=plan(D["fifth"]["B"])
    s.dot(f,GOLD,5)
    s.text(f[0]+8,f[1]-6,"FIVE",14,GOLD,700)
    s.text(31,409,"Blue · surveyed Door /01 and jamb HIT",13,BLUE,700)
    s.text(31,428,"Gold · fixed Ring and independent FIVE",13,GOLD,700)
    s.lines(20,474,["All eight Door faces join their own Post.",
                     "Their signed sightline ends on the jamb.",
                     "Table → EIGHT is FIVE EX-TENTS up.",
                     "The eight Ring rises retain separate feet."])
    s.note(569,"ROOMING/01 · first unsupported join",[
        f'Nearest Ring base is {row["firstBreakDistance"]:.6f} away.',
        f'Post at FIVE height misses by {row["independentFIVEDistance"]:.6f}.',
        "Changing ROOMING preserves the fixed FIVE."
    ])
    s.lines(20,716,["/01 offers two native Pocketing prospects.",
                    "Seven other Doors retain the survey.",
                    "The signed wrong-neighbor face refuses."])
    s.finish("ground-plan.svg")


def section():
    s=Plate("SEAT SECTION · TAIL B","FORE-oblique and Sacral","B through the same seated /01 comparison",903)
    s.rect(20,114,350,248,"#f0f3eb",GRID,5)
    fore=D["fore"]
    eye,axle=fore["eyeAxleB"]
    p=project((1,2),[0,2.02,-.3],(114,250),107)
    lo,hi=fore["panB"]
    s.path([p([0,y,z]) for y,z in [(lo[1],lo[2]),(hi[1],lo[2]),(hi[1],hi[2]),(lo[1],hi[2])]],RUST,1.7,"#ead6c9",True)
    s.path([p(v) for v in fore["u3B"]],BLUE,2.4)
    s.path([p(v) for v in fore["verticalB"]],GOLD,1.8,dash="4 3")
    s.path([p(v) for v in fore["eyeAxleB"]],RUST,1.5,dash="4 3")
    for label,color,q,dx,dy in [("Eye",RUST,eye,-38,4),("U3",BLUE,fore["u3B"][0],8,2),("Axle foot",RUST,axle,9,-10)]:
        x,y=p(q)
        s.dot((x,y),color,3)
        s.text(x+dx,y+dy,label,13,color,700)
    s.text(234,317,"Pan section",13,RUST)
    s.text(31,342,"+Y′ right · +Z′ down · separate origins",13,MUTED)
    s.lines(20,401,["U3’s finite segment clears the padded Pan.",
                    "The vertical trial and seated Eye→Axle hit.",
                    "Station 24 keeps its occupied −.15 refusal."])
    s.note(479,"Sacral THREE and two HALF ancestries",[
        "K normal → P; W → P keeps its oblique.",
        "TWO inward gives the Seat/Axle line.",
        "2.175 inward gives the Sacral depth.",
        "The Groundward offset remains .175."
    ],BLUE)
    s.note(626,"Separate stock and appointed courses",[
        ".015 padding · separate .015 Needle radius.",
        "Lower closure .04 · Pan thickness .06.",
        "Mixing .92 → Valve 1.19 → Upstanding 1.47."
    ],GOLD)
    s.lines(20,769,["Seated HALFs −Z then +X in A.",
                    "Groundward HALFs +Z in A.",
                    "R58 ±.01 UP projects zero along depth.",
                    "Registered positions supply no loaded fold."],13,MUTED)
    s.finish("seat-section.svg")


def harbor():
    s=Plate("HARBOR · TAIL B","Observationing Harbor","B · FOUR face-local inspection from NINTH",904)
    s.rect(33,122,324,324,"#edf3ed",GRID,4)
    s.rect(104,174,168,210,"#dcece4",BLUE,2)
    s.text(48,146,"Square Regarding field · signed FOUR inset",13,BLUE,700)
    u,v=D["harbor"]["availableUV"]
    center=(104+168*u,384-210*v)
    bad=D["harbor"]["off_face_UV"]
    exterior=(104+168*bad[0],384-210*bad[1])
    s.dot(center,BLUE,5)
    s.dot(exterior,RUST,4)
    s.text(122,325,"available center",13,BLUE,700)
    s.text(190,409,"exterior U = 1.0625",13,RUST,700)
    s.lines(20,480,["Same ROOMING/01 comparison as the plan.",
                    "Center U,V = (.5,.5) · finite Regard.",
                    "The Seat-back still blocks the Gauge leg."])
    s.note(559,"What the Human can RE-REGARD",[
        "Registered FOUR in either signed view.",
        "Keep fixed Perch, Eye and independent Light.",
        "The surveyed inlet retains its own address."
    ],BLUE)
    s.note(688,"Separate obstruction and return",[
        f'Seat-back chord {D["harbor"]["backExtent"]:.6f} EX-TENT.',
        "No installed pupil-to-inlet transform.",
        "Regarding Return preserves acquired Standing."
    ])
    s.lines(20,816,["Geometry inset · independent of device camera.",
                    "Source addresses and occlusion in the Return."],13,MUTED)
    s.finish("harbor-view.svg")


if __name__ == "__main__":
    ground_plan()
    section()
    harbor()
