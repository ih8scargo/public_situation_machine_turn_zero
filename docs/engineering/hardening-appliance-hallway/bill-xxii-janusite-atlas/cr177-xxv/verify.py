"""Independent CR-177 source comparisons. Run from the repository root."""
import csv
import json
import math
from pathlib import Path
import runpy

HERE = Path(__file__).resolve().parent
prior = runpy.run_path(str(HERE.parent / "cr175-xxv/verify.py"))
source, point_b, point_a, add, sub, unit, dot, times, cross, hit = (
    prior[name] for name in ("source", "point_b", "point_a", "add", "sub", "unit",
                             "dot", "times", "cross", "segment_hit")
)
NATIVE = prior["BUILD"]
JUNCTION = "6013332ed5144dd78393527532f4a4f411764567"
STATIONS = "621953e4adc7a9d8f26f24c6fc0bf655521ef706"
FIVE = "689d131317b598d255daec239464ac915d81090b"
ATLAS = "docs/architecture/inspectioning/one-working-machine"
GOBBS = "docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing"
WORLD = "docs/architecture/inspectioning/machine-atlas/source-world.json"
CARDS = "priv/grounding/eighteenth/configurationings.json"
RAIL = f"{ATLAS}/motor-witness.json"
UVW = ((1,0,0),(0,0,-1),(0,1,0))
UPRIGHT = ((1,0,0),(0,1,0),(0,0,1))
EPS = 1e-9


def same(a, b):
    assert math.dist(a, b) < EPS, (a, b)


def place(coords, origin, frame):
    result = origin
    for component, axis in zip(coords, frame, strict=True):
        result = add(result, times(component, axis))
    return result


def invert(point, origin, frame):
    return tuple(dot(sub(point, origin), axis) for axis in frame)


def rectangle(left, right, low, high, z):
    return ((left,low,z),(right,low,z),(right,high,z),(left,high,z))


def board(plate, items):
    origin = source(NATIVE, prior["SURVEY"])["table"]["point"]
    # The tabletop is a repeatable datum for this detached trial, not a new mounting.
    mark = (1.25,-.75,0)
    raised = (1.25,-.75,.18)
    unraised_a = place(mark, origin, UVW)
    raised_a = place(raised, origin, UVW)
    upright_a = place(raised, origin, UPRIGHT)
    same(invert(raised_a, origin, UVW), raised)
    same(invert(upright_a, origin, UPRIGHT), raised)
    same(point_a(point_b(upright_a)), upright_a)
    for frame in (UVW, UPRIGHT):
        same(cross(frame[0], frame[1]), frame[2])
    assert unraised_a[0::2] == raised_a[0::2]
    wrong = place((*raised[:2], 0), origin, UPRIGHT)
    assert abs(math.dist(wrong, upright_a)-.18) < EPS

    lo, hi = plate["stock"]["cb:monitor"]["bounds"]
    left, low, front = lo
    right, high, back = hi
    faces = {
        "front":rectangle(left,right,low,high,front),
        "rear":rectangle(left,right,low,high,back),
        "underside":((left,low,front),(right,low,front),(right,low,back),(left,low,back)),
    }
    eye, target = source(NATIVE, prior["BELLOWS"])["bellows"][3]["sight"]
    ray = sub(target, eye)
    cuts = {name:hit(eye, ray, face) for name,face in faces.items()}
    assert cuts["front"]["finite"] and cuts["rear"]["finite"]
    assert cuts["front"]["t"] < cuts["rear"]["t"] < 1
    assert abs(cuts["front"]["t"]-.797912844) < EPS
    assert not cuts["underside"]["finite"] and cuts["underside"]["t"] < 0
    rear_reverse = hit(target, times(-1,ray), faces["rear"])
    same(rear_reverse["point"], cuts["rear"]["point"])
    assert abs(rear_reverse["t"]+cuts["rear"]["t"]-1) < EPS
    wrong_direction = hit(eye,times(-1,ray),faces["rear"])
    assert not wrong_direction["finite"] and wrong_direction["t"] < 0
    moved = tuple(add(p,(right-left,0,0)) for p in faces["rear"])
    moved_cut = hit(eye,ray,moved)
    assert not moved_cut["finite"] and moved_cut["uv"][0] < 0
    rear_b = hit(point_b(eye),sub(point_b(target),point_b(eye)),tuple(map(point_b,faces["rear"])))
    same(rear_b["uv"],cuts["rear"]["uv"])

    # Read consecutive complete turns from the placed coil. Equal plan within source precision.
    coil = source(NATIVE, f"{ATLAS}/operating-witness.json")["assembly"]["coil"]
    low_turn, high_turn = coil[96], coil[0]
    same(low_turn[0::2],high_turn[0::2])
    assert abs(high_turn[1]-low_turn[1]-1) < EPS
    return {
        "origin":origin,"spans":[6,4],"flatBasis":UVW,"uprightBasis":UPRIGHT,
        "markLocal":raised,"flatA":raised_a,"flatLimitA":unraised_a,"uprightA":upright_a,
        "uprightB":point_b(upright_a),"incorrectZeroDepthError":math.dist(wrong,upright_a),
        "eye":eye,"section":target,"fixedCamera":items["table-camera"]["point"],
        "stanchion":[[3,0,-3],[3,6,-3]],
        "monitorFaces":faces,"cuts":cuts,"rearReverse":rear_reverse,
        "rearInB":rear_b,"rearWrongDirection":wrong_direction,"rearShifted":moved_cut,
        "coil":{"samples":[96,0],"comparisonOrder":"HelicalNext station 0 then 8",
                "samePlanDifferentHeight":[low_turn,high_turn],"rise":1},
    }


