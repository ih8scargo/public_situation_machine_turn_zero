"""Compute CR-173 Head A signed, owner-separated inspection operands."""
import json
import math
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
HALL = HERE.parent
ROOT = HERE.parents[3]
sys.path.insert(0, str(HALL / "earline-head-cr169"))
from compare import add, chart_a, chart_b, coordinates, dot, norm, scale, signed_route, sub, sweep, unit, vector_b


def read(path):
    return json.loads(path.read_text())


def passage(start, finish, room):
    """Intersect a directed candidate with its own finite surveyed Door."""
    face = room["points"]
    n = room["bearing"]
    delta = sub(finish,start)
    den = dot(delta,n)
    run = math.hypot(delta[0],delta[2])
    down = -delta[1]
    result = {
        "route":signed_route([start,finish]),"run":run,"down":down,
        "bearingFromPositiveZ":math.degrees(math.atan2(delta[0],delta[2])),
        "degreesDownFromHorizontal":math.degrees(math.atan2(down,run)),
        "degreesFromDown":math.degrees(math.atan2(run,down)),
        "inverseDown":-down,
        "inverseDegreesFromUp":math.degrees(math.atan2(run,down))
    }
    if abs(den)<1e-12:
        return dict(result,faceParallel=True)
    t=dot(sub(face[0],start),n)/den
    point=add(start,scale(delta,t))
    uv=coordinates(face,point)
    inside=all(-1e-9<=v<=1+1e-9 for v in uv)
    return dict(result,cut={"pointA":point,"pointB":chart_b(point),"uv":uv,"parameter":t,
                "inverseParameter":1-t,"inside":inside,"finiteSegment":inside and 0<=t<=1})


def purchasing(native, old, last):
    refs=last["references"]
    g,five=refs["G"],refs["commonFifth"]
    assignment=refs["assignment"]["oneBased"]
    rows=[]
    for room, original, assigned in zip(native["roomings"],refs["survey"],assignment):
        ring=refs["ring"][assigned-1]["point"]
        pin=[ring[0],0,ring[2]]
        foot=original["postFoot"]
        door=original["thresholdRoute"]["A"][1]
        assert room["id"]==original["address"]
        from_five=passage(five,pin,room)
        lowered_five=[five[0],room["table"][1],five[2]]
        from_table=passage(room["table"],pin,room)
        from_five_table=passage(lowered_five,pin,room)
        from_door=passage(door,pin,room)
        stock=last["pointer"]["checkedProxyStock"]
        legs=[foot,five,pin,g]
        checked=[sweep(a,b,stock) for a,b in zip(legs,legs[1:])]
        ground_axis=unit([g[0]-room["table"][0],0,g[2]-room["table"][2]])
        rows.append({
            "door":room,"surveyedPostFoot":foot,"pinA":pin,"pinB":chart_b(pin),
            "pinScope":"detached one-to-one Groundward match; appointed geometry comparison",
            "pinRing":assigned,"nearestRing":original["nearestRing"],"surveyBearing":original["bearing"],"tableFacingTowardG":ground_axis,
            "inverseTableFacing":scale(ground_axis,-1),
            "postFivePinHere":signed_route(legs),
            "projectedFive": [five[0],0,five[2]],
            "surveyDoorToPin":from_door,"proposedFiveToPin":from_five,"atTableHeightFiveToPin":from_five_table,
            "preparedTableToPin":from_table,"proxyStockSections":checked,
            "surveyRoute":original["thresholdRoute"],"doorToThreeUnsupported":original["unsupportedToThree"],
            "priorTailCut":original["tailProjection"],"actualPinMount":None
        })
    a=native["table"]["structural_table"]
    finished=native["table"]["finished_table"]
    tip=add(a,[0,1,0])
    return {"G":g,"commonFive":five,"rows":rows,"ring":[{**r,"point":[r["point"][0],0,r["point"][2]],
           "W_ground_gap":norm(sub([r["point"][0],0,r["point"][2]],refs["W_ground"]))} for r in refs["ring"]],"assignment":refs["assignment"],
       "priorPointer":last["pointer"],"upper":{
           "structuralTable":a,"finishedTable":finished,"referenceTip":tip,
           "structuralTopToTip":signed_route([a,tip]),"finishedTopToTip":signed_route([finished,tip]),
           "structuralRise":tip[1]-a[1],"finishedRise":tip[1]-finished[1],
           "signedGroundHeight":tip[1],"COBGroundContact":False,
           "preparedTailTerminal":old["tail"]["orderedTailReturn"]["A"][-1],
           "actualSupportedTunnel":None,"registeredActualIssuedFace":None}}


