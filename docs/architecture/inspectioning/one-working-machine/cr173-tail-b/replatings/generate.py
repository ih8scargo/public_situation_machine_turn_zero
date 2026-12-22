"""Read the pinned signed sources and draw Tail B's independent Round ONE SVGs."""
from html import escape
import json
from math import dist, hypot
from pathlib import Path
import subprocess

OUT = Path(__file__).resolve().parent
ATLAS = "docs/architecture/inspectioning/one-working-machine"
TAIL = "00a8539d836c1ba44e2722f273d5081287888c52"
BILL = "3a480cff26a2526cb6deb32b5799b750dbb29b98"
NATIVE = "93b55e5f68ff60c9950417eb110e2a65b72e90a0"
GOBBS = "c7c2ef80c56ed80be81990243f006cca890e868d"
HALL = "docs/engineering/hardening-appliance-hallway"


def read(rev, path):
    return json.loads(subprocess.check_output(["git", "show", f"{rev}:{path}"]))


def bpoint(a):
    x,y,z=a
    return [x+3,z+5.02,.4-y]


def apoint(b):
    x,y,z=b
    return [x-3,.4-z,y-5.02]


def add(a,b):
    return [x+y for x,y in zip(a,b)]


def sub(a,b):
    return [x-y for x,y in zip(a,b)]


def mul(a,t):
    return [x*t for x in a]


def cross_plan(a,b):
    return a[0]*b[2]-a[2]*b[0]


def at(a,b,t):
    return add(a,mul(sub(b,a),t))


def crossings(p,q):
    results=[]
    for i,(a,b) in enumerate(zip(p,p[1:])):
        for j,(c,d) in enumerate(zip(q,q[1:])):
            r,s=sub(b,a),sub(d,c)
            denominator=cross_plan(r,s)
            if abs(denominator)<1e-12:
                continue
            ta=cross_plan(sub(c,a),s)/denominator
            tb=cross_plan(sub(c,a),r)/denominator
            if 1e-9 < ta < 1-1e-9 and 1e-9 < tb < 1-1e-9:
                left,right=at(a,b,ta),at(c,d,tb)
                results.append({"segments":[i,j],"t":[ta,tb],"reverse":[1-ta,1-tb],
                                "lowerCourse":left,"upperCourse":right,"signedHeight":right[1]-left[1]})
    return results


