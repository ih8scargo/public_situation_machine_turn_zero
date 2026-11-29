"""Regenerate the Third Inspectioning from the retained World and detached signed trials."""
from hashlib import sha256
from html import escape, unescape
import json
import math
from pathlib import Path
import re
import runpy
import sys
from urllib.request import urlopen

from joints import build_joints
from standing import plates as standing_plates, standing

HERE = Path(__file__).resolve().parent
ATLAS = HERE.parent
INSPECTION = ATLAS.parent
original = runpy.run_path(str(ATLAS / "build.py"))
model = runpy.run_path(str(HERE / "reinspection.py"))["model"]
line, dot, label, box, frame = (original[k] for k in ("points_line", "dot", "label", "box", "frame"))
BASELINE = "eab9ac18c565112252dd8808f3a69eb2a38b7908"
IMPLEMENTATION = "b5e99618147c71a437fce2957f662bbf31bdd34d"
FIXED = {"ground": 0, "seat": 1, "radius": 1.35, "monitor": -1, "rear": -3.34}
WHEEL = [3, 1.5, -2.48]  # November 25 Wheel Cup and Stringing Line archive survey.


def read(path):
    return json.loads(path.read_text())


def save(path, data):
    path.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n")


def add(a, b):
    return [x+y for x,y in zip(a,b)]


def sub(a, b):
    return [x-y for x,y in zip(a,b)]


def scale(a, v):
    return [x*v for x in a]


def distance_box(point, bounds):
    low, high = bounds
    return math.hypot(*(max(a-p, p-b, 0) for p,a,b in zip(point, low, high)))


def ray_box(start, end, bounds):
    low, high = 0, 1
    for a,b,l,u in zip(start, end, *bounds):
        d = b-a
        if abs(d) < 1e-12:
            if a < l or a > u:
                return None
            continue
        enter, leave = sorted(((l-a)/d,(u-a)/d))
        low, high = max(low,enter), min(high,leave)
        if low > high:
            return None
    return low


def rail(world, live):
    path = HERE / "rail-source.json"
    if live:
        with urlopen(live, timeout=10) as route:
            page = route.read().decode()
        runtime = json.loads(unescape(re.search(r'data-world="([^"]*)"', page)[1]))
        assert runtime["digest"] == world["world"]
        assert runtime["six"]["digest"] == world["rigid_six"]
        save(path, {"world":runtime["digest"], "revision":world["rail_source"], "samples":runtime["rail"]["samples"]})
    data = read(path)
    assert data["world"] == world["world"] and data["revision"] == world["rail_source"]
    assert data["samples"][:41] == world["rail"] and len(data["samples"]) == 169
    for a,b in zip(data["samples"],data["samples"][1:]):
        assert math.isclose(b["distance"]-a["distance"], math.dist(a["point"],b["point"]), abs_tol=1e-12)
    return data["samples"]


def at_distance(samples, length):
    for a, b in zip(samples, samples[1:]):
        if a["distance"] <= length <= b["distance"]:
            t = (length-a["distance"])/(b["distance"]-a["distance"])
            return {"from":a["id"], "toward":b["id"], "parameter":t,
                    "point":add(a["point"],scale(sub(b["point"],a["point"]),t))}
    raise ValueError(length)


