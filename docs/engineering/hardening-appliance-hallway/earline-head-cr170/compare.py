"""Reproduce detached CR-170 fold, source-Toe and Tail/Post comparisons."""
import argparse
import json
import math
import sys
from pathlib import Path

ROOT=Path(__file__).resolve().parent
CR169=ROOT.parent/"earline-head-cr169"
sys.path.insert(0,str(CR169))
from compare import add, chart_b, dot, norm, scale, signed_route, sub, unit, vector_b

LAST=json.loads((CR169/"evidence.json").read_text())
FOOT=json.loads((CR169/"footing-evidence.json").read_text())
EPS=1e-9


def close(a,b):
    return norm(sub(a,b))<EPS


def centroid(points):
    return [sum(vals)/len(points) for vals in zip(*points)]


def rotate_x(q,pivot,angle):
    x,y,z=sub(q,pivot)
    c,s=math.cos(angle),math.sin(angle)
    return add(pivot,[x,c*y-s*z,s*y+c*z])


def extents(points):
    return [list(map(min,zip(*points))),list(map(max,zip(*points)))]


def distance_box(a,b):
    return norm([max(x0-y1,y0-x1,0) for x0,x1,y0,y1 in zip(a[0],a[1],b[0],b[1])])


def fold_stock(interval, bounds, seam):
    # A zero-thickness filled quadrant sweep of the filed FOUR face. In the
    # fixed YZ section use drop d = W_y-y and inward depth z = W_z-z.
    w_y,w_z=seam[1:]
    low,high=bounds
    x0=max(interval[0],low[0])
    x1=min(interval[1],high[0])
    d0,d1=max(0,w_y-high[1]),w_y-low[1]
    z0,z1=max(0,w_z-high[2]),w_z-low[2]
    if x1<x0 or d1<0 or z1<0 or math.hypot(d0,z0)>interval[2]+EPS:
        return None
    radius=interval[2]
    z_high=min(z1,math.sqrt(max(0,radius**2-d0**2)))
    d_high=min(d1,math.sqrt(max(0,radius**2-z0**2)))
    a,b=math.atan2(d0,z_high),math.atan2(d_high,z0)
    point_a=[(x0+x1)/2,w_y-d0,w_z-z_high]
    point_b=[(x0+x1)/2,w_y-d_high,w_z-z0]
    return dict(radialAnglesDegrees=[math.degrees(a),math.degrees(b)],
                lowPoint=point_a,highPoint=point_b,
                lowPointB=chart_b(point_a),highPointB=chart_b(point_b))


