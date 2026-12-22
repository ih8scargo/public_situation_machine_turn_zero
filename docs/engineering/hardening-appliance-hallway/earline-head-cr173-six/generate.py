"""Render the Head A independent Round ONE crossing and leaf comparisons."""
import importlib.util
import json
from pathlib import Path

HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location(
    "round_one_plate", HERE.parent/"earline-head-cr168-platings/generate.py")
BASE=importlib.util.module_from_spec(spec)
spec.loader.exec_module(BASE)
INK,MUTED,TEAL,YELLOW,RED=BASE.INK,BASE.MUTED,BASE.TEAL,BASE.YELLOW,BASE.RED
BORDER="#ccd8de"
DATA=json.loads((HERE/"evidence.json").read_text())
ROWS=DATA["crossings"]
MARKED=ROWS[1]


class Sheet(BASE.Sheet):
    def card(self, top, height):
        self.rectangle(18,top,354,height,"#fff",BORDER,8)

    def caption(self,y,text,color=INK):
        self.text(30,y,text,16,color,680)

    def notes(self,y,text):
        self.paragraph(30,y,text,40)

    def point(self, xy, color, outline=False):
        x,y=xy
        fill="#fff" if outline else color
        self.elements.append(f'<circle cx="{x:.2f}" cy="{y:.2f}" r="4" stroke="{color}" fill="{fill}"/>')

    def path(self,points,color,dash=False):
        for p,q in zip(points,points[1:]):
            self.line(*p,*q,color,dash)

    def save(self,name):
        (HERE/name).write_text("\n".join([*self.elements,"</svg>"])+"\n")


def crossings():
    s=Sheet("Six projected crossings", "Chart A plan of the source Civic Tunnel and repeated Layering ZERO windings.", 930)
    s.text(22,91,"Chart A · X–Z · unequal display scales",14,MUTED)
    s.card(111,432)

    def plan(p):
        return 42+44*(p[0]-1), 174-60*p[2]

    for x in (2,3,4,5,6):
        px=plan([x,0,0])[0]
        s.line(px,153,px,500,BORDER)
        s.text(px-3,525,str(x),12,MUTED)
    for z in (0,-1,-2,-3,-4,-5):
        py=plan([0,0,z])[1]
        s.line(47,py,342,py,BORDER)
        s.text(27,py+4,str(z),11,MUTED)
    s.path([plan(p) for p in DATA["coil"]],YELLOW)
    s.path([plan(p) for p in DATA["civic"]],TEAL)
    for row,label,dx,dy in [(ROWS[1],"C0",8,18),(ROWS[2],"C7 / C25",10,18)]:
        x,y=plan(row["A"][0])
        s.point((x,y),RED)
        s.text(x+dx,y+dy,label,12,RED,700)
    for row in DATA["vertexControls"][:1]:
        x,y=plan(row["A"][0])
        s.point((x,y),YELLOW,True)
        s.text(x-74,y-13,"C2 / L ends",12,YELLOW)
    s.text(343,525,"X",12,MUTED)
    s.text(28,148,"Z",12,MUTED)
    s.text(30,568,"Civic Tunnel",14,TEAL,680)
    s.text(160,568,"Layering ZERO",14,YELLOW,680)
    s.card(587,191)
    s.caption(615,"Three Civic addresses · two plan points",TEAL)
    s.notes(643,"C7 and C25 share X–Z at distinct heights. The Layering addresses recur one EX-TENT lower after 96 samples.")
    s.notes(714,"All six interior intersections are depth-separated. Open circle marks two separate vertex contacts in plan.")
    s.card(794,102)
    s.caption(822,"Marked C0 / L114",RED)
    s.text(30,850,f'X {MARKED["A"][0][0]:.2f}  ·  Z {MARKED["A"][0][2]:.9f}',14)
    s.text(30,874,"Standing FIVE and fixed SIX remain separate.",13,MUTED)
    s.save("crossings.svg")


