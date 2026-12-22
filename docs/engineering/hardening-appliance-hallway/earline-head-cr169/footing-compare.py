"""Replay the CR-169 9.47 supplement from already filed geometry and history."""

import argparse
import json
import math
from pathlib import Path

from compare import add, chart_b, dot, norm, scale, signed_route, sub, sweep, unit, vector_b

ROOT = Path(__file__).resolve().parent
HALL = ROOT.parent
PRIOR = json.loads((ROOT / "evidence.json").read_text())
EPS = 1e-9


def close(a, b):
    return norm(sub(a,b)) < EPS


def rot_y(q, angle):
    x,y,z=q
    c,s=math.cos(angle),math.sin(angle)
    return [c*x+s*z,y,-s*x+c*z]


def rot_x(q, angle):
    x,y,z=q
    c,s=math.cos(angle),math.sin(angle)
    return [x,c*y-s*z,s*y+c*z]


def segment_misses_bar(a,b,segment):
    # The prepared source Bar has fixed y,z and signed x bounds.
    lo,hi=segment
    d=sub(b,a)
    if abs(d[1]) < EPS:
        return abs(a[1]-lo[1]) > EPS
    t=(lo[1]-a[1])/d[1]
    p=add(a,scale(d,t))
    return not (0 <= t <= 1 and abs(p[2]-lo[2]) < EPS and lo[0]-EPS <= p[0] <= hi[0]+EPS)


def angular_controls(u3,g,row,first_row,stock):
    absolute=math.atan2(row["ordinaryBearing"][0],row["ordinaryBearing"][2])
    datum=math.atan2(first_row["ordinaryBearing"][0],first_row["ordinaryBearing"][2])
    cases={}
    for label,angle in (("relative_to_01",absolute-datum),("absolute_plus_Z",absolute)):
        carried=[add(g,rot_y(sub(q,g),angle)) for q in u3]
        restored=[add(g,rot_y(sub(q,g),-angle)) for q in carried]
        assert all(close(a,b) for a,b in zip(restored,u3))
        cases[label]=dict(degrees=math.degrees(angle), route=signed_route(carried),
                          inverse=restored,hits=sweep(*carried,stock,.015))
    cases["direct_to_fixed_mixing"]=dict(route=row["doorTowardFixedTarget"]["route"],
                                        hits=row["doorTowardFixedTarget"]["hits"])
    return cases


def reconstruct_routes(native):
    g=PRIOR["reciprocal"]["G"]
    row0=PRIOR["rows"][0]
    stock=PRIOR["seat"]["stock"]
    u3=PRIOR["seat"]["U3"]["A"]
    table=[6,3,-2]
    fifth=PRIOR["fifth"]["A"]
    table_offset=sub(fifth,table)
    assert close(table_offset,[2,math.sqrt(2),math.sqrt(2)])
    bar=native["filed_bar"]["paths"][0]
    output=[]
    for row in PRIOR["rows"]:
        threshold=row["threshold"]
        mark=sub(threshold,scale(row["ordinaryBearing"],1.50))
        hit=row["firstUnderDoor"]
        carried=[mark,*row["route"]["A"]]
        new=signed_route(carried)
        assert math.isclose(new["length"],9.47)
        assert math.isclose(row["route"]["length"],7.97)
        assert math.isclose(norm(sub(hit,mark)),3.10)
        assert math.isclose(norm(sub(carried[-1],hit)),6.37)
        assert abs(dot([0,1,0],row["ordinaryBearing"]))<EPS
        assert segment_misses_bar(mark,hit,bar)
        assert segment_misses_bar(hit,carried[-1],bar)
        reached=row["doorToPostEndpoint"]
        alternate=add(reached,table_offset)
        flat_delta=math.hypot(reached[0]-table[0],reached[2]-table[2])
        output.append(dict(
            id=row["address"], mark=mark, threshold=threshold, door=hit,
            through_by_door=carried[3], three=reached, eight=carried[-1],
            marked_course=new, threshold_course=row["route"],
            door_margin=row["finiteMargin"], tangent_incidence=dot([0,1,0],row["ordinaryBearing"]),
            firstBreak='No supported finite change of direction on the tangent Door/Post handoff',
            post_clear_gap=row["doorToPostGap"], surveyBearing=row["ordinaryBearing"],
            nearestRing=row["nearestRingIndex"], nearestRingGap=row["ringFootGap"],
            allRingGaps=row["allRingGaps"], originalBarFiniteHit=False,
            candidateHalfReachGap=max(0,row["doorToPostGap"]-.5),
            tableTest=dict(finiteAnnulusMargin=min(flat_delta-.32,1.50-flat_delta),
                           preparedDisplacement=table_offset, startsAtThree=reached, end=alternate,
                           residualFromFifth=sub(alternate,fifth), length=norm(sub(alternate,fifth))),
            seatTrials=angular_controls(u3,g,row,row0,stock),
        ))
    assert all(r["tableTest"]["finiteAnnulusMargin"]<0 for r in output)
    return output


