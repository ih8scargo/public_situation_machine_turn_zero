"""Render the three comparable CR-169 9.47 Platings."""

import json
import sys
from pathlib import Path

ROOT=Path(__file__).resolve().parent
sys.path.insert(0,str(ROOT.parent/"earline-head-cr168-platings"))
from generate import INK, MUTED, RED, TEAL, YELLOW, Sheet

D=json.loads((ROOT/"footing-evidence.json").read_text())
OLD=json.loads((ROOT/"evidence.json").read_text())
SIX,SEVEN=D["rows"][5:7]
GRAY="#71858b"
OUTLINE="#bbcbce"
WHITE="#ffffff"


def sheet(title,description,height):
    s=Sheet(title,description,height)
    s.elements=[line.replace("CR-168   /","CR-169   /") for line in s.elements]
    s.text(22,91,"/06 → /07 → /06 · Head A comparison",14,MUTED)
    return s


def panel(s,y,height):
    s.rectangle(18,y,354,height,WHITE,OUTLINE,5)


def text(s,p,words,color=INK,size=13):
    s.text(*p,words,size,color,650)


def mark(s,p,color=INK,radius=3.5):
    x,y=p
    s.rectangle(x-radius,y-radius,2*radius,2*radius,color,radius=radius)


def path(s,points,color,dash=False):
    for a,b in zip(points,points[1:]):
        s.line(*a,*b,color,dash)


def end(s,filename,y):
    text(s,(22,y),"AT REST YELLOW · BEARINGING ARCHWAY S",TEAL,12)
    (ROOT/filename).write_text("\n".join([*s.elements,"</svg>"])+"\n")


plan=sheet("9.47 EX-TENTS through Door",
           "Two proper opposed plan views of all eight fixed stanchions, selected marks and repeated nearest Ring station.",
           761)
g=OLD["reciprocal"]["G"]
for panel_y,sign,title in ((110,1,"FROM ABOVE"),(365,-1,"FROM DOWN UNDER")):
    panel(plan,panel_y,239)
    text(plan,(29,panel_y+25),title)
    text(plan,(243,panel_y+25),"+X right" if sign>0 else "+X left",MUTED,12)
    def loc(p):
        return (194+sign*19*(p[0]-g[0]),panel_y+132-19*(p[2]-g[2]))
    for row,filed in zip(D["rows"],OLD["rows"]):
        paint=TEAL if row is SIX else YELLOW if row is SEVEN else GRAY
        path(plan,list(map(loc,filed["doorCorners"][:2])),paint)
        dot=loc(row["door"])
        mark(plan,dot,paint,2.2)
        if row is SIX or row is SEVEN:
            path(plan,list(map(loc,[row["mark"],row["threshold"],row["door"]])),paint)
            for p in (row["mark"],row["threshold"]):
                mark(plan,loc(p),paint,2.4)
            text(plan,(dot[0]+7,dot[1]+2),row["id"][-3:],paint,11)
    ring=[loc(item[0]) for item in D["ring"]["rises"]]
    path(plan,ring+ring[:1],GRAY)
    for xy in ring:
        mark(plan,xy,GRAY,2)
    for i,name in ((1,"02"),(2,"03")):
        xy=ring[i]
        mark(plan,xy,RED if i==2 else INK,2.8)
        if i==1:
            pos=(xy[0]+(11 if sign>0 else -27),xy[1]-3)
        else:
            pos=(xy[0]+(5 if sign>0 else -24),xy[1]+20)
        text(plan,pos,name,RED if i==2 else INK,11)
    mark(plan,loc(g),INK,3)
    text(plan,(loc(g)[0]-3,loc(g)[1]-10),"G",INK,11)
    text(plan,(29,panel_y+234),"Both Doors nearest Ring 02. Ring 03 stays.",MUTED,11)
text(plan,(22,639),"3.10 to Door + 1.37 to THREE + FIVE = 9.47",TEAL,13)
plan.paragraph(22,666,"From the Road threshold the same continuation is 7.97. The outgoing Post is tangent at the Door.")
end(plan,"footing-plan.svg",736)

seat=sheet("Seat and Groundward X",
           "Extension of W through sacral P, the Pan and three finite Groundward boundaries, with oblique stock controls and a separate native Footing comparison.",
           1065)
panel(seat,110,338)
text(seat,(28,138),"Chart A · Z–Y section · fixed Pan and stock",MUTED,12)
def side(q):
    _,y,z=q
    return (35+72*(z+5.50),378-78*y)
for name,color in (("Pan","#dfbabc"),("Seat-back","#b2bcc0"),("square Axle","#c8c3ba")):
    a,b=OLD["seat"]["stock"][name]
    x,y=side([a[0],b[1],a[2]])
    r,t=side([b[0],a[1],b[2]])
    seat.rectangle(x,y,r-x,t-y,color)