def sections():
    s=Sheet("Signed depth sections", "Three elevation cuts with six finite-depth differences and observed reciprocal signs.", 1066)
    s.text(22,91,"Civic origin to Layering · A height / B depth",14,MUTED)
    for n,(one,two) in enumerate(zip(ROWS[::2],ROWS[1::2])):
        top=111+n*221
        s.card(top,207)
        s.caption(top+28,f'Civic {one["C"]} · Layering {one["L"]} / {two["L"]}', TEAL)
        # One scale for all three cut positions. The civic ordinate is fixed
        # at zero locally while the signed Layering offsets retain their signs.
        x0=242
        def track(shift):
            return x0+46*shift
        s.line(40,top+70,276,top+70,BORDER)
        s.line(40,top+101,276,top+101,BORDER)
        s.point((x0,top+70),TEAL)
        s.point((x0,top+101),TEAL)
        for k,row in enumerate((one,two)):
            y=top+70+k*31
            x=track(row["signedHeightA"])
            s.line(x0,y,x,y,YELLOW)
            s.point((x,y),YELLOW)
        s.text(30,top+132,f'L{one["L"]}    A {one["signedHeightA"]:+.9f}   B {one["signedDepthB"]:+.9f}',13)
        s.text(30,top+156,f'L{two["L"]}    A {two["signedHeightA"]:+.9f}   B {two["signedDepthB"]:+.9f}',13)
        first=f'{one["deltaVsHelix"]:+.9f}'
        second=f'{two["deltaVsHelix"]:+.9f}'
        s.text(30,top+183,f'FOUR + helix residuals   {first},  {second}',12,RED)
    s.card(775,246)
    s.caption(803,"Marked comparison · C0 / L114",RED)
    s.text(30,829,f'FOUR remainder  {MARKED["remainder"]:.12f}',14)
    s.text(30,853,f'Continuous helix  {DATA["helix24to27"]:.12f}',14)
    s.text(30,877,f'Sampled chords  {DATA["sampled24to27"]:.12f}',14)
    s.text(30,907,f'Signed helix residual  {MARKED["deltaVsHelix"]:+.12f}',14,RED)
    s.text(30,931,f'Circular diagnostic  {MARKED["detachedCircular"]["deltaVsHelix"]:+.12f}',14)
    s.notes(970,"No fitted 24 → 27 receiver. Whole sampled course inverse in the numerical record.")
    s.save("sections.svg")


def leaves():
    d=DATA["leaves"]
    s=Sheet("TWO leaves at SIX", "Independent W leaf comparisons with adverse stock and held common Stitch.", 1108)
    s.text(22,91,"Finite W section · signed Y–Z · from AT REST",14,MUTED)
    s.card(112,302)
    s.caption(140,"Separate elections on the same W",TEAL)

    def yz(p):
        return 201+32*(p[2]+1), 263-30*(p[1]-2.4)

    for name,color in (("HERE",TEAL),("Monitor",YELLOW)):
        row=d["comparisons"][name]
        s.path([yz(p) for p in row["arc"]],color)
        s.point(yz(row["arc"][-1]),color)
        s.point(yz(row["stock"]["point"]),RED)
    s.point(yz(d["comparisons"]["HERE"]["W"][0]),INK)
    s.text(213,258,"W",13)
    s.text(42,230,"HERE arc",13,TEAL,680)
    s.text(203,379,"Monitor arc",13,YELLOW,680)
    s.line(124,282,139,272,RED)
    s.text(143,275,"Seat-back",12,RED)
    s.line(150,331,179,331,RED)
    s.text(185,335,"Cabinet bar",12,RED)
    s.text(30,398,"Red marks first stock in each signed trial.",13,MUTED)
    s.card(428,203)
    s.caption(456,"First adverse stock",RED)
    here,monitor=[d["comparisons"][name] for name in ("HERE","Monitor")]
    s.text(30,485,f'HERE {here["angle"]:+.6f}° · Seat-back',14)
    s.text(30,510,f'Monitor {monitor["angle"]:+.6f}° · cabinet bar',14)
    s.notes(546,"Opposite held. Each returns by its own inverse. Withhold leaves both at rest.")
    s.notes(604,"At every crossing the physical fit is open.")
    s.card(647,218)
    s.caption(675,"TWO ZEROES and common Stitch",TEAL)
    s.text(30,702,"HEAD UP · I11 · first EYE",14)
    s.text(30,725,"TAIL UP FOR DOWN · I16 · second EYE",14)
    s.text(30,748,"I11 Leading/Trailing · I16 Leading/Trailing",13)
    s.notes(783,"Prior Stitch furnishes. Preceding loop stands THROUGH U13. Succeeding Stitch takes Purchase through the loop.")
    s.card(881,186)
    s.caption(909,"Seated PRETEND · existing AKIMBO",TEAL)
    s.notes(937,"Both first finite Cross trials refuse. Standing Tip Y .52 and same-source NINTH restore at TURN 0.")
    s.notes(1012,"C7 / L6 lies in the detached Monitor sweep at different angles, 26.344° / 28.587°.")
    s.save("two-leaves.svg")


crossings()
sections()
leaves()
