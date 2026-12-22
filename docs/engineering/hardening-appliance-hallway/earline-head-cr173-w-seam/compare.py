"""Compute continuing CR-173 W-finited sweeps and curved Netting controls."""
import importlib.util
import json
import math
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
HALL = HERE.parent
sys.path.insert(0, str(HALL / "earline-head-cr169"))
from compare import add, chart_a, chart_b, coordinates, dot, norm, scale, signed_route, sub, unit, vector_b


def read(path):
    return json.loads(path.read_text())


def cross(a,b):
    return [a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]]


def midpoint(a,b):
    return scale(add(a,b),.5)


def rotate(point, pivot, degrees):
    x,y,z=sub(point,pivot)
    a=math.radians(degrees)
    return add(pivot,[x,math.cos(a)*y-math.sin(a)*z,math.sin(a)*y+math.cos(a)*z])


def measured_cut(face, origin, direction):
    x,u,_,v=face
    normal=unit(cross(sub(u,x),sub(v,x)))
    d=dot(normal,direction)
    depth=dot(sub(origin,x),normal)
    if abs(d)<1e-10:
        return {"parallel":True,"signedDepth":depth}
    t=-depth/d
    point=add(origin,scale(direction,t))
    uv=coordinates(face,point)
    lengths=[norm(sub(u,x)),norm(sub(v,x))]
    margins=[min(p,1-p)*l for p,l in zip(uv,lengths)]
    return {"parameter":t,"forward":t>=-1e-10,"pointA":point,"pointB":chart_b(point),"uv":uv,
            "unitNormalA":normal,"normalB":vector_b(normal),
            "inside":min(margins)>=-1e-10,"margins":margins,
            "reverseFromCut":signed_route([point,origin])}


def wedge(native, old, previous, half):
    w=native["current_wedge"]
    stitch=old["toes"]["registeredU"]["cage_center"]
    axis=midpoint(*w["seam"])
    toe={name:point["point"] for name,point in old["toes"]["toes"].items()}
    tip=native["body"]["cob"]
    h=previous["oag"]["hips"]
    poses={}
    spec=importlib.util.spec_from_file_location("fold170",HALL/"earline-head-cr170/compare.py")
    source_fold=importlib.util.module_from_spec(spec)
    spec.loader.exec_module(source_fold)
    boxes=previous["pointer"]["checkedProxyStock"]
    hits={key:source_fold.fold_stock((w["seam"][0][0],w["seam"][1][0],4),box,axis)
          for key,box in boxes.items()}
    hits={key:hit for key,hit in hits.items() if hit}
    hkey,hfirst=min(hits.items(),key=lambda row:row[1]["radialAnglesDegrees"][0])
    mkey,mfirst=max(hits.items(),key=lambda row:row[1]["radialAnglesDegrees"][1])
    renewed={"HERE":[hkey,hfirst["radialAnglesDegrees"][0]],
             "Monitor":[mkey,90-mfirst["radialAnglesDegrees"][1]]}
    held={"common_U13":stitch,"standing_COB":tip,
          "XT":h["native"]["XT"],"YT":h["native"]["YT"],"Seat":native["posture"]["seat"],**toe}
    radius=math.hypot(stitch[1]-axis[1],stitch[2]-axis[2])
    options=[("withheld",0,0,None),("HERE",-1,90,"here_only"),("Monitor",1,90,"monitor_only")]
    for office, sign, end, old_key in options:
        contact=previous["flap"]["wComparisons"][old_key]["first_stock"] if old_key else None
        if contact:
            assert contact["stock"] == renewed[office][0]
            assert abs(contact["travel"]-renewed[office][1])<1e-9
        stops=[0] if not old_key else [0,5,10,contact["travel"],45,90]
        rows=[]
        for travel in stops:
            signed=travel*sign
            # These alternatives move one model point on the chosen W side.
            # Unbound points remain held in the source instead of being assigned to a flap.
            modeled={}
            for term, key in (("HEAD","I11 leading"),("TAIL","I16 trailing")):
                at=rotate(toe[key],axis,signed)
                modeled[term]={"candidate_carried_Toe":key,"positionA":at,"positionB":chart_b(at),
                               "inverseA":rotate(at,axis,-signed),"deltaA":sub(at,toe[key])}
            moved=rotate(stitch,axis,signed)
            shift=norm(sub(moved,stitch))
            assert abs(shift-2*radius*abs(math.sin(math.radians(signed)/2)))<1e-10
            rows.append({
                "travel":travel,"signedRotation":signed,
                "supportState":"unqualified" if not contact else
                    ("at or beyond interference" if travel>=contact["travel"] else "before first box hit"),
                "held":held,"hypotheticalRigidOuterToeAssignments":modeled,
                "improperRigidAttachmentOfU13":{"pointA":moved,"movement":shift},
                "u13ParallelHingeCounterControl":{"anyWEndpointShift":norm(sub(rotate(w["seam"][0],stitch,signed),w["seam"][0]))},
                "hypotheticalRigidCOB":rotate(tip,axis,signed),
                "hypotheticalRigidHips":[rotate(held[key],axis,signed) for key in ("XT","YT")]
            })
        if old_key:
            moving=w["here" if office=="HERE" else "monitor"]
            landed=[rotate(q,axis,sign*end) for q in moving]
            retained=w["monitor" if office=="HERE" else "here"]
            end_error=max(norm(sub(a,b)) for a,b in zip(landed,retained))
        else:
            end_error=0
        poses[office]={"firstStock":contact,"paths":rows,"endSquareResidual":end_error}
    base=unit(sub(h["native"]["YT"],h["native"]["XT"]))
    return {"W":w["seam"],"WCenter":axis,"workingWaist":w["waist_seam"],
        "hipClosures":{"native":h["native"],"prepared":h["prepared"],"centered":h["centered"],
                       "nativeLineUnit":base,"lineB":vector_b(base),"reverseLineA":scale(base,-1),
                       "Seat":native["posture"]["seat"],"H_neutral":[3,1.18,-3.09],
                       "P_sacral":native["posture"]["sacral"],
                       "tripod":half["body"]["geometryTriangleLengths"],"nativeHipDifference":h["native"]["difference"],
                       "preparedHipDifference":h["prepared"]["difference"],"actualRaisedFit":None},
        "common":{"appointedU13":stitch,"oldAddresses":old["toes"]["registeredU"],"radiusToW":radius,
                  "rawInnerToeGap":norm(sub(toe["I16 leading"],toe["I11 trailing"])),
                  "rawInnerToeRoute":signed_route([toe["I11 trailing"],toe["I16 leading"]]),
                  "fourToes":toe,"nativeThreeLocalityMount":None,
                  "actualTipOnGround":False,"actualFlap":w["actual_pinning"]},
        "motions":poses,"recomputedStock":hits,"renewedFirstContacts":renewed,
        "crossing":{"registeredFourSquares":native["waist"]["squares"],"civicCrossing":native["crossing"],
                    "signedHalves":half["halves"],"mount":None}}


