"""Render the independently signed Head A CR-170 source Platings."""
import json
import math
import sys
from pathlib import Path

ROOT=Path(__file__).resolve().parent
sys.path.insert(0,str(ROOT.parent/"earline-head-cr168-platings"))
from generate import INK, MUTED, RED, TEAL, YELLOW, Sheet

D=json.loads((ROOT/"evidence.json").read_text())
GRAY="#71858b"
OUTLINE="#bbcbce"


def sheet(title,description,height):
    s=Sheet(title,description,height)
    s.elements=[line.replace("CR-168   /","CR-170   /") for line in s.elements]
    s.text(22,91,"EARLINE FROM HERE · Head A · Round ONE",14,MUTED)
    return s


def panel(s,y,height):
    s.rectangle(18,y,354,height,"#ffffff",OUTLINE,5)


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


t=sheet("TWO ZEROES and U13",
        "Schematic two numeral zeroes, four unbound Toes, and the separate positive authored adjacency.", 860)
panel(t,112,152)
text(t,(29,139),"AT REST placeholders · no material addresses",TEAL)
for x,glyph,role,col in ((83,"0","HEAD",TEAL),(268,"0","TAIL",YELLOW)):
    text(t,(x,205),glyph,col,55)
    text(t,(x-5,239),role,col)
for x in (59,140,241,326):
    mark(t,(x,192),GRAY,2.8)
path(t,[(140,192),(241,192)],RED,True)
text(t,(154,176),"U13 proposed",RED,12)
text(t,(144,214),"Interior Toe pair",RED,11)
panel(t,283,164)
text(t,(29,310),"Constitutional 25 · unchanged",TEAL)
text(t,(29,339),"THE · PUBLIC · SITUATION · MACHINE")
a=38
for i,item in enumerate(D["toes"]["catalogue"]):
    x=a+i*13
    color=TEAL if i==12 else YELLOW if i in (10,15) else MUTED
    text(t,(x,369),item["letter"],color,10)
for i,l in ((2,"E3"),(7,"I8"),(12,"U13"),(17,"N18"),(22,"I23")):
    text(t,(a+i*13-5,389),l,MUTED,9)
t.paragraph(29,417,".50 U CENTER · .52 midpoint of I centers.")
panel(t,467,153)
text(t,(29,493),"Civic model · four signed Toe points",TEAL)
t.paragraph(29,521,"I11 trailing to I16 leading measures 1.094464 EX-TENTS. Both have a separate residual to U13.")
t.paragraph(29,582,"Equal screen coordinates can mask depth.")
panel(t,638,150)
text(t,(29,666),"Authored TURN 2 · 24 e → 25 SPACE → 26 I → 27 I",INK,11)
t.paragraph(29,695,"Trailing 26 pairs with Leading 27 in the signed order. These are I’s. The 0 placeholders remain unbound.")
text(t,(29,769),"Anatomical EYES and fitted common ray are open.",RED,11)
end(t,"zero-toes.svg",833)

w=sheet("Fixed WEDGING and fold",
        "Three separate same-source profiles: withheld, HERE only, and restored Monitor only.",
        841)
comp=D["fold"]["comparison"]
for idx,(k,name) in enumerate((("withheld","Withheld · neither side"),("here_only","HERE only · first side"),("monitor_only","Monitor only · after Return"))):
    top=110+idx*190
    panel(w,top,169)
    text(w,(29,top+27),name,TEAL)
    map_yz=lambda p:(163+27*(p[2]+1),top+42+27*(2.4-p[1]))
    seam=D["fold"]["seam"]["A"][0]
    mark(w,map_yz(seam))
    text(w,(177,top+45),"W seam",MUTED,11)
    c=comp[k]
    if k=="withheld":
        for r,color in ((c["here"],TEAL),(c["monitor"],YELLOW)):
            path(w,[map_yz(seam),map_yz(r["A"][3])],color)
        text(w,(177,top+76),"No election",INK)
        text(w,(177,top+103),"Both references held",MUTED,12)
    else:
        path(w,[map_yz(seam),map_yz(c["held"]["A"][3])],GRAY)
        path(w,[map_yz(seam),map_yz(c["original"]["A"][3])],TEAL,True)
        path(w,[map_yz(seam),map_yz(c["poses"]["first-stock"]["A"][3])],RED)
        mark(w,map_yz(c["first_stock"]["point"]),RED)
        text(w,(177,top+74),f'{c["first_stock"]["travel"]:.3f}° first contact',RED)
        text(w,(177,top+100),c["first_stock"]["stock"],RED,12)
        text(w,(177,top+126),"Inverse restores corners",MUTED,12)
text(w,(22,705),"Signed geometry at W closes after 90°",TEAL)
w.paragraph(22,730,"Occupied stock interrupts both motions before closure. The civic U fold axis remains unbound.")
end(w,"fold-wedging.svg",809)

r=sheet("Tail RODDING and the Posts",
        "Eight surveyed Doors, repeated Ring 02, independent finite Tail extension and supported turn refusal.",
        830)
panel(r,111,375)
g=[3,0,-3]
loc=lambda p:(177+30*(p[0]-g[0]),287-30*(p[2]-g[2]))
rings=[loc(v[0]) for v in json.loads((ROOT.parent/"earline-head-cr169/evidence.json").read_text())["ring"]["rises"]]
path(r,rings+rings[:1],GRAY)
for i,pt in enumerate(rings):
    mark(r,pt,RED if i==2 else INK if i==1 else GRAY,2.6)
text(r,(rings[1][0]+12,rings[1][1]-8),"Ring 02",INK,11)
text(r,(rings[2][0]+5,rings[2][1]+19),"03",RED,11)
for row in D["fold"]["rows"]:
    a,b,*_=row["door"]["A"]
    color=TEAL if row["id"].endswith("06") else YELLOW if row["id"].endswith("07") else MUTED
    path(r,[loc(a),loc(b)],color)
    q=loc(row["doorHit"])
    mark(r,q,color)
    text(r,(q[0]+8,q[1]+1),row["id"][-2:],color,11)
    if color in (TEAL,YELLOW):
        path(r,[q,rings[1]],color,True)
t0,t1=D["tail"]["orderedTailReturn"]["A"]
positive=D["tail"]["tailToDoorExtensions"][0]["pointA"]
path(r,list(map(loc,[t0,t1])),INK)
path(r,list(map(loc,[t1,positive])),RED,True)
mark(r,loc(t1))
mark(r,loc(positive),RED)
text(r,(230,263),"Filed Tail",INK,12)
text(r,(207,176),"Detached /01 cut",RED,12)
text(r,(28,465),"Neither /06 nor /07 meets the forward Tail.",MUTED,12)
panel(r,505,144)
text(r,(29,532),"/06 and /07 keep distinct Doors",TEAL)
r.paragraph(29,557,"Both favor Ring 02. Ring 03 remains standing. The /06 Tail cut is behind. /07 misses the finite face.")
r.paragraph(29,614,"Each surveyed Door turn still lacks support and .95 to THREE.")
panel(r,666,108)
text(r,(29,691),"/01 positive cut has its own limit",RED)
r.paragraph(29,716,"The Tail extension reaches the face at +1.941067. Vertical carry misses its Post axis by .2805.")
end(r,"tail-rodding.svg",801)