def ground_section():
    w=PRIOR["reciprocal"]["diameter"]["0"]["A"][1]
    p=PRIOR["reciprocal"]["P"]
    X=lambda q: add(w,scale(sub(q,w),-w[1]/(q[1]-w[1])))
    cut=X(p)
    assert math.isclose(cut[2],-5-1/65)
    good=add(p,[0,0,1/120])
    other=add(p,[0,0,-1/120])
    assert math.isclose(X(good)[2],-5) and math.isclose(X(other)[2],-5-2/65)
    y_roof=add(w,scale(sub(cut,w),(-3.40-w[2])/(cut[2]-w[2])))[1]
    local=PRIOR["seat"]["stock"]
    pan=sweep(w,cut,{"Pan":local["Pan"]})
    chamber=sweep(w,cut,{"Mixing survey":PRIOR["seat"]["survey"]})
    assert pan and not chamber and y_roof>.85
    return dict(
        registered=signed_route([w,p,cut]), W_to_X=signed_route([w,cut]),
        forward_t=24/13, reverse_t=-11/13,
        margins={"Grounded HERE and Closure SIX":-1/65,"World SIX":63/130,"Landinging far rim":-67/130},
        partition=[63/130,67/130], detached_positive=signed_route([w,good,X(good)]),
        detached_negative=signed_route([w,other,X(other)]), actualPan=pan, actualMixing=chamber,
        surveyRoofY=.85, heightAtRear=y_roof, rearClearanceAboveSurvey=y_roof-.85,
        advanceFromRearToRoofDepth=abs(add(w,scale(sub(cut,w),(.85-w[1])/(cut[1]-w[1])))[2]+3.40),
        separateMonitorwardGap=.50, paddingDifference=1/2600,paddingRatio=40/39
    )


def section_match(native):
    tail=native["r58_tail"]
    face=native["valve"]["flap"]["outline"]
    r58=tail["vertices"]
    center=tail["center"]
    site=native["valve"]["flap"]["site"]
    # One detached proper ordered mapping: tangent +X to +Y,
    # consecutive width edge -Z to +X and local UP +Y to -Z.
    def turn(v):
        x,y,z=v
        return [-z,x,-y]
    def unturn(v):
        x,y,z=v
        return [y,-z,-x]
    shift=lambda q: add(site,turn(sub(q,center)))
    unshift=lambda q: add(center,unturn(sub(q,site)))
    forward=list(map(shift,r58))
    inverse=list(map(unshift,forward))
    assert all(close(p,q) for p,q in zip(face,forward))
    assert all(close(p,q) for p,q in zip(r58,inverse))
    one_axis=[add(site,rot_y(sub(q,center),math.pi/2)) for q in r58]
    # Preserve the same ordered material corners in every comparison.
    return dict(r58=signed_route(r58),valve=signed_route(face),candidate=signed_route(forward),
                returned=signed_route(inverse),maxEndpointError=max(norm(sub(p,q)) for p,q in zip(face,forward)),
                wrongAxisEndpointError=max(norm(sub(p,q)) for p,q in zip(face,one_axis)),
                existingUpDepth=dot(tail["up"],[0,0,1]),
                rotatedUpDepth=dot(turn(tail["up"]),[0,0,1]),
                rotation="A (x,y,z) → (−z,x,−y) for local displacements",
                R58Source="ClaspedSections.table(A) · Tail at Table receiving address",
                ValveSource="ClaspedSections.valve/0 · Groundward Selectioning Valve",
                nativeMotion=None, sameOccurrence=None, tipSupport=native["supported_tip"],
                nativePointerTip=native["native_initial_tip"], glass=native["terminal_glass"],
                occupiedRefusal=native["valve"]["native_margin"])


