"""Reconstruct each source crossing, signed inverse and detached single-leaf comparison."""
import json
import math
from decimal import Decimal
from pathlib import Path
import subprocess
import sys

HERE = Path(__file__).resolve().parent
BILL = "13697a8a7a3ff56a743c07811649b5fc4c50ce54"
BASE = "23a82950f9a701bfd45e42263dedb5a55a058925"
HARBOR = "c9c9aaf44af0367103dbbe109778af82d70c43f7"
BILL_DIR = "docs/engineering/hardening-appliance-hallway/bill-xxii-janusite-atlas"
FOUR = 4
INTERIOR_TOLERANCE = 1e-9


def read(rev, path):
    data = subprocess.check_output(["git", "show", f"{rev}:{path}"], cwd=HERE)
    return json.loads(data)


def b(point):
    x, y, z = point
    return [x + 3, z + 5.02, .4 - y]


def a(point):
    x, y, z = point
    return [x - 3, .4 - z, y - 5.02]


def sub(p, q):
    return [x - y for x, y in zip(p, q)]


def at(p, q, t):
    return [(1 - t) * x + t * y for x, y in zip(p, q)]


def cross(p, q):
    return p[0] * q[1] - p[1] * q[0]


def dot(p, q):
    return sum(x*y for x, y in zip(p, q))


def pairs(civic, layering, project):
    hits = {}
    for i, (c0, c1) in enumerate(zip(civic, civic[1:])):
        p, r = project(c0), sub(project(c1), project(c0))
        for j, (l0, l1) in enumerate(zip(layering, layering[1:])):
            q, s = project(l0), sub(project(l1), project(l0))
            divisor = cross(r, s)
            if abs(divisor) < 1e-13:
                continue
            delta = sub(q, p)
            t, u = cross(delta, s) / divisor, cross(delta, r) / divisor
            if all(INTERIOR_TOLERANCE < value < 1-INTERIOR_TOLERANCE for value in (t,u)):
                hits[i, j] = (t, u, at(c0, c1, t), at(l0, l1, u))
    return hits


def circle_comparison(civic, coil, i, j, t_local):
    """Compare sampled chord against the constant-radius/constant-pitch fit."""
    center = [3, -3]
    radius = 1.5
    p = sub([civic[i][0], civic[i][2]], center)
    q = sub([civic[i+1][0], civic[i+1][2]], center)
    direction = sub(q, p)
    aa, bb, cc = dot(direction, direction), 2 * dot(p, direction), dot(p, p)-radius**2
    root = math.sqrt(bb*bb-4*aa*cc)
    choices = [(-bb - root)/(2*aa), (-bb + root)/(2*aa)]
    t = min((value for value in choices if 0 <= value <= 1), key=lambda value: abs(value-t_local))
    hit = at(civic[i], civic[i+1], t)
    phase = math.atan2(hit[2]-center[1], hit[0]-center[0])
    mid = (j+.5)*math.tau/96
    phase += math.tau*round((mid-phase)/math.tau)
    s = phase*96/math.tau-j
    assert 0 < s < 1
    true_height = -phase/math.tau
    assert math.isclose(true_height, at(coil[j], coil[j+1], s)[1], abs_tol=1e-12)
    return {"t": t, "sAngular": s, "CivicA": hit, "LayeringA": [hit[0], true_height, hit[2]],
            "signedA": true_height-hit[1], "phaseRadians": phase}


def vertex_controls(civic, coil):
    """Identify sample ends separately from strict interior/interior hits."""
    hits=[]
    for i,(start,end) in enumerate(zip(civic,civic[1:])):
        p,q=(start[0],start[2]),(end[0],end[2])
        d=sub(q,p)
        if math.hypot(*d)<1e-12:
            continue
        for j,vertex in enumerate(coil):
            projected=[vertex[0],vertex[2]]
            t=dot(sub(projected,p),d)/dot(d,d)
            if INTERIOR_TOLERANCE<t<1-INTERIOR_TOLERANCE and math.dist(projected,at(p,q,t))<1e-12:
                c=at(start,end,t)
                hits.append({"C":i,"LayeringVertex":j,"t":t,"A":[c,vertex],
                             "signedA":vertex[1]-c[1],"signedB":b(vertex)[2]-b(c)[2]})
    return hits


def station_distance(point, marks):
    distances = []
    for p, q in zip(marks, marks[1:]):
        direction = sub(q, p)
        t = max(0, min(1, dot(sub(point, p), direction)/dot(direction, direction)))
        distances.append(math.dist(point, at(p, q, t)))
    return min(distances)