def calculate(w, mix, stage, samples):
    foot, seat, eye, table = w["fixed"]["zero_one"][1], stage["standing"]["seat"], w["eye"], stage["standing"]["table"]
    zero = w["fixed"]["zero_one"][0]
    assert eye == stage["standing"]["eye"] and zero == stage["standing"]["zero"]
    assert w["stock"]["cb:seat-back"]["bounds"][1][2] == FIXED["rear"]
    stock = {key:data["bounds"] for key,data in w["stock"].items()}
    trial_stock = {**stock,"wheel-envelope":[[2.72,1.22,-2.52],[3.28,1.78,-2.44]]}
    lateral = [[4.55,1.63,-.65],[4.55,1.63,-2.8],[3.55,1.63,-2.8],[3.55,1.63,-3],eye]
    straight = [[3,1.63,-.65],eye]

    def survey(points, radius):
        count = 80
        measured = []
        for key,bounds in trial_stock.items():
            best = min(distance_box(add(a,scale(sub(b,a),k/count)),bounds)
                       for a,b in zip(points,points[1:]) for k in range(count+1))
            segment_error = max(math.dist(a,b) for a,b in zip(points,points[1:]))/(2*count)
            measured.append((best-radius, best-radius-segment_error, key))
        return min(measured, key=lambda row: row[0])

    approach = {"lateral":lateral, "straight":straight,
                "nominalEyeGauge":.12, "sampledLateral":survey(lateral,.12), "sampledStraight":survey(straight,.12),
                "straightHits":[k for k,v in trial_stock.items() if ray_box(*straight,v) is not None]}
    assert approach["sampledLateral"][1] > 0 and approach["sampledStraight"][0] < 0
    theta = math.acos((FIXED["rear"]-seat[2])/FIXED["radius"])

    def sweep(t):
        return [seat[0],seat[1]+FIXED["radius"]*math.sin(t),seat[2]+FIXED["radius"]*math.cos(t)]

    rear_up, rear_down = sweep(theta), sweep(-theta)
    roof = stock["cb:seat-back"][1][1]
    assert rear_up[1] > roof and rear_down[1] < 0
    ground_hit = math.asin((0-seat[1])/FIXED["radius"])
    aft_delta = -FIXED["radius"]*math.cos(theta)
    framing = {"ground": {"origin":seat, "reference":[0,-1,0], "target":zero,
                          "downForward":sub(zero,seat),
                          "phoneSample":[[3,1.52,-2.15],[3,1,-2.15]]},
               "overhead":{"pivot":seat, "axis":[-1,0,0], "radius":FIXED["radius"], "rearPlane":FIXED["rear"],
                           "degreesAtRear":math.degrees(theta), "approachArc":FIXED["radius"]*theta,
                           "seatVerticalToRearZ":aft_delta, "overRear":rear_up, "underRear":rear_down,
                           "seatBackTop":roof, "positiveMarginOverBack":rear_up[1]-roof,
                           "negativeGroundHitDegrees":math.degrees(ground_hit),
                           "negativeGroundHit":sweep(ground_hit),
                           "samples":[sweep(math.radians(i)) for i in range(0,151,5)],
                           "opposed":[sweep(math.radians(-i)) for i in range(0,151,5)]},
               "lineOfSeatAndRearPlane":[[1.5,seat[1],FIXED["rear"]],[7.5,seat[1],FIXED["rear"]]],
               "monitor":{"z":FIXED["monitor"],"centre":[3,2.4,-1],"u":[1,0,0],"v":[0,1,0],"normal":[0,0,1]},
               "hingeDiscriminant":"Finite overhead opening, steering-column handoff and exact device/body registration remain YELLOW."}
    bisector = scale(add(zero,seat),.5)
    bisector_normal = scale(sub(seat,zero),1/math.dist(zero,seat))
    def signed(point):
        return sum(x*y for x,y in zip(sub(point,bisector),bisector_normal))
    imagined_nose = [3,1.56,-2.88]
    temple = [3.13,1.70,-3.09]
    from_phone = [3,1.52,-2.35]
    gallery_phone = [3,.61,-2.31]
    assert temple[2] < eye[2] and temple[1] > imagined_nose[1]
    assert signed(from_phone)>0 and signed(temple)>0 and signed(gallery_phone)<0
    framing["returns"]={"temple":temple,"noseTrial":imagined_nose,
        "templeBehindEyes":eye[2]-temple[2],"templeAboveNose":temple[1]-imagined_nose[1],
        "bisector":{"origin":bisector,"normal":bisector_normal},
        "seamSigns":[signed(p) for p in (from_phone,temple,gallery_phone)],
        "abbreviatedRetreat":[from_phone,temple],"galleryRetreat":[from_phone,gallery_phone]}
    assert framing["ground"]["downForward"] == [0,-1,1]
    assert seat[2] < FIXED["monitor"] and eye[2] < FIXED["monitor"]

    # Detached rectangular reference cuts; each ring has a flat local orthonormal basis.
    origin = w["gallery"][1]["origin"]
    rings = []
    radius = .9
    for degrees in (0,12,24,36):
        angle = math.radians(degrees)
        c = add(origin,[radius*(1-math.cos(angle)),0,radius*math.sin(angle)])
        u, v, n = [math.cos(angle),0,-math.sin(angle)],[0,1,0],[math.sin(angle),0,math.cos(angle)]
        corners = [add(add(c,scale(u,x*.31)),scale(v,y*.31)) for x,y in ((-1,-1),(1,-1),(1,1),(-1,1))]
        assert all(math.isclose(math.dist(a,b),.62) for a,b in zip(corners,corners[1:]+corners[:1]))
        assert all(abs(sum(x*y for x,y in zip(sub(point,c),n))) < 1e-12 for point in corners)
        rings.append({"address":f"section/{len(rings)}", "degrees":degrees,"center":c,"u":u,"v":v,"n":n,"corners":corners})
    hit = ray_box(rings[0]["center"],rings[-1]["center"],stock["cb:monitor"])
    assert hit is not None
    pocket = {"rings":rings,"radius":radius,"developedArc":radius*math.radians(36),
              "endChord":math.dist(rings[0]["center"],rings[-1]["center"]),"monitorFirstParameter":hit,
              "monitorIntersection":add(rings[0]["center"],scale(sub(rings[-1]["center"],rings[0]["center"]),hit)),
              "witnesses":[{"id":"source/plane","kind":"flat inscription","point":[1.8,1.25,1.2]},
                           {"id":"source/extent","kind":"outstanding material","point":[3.3,1.65,1.8]},
                           {"id":"source/unfashioned","kind":"unfashioned interval","point":[4.65,1.2,2.2]}],
              "occluder":[[2.95,1.15,1.1],[3.27,2.15,1.5]],"frontEye":[3,1.72,-1.5],"sideEye":[5.8,1.72,1.05]}
    hidden = pocket["witnesses"][1]["point"]
    assert ray_box(pocket["frontEye"],hidden,pocket["occluder"]) is not None
    assert ray_box(pocket["sideEye"],hidden,pocket["occluder"]) is None
    # Compare projecting each role through immutable source references with 4:1.5 paired increments.
    q = scale([3,0,1],1/math.sqrt(10))
    table_ground = [table[0],0,table[2]]
    upstream = add(foot,scale(q,4))
    top = stock["cb:table"][1][1]
    ta, tb = [table[0]-.75,top,table[2]+.85],[table[0]+.75,top,table[2]+.85]
    xt_marks = [[4.5,top,table[2]],[table[0],top,table[2]],[7.5,top,table[2]]]
    assert math.isclose(math.dist(upstream,foot),4) and math.isclose(math.dist(ta,tb),1.5)
    arch = {"groundFrom":upstream,"groundTo":foot,"tableFrom":ta,"tableTo":tb,"tableNativeMarks":xt_marks,
            "groundUnitTowardHere":scale(q,-1),"pairedScale":3/8, "inverseScale":8/3,
            "groundIndependentDistanceFromTableProjection":math.dist(table_ground,foot),
            "directTableProjectionOvershoot":4-math.dist(table_ground,foot),
            "tableChordRadialRange":[.85,math.hypot(.75,.85)], "tableRadialBoreAndRim":[.32,1.5]}
    cup = mix["collar"]["cup_pivot"]
    mouth = [3.62,1.48,-2.62]  # Hook proxy from archived Cup line, not mouthpiece registration.
    needle = [[2.3,1.2,-1.4],[2.3,1.55,-1.4]]
    assembly = {"wheel":WHEEL,"wheelTrialAxis":[0,0,1],"rearCup":cup,"hookProxy":mouth,
                "needle":needle,"needleRadius":.015,"rearCupDistanceToHub":math.dist(cup,WHEEL),
                "needleDistanceOffHubAxis":math.hypot(needle[0][0]-WHEEL[0],WHEEL[1]-min(max(WHEEL[1],needle[0][1]),needle[1][1])),
                "needleDirection":[0,1,0],"trialBore":.04,"trialBoreMargin":.04-.015,
                "cloth":mix["collar"]["cloth_four_points"],"hookBudget":.393036,
                "hookAllocation":[[.159164,0,.233872],[.236746,0,.156290],[.393036,0,0],[.236746,.156290,0]]}
    assert all(math.isclose(sum(a),assembly["hookBudget"]) for a in assembly["hookAllocation"])
    return {"baseline":BASELINE,"implementation":IMPLEMENTATION,"world":w["world"],"pose":w["frozen"],"six":w["rigid_six"],
            "seat":seat,"eye":eye,"table":table,"zero":zero,"foot":foot,"fixed":FIXED,"bounds":stock,
            "railRevision":w["rail_source"],"rail":samples,"bunkhouseTies":{n:at_distance(samples,n) for n in (3,6,12)},
            "approach":approach,"framing":framing,"pocket":pocket,"accounting":arch,"assembly":assembly,
            "shoeTrial":{"receiverWidth":.12,"widths":[.08,.10,.14],"margins":[.02,.01,-.01]},
            "atlasIITurns":read(ATLAS/"continuity.json")["reverse"]}


