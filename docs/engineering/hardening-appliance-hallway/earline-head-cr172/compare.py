"""Compute screen/Monitor, directed HALF, Bar and occupied stock CR-172 witnesses."""
import json
import math
from fractions import Fraction as F
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
HALL = HERE.parent
ROOT = HERE.parents[3]
sys.path.insert(0, str(HALL / "earline-head-cr169"))
from compare import add, chart_a, chart_b, coordinates, dot, norm, scale, signed_route, sub, vector_b


def read(path):
    return json.loads(path.read_text())


def cut(face, origin, direction):
    first = face["corners"][0]
    normal = face["basis"][2]
    den = dot(direction, normal)
    if abs(den) < 1e-12:
        return {"parallel":True,"signedDepth":dot(sub(origin,first),normal)}
    t = dot(sub(first,origin),normal)/den
    point = add(origin,scale(direction,t))
    uv = coordinates(face["corners"],point)
    vb = vector_b(direction)
    bp = add(chart_b(origin),scale(vb,t))
    inverse = chart_a(bp)
    return {
        "parameter":t,"pointA":point,"pointB":bp,"uv":uv,"forward":t>=0,
        "signedDepth":dot(sub(origin,first),normal),
        "inside":all(-1e-9 <= p <= 1+1e-9 for p in uv),
        "cameraSignedDirectionToNormal":den,
        "inverse":{"point":inverse,"residual":norm(sub(inverse,point)),
                   "fromCutToOrigin":scale(direction,-t),"parameterAgainstSameRay":-t}
    }


def optical(native, ordinary):
    eye, w, g = [3,1.63,-3],[3,2.4,-1],[3,0,-3]
    face = native["monitor"]
    centerward = sub(w,eye)
    horizon = math.hypot(centerward[0],centerward[2])
    views = []
    for device in ordinary:
        same = device["contact"]
        source = same["cameraRay"]
        touch_faces = {office:cut(native[office],source["origin"],source["direction"])
                       for office in ("here","monitor")}
        comparison = {phase:[
            {**item,"normalizedCanvas":[(item["css"][i]-item["canvas"][i])/item["canvas"][i+2] for i in range(2)],
             "registeredMonitor":cut(face,item["ray"]["origin"],item["ray"]["direction"])}
            for item in samples
        ] for phase,samples in device["monitor"].items() if isinstance(samples,list)}
        for samples in comparison.values():
            assert samples[2]["registeredMonitor"] == samples[4]["registeredMonitor"]
            assert not samples[5]["screenWithinCss"] and not samples[5]["visible"]
        for prior, returned in zip(comparison["viewA"], comparison["returnedA"]):
            assert prior["registeredMonitor"] == returned["registeredMonitor"]
            assert sub(prior["css"],prior["canvas"][:2]) == sub(returned["css"],returned["canvas"][:2])
        views.append({"input":device["input"],"selectedTouch":same,"testedStockFaces":touch_faces,
                      "samples":comparison})
    trials = []
    for mark in range(8):
        alpha=math.pi*mark/4
        local=[.5*math.cos(alpha),.5*math.sin(alpha)]
        target=add(w,[local[0],local[1],0])
        ray=sub(target,eye)
        trials.append({"ordinal":mark+1,"angleDegrees":45*mark,"office":"prospective Monitor-centred .50 ring",
                       "offsetFromW":sub(target,w),"EtoTouch":ray,"inverseA":scale(ray,-1),
                       "EtoTouchB":vector_b(ray),"finite":cut(face,eye,ray)})
    return {"G":g,"trueEye":eye,"monitorDatumW":w,"projectedW":[3,0,-1],
            "centerward":centerward,"centerwardB":vector_b(centerward),"inverseA":scale(centerward,-1),
            "centerwardElevationDegrees":math.degrees(math.atan2(centerward[1],horizon)),
            "centerControl":cut(face,eye,centerward),"registeredSourceFiniteMonitor":face,
            "centerOffsetUV":[.5,0],"finiteFaceCenter":face["center"],
            "views":views,"eightProspective":trials,"nativeFirstTouchOffsetReceipt":None,
            "physicalCalibration":None}