earlier=read(TAIL,ATLAS+"/cr170-tail-b/evidence.json")
seam=read(TAIL,ATLAS+"/cr173-tail-b/w-seam/evidence.json")
native=read(GOBBS,HALL+"/gobbs-groundward-standing/cr173-w-seam-cob-a-b.json")
gallery=read(TAIL,ATLAS+"/cr171-tail-b/evidence.json")
marks=read(TAIL,ATLAS+"/cr173-tail-b/evidence.json")
bill=read(BILL,ATLAS+"/round-one/squares-evidence.json")
squares=bill["squares"]
bellows=read(TAIL,ATLAS+"/cr168-tail-b/squares-evidence.json")["bellows"]["comparisons"]
elbows=seam["nativeReplay"]["pairedElbows"]
same,next_case=elbows[:2]
ordinary=same["courses"]["ordinary"]["centerline"]
upper=same["courses"]["up_over"]["centerline"]
next_upper=next_case["courses"]["up_over"]["centerline"]
assert len(ordinary)==len(upper)==97
assert max(hypot(p[0]-q[0],p[2]-q[2]) for p,q in zip(ordinary,upper))<1e-12
actual_crossings=crossings(ordinary,next_upper)
mid=48
u=earlier["inscription"]["U"]["A"]
proxies=earlier["inscription"]["fourCivicToes"]
middle_distance=dist(proxies[1]["A"],proxies[2]["A"])
axis_radius=seam["geometry"]["seam"]["uCenterDistance"]
toe_list=[{k:toe[k] for k in ("ordinal","kind","inU","A","B")} for toe in proxies]
assert middle_distance>1
assert len(bellows)==4 and [x["hit"] for x in bellows]==[True,True,False,False]
monitor=seam["nativeStage"]["a"]["monitor"]
fives=seam["nativeStage"]["a"]["five"]
pinned_owners=seam["ordinaryStage"]
scene_points=squares["here_flat"]["corners"]+squares["there_originating"]["corners"]
scene_points+=squares["there_prepared"]["corners"]+[u,monitor["center"],monitor["eye"]]
reciprocal_error=max(dist(p,apoint(bpoint(p))) for p in scene_points)
assert reciprocal_error<2e-15
history={
 "sources":{"tail":TAIL,"bill":BILL,"native":NATIVE,"gobbsSeal":GOBBS},
 "loop":{"states":["Previous Stitch furnishes loop","Loop stands THROUGH held U13 Stitch","Successor takes Purchase and furnishes next opening"],
         "sameOccurrenceReceiver":None,"center":u,"toes":toe_list,
         "middleDistance":middle_distance,"equalProjection":earlier["optics"]["equalProjection"],
         "eyeA":earlier["optics"]["eyeA"],"prospectiveEyeA":earlier["optics"]["placedEyeA"],
         "finiteToeProjections":earlier["optics"]["actualCivicToeProjection"]},
 "plan":{"planarCoordinatesShared":97,"centerlineRings":97,"verticesPerRing":12,"surfaceQuadsPerCourse":96*12,
         "ordinary":ordinary,"upper":upper,"nextUpper":next_upper,"neighborPlanCrossings":actual_crossings,
         "sameMouthMiddleY":[ordinary[mid][1],upper[mid][1]],
         "sameMouthMiddleSeparation":upper[mid][1]-ordinary[mid][1],
         "previousMouthClearance":elbows[2]["clearance"],"registeredCommonWorkshopToMachineTransform":None,
         "AtoBInverseResidual":reciprocal_error},
 "pads":{"here":squares["here_flat"],"there":squares["there_prepared"],"thereOriginal":squares["there_originating"],
         "cylinderMargins":squares["grounded_margin"],"bellows":bellows,
         "registeredJoint":None,"W":monitor["center"],"G":gallery["plan"]["G"],
         "radiusRaw":axis_radius,"four":4,"stepNumeral":.04,"remainderAfterTwoAndAHalf":axis_radius-4-2.5*.04},
 "seat":{"firstStops":seam["geometry"]["seam"]["singleFlaps"],"gobbsConnectedPublished":native["connected"]["build"],
         "publishedWallRefusal":native["wallCatchControl"],
         "gobbsPublishedAdverse":native["signedA_B"]["A"]["seam"]["netting"]},
 "return":{"owners":pinned_owners,"fives":fives,"hailing":seam["ordinaryHailing"],
           "marks":marks["twoMarks"]["detachedMarkComparison"],"archived":{"prepared":.2,"filed":.2,"carried":0}},
}
ev=OUT/"evidence.json"
saved=json.loads(ev.read_text()) if ev.exists() else {}
saved["sourceGeometry"]=history
ev.write_text(json.dumps(saved,indent=2)+"\n")

PAPER="#101f25"
INK="#f0f5f4"
BLUE="#a4def8"
GREEN="#98e8bd"
AMBER="#ffd684"
MUTED="#91aeb1"
GRID="#536e71"
W=720


def text(x,y,body,size=20,color=INK):
    return f'<text x="{x}" y="{y}" font-size="{max(18,size)}" fill="{color}">{escape(body)}</text>'


def line(a,b,color=BLUE,dash=None,width=2):
    d=f' stroke-dasharray="{dash}"' if dash else ""
    x,y=a
    u,v=b
    return f'<line x1="{x:.3f}" y1="{y:.3f}" x2="{u:.3f}" y2="{v:.3f}" stroke="{color}" stroke-width="{width}"{d}/>'


def dot(p,color=GREEN,r=5):
    x,y=p
    return f'<circle cx="{x:.3f}" cy="{y:.3f}" r="{r}" fill="{color}"/>'


def path(points,color=BLUE,width=2,dash=None):
    coords=" ".join(f"{x:.3f},{y:.3f}" for x,y in points)
    d=f' stroke-dasharray="{dash}"' if dash else ""
    return f'<polyline points="{coords}" fill="none" stroke="{color}" stroke-width="{width}"{d}/>'


def polygon(points,color=BLUE,dash=None):
    return path([*points,points[0]],color,dash=dash)


def rect(x,y,wide,high,fill,outline=GRID):
    return f'<rect x="{x}" y="{y}" width="{wide}" height="{high}" rx="6" fill="{fill}" stroke="{outline}"/>'


def plate(file,title,subtitle,body,height=628):
    lines=[f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {height}" role="img" aria-labelledby="title description">',
           f'<title id="title">{escape(title)}</title><desc id="description">{escape(subtitle)}</desc>',
           f'<rect width="{W}" height="{height}" fill="{PAPER}"/>',
           '<g font-family="system-ui,sans-serif">',text(28,52,title,34),text(29,82,subtitle,20,BLUE),
           line((29,100),(691,100),GRID),*body,line((29,height-58),(691,height-58),GRID),
           text(29,height-26,"TAIL B · CR-173 / CR-168 · ROUND ONE · EARLINE FROM HERE, FROM HERE",16,GREEN),
           "</g></svg>"]
    (OUT/file).write_text("\n".join(lines)+"\n")