def term_history():
    root=HALL/"gobbs-cr143-framing"
    steps=json.loads((root/"ordinary.json").read_text())
    bearings=json.loads((root/"bearings.json").read_text())
    historical=json.loads((root/"historical.json").read_text())
    rows=[]
    for t,b in zip(steps["turns"],bearings["turns"]):
        aa,bb=b["a"],b["b"]
        assert aa["turn"]==bb["turn"]==t["turn"]
        assert aa["preceding"]==bb["preceding"]==t["predecessor"]
        assert all(close(chart_b(p),q) for p,q in zip(t["corners"],t["cornersB"]))
        rows.append(dict(turn=t["turn"],predecessor=t["predecessor"],material=t["material"],
                         opening=t["tunnel"]["openedAt"], source=t["source"], door=t["door"],
                         pocket=t["pocket"], address=t["address"], faceA=t["corners"], faceB=t["cornersB"],
                         terminalA=t["terminal"], terminalB=chart_b(t["terminal"]),
                         road=signed_route(b["road"]), disclosedAuthoredMarks=b["marks"],
                         interval=aa["interval"], frame=b["receiver"], term=t.get("term"),
                         file=t.get("file"), revision=t.get("revision"), receipt=t.get("receipt")))
    prepared={}
    for name in ("within","adjacent"):
        case=historical[name]
        prepared[name]=[dict((k,q[k]) for k in ("material","term","revision","pocket","sourceInterval","actualAcquired","receipt","frame","localFolding")) for q in case["foot"]]
    assert rows[1]["opening"]==rows[0]["opening"] and rows[2]["opening"]==3
    garden=json.loads((HALL/"gobbs-two-zero-localities/evidence/native.json").read_text())
    exact_garden=[]
    for turn,term in zip(garden["turns"],garden["draft_revisions"]):
        needle=turn["needles"]
        assert turn["ordinaryFile"]["id"]==garden["file"]["id"]
        assert turn["ordinaryFile"]["revision"]==garden["file"]["revision"]
        exact_garden.append(dict(turn=turn["turn"], TERM=term, file=garden["file"], bearing=turn["bearing"],
                                 road=turn["road"], needle=needle))
    assert [r["turn"] for r in exact_garden]==[1,2]
    assert exact_garden[0]["TERM"]!=exact_garden[1]["TERM"]
    assert garden["transport"]["head"]["revision"]==exact_garden[1]["TERM"]
    assert garden["transport"]["landing_receipt"] is None
    harbor=json.loads((HALL/"gobbs-cr058-observationing-harbor/verification.json").read_text())["harbor"]
    old_return=[{k:x[k] for k in ("viewport","input","currentTurn","observedTurn","exactStandingAndView","exactFocus","term","screenA","screenB")} for x in harbor["evidence"]]
    assert all(r["currentTurn"]==2 and r["observedTurn"]==1 and r["exactStandingAndView"] for r in old_return)
    return dict(steps=rows, preparedTerms=prepared, wholeFixture=steps["whole"],
                authorizedGardenTurns=exact_garden, gardenOpening= garden["receipt"],
                gardenNewestHead={k:garden["transport"]["head"][k] for k in ("turn","material","revision","bearing")},
                gardenLandingReceipt=garden["transport"]["landing_receipt"],
                gardenSource="a20d924f8c301425dee4dd0fd7e526e21ea7ad71",
                previousHarborReturn=old_return, harborReturnSource="5b5d84b4a3612626c44936c34c9de182a9fbaf9c",
                historySource="a63be38b80d3ea9a9050627c6ee4809094e81a58",
                explicitFileAndTermOnSuccessiveReceipts=None, nowComparedNoNewTurn=True)


def main():
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument("native",type=Path)
    cli.add_argument("output",type=Path)
    cli_args=cli.parse_args()
    native=json.loads(cli_args.native.read_text())
    u=unit(sub(*PRIOR["seat"]["U3"]["A"][::-1]))
    ri=rot_x(rot_y(u,math.pi/2),math.pi/4)
    rj=rot_y(rot_x(u,math.pi/4),math.pi/2)
    assert close(rot_y(rot_x(ri,-math.pi/4),-math.pi/2),u)
    assert close(rot_x(rot_y(rj,-math.pi/2),-math.pi/4),u)
    result=dict(
        source=dict(print="f11fe60bbc8deb1f50802e8929afe9732e0467c2",blob="07366132ff890078096f3285fec01361cbffc6a8",
                    sealedExe="277d9cbadd44247c5246e97564394be628b4db94",priorHead="ce6a05d13b282fdcffcd1f6a4205ab95a9e10ccf",
                    BillTrace="cfbb496e181f8bf62b9312d22fb169e5585002e3"),
        rows=reconstruct_routes(native), ring=PRIOR["ring"], fixed=PRIOR["fixed"],
        surveyedDoorSeparation=norm(sub(PRIOR["rows"][5]["firstUnderDoor"],PRIOR["rows"][6]["firstUnderDoor"])),
        bar=native["filed_bar"], ground=ground_section(), section=section_match(native),
        u3=dict(route=PRIOR["seat"]["U3"], inclination=math.degrees(math.atan2(.78,.72)),
                independentForward=ri,oppositeOrder=rj,orderDifference=norm(sub(ri,rj)), exactInverse=u),
        onePoint47=dict(riseArithmetic=9.47-8,approachArithmetic=3.10-1.63,upperKAboveEye=3.10-1.63,
                        actualMixingHeight=native["valve"]["route"]["toward"][1],scale0947=None,scale0002=None,
                        physical02=native["valve"]["flap"]["outline"][0][2]-native["valve"]["flap"]["outline"][2][2]),
        harbor=dict(reads=native["reads"],returned=native["view_return"],electedReturn=native["elected_return"],
                    R59=signed_route([*PRIOR["harbor"]["source"]["r59"]]),
                    actualDoorCamera=None),
        history=term_history(), coil=native["coil"], initialIssuingOrigin=native["initial_issuing_origin"],
        tests={"isolated":22,"liveCamera":None,"nativeActuation":False}
    )
    assert math.isclose(result["surveyedDoorSeparation"],2.715161588,abs_tol=1e-9)
    cli_args.output.write_text(json.dumps(result,ensure_ascii=False,indent=2)+"\n")


if __name__=="__main__":
    main()
