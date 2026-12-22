"""Static Round ONE Head A plates for the seated PRETEND and bounded witnesses."""
import importlib.util
import json
from pathlib import Path

HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location(
    "round_one_plates", HERE.parent/"earline-head-cr168-platings/generate.py")
base=importlib.util.module_from_spec(spec)
spec.loader.exec_module(base)
INK,MUTED,TEAL,YELLOW,RED=base.INK,base.MUTED,base.TEAL,base.YELLOW,base.RED
PALE="#ccd8de"
DATA=json.loads((HERE/"evidence.json").read_text())


class Sheet(base.Sheet):
    def card(self,y,height):
        self.rectangle(18,y,354,height,"#fff",PALE,8)

    def heading(self,y,text,color=INK):
        self.text(30,y,text,16,color,680)

    def note(self,y,text):
        self.paragraph(30,y,text,40)

    def marker(self,xy,color):
        x,y=xy
        self.elements.append(f'<circle cx="{x:.2f}" cy="{y:.2f}" r="3.5" fill="{color}"/>')

    def path(self,points,color,dashed=False):
        for a,b in zip(points,points[1:]):
            self.line(*a,*b,color,dashed)

    def save(self,name):
        (HERE/name).write_text("\n".join([*self.elements,"</svg>"])+"\n")


def stage(card,top,number,title,text,color):
    card.card(top,110)
    card.heading(top+27,f"{number}  {title}",color)
    card.note(top+52,text)


def scoop():
    s=Sheet("Seated HERE · SCOOP",
            "First six stages and fixed Eye/Tip comparison in signed Y-Z section.",1103)
    s.text(22,91,"Existing ordinary Regard · bounded comparison",14,MUTED)
    descriptions=[
        ("Seated Standing","I regard from NINTH. The appointed grasp is held from Seat.",TEAL),
        ("TOUCH / SWIRL / Door","I first TOUCH. After desktop SWIRL, I separately elect Door 1 for Regarding.",TEAL),
        ("Pocketing","I would TOUCH the particular Pocket. This witness stops before preparing it.",YELLOW),
        ("Loaded Detent","I PRETEND readiness OVER ACROSS and withhold the consequential sweep.",YELLOW),
        ("SCOOP DOWN UNDER","I imagine reaching through the screen. The fitted Scoop remains unavailable.",YELLOW),
        ("Pause and Understage","I open Understage, regard the Crossing and return to the entering view.",TEAL)]
    for i,(title,text,color) in enumerate(descriptions):
        stage(s,111+i*117,i+1,title,text,color)
    s.card(817,248)
    s.heading(842,"Own Eye and standing Tip · A section",TEAL)

    def yz(p):
        return 56+100*(p[2]+3),1017-57*p[1]

    eye=DATA["scene"]["eyeToW"]["A"]
    tip=DATA["scene"]["tipRay"]["A"]
    s.path([yz(p) for p in eye],TEAL)
    s.path([yz(p) for p in tip],RED)
    for path,color in [(eye,TEAL),(tip,RED)]:
        s.marker(yz(path[0]),color)
        s.marker(yz(path[-1]),color)
    s.text(33,911,"Eye",13,TEAL)
    s.text(234,870,"finite entrance cut",13,TEAL)
    s.text(116,995,"TIP at Y .52",13,RED)
    s.text(30,1041,"Eye incidence keeps the separate Tip misses.",13,MUTED)
    s.save("seat-and-scoop.svg")