def fold_comparison(native):
    wedge=native["wedge"]
    seam=wedge["seam"]
    pivot=centroid(seam)
    here=wedge["here"]
    monitor=wedge["monitor"]
    center=native["u13"]["cage_center"]
    sweep_bounds=[[1,-1.6,-5],[5,2.4,-1]]
    radius=norm(sub(here[2],here[1]))
    assert math.isclose(radius,4)
    contacts={}
    for name,box in LAST["seat"]["stock"].items():
        trial=fold_stock((seam[0][0],seam[1][0],radius),box,pivot)
        if trial:
            contacts[name]=trial
    h,hh=min(contacts.items(),key=lambda item:item[1]["radialAnglesDegrees"][0])
    m,mm=max(contacts.items(),key=lambda item:item[1]["radialAnglesDegrees"][1])
    assert hh["radialAnglesDegrees"][0]>0 and mm["radialAnglesDegrees"][1]<90
    displaced=add(pivot,[0,.25,0])
    comparisons={"withheld":dict(here=signed_route(here),monitor=signed_route(monitor),motion=False)}
    for label,original,held,sign,first in (
        ("here_only",here,monitor,-1,dict(stock=h,travel=hh["radialAnglesDegrees"][0],
                                           point=hh["lowPoint"],pointB=hh["lowPointB"])),
        ("monitor_only",monitor,here,1,dict(stock=m,travel=90-mm["radialAnglesDegrees"][1],
                                             point=mm["highPoint"],pointB=mm["highPointB"])),
    ):
        poses={str(n):[rotate_x(p,pivot,math.radians(sign*n)) for p in original] for n in (0,45,90)}
        poses["first-stock"]=[rotate_x(p,pivot,math.radians(sign*first["travel"])) for p in original]
        closed=poses["90"]
        returned=[rotate_x(q,pivot,math.radians(-sign*90)) for q in closed]
        error=max(norm(sub(a,b)) for a,b in zip(returned,original))
        false_closed=[rotate_x(p,displaced,math.radians(sign*90)) for p in original]
        bad=max(norm(sub(a,b)) for a,b in zip(false_closed,held))
        assert error<EPS and all(close(a,b) for a,b in zip(closed,held))
        assert math.isclose(bad,math.sqrt(2)*.25)
        assert math.isclose(norm(sub(poses["45"][2],seam[1])),radius)
        comparisons[label]=dict(
            original=signed_route(original),held=signed_route(held),degreesA=sign*90,
            axisA=[1,0,0],axisB=[1,0,0],poses={a:signed_route(b) for a,b in poses.items()},
            first_stock=first,returned=signed_route(returned),inverseError=error,
            displacedAxisA=displaced,displacedAxisTerminalError=bad,installed=False
        )
    rows=[]
    for original,foot in zip(LAST["rows"],FOOT["rows"]):
        door=original["doorCorners"]
        gap=distance_box(extents(door),sweep_bounds)
        post_low,post_high=original["doorToPostEndpoint"],original["roofEndpoint"]
        span=distance_box(extents([post_low,post_high]),sweep_bounds)
        assert gap>0 and span>0
        rows.append(dict(
            id=original["address"],door=signed_route(door),doorHit=original["firstUnderDoor"],
            post=signed_route([post_low,post_high]),minimumDoorEnvelopeGap=gap,
            minimumPostEnvelopeGap=span,tangentIncidence=foot["tangent_incidence"],
            missingToTHREE=original["doorToPostGap"],fifthTrial=foot["tableTest"],
            nearestRing=original["nearestRingIndex"],nearestGap=original["ringFootGap"],
            ring03Gap=original["allRingGaps"][2]))
    return dict(
        source=wedge,seam=signed_route(seam),sweepBounds=sweep_bounds,contacts=contacts,
        comparison=comparisons,rows=rows,
        u13ToSeamFoot=[center[0],pivot[1],pivot[2]],
        u13ToSeamResidual=sub([center[0],pivot[1],pivot[2]],center),
        u13ToSeamDistance=math.hypot(center[1]-pivot[1],center[2]-pivot[2]),
        actualFlapAtlas=None, operativeSide=None
    )


def coordinates(point, origin, basis):
    return [dot(sub(point,origin),axis) for axis in basis]


def projection(point,eye,plane_origin,normal):
    d=sub(point,eye)
    t=dot(sub(plane_origin,eye),normal)/dot(d,normal)
    return add(eye,scale(d,t))


