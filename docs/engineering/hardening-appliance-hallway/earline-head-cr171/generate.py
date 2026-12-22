"""Render individual Round ONE SVGs from the signed CR-171 companion."""
import json
import sys
from pathlib import Path

DIRECTORY = Path(__file__).resolve().parent
sys.path.insert(0, str(DIRECTORY.parent / "earline-head-cr168-platings"))
from generate import Sheet, TEAL, MUTED, INK, RED, YELLOW

data = json.loads((DIRECTORY / "evidence.json").read_text())


class Plate(Sheet):
    def __init__(self, title, description, height):
        super().__init__(title, description, height)
        self.elements = [line.replace("CR-168", "CR-171") for line in self.elements]

    def dot(self, x, y, color):
        self.elements.append(f'<circle cx="{x:.2f}" cy="{y:.2f}" r="3.5" fill="{color}"/>')

    def path(self, points, color, dashed=False):
        for a,b in zip(points,points[1:]):
            self.line(*a,*b,color,dashed)

    def notes(self, lines, y):
        for title, message, color in lines:
            self.text(22,y,title,16,color,650)
            self.paragraph(22,y+25,message,41)
            y += 113

    def save(self, filename):
        (DIRECTORY / filename).write_text("\n".join([*self.elements,"</svg>"])+"\n")


def purchasing():
    p = data["pointer"]
    sheet = Plate("The /01 Purchasing Angle",
                  "Detached Tail extension and rising Post in local Door-plane coordinates.",720)
    sheet.text(22,96,"Finite Door plane · A · EX-TENTS",14,MUTED)
    scale=350
    origin=(50,344)
    anchor=p["route"]["A"][1]

    c=(origin[0]+p["run"]*scale,origin[1]-anchor[1]*scale)
    foot=origin
    sheet.line(22,344,367,344,MUTED)
    sheet.line(*c,c[0],174,MUTED,True)
    sheet.line(*foot,foot[0],145,TEAL,True)
    sheet.line(*c,*foot,TEAL)
    exact=p["exact45FixedRunPoint"]
    sheet.line(*c,foot[0],origin[1]-exact[1]*scale,YELLOW,True)
    sheet.dot(*c,TEAL)
    sheet.dot(*foot,TEAL)
    sheet.text(c[0]+11,c[1]-7,"C · extrapolated cut",14,TEAL)
    sheet.text(61,365,"F · fixed Post foot",14,TEAL)
    sheet.text(61,163,"UP along /01 Post",14,TEAL)
    sheet.text(159,294,"44.460823° from DOWN",14,INK,640)
    sheet.text(159,318,"45° leaves +.005329729",13,YELLOW)
    sheet.notes([
        ("Tail ends 1.941067286 before C",
         "The signed extension meets the finite Door. The filed Tail ends before that cut.", RED),
        ("The Pointer lies in the finite Door",
         f'Run {p["run"]:.9f}. Down {p["down"]:.9f}. Immediate UP from C misses the Post axis.',TEAL),
        ("Exact reciprocal · UP from F",
         "44.460823° from UP. The turn into the Post is 135.539177° in the detached comparison.", TEAL)
    ],400)
    sheet.save("purchasing.svg")


def seventh():
    sheet = Plate("SEVENTH and the Detents",
                  "W and K shown as separate finite lines, followed by independently sourced Detent offices.",782)
    seam=data["seventh"]
    sheet.text(22,96,"A · orthographic side registration",14,MUTED)
    for y,key,name,color in [(144,"wSeam","W · NINTH S-E-A-M",TEAL),(228,"kSeam","K · Bar and waist hinge",INK)]:
        sheet.line(28,y,362,y,color)
        sheet.text(28,y-12,name,14,color,650)
        sheet.text(28,y+22,f'X 1–5 · Y {seam[key][0][1]:.2f} · Z −1',13,MUTED)
    cut=seam["historicalFiniteCut"]["forward"]["point"]
    x=28+(cut[0]-1)*334/4
    sheet.dot(x,144,YELLOW)
    sheet.text(154,188,"Archived finite cut at X 4.181609",13,YELLOW)
    sheet.notes([
        ("Inaugural · inherited NAV endpoint", "The original appointed course and completion distance are retained by this Detent. THUNK is the historical source word.",TEAL),
        ("Drawer · separate reversible detent", "Both CH and COB slots precede full pull. A held release disengages the modeled detent.",TEAL),
        ("Pair and audio · YELLOW", "A signed common mount, two engagement contacts and same-phase audible witness are still needed.",YELLOW),
        ("Independent W folds", "HERE contacts Seat-back at 15.154068°. Monitor contacts the left cabinet bar at 35.059427°.",RED)
    ],309)
    sheet.save("seventh-detents.svg")


def regards():
    sheet=Plate("One seam, two Regards",
                "Same finite W seam at two bearings and exact Return, with a distinct Gauge comparison.",795)
    source=data["regards"]["source"]
    sheet.text(22,96,"Same origin G · signed source projection",14,MUTED)
    for y,key,title,color in [
        (141,"before","0° · entering",TEAL),(245,"across","+24° · alternate",YELLOW),
        (349,"returned","0° · exact Return",TEAL)]:
        sheet.rectangle(22,y,346,88,"#e5edf0","none",5)
        sheet.text(32,y+21,title,14,color,650)
        coords=source[key]["projection"]
        view=[(32+(p[0]-197)*1.47,y+43+(p[1]-260)*.92) for p in coords]
        sheet.path(view,color)
        for p in view:
            sheet.dot(*p,color)
    sheet.notes([
        ("Projection changes with Bearing",
         "Length 148.000000 to 138.384841 screen units. The seam and seated origin retain the same coordinates.",TEAL),
        ("Ordinary A → B → A",
         "Keyboard and touch restored the full pose and W projection at TURN 0. The browser used its own signed camera registrations.",TEAL),
        ("OAG remains separate",
         "A04 address 12 is a prospective mark. The Gauge ray meets the Table plane only behind its origin.",YELLOW)
    ],482)
    sheet.save("ninth-regards.svg")


purchasing()
seventh()
regards()