def plates(data):
    made = []

    def put(file,title,sub,body,footer):
        (HERE/"plates"/(file+".svg")).write_text(frame(len(made)+1,title,sub,body,footer))
        made.append((file,title))

    a, b, c, e = (data[k] for k in ("approach","framing","pocket","assembly"))
    active=data["reinspection"]
    f=active["rhythm"]
    plan = lambda p:(98+83*(p[0]-1.5),123-61*p[2])
    yz = lambda p:(83+108*(p[2]+4.3),301-64*p[1])
    table = data["table"]
    body = line(list(map(plan,a["lateral"])), "proposal") + line(list(map(plan,a["straight"])), "withheld")
    z = data["bounds"]["cb:monitor"]
    body += line(list(map(plan,[z[0],[z[1][0],z[0][1],z[0][2]]])))
    pan=data["bounds"]["cb:seat"]
    lo,hi=pan
    body += line([plan(q) for q in (lo,[lo[0],lo[1],hi[2]],hi,[hi[0],hi[1],lo[2]],lo)])
    body += line(list(map(plan,[data["zero"],data["foot"]])))
    body += line([plan([2.72,1.5,-2.48]),plan([3.28,1.5,-2.48])],"proposal")
    body += dot(plan(e["wheel"]),"Wheel",dx=-64,dy=8) + dot(plan(data["seat"]),"Seat / proposed receiver",dx=10,dy=27)
    body += dot(plan(data["zero"]),"XT / ZERO",dx=-80,dy=-9)
    body += box(497,125,"Place FOR the Human",["Lateral trial approaches outside monitor span.", "Straight control hits retained monitor and Wheel.", "Eye-line survey, independent of whole-body fit."],width=349)
    body += box(497,248,"CLASPING · UN-CLASPING",["Registered Seat and Post remain.", "Release of Regarding retains attachment witness."],"proposal",349)
    put("a-approaching","A · Approaching, entering and seating","Plan XZ · native stock and proposed entry comparison.",body,"The actual aperture and latch still require an embodied and occupied-clearance test")

    body = line(list(map(yz,b["overhead"]["samples"])),"proposal")
    body += line(list(map(yz,b["overhead"]["opposed"][:11])),"withheld")
    body += line([yz([3,0,-4]),yz([3,0,-1])])
    body += line([yz([3,1,-4]),yz([3,1,-1])],"reference")
    body += line([yz([3,0,b["overhead"]["rearPlane"]]),yz([3,3,b["overhead"]["rearPlane"]])],"reference")
    body += line(list(map(yz,[data["seat"],data["zero"]])))
    body += line(list(map(yz,b["ground"]["phoneSample"])),"proposal")
    body += dot(yz(b["ground"]["phoneSample"][1]),"Phone meets Seat plane",dx=7,dy=-11)
    body += dot(yz(data["seat"]),"Seat ONE",dx=7,dy=-11) + dot(yz(data["zero"]),"Ground / ZERO",dx=7,dy=18)
    body += dot(yz(b["overhead"]["overRear"]),"Earlier overhead clearance",dx=7,dy=-11)
    body += dot(yz(active["body"]["pivot"]),"Default body pivot",dx=-103,dy=-3)
    body += line([yz(s["eye"]) for s in active["body"]["samples"]],"native")
    body += box(500,123,"Two independently appointed references",["Ground at y=0 · Seat plane at y=1.","Back-of-Seat proxy z=−3.34.","Both orders preserve same frames and seam."],width=344)
    body += box(500,241,"Signed sweep",["Positive sweep clears near back plane in section.","Opposed sweep reaches Ground before it."],"proposal",344)
    put("b-rooming","B · Opening THIS ONE ROOMING","Section +Z right, +Y up. Attached monitor is a separate chart.",body,"Bodily pivot is distinct from the earlier clearance comparator · optional registrations commute")

    p = lambda x:(169+122*(x[0]-3)+68*(x[2]+1.035),284-87*(x[1]-2.4)-79*(x[2]+1.035))
    body = "".join(line([p(x) for x in r["corners"]+[r["corners"][0]]], "proposal" if i else "native") for i,r in enumerate(c["rings"]))
    for j in range(4):
        body += line([p(r["corners"][j]) for r in c["rings"]],"proposal")
    body += box(468,125,"One aperture · four Flat sections",[".62 square edges, individually planar.","Normals step 0°, 12°, 24°, 36°.", "Curvature belongs to the section relation."],width=375)
    body += box(468,247,"YT axle correspondence",["The axis crosses THROUGH the monitor.","Finite mounted interference stays YELLOW."],"withheld",375)
    put("c-bellows","C · Regarding Ball and EN-Voluming","Source aperture center anchors a detached square bellows comparison.",body,"Casting may appoint COB TOWARD HERE while Human and aperture remain fixed")

    body = ""
    for i,(key, data_point, title) in enumerate([
        ("P",data["eye"],"Eye / Regarding"),("W",e["wheel"],"Steering Wheel"),("S",e["rearCup"],"Rear Sounding Cup"),
        ("H",e["hookProxy"],"Telephone Hook proxy"),("Q",e["needle"][0],"Needle root"),("T",table,"Table THREE")]):
        body += dot(yz(data_point),key,dx=7 if i%2==0 else -19,dy=-9 if i%2==0 else 13)
        body += label(508,138+29*i,key+" · "+title,13)
    body += line([yz(data["eye"]),yz(b["monitor"]["centre"])],"reference")
    put("d-cab","D · FROM WITHIN the CAB","Signed Seat-level section with readable trace to the monitor.",body,"Take purchase or Regard from TWO · apparatus with a visible face may have its operationing held")

    body = line(list(map(yz,e["needle"]))) + line([yz([3,0,-3]),yz([3,3,-3])],"reference")
    body += "".join(line(list(map(yz,e["cloth"][i:i+2])),"proposal") for i in (0,2))
    body += dot(yz(e["rearCup"]),"Rear Cup",dx=-59,dy=-10)+dot(yz(e["wheel"]),"Hub",dx=4,dy=19)
    body += dot(yz(e["hookProxy"]),"Hook proxy",dx=-44,dy=-17)+dot(yz(e["needle"][0]),"Needle",dx=8,dy=10)
    body += box(496,124,"Two Cup mounting comparisons",["Retain rear Sounding Cup and Telephone Hook.", "Trial coaxial Cup station selects its own bore.", "Existing Needle axis stays orthogonal."], width=349)
    body += box(496,244,"Airplane · Macaroni Ball · Wheel",["Story sculpture shares a visual center.", "Attachment, drive and acoustics are unregistered."],"proposal",349)
    put("e-post","E · Post, Cups and RE-SOUNDING","Sections and proposed assembly · center differences survive YZ projection.",body,"Rear Cloth and Cup surround Human Interpolationing · a common projection does not prove a common axle")

    body = ""
    for x, title, comments in [
        (45, "Historic sculpture", ["Distinct post and Wheel center.", "Telephone box and hook are visible."]),
        (315, "Coaxial alternative A", ["Ideal bore radial margin .025.", "Real Needle is orthogonal and .70 off axis."]),
        (585, "Referred alternative B", ["Retain separately mounted centers.", "Survey directed Mouthpiece and PITTONING."]),
    ]:
        body += box(x,112,title,comments,width=250)
    body += line([(58,257),(260,257)])
    body += dot((80,257),"Post")+dot((167,257),"Wheel")+dot((222,257),"Hook",dy=22)
    body += line([(328,257),(545,257)],"proposal")
    body += line([(415,222),(415,306)])
    body += dot((451,257),"Trial bore",dy=21)
    body += dot((415,236),"Native Needle")
    body += line([(605,275),(661,237),(737,237)],"proposal")
    body += line([(696,304),(760,273),(820,273)],"proposal")
    body += dot((605,275),"Cup")+dot((737,237),"Mouthpiece")+dot((760,273),"Needle section",dy=23)
    put("e-axes","E · Exploded Cup and Needle alternatives","Relational sections. Separation in the exploded witness carries no mounting dimension.",body,
        "See the World-aligned section for measured source coordinates · test centers, apertures and both PITTONINGs independently")

    pp=lambda p:(87+92*(p[0]-2),278+45*(p[2]+3))
    body=line([pp(f["here"]),pp(f["centerSeam"]),pp(f["outer"])],"proposal")
    body += line(list(map(pp,f["tableMarks"]))) + dot(pp(table),"Table center / bore",dx=-52,dy=-12)
    body += dot(pp(f["here"]),"HERE · Seat line",dx=-51,dy=-16)
    body += dot(pp(f["centerSeam"]),"SEAM · 1.5",dx=-60,dy=-8)
    body += dot(pp(f["outer"]),"OVER ACROSS · THREE",dx=-50,dy=-12)
    body += box(527,126,"Six successive Regardings",["THREE · ONE-AND-A-HALF", "THREE · ONE-AND-A-HALF", "THREE · ONE-AND-A-HALF"],width=321)
    body += box(527,252,"Separate Table disposition",["Human steps THROUGH 1.5.", "Table then comes TOWARD HERE 1.5."],"proposal",321)
    put("f-extents","F · THREE / ONE-AND-A-HALF","Corrected Regarding extents, viewed on two signed reference courses.",body,
        "Contraption SIX is invariant · EIGHTH Snail House is distinct · no mechanical transmission established")

    body=""
    project=lambda p:(88+57*(p[0]-.5),307-27*(p[2]+6.5))
    rooms=active["roomings"]
    body += line([project(r["edge"]) for r in rooms+[rooms[0]]],"reference")
    for i,r in enumerate(rooms):
        body += line([project(data["eye"]),project(r["edge"])],"proposal")
        body += dot(project(r["edge"]),f'{i+1:02d}')
    body += dot(project(data["eye"]),"FROM HERE",dy=24)
    body += box(586,113,"EIGHT ROOMING options",["Native corner/edge antecedents.", "Unequal bearings from TWO.", "No installed rooms or equal spacing."],width=256)
    body += box(586,232,"Working Pocketing",["First 1.5 along selected ray.", "Next follows actual preview Tail and cap."],"proposal",256)
    put("f-roomings","F · EIGHT ROOMINGs and Pocketing alignment","World XZ cross-section at retained Eye level.",body,
        "Regarding Wheel selects ROOMING · Steering Wheel aligns Pocketing TOWARD unchanged near aperture")

    st=active["staging"]
    p=lambda q:(38+116*(q[0]-.8)+62*(q[2]+3.5),333-66*q[1]-12*(q[2]+3.5))
    body=line([p(q) for q in st["passage"]],"proposal")+line([p(q) for q in st["cushionPath"]],"withheld")
    for index,name,dx,dy in ((0,"Mouth",15,-15),(1,"Down under",-60,17),(3,"Floor",-36,15),(4,"Cage",13,13),(7,"Door",14,9),(8,"Longhouse",20,-3)):
        body += dot(p(st["passage"][index]),name,dx=dx,dy=dy)
    body += box(542,119,"Mouth → Cage / Longhouse",[
        f"Cage direct {st['directCage']:.3f} · along {st['developedCage']:.3f}",
        f"Longhouse direct {st['directGallery']:.3f} · along {st['developedGallery']:.3f}",
        f"XY projected {st['projectedCage']:.3f} / {st['projectedGallery']:.3f}",
    ],width=304)
    body += box(542,245,"Cushion / cage",["Keep outer bounds fixed.","Pan blocks proposed .30 portal.","Read single .25 cage and both toes."],"withheld",304)
    put("d-staging","D · Mouth, Cushion and Staging","Signed conjunction of native anchors and proposed connections.",body,
        "Flat drafting remains available without POOFING · no fitted transfer is inferred from succession")

    body = box(42,124,"Retained",["Appointment FROM HERE", "SIX, Seat, monitor and source line"],width=250)
    body += box(311,124,"Morphed and inherited",["Telephone Hook / RE-SOUND", "Capture and Regathering"],width=250)
    body += box(578,124,"Retired and unresolved",["Doll rider retired", "Historical COB rider in custody"],"withheld",250)
    body += box(148,244,"Return to the shelf at the point of use",["See Garage register by apparatus and WHAT FOR.","Read the conflicting histories before reusing a mount."],"proposal",578)
    put("g-garage","G · Spare Parts Garage","Archaeology organized by consequential office and explicitly retained ancestry.",body,"A retired role, retained source and useful new reading may coexist")

    body = line([plan([1.6,0,-3]),plan([5.6,0,-3])],"reference")
    body += dot(plan(data["seat"]),"FOR standing UP seated UPON",dx=-153,dy=23)
    body += dot(plan(e["wheel"]),"Regard available course",dx=14,dy=10)
    body += dot(plan(data["table"]),"Fashion UPON Table",dx=-98,dy=-10)
    body += dot(plan(b["monitor"]["centre"]),"Projectioning corresponds Groundward",dx=-80,dy=-13)
    body += box(526,118,"THIS ONE PLACE FOR",["THIS ONE CONSTITUTIONING HUMAN","FROM HERE"],width=322)
    body += box(526,226,"Human-facing Flat sequence",["Approach → come aboard → survey → fashion.","Source, mounting and operation are distinct."],"proposal",322)
    put("h-flat","H · Flat Presentationing toward the maintained Atlas","Proposed inscriptioning positions on a plan, for Human determination.",body,"The commissioned name is reserved for the maintained Atlas after Human issuance")
    return made


