"""Reconstruct the fixed-seat and detached flap comparisons from signed sources."""
from math import atan2, cos, degrees, dist, hypot, radians, sin, sqrt
from html import escape
import json
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parent
NATIVE = "4ac2e26f9359fa179b3a8895f2cdec3bb90f45b4"
PRIOR = "c0ec4ddfc65238c1606f4748a2c898c3a4204340"
ATLAS = "docs/architecture/inspectioning/one-working-machine"
HALL = "docs/engineering/hardening-appliance-hallway"


def read(commit, file):
    return json.loads(subprocess.check_output(["git", "show", f"{commit}:{file}"]))


def add(a, b):
    return [x + y for x, y in zip(a, b)]


def sub(a, b):
    return [x - y for x, y in zip(a, b)]


def scale(v, s):
    return [s*x for x in v]


def dot(a, b):
    return sum(x*y for x, y in zip(a, b))


def cross(a, b):
    x, y, z = a
    p, q, r = b
    return [y*r-z*q, z*p-x*r, x*q-y*p]


def unit(v):
    return scale(v, 1/sqrt(dot(v, v)))


def chart_b(p):
    x, y, z = p
    return [x+3, z+5.02, .4-y]


def bvec(v):
    x, y, z = v
    return [x, z, -y]


def rotate(point, origin, axis, angle):
    v = sub(point, origin)
    t = radians(angle)
    return add(origin, add(scale(v, cos(t)), add(scale(cross(axis,v), sin(t)),
                                                scale(axis, dot(axis,v)*(1-cos(t))))))


def projection(point, origin, axis):
    return add(origin, scale(axis, dot(sub(point, origin),axis)))


old = read(PRIOR, ATLAS + "/cr170-tail-b/evidence.json")
civic = read(NATIVE, "priv/grounding/eighteenth/civic-registration.json")["registration"]
config = read(NATIVE, "priv/grounding/eighteenth/configurationings.json")["folding"]
stock = read(PRIOR, HALL + "/earline-head-cr169/evidence.json")["seat"]["stock"]
fixed_seat = [3, 1, -3]
fixed_eye = [3, 1.63, -3]
sacral = [3, 1.1, -3.175]
w = old["fold"]["seatedWedge"]["source"]
w_center = [3, 2.4, -1]
axis = [1, 0, 0]
hinge = w["seam"][0]
u = old["inscription"]["U"]["A"]
u_hinge = old["fold"]["hingeA"]
u_axis = unit(sub(*reversed(u_hinge)))
toes = old["inscription"]["fourCivicToes"]
sweeps = []
assert abs(dist(sacral,w_center)-2.5338952227730704)<1e-8


def contact(bounds, flap):
    lo, hi = bounds
    low, high = max(1, lo[0]), min(5, hi[0])
    if low > high:
        return None
    ny, fy = max(0, 2.4-hi[1]), 2.4-lo[1]
    nz, fz = max(0, -1-hi[2]), -1-lo[2]
    if fy < ny or fz < nz or hypot(ny,nz) > 4:
        return None
    if flap == "here":
        dy, dz = ny, min(fz, sqrt(16-ny*ny))
        t = degrees(atan2(dy,dz))
    else:
        dz, dy = nz, min(fy, sqrt(16-nz*nz))
        t = degrees(atan2(dz,dy))
    return {"degrees": t, "A": [min(max(3,low),high), 2.4-dy, -1-dz]}


for flap, held, sign in [("here","monitor",-1),("monitor","here",1)]:
    contacts = {name: hit for name, bounds in stock.items() if (hit := contact(bounds,flap))}
    first = min(contacts,key=lambda name:contacts[name]["degrees"])
    samples = []
    for angle in [0,5,10,contacts[first]["degrees"],45,60,75,90]:
        swept = [rotate(p,hinge,axis,sign*angle) for p in w[flap]]
        reciprocal = [rotate(chart_b(p),chart_b(hinge),bvec(axis),sign*angle) for p in w[flap]]
        assert max(dist(chart_b(p),q) for p,q in zip(swept,reciprocal)) < 1e-12
        returned = [rotate(p,hinge,axis,-sign*angle) for p in swept]
        assert max(dist(p,q) for p,q in zip(returned,w[flap])) < 1e-12
        samples.append({"signedAngle": sign*angle,"cornersA": swept,"cornersB": reciprocal,
                        "windowY":[min(p[1] for p in swept),max(p[1] for p in swept)],
                        "windowZ":[min(p[2] for p in swept),max(p[2] for p in swept)],
                        "beyondFirstStop":angle>contacts[first]["degrees"]})
    sweeps.append({"flap":flap,"held":held,"firstStock":first,"contact":contacts[first],"contacts":contacts,"sweep":sorted(samples,key=lambda s:abs(s["signedAngle"]))})