def monitor(native, browser):
    m=native["monitor"]
    a=m["faces"]["A"]
    middle=a["origin"]
    e=m["eye"]
    offset=[]
    # Eight already addressable boundary positions on the registered rectangle.
    for i,(u,v) in enumerate(((.5,1),(1,1),(1,.5),(1,0),(.5,0),(0,0),(0,.5),(0,1)),1):
        delta=[(u-.5)*m["dimensions"][0],(v-.5)*m["dimensions"][1],0]
        point=add(middle,delta)
        r=sub(point,e)
        target_b=chart_b(point)
        offset.append({"address":i,"uv":[u,v],"offsetFromFaceCenterA":delta,
            "A":point,"B":target_b,"returnedA":chart_a(target_b),"fromEyeA":r,
            "reverseToEyeA":scale(r,-1),"fromEyeB":vector_b(r),"fromEyeDistance":norm(r),
            "worldWEyeDelta":sub(m["center"],e),
            "signedElevation":math.degrees(math.atan2(r[1],math.hypot(r[0],r[2])))})
    centerward=m["centerward"]
    table=native["table"]["finished_table"]
    return {"reference":m,"ground":[3,0,-3],"groundProjection":[3,0,-1],
            "centerwardInclination":math.degrees(math.atan2(centerward[1],centerward[2])),
            "centerwardReturn":signed_route([e,m["center"]]),
            "civicCenterReturn":signed_route([e,middle]),
            "faceRelativeToW":sub(middle,m["center"]),"eightFaceReferences":offset,
            "registeredNativeEightDetents":None,"ordinary":browser,
            "ONE_TWO_THREE_OAG": {
                "groundwardReferences":signed_route([[3,0,-3],[3,0,-2],[3,0,-1],[3,0,0]]),
                "tableAxisReferences":signed_route([table,add(table,[1,0,0]),add(table,[2,0,0]),add(table,[3,0,0])]),
                "layeredOAG":sign_oag(table),"detentAssignment":None}}


def sign_oag(center):
    diag=unit([1,0,-1])
    return signed_route([add(center,scale(diag,r)) for r in (1,1.5,2)])


def frames(origin,bearing):
    forward=unit([bearing[0],0,bearing[2]])
    return {"origin":origin,"basis":[[forward[2],0,-forward[0]],[0,1,0],forward]}


def unframe(local,frame):
    out=frame["origin"]
    for base, value in zip(frame["basis"],local):
        out=add(out,scale(base,value))
    return out


def inframe(point,frame):
    return [dot(sub(point,frame["origin"]),axis) for axis in frame["basis"]]


