"""Draw the independent Tail B Handle, two-leaf, Cage and PULL Platings."""
from html import escape
import json
from math import cos, dist, hypot, radians, sin, sqrt
from pathlib import Path
import subprocess

OUT = Path(__file__).resolve().parent
ATLAS = "docs/architecture/inspectioning/one-working-machine"
HALL = "docs/engineering/hardening-appliance-hallway"
BILL = "228c360b59c47438009b0af0634dc545000c347a"
TABLE = "3a480cff26a2526cb6deb32b5799b750dbb29b98"
TAIL = "b2f6ee029fdc959759796b9708d04089244dc2be"
NATIVE = "93b55e5f68ff60c9950417eb110e2a65b72e90a0"


def read(rev, file):
    return json.loads(subprocess.check_output(["git", "show", f"{rev}:{file}"]))


def add(a, b):
    return [x+y for x,y in zip(a,b)]


def sub(a, b):
    return [x-y for x,y in zip(a,b)]


def scale(a,s):
    return [x*s for x in a]


def dot(a, b):
    return sum(x*y for x,y in zip(a,b))


def cross(a,b):
    x,y,z=a
    p,q,r=b
    return [y*r-z*q,z*p-x*r,x*q-y*p]


def rotate(p,origin,axis,angle):
    r=sub(p,origin)
    t=radians(angle)
    return add(origin,add(scale(r,cos(t)),add(scale(cross(axis,r),sin(t)),scale(axis,dot(axis,r)*(1-cos(t))))))


def bpoint(a):
    x,y,z=a
    return [x+3,z+5.02,.4-y]


def apoint(b):
    x,y,z=b
    return [x-3,.4-z,y-5.02]


def intersects(a,b,h,r):
    t=(h-a[1])/(b[1]-a[1])
    q=add(a,scale(sub(b,a),t))
    return {"t":t,"reverseT":1-t,"pointA":q,"pointB":bpoint(q),
            "rimMargin":r-hypot(q[0]-center[0],q[2]-center[2]),"forwardSegment":0<=t<=1}


prior=read(BILL,HALL+"/bill-xxii-janusite-atlas/gallery-handle-cr161-xxv.json")
plate_table=read(TABLE,ATLAS+"/round-one/squares-evidence.json")["table"]
body=read(TAIL,ATLAS+"/cr173-tail-b/w-seam/evidence.json")["geometry"]
zero=read(TAIL,ATLAS+"/cr170-tail-b/evidence.json")
replated=read(TAIL,ATLAS+"/cr173-tail-b/replatings/evidence.json")["sourceGeometry"]
stock=read(NATIVE,"docs/architecture/inspectioning/machine-atlas/source-world.json")["stock"]["cb:table"]["bounds"]
q,p=prior["handle"]["a"]
p2=prior["handle"]["issue_a"][-1]
center=plate_table["native_pivot"]
w=body["fixed"]["W"]
assert dist(q,p)==6 and dist(p,p2)==6
assert dist(apoint(bpoint(p)),p)<1e-12
fixed_cut=intersects(q,p,center[1],1.5)
old_table=prior["table"]
old_cut={"t":old_table["handle_plane_parameter"],"reverseT":1-old_table["handle_plane_parameter"],
         "pointA":old_table["handle_plane_point"],"rimMargin":-old_table["handle_radial_residual"],
         "forwardSegment":False}