def coord(value):
    return "("+", ".join(f"{v:.3f}" for v in value)+")"


def plan_view(p):
    x,_,z=p
    return [180+63*x, 150-63*z]


def plan_elevation(p):
    x,y,_=p
    return [180+63*x, 409-75*y]


def scene_map(a):
    p=bpoint(a)
    return [494+31*(p[0]-6),319-31*(p[1]-2.02)]


plan=[text(30,137,"Workshop plan · X / Z",21),text(373,137,"Native B plan · X′ / Y′",21),
      path(list(map(plan_view,next_upper)),BLUE,2),
      path(list(map(plan_view,ordinary)),GREEN,4),
      path(list(map(plan_view,upper)),AMBER,2,dash="5 4"),
      text(33,330,"97 matching plan samples",18,GREEN),
      text(33,354,"Ordinary and UP-OVER separate in Y.",17),
      text(33,392,"Workshop elevation · X / Y",20),
      path([add(plan_elevation(x),[0,75]) for x in ordinary],GREEN,3),
      path([add(plan_elevation(x),[0,75]) for x in upper],AMBER,3)]
for key,color in [("here_flat",BLUE),("there_originating",AMBER)]:
    plan.append(polygon(list(map(scene_map,squares[key]["corners"])),color,"5 3" if not key.startswith("here") else None))
for course in fives["courses"]:
    pin,door,_=course["forward"]
    plan.extend([line(scene_map(pin),scene_map(door),MUTED),
                 dot(scene_map(pin),BLUE,4),dot(scene_map(door),GREEN,4)])
for label, p, shift,color in [("W",monitor["center"],[8,-8],AMBER),
                               ("G",gallery["plan"]["G"],[10,15],GREEN),
                               ("FIVE",fives["center"],[-28,-9],GREEN),
                               ("U13 civic",u,[9,24],AMBER)]:
    q=scene_map(p)
    plan.extend([dot(q,color),text(*add(q,shift),label,16,color)])
plan.extend([text(373,403,"FOUR and .04 keep separate offices.",18),
             text(373,435,"Raw radius 4.102338989",20,AMBER),
             text(373,463,"4 + 2.5 × .04 + .002338989",18),
             text(373,493,"Common mount remains open.",17)])
plate("plan.svg","Projectioning Crossing · plan and section","Signed polylines · workshop and Machine keep their own frames",plan)

loop=[]
for i,(title,subline) in enumerate([
    ("Prior Stitch","Furnishes the preceding loop"),
    ("Retained loop","Stands THROUGH common U13"),
    ("Succeeding Stitch","Takes Purchase through that loop"),
]):
    y=128+i*68
    loop.extend([rect(29,y,662,56,"#183038"),text(44,y+25,str(i+1),20,GREEN),
                 text(78,y+23,title,22),text(79,y+46,subline,18,BLUE)])
    # Diagram the appointed sequence symbolically. The spatial control starts below.
    loop.append(f'<path d="M 539 {y+40} Q 547 {y+9} 573 {y+13} Q 599 {y+15} 592 {y+39} Q 582 {y+47} 564 {y+35}" fill="none" stroke="{BLUE}" stroke-width="3"/>')
    if i >= 1:
        loop.extend([line((570,y+6),(570,y+50),GREEN,"4 5"),dot((570,y+29),GREEN,4)])
    if i == 2:
        loop.extend([line((542,y+25),(626,y+25),AMBER),
                     path([(616,y+18),(626,y+25),(616,y+32)],AMBER)])

loop.extend([text(30,354,"Civic U13 section · same origin for both finite checks",20,BLUE)])
center=[245,443]
s=86
loop.extend([polygon([[center[0]-43,400],[center[0]+43,400],[center[0]+43,486],[center[0]-43,486]]),
             dot(center,GREEN),text(256,444,"U13",17,GREEN)])
for i,h in enumerate(earlier["optics"]["actualCivicToeProjection"]):
    q=[center[0]+s*h["uv"][0],center[1]-s*h["uv"][1]]
    assert not h["finite"]
    loop.extend([dot(q,AMBER),text(q[0]+8,q[1]+18,["I11","I16"][i],18,AMBER)])