def two_tails(native,old,plate,last):
    first, second = native["roomings"][:2]
    a=frames(native["table"]["finished_table"],[0,0,1])
    b=frames(second["table"],second["bearing"])
    parent=old["tail"]["orderedTailReturn"]["A"][-2:]
    local=[inframe(p,a) for p in parent]
    offered=[unframe(p,b) for p in local]
    back=[unframe(inframe(p,b),a) for p in offered]
    error=max(norm(sub(p,q)) for p,q in zip(parent,back))
    assert error<1e-12
    b_direction=sub(offered[1],offered[0])
    ground_parameter=-offered[0][1]/b_direction[1]
    b_ground=add(offered[0],scale(b_direction,ground_parameter))
    s=[0,.5,2,2.5]
    reverse=[s[-1]-p for p in reversed(s)]
    hailing=read(HALL/"earline-head-cr166-wharf.json")
    figures=read(HALL/"earline-head-cr168-platings/half-cob-evidence.json")
    return {"A":{"frame":a,"referenceTail":parent,"referenceRole":"archived Head A directed Tail segment"},
            "B":{"frame":b,"tableSource":second["tableSource"],"trialTail":offered,
                 "candidateRole":"detached receiving orientation trial; independent own Tail occurrence",
                 "groundControl":{"parameter":ground_parameter,"pointA":b_ground,"pointB":chart_b(b_ground),
                     "insideSegment":0<=ground_parameter<=1,"admitted":False},
                 "actualTailReceipt":None},
            "sameFacingLocalOperands":local,"registeredAlignment":None,
            "inverse":back,"inverseResidual":error,
            "positiveDirectionA":unit(sub(*reversed(parent))),
            "positiveDirectionB":unit(sub(*reversed(offered))),
            "globalTailEndpointDistance":norm(sub(parent[-1],offered[-1])),
            "offsetFromAtoB":sub(b["origin"],a["origin"]),
            "detents":{"orderedA":["LARGE","MEDIUM","LITTLE"],"orderedBFigured":["LITTLE","MEDIUM","LARGE"],
                "calibrationBoundariesA":s,"inverseDevelopedBoundaryB":reverse,
                "slotsA":list(zip(s,s[1:])),"slotsB":list(zip(reverse,reverse[1:])),
                "lengthsA":[b-a for a,b in zip(s,s[1:])],"lengthsB":[b-a for a,b in zip(reverse,reverse[1:])],
                "twoPhaseMount":None,"pairSound":None,"receipt":None,
                "badDuplicate":"No signed source pairing for recopied owner or duplicated contact.",
                "withheld":"Separate owner-local references stay held; no engagement or carry gained."},
            "hailing":{"wharfA":hailing["native_geometry"]["charts"]["A"]["wharf"],
                       "wharfB":hailing["native_geometry"]["charts"]["B"]["wharf"],
                       "motionAndInvitation":hailing["native_geometry"]["common_receiving"],
                       "clothNative":native["cloth"],"stockGauge":last["oag"]["gaugeRay"],
                       "occupiedStation24":native["valve"],"actualHailingToClothToTail":None},
            "tip":figures["tip"],"qualification":figures["qualification"],
            "bothWFlaps":last["flap"]["wComparisons"],
            "twoZeroes":old["tail"]["lowerAndUpperZero"],
            "selectedLetters":[r for r in old["toes"]["catalogue"] if r["index"] in (5,11,13,16)],
            "authoredEyes":old["toes"]["authored"],"U13":old["toes"]["registeredU"],
            "ownerLocalPersistence":{"archiveOnlyAtThisRound":True,
                "A":"original source, revision and authored occurrence remain in A",
                "B":"recipient identity, local File/TERM/TURN and exact origin receipt required",
                "sameSourceAcrossDiscreteTurns":None,"noAdditionalWritableCopy":True}}


def two_marks(native, prior):
    source=native["marks"]
    body=source["standing_cob"]
    cob=body["cob"]
    human=prior["bar"]["prospectiveMarkA04"]["markA"]
    delta=sub(cob,human)
    challenge=[]
    for item in source["bar_rows"]:
        bar=item["mappings"]["bar"]
        q_back=bar["chord"]*(1/bar["ratio"]-1)
        assert abs(q_back-bar["entered"])<1e-12
        challenge.append({**item,"reciprocalMagnitude":q_back})
    unequal=source["ratio_controls"]["unequal"]
    abstract_delta=unequal[1]["ratio"]-unequal[0]["ratio"]
    return {
        "humanProspective":{"pointA":human,"pointB":chart_b(human),
            "source":"fixed SIX A04 address 12 in finished Table chart, selected Head A comparison"},
        "standingCob":{"pointA":cob,"pointB":chart_b(cob),"source":body["source"],
            "structuralMarkHeight":cob[1],"bodilySection":body,"ordinaryPrimitive":"bodily-cob",
            "distinctOriginatingPointing":source["originating_pointing"]},
        "detachedSpatialDeltaCobMinusHuman":{"A":delta,"B":vector_b(delta),
            "inverseA":scale(delta,-1),"inverseB":vector_b(scale(delta,-1)),
            "distance":norm(delta),"sameMaterialOccurrence":None},
        "independentBarLaw":challenge,
        "ratioControls":source["ratio_controls"],
        "syntheticReceiptComparator":source.get("pure_comparator_source_controls"),
        "abstractRatioDeltaGMinusB":abstract_delta,
        "abstractRatioDeltaBMinusG":-abstract_delta,
        "actualStandingCobRatio":None,
        "actualReceiptBoundGaugeComparatorAtRest":None,
        "afterQualifiedCarry":{"humanMark":"fixed reference retained",
            "cobMark":"standing source retained; qualified carried coordinates require matching receipt",
            "acquiredGaugeOperands":None,"actualCommonSignedDifference":None,"samePhaseSounding":None}
    }


