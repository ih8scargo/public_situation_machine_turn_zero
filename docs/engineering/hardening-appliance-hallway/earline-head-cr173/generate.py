"""Generate three independent Round ONE Platings from the signed CR-173 companion."""
import json
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "earline-head-cr168-platings"))
from generate import Sheet, INK, MUTED, RED, TEAL, YELLOW

result = json.loads((HERE/"evidence.json").read_text())


class Plate(Sheet):
    def __init__(self,title,description,height):
        super().__init__(title,description,height)
        self.elements=[line.replace("CR-168","CR-173") for line in self.elements]

    def dot(self,x,y,color,radius=4):
        self.elements.append(f'<circle cx="{x:.2f}" cy="{y:.2f}" r="{radius}" fill="{color}"/>')

    def path(self,points,color,dashed=False):
        for a,b in zip(points,points[1:]):
            self.line(*a,*b,color,dashed)

    def note(self,y,title,value,color=INK):
        self.text(22,y,title,16,color,640)
        self.paragraph(22,y+25,value,41)

    def save(self,filename):
        (HERE/filename).write_text("\n".join([*self.elements,"</svg>"])+"\n")


def purchasing():
    p=result["purchasing"]
    plate=Plate("Purchasing FIVE", "Eight fixed survey Posts and assigned Groundward points, with the /01 plan and eight signed lowering angles.",817)
    plate.text(22,96,"Ground projection A · +X right · +Z down",13,MUTED)
    project=lambda q:(157+27*(q[0]-3),253+27*(q[2]+3))
    plate.rectangle(22,117,346,275,"#e4ecee","none",4)
    for r in p["rows"]:
        plate.dot(*project(r["surveyedPostFoot"]),INK)
        plate.dot(*project(r["pinA"]),TEAL,3)
    row=p["rows"][0]
    plan=[project(a) for a in row["postFivePinHere"]["A"]]
    plate.path(plan,YELLOW,True)
    plate.dot(*project(p["G"]),TEAL,6)
    plate.dot(*project(p["commonFive"]),YELLOW,6)
    plate.text(164,246,"G",13,TEAL,650)
    plate.text(300,312,"FIVE",13,YELLOW,650)
    plate.text(299,346,"/01 Post",13,INK)
    plate.text(22,427,"Door center → assigned Groundward point",14,INK,650)
    plate.text(22,453,"ROOMING",12,MUTED)
    plate.text(129,453,"Ring",12,MUTED)
    plate.text(214,453,"From DOWN",12,MUTED)
    for i,row in enumerate(p["rows"]):
        y=478+24*i
        plate.text(22,y,row["door"]["id"][-3:],14)
        plate.text(129,y,f'{row["pinRing"]:02}',14,TEAL)
        plate.text(214,y,f'{row["surveyDoorToPin"]["degreesFromDown"]:.6f}°',14)
    plate.note(692,"All eight proposed FIVE joins refuse",
               "The candidate lines through common FIVE miss the finite surveyed Doors. /01’s prior Tail cut retains its own course.",RED)
    plate.save("purchasing-five.svg")


def monitor():
    m=result["monitor"]["reference"]
    plate=Plate("Centered Monitor Regard", "Eight addresses on the existing Monitor rectangle and retained physical Eye, separated from apparatus Detents.",995)
    plate.text(22,96,"Civic face · Z −1.01 · U +X · V +Y",14,MUTED)
    x0,y0,w,h=54,138,280,210
    plate.rectangle(x0,y0,w,h,"#e2edec",TEAL,3)
    for r in result["monitor"]["eightFaceReferences"]:
        u,v=r["uv"]
        x,y=x0+u*w,y0+(1-v)*h
        plate.dot(x,y,TEAL)
        plate.text(x+(-17 if u==1 else 9),y+(-7 if v<1 else 20),str(r["address"]),13,TEAL,650)
    plate.dot(x0+w/2,y0+h/2,INK,6)
    plate.text(x0+w/2+13,y0+h/2-8,"Civic center",14,INK,650)
    plate.note(399,"Appointed stock W · Z −1.00",
               "The parallel civic face is .01 toward the seated Eye. Both registrations preserve the same centerward X and Y.",TEAL)
    plate.note(504,"Fixed bodily Eye · 21.056706°",
               "E → W = (0, +.77, +2). The ordinary camera and measured screen OFFSET keep separate operands.",TEAL)
    plate.note(609,"Eight boundary addresses",
               "All eight use this one finite rectangle. ONE, TWO and THREE and the layered OAG retain separate frames.",YELLOW)
    plate.note(722,"The COB always makes its Mark",
               "Standing COB (6, 4, −2). The prospective A04 Mark lies on the finished Table at Y 3.02.",TEAL)
    plate.note(824,"Centered Bar ratio 1 · ineligible",
               "At ±3 the Bar ratios match in magnitude while the signed stations and paths differ.",INK)
    plate.note(922,"Common receipt and ratio delta held",
               "Both Marks remain addressable. A carried comparison needs its own matching native Gauge record.",YELLOW)
    plate.save("monitor.svg")


def tails():
    owner=result["owners"]
    plate=Plate("Two independent Tails", "Two owner frames, reciprocal nominal Detent order, and adverse detached Tail placement at Ground.",762)
    plate.text(22,96,"Nominal calibration · developed EX-TENTS",14,MUTED)
    for y,label,slots,color,names in [
        (140,"A · furnishing",owner["detents"]["slotsA"],TEAL,["L","M","S"]),
        (224,"B · inverse regard",owner["detents"]["slotsB"],YELLOW,["S","M","L"])]:
        plate.text(22,y,label,15,color,640)
        for (a,b),name in zip(slots,names):
            x0,x1=25+134*a,25+134*b
            plate.rectangle(x0+2,y+16,x1-x0-4,21,color,"none",2)
            plate.text((x0+x1)/2-4,y+32,name,12,"#ffffff",640)
    plate.text(22,283,"L  Large     M  Medium     S  Little",13,MUTED)
    plate.note(343,"Reference A retained in its own frame",
               "I mapped the terminal direction through the separate B Table frame and returned it exactly.",TEAL)
    plate.note(449,"B detached Tail · Ground crossed",
               "At t=.266273 the transferred Tail comparison reaches Y=0. The proposed fit refuses.",RED)
    plate.note(555,"COB Tip remains UP from Table",
               "Structural Table to Tip is ONE. The finished Table gives .98. No COB–Ground contact is asserted.",TEAL)
    plate.note(661,"Hailing and Detents still separately held",
               "A signed shared occurrence and B’s own received Tail, mounted closure and audible Tone remain open.",YELLOW)
    plate.save("two-tails.svg")


purchasing()
monitor()
tails()