def motor_cards():
    cards = source(NATIVE,CARDS)
    objects = cards["things"]
    faces = cards["configuration"]
    identities = {face["id"]:face for face in faces}
    assert len(faces)==len(identities)==20
    index = {}
    report = []
    joins = []
    all_residuals = []
    for row in sorted(faces,key=lambda f:(f["ordinal"],f["course"]!="here")):
        course, number = row["course"],row["ordinal"]
        key = row["id"]
        office = row["object"]
        side = "A" if course=="here" else "B"
        other = identities[row["returnTo"]]
        assert other["course"]!=course and other["ordinal"]==number and other["returnTo"]==key
        assert row["register"]==f"rail-line/{number}" and row["source"]["entry"]==row["register"]
        assert row["paths"]==other["paths"] and row["face"]!=other["face"]
        assert row["anchoredTurnIndex"] is None
        geometry = [
            max(math.dist(point_b(a),b),math.dist(point_a(b),a))
            for native_path, signed_path in zip(row["paths"],row["across"],strict=True)
            for a,b in zip(native_path,signed_path,strict=True)
        ]
        assert max(geometry)<EPS
        all_residuals.extend(geometry)
        prefix=f"eighteenth:configuration/{course}/"
        comes_from = prefix+str(number-1) if number else None
        goes_to = prefix+str(number+1) if number<9 else None
        signed_path = row["paths"][0] if side=="A" else row["across"][0]
        if goes_to:
            coming=identities[goes_to]
            paths=coming["paths"] if side=="A" else coming["across"]
            join=math.dist(signed_path[-1],paths[0][0])
            assert join<EPS
            joins.append(join)
        locality = objects[office]
        index.setdefault(office,[]).append(key)
        report.append({
            "card":number,"chart":side,"face":key,"locality":office,"register":row["register"],
            "locality_id":locality["id"],"filed_title":row["title"],"previous":comes_from,
            "next":goes_to,"counterpart":row["returnTo"],"source":row["source"]["path"],
            "entering":signed_path[0],"succeeding":signed_path[-1],
            "signed_offset":sub(signed_path[-1],signed_path[0]),
            "frame":"native A; B=(x+3,z+5.02,.4-y)",
            "finite_geometry":"filed probe path and ordered face",
            "receiver":"fitted receiver unbound","law":"ProjectioningLaw.read is separate; per-face station-law binding unproved",
            "consumer":"CardMotor.view: active source, previous and counterpart",
            "return":"CardMotor regarding Return; counterpart uses exact returnTo",
            "max_inverse":max(geometry),
        })
    assert len(joins)==18
    assert len(index)==9 and len(index["ninth"])==4
    assert sum(len(entries) for entries in index.values())==20
    return cards, {"faces":report,"localityToFaces":index,
        "otherFiledThings":sorted(set(objects)-set(index)),
        "maxAdjacentResidual":max(joins),"signedSamples":len(all_residuals),
        "maxChartResidual":max(all_residuals)}


