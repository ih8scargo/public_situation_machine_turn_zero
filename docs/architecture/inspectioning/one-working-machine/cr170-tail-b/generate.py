"""Render the signed CR-170 Tail B source and comparison plates."""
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
        self.parts[5] = self.parts[5].replace("CR-168", "CR-170")


def zeroes():
    d = DATA["inscription"]
    sheet = Plate("U13 · TAIL B", "Four Toe registrations",
                  "Civic B section · numeral ZEROES are appointed", 888)
    sheet.rect(20,114,350,123,stroke=GRID,curve=5)
    for index, word in enumerate(["THE", "PUBLIC", "SITUATION", "MACHINE"]):
        group = [r for r in d["catalogue"] if r["word"] == word]
        sheet.text(33,139+24*index,f'{word}  {group[0]["index"]}–{group[-1]["index"]}',14,[BLUE,GOLD,BLUE,GOLD][index],700)
        sheet.text(348,139+24*index,d["lane"][index],12,MUTED,550,"end")
    sheet.rect(20,258,350,361,stroke=GRID,curve=5)
    sheet.text(32,281,"B section: +Y′ right, −Z′ up",13,BLUE,700)

    def project(p):
        _, y, z = p
        return 190+112*(y-7.55),436+128*(z-.1)

    def plotted(p):
        x,y,z=p
        return project([x+3,z+5.02,.4-y])

    for row in d["catalogue"][9:18]:
        sheet.path([plotted(p) for p in row["centerline"]],GRID,2)
    for i,toe in enumerate(d["fourCivicToes"]):
        x,y=project(toe["B"])
        sheet.dot((x,y),[BLUE,RUST,RUST,BLUE][i],4.4,"#faf9f3")
        dx,dy=[(-45,24),(9,21),(9,19),(9,-6)][i]
        sheet.text(x+dx,y+dy,["11 lead","11 trail","16 lead","16 trail"][i],12,INK,700)
    u=project(d["U"]["B"])
    sheet.dot(u,GOLD,5)
    sheet.text(u[0]-35,u[1]-10,"U13",13,GOLD,800)
    sheet.path([project(row["B"]) for row in d["fourCivicToes"][1:3]],RUST,1.4,dash="4 4")
    sheet.lines(32,560,[
        f'Interior Toe separation: {d["separation"]:.6f} EX-TENT.',
        "The U13 glyph face sits .50 off the Cage center.",
        "This civic section preserves depth in the companion."
    ],13,MUTED,20)
    sheet.note(642,"Normalized register · two distinct midpoints",[
        "I11 and I16 centers average .52.",
        "Their starting boundaries average .50.",
        "The appointed U13 comparison center is .50.",
        "Authored 26 → 27 is order; mounted stitch is NIL."
    ],BLUE)
    sheet.finish("zeroes.svg")


def fold():
    d = DATA["fold"]
    sheet = Plate("FOLD · TAIL B", "Withhold, open, restore",
                  "Detached U13 face stock · both independent trials", 1026)
    hinge=d["hingeA"]
    origin=hinge[0]
    axis=d["axisA"]
    transverse=[0,-axis[2],axis[1]]

    def signed(p,v):
        return sum((x-y)*a for x,y,a in zip(p,origin,v))

    for i,top in enumerate([113,279,445]):
        sheet.rect(20,top,350,151,stroke=GRID,curve=5)
        choice=d["alternatives"][i]
        mode=["Withhold · both sides stay offered",
              f'Side 1 only · {choice.get("signedDegrees",0):+}° · then Return',
              f'Side 2 only · {choice.get("signedDegrees",0):+}° · then Return'][i]
        sheet.text(32,top+22,mode,13,BLUE,700)

        def draw(p):
            return (195+140*signed(p,transverse)+67*(1.1-p[0]),
                    top+125-200*signed(p,axis)-72*(1.1-p[0]))
        for j in sorted(range(2), key=lambda side: side+1 == choice.get("carried")):
            piece=d["stockA"][j]
            h=choice.get("carried")
            if h == j+1:
                sheet.path(list(map(draw,piece)),GRID,1,"none",True,dash="4 3")
                piece=choice["extremitiesA"]
            sheet.path(list(map(draw,piece)),[BLUE,GOLD][j],1.5,["#cfe5dd","#eaddbc"][j],True)
        sheet.path(list(map(draw,hinge)),INK,2.1)
        for p in hinge:
            sheet.dot(draw(p),INK,3)

    sheet.note(616,"The axis stays fixed in the detached trial",[
        "Each other side retains all four vertices.",
        "Offset axis .02 displaces hinge by .028284.",
        "Mounted wedge, thickness and travel remain open."
    ])
    sheet.note(750,"Separate native HERE / Monitor WEDGING", [
        "HERE sweep meets Seat-back at 15.154068°.",
        "Monitor sweep meets left bar at 35.059427°.",
        "Both geometric quarter-turns invert."
    ], GOLD)
    sheet.lines(22,901,[
        "Separate Axle −90° trial · Seat ONE recovered.",
        "Opposite Axle sign · 2.00 MISS and below Ground.",
        "The upward centerline enters the square Axle."
    ],13,MUTED,22)
    sheet.finish("fold.svg")


