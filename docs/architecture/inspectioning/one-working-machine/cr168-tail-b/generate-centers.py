"""Static signed sections for the continuing two-CENTERs Round ONE Return."""
from importlib.util import module_from_spec, spec_from_file_location
import json
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
sys.dont_write_bytecode = True
spec = spec_from_file_location("first_plates", HERE / "generate.py")
style = module_from_spec(spec)
spec.loader.exec_module(style)
Sheet, project = style.Sheet, style.projection
BLUE, GOLD, GRID, INK, MUTED, RUST = (
    style.BLUE, style.GOLD, style.GRID, style.INK, style.MUTED, style.RUST
)
D = json.loads((HERE / "centers-evidence.json").read_text())


def crossing():
    s = Sheet("CIRCLE / CROSSING · TAIL B","Two CENTERs and Crossing","B oblique · fixed source geometry",880)
    s.rect(20,114,350,330,"#f0f3eb",GRID,5)
    ground, bar = D["circles"]
    X = D["crossing"]
    def plot(v):
        x,y,z = v
        return 193+47*(x-6)+19*(y-2.02),335-22*(y-2.02)+54*(z-.4)
    s.path([plot(p) for p in ground["rimB"]],GOLD,2)
    s.path([plot(p) for p in X["cornersB"]],BLUE,1.2,"#dce9e1",True)
    s.path([plot(p) for p in bar["rimB"]],BLUE,2)
    s.path([plot(p) for p in X["KdiskChordB"]],RUST,2.5)
    for name,color,row in [("G",GOLD,ground),("K",BLUE,bar)]:
        x,y=plot(row["centerB"])
        s.dot((x,y),color,4.8)
        s.text(x+9,y+8,name,15,color,700)
    for key,style_color in [("down",MUTED),("across",INK)]:
        s.path([plot(p) for p in X["courses"][key]["B"]],style_color,1.2,dash="4 3")
    s.text(32,413,"Gold · Ground circle 1.50",13,GOLD,700)
    s.text(32,433,"Blue · Head–Tail circle 2.00",13,BLUE,700)
    s.lines(20,478,["Original Crossing · signed side FOUR.",
                    f'K disk cut: {X["KdiskChordLength"]:.6f} EX-TENTS.',
                    f'Crossing stays {X["groundClearance"]:.6f} above Ground.',
                    "No common finite cut through both disks."])
    s.note(588,"Distinct directed courses",[
        "S → W ends on the Crossing, t = 1.",
        "W → P is coplanar and inside the section.",
        "Their reciprocal readings preserve W."
    ],BLUE)
    s.note(721,"Installed binding remains open",[
        "Same supported receiver through both",
        "elected center phases and exact Return."
    ])
    s.finish("centers-crossing.svg")


def monitor():
    s=Sheet("MONITOR / NEAR · TAIL B","Two Monitor landmarks","B chart · signed landmarks and stock depths",819)
    s.rect(20,115,350,250,"#f0f3eb",GRID,5)
    landmark=D["landmarksB"]
    p=project((1,2),landmark["seamW"],(255,195),69)
    s.path([p(landmark["reliableHere"]),p(landmark["seamW"]),p(landmark["reliableMonitor"])],BLUE,2)
    for key,label,dx,dy in [("reliableHere","Reliable HERE",-9,-16),("seamW","W · seam",8,1),("reliableMonitor","C · Monitor FOUR",8,4)]:
        x,y=p(landmark[key])
        s.dot((x,y),BLUE)
        s.text(x+dx,y+dy,label,13,BLUE,700)
    s.text(32,348,"B side · +Y′ right, +Z′ down",13,MUTED)
    s.text(20,402,"Depth addresses in B",16,INK,700)
    for i,(label,key) in enumerate([("Slate","slate"),("Near Glass entry","near"),("Far Glass","far"),("Monitor plane","seamW")]):
        s.text(20,432+i*25,label,14,INK)
        s.text(368,432+i*25,f'y′ = {landmark[key][1]:.3f}',14,MUTED,650,"end")
    s.note(536,"Owner apertures keep their own mounts",[
        "Common ROOMING/02 patch · retained.",
        "Owner-glass misses: .023943 m, .070586 m.",
        "Chart B is an expression of the same frame."
    ])
    s.lines(20,675,["The filed ±90° hinge is through W.",
                    "W is separate from the Groundward pivot.",
                    "No recentering to erase the finite misses."],14)
    s.finish("centers-monitor.svg")