def stations():
    row = source(NATIVE,f"{ATLAS}/motor-witness.json")["composition"]["arc"]
    assert row["id"]=="cb:EIGHT-region-7"
    archived = source(STATIONS,f"{ATLAS}/round-one/cr171.json")["station"]
    assert row["stations"]==[24,28] and row["points"]==archived["full_vii_A"]["path"]
    sequence = row["points"][:4]
    reciprocal = list(map(point_b,sequence))
    for a,b in zip(sequence,archived["full_vii_B"]["path"][:4],strict=True):
        same(a,point_a(b))
    steps=[sub(b,a) for a,b in zip(sequence[:-1],sequence[1:],strict=True)]
    backward=list(reversed(sequence))
    for signed, reverse in zip(reversed(steps),
                               (sub(b,a) for a,b in zip(backward[:-1],backward[1:],strict=True)),strict=True):
        same(signed,times(-1,reverse))
    pan = archived["blocked24"]["nativeStation24"]
    assert pan["margin"] < 0 and math.dist(pan["point"],sequence[0])>1
    assert math.dist(sequence[0],reciprocal[0])>1
    assert math.dist(sequence[1],sequence[2])>EPS
    return {"source":row["id"],"indices":[24,25,26,27],"A":sequence,"B":reciprocal,
        "reverse":[27,26,25,24],"steps":steps,"sampled":sum(math.hypot(*s) for s in steps),
        "developedReference":archived["circular_length"],"nextBoundary28":row["points"][4],
        "panWrongStation24":pan,"pan24Offset":math.dist(pan["point"],sequence[0]),
        "wrongChart24Offset":math.dist(reciprocal[0],sequence[0]),"nativeGaugeBinding":None}


def junction():
    filed = source(JUNCTION,f"{GOBBS}/cr176-junction/evidence.json")
    prior_turn = source(prior["SEAL"],prior["FILED"])["chain"]["steps"][0]
    before, after = filed["before"],filed["after"]
    prepared = filed["prepared"]
    assert before==after and filed["fullStandingEqual"]
    assert (before["turn"],before["sequence"],before["revision"])==(0,7,1)
    assert before["receipt"] is before["isolatedExtent"] is filed["nativeGaugeArrival"] is None
    assert all(value is None for value in filed["sourceComparisons"].values())
    assert prepared["draft_revision"]==prior_turn["receipt"]["revision"]
    assert prepared["pocket"]==prior_turn["consumed"]["aperture"]
    assert prepared["address"]==prior_turn["consumed"]["address"]
    assert prior_turn["receipt"]["turn"]==1 and prior_turn["account"]["issued"]==1
    assert len(filed["browser"]["observations"])==2
    return {"nativeBuild":filed["build"],"route":filed["route"],"holding":filed["holding"],
        "file":filed["authoredFile"],"previewRevision":prepared["draft_revision"],
        "pocket":prepared["pocket"],"address":prepared["address"],"marks":prepared["mark_count"],
        "beforeAfterEqual":True,"turn":0,"sequence":7,"revision":1,"receipt":None,"account":None,
        "firstRefusal":filed["firstRefusal"],"gauge":filed["nativeGaugeStation"],
        "gaugeBinding":None,"predecessorComparison":{"turn":1,"motor":[8,9],"issued":1,
          "roomingRevisions":prior_turn["roomRevisions"],"separateOccurrence":True}}


def frame_for(tangent, reference):
    side = unit(cross(reference,tangent))
    return tangent,side,cross(tangent,side)


def closest_segments(p, q, a, b):
    """Closest points on both closed intervals, including corners and interior."""
    u, v, w = sub(q,p), sub(b,a), sub(p,a)
    uu, uv, vv = dot(u,u), dot(u,v), dot(v,v)
    assert min(uu,vv)>EPS**2
    clamp = lambda t: min(1,max(0,t))
    candidates = [
        (0,clamp(dot(w,v)/vv)), (1,clamp(dot(add(w,u),v)/vv)),
        (clamp(-dot(w,u)/uu),0), (clamp(dot(sub(v,w),u)/uu),1),
    ]
    determinant = uu*vv-uv*uv
    if determinant>EPS*uu*vv:
        s=(uv*dot(v,w)-vv*dot(u,w))/determinant
        t=(uu*dot(v,w)-uv*dot(u,w))/determinant
        if 0<=s<=1 and 0<=t<=1:
            candidates.append((s,t))
    rows=[]
    for s,t in candidates:
        road, gauge=add(p,times(s,u)),add(a,times(t,v))
        rows.append({"roadT":s,"gaugeT":t,"roadA":road,"gaugeA":gauge,
                     "distance":math.dist(road,gauge)})
    return min(rows,key=lambda row:row["distance"])