civic_trials = []
for outer, side, sign in [(0,1,1),(3,2,-1)]:
    points=[]
    for magnitude in range(0,91,5):
        # Only the outer proxy is used as a trial follower. The mounted Toe-to-flap relation remains open.
        before = toes[outer]["A"]
        moved = rotate(before,u_hinge[0],u_axis,sign*magnitude)
        moved_b = rotate(chart_b(before),chart_b(u_hinge[0]),bvec(u_axis),sign*magnitude)
        assert dist(moved_b,chart_b(moved))<1e-12
        assert dist(rotate(moved,u_hinge[0],u_axis,-sign*magnitude),before)<1e-12
        points.append({"angle":sign*magnitude,"outerTrialA":moved,"outerTrialB":moved_b,
                       "otherOuterHeldA":toes[3-outer]["A"],
                       "displacement":dist(before,moved),"depthFromSeatInA":moved[2]-fixed_seat[2]})
    civic_trials.append({"side":side,"sourceOuter":[toes[outer]["ordinal"],toes[outer]["kind"]],
                         "samples":points, "mountedToeAssignment":None})


hip_lines = {}
for name, point in civic["hips"].items():
    p = projection(point,sacral,unit(sub(w_center,sacral)))
    hip_lines[name] = {"A":point,"B":chart_b(point),"heightAboveSeat":point[1]-fixed_seat[1],
                       "sacralToHip":sub(point,sacral),"footOnApronLine":p,"distanceToApronLine":dist(p,point)}
cob_mid = civic["cob"]["point"]
all_fixed = {"Seat":fixed_seat,"Eye":fixed_eye,"Sacral":sacral,"W":w_center,"CivicCOB":cob_mid,
             "Lhip":hip_lines["left"]["A"],"Rhip":hip_lines["right"]["A"],"U13":u}
left,right = [hip_lines[name]["A"] for name in ("left","right")]
assert abs(left[1]-right[1])<1e-12
assert [row["firstStock"] for row in sweeps] == ["Seat-back","cabinet left bar"]
assert abs(sweeps[0]["contact"]["degrees"]-15.15406805)<1e-7
assert abs(sweeps[1]["contact"]["degrees"]-35.059427)<1e-6
assert cob_mid[1] > 0
observations = {
    "build": NATIVE, "predecessor":PRIOR, "fixed":all_fixed, "fixedB":{k:chart_b(p) for k,p in all_fixed.items()},
    "hipLines":hip_lines, "hipChordA":sub(right,left), "hipSpan":dist(left,right),
    "firstMissingNamedHipSupport":"same signed Traversaling Seat line with distinct XT/YT base and standing elevation receipts for the same occurrence",
    "apronLine":{"A":[sacral,w_center],"B":[chart_b(sacral),chart_b(w_center)],
                 "distance":dist(sacral,w_center),"elevation":degrees(atan2(w_center[1]-sacral[1],w_center[2]-sacral[2])),
                 "configurationHinge":config["hinge"],"physicalMount":config["physicalMount"]},
    "seam":{"A":w["seam"],"B":[chart_b(p) for p in w["seam"]],"lipGap":w["lip_discrepancy"],
            "actualPinning":w["actual_pinning"],"uCenterDistance":dist(u,projection(u,hinge,axis)),
            "withholding":{"here":w["here"],"monitor":w["monitor"]},"singleFlaps":sweeps},
    "u13":{"originA":u,"originB":chart_b(u),"civicToes":toes,"localAxisA":u_axis,
           "localAxisB":bvec(u_axis),"detachedTrials":civic_trials,"sourceMiddleGap":old["inscription"]["separation"],
           "mounted":None,"outerAndInteriorRegistered":4,"proposedMaterialLocalities":3},
}
path = ROOT/"evidence.json"
stored = json.loads(path.read_text()) if path.exists() else {}
stored["geometry"] = observations
path.write_text(json.dumps(stored,indent=2)+"\n")