loop.extend([text(370,399,"Both finite Toe projections MISS.",19,AMBER),
             text(370,432,"Same projection can hide 2.046904",18),
             text(370,457,"of separation on the sight ray.",18),
             text(30,531,"The loop receiver and the two signed EYES remain open.",20,AMBER)])
plate("loop.svg","The preceding loop through U13","Three ordered states · separate finite section below",loop)

pads=[text(30,133,"Reciprocal section · native A · Z / Y",21)]
def section(p):
    _,y,z=p
    return [260+47*(z+1),362-47*y]
for key,color in [("here_flat",BLUE),("there_originating",AMBER),("there_prepared",MUTED)]:
    pads.append(polygon(list(map(section,squares[key]["corners"])),color,"5 4" if key=="there_prepared" else None))
for lab,p,shift,color in [("W",monitor["center"],[7,-8],GREEN),("G",gallery["plan"]["G"],[-20,22],GREEN),
                          ("Seat",[3,1,-3],[-47,-5],BLUE),("Eye",monitor["eye"],[-45,-7],BLUE)]:
    q=section(p)
    pads.extend([dot(q,color),text(*add(q,shift),lab,16,color)])
pads.extend([text(32,415,"Blue HERE",18,BLUE),text(32,445,"Gold THERE · filed source",18,AMBER),
             text(32,475,"Dashed THERE · prepared translation",17,MUTED),
             text(32,520,"Same-direction pointing appointed. Normals and travel retain each source.",17)])
for i,x in enumerate(bellows):
    y=177+48*i
    pads.append(text(359,y,f'{x["angle"]}° Bellows   {x["windowMargin"]:+.6f}   '+("HIT" if x["hit"] else "MISS"),20,GREEN if x["hit"] else AMBER))
pads.extend([text(359,390,"THERE corner margins",20,BLUE),
             text(359,422,"−.807887 and −1.301163",20,AMBER),
             text(359,456,"Valve → Cup / Cloth retains both frames.",17)])
plate("pads.svg","Two Lily Pad offices","Fixed Monitor and Groundward · reciprocal frames · finite controls",pads)

owner=[text(30,132,"A · furnished occurrence",22,BLUE),
       text(30,165,"Own File, TERM and Tail remain.",20),
       text(30,198,"Authorizes a particular Hailing.",18),
       text(375,132,"B · approaching occurrence",22,BLUE),
       text(375,165,"FIVE regards the Hailing.",20),
       text(375,198,"Own File and retained TURNs 1 → 2.",18),
       line((30,226),(690,226),GRID)]
for i,(heading,body) in enumerate([
    ("01 · Hailing","Wrong recipient or withdrawal refuses."),
    ("02 · Frame","Seat-back .066900188 · Pan −.15."),
    ("03 · Election","RE-STEP and Confirmationing each guard custody."),
    ("04 · Return","B retains both receipts. A stays exact."),
]):
    y=267+i*52
    owner.extend([text(30,y,heading,19,GREEN),text(205,y,body,19)])
owner.extend([text(30,493,"No signed A Tail → B Tail handoff in the same Hailing occasion.",20,AMBER),
              text(30,528,"Archive: .20 prepared · .20 filed · 0 carried.",19)])
plate("return.svg","From B’s own NINTH","Hailing, furnished Framing and independently held Tails",owner)

ordinary_rows=saved.get("ordinaryViewport",[])
vp=[text(30,133,"Existing route · authenticated synthetic Regarding",20)]
for i,row in enumerate(ordinary_rows):
    x=33+230*i
    ww,hh=row["viewport"]
    q=min(ww,hh)
    k=min(186/ww,205/hh)
    vp.extend([rect(x,167,ww*k,hh*k,"#253941"),
               rect(x+7,179,row["canvas"]["width"]*k,row["canvas"]["height"]*k,"#19323b",BLUE),
               text(x,410,f"{ww} × {hh}",20),
               text(x,441,f'{row["canvas"]["width"]:.0f} × {row["canvas"]["height"]:.0f} canvas',18,GREEN),
               text(x,474,"Exact Return",18,BLUE),
               text(x,503,f'Details {row["comparisonWidth"]:.0f} px',18,AMBER if row["comparisonWidth"]>ww else MUTED)])
if not ordinary_rows:
    vp.append(text(30,206,"Prior native viewport evidence remains source-addressed.",19))
vp.append(text(30,535,"Portrait details overrun the viewport. The Aperture stays square.",18,AMBER))
plate("ordinary.svg","The ordinary NINTH Aperture","Portrait and landscape · existing square and Return",vp)