def first_analytic_wall(entrance, path_origin, direction, radius, half_width, half_height):
    # In the native registered horizontal bend these ruled sides are arcs
    # at radius R ± w/2 and the upper/lower stock splices are horizontal.
    bend_x, y, bend_z = add(entrance,[radius,0,0])
    entry = (bend_z-path_origin[2])/direction[2]
    rel = [path_origin[0]-bend_x,path_origin[2]-bend_z]
    vxz = [direction[0],direction[2]]
    qa,qb=dot(vxz,vxz),2*dot(rel,vxz)
    hits=[]
    for name,r in (("inner radial edge",radius-half_width),("outer radial edge",radius+half_width)):
        qc=dot(rel,rel)-r*r
        determinant=qb*qb-4*qa*qc
        if determinant>=0:
            hits.extend(((-qb+sign*math.sqrt(determinant))/(2*qa),name) for sign in (-1,1))
    hits.extend(((bound-path_origin[1])/direction[1],label)
                for bound,label in ((y-half_height,"lower edge"),(y+half_height,"upper edge")))
    usable=[]
    for t,surface in hits:
        point=add(path_origin,scale(direction,t))
        phi=math.degrees(math.atan2(point[2]-bend_z,bend_x-point[0]))
        if t>entry and 0<=phi<=36:
            usable.append({"t":t,"surface":surface,"angleDegrees":phi,"pointA":point,"pointB":chart_b(point),
                           "inverse":signed_route([point,path_origin])})
    return min(usable,key=lambda hit:hit["t"],default=None)