def toe_comparison(native,authored):
    assert len(native["catalogue"])==25 and "".join(l["letter"] for l in native["catalogue"])=="THEPUBLICSITUATIONMACHINE"
    a,u,b=native["selected_cages"]
    uc=native["u13"]["cage_center"]
    civic=native["u13"]["civic_cage"]
    basis=civic["glyph"]["basis"]
    toes={}
    for label,cage,boundary,key in (
        ("I11 leading",a,"from","leadingToe"),("I11 trailing",a,"toward","trailingToe"),
        ("I16 leading",b,"from","leadingToe"),("I16 trailing",b,"toward","trailingToe"),
    ):
        ref=cage["native"][boundary]
        point=cage["native"][key]
        local=coordinates(point,uc,basis)
        inverse=uc
        for axis,k in zip(basis,local):
            inverse=add(inverse,scale(axis,k))
        assert close(point,inverse)
        toes[label]=dict(
            source=cage["id"],address=ref["address"],point=point,chartB=chart_b(point),
            toeFrame=ref["basis"],toeFrameB=list(map(vector_b,ref["basis"])),
            residualFromU=sub(point,uc),uLocal=local,inverseA=inverse
        )
    t,l=(toes[k]["point"] for k in ("I11 trailing","I16 leading"))
    order=sub(l,t)
    eye=native["embodied"]["eye"]["origin"]
    # Two departures along the same ray, but one projected point.
    depth=add(eye,scale(sub(t,eye),1.25))
    projected=[projection(x,eye,uc,basis[2]) for x in [t,depth]]
    assert close(*projected)
    modeled=list(native["chart_eyes"].values())
    swapped=[projection(x,e,uc,basis[2]) for x,e in zip((t,l),modeled[::-1])]
    assigned=[projection(x,e,uc,basis[2]) for x,e in zip((t,l),modeled)]
    assert any(not close(q,r) for q,r in zip(swapped,assigned))
    turns=authored["authored_turns"]
    old,now=turns
    marks=now["marks"][-4:]
    edges=now["caging"]["A"]["adjacency"][-3:]
    assert [m["address"] for m in marks]==[24,25,26,27]
    assert [m["mark"] for m in marks]==["e"," ","I","I"]
    assert edges==[dict(trailing=k["identity"],leading=j["identity"]) for k,j in zip(marks,marks[1:])]
    assert old["marks"][-1]["address"]==24 and old["binding"]["term"]!=now["binding"]["term"]
    actual=dict(
        priorTerm=old["binding"]["term"], term=now["binding"]["term"], file=now["binding"]["file"],
        priorAddress24=old["marks"][-1], addresses=marks, orderedAdjacency=edges,
        pocket=now["binding"]["pocket"], archivedTurn=now["binding"]["turn"],
        mountedStitches=now["caging"]["A"]["mounted_stitches"],
        phase=now["phase"], preceding=now["binding"]["predecessor"], carried=now["carried_geometry"],
    )
    return dict(
        catalogue=native["catalogue"], registeredU=native["u13"], uFrameA=basis,
        uFrameB=list(map(vector_b,basis)), toes=toes, interiorVectorA=order,
        interiorVectorB=vector_b(order), interiorSeparation=norm(order), reversedVector=scale(order,-1),
        artificialCoincidentAwayFromU=dict(separation=0,toU=norm(sub(t,uc))),
        lookalike=dict(points=signed_route([t,depth]), planePoints=projected),
        modeledEyeControl=dict(assignedPositions=assigned,swappedPositions=swapped,origins=modeled,
                               moved=[norm(sub(x,y)) for x,y in zip(assigned,swapped)]),
        numeralToes=[{"label":label,"point":None,"support":None} for label in
                     ("first leading","first trailing","second leading","second trailing")],
        anatomicalEyes=None, authored=actual,
        trialArcs={k:authored["r48"][k] for k in ("source","developed_u","chord_u","mounted_stand")},
        historicalBar=authored["bar"]["native_comparison"]
    )


