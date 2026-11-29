"""Detached signed witnesses for the re-inspection of the Third Inspectioning."""
import math


def add(a, b):
    return [x+y for x,y in zip(a,b)]


def sub(a, b):
    return [x-y for x,y in zip(a,b)]


def scale(a, v):
    return [x*v for x in a]


def dot(a,b):
    return sum(x*y for x,y in zip(a,b))


def length(v):
    return math.hypot(*v)


def unit(v):
    return scale(v,1/length(v))


def rotate(v, axis, degrees):
    x,y,z=v
    c,s=math.cos(math.radians(degrees)),math.sin(math.radians(degrees))
    if axis=="X":
        return [x,c*y-s*z,s*y+c*z]
    return [c*x+s*z,y,-s*x+c*z]


def poly(points, axes=(0,1,2)):
    return sum(math.hypot(*(b[i]-a[i] for i in axes)) for a,b in zip(points,points[1:]))


def numbered(points):
    return [{"id":f"section/{i+1}", **p} for i,p in enumerate(points)]


def model(w, d, m, ray_box):
    eye, seat, ground = d["eye"], d["seat"], d["foot"]
    pivot = [3,1.26,-3.11]
    mouth = [3,1.48,-2.89]
    body = {"pivot":pivot,"axis":[1,0,0],"front":-2.94,"back":-3.28,"plane":-3.11,
            "defaultEye":eye,"mouth":mouth,"ground":ground,"seat":seat,
            "bodyPlane":{"normal":[0,0,1],"point":pivot},
            "regardingRay":{"origin":eye,"direction":unit([0,-1,1])}}
    assert math.isclose((body["front"]+body["back"])/2, body["plane"])
    body["samples"]=[]
    rel=sub(eye,pivot)
    for degrees in range(-45,46,5):
        r=math.radians(degrees)
        c,s=math.cos(r),math.sin(r)
        point=add(pivot,[rel[0], rel[1]*c-rel[2]*s, rel[1]*s+rel[2]*c])
        direction=[0,math.sin(r),math.cos(r)]
        assert math.isclose(math.dist(point,pivot),length(rel))
        body["samples"].append({"angle":degrees,"eye":point,"ray":direction})
    body["temple"]=d["framing"]["returns"]["temple"]
    body["templeSeamSign"]=d["framing"]["returns"]["seamSigns"][1]
    body["gallerySeamSign"]=d["framing"]["returns"]["seamSigns"][2]

    ring0=d["pocket"]["rings"][0]
    axle_near=[3,2.4,-2.62]
    axle_far=[3,2.4,-.32]
    monitor=[3,2.4,-1]
    # Same source order through local tilted frames, separated from the observing ray.
    ring_spans=[[-.26,-.10],[-.15,.09],[.09,.16],[.30,.26]]
    sections=[]
    string_samples=[mouth,[3.0,2.06,-1.52]]
    for r,uv in zip(d["pocket"]["rings"],ring_spans):
        point=add(add(r["center"],scale(r["u"],uv[0])),scale(r["v"],uv[1]))
        # Project the fixed native Eye-to-first-aperture ray on this chart.
        bearing=unit(sub(ring0["center"],eye))
        t=dot(sub(r["center"],eye),r["n"])/dot(bearing,r["n"])
        incident=add(eye,scale(bearing,t))
        coords=[dot(sub(incident,r["center"]),r[k]) for k in ("u","v")]
        assert abs(dot(sub(point,r["center"]),r["n"]))<1e-12
        sections.append({"center":r["center"],"u":r["u"],"v":r["v"],"n":r["n"],"angle":r["degrees"],
                         "material":point,"uv":uv,"view_uv":coords,"regardInside":max(map(abs,coords))<=.31,
                         "phase":f"TURN comparison {len(sections)+1}"})
        string_samples.append(point)
    string_samples.append([3.21,2.68,-.32])
    i=next(i for i,p in enumerate(string_samples) if p[2]>=-1)
    a,b=string_samples[i-1:i+1]
    cross=add(a,scale(sub(b,a),(-1-a[2])/(b[2]-a[2])))
    near=poly(string_samples[:i]+[cross]); far=poly([cross]+string_samples[i:])
    assert math.isclose(near+far,poly(string_samples))
    aperture={"existingMonitorHit":d["pocket"]["monitorIntersection"],
              "axle":[axle_near,monitor,axle_far],"string":string_samples,"atMonitor":cross,
              "nearLength":near,"farLength":far,"developed":near+far,"sections":numbered(sections),
              "edge":[.31,0],"corner":[.31,.31],"regardOrigin":eye,
              "regardRay":unit(sub(ring0["center"],eye)),"faceHalfSpan":.31}

    # The registered Longhouse 1.5 along +Z and extension on the same bearing establish the plan witness.
    opening=w["fixed"]["longhouse"]["endpoint"]
    boundary=add(eye,[0,0,3])
    rhythm={"here":eye,"centerSeam":opening,"outer":boundary,
            "states":[{"number":k+1,"extent":e,"office":"Reciprocal Regarding" if e==3 else "Fashioning Regarding",
                       "human":eye if k<2 else opening,
                       "tableOffset":[0,0,-1.5] if k>=3 else [0,0,0],
                       "target":boundary if e==3 else opening} for k,e in enumerate((3,1.5,3,1.5,3,1.5))],
            "secondPuffing":[ground,seat,eye,[3.31,2.71,-1.035]],
            "tableMarks":[[4.5,3.02,-2],[6,3.02,-2],[7.5,3.02,-2]],
            "tableCornerRefusalRadius":math.hypot(1.5,1.5)}
    assert math.isclose(math.dist(eye,opening),1.5) and math.isclose(math.dist(opening,boundary),1.5)

    # Candidate actual locations use native stock addresses as peers, with signed test connectors.
    floor=w["gallery"][0]["origin"]; door=w["gallery"][1]["origin"]
    gallery=w["gallery"][3]["origin"]; cage=m["floor"]["door_center"]
    source_section=m["r58"]["shared"]
    inkwell=m["collar"]["pointing_trial"]["terminal"]
    cushion=[[2.66,1.10,-3.34],[3.34,1.28,-2.66]]
    portal=[3.18,1.19,-3.02]
    cushion_path=[[3.18,.51,-3.02],[3.18,.85,-3.02],[3.18,1.43,-3.02],[3.39,1.54,-2.89]]
    pan=w["stock"]["cb:seat"]["bounds"]
    assert ray_box(cushion_path[1],cushion_path[2],pan) is not None
    under=[3.17,.24,-3.24]; bend=[3.70,.20,-3.26]
    passage=[mouth,under,bend,floor,cage,[4.27,1.21,-2.71],[3.88,2.04,-1.70],door,gallery]
    issue=add(gallery,[0,-.12,-.12])
    vanish=sections[-1]["material"]
    needle=d["assembly"]["needle"]
    collar=m["r58"]["section_frames"][0]
    joint=add(pivot,[0,.23,.30])
    hub=d["assembly"]["wheel"]
    arm=sub(hub,joint)
    xy=rotate(rotate(arm,"X",30),"Y",-35)
    yx=rotate(rotate(arm,"Y",-35),"X",30)
    assert math.isclose(length(xy),length(arm)) and math.isclose(length(yx),length(arm))
    assert math.dist(xy,yx)>.01
    collar_center=scale(add(source_section["from"],source_section["toward"]),.5)
    collar_budget=math.dist(source_section["from"],source_section["toward"])
    harbor=[3.42,1.55,-2.18]
    stage_witness={"mouth":mouth,"passage":passage,"directCage":math.dist(mouth,cage),
        "directGallery":math.dist(mouth,gallery),"developedCage":poly(passage[:5]),"developedGallery":poly(passage),
        "projectedCage":poly(passage[:5],(0,1)),"projectedGallery":poly(passage,(0,1)),
        "cushion":cushion,"portal":portal,"cushionPath":cushion_path,"panInterference":True,
        "cageSide":.25,"collarHalfWidth":.06,"reservationPortalWidth":.30,
        "cageToes":[add(cage,[-.125,0,0]),add(cage,[.125,0,0])],
        "needle":needle,"plateContact":[5.25,3.02,-1.15],"needleToContact":math.dist(needle[-1],[5.25,3.02,-1.15]),
        "bodyToPointing":m["collar"]["pointing_trial"],"issue":issue,"vanish":vanish,
        "sourceShared62":[source_section["from"],source_section["toward"]],
        "collarSection":collar,
        "notTimeCollar":{"center":collar_center,"halfExtent":collar_budget/2,
                         "tableDivision":1.5,"halfToTableDifference":1.5-collar_budget/2},
        "gimbal":{"point":joint,"axisA":[1,0,0],"axisB":[0,1,0],"trialRadius":.135,
                                       "fromBody":math.dist(pivot,joint),"toHub":math.dist(joint,hub),
             "orders":[add(joint,xy), add(joint,yx)],"orderResidual":math.dist(xy,yx)},
        "tailRoute":[sections[-1]["material"], sections[1]["material"],sections[0]["material"],
                     [3,2.40,-1.035],[3,1.63,-2.62]],
        "harbor":[hub,[3.17,1.51,-2.36],harbor],
        "harborProjected":math.hypot(harbor[0]-hub[0],harbor[2]-hub[2])}
    picks=[
        ("body","Bodily pivot",pivot,[ground,seat,pivot,eye],[1,0,0],"Both endpoint Regardings keep the pivot fixed."),
        ("cushion","Seat Cushion",portal,cushion_path,[0,1,0],"The candidate .30 portal crosses the native pan. Staging passage remains held."),
        ("inkwell","Inkwell",inkwell,[m["basin"]["envelope"][0],inkwell,needle[0]],[0,0,1],"Ready, available, held and returned retain different receipts."),
        ("needle","THIS ONE QUILLING STITCHING NEEDLE",needle[0],needle+[[5.25,3.02,-1.15]],[0,1,0],"Axis narrative ends at a separate Table contact. The direct common bore refuses."),
        ("mix","Mixing Region",under,[under,bend,floor,cage],[0,1,0],"TWO TOWARD THREE has an ONWARD bend and a separate UPSTANDING bend."),
        ("floor","Gallery Floor",floor,[bend,floor,cage],[0,1,0],"Furnished floor and material are separate. Retain the .64 jamb gap control."),
        ("door","Gallery Door / drafting",door,[floor,cage,door,gallery],[0,0,1],"Draft at the Flat door without POOFING a Pocketing."),
        ("cage","CUBICAL Letter Cage",cage,[floor,cage,[4.27,1.21,-2.71],gallery],[1,0,0],"Leading and trailing toe retain one Cage, .25 trial section. Doll stitches and COB traces."),
        ("issue","UN-VANISHING Point",issue,[cage,issue,gallery],[0,0,1],"Separate issuance UP FOR Staging beside a candidate collar."),
        ("vanish","VANISHING Point",vanish,stage_witness["tailRoute"],sections[-1]["n"],"Tail carriage uses the distinct sample along the YT axle. No common mount declared."),
        ("collar","Flexible JANUSITE collar",collar["center"],stage_witness["sourceShared62"],collar["normal"],"Retain the continuous strip and test NOT-TIME by reference. No additional stock is assumed."),
        ("gimbal","Gimbalizingingingable Pittoninging Pivoting-ON-ON Thing",joint,[pivot,joint,hub],[1,0,0],"Ball-in-cup predecessor. Orthogonal pivot proposal retains approach purchase."),
        ("cup","COB Sounding Cup",d["assembly"]["rearCup"],[d["assembly"]["hookProxy"],d["assembly"]["rearCup"],mouth],[0,0,1],"Separate Hook, Voice and two PITTONING offices."),
        ("cloth","Sail Cloth",d["assembly"]["cloth"][0],d["assembly"]["cloth"],[0,0,1],"Four ordered purchases UP OVER ACROSS behind Seat."),
        ("wheel","Steering Wheel",hub,[eye,m["collar"]["pointing_trial"]["terminal"],hub,harbor],[0,0,1],
          "First retain Regard, then take Pointing purchase, then compare a signed alignment. No assumed initial mount."),
        ("harbor","Inlet TOWARD the Mouthing of the Observationing Harbor",harbor,stage_witness["harbor"],unit(sub(harbor,hub)),"Optional receiver after Steering Wheel indexing. Annex, Net and Mouth remain distinct."),
    ]
    localities=[{"id":id,"name":name,"point":point,"course":path,"normal":normal,"office":office}
                for id,name,point,path,normal,office in picks]

    # Use native boundary endpoints and mid-edges at one level. Bearings vary with the off-centre Eye.
    (xmin,_,zmin),(xmax,_,zmax)=w["eight"]
    midx,midz=(xmin+xmax)/2,(zmin+zmax)/2
    around=[[xmax,zmax],[midx,zmax],[xmin,zmax],[xmin,midz],
            [xmin,zmin],[midx,zmin],[xmax,zmin],[xmax,midz]]
    roomings=[]
    for i,(x,z) in enumerate(around):
        target=[x,eye[1],z]; direction=unit(sub(target,eye)); angle=math.degrees(math.atan2(direction[0], direction[2]))
        roomings.append({"id":f"ROOMING/{i+1:02d}","edge":target,"u":direction,"angle":angle,
                         "first":add(eye,scale(direction,1.5)),"seam":add(eye,scale(direction,3)),
                         "limit":math.dist(eye,target)})
    assert all(r["limit"]>1.5 for r in roomings)
    gaps=[(y["angle"]-x["angle"])%360 for x,y in zip(roomings,roomings[1:]+roomings[:1])]
    assert len({round(x,5) for x in gaps})>1
    shoe=[{"width":width,"contact":min(width,.12),"outerOverhang":max((width-.12)/2,0),"margin":(.12-width)/2,
           "frameTrial":min(width,.16),"innerWidthTrial":width-.028,"turnOffsets":[0,.018,-.012]}
          for width in (.08,.10,.14)]
    return {"body":body,"aperture":aperture,"rhythm":rhythm,"staging":stage_witness,
            "localities":localities,"roomings":roomings,"shoes":shoe}