def main():
    work=Path(sys.argv[1])
    native=read(work/"native.json")
    ninth_file=work/"ninth.json"
    ninth=read(ninth_file) if ninth_file.is_file() else None
    if ninth:
        assert all(case["first"]==case["returned"] for case in ninth)
    ordinary_file=work/"ordinary-offset.json"
    browser=read(ordinary_file) if ordinary_file.is_file() else None
    old=read(HALL/"earline-head-cr170/evidence.json")
    last=read(HALL/"earline-head-cr171/evidence.json")
    plate=read(HALL/"earline-head-cr172/evidence.json")
    prefile=work/"predecessor.json"
    predecessor=read(prefile) if prefile.is_file() else None
    preserved={k:predecessor[k]==native[k] for k in (
          "ninth","gauge","table","valve","wedge","cloth","roomings","selections","reliable_seam")} if predecessor else {}
    if preserved:
        assert all(preserved.values()),preserved
    ledger=[
        {"office":"Seat, ordinary NINTH and exact chart Return","anchors":["CI-011","CI-031","CI-130"],
         "positive":"Fixed source and signed A/B/A preserving source tuple and pose",
         "adverse":"Changed W projection in B with independent bodily Eye",
         "current":"GREEN within ordinary NINTH scope" if ninth else "historically GREEN awaiting recheck"},
        {"office":"Finite Monitor and civic OFFSET","anchors":["CI-007","CI-031","CI-139"],
         "positive":"Existing civic origin and normalized UV with reciprocal signed inverse",
         "adverse":"Exterior and reversed rays refuse; keyboard carries no screen ray",
         "current":"GREEN native geometry and keyboard; filed mouse/portrait GREEN, independent retry unqualified" if browser and browser.get("observations") else "historically GREEN awaiting ordinary replay"},
        {"office":"OAG, Projectioning Crossing, Seat-back and Pan","anchors":["CI-007","CI-139","CI-130"],
         "positive":"Fixed OAG/Table source and held signed finite comparison",
         "adverse":"Seat-back remains .066900188, Pan −.15; no inferred fit",
         "current":"GREEN as scoped native reference and adverse geometry"},
        {"office":"Surveyed ROOMING and Hailing read","anchors":["CI-085","CI-102","CI-139"],
         "positive":"Differentiated /06→/07→/06, exact local election, signed metadata-only Hailing",
         "adverse":"Finite Door/Wharf miss and unjoined Cloth; no receipt by projection",
         "current":"GREEN as scoped native source and native Hailing test"},
        {"office":"Owner-local File, qualified LOCK/RE-STEP and dry RE-CLASP","anchors":["CI-083","CI-088","CI-141"],
         "positive":"Prior isolated locks and material receipt, independent owner and phase read",
         "adverse":"No new TURN with withheld and stale refusal; wrong source and identity refuse",
         "current":"historically GREEN within prior documented scopes; material succession awaiting recheck"},
        {"office":"Inverse Detent pair and two Tail alignment","anchors":["CI-010","CI-086","CI-091","CI-088"],
         "positive":"Independent forward/inverse reference only",
         "adverse":"Trial B endpoint is below Ground; supported fitting and comparison Tone absent",
         "current":"YELLOW for same-occurrence fit and actual approval"}
    ]
    data={"source":{"authority":"c0a3e243ca7a1c7b2383e05c710f1228da63ed5d",
          "successor":"f7d7c5c5f5f10435bc5cc5517b46c80d0cd1f261",
          "enteringHead":"d88f3e47d934872118b7d728fa7e1d9c677176e6",
          "adoptedRegister":"fdd906f1a20ed1e527e398b93149864167841756",
          "rod":"Last evidenced Head A at S."},
          "monitor":monitor(native,browser),"ordinaryNinth":ninth,"greenCrosswalk":ledger,"purchasing":purchasing(native,old,last),
          "owners":two_tails(native,old,plate,last),
          "nativeSelections":native["selections"],"beforeAfterEqual":preserved,
          "gauge":native["gauge"],"twoOagMarks":two_marks(native,plate),"wedge":native["wedge"],
          "inheritedBar":plate["bar"],"inheritedGroundRemainder":plate["stock"]["groundRemainder"]}
    (HERE/"evidence.json").write_text(json.dumps(data,ensure_ascii=False,indent=2)+"\n")


if __name__=="__main__":
    main()
