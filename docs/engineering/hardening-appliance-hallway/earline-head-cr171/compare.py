"""Recompute Head A CR-171 operands from the native read and filed evidence."""
import itertools
import json
import math
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
HALLWAY = HERE.parent
ROOT = HERE.parents[3]
sys.path.insert(0, str(HALLWAY / "earline-head-cr169"))
from compare import add, chart_b, coordinates, dot, norm, scale, signed_route, sub, sweep, unit, vector_b


def read(path):
    return json.loads(path.read_text())


def turn(a, b):
    return math.degrees(math.acos(max(-1, min(1, dot(unit(a), unit(b))))))


def section(stock, a, b):
    return sweep(a, b, stock)


def purchasing(cr169, cr170):
    rows = cr169["rows"]
    tail = cr170["tail"]
    previous, terminal = tail["orderedTailReturn"]["A"][-2:]
    t = unit(sub(terminal, previous))
    first = tail["tailToDoorExtensions"][0]
    c = first["pointA"]
    f = [rows[0]["roofEndpoint"][0], 0, rows[0]["roofEndpoint"][2]]
    pointer = sub(f, c)
    run = norm([pointer[0], 0, pointer[2]])
    down = -pointer[1]
    theta = math.degrees(math.atan2(run, down))
    exact_45_run = add(c, [pointer[0], -run, pointer[2]])
    exact_45_drop = add(c, scale([pointer[0], -run, pointer[2]], down/run))
    ground = add(terminal, scale(t, -terminal[1]/t[1]))
    up = [0, 1, 0]
    assert abs(theta-44.460823) < 1e-6
    assert [r["id"] for r in tail["tailToDoorExtensions"] if r["forwardFinite"]] == ["ROOMING/01"]
    assert norm(sub(c, add(terminal, scale(t, first["t"])))) < 1e-8

    best = min((sum(row["allRingGaps"][i] for row, i in zip(rows, p)), p)
               for p in itertools.permutations(range(8)))
    assert best[1] == tuple(range(7, -1, -1))
    g, w, k = [3, 0, -3], [3, 2.4, -1], [3, 1.10, -1]
    w_ground = [w[0], 0, w[2]]
    ring = [r[0] for r in cr169["ring"]["rises"]]
    for row in rows:
        assert abs(norm(sub([row["roofEndpoint"][0], 0, row["roofEndpoint"][2]], g)) - 4.6) < 1e-8
    readings = []
    stock = cr169["seat"]["stock"]
    for row, extension in zip(rows, tail["tailToDoorExtensions"]):
        points = row["route"]["A"]
        foot = [points[1][0], 0, points[1][2]]
        approach = [points[0], points[1], foot, points[2], points[3], points[4]]
        readings.append({
            "address": row["address"], "nearestRing": row["nearestRingIndex"] + 1,
            "bearing": row["azimuth"], "ringGaps": row["allRingGaps"],
            "finiteDoor": row["doorCorners"], "thresholdRoute": row["route"],
            "doorCutMargin": row["finiteMargin"], "preparedDistanceToEight": row["route"]["length"] + 1.5,
            "unsupportedToThree": row["doorToPostGap"], "postFoot": foot,
            "groundwardAndRisingComparison": signed_route(approach),
            "postUnitA": up, "postUnitB": vector_b(up),
            "detachedGroundwardAndPostProxyStock": [section(stock, a, b) for a, b in zip(approach, approach[1:])],
            "tailProjection": extension, "roofToCommonFifthResidual": row["roofToFifthResidualA"],
            "actualSignedJoin": None
        })

    return {
        "references": {"G": g, "W": w, "W_ground": w_ground, "K": k,
                       "G_to_W_ground": norm(sub(w_ground,g)), "ringRadius": 1.5, "surveyRadius": 4.6,
                       "barRadius": 2, "barPlane": {"point": k, "normal":[0,0,1]},
                       "groundRingPlane":{"point":g,"normal":up},
                       "diskPlaneIntersection":{"point":[3,0,-1],"direction":[1,0,0],
                         "groundRingReachesLine":False,"distanceFromG":2,"groundRingSeparation":.5},
                       "ring": [{"address":i+1,"point":p,"W_ground_gap":norm(sub(p,w_ground))}
                                for i,p in enumerate(ring)],
                       "survey": readings, "commonFifth": [8,4.414213562,-.585786438],
                       "assignment": {"count":math.factorial(8),"sum":best[0],
                         "oneBased":[i+1 for i in best[1]],
                         "alternative06MinusNearest":rows[5]["allRingGaps"][2]-rows[5]["allRingGaps"][1]}},
        "pointer": {
            "tailEnd": terminal, "tailUnitA": t, "tailUnitB": vector_b(t), "extension": first,
            "route":signed_route([terminal,c,f,[f[0],3,f[2]],[f[0],8,f[2]]]),
            "doorLocalC":coordinates(rows[0]["doorCorners"],c),
            "doorLocalF":coordinates(rows[0]["doorCorners"],f),
            "pointerA":pointer,"pointerB":vector_b(pointer),
            "inverseA":scale(pointer,-1),"inverseB":vector_b(scale(pointer,-1)),
            "run": run, "down": down, "downExcess": down-run, "length":norm(pointer),
            "fromDownDegrees":theta,"fromHorizontalDegrees":90-theta,"departureDegrees":theta-45,
            "reciprocalFromUpDegrees":turn(scale(pointer,-1),up),
            "oppositeSignFromDownDegrees":turn(scale(pointer,-1),scale(up,-1)),
            "exact45FixedRunPoint":exact_45_run,"exact45FixedRunResidual":sub(exact_45_run,f),
            "exact45FixedDropPoint":exact_45_drop,"exact45FixedDropResidual":sub(exact_45_drop,f),
            "tailFromDownDegrees":turn(t,scale(up,-1)), "tailGroundPoint":ground,
            "tailGroundToFootGap":norm(sub(ground,f)),
            "tailToPointerDegrees": turn(t,pointer), "pointerToPostDegrees":turn(pointer,up),
            "reversePostToPointerDegrees":turn(scale(up,-1),scale(pointer,-1)),
            "historicalLockingDegrees":135,
            "checkedProxyStock":stock,
            "proxyStockIntervals": {
                "detachedTailLeg":section(stock,terminal,c), "detachedDoorPointer":section(stock,c,f),
                "postRise":section(stock,f,[f[0],3,f[2]])},
            "firstPhysicalBreak":{"point":terminal,"required":"finite supported continuation from Tail end to C"},
            "doorOffices":{"Gallery":[4,4],"survey":[.84,2.05],"dimensionResidual":[3.16,1.95],
                           "sameOccurrenceMapping":None},
            "groundingFile":tail["folder"], "actualRodding":tail["actualRodding"]
        }
    }