def station_route(rows, point):
    return signed_route([r[point] for r in reversed(rows)])


def bar(native, last, tail):
    coil=last["stations"]
    layered=tail["seventh"]
    table=native["table"]["finished_table"]
    u=[1/math.sqrt(2),0,-1/math.sqrt(2)]
    marks=[add(table,scale(u,r)) for r in (1,1.5,2)]
    radius=1.3
    step=math.pi/16
    source_axis_model={
        "arcMeasureAppointment":.765763209,"chordMeasureAppointment":.764533695,
        "comparisonRadius":radius,"comparisonAngularIntervalDegrees":11.25,
        "arc":3*radius*step,"chords":6*radius*math.sin(step/2),
        "signedInverseAngularDegrees":-33.75,"actualStationsOrTableMount":None
    }
    assert abs(source_axis_model["arc"]-.765763209)<1e-9
    assert abs(source_axis_model["chords"]-.764533695)<1e-9
    return {"fixedSeatG":[3,0,-3],"interpolation":{
                "groundDirectedOne":signed_route([[3,0,-3],[3,0,-2.5],[3,0,-2]]),
                "A04At45":signed_route(marks),"A04FromFour":1,"middleSix":1.5,"toEight":2,
                "actualSeatDisplacement":[0,0,0]},
            "fixedSixAssociated":source_axis_model,
            "layeringZero":{"route27To24":station_route(layered["stations"],"origin"),
                "developed":layered["centerlineDeveloped"],"chords":layered["chordSum"],
                "stations":layered["stations"],"intervals24To27":layered["intervals"]},
            "assemblyRibbon":{"route27To24":station_route(coil["stations"],"point"),
                "developed":coil["length"],"stations":coil["stations"],"reverseIntervals":coil["reverse"]},
            "occupied":{"station24":coil["valveStation24"],"margin":coil["valveMargin"]},
            "authored":coil["authoredAddresses"],
            "historicPhases":{"prepared":{"turn":2,"fraction":.2},"filed":{"turn":3,"fraction":.2},
                              "carriedFraction":0,"newPrepared":None,"newFiled":None,"newCarried":None},
            "prospectiveMarkA04":last["oag"]["A04Prospective"],
            "actualSameOccurrenceCob":None,"actualDifference":None}