def tail_comparison(toes,fold,native):
    tail=toes["authored"]["carried"]["headTail"]["tail"]
    head=toes["authored"]["carried"]["headTail"]["head"]
    p=tail["point"]
    d=tail["direction"]
    fo=LAST["rows"]
    routes=[]
    for row in fo:
        a,b,_,c=row["doorCorners"]
        bearing=row["ordinaryBearing"]
        plane=dot(sub(a,p),bearing)/dot(d,bearing)
        cut=add(p,scale(d,plane))
        delta=sub(cut,a)
        u,v=(sub(q,a) for q in (b,c))
        coords=[dot(delta,x)/dot(x,x) for x in (u,v)]
        first=row["firstUnderDoor"]
        axial=[cut[0],row["doorToPostEndpoint"][1],cut[2]]
        route=dict(id=row["address"],t=plane,pointA=cut,pointB=chart_b(cut),uv=coords,
                   forwardFinite=plane>0 and all(0<=k<=1 for k in coords),
                   extrapolated=plane>EPS,
                   distanceFromEarlierDoorCut=norm(sub(cut,first)),
                   verticalContinuation= signed_route([cut,axial]),
                   verticalContinuationToPostResidual=sub(row["doorToPostEndpoint"],axial))
        routes.append(route)
    views=native["frame"]
    observedLeaves={}
    for label in ("issuing","returning"):
        a=views["A"]["leaves"]["directed"][label]
        b=views["B"]["leaves"]["directed"][label]
        hit=a["slit"]["center"][0]
        ret=a["reverse_slit"]["center"][0]
        assert close(hit["point"],ret["point"])
        assert close(chart_b(hit["point"]),b["slit"]["center"][0]["point"])
        assert a["slit"]["sampled_edge_clearance"]>0
        observedLeaves[label]=dict(A=a,B=b,slitCut=signed_route([a["first"]["center"],hit["point"],a["last"]["center"]]),
                                   sameSlitReverse=close(hit["point"],ret["point"]))
    initial=native["initial_issuing"]
    assert initial is None and native["tail"]["actualPinning"] is None
    return dict(authoredTail=tail,authoredHead=head,sourceTailEdge=native["tail"],
                orderedTailReturn=signed_route([tail["from"],p]),
                signedInteriorToSeamGap=fold["u13ToSeamDistance"],
                tailToDoorExtensions=routes,detachedLeaves=observedLeaves,
                reliableSix=views["A"]["reliable_six"], nativeIssuing=initial,folder=views["A"]["computers"],actualRodding=None,
                lowerAndUpperZero=views["A"]["origins"],seatedEyes=native["embodied"],
                immutableValve=native["valve"],roddingIsSoundingRod=False)


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("native",type=Path)
    parser.add_argument("authored",type=Path)
    parser.add_argument("output",type=Path)
    args=parser.parse_args()
    n=json.loads(args.native.read_text())
    authored=json.loads(args.authored.read_text())
    fold=fold_comparison(n)
    toes=toe_comparison(n,authored)
    tail=tail_comparison(toes,fold,n)
    zero=[3,0,-2]
    g=LAST["reciprocal"]["G"]
    opposed=rotate_x(zero,g,math.pi/2)
    seat=rotate_x(zero,g,-math.pi/2)
    assert close(seat,LAST["fixed"]["seat"]) and math.isclose(norm(sub(seat,opposed)),2)
    out=dict(source=dict(print="8fd2bad802738b3b99d524530403bafee2b32706",blob="ae7baf71464a93543627872a2d3a3ecaa84e3376",
                         executable="277d9cbadd44247c5246e97564394be628b4db94",authored="1ef0875d4f5b3f8b7cb6461b122b5327a73862a4",
                         precedingHead="1f20338782ae186a8a3b791f1af96781c1208409"),
             initialTurn=n["turn"],toes=toes,fold=fold,tail=tail,
             separateControls=dict(axle=signed_route([zero,seat,opposed]),
                                   axleInverse=rotate_x(seat,g,math.pi/2),
                                   ground=FOOT["ground"],u3=inherited_u3(),ring=LAST["ring"]))
    args.output.write_text(json.dumps(out,ensure_ascii=False,indent=2)+"\n")


def inherited_u3():
    return dict(U3=LAST["seat"]["U3"],verticalPan=LAST["seat"]["verticalHits"][0],
                EyePan=LAST["seat"]["eyeAxleHits"][0],mixingMargin=LAST["seat"]["margin"])


if __name__ == "__main__":
    main()