def road_gauge():
    filed = source(FIVE,"docs/engineering/hardening-appliance-hallway/bill-xxii-janusite-atlas/invariant-gallery-cr162-xxv.json")["retained_02"]["road"]
    first = source(prior["SEAL"],prior["FILED"])["chain"]["steps"][0]["receipt"]
    registered = first["headTail"]["road"]
    assert filed["registration"]==registered["registration"] and filed["receivingAddress"]==registered["receivingAddress"]
    path=filed["path"]
    same(path[-1],first["headTail"]["tail"]["point"])
    same(path[-2],first["headTail"]["tail"]["from"])
    office=source(NATIVE,f"{ATLAS}/fourteenth-gauge-office.json")["returnSection"]
    a,b=office["fromThere"],office["towardTwo"]
    up=(0,1,0)
    g=frame_for(unit(sub(b,a)),up)
    r=frame_for(unit(sub(path[1],path[0])),up)
    end=frame_for(unit(sub(path[-1],path[-2])),up)
    controls=[]
    length=0
    for i,(p,q) in enumerate(zip(path[:-1],path[1:],strict=True)):
        step=math.dist(p,q)
        f=closest_segments(p,q,a,b)
        rev=closest_segments(q,p,b,a)
        sign=closest_segments(point_b(p),point_b(q),point_b(a),point_b(b))
        same(f["roadA"],rev["roadA"])
        same(f["gaugeA"],rev["gaugeA"])
        same(f["roadA"],point_a(sign["roadA"]))
        same(f["gaugeA"],point_a(sign["gaugeA"]))
        assert abs(f["roadT"]+rev["roadT"]-1)<EPS
        assert abs(f["gaugeT"]+rev["gaugeT"]-1)<EPS
        controls.append({"segment":[i,i+1],"startExtent":length,"endExtent":length+step,
                         **f,"roadExtent":length+step*f["roadT"],
                         "reverseRoadT":rev["roadT"],"reverseGaugeT":rev["gaugeT"]})
        length+=step
    assert abs(length-registered["developed"])<EPS
    nearest=min(controls,key=lambda row:row["distance"])
    assert nearest["distance"]>EPS

    transforms=[]
    for name,origin,frame in (("begin-forward",path[0],r),("begin-reverse",path[-1],end)):
        translation=invert(origin,a,g)
        matrix=[[dot(v,w) for v in frame] for w in g]
        for world_point in path:
            local=invert(world_point,origin,frame)
            gauge_local=tuple(dot(row,local)+t for row,t in zip(matrix,translation,strict=True))
            same(gauge_local,invert(world_point,a,g))
            residual=sub(gauge_local,translation)
            inverse=tuple(dot(col,residual) for col in zip(*matrix,strict=True))
            same(local,inverse)
        transforms.append({"scope":name,"roadOriginA":origin,"roadFrameA":frame,
                           "matrix":matrix,"translation":translation,
                           "directionSign":1 if name=="begin-forward" else -1})
    stock=office["seatBack"]["bounds"]
    [left,low,near],[right,high,far]=stock
    cuts=[]
    for z in (near,far):
        face=rectangle(left,right,low,high,z)
        gauge_hit=hit(a,sub(b,a),face)
        assert gauge_hit["finite"]
        assert not any((cut:=hit(p,sub(q,p),face)) and cut["finite"]
                       for p,q in zip(path[:-1],path[1:],strict=True))
        cuts.append(gauge_hit)
    travel = .9 / (2*120**2)
    first_points = [add(path[0],times(travel,r[0])),add(path[-1],times(-travel,end[0]))]
    first_ticks = [closest_segments(p,q,a,b) for p,q in zip([path[0],path[-1]],first_points,strict=True)]
    assert all(tick["distance"]>EPS for tick in first_ticks)
    return {"road":registered["identity"],"roadRegistration":registered["registration"],
        "referenceTurn":1,"receivingAddress":registered["receivingAddress"],
        "pathA":path,"pathB":list(map(point_b,path)),"developed":length,
        "gaugeOriginA":a,"gaugeTowardA":b,"gaugeFrameA":g,"transforms":transforms,
        "comparison":"Rigid coordinate re-expression only. No relocation or fitted coupling.",
        "finiteSegments":controls,"nearest":nearest,"gaugeOwnSeatBackCuts":cuts,
        "roadSeatBackCrossings":0,"firstTickComparison":first_ticks,
        "stationArrival":None}


def main():
    cards, crosswalk = motor_cards()
    result={
        "board":board(source(NATIVE,WORLD),cards["things"]),
        "stations":stations(),"motor":crosswalk,"junction":junction(),"roadGauge":road_gauge(),
        "five":source(FIVE,f"{ATLAS}/round-one/cr176-five-readback.json")["five"],
    }
    with (HERE/"crosswalk.csv").open("w",newline="") as stream:
        faces=result["motor"]["faces"]
        writer=csv.DictWriter(stream,fieldnames=list(faces[0]),lineterminator="\n")
        writer.writeheader()
        writer.writerows(faces)
    print(json.dumps(result,indent=2,allow_nan=False))


if __name__=="__main__":
    main()