w_near=[max(low,min(high,x)) for x,low,high in zip(w,stock[0],stock[1])]
w_stock=dist(w,w_near)
fixture=plate_table["inherited_comparison"]
pivot=fixture["locus"]
ax1,ax2=fixture["upper_axis"],fixture["lower_axis"]
carried=sub(rotate(add(pivot,ax2),pivot,ax1,45),pivot)
ordered=[rotate(rotate(s,pivot,ax1,45),pivot,carried,90) for s in fixture["points"]]
inverse=[rotate(rotate(s,pivot,carried,-90),pivot,ax1,-45) for s in ordered]
stale=[rotate(rotate(s,pivot,ax1,45),pivot,ax2,90) for s in fixture["points"]]
wrong=[rotate(rotate(s,pivot,carried,90),pivot,ax1,45) for s in fixture["points"]]
assert max(dist(x,y) for x,y in zip(ordered,fixture["ordered"]))<1e-12
assert max(dist(x,y) for x,y in zip(inverse,fixture["points"]))<1e-12
assert abs(w_stock-1.608228839)<1e-8
old_head=prior["ray"]["numeric_2_a"]
seam=body["seam"]
sweeps=[{key:r[key] for key in ["flap","held","contact","firstStock","sweep"]} for r in seam["singleFlaps"]]
toes=[{key:r[key] for key in ["ordinal","kind","A","B","inU"]} for r in zero["inscription"]["fourCivicToes"]]
controls={}
# A borrowed finite D06-style section, in its own chart. The length is deliberately detached.
for name,a,b in [
    ("center", [0,0,-.20],[0,0,.20]),
    ("short", [0,0,-.20],[0,0,-.01]),
    ("overEdge",[.20,0,-.20],[.20,0,.20]),
    ("tangent",[.03,0,-.20],[.03,0,.20]),
    ("coplanar",[0,0,0],[.10,0,0]),
    ("sameProjectionWrongDepth",[0,0,.10],[0,0,.30]),
]:
    d=sub(b,a)
    t=None if abs(d[2])<1e-12 else -a[2]/d[2]
    point=None if t is None else add(a,scale(d,t))
    margin=None if point is None else min(.09-.06-abs(point[0]),.07-.02-abs(point[1]))
    controls[name]={"a":a,"b":b,"t":t,"inverseT":None if t is None else 1-t,"margin":margin,
                    "fits":t is not None and 0<t<1 and margin>1e-12}
assert [k for k,v in controls.items() if v["fits"]]==["center"]

output=OUT/"evidence.json"
stored=json.loads(output.read_text()) if output.exists() else {}
native=stored.get("native",{})
if native:
    for side in ["push","pull","withheld","wrongEnd"]:
        for a,b in zip(native["bars"]["A"][side]["path"],native["bars"]["B"][side]["path"]):
            assert dist(bpoint(a),b)<1e-12
    exact=native["transported"]["nativeProjection"]
    detached=native["transported"]["detachedPointTwo"]
    projection_meta=[]
    for a,b in zip(exact,detached):
        assert a["id"]==b["id"] and a["interval"]==b["interval"]
        assert a["native"]==b["native"]
        original=b["native"]["from"]["origin"]
        derived=b["projection"]["from"]["origin"]
        assert dist(original,apoint(bpoint(original)))<1e-12
        projection_meta.append({"id":a["id"],"sourceOrigin":original,"projectionOrigin":derived,
                                "signedOffsetA":sub(derived,original),"displacement":dist(original,derived),
                                "faces":len(b["projection"]["faces"])})
    stored["cageComparison"]=projection_meta
stored["sourceGeometry"]={
    "sources":[BILL,TABLE,TAIL,NATIVE],"handle":prior["handle"],
    "table":{"center":center,"bounds":stock,"oldCut":old_cut,"fixedCut":fixed_cut,"W":w,
             "nearestFixedStockBound":w_near,"WtoBound":w_stock,
             "fromPreparedFooting":old_table["hypothetical_toward_table_from_footing"],
             "pairedFooting":old_table["paired_footing"],"upBy":old_table["independent_up_by_a"],
             "historicalPivot":{"carriedAxis":carried,"ordered":ordered,"inverse":inverse,
                 "maxInverse":max(dist(x,y) for x,y in zip(inverse,fixture["points"])),
                 "wrongOrder":max(dist(x,y) for x,y in zip(wrong,ordered)),
                 "staleAxis":max(dist(x,y) for x,y in zip(stale,ordered))}},
    "oldEye":old_head,"leafs":{"actualHeartMount":None,"fixedSeat":body["fixed"],
          "detachedToeTrial":body["u13"]["detachedTrials"],"wCut":sweeps,"toes":toes},
    "detachedBorrowedSection":controls,"oldPlanCrossing":replated["plan"]["neighborPlanCrossings"],
}
output.write_text(json.dumps(stored,indent=2)+"\n")