def hand_rafting():
    s=Sheet("Pointer, Wrist and Hand",
            "Detached seated archive translation and source Table, Cup and Caging stages.",1018)
    s.text(22,91,"Stages 7–10 · archive and Human appointment",14,MUTED)
    stage(s,111,7,"Wrist where Pointer was",
          "I appoint the next Wrist at the previously pointed locality. Support remains open.",YELLOW)
    s.card(230,211)
    s.heading(256,"Detached right-side A comparison",TEAL)
    pts=DATA["hand"]["translations"]["R"]["route"]["A"]
    origin=pts[0]

    def local(p):
        return 67+1150*(p[2]-origin[2]),313-1150*(p[1]-origin[1])

    s.path([local(p) for p in pts[:2]],TEAL)
    s.path([local(p) for p in pts[1:]],YELLOW,True)
    for pt,color in zip(pts,(TEAL,TEAL,YELLOW)):
        s.marker(local(pt),color)
    s.text(43,298,"Wrist",13,TEAL)
    s.text(133,354,"Prior Pointer",13,TEAL)
    s.text(238,326,"Next trial",13,YELLOW)
    s.text(30,390,"ΔA = (0, −.010, +.082)",14)
    s.text(30,415,"ΔB = (0, +.082, +.010)",14)
    stage(s,452,8,"Whole Hand around TABLE",
          "I PRETEND Fashioning. Hold Center Bar, XT or YT as separate trials.",YELLOW)
    stage(s,569,9,"One Character and FIRST Cup",
          "I regard the Letter's reserved Cage and the appointed turn at Cup through Slate.",YELLOW)
    stage(s,686,10,"Backing up through TERMS",
          "I regard the prior and next reservation. The standing COB Mark stays distinct.",YELLOW)
    s.card(810,169)
    s.heading(838,"Known geometry and reserved space",TEAL)
    s.text(30,866,"TABLE  Y 2.98 / 3.00 / 3.02 · bore .32",14)
    s.text(30,892,"I13  .48 → .52 · four ordered rim corners",14)
    s.note(923,"The archive fingertip is an indicative marker. The mechanical Wrist fit remains open.")
    s.save("hand-and-rafting.svg")


def cloth():
    s=Sheet("Sail Cloth receives the loop",
            "Ordered Stitching, two ZEROES and a separate discrete owner-local receipt.",902)
    s.text(22,91,"Stages 11–12 · proposed receiving and Return",14,MUTED)
    stage(s,111,11,"Succeeding Cloth from prior loop",
          "I PRETEND the next Cloth receiving through the preceding loop and invariant U13.",YELLOW)
    s.card(230,282)
    s.heading(255,"One invariant common Stitch",TEAL)
    y=283
    for label,note in [("Prior Stitch","Furnishes the preceding loop"),
        ("Retained loop THROUGH U13","Same history · invariant .50"),
        ("Succeeding Stitch","Takes Purchase and furnishes its opening")]:
        s.rectangle(30,y-10,330,56,"#f3f6f7",PALE,5)
        s.text(42,y+10,label,14,TEAL,690)
        s.text(42,y+33,note,13,INK)
        if y<425:
            s.line(194,y+47,194,y+60,TEAL)
        y+=72
    s.card(526,135)
    s.heading(552,"Same-occurrence support open",RED)
    s.text(30,580,"I11 HEAD UP · I16 TAIL UP FOR DOWN",13)
    s.text(30,600,"Both EYES · four Toes · Valve and Collar",13)
    s.text(30,625,f'J06 depth shortfall {DATA["J06"]["shortfall_depth"]:.9f}',14,RED)
    s.text(30,645,"Detached trial · loaded fit remains open",13,MUTED)
    stage(s,675,12,"Withhold or return",
          "I can return the Regard. Qualified RE-STEP and the next material receipt remain separate.",TEAL)
    s.note(821,"This fixture kept TURN 0 and empty File, TERM and acquired Mark.")
    s.save("sail-cloth-and-return.svg")


def ordinary():
    s=Sheet("Ordinary NINTH Return",
            "Measured desktop and phone readback of existing ordinary controls.",914)
    s.text(22,91,"Exact native build · own unfiled TURN 0",14,MUTED)
    for i,row in enumerate(DATA["ordinary"]):
        y=110+i*130
        s.card(y,116)
        width,height=row["initialBounds"]["viewport"]
        native_width=row["initialBounds"]["aperture"][2]
        opened=row["openedBounds"]["aperture"][2]
        kind={"touch":"Touch","keyboard":"Keyboard","pointer":"Pointer"}[row["input"]]
        s.heading(y+27,f"{kind}  {width} × {height}",TEAL)
        s.text(30,y+53,f'Square {native_width:g} px · Understage {opened:g} px',14)
        label="Screen ray measured · finger angle open" if row["monitorTouch"] else "First TOUCH · screen ray unavailable"
        s.text(30,y+77,label,13)
        s.text(30,y+99,f'Regard revision +{row["regardRevisionChange"]} · material TURN unchanged',13,MUTED)
    s.card(636,226)
    s.heading(663,"Camera Return and selected source",TEAL)
    s.note(693,"Understage Crossing returned exactly to NINTH. Native Return restored the camera in all four runs.")
    s.note(770,"Desktop Door 1 stayed selected until I reselected NINTH. Pointer and touch kept the seated camera.")
    s.save("ordinary.svg")


scoop()
hand_rafting()
cloth()
ordinary()
