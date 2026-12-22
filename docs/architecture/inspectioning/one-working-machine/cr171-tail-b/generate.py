"""Render the CR-171 signed static plates from the numerical witness."""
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
        self.parts[5] = self.parts[5].replace("CR-168", "CR-171")


def plan():
    d = DATA["plan"]
    s = Plate("GROUNDWARD · TAIL B", "Eight offers, one locality",
              "B plan · unequal Doors and fixed 1.50 Ring", 810)
    s.rect(20,115,350,371,stroke=GRID,curve=5)

    def loc(p):
        x,y,z=p
        return 193+29*(x-3),294-29*(z+3)
    hub = loc(d["G"])
    w = loc(d["projectedW"])
    s.path([loc(p) for p in d["ringGround"]],GOLD,2,closed=True)
    for i,p in enumerate(d["feet"]):
        x,y=loc(p)
        chosen=i in (5,6)
        color=BLUE if i==5 else RUST if i==6 else MUTED
        s.path([hub,(x,y)],color,1.8 if chosen else .75,dash="" if chosen else "3 4")
        s.dot((x,y),color,3.8)
        s.text(x+.10*(x-hub[0]),y+.10*(y-hub[1])+4,f"/{i+1:02d}",12,color,740,"middle")
    for i,p in enumerate(d["ringGround"]):
        x,y=loc(p)
        s.dot((x,y),GOLD,3.1,"#faf9f3")
        if i in (1,2):
            s.text(x+7,y+4,f"{i+1:02}",12,GOLD,720)
    s.path([hub,w],GOLD,2.4)
    s.dot(hub,INK,4)
    s.dot(w,GOLD,4)
    s.text(hub[0]-16,hub[1]+9,"G",13,INK,750)
    s.text(w[0]+8,w[1]-4,"W↓",13,GOLD,750)
    x,y=loc(d["FIVE"])
    s.dot((x,y),GOLD,4.8)
    s.text(x+1,y+20,"FIVE",13,GOLD,750,"end")
    s.text(32,460,"Fixed stock · the colored rays offer /06 and /07.",12,MUTED)
    s.note(508,"Same G, distinct projected W and actual Posts",[
        "G→W↓ is TWO. W↓ to Ring 07 is .50.",
        "Both /06 and /07 favor Ring 02.",
        "Ring 03 retains its own standing rise.",
        f'Detached one-to-one total {d["sum"]:.6f}.'
    ],BLUE)
    s.note(654,"The O2 → O3 source request",[
        "Workshop O2 resolves to ROOM Letter 3.",
        "O3 and its common operative frame remain open."
    ],GOLD)
    s.finish("plan.svg")


def purchasing():
    d = DATA["purchase"]
    s = Plate("POINTER · TAIL B", "Detached DOWN Pointer",
              "B · Door /01 finite cut and signed elevation", 850)
    s.rect(20,114,350,280,stroke=GRID,curve=5)
    root = d["C"]
    offset = d["horizontal"]
    direction = [d["pointerA"][0]/offset,d["pointerA"][2]/offset]

    def elevation(p):
        return (151+265*((p[0]-root[0])*direction[0]+(p[2]-root[2])*direction[1]),
                322-255*p[1])
    c,f = map(elevation,[root,d["F"]])
    vert_at_c=elevation([root[0],0,root[2]])
    s.path([c,vert_at_c,f],GOLD,1.6,dash="4 4")
    s.path([c,f],BLUE,2.5)
    s.path([f,(f[0],151)],RUST,2.3,dash="5 4")
    for p,color,label,dx,dy in [(c,BLUE,"C · Door cut",-22,-12),(f,RUST,"F · Post foot",9,5)]:
        s.dot(p,color,4)
        s.text(p[0]+dx,p[1]+dy,label,13,color,700)
    s.text(f[0]+10,164,"UP Post",13,RUST,700)
    s.text(26,283,"DOWN .285839",13,GOLD,700)
    s.text(144,351,"Horizontal .280509",13,BLUE,700)
    s.text(32,377,"Projected cut and fixed foot; Tail lies off this plane.",12,MUTED)
    s.note(414,"Three bearing offices through the same cut",[
        f'Filed Tail {d["tailFromDown"]:.6f}° from DOWN.',
        f'Pointer {d["fromDown"]:.6f}° from DOWN.',
        f'Pointer to UP Post {d["toPost"]:.6f}°.',
        "The historical 135° LOCKING has its own axis."
    ],BLUE)
    s.note(557,"Detached alternatives · same horizontal span",[
        "Exact 45° fixes equal horizontal and DOWN.",
        f'Angle mirror {d["mirroredAngle"]["inclination"]:.6f}° from DOWN.',
        "UP sign preserves the horizontal span.",
        "The inverse restores C by reversing the vector."
    ],GOLD)
    s.lines(22,724,["FOUR × FOUR and .84 × 2.05 each stay filed.",
                        "The original finite Tail stops short of C.",
                        "The signed supported turn remains open."],13,MUTED,22)
    s.finish("purchase.svg")