def crossing_packet():
    civic = read(BASE, f"{BILL_DIR}/cr173-xxv/w-seam/evidence.json")["tunnel"]["curve"]["A"]
    ring = read(BASE, "docs/architecture/inspectioning/machine-atlas/third/conjoint/layering-zero.json")
    coil = next(piece["paths"][0] for piece in ring["pieces"] if piece["id"] == "snail:coil")
    filed = read(BILL, f"{BILL_DIR}/cr173-xxv/replatings/evidence.json")["plan"]
    assert civic == filed["civic_tunnel"]["A"] and coil == filed["filed_layering_curve"]["A"]
    # Check the whole archived coil against the analytic comparison, including
    # pitch. The measured source remains the piecewise-linear sample sequence.
    fit_error = max(math.dist(p, [3+1.5*math.cos(j*math.tau/96), -j/96,
                                  -3+1.5*math.sin(j*math.tau/96)]) for j,p in enumerate(coil))
    assert fit_error < 1e-12
    marks = read(HARBOR, "docs/architecture/inspectioning/one-working-machine/round-one/cr172.json")["bar"]
    helix, chords = marks["continuous"][1], marks["registry_27_to_24"][1]["length"]
    station_points = [row["origin"] for row in marks["marks_layering"]]
    forward = pairs(civic, coil, lambda p: (p[0], p[2]))
    reversed_b = pairs([b(p) for p in civic[::-1]], [b(p) for p in coil[::-1]], lambda p: (p[0], p[1]))
    assert len(forward) == len(reversed_b) == 6
    data = []
    for (i, j), old in zip(forward, filed["all_crossings"], strict=True):
        t, s, c, l = forward[i,j]
        assert [i,j] == [old["segment_one"],old["segment_two"]]
        assert math.isclose(t, old["t"], abs_tol=1e-12) and math.isclose(s, old["s"], abs_tol=1e-12)
        ri, rj = len(civic)-2-i, len(coil)-2-j
        rt, rs, bc, bl = reversed_b[ri,rj]
        inverse = max(math.dist(c,a(bc)), math.dist(l,a(bl)))
        assert inverse < 1e-12 and math.isclose(rt,1-t,abs_tol=1e-12) and math.isclose(rs,1-s,abs_tol=1e-12)
        dy, dz = l[1]-c[1], bl[2]-bc[2]
        assert math.isclose(dy, -dz, abs_tol=1e-12) and abs(dy) > .24
        remainder = abs(dy)-FOUR
        circular = circle_comparison(civic, coil, i, j, t)
        analytic_remainder = abs(circular["signedA"])-FOUR
        data.append({
            "C":i, "L":j, "t":t, "s":s, "A":[c,l], "B":[bc,bl], "AfromB":[a(bc),a(bl)],
            "reverse":{"C":ri,"L":rj,"t":rt,"s":rs,"AfromB":[a(bl),a(bc)]},
            "inverseResidual":inverse, "signedHeightA":dy, "signedDepthB":dz,
            "remainder":remainder, "deltaVsHelix":remainder-helix, "deltaVsChords":remainder-chords,
            "sameOccurrence24to27":None, "contact":None,
            "distanceTo24to27ChordCourse":station_distance(l, station_points),
            "detachedCircular":circular | {"remainder":analytic_remainder,"deltaVsHelix":analytic_remainder-helix},
        })
    plan_groups=[]
    for row in data:
        x,_,z=row["A"][0]
        matching=next((group for group in plan_groups if math.dist(group["XZ"],[x,z])<1e-12),None)
        if matching is None:
            matching={"XZ":[x,z],"addresses":[]}
            plan_groups.append(matching)
        matching["addresses"].append([row["C"],row["L"]])
    assert [len(group["addresses"]) for group in plan_groups]==[2,4]
    quantum=Decimal("0.000000001")
    def ninths(value):
        return Decimal(str(value)).quantize(quantum)
    marked = next(row for row in data if row["C"]==0 and row["L"]==114)
    human_residual = ninths(abs(marked["signedHeightA"])) - FOUR - ninths(helix)
    return {
        "crossings":data,"planGroups":plan_groups,"vertexControls":vertex_controls(civic,coil),"civic":civic,"coil":coil,
        "coilDiagnostic":{"centerXZ":[3,-3],"radius":1.5,"pitchPer96":-1,"archivedSampleFit":fit_error},
        "humanRoundedDelta":str(human_residual),"helix24to27":helix,"sampled24to27":chords,
        "VII":{"continuous":marks["continuous"][0],"sampled":marks["registry_27_to_24"][0]["length"]},
        "assembledRibbon":marks["registry_27_to_24"][2]["length"],
        "phase":marks["filed_phase"],"marks24to27":marks["marks_layering"],
    }


def w_rotation(point, signed):
    x,y,z=point
    angle=math.radians(signed)
    u,v=y-2.4,z+1
    return [x,2.4+u*math.cos(angle)-v*math.sin(angle),-1+u*math.sin(angle)+v*math.cos(angle)]