BLUE = "#9bd8f4"
GREEN = "#a4e4be"
AMBER = "#ffd081"


def text(x, y, content, size=18, color="#ecf3f4"):
    return f'<text x="{x}" y="{y}" font-size="{size}" fill="{color}">{escape(content)}</text>'


def line(x, y, u, v, color=BLUE):
    return f'<line x1="{x}" y1="{y}" x2="{u}" y2="{v}" stroke="{color}" stroke-width="2.5"/>'


def point(x, y, color):
    return f'<circle cx="{x}" cy="{y}" r="4.5" fill="{color}"/>'


def plate(name, title, subtitle, elements):
    xml = (
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 740 580" role="img" aria-labelledby="title desc">',
        f'<title id="title">{escape(title)}</title>',
        f'<desc id="desc">{escape(subtitle)}</desc>',
        '<rect width="740" height="580" fill="#142326"/>',
        '<g font-family="system-ui,sans-serif">',
        text(32,45,title,31), text(32,79,subtitle,18,BLUE),
        line(32,99,708,99,"#5b7377"), *elements,
        line(32,520,708,520,"#5b7377"),
        text(32,550,"EARLINE FROM HERE, FROM HERE · TAIL B · CONTINUING CR-173",16,GREEN),
        "</g></svg>",
    )
    (ROOT/name).write_text("\n".join(xml)+"\n")


def seam_point(p):
    return 321 + 66*(p[2]+1), 143 + 66*(2.4-p[1])


panel = [text(42,127,"Fixed-seat section · Z / elevation Y",18),
         line(*seam_point(w_center),*seam_point(w["here"][2])),
         line(*seam_point(w_center),*seam_point(w["monitor"][2])),
         line(*seam_point(sacral),*seam_point(w_center),GREEN),
         point(*seam_point(w_center),BLUE), text(335,148,"W S-E-A-M",17,BLUE),
         point(*seam_point(sacral),GREEN), text(97,228,"Sacral P",17,GREEN)]
for i, sweep in enumerate(sweeps):
    q = sweep["contact"]["A"]
    panel.extend([line(*seam_point(w_center),*seam_point(q),AMBER), point(*seam_point(q),AMBER),
                  text(385,185+i*75,["HERE alone · −15.154068°","Monitor alone · +35.059427°"][i],19),
                  text(385,213+i*75,sweep["firstStock"],17,AMBER)])
panel.extend([text(385,344,"Opposite election moves the other face.",17),
              text(385,372,"Exact Return retraces the same face.",17),
              text(42,437,"U13 holds in its own Cage address. Its center is 4.102339 from W."),
              text(42,472,"Civic hips stand +.18 above Seat at equal heights. XT/YT elevation held.")])
plate("crossing.svg","W S-E-A-M and U13","Either flap alone, or withhold · no installed hinge inferred",panel)

elbows = stored.get("nativeReplay", {}).get("pairedElbows", [])
panel = [text(42,128,"Paired-elbow workshop · outside its shared HERE junction",21)]
for i, specimen in enumerate(elbows):
    y = 173 + 54*i
    color = AMBER if specimen["clearance"] < 0 else GREEN
    panel.extend([text(44,y,specimen["layout"].capitalize()+f' at radius {specimen["radius"]:g}',19),
                  text(386,y,f'{specimen["clearance"]:+.9f} exterior separation',18,color),
                  line(44,y+16,696,y+16,"#3c5356")])
panel.extend([text(44,402,"Civic COB TIP and each historical Tail keep their own registered frame.",17),
              text(44,435,"Sight, curved envelope, finite TIP passage and PINNING are separate.",17),
              text(44,470,"Netting-to-COB mount and live supported sweep remain held.",19,AMBER)])
plate("catching.svg","CATCHING THE COB","Curved envelope and finite adverse controls",panel)
