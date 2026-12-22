"""Regenerate the three CR-172 inspection Platings."""
import json
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "earline-head-cr168-platings"))
from generate import Sheet, INK, MUTED, RED, TEAL, YELLOW

source = json.loads((HERE / "evidence.json").read_text())


class Plate(Sheet):
    def __init__(self, title, description, height):
        super().__init__(title, description, height)
        self.elements = [line.replace("CR-168", "CR-172") for line in self.elements]

    def dot(self, x, y, fill, radius=4):
        self.elements.append(f'<circle cx="{x:.2f}" cy="{y:.2f}" r="{radius}" fill="{fill}"/>')

    def note(self, y, title, text, color=INK):
        self.text(22,y,title,16,color,650)
        self.paragraph(22,y+26,text,41)

    def save(self, filename):
        (HERE/filename).write_text("\n".join([*self.elements, "</svg>"])+"\n")


def first_touch():
    plate=Plate("First Touch and OFFSET", "Finite Monitor UV from separate NINTH screen rays, registered COB hit and fixed Eye.",737)
    plate.text(22,96,"Registered Monitor · A · face coordinates",14,MUTED)
    left,top,size=44,136,246
    plate.rectangle(left,top,size,size,"#e1eaed",MUTED,3)
    plate.line(left,top,left+size,top,TEAL)
    plate.text(45,126,"SEVENTH S-E-A-M",13,TEAL)
    plate.text(45,404,"Ordered U +X · V down",13,MUTED)
    plate.dot(left+.5*size,top,INK)
    view=source["screen"]["views"][0]["samples"]["viewA"]
    for mark, color in zip(view[1:4],(TEAL,TEAL,RED)):
        u,v=mark["registeredMonitor"]["uv"]
        plate.dot(left+u*size,top+v*size,color,6)
    plate.text(116,199,"Off-center finite rays",13,TEAL,650)
    plate.text(286,207,"Outside U",13,RED)
    plate.note(442,"Bodily Eye to W · +21.056706°",
               "E → W is (0, +.77, +2). The ray from the browser camera is a separate optical measurement.",TEAL)
    plate.note(550,"COB selection · rendered line",
               "Mouse and portrait tap found the same COB ID. The two rays miss the finite Monitor face.",YELLOW)
    plate.note(658,"A → B → A · exact view Return",
               "An off-center ray can meet the geometric face while multiple Things await election.",TEAL)
    plate.save("first-touch.svg")


def bar():
    plate=Plate("27 TO 24 · Bar Return", "Three station measures compared to one independent Interpolationing extent.",740)
    plate.text(22,96,"EX-TENTS · comparison lengths",14,MUTED)
    left,scale=23,340
    rows=[
        ("ONE · OAG radially from FOUR to EIGHT",1,TEAL),
        ("Fixed-SIX-associated arc",source["bar"]["fixedSixAssociated"]["arc"],INK),
        ("Layering ZERO",source["bar"]["layeringZero"]["developed"],INK),
        ("Assembly Ribbon",source["bar"]["assemblyRibbon"]["developed"],INK)]
    for i,(title,length,color) in enumerate(rows):
        y=130+i*67
        plate.text(left,y,title,14,color,620)
        plate.rectangle(left,y+12,scale*length,8,color,"none",2)
        plate.text(left,y+40,f"{length:.9f}",13,MUTED)
    plate.note(425,"Exact inverse · 27 → 26 → 25 → 24",
               "The signed intervals return in their own frames. A common mounted Table receiver remains open.",TEAL)
    plate.note(532,"Prepared .20 · filed .20 · carried 0",
               "The archived fields come from different occasions. The exercised ordinary trial acquired no TURN.",YELLOW)
    plate.note(639,"ONE fixed-seat comparison",
               "At 45°, OAG radii 1, 1.50 and 2 furnish two HALF increments in the finished Table plane.",TEAL)
    plate.save("bar-return.svg")


def stock():
    plate=Plate("Occupied stock and limits", "Finite Gauge obstruction, Groundward partition and independent Footing collision.",715)
    plate.text(22,96,"Gauge origin → seated Eye · finite leg",14,MUTED)
    x0,x1,y=25,365,145
    a,b=source["stock"]["seatBack"]["forward"]["t"]
    plate.line(x0,y,x1,y,INK)
    plate.line(x0+(x1-x0)*a,y,x0+(x1-x0)*b,y,RED)
    plate.dot(x0+(x1-x0)*a,y,RED)
    plate.dot(x0+(x1-x0)*b,y,RED)
    plate.text(24,176,".066900188 oblique · .060000000 depth",14,RED,650)
    plate.text(22,223,"Groundward ONE · projected partition",14,MUTED)
    mid=x0+(x1-x0)*63/130
    plate.rectangle(x0,242,mid-x0,12,TEAL)
    plate.rectangle(mid,242,x1-mid,12,YELLOW)
    plate.text(25,278,"63/130",14,TEAL)
    plate.text(211,278,"67/130",14,YELLOW)
    plate.note(329,"Seat and Pan are fixed",
               "Station 24 retains −.15. The Gauge plane root is −12.9 on the finite-leg parameter.",RED)
    plate.note(423,"W · independently elected flap",
               "HERE contacts the Seat-back at 15.154068°. Monitor contacts stock at 35.059427°.",RED)
    plate.note(517,"Second Footing · occupied aperture",
               "Both segment-zero starts meet at the common aperture. The first specimen remains retained.",RED)
    plate.note(611,"Two independent measurements",
               "The 65 sampled emergence points and the 1/65 Groundward deficit have separate source laws.",TEAL)
    plate.save("stock-remainders.svg")


first_touch()
bar()
stock()