def stations(native, cr170):
    path = "docs/architecture/inspectioning/one-working-machine/operating-witness.json"
    coil = [r for r in read(ROOT / path)["assembly"]["ribbon"] if 24 <= r["station"] <= 27]
    edges = []
    for a,b in zip(coil,coil[1:]):
        delta = sub(b["point"],a["point"])
        framed = [dot(delta,a[key]) for key in ("width","up","normal")]
        back = [dot(scale(delta,-1),b[key]) for key in ("width","up","normal")]
        edges.append({"from":a["id"],"to":b["id"],"A":delta,"B":vector_b(delta),
                      "length":norm(delta),"inverseA":scale(delta,-1),
                      "frameOrder":["width","up","normal"],"forwardAtFrom":framed,"inverseAtTo":back})
    assert [r["station"] for r in coil] == [24,25,26,27]
    valve = native["valve"]
    return {"source":f"{path}#/assembly/ribbon","stations":coil,"forward":edges,
            "reverse":list(reversed(edges)),"length":sum(e["length"] for e in edges),
            "net":sub(coil[-1]["point"],coil[0]["point"]),
            "valveStation24":valve["references"]["Station 24"],
            "coil24ToValve24":sub(valve["references"]["Station 24"],coil[0]["point"]),
            "valveMargin":valve["native_margin"],"closedInterval":valve["interval"],
            "installedActuation":valve["installed_actuation"],"newStationBinding":None,
            "authoredAddresses":cr170["toes"]["authored"],
            "appointedTilt":45,"historicalSeventhDegrees":35.264389683,"historicalVariance":-9.735610317}


def gauge(native, historical, cr169):
    a, b = native["gauge"]["section"]
    ray = unit(sub(b,a))
    table = native["table"]["finished_table"]
    basis = [[1,0,0],[0,0,-1],[0,1,0]]
    u, v, n = basis
    s = 1.5 / math.sqrt(2)
    mark = add(add(table,scale(u,s)),scale(v,s))
    k = dot(sub(table,a),n)/dot(ray,n)
    cut = add(a,scale(ray,k))
    stock = {native["gauge"]["stock"]["id"]:native["gauge"]["stock"]["bounds"]}
    blocked = section(stock, a, b)[0]
    blocked["length"] = norm(sub(blocked["exit"],blocked["entry"]))
    approach = historical["authored_turns"][1]["gauge"]["forward"]
    assert abs(blocked["length"]-.066900188) < 1e-8
    return {
        "source":native["gauge"],"tableSource":native["table"],"basis":basis,
        "A04Prospective":{"address":12,"radius":1.5,"angleDegrees":45,"markA":mark,"markB":chart_b(mark),
                         "route":signed_route([table,mark]),"actualCobMark":None,
                         "actualDifferenceAndInverse":None},
        "gaugeRay":{"origin":a,"unit":ray,"finiteEnd":b,"planeParameter":k,"planeCut":cut,
                    "planeResidualToProspectiveMark":sub(mark,cut),"reverseResidual":sub(cut,mark),
                    "inverseFromFiniteEndParameter":norm(sub(cut,b)),
                    "seatBack":blocked,"seatBackInverse":section(stock,b,a)[0],
                    "planeForward":k>=0},
        "historicalSameOccurrence":{key:approach[key] for key in (
            "source","road_point","gauge_pose","displacement_components","coefficient_recomposition_residual")},
        "fourMedia":cr169["seat"]["fourMedia"],"panForward":cr169["seat"]["forwardPan"],
        "panReverse":cr169["seat"]["reversePan"],"U3":cr169["seat"]["U3"],
        "U3Hits":cr169["seat"]["U3Hits"],"hips":cr169["seat"]["heelAndHips"]
    }