def closest_ideal_face(point,start_degrees,travel):
    """Distance to the detached bounded sweep stopped at first stock."""
    x,y,z=point
    u,v=y-2.4,z+1
    minimum,maximum=sorted([start_degrees,start_degrees+travel])
    bearing=math.degrees(math.atan2(v,u))
    candidates=[minimum,maximum]
    candidates.extend(d for d in (bearing-360,bearing,bearing+360) if minimum<=d<=maximum)
    choices=[]
    for theta in candidates:
        sine,cosine=math.sin(math.radians(theta)),math.cos(math.radians(theta))
        r=max(0,min(4,u*cosine+v*sine))
        nearest=[max(1,min(5,x)),2.4+r*cosine,-1+r*sine]
        choices.append((math.dist(point,nearest),theta,r,nearest))
    gap,theta,r,nearest=min(choices)
    return {"point":point,"nearest":nearest,"nearestB":b(nearest),"distance":gap,
            "signedTravel":theta-start_degrees,"radiusAlongFace":r}


def leaf_section_controls(crossings,comparisons):
    for crossing in crossings:
        crossing["separateLeafComparisons"]={}
        for name,initial in (("HERE",-90),("Monitor",-180)):
            trial=comparisons[name]
            crossing["separateLeafComparisons"][name]={
                "stockLimit":trial["stock"]["stock"],"stockAngle":trial["angle"],
                "civic":closest_ideal_face(crossing["A"][0],initial,trial["angle"]),
                "layering":closest_ideal_face(crossing["A"][1],initial,trial["angle"]),
                "physicalClearance":None,"mountedLoopSection":None,
            }


def leaf_packet(w, handle, prior, xxv):
    fold=w["fold"]
    W=fold["W"]
    here=fold["crossing"]["registeredFourSquares"][0]
    monitor=[w_rotation(point,-90) for point in here]
    common=fold["common"]
    native=handle["nativeSeam"]
    records={}
    for name, sign, start, opposite, input_key in [
        ("HERE",-1,here,monitor,"left"),("Monitor",1,monitor,here,"right")
    ]:
        stock=fold["motions"][name]["firstStock"]
        angle=sign*stock["travel"]
        before=[w_rotation(point,angle) for point in start]
        recovered=[w_rotation(point,-angle) for point in before]
        residual=max(math.dist(p,q) for p,q in zip(start,recovered))
        assert residual < 1e-12
        records[name]={
            "W":[W[0],W[1]],"angle":angle,"stock":stock,
            "start":start,"oppositeHeld":opposite,"limitedCorners":before,"limitedCornersB":[b(p) for p in before],
            "return":recovered,"residual":residual,
            "arc":[w_rotation(start[2],angle*i/16) for i in range(17)],
            "U13ForcedRigidDisplacement":math.dist(common["appointedU13"],w_rotation(common["appointedU13"],angle)),
            "rigidOuterToeCounterfactuals":{
                label:w_rotation(point,angle) for label,point in common["fourToes"].items()
                if label in ("I11 leading","I16 trailing")
            },
            "nativeAKIMBOOffice":input_key,
            "finiteReceiverAtCrossings":None,
        }
    browser=[]
    for row in prior:
        assert row["build"]==handle["sources"]["native"] and row["exactReturn"]
        assert row["entering"]["turn"]==row["reopened"]["turn"]==0 and row["entering"]["acquired"] is None
        assert row["neutral"]["seam"]==native
        browser.append({key:row[key] for key in ("input","build","before","opened","entering","reopened","exactReturn")} |
                       {"elections":{k:{"firstRefused":v["refusedCross"],"lockedGap":v["lockedCurveGap"],
                                         "exactNeutral":v["exactNeutral"]} for k,v in row["reports"].items()}})
    cloth=xxv["cloth_and_bar"]
    return {
        "comparisons":records,"withholding":{"HERE":here,"Monitor":monitor},
        "U13":common["appointedU13"],"toes":common["fourToes"],"innerGap":common["rawInnerToeGap"],
        "oldRadius":common["radiusToW"],"native":native,"browser":browser,
        "twoPads":xxv["sections"]["native_both_pad_points"],"pinOffers":xxv["plan"]["ground_pin_offers"],
        "fourSquares":fold["crossing"]["registeredFourSquares"],"J06":cloth["J06"],
        "actualMount":None,"heldEndToZERO":None,"mountedLoopOpenings":None,
    }


def main(browser_path):
    archive=HERE.parent
    w=json.loads((archive/"earline-head-cr173-w-seam/evidence.json").read_text())
    handle=json.loads((archive/"earline-head-cr173-handle/evidence.json").read_text())
    xxv=read(BILL,f"{BILL_DIR}/cr173-xxv/replatings/evidence.json")
    result=crossing_packet()
    result["leaves"]=leaf_packet(w,handle,json.loads(browser_path.read_text()),xxv)
    leaf_section_controls(result["crossings"],result["leaves"]["comparisons"])
    (HERE/"evidence.json").write_text(json.dumps(result,indent=2,ensure_ascii=False)+"\n")


if __name__ == "__main__":
    main(Path(sys.argv[1]))
