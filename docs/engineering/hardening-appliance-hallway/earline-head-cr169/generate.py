"""Render three directly comparable CR-169 source Platings."""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT.parent / "earline-head-cr168-platings"))
from generate import INK, MUTED, RED, TEAL, YELLOW, Sheet

D = json.loads((ROOT / "evidence.json").read_text())
WHITE, STROKE, GREY = "#fff", "#bbcbce", "#728893"
ACTIVE, OTHER = "ROOMING/02", "ROOMING/03"
ROW = next(r for r in D["rows"] if r["address"] == ACTIVE)
PEER = next(r for r in D["rows"] if r["address"] == OTHER)


def plate(title, summary, height):
    s = Sheet(title, summary, height)
    s.elements = [line.replace("CR-168   /", "CR-169   /") for line in s.elements]
    s.text(22, 91, f"{ACTIVE} · chart A · source comparison", 14, MUTED)
    return s


def label(s, p, words, color=INK, size=13):
    s.text(*p, words, size, color, 650)


def mark(s, p, color=INK, radius=3.5):
    x, y = p
    s.rectangle(x-radius, y-radius, 2*radius, 2*radius, color, radius=radius)


def panel(s, top, height):
    s.rectangle(18, top, 354, height, WHITE, STROKE, 6)


def path(s, points, color, dashed=False):
    for a,b in zip(points,points[1:]):
        s.line(*a,*b,color,dashed)


def end(s, name, pos):
    label(s, (22, pos), "AT REST YELLOW · Head A · Archway S", TEAL)
    (ROOT/name).write_text("\n".join([*s.elements,"</svg>"])+"\n")


plan = plate("EIGHT standing Roddings",
             "Rooming selection, surveyed finite Door faces, Ring rises and separate remnant to FIVE.", 711)
panel(plan, 108, 404)
loc=lambda p:(177+31*(p[0]-3), 294-31*(p[2]+3))
g=D["reciprocal"]["G"]
perim=[loc(v[0]) for v in D["ring"]["rises"]]
path(plan,perim+perim[:1],GREY)
for point in perim:
    mark(plan,point,GREY)
for item in D["rows"]:
    wet = item["address"] == ACTIVE
    trace = item["address"] == OTHER
    col=TEAL if wet else YELLOW if trace else GREY
    a,b,*_=item["doorCorners"]
    path(plan,[loc(a),loc(b)],col)
    f=item["firstUnderDoor"]
    x,y=loc(f)
    mark(plan,(x,y),col)
    label(plan,(x+7,y-8),item["address"][-2:],col,12)
    if wet or trace:
        path(plan,[loc(item["threshold"]),loc(f)],col)
        mark(plan,loc(item["threshold"]),col,2)
mark(plan,loc(g))
label(plan,(151,315),"G")
p_ring=loc(D["ring"]["rises"][ROW["nearestRingIndex"]][0])
path(plan,[loc(ROW["firstUnderDoor"]),p_ring],RED,True)
label(plan,(127,230),"Monitorward Ring",MUTED,12)
five=loc(D["fifth"]["A"])
mark(plan,five,TEAL)
label(plan,(327,235),"FIVE",TEAL,12)
path(plan,[(43,469),(43,452)],MUTED)
path(plan,[(43,469),(60,469)],MUTED)
label(plan,(34,446),"+Z",MUTED,11)
label(plan,(65,474),"+X",MUTED,11)
label(plan,(129,465),"/02 preview",TEAL)
label(plan,(235,465),"/03 comparison",YELLOW)
label(plan,(29,493),"Grey · other Posts and eight Ring stations.",MUTED,12)
label(plan,(22,548),"The joined /02 sight lands inside its own Door",TEAL)
plan.paragraph(22,574,"Forward 1.60. At the Door top the course lacks .95 of registered support to THREE.")
plan.paragraph(22,638,"Ring gap 3.212191. FIVE stays independently fixed.")
end(plan,"groundward-plan.svg",687)

seat = plate("Traversaling Seat",
             "Original fore-oblique and vertical U3 against Pan, local /02 rotated adverse, and Station 24.", 806)