def netting(native, half, previous):
    raw=native["macaroni"]
    a=raw["charts"]["A"]
    frames=a["frames"]
    tip=native["body"]["cob"]
    patch=half["tip"]["R58TailFace"]
    patch_center=patch["center"]["A"][0]
    offsets=[sub(x,patch_center) for x in patch["corners"]["A"]]
    entrance=frames[0]["center"]
    axis=sub(entrance,tip)
    eye=a["eye"]["origin"]
    look=sub(a["w"],eye)
    sections=[]
    for i,frame in enumerate(frames):
        sections.append((str(i),frame["center"],frame["corners"]))
        if i+1<len(frames):
            later=frames[i+1]
            sections.append((f"{i}→{i+1} midpoint",midpoint(frame["center"],later["center"]),
                             [midpoint(x,y) for x,y in zip(frame["corners"],later["corners"])]))
    results=[]
    for address, center, face in sections:
        corner,u,_,v=face
        wide,up=unit(sub(u,corner)),unit(sub(v,corner))
        sample=[add(add(center,scale(wide,s*.06)),scale(up,t*.01)) for s,t in [(-1,-1),(1,-1),(1,1),(-1,1)]]
        ideal=[measured_cut(face,q,unit(cross(wide,up))) for q in sample]
        rays=[measured_cut(face,add(tip,o),axis) for o in offsets]
        direct=measured_cut(face,tip,axis)
        results.append({
            "address":address,"centerA":center,"centerB":chart_b(center),"sourceCorners":face,
            "standingUpRay":measured_cut(face,tip,[0,1,0]),
            "EyeToWControl":measured_cut(face,eye,look),
            "directTipThroughEntrance":direct,"fixedOrientationPatchRays":rays,
            "allFixedCornerDirectionsFinite":all(r.get("inside",False) and r.get("forward",False) for r in rays),
            "detachedCenteredPatch":sample,
            "detachedCenteredMinimumMargin":min(min(r["margins"]) for r in ideal)
        })
    radius=raw["bend"]["measured_radius"]
    width,height=raw["bend"]["bounds"]
    center_wall=first_analytic_wall(entrance,tip,axis,radius,width/2,height/2)
    corner_walls=[first_analytic_wall(entrance,add(tip,q),axis,radius,width/2,height/2) for q in offsets]
    assert center_wall and all(corner_walls)
    return {"analyticFixedRayWall":{"center":center_wall,"cornerWitnesses":corner_walls,
                   "earliestFixedCorner":min(corner_walls,key=lambda hit:hit["t"]),
                   "assumption":"Analytic bend of registered radius 0.90 about the vertical axis, frozen physical TIP directions"},
            "curveSource":raw["curve_source"],"independentCivicSource":raw["tube_source"],
            "bend":raw["bend"],"sections":results,"inverseCenterline":signed_route(a["bellows"]),
            "mounted":raw["mounting"],"gapToGlass":raw["glass_gap"],"gapToMonitorStop":raw["emergence_gap"],
            "civicCourseGap":raw["separate_course_gap"],"stockSupportReason":raw["mounting_why"],
            "eyeReference":a["eye"],"independentLight":a["light"],"tipToEntranceDistance":norm(axis),
            "patchReference":patch,"flatReceivingNet":native["flat_net"]["netting"],
            "pairedElbowSource":native["workshop_pairs"],
            "RODDINGPrior":previous["purchasing"]["priorPointer"]["firstPhysicalBreak"],
            "actualCatchingOrPinning":None}


def main():
    work=Path(sys.argv[1])
    native=read(work/"native.json")
    old=read(HALL/"earline-head-cr170/evidence.json")
    last=read(HALL/"earline-head-cr173/evidence.json")
    previous=read(HALL/"earline-head-cr171/evidence.json")
    half=read(HALL/"earline-head-cr168-platings/half-cob-evidence.json")
    app_file=work/"ordinary.json"
    app=read(app_file) if app_file.is_file() else []
    assert {row["input"] for row in app}=={"keyboard","touch"}
    assert all(row["before"]==row["returned"] and row["enteredAtlas"]==row["restoredAtlas"] for row in app)
    held=native["bar"]["transform"]["0"]["signed"]["points"]
    pure_inverse={key:max(norm(sub(a,b)) for a,b in zip(row["same_opposite_control"],held))
                  for key,row in native["bar"]["transform"].items()}
    assert max(pure_inverse.values())<1e-12
    data={
        "source":{"supplement":"1a2196c6f5df78912d73bd29bc91e37e1e331c97",
                  "priorHeadA":"1c40ae8cd8d9ae05f4c2352f8031e46e6c107eef",
                  "native":"f7d7c5c5f5f10435bc5cc5517b46c80d0cd1f261",
                  "hip":"0d47e7a87701d1f4ec0db76c7c6dfca090d19de4",
                  "wedging":"55ed61eaed5a498f46351ba46b5a404933cd6823",
                  "net":"5eb7a295e3cd9a6aa8d7c8528abeb5ec5c6c0575"},
        "fold":wedge(native,old,previous,half),
        "netting":netting(native,half,last),
        "bar":{**native["bar"],"oppositeStationInverseResiduals":pure_inverse},
        "marks":{"standing":last["twoOagMarks"]["standingCob"]["pointA"],
                 "prospective":last["twoOagMarks"]["humanProspective"],
                 "detachedSignedDifference":last["twoOagMarks"]["detachedSpatialDeltaCobMinusHuman"],
                 "signedBarComparison":last["twoOagMarks"]["independentBarLaw"],
                 "receiptBoundCarry":last["twoOagMarks"]["afterQualifiedCarry"],
                 "preparedFiledCarried":last["inheritedBar"]["historicPhases"]},
        "protectedStock":{"cloth":last["owners"]["hailing"]["clothNative"],
                          "pan":last["owners"]["hailing"]["occupiedStation24"],
                          "gauge":last["owners"]["hailing"]["stockGauge"]},
        "ordinary":app
    }
    (HERE/"evidence.json").write_text(json.dumps(data,ensure_ascii=False,indent=2)+"\n")


if __name__=="__main__":
    main()