def upstanding():
    s=Sheet("GROUNDWARD ONE · TAIL B","Standing UP BY ONE","B elevation · detached rotation about +X′",840)
    data=D["one"]
    original,ground,seat=data["nativeB"]
    p=project((1,2),ground,(120,281),100)
    s.rect(20,114,350,269,"#f0f3eb",GRID,5)
    s.text(32,141,"+Y′ right · +Z′ down · 1 EX-TENT scale",13,MUTED)
    s.path([(31,281),(351,281)],GRID,1.5)
    s.path([p(seat),p(ground),p(original)],BLUE,2.2)
    s.path([p(q) for q in data["candidateTrackB"]],GOLD,2.2)
    s.path([p(ground),p(data["oppositeSignB"])],RUST,1.5,dash="4 4")
    for point,text,dx,dy in [(original,"WORLD ZERO",7,20),(seat,"Seat ONE",8,-11),(ground,"G · Axle foot",7,19)]:
        x,y=p(point)
        s.dot((x,y),BLUE)
        s.text(x+dx,y+dy,text,14,BLUE,700)
    s.text(132,363,"Opposite sign → below Ground",13,RUST)
    s.lines(20,420,["WORLD ZERO → G: 1 along −Y′.",
                    "G → Seat ONE: 1 along −Z′.",
                    "−90° about +X′ through G reaches Seat.",
                    "+90° inverse restores WORLD ZERO."])
    s.note(525,"Wrong hinge and opposite sign",[
        "The W hinge gives a different endpoint.",
        f'Its Seat error is {data["wrongHingeGap"]:.6f} EX-TENTS.',
        "The filed source keeps both hinges distinct."
    ])
    s.note(663,"First XT lineage",[
        "Seat and confirmed Pocketing are recorded.",
        "An actual Groundward fold remains NIL."
    ],GOLD)
    s.finish("centers-upstanding.svg")


def holding():
    s = Sheet("HEAD / TAIL · TAIL B","ONE movement at a time","Selection, holding and lawful acquisition",873)
    s.rect(20,118,350,110,"#f0f3eb",GRID,5)
    s.text(32,144,"ONE COB · two registered CENTER offices",14,INK,700)
    s.lines(32,171,["HEAD holds Regarding UP OVER FROM HERE.",
                    "TAIL advances DOWN UNDER FROM HERE.",
                    "Elect one. Keep the other registered."],14)
    s.note(256,"RE-CLASPING and deliberate release",[
        "Free Regard → PRETEND → Cross LOCK.",
        "90° travel · 180° historic detent.",
        "Both finite C1/C2 contacts remain unbound.",
        "Release and reacquire through their guards."
    ],BLUE)
    s.note(399,"Prospective BY ONE / acquired BY ONE",[
        "Furnished frame, elected occurrence,",
        "Ground and stock, PITTONING, securing",
        "and explicit confirmation are required.",
        "No CLICK or TURN from preview or replay."
    ],GOLD)
    s.note(542,"Ground and Ceiling stay differentiated",[
        "Footings approach in the filed comparison.",
        "An asymptote supplies no physical clearance.",
        "A Ceiling encounter is its own condition."
    ])
    s.lines(20,688,["Same Holding, source, owner, File and TERM.",
                    "On Return read C2 then C1 with inverse.",
                    "Physical passage and mounting remain open."])
    s.lines(20,784,["OAG · UP BY and OUT BY retained FOR PRETENDING."],12,MUTED)
    s.finish("centers-holding.svg")


if __name__ == "__main__":
    crossing()
    monitor()
    upstanding()
    holding()