def grounding():
    d=DATA["grounding"]
    sheet=Plate("PINNING · TAIL B", "Tail to the Folder File",
                "B · authored Tail and bodily ZERO", 867)
    sheet.rect(20,114,350,260,stroke=GRID,curve=5)
    tail=d["TURNs"][1]["tail"]["charts"]["B"]
    original=d["TURNs"][1]["boundariesB"][0]

    def plot(p):
        x,y,z=p
        return (75+46*(x-6)+22*(y-2.02),319-66*(.4-z))

    sheet.text(32,139,"Signed Tail receiver · TURN 2 / Pocketing 02",13,BLUE,700)
    sheet.path(list(map(plot,[original,tail["from"]])),GRID,1.5,dash="4 4")
    sheet.path(list(map(plot,[tail["from"],tail["point"]])),BLUE,3)
    for label,p,dx,dy in [
        ("Road seed",original,-24,22),("Tail FROM",tail["from"],-34,-12),("PINNING",tail["point"],6,12)
    ]:
        x,y=plot(p)
        sheet.dot((x,y),BLUE,4)
        sheet.text(x+dx,y+dy,label,13,INK,700)
    for row,color,suffix in [(d["postComparisons"][5],RUST,"/06 Post"),(d["postComparisons"][6],GOLD,"/07 Post")]:
        x,y=plot(row["DoorB"])
        sheet.path([plot(tail["point"]),(x,y)],color,1.4,dash="5 4")
        sheet.dot((x,y),color,4)
        sheet.text(x-28,y+18,suffix,12,color,700)
    sheet.text(32,353,"Dashed distances are detached Post comparisons.",12,MUTED)
    body=d["UpperLower"]["B"]["lower"]["through_sacral"]
    sheet.rect(20,396,350,205,stroke=GRID,curve=5)
    sheet.text(32,420,"Voicing ZERO · Hip–Sacral THREE · Ground",13,BLUE,700)

    def section(p):
        _,y,z=p
        return 194+260*(y-2.02),519+62*z
    sheet.path(list(map(section,body)),BLUE,2.1)
    for label,pnt,dx,dy in [("Voicing",body[0],22,3),("Sacral",body[1],-59,5),("Groundward",body[2],12,5)]:
        x,y=section(pnt)
        sheet.dot((x,y),BLUE,4)
        sheet.text(x+dx,y+dy,label,13,INK,700)
    sheet.lines(32,573,["Folder File bound in the historical authored read.",
                        "The bodily line awaits its loaded join."],12,MUTED,19)
    sheet.note(624,"Prepared Holding · finite independent refusals",[
        "/01 Tail extension HIT · Post gap .280509.",
        "/06 and /07 extensions miss their Door faces.",
        "Sail Cloth has no mounted transfer from Valve.",
        "Teacher and Student keep separate elections."
    ],GOLD)
    sheet.finish("grounding.svg")


def harbor():
    d=DATA["harbor"]
    sheet=Plate("HARBOR · TAIL B", "Exact Harbor Return",
                "B · signed FOUR and retained File through TURN", 858)
    sheet.rect(35,119,320,320,stroke=GRID,curve=5)
    sheet.rect(89,171,174,174,"#dcece4",BLUE,curve=2)
    sheet.text(47,144,"R59 FOUR · signed face-local square inset",13,BLUE,700)

    def uv(p):
        return 89+174*p[0],345-174*p[1]
    sheet.dot(uv(d["previous"]["availableUV"]),BLUE,5)
    sheet.dot(uv(d["previous"]["off_face_UV"]),RUST,4)
    sheet.text(114,309,"Center (.5,.5)",13,BLUE,700)
    sheet.text(183,368,"Exterior U = 1.0625",13,RUST,700)
    sheet.text(47,401,"/06 prepared mark projects off the square.",13,MUTED)
    sheet.text(47,421,"The installed Door-to-Harbor map is held.",13,MUTED)
    sheet.note(459,"Two ordinary inputs · same source election",[
        "/06 → /07 → /06 · /02 control and /06.",
        "Touch 17 and keyboard 31 recovered TURN 1.",
        "Portrait square 366 × 366 px, above viewport."
    ],BLUE)
    sheet.note(581,"Separate archived File and present receipt",[
        "Retained TURN 1 read while TURN 2 stayed current.",
        "Return restored the original focus and view.",
        f'Seat-back cut {d["previous"]["backExtent"]:.9f} EX-TENT.'
    ])
    sheet.lines(22,735,["Available Regarding · material passage refused.",
                        "No election, each single side and Return stand."],13,MUTED,22)
    sheet.finish("harbor.svg")


if __name__ == "__main__":
    zeroes()
    fold()
    grounding()
    harbor()