BG="#102429"
INK="#eef4ef"
BLUE="#a6ddf5"
GREEN="#a4e9c1"
AMBER="#ffd083"
GREY="#668287"


def text(x,y,s,size=20,color=INK):
    return f'<text x="{x}" y="{y}" font-size="{max(18,size)}" fill="{color}">{escape(s)}</text>'


def line(a,b,color=BLUE,dash=""):
    return poly([a,b],color,dash)


def poly(points,color=BLUE,dash="",closed=False):
    a=list(points)
    if closed:
        a.append(a[0])
    coords=" ".join(f"{p[0]:.3f},{p[1]:.3f}" for p in a)
    return f'<polyline points="{coords}" fill="none" stroke="{color}" stroke-width="2.3" stroke-dasharray="{dash}"/>'


def mark(p,color=GREEN):
    return f'<circle cx="{p[0]:.3f}" cy="{p[1]:.3f}" r="4.5" fill="{color}"/>'


def ring(x,y,r,color):
    return f'<circle cx="{x:.3f}" cy="{y:.3f}" r="{r:.3f}" fill="none" stroke="{color}" stroke-width="2.3"/>'


def plate(file,title,subtitle,rows):
    (OUT/file).write_text("\n".join([
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 720 626" role="img" aria-labelledby="title desc">',
      f'<title id="title">{escape(title)}</title><desc id="desc">{escape(subtitle)}</desc>',
      f'<rect width="720" height="626" fill="{BG}"/>','<g font-family="system-ui,sans-serif">',
      text(28,50,title,34),text(28,83,subtitle,20,BLUE),line((28,103),(692,103),GREY),*rows,
      line((28,568),(692,568),GREY),
      text(28,595,"EARLINE FROM HERE, FROM HERE · TAIL B · CR-173 ROUND ONE",18,GREEN),
      '</g></svg>'
    ])+"\n")


plan=lambda p: [183+53*(p[0]-3),315-53*(p[2]+3)]
elev=lambda p: [459+37*(p[0]-3),483-23*p[1]]
c=plan(center)
k=plan(old_table["a"]["origin"])
control=plan(old_cut["pointA"])
rows=[text(30,142,"A PLAN · X/Z",21),text(420,142,"A ELEVATION · X/Y",21),
      ring(*c,79.5,GREEN),ring(*c,16.96,GREEN),ring(*k,79.5,BLUE),mark(control,AMBER),
      poly(list(map(elev,[q,p,p2])),BLUE),mark(elev(q),BLUE),mark(elev(p),BLUE),
      mark(elev(p2),BLUE),mark(elev(fixed_cut["pointA"]),AMBER),
      line(elev([4.5,3.02,-2]),elev([7.5,3.02,-2]),GREEN),
      text(465,190,"Issuing YT",18,BLUE),text(465,294,"P",18,BLUE),text(466,447,"Q",18,BLUE),
      text(55,409,"BLUE · prepared Table Y 1.025",19,BLUE),text(55,439,"GREEN · finished Table Y 3.02",19,GREEN),
      text(33,487,"SIX line misses both finite discs. W-to-fixed-stock bound 1.608229.",19,AMBER),
      text(33,522,"1.50 TOWARD Table · .293363 residual in the paired Footing comparison.",18)]
plate("handle.svg","ONE Handle and ONE TABLE","Prepared SIX · native rim and bore · independent 1.50",rows)

rows=[text(31,141,"Two curved leaf offices through the TWO ZEROES",22,BLUE),
      text(31,176,"No installed outline or hinge yet. The sourced controls follow.",19)]
for i,(caption,label,angle) in enumerate([
    ("Withhold","Both faces and U13 hold.","0°"),
    ("Elect HERE alone","Seat-back first.","−15.154068°"),
    ("Elect Monitor alone","Left cabinet bar first.","+35.059427°"),
]):
    y=226+i*66
    rows.extend([text(31,y,caption,21),text(285,y,label,20,AMBER if i else GREEN),
                 text(566,y,angle,20,BLUE),line((31,y+19),(686,y+19),GREY)])