a,b=OLD["seat"]["survey"]
x,y=side([a[0],b[1],a[2]])
r,t=side([b[0],a[1],b[2]])
seat.rectangle(x,y,r-x,t-y,"#e4f2ef","#8ab2a8")
W,P,X=D["ground"]["registered"]["A"]
path(seat,list(map(side,[W,P])),INK)
path(seat,list(map(side,[P,X])),RED,True)
path(seat,list(map(side,D["u3"]["route"]["A"])),TEAL)
for q,c in ((W,INK),(P,RED),(X,RED),(D["u3"]["route"]["A"][0],TEAL),(D["u3"]["route"]["A"][1],TEAL)):
    mark(seat,side(q),c)
text(seat,(346,181),"W")
text(seat,(193,281),"P")
text(seat,(69,397),"X",RED)
text(seat,(278,251),"U3",TEAL)
for row,c in ((SIX,TEAL),(SEVEN,YELLOW)):
    pt=side(row["mark"])
    mark(seat,pt,c)
    text(seat,(pt[0]-10,pt[1]-10),row["id"][-3:],c,11)
text(seat,(172,329),"Mixing",TEAL,11)
text(seat,(30,416),"The extension cuts Pan, then clears the Mixing roof.",RED,11)
text(seat,(30,434),"Side projection. Compare finite X bounds in evidence.",MUTED,11)
panel(seat,468,122)
text(seat,(30,495),"Signed Groundward margins at X",TEAL)
text(seat,(30,520),"−1/65 FOUR and Closure SIX",RED)
text(seat,(30,542),"+63/130 World SIX · −67/130 far rim")
text(seat,(30,567),"Positive distances add to ONE.",MUTED,12)
panel(seat,610,181)
text(seat,(30,638),"Same fixed stock · first /02 outcomes",TEAL)
text(seat,(30,663),"/01-relative rotation · clears",TEAL)
text(seat,(30,687),"Absolute +Z rotation · right roof",RED)
text(seat,(30,711),"Threshold to fixed Mixing · clears",TEAL)
seat.paragraph(30,748,"Both /06 and /07 meet stock in all three comparisons.")
seat.paragraph(22,811,"Station 24 remains −.15. The fitted Valve support is open.")
panel(seat,860,159)
text(seat,(28,888),"Little ROUNDING Footing · candidate chart",TEAL)
c0,c1,*_=D["coil"]["witnesses"]
coil_side=lambda p:(61+82*p[2],992-29*p[1])
path(seat,list(map(coil_side,c0["points"])),TEAL)
path(seat,list(map(coil_side,c1["points"])),RED,True)
mark(seat,coil_side(c0["entrance"]),INK,4)
text(seat,(29,916),"CENTER",INK,10)
text(seat,(210,919),"Same XZ radius .75",TEAL,12)
text(seat,(210,943),"1 retained as candidate",TEAL,12)
text(seat,(210,968),"2 refused · stock collides",RED,12)
text(seat,(210,992),"Newest trial reaches lower",MUTED,11)
end(seat,"footing-seat.svg",1043)

harbor=sheet("Square Harbor and TERM",
             "Fixed native FOUR and separate retained TERM overlay; no Door-to-camera transform is assigned.",
             835)
harbor.rectangle(20,110,350,350,"#e5ecee",OUTLINE,8)
x,y,w,d=69,127,252,316
harbor.rectangle(x,y,w,d,"#f4faf9",TEAL,3)
old=OLD["harbor"]["source"]["four"]
pos=lambda uv:(x+uv[0]*w,y+(1-uv[1])*d)
mark(harbor,pos(old["center"]["uv"]),TEAL,5)
mark(harbor,pos(old["off_face"]["uv"]),RED,4)
text(harbor,(117,158),"Native FOUR face",TEAL,15)
text(harbor,(103,315),"R59 center remains visible",TEAL)
text(harbor,(228,263),"Exterior misses",RED,12)
text(harbor,(29,480),"Source face view · live Door/camera transform open",MUTED,12)
panel(harbor,500,281)
text(harbor,(29,528),"Exact Return · same authored occurrence",TEAL)
text(harbor,(29,555),"Before  →  /06  →  /07  →  /06  →  Return",INK,12)
harbor.paragraph(29,581,"The selected mark changes. The source FOUR and Seat-back block do not move.")
text(harbor,(29,632),"/06 mark · z−4.379",TEAL,11)
text(harbor,(206,632),"/07 mark · z−3.805",YELLOW,11)
text(harbor,(29,664),"Separate signed Garden Notes history",TEAL)
harbor.paragraph(29,693,"TURN 1 TERM 5e1cd36b → TURN 2 TERM 82f149dd. The File revision holds and the Road changes.")
text(harbor,(29,768),"Earlier Harbor replay reads TURN 1 at TURN 2.",MUTED,12)
end(harbor,"footing-harbor.svg",809)