def stock(native,last,foot):
    ray=last["oag"]["gaugeRay"]
    a,b=native["gauge"]["section"]
    forward=ray["seatBack"]
    difference=tuple(sub(forward["exit"],forward["entry"]))
    root=(native["table"]["finished_table"][1]-a[1])/(b[1]-a[1])
    assert abs(root+12.9)<1e-10
    w,p=[3,2.4,-1],[3,1.1,-3.175]
    # Exact rational depth in the cited W→P construction.
    t=F(24,13)
    x=-1+t*(F(-127,40)+1)
    d=t*F(1,120)
    assert x==F(-326,65) and d==F(1,65)
    ground={"W":w,"P":p,"X_A":[3,0,float(x)],"X_B":chart_b([3,0,float(x)]),
            "t":str(t),"reverseFromP":str(1-t),"signedHERE":str(x+5),
            "WorldSix":"63/130","farLanding":"-67/130",
            "positivePartition":["63/130","67/130"],"midpointVariances":["-1/65","+1/65"],
            "detachedPShift":"1/120","cutShift":str(d),"oppositeDeficit":str(x-d+5),
            "separatePadding":.015,"difference":"1/2600","ratio":"40/39"}
    return {"seatBack":{"source":native["gauge"],"forward":forward,"inverse":ray["seatBackInverse"],
                       "signedVector":difference,"worldZDepth":abs(difference[2]),
                       "gaugeTableParameter":root,"inverseParameter":1-root,
                       "gaugeTableIntersection":ray["planeCut"],
                       "projectedMinusDetachedCut":ray["planeResidualToProspectiveMark"]},
            "station24":native["valve"],
            "folds":{"wHere":last["flap"]["wComparisons"]["here_only"]["first_stock"],
                     "wMonitor":last["flap"]["wComparisons"]["monitor_only"]["first_stock"],
                     "kDetached":last["flap"]["kQuarterSweep"],"actualFlap":None},
            "hipSacral":last["oag"]["hips"],"panForward":last["oag"]["panForward"],
            "panReverse":last["oag"]["panReverse"],"u3":last["oag"]["U3"],
            "groundRemainder":ground,
            "elevation":{"inherited":math.degrees(math.atan(1/math.sqrt(2))),"compare":45,
                         "difference":math.degrees(math.atan(1/math.sqrt(2)))-45,
                         "reciprocalDifference":45-math.degrees(math.atan(1/math.sqrt(2))),
                         "detachedEdgeMovementEach":.037337105,"J06DepthShortfall":.053949487},
            "smallSurveyRingRemainder":last["references"]["assignment"]["alternative06MinusNearest"],
            "ringToBarPlaneClearGap":.5,"purchasing":last["pointer"],
            "footing":{"boundedFirstStock":foot["coil"]["first_operation"],
                       "boundedSecondStock":foot["coil"]["next_operation"],
                       "collision":foot["coil"]["interference"],"retained":foot["coil"]["retained"],
                       "connector":{"pointCount":65,"faceCount":64,"measuredLength":1.9819191643,
                         "meanFaceLengthIfEqual":1.9819191643/64,"addresses":"negative through zero",
                         "sharedLawWithGroundDeficit":None}}}


def main():
    scratch=Path(sys.argv[1])
    native=read(scratch/"guards.json")
    ordinary=read(scratch/"contacts.json")
    assert {v["input"] for v in ordinary}=={"mouse","touch"}
    assert all(v["namedSelection"]["turn"]==0 for v in ordinary)
    last=read(HALL/"earline-head-cr171/evidence.json")
    half=read(HALL/"earline-head-cr168-platings/half-cob-evidence.json")
    foot=read(HALL/"earline-head-cr169/footing-evidence.json")
    tail=read(ROOT/"docs/architecture/inspectioning/one-working-machine/cr171-tail-b/evidence.json")
    data={"source":{"nativeExecutable":"4646a580d3a6ad52363013408d288a55070b9dd9",
          "nativeSeal":"f8499fd1d74852bbfcbb7f8b52b3836100c6cba0",
          "mainPrint":"b3aae50c18243f40fe0c070f74b9e5fd9c7ed219",
          "emergency":"b8ed21f791d584d15099ea02b07b6362765d2996",
          "priorHeadA":"25bc6e874fff329ce69e341a1a1abd8eff822731",
          "ordinaryMode":"sealed exact successor, disposable anonymous, synthetic RE-STEP disabled"},
          "screen":optical(native,ordinary),"ordinary":ordinary,
          "nativeControls":{k:native[k] for k in ("unready","repeated","stale","short","controls")},
          "bar":bar(native,last,tail),"stock":stock(native,last,foot),
          "directedHalves":{"groundDownUnder":half["halves"]["ground"],
              "filedSeatLocalHereAcross":half["halves"]["filedPrepared"],
              "nativePinning":half["halves"]["nativePinning"],
              "seventhFiniteArchived":last["seventh"]["historicalFiniteCut"],
              "wSeam":last["seventh"]["wSeam"],"kBar":last["seventh"]["kSeam"],
              "sameMaterialOccurrenceTransfer":None},
          "detents":{"offices":last["seventh"]["detents"],"pairedPhase":None,"audio":"YELLOW",
                     "mountedContactPair":None}}
    (HERE/"evidence.json").write_text(json.dumps(data,ensure_ascii=False,indent=2)+"\n")


if __name__=="__main__":
    main()