def seventh():
    d = DATA["seventh"]
    s = Plate("SEVENTH · TAIL B", "Three SEVENTH intervals",
              "Layering ZERO station comparison · B", 968)
    s.rect(20,114,350,190,stroke=GRID,curve=5)
    s.text(32,140,"24 THROUGH 27 · four boundaries",13,BLUE,750)
    points = [(67+83*i,187+14*i) for i in range(4)]
    s.path(points,BLUE,2.5)
    for point,row in zip(points,d["stations"]):
        s.dot(point,BLUE,4)
        s.text(point[0],point[1]-13,f'/{row["station"]}',13,BLUE,750,"middle")
    s.text(32,263,f'Three chords total {d["chordSum"]:.6f} EX-TENT.',13,BLUE,700)
    s.text(32,283,"Native occupied Station 24 stays −.15.",13,RUST,750)
    s.note(323,"Separate Detent records and phase conditions",[
        "NAV endpoint · lone completed-motion THUNK.",
        "Drawer · one 180° CH/COB mechanical hold.",
        "One alone, timing mismatch, reversal and",
        "withholding supply no joint paired receipt."
    ],BLUE)
    s.note(470,"SEVENTH readback and fixed SIX",[
        "Historical SEVENTH 35.264389683°.",
        "Its 45° departure is −9.735610317°.",
        "Cage common point and mounted SEAM are open.",
        "Tone and operative paired closure · YELLOW."
    ],RUST)
    s.note(617,"The prospective OAG test and the actual stock",[
        "Gauge ray crosses .066900188 of Seat-back.",
        "Extended stage hit is outside its ordered face.",
        "R59 FOUR center is independently available.",
        "Physical COB mark and common purchase held."
    ],GOLD)
    s.lines(22,781,["PRETEND yields a reversible proposal.",
                        "A qualified Human RE-STEP is a separate act.",
                        "Two authored TURNs keep their own occasions."],13,MUTED,22)
    s.finish("seventh.svg")


def ninth():
    d = DATA["ninth"]
    s = Plate("NINTH · TAIL B", "The fixed NINTH Return",
              "B · two surveyed Bearings versus the same SEAM", 873)
    s.rect(20,114,350,253,stroke=GRID,curve=5)

    def plan(p):
        x,y,z=p
        return 210+34*(x-3),231-29*(z+3)
    o = plan(d["eye"])
    s.path([plan(p) for p in d["S_E_A_M"]],GOLD,3)
    s.text(205,157,"SEAM plan · Y = 2.40",13,GOLD,700)
    for index, row in enumerate(d["fixedOriginTrials"][:2]):
        target=plan(row["monitorPlaneA"])
        stroke=[BLUE,RUST][index]
        s.path([target,o],stroke,2,dash="5 4")
        s.path([o,(2*o[0]-target[0],2*o[1]-target[1])],stroke,1.4)
        s.dot(target,stroke,3.8,"#faf9f3")
        s.text(target[0]-10,target[1]-9,row["id"][-3:],12,stroke,750)
    s.dot(o,INK,5)
    s.text(o[0]+7,o[1]+16,"S · Eye",13,INK,750)
    s.text(32,342,"Both cuts are behind the surveyed forward rays.",12,MUTED)
    s.note(389,"Fixed seated Eye · signed bearing comparison",[
        "/06 plane cut X=2.142857, Y=1.63.",
        "/07 plane cut X=−.142857, Y=1.63.",
        "Both Y readings sit .77 below the SEAM.",
        "/06 reselection restores its exact path."
    ],BLUE)
    s.note(535,"Fresh ordinary touch and keyboard",[
        "Two owner-local TURN 1 Returns and reloads.",
        "The native camera holds as WEDGING changes.",
        "R59 FOUR is available; passage is refused.",
        "366 px portrait square sits above the view."
    ],GOLD)
    s.lines(22,709,["Retained earlier File/TERM read separately.",
                        "The current receipt survives the Return.",
                        "Selected Bearings preserve the same fixed stock."],13,MUTED,22)
    s.finish("ninth.svg")


if __name__ == "__main__":
    plan()
    purchasing()
    seventh()
    ninth()