leaf_chart=lambda point: [140+231*(point[2]-1.75), 475-70*point[1]]
for i,trial in enumerate(body["u13"]["detachedTrials"]):
    col=BLUE if i==0 else GREEN
    path=[leaf_chart(sample["outerTrialA"]) for sample in trial["samples"]]
    rows.append(poly(path,col,dash="4 4"))
    rows.append(mark(path[0],col))
for toe in toes:
    rows.append(mark(leaf_chart(toe["A"]),BLUE if toe["ordinal"]==11 else GREEN))
rows.extend([mark(leaf_chart(body["u13"]["A"]),AMBER)] if "A" in body["u13"] else [])
rows.extend([text(31,406,"Detached outer Toe trajectories · A depth/elevation",19,BLUE),
             text(31,510,"Inner I11 Trailing and I16 Leading · civic gap 1.094464459",19,AMBER),
             text(31,538,"Retained loop THROUGH U13 · succeeding opening separate",18,GREEN)])
plate("leaves.svg","TWO leaf offices and TWO ZEROES","Native stock stops stay distinct from the proposed heart shape",rows)

rows=[text(31,143,"One authored address across two prepared frame expressions",20,BLUE)]
if native:
    caging=native["transported"]["detachedPointTwo"]
    base=next(x for x in caging if x["index"]==13)
    for i,(mode,label,col) in enumerate([("native","Native Road",BLUE),("projection","Detached projected Road",GREEN)]):
        pos=[208+320*i,302]
        subject=base[mode]
        origin=subject["from"]["origin"]
        for triangle in subject["faces"]:
            screen=[]
            for v in triangle:
                x,y,z=sub(v,origin)
                screen.append([pos[0]+127*x+64*z,pos[1]-126*y-24*z])
            rows.append(poly(screen,col,closed=True))
        rows.extend([text(pos[0]-118,184,label,21,col),mark(pos,col)])
    rows.extend([text(31,426,"U13 · normalized interval .48 → .52 · four ordered rim corners",20),
                 text(31,462,"Layer and projection retain the same signed Letter ID.",20),
                 text(31,508,"Centered detached section +.03. Short, tangent,",20,AMBER),
                 text(31,537,"over-edge and wrong-depth controls refuse.",20,AMBER)])
else:
    rows.append(text(31,234,"Awaiting compiled readback.",20,AMBER))
plate("caging.svg","CUBICAL Letter Caging","Original and projected rim expressions · independent section tests",rows)

rows=[text(31,143,"B local PRETEND · two separate held ends",21,BLUE)]
if native:
    bars=native["bars"]["B"]
    pts=bars["push"]["path"]+bars["pull"]["path"]
    u=min(p[0] for p in pts)
    v=min(p[1] for p in pts)
    chart=lambda p:[67+192*(p[0]-u),348-113*(p[1]-v)]
    rows.extend([poly(list(map(chart,bars["push"]["path"])),BLUE),poly(list(map(chart,bars["pull"]["path"])),GREEN),
                 mark(chart(bars["push"]["held"]),BLUE),mark(chart(bars["pull"]["held"]),GREEN),
                 text(357,194,"PUSH +1 · FROM held",21,BLUE),
                 text(357,229,"PULL −1 · TOWARD held",21,GREEN),
                 text(357,264,"0.191872371 apart from reverse PUSH",18,AMBER),
                 text(357,307,"Issued .365011 · re-rolled 1.460043",18),
                 text(357,339,"Source length 1.825054",18)])
rows.extend([text(31,399,"Own inverse retains its own end. Withholding preserves the Mark.",20,GREEN),
             text(31,438,"B's voluntary Hailing does not transfer A's receipt.",19),
             text(31,475,"Ordinary portrait square 366 px. Detail exceeds the screen.",19,AMBER),
             text(31,516,"Mounted grip → Table → Cage → COB path remains open.",20,AMBER)])
plate("return.svg","PULL TOWARD HERE","Existing locked Bar and owner-local exact Return",rows)