def main():
    w=read(ATLAS/"source-world.json")
    m=read(INSPECTION/"mixing-chamber-witness.json")
    s=read(INSPECTION/"stage-apron-rooming-witness.json")
    assert w["world"] == m["native_world_digest"] == s["worldDigest"] and w["frozen"] == s["frozenPoseDigest"]
    data=calculate(w,m,s,rail(w,sys.argv[1] if len(sys.argv)>1 else None))
    data["sourceDigests"]={p.name:sha256(p.read_bytes()).hexdigest() for p in
                          (ATLAS/"source-world.json",INSPECTION/"mixing-chamber-witness.json",INSPECTION/"stage-apron-rooming-witness.json",HERE/"rail-source.json")}
    data["reinspection"] = model(w,data,m,ray_box)
    save(HERE/"measurements.json",{k:v for k,v in data.items() if k!="rail"})
    data["joints"] = build_joints(w, data, m)
    save(HERE/"joints-witness.json", data["joints"])
    data["standing"] = standing(w, data)
    save(HERE/"standing-witness.json", data["standing"])
    standing_plates(HERE/"plates", data["standing"])
    data["plates"] = plates(data)
    data["offices"] = [
        [cell.strip() for cell in row.strip("|").split("|")]
        for row in (HERE/"cab.md").read_text().splitlines() if row.startswith("| C") and row[3:5].isdigit()]
    html=(HERE/"viewer.in.html").read_text()
    html=html.replace("@@JOINTS@@", (HERE/"joints.in.html").read_text())
    html=html.replace("@@JOINTS_JS@@", (HERE/"joints.js").read_text())
    html=html.replace("@@REINSPECTION@@", (HERE/"reinspection.in.html").read_text())
    html=html.replace("@@REINSPECTION_JS@@", (HERE/"reinspection.js").read_text())
    (HERE/"viewer.html").write_text(html.replace("@@DATA@@",json.dumps(data,ensure_ascii=False,separators=(",",":")).replace("<","\\u003c")))


if __name__ == "__main__":
    main()