def main():
    directory = Path(sys.argv[1])
    native = read(directory / "native.json")
    prior = read(HALLWAY / "earline-head-cr169/evidence.json")
    old = read(HALLWAY / "earline-head-cr170/evidence.json")
    historical = read(directory / "scissors.json")
    eighth = read(HALLWAY / "earline-head-cr158-seventh-exact.json")
    before, after, returned = [native["regards"][key] for key in ("before","across","returned")]
    assert before == returned and before["projection"] != after["projection"]
    diff = [sub(q,p) for p,q in zip(before["projection"],after["projection"])]
    by_view = [norm(sub(*r["projection"])) for r in (before,after,returned)]
    stock = prior["seat"]["stock"]
    # This older module has the same filename. Load its independent analytic sweep.
    import importlib.util
    spec = importlib.util.spec_from_file_location("fold170", HALLWAY / "earline-head-cr170/compare.py")
    fold = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(fold)
    k = [3,1.1,-1]
    k_stock = {key:fold.fold_stock((1,5,4),bounds,k) for key,bounds in stock.items()}
    k_contacts = {key:hit for key,hit in k_stock.items() if hit is not None}
    axis_span = norm(sub(*native["seam"]["working"]))
    result = {
        "source":{"native":"277d9cbadd44247c5246e97564394be628b4db94",
                  "authority":"1b4fd3028b701cdc1dc6734d262c3f6e5cfd41b6",
                  "cr169":"ce6a05d13b282fdcffcd1f6a4205ab95a9e10ccf",
                  "cr170":"22edd11c472e9b65d1758d065c4db318e95fb748",
                  "historicalSources":"c95077cff36dd7f2788ef89ba1037f25008d011e",
                  "doll":"7dd8d79546d58c41d14ae0b39cec1be9da4a43d1","units":"EX-TENTS or explicitly designated screen units",
                  "turnAcquired":None,"rod":"Head A · BEARINGING ARCHWAY S, last evidenced"},
        **purchasing(prior,old),
        "stations":stations(native,old),
        "oag":gauge(native,historical,prior),
        "regards":{"source":native["regards"],"projectionDeltas":diff,"projectionLengths":by_view,
                   "exactOpticalReturn":True,"o2ToO3SourceBinding":None,
                   "ordinary":read(directory / "ordinary.json")},
        "seventh":{"threshold":native["seam"]["threshold"],
                   "wSeam":native["seam"]["reliable"]["seam"],"kSeam":native["seam"]["working"],
                   "axisSpan":axis_span,"axisSeparation":1.3,
                   "historicalFiniteCut":eighth["matched_packets"]["A"]["signed_historical_cut"],
                   "detentPairMount":None,"pairedPhase":None,"audio":"YELLOW",
                   "detents":[
                       {"office":"Inaugural NAV","producer":"Inaugural.operate/2",
                        "closure":"across, appointed traversal rehearsal, completed course endpoint within 1e-7",
                        "historicalWord":"THUNK","pairedAudioWitness":None},
                       {"office":"Historical drawer","producer":"Diorama.operate/2",
                        "closure":"fully pulled within the separately furnished drawer rehearsal",
                        "withdrawal":"held release","pairedAudioWitness":None}],
                   "controls":{"oneOnly":"native independent simulated endpoint",
                               "mismatchedTime":"no common clock, occurrence or phase record",
                               "oppositeBearing":"projection or inverse alone gives no engagement",
                               "withheld":"individual offices retained, paired result absent",
                               "exactReturn":"optics restore, no engagement attributed"}},
        "flap":{"native":native["seam"]["wedging"],"wComparisons":old["fold"]["comparison"],
                "kQuarterSweep":{"axis":k,"radius":4,"angleFromHorizontal":45,"contacts":k_contacts,
                  "scope":"Detached waist lower face rotated around K; stock proxies with zero plate thickness."},
                "actualElectedSide":None}
    }
    (HERE / "evidence.json").write_text(json.dumps(result,ensure_ascii=False,indent=2)+"\n")


if __name__ == "__main__":
    main()