panel(seat, 108, 297)
side=lambda p:(41+186*(p[2]+3.5),375-137*p[1])
for name, paint in (("Pan","#dfb6b6"),("Seat-back","#a5aeb4"),("square Axle","#ccc8bf"),
                    ("cabinet roof rear","#e8d5ae"),("cabinet roof right","#e8d5ae")):
    a,b=D["seat"]["stock"][name]
    x,y=side([a[0],b[1],a[2]])
    r,t=side([b[0],a[1],b[2]])
    seat.rectangle(x,y,r-x,t-y,paint)
u3=D["seat"]["U3"]["A"]
v=D["seat"]["vertical"]["A"]
m=D["seat"]["mixing"]["A"]
path(seat,list(map(side,u3)),TEAL)
path(seat,list(map(side,v)),RED,True)
path(seat,list(map(side,D["seat"]["eyeAxle"]["A"])),MUTED,True)
path(seat,list(map(side,m)),YELLOW)
for q,c in ((u3[0],TEAL),(u3[1],TEAL),(m[0],YELLOW),(m[1],YELLOW),(m[2],YELLOW),
            (D["seat"]["forwardPan"]["entry"],RED),(v[0],RED)):
    mark(seat,side(q),c)
label(seat,(101,144),"Eye",MUTED)
label(seat,(271,173),"U3 fore-oblique",TEAL)
label(seat,(173,175),"Vertical",RED,12)
label(seat,(64,221),"Pan",RED)
label(seat,(236,288),"U3 reaches Mixing",TEAL)
label(seat,(137,240),"Station 24",RED,12)
label(seat,(27,325),"Square Axle",MUTED,12)
label(seat,(189,369),"+Z toward fore",MUTED,12)
label(seat,(29,389),"A side projection · stock spans differ in X",MUTED,12)
panel(seat, 424, 159)
label(seat,(29,453),"Comparing the elected Door",TEAL)
seat.paragraph(29,479,"Original U3 clears the measured stock. Rotating it toward /02 hits the cabinet roof at t=.75.")
seat.paragraph(29,545,"The detached /02 threshold ray to fixed Mixing clears the same boxes.")
panel(seat,587,155)
label(seat,(29,616),"Mixing .92 → Valve 1.19 → UPSTANDING 1.47",YELLOW,12)
seat.paragraph(29,643,"Pan blocks the prepared section at y=1.04. Reverse meets y=1.10. The occupied margin is −.15.")
seat.paragraph(29,704,".015 ray padding and .015 Needle radius have distinct offices.")
end(seat,"traversaling-seat.svg",778)

h = D["harbor"]["source"]
harbor = plate("Observationing Harbor",
               "Square prepared R59 Harbor face and separately readable Seat-back, Pan and Light obstructions.", 867)
# Show the exact R59 face aspect in a square comparison field. No camera projection is inferred.
harbor.rectangle(20,110,350,350,"#e5eced",STROKE,8)
x,y,w,d=69,127,252,316
harbor.rectangle(x,y,w,d,"#f5fafa",TEAL,3)
port=lambda uv:(x+uv[0]*w,y+(1-uv[1])*d)
passp=port(h["four"]["center"]["uv"])
off=port(h["four"]["off_face"]["uv"])
mark(harbor,passp,TEAL,5)
mark(harbor,off,RED,4)
label(harbor,(105,159),"Furnished FOUR face",TEAL,15)
label(harbor,(94,319),"R59 center available",TEAL)
label(harbor,(226,260),"Exterior control",RED,12)
label(harbor,(31,482),"Native face coordinates · no fitted camera projection",MUTED,12)
panel(harbor,501,145)
label(harbor,(29,530),"Surveyed Mouthing and finite Regard",TEAL)
harbor.paragraph(29,557,"The inlet, R59 center and seated Eye have their own registrations. FOUR hits at t≈1. Exterior U=1.0625 misses.")
harbor.paragraph(29,617,"The native FOUR read holds on /03 and Return.")
panel(harbor,663,142)
label(harbor,(29,692),"Occupied and optical refusals",RED)
harbor.paragraph(29,718,"Seat-back blocks .066900 of the Gauge. Pan margin −.15. Closed Light V=1.217425 is outside.")
harbor.paragraph(29,776,"The selected Door has no filed camera handoff.")
end(harbor,"observationing-harbor.svg",842)
