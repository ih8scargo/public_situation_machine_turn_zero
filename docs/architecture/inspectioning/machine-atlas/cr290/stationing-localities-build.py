#!/usr/bin/env python3
"""Build the one CR-292 Stationing register and its signed static Plating."""
import json
import math
import re
import sys
from decimal import Decimal as D, localcontext
from html import escape
from pathlib import Path

raw = json.loads(Path(sys.argv[1]).read_text())
out = Path(sys.argv[2])
PI = D("3.141592653589793238462643383279502884197169399375105820974944592307816406286")
RADIUS = D("1.30")
PRECISION = 62
TOLERANCE = 2e-14
CENTER = [D(3), D("3.6"), D(-3)]
AXIS = {"A": {"up": [0,1,0], "out": [0,0,1]}, "B": {"up": [0,0,-1], "out": [0,1,0]}}
GOBBS_SEAL = "5b7b27c7f4e3f0896de91a44cb24af67c7580603"
PRINT = "e6075f7c57afd335c5064959f4360fc023e8bfd0"
PREDECESSOR = "1ddbcbb9dc260d3a811a2023f2aa1c9b4190bc56"
ROOT = "https://github.com/ih8scargo/public_situation_machine_turn_zero"
OFFICE = "correspondencing:engineering/station/"
PIPE = "cb:yt-pipe/station/"
SOURCE_FILES = {
    "ring": "lib/public_situation_machine_turn_zero/workshop/co_building.ex#L273-L287",
    "ordinary": "lib/public_situation_machine_turn_zero/architecture/at_rest_station_registration.ex#L333-L365",
    "returnCourse": "lib/public_situation_machine_turn_zero/workshop/gallery_course.ex#L23-L67",
    "chart": "lib/public_situation_machine_turn_zero/architecture/card_relationings.ex#L63-L92",
    "computatorium": "lib/public_situation_machine_turn_zero/architecture/computatorium.ex",
    "pivot": "lib/public_situation_machine_turn_zero/architecture/seventh_pivot.ex",
    "ribbon": "lib/public_situation_machine_turn_zero/architecture/at_rest_ribbon_registration.ex#L28-L68",
    "caging": "lib/public_situation_machine_turn_zero/architecture/emerging_line.ex",
}
PIVOT_RECEIPT = f"{ROOT}/blob/{GOBBS_SEAL}/docs/architecture/constitutional-invariants/rounds/gobbs-cr292-six-pivot/return.json"


def sub(a, b):
    return [x-y for x,y in zip(a,b)]


def distance(a, b):
    return math.hypot(*sub(a,b))


def chart_b(p):
    x,y,z = p
    return [x+3,z+D("5.02"),D(".4")-y] if isinstance(x,D) else [x+3,z+5.02,.4-y]


def sin(x):
    term = total = x
    for n in range(1, 75):
        term *= -x*x/D((2*n)*(2*n+1))
        prior, total = total, total+term
        if total == prior:
            break
    return total


def ideal(i):
    if i % 8 == 0:
        direction = {0:(0,1),8:(1,0),16:(0,-1),24:(-1,0)}[i % 32]
        s,c = map(D,direction)
    else:
        angle = PI*(i % 32)/16
        s,c = sin(angle), sin(PI/2+angle)
    return [CENTER[0]+RADIUS*s,CENTER[1],CENTER[2]+RADIUS*c]


def pair(id1, id2, center, numbers):
    return {"center": center, "offsets": {i: numbers-i for i in range(id1,id2+1)}}


def stations_and_spans():
    native_rows = raw["ring"]["addresses"]
    assert [row["ordinal"] for row in native_rows] == list(range(33))
    ordinary = raw["ring"]["ordinary"]
    assert set(row["address"][1] for row in ordinary["A"]["stations"]) == set(range(20,33))
    chart_a = {row["ordinal"]:row["A"] for row in native_rows}
    chart_b_native = {row["ordinal"]:row["B"] for row in native_rows}
    for chart, expected in (("A",chart_a), ("B",chart_b_native)):
        assert all(row["point"] == expected[row["address"][1]] for row in ordinary[chart]["stations"])
    prefix_sum = [0.0]
    for i in range(1,33):
        prefix_sum.append(math.fsum(distance(chart_a[k],chart_a[k+1]) for k in range(i)))
    rows = []
    for row in native_rows:
        i = row["ordinal"]
        a,b = row["A"],row["B"]
        ia = ideal(i)
        ib = chart_b(ia)
        item = {
            "nativeAddress": PIPE+str(i), "ordinal": i, "chartA": a, "chartB": b,
            "AFromNativeB": row["A_from_B"], "idealA": ia, "idealB": ib,
            "azimuthDegreesExact": D(i)*D("11.25"),
            "phase": "ring-entry" if i == 0 else "ring-exit" if i == 32 else "ring-intervening",
            "priorAddress": PIPE+str(i-1) if i else None,
            "developedIdeal": RADIUS*i*PI/16,
            "developedNativeChord": prefix_sum[i],
            "nativeVsIdealA": distance(a,list(map(float,ia))),
            "nativeVsIdealB": distance(b,list(map(float,ib))),
            "chartCommutationResidual": distance(b,chart_b(a)),
            "chartReturnResidual": distance(a,row["A_from_B"]),
            "ordinaryStationRead": i >= 20,
            "mountedFaceOrMaterialReceipt": None,
        }
        assert max(item["chartCommutationResidual"],item["chartReturnResidual"]) < TOLERANCE
        rows.append(item)
    spans = []
    for first,last in ((0,12),(0,20),(0,24),(20,24),(20,32),(24,32),(0,32)):
        n = last-first
        installed = math.fsum(distance(chart_a[k],chart_a[k+1]) for k in range(first,last))
        ideal_arc = RADIUS*n*PI/16
        equal_chord = 2*RADIUS*n*sin(PI/32)
        spans.append({"first":first,"last":last,"intervals":n,"degrees":D("11.25")*n,
                      "idealArc":ideal_arc,"equalChord":equal_chord,"nativeChord":installed,
                      "nativeMinusChordModel": D.from_float(installed)-equal_chord,
                      "nativeMinusIdeal":D.from_float(installed)-ideal_arc})
    assert rows[0]["idealA"] == rows[32]["idealA"]
    assert rows[0]["nativeAddress"] != rows[32]["nativeAddress"]
    assert rows[0]["phase"] != rows[32]["phase"]
    assert chart_a[0] != chart_a[32]
    return rows,spans


def reflection_controls(stations):
    working = pair(24,32,28,56)
    scissors = pair(20,32,26,52)
    ideal_center_b = chart_b(CENTER)
    for table in (working,scissors):
        mapping = table["offsets"]
        assert [k for k,v in mapping.items() if k == v] == [table["center"]]
        assert all(mapping[mapping[i]] == i for i in mapping)
    comparisons = []
    for a,b in ((25,31),(26,30),(27,29),(28,28)):
        row = {"addresses":[OFFICE+str(a),OFFICE+str(b)],
               "nativeReferences":[PIPE+str(a),PIPE+str(b)],"selected":None,
               "signedABearing":sub(stations[b]["chartA"],stations[a]["chartA"]),
               "signedBBearing":sub(stations[b]["chartB"],stations[a]["chartB"]),
               "reciprocalA":sub(stations[a]["chartA"],stations[b]["chartA"]),
               "reciprocalB":sub(stations[a]["chartB"],stations[b]["chartB"]),
               "placementAuthority":None}
        for axis,center in (("A",CENTER),("B",ideal_center_b)):
            offsets = sub(stations[a]["ideal"+axis], center)
            x,y,z = offsets
            mapped = [-z,y,-x] if axis == "A" else [-y,-x,z]
            expected = sub(stations[b]["ideal"+axis],center)
            row["idealReflectionResidual"+axis] = distance(mapped,expected)
            assert row["idealReflectionResidual"+axis] < TOLERANCE
        comparisons.append(row)
    for item in comparisons:
        assert item["signedABearing"] == [-x for x in item["reciprocalA"]]
        assert item["signedBBearing"] == [-x for x in item["reciprocalB"]]
    assert working["offsets"][25] == 31 and scissors["offsets"][25] == 27
    assert scissors["offsets"][26] == 26 and working["offsets"][26] == 30
    scalars = []
    for i in range(20,33):
        a = D(".49")+D(".0375")*(i-20)
        b = D("1.43")-a
        scalars.append({"ordinal":i,"a":a,"b":b,"lengthSquared":a*a+b*b+D(".16")})
    assert scalars[0]["lengthSquared"] == D("1.2837") and scalars[6]["lengthSquared"] == D("1.18245")
    return {"workingQuarter":working,"scalarScissors":scissors,
            "signedOfficeComparisons":comparisons,"scissorValues":scalars,
            "letterDigitCorrespondence": {"from":"13","toward":"31","office":"documentary digit reversal"},
            "root":{"identity":"U13","readings":4,"coilSample":72,"placedInterval":[.48,.52]}}


def capture_return(stations):
    course = raw["returned_course"]
    final = next(part for part in course["segments"] if part["id"] == "around-course")
    approach, repeated_ring, exit_points = final["points"][:1], final["points"][1:34], final["points"][34:]
    assert len(repeated_ring) == 33 and repeated_ring[0] == repeated_ring[-1]
    assert max(distance(p, s["chartA"]) for p,s in zip(repeated_ring,stations)) < TOLERANCE
    return {"id":course["id"],"version":course["version"],
            "approach":{"A":approach,"B":list(map(chart_b,approach)),"ringAzimuth":None},
            "exit":{"A":exit_points,"B":list(map(chart_b,exit_points)),"ringAzimuth":None},
            "otherSections":[dict(p, pointsB=list(map(chart_b,p["points"])))
                             for p in course["segments"] if p["id"] != "around-course"],
            "repeatedEndpointInCourse":repeated_ring[0], "nativePipeExitResidualFromZero":
            distance(stations[0]["chartA"],stations[-1]["chartA"]),
            "pinReadOnly":course["pin"], "installedConnection":None}


def eye_bar():
    e = [D(str(n)) for n in raw["fixed"]["eye"]]
    stock_z = D(str(raw["fixed"]["monitor_stock"]["origin"][2]))
    half_width = D("1.20")
    ends = [[e[0]-half_width,e[1],e[2]],[e[0]+half_width,e[1],e[2]]]
    vector_a = sub(e,[e[0],e[1],stock_z])
    head = raw["native_pivot"]["remainders"]["stored_head"]
    assert e[2]-stock_z == D("-1.99") and e[2]+1 == D("-2.00")
    assert head[0] > float(ends[1][0])
    return {"source":"civic-registration.json#/registration/eye + /monitor; filed 2.4 transverse width",
            "eyeA":e,"eyeB":chart_b(e),"endpointsA":ends,"endpointsB":[chart_b(p) for p in ends],
            "stockTowardHereA":vector_a,"stockTowardHereB":[0,vector_a[2],0],
            "nominalSetback":D("2.00"),"stockSetback":D("1.99"),
            "projectedGlobularCobComparison":D("2.51"),"projectedCobRemainder":D(".49"),
            "decimalModelHeadRemainderGobbs48":raw["native_pivot"]["remainders"]["head_x_remainder"],
            "decimalOnStoredHead":D(str(head[0]))-D("3")-D("1.275"),
            "finiteHeadMiss":distance(head,list(map(float,ends[1]))),
            "installedRibbonReceiver":None}


def world_sources():
    world = raw["worldly_sources"]
    bounds = world["world_bounds"]
    assert sub(bounds[1],bounds[0]) == [8,8,8]
    assert len(world["rail"]) == 10 and len(world["rooming"]) == 8
    # The cell index is a documentary address of a unit subdivision, with all placements held.
    cells = [{"index":[i,j,k],
              "lowerA":[D(".5")+i,j,D("-6.5")+k],
              "upperA":[D("1.5")+i,j+1,D("-5.5")+k]}
             for i in range(8) for j in range(8) for k in range(8)]
    assert len(cells) == 512 and len({tuple(row["index"]) for row in cells}) == 512
    for cell in cells:
        b0,b1 = chart_b(cell["lowerA"]),chart_b(cell["upperA"])
        cell["lowerB"] = list(map(min,b0,b1))
        cell["upperB"] = list(map(max,b0,b1))
    five = world["structural_five"]
    scale = .01 / math.hypot(*five["offset"])
    displacement = [scale*v for v in five["offset"]]
    five["availableComparison"] = {"length":.01, "fromA":five["point"],
        "vectorA":displacement, "vectorB":[displacement[0],displacement[2],-displacement[1]],
        "mountedReceiver":None}
    return dict(world, appointedCount="8 × 8 × 8", documentaryCells=cells,
                authoredCellToCageTransform=None, railToRingMount=None)


def evidence_refs():
    return {
        25: ("Bill Green XXVI · A-first","#36","CUBICAL Letter Caging; Upstanding through 26",
             f"{ROOT}/issues/36#issuecomment-8116526434", f"{ROOT}/issues/36#issuecomment-8116295326"),
        26: ("Projectioning-er MOBS","Station 26","2×13; U13 and discrete Projectioning",
             f"{ROOT}/blob/27b2aad5c8fd3231140e36f723b92fca8b0c2622/docs/correspondencing/projectioning-mobs/cr292-stationing-26/receiving.md", f"{ROOT}/blob/a7cd6767f0f95ae27786c8860f077c29ec3de034/docs/correspondencing/projectioning-mobs/cr292-six-fixed/return.md"),
        27: ("EARLINE FROM HERE · Head A","#37","9–6–3; '3 by 2 7' awaits clarification",
             f"{ROOT}/issues/37#issuecomment-8116543043", f"{ROOT}/issues/37#issuecomment-8116195083"),
        28: ("Gobbs FROM HERE","#35","Sole ordinary integration and directed fitment",
             f"{ROOT}/blob/474f917a7e6a79410f6ca9a85fd446ac9e90caf3/docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr292-stationing/receiving.md", PIVOT_RECEIPT),
        29: ("EARLINE FROM HERE, FROM HERE · Tail B","#37","Recipient authority and reciprocal Human Furnishing",
             f"{ROOT}/issues/37#issuecomment-8116519773", f"{ROOT}/issues/37#issuecomment-8115574206"),
        30: ("Independent Inspectioning-er MOBS","ordinary Station","6×5; Purchasing Surfacing and standinging landinging",
             f"{ROOT}/blob/9b17f442fb56da0df36705a32a2fb901853c5594/docs/correspondencing/inspectioning-er-mobs-receiving-cr292-station-30-2026-12-27.md",
             f"{ROOT}/blob/8071b757bb1e4d1eaafe9a5e9008ef5f7fcfef4b/docs/architecture/constitutional-invariants/rounds/independent-cr292-six-seventh-pivot-changed/return.json"),
        31: ("Bill Green XXV · B-first","#36","13 reversed; reciprocal Closure TOWARD 25",
             f"{ROOT}/issues/36#issuecomment-8116495782", f"{ROOT}/blob/73136acddcabd4e8297b035be8283ef007ea5fa6/docs/engineering/hardening-appliance-hallway/bill-xxii-janusite-atlas/cr292-xxv-reciprocal-return.md#six-fixed-seventh-pivot-and-eight-receiving--worked-return"),
    }


def offices():
    rows = []
    new_witnesses = {
        26: f"{ROOT}/blob/00394c3421c2d61465bc17b2d4b5ca90cf80d23a/docs/correspondencing/projectioning-mobs/cr292-stationing-26/interim.md",
        30: f"{ROOT}/blob/2bb1bb8dcd1877e7494fce006a5d5369ecf53090/docs/correspondencing/inspectioning-er-mobs-cr292-station-30-worked-return.md",
    }
    for index,(office,locality,charge,receipt,evidence) in evidence_refs().items():
        rows.append({"address":OFFICE+str(index),"from":office,"issueOrStanding":locality,
                     "appointment":charge,"toward":OFFICE+"32","counterpart":OFFICE+str(56-index),
                     "print":PRINT,"receiving":receipt,"priorPublicReturn":evidence,
                     "currentPublicWitness":new_witnesses.get(index),
                     "nativeCrossReference":PIPE+str(index),
                     "phase":"documentary Regard",
                     "qualifiedNativeFace":None,"originalMaterialPoint":"retained in authorized custody",
                     "originalDatum":"retained in authorized custody","actualTerm":"retained in authorized custody",
                     "TURN":"ZERO","materialReceiptEffect":"none"})
    return rows


def svg(data):
    body = []
    def line(x1,y1,x2,y2,cls):
        body.append(f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" class="{cls}"/>')
    def label(x,y,cls,words,anchor="start"):
        body.append(f'<text x="{x}" y="{y}" class="{cls}" text-anchor="{anchor}">{escape(str(words))}</text>')
    def circle(x,y,r,cls):
        body.append(f'<circle cx="{x}" cy="{y}" r="{r}" class="{cls}"/>')
    def panel(x,y,w,h):
        body.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="9" class="panel"/>')
    def trace(points,cls):
        body.append(f'<polyline points="{" ".join(f"{x:.4f},{y:.4f}" for x,y in points)}" class="{cls}"/>')
    for center_x,chart in ((282,"A"),(785,"B")):
        panel(center_x-234,139,468,482)
        label(center_x-207,177,"heading",f"Chart {chart} · native ring")
        label(center_x-207,201,"copy", "X / Z · UP +Y" if chart=="A" else "X / Y · UP −Z")
        def plan(point):
            x,d = (point[0]-3,point[2]+3) if chart=="A" else (point[0]-6,point[1]-2.02)
            return center_x+121*x,399-121*d
        raw = [plan(row["chart"+chart]) for row in data["stations"]]
        line(center_x-196,399,center_x+196,399,"guide")
        line(center_x,217,center_x,567,"guide")
        trace(raw[:21],"unexposed")
        trace(raw[20:25],"six")
        trace(raw[24:29],"seven")
        trace(raw[28:],"eight")
        for i,(x,y) in enumerate(raw[:-1]):
            color = "refuse" if i==24 else "marked" if i in (20,26,28) else "tick"
            circle(x,y,4 if i in (0,20,24,26,28) else 2.4,color)
            ux,uy=(x-center_x)/157.3,(y-399)/157.3
            words = "0 / 32" if i==0 else str(i)
            label(x+ux*24,y+uy*24+4,"address",words,"middle")
        label(center_x,389,"copy","same centerline", "middle")
        label(center_x,413,"address","32 intervals","middle")
        label(center_x-207,597,"copy","0 and 32 share ideal position · different source phases")
    panel(1040,139,512,482)
    label(1070,177,"heading","Station 24 · finite refusal")
    label(1070,201,"copy","Upright cut through the radial X line · Chart A")
    p24=(1168,367)
    point_a=data["stations"][28]["chartA"]
    frame=data["pivot"]["charts"]["A"]["frames"][2]
    point_b=frame["stations"][-1]["raised"]
    y0,z0=data["stations"][24]["chartA"][1:]
    def project(point):
        return p24[0]+(point[2]-z0)*146, p24[1]-(point[1]-y0)*146
    sweep=[(p24[0]+.9192388155425*146*math.cos(math.radians(a)),
            p24[1]-.9192388155425*146*math.sin(math.radians(a))) for a in range(0,91,3)]
    trace(sweep,"trace")
    line(*p24,*project(point_a),"eight")
    line(*p24,*project(point_b),"seven")
    line(*project(point_a),*project(point_b),"guide")
    circle(*p24,7,"refuse")
    circle(*project(point_a),5,"tick")
    circle(*project(point_b),5,"marked")
    label(p24[0]-17,p24[1]+26,"address","24 fixed")
    label(project(point_a)[0]+10,project(point_a)[1]+4,"address","28 fixed")
    label(project(point_b)[0]+10,project(point_b)[1]+4,"address","28 trial")
    label(1070,445,"copy","1.30 EX-TENT separates the 28s at 90°.")
    label(1070,476,"copy","SIX overlap remains FOR Particularizing.")
    label(1070,507,"copy","EIGHT stock changes between 6.84° and 6.85° samples.")
    label(1070,538,"copy","P misses moving stock. Directed receiving remains HELD.")
    label(1070,564,"copy","Eye-level Bar setback · 2.00 nominal · 1.99 stock")
    label(1070,594,"address","The original .01 remains available.")
    panel(48,640,1504,211)
    label(73,678,"heading","The documentary Room · 24 → 32")
    label(73,703,"copy","25 ↔ 31  ·  26 ↔ 30  ·  27 ↔ 29  ·  28 receives accounts  ·  scalar scissors keeps 26 fixed independently")
    lane = ["Regarded from HERE","XXVI · Cage","Projectioning","Head A","Gobbs","Tail B","Independent","XXV · Closure","Human Return"]
    for i,n in enumerate(lane):
        x=128+i*166
        circle(x,752,8,"refuse" if i==0 else "marked" if i in (1,4,7,8) else "tick")
        label(x,781,"address",24+i,"middle")
        label(x,805,"copy",n,"middle")
    label(48,904,"footer","CR-292 · Bill Green XXVI · ONE Engineering Flag OVER ACROSS")
    label(1552,904,"footer","AT REST YELLOW · TURN ZERO", "end")
    styles = """
      .paper{fill:#152123}.panel{fill:#1c2a2b;stroke:#587174}
      text{font-family:system-ui,sans-serif;fill:#f2ebd8}.title{font:46px Georgia,serif}
      .heading{font:27px Georgia,serif}.copy{font-size:14px;fill:#d0dbcb}
      .address{font-size:15px;font-weight:600}.footer{font-size:13px;letter-spacing:1px;fill:#a5d9d6}
      line,polyline{fill:none;stroke-linecap:round;stroke-linejoin:round}
      .guide{stroke:#607679;stroke-width:1;stroke-dasharray:4 5}
      .unexposed{stroke:#93a9a8;stroke-width:3;stroke-dasharray:5 4}
      .six,.eight{stroke:#a5d9d6;stroke-width:3}.seven,.trace{stroke:#f7c580;stroke-width:3}
      .trace{stroke-dasharray:6 5;opacity:.7}.tick{fill:#a5d9d6}
      .marked{fill:#f7c580}.refuse{fill:#ffab97}
    """
    return f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1600 940" role="img" aria-labelledby="title">
<title id="title">CR-292 Stationing register, two native charts and the Return</title>
<style>{styles}</style>
<rect class="paper" width="1600" height="940"/>
<text x="48" y="74" class="title">From the whole dial to Return</text>
<text x="50" y="109" class="copy">33 native addresses, one signed public register, and seven documentary Standings in the same Room.</text>
{"".join(body)}
</svg>
'''


with localcontext() as ctx:
    ctx.prec = PRECISION
    rows, spans = stations_and_spans()
    reciprocity = reflection_controls(rows)
    depth_aliases = []
    for six,seven in zip(range(20,24),range(28,24,-1)):
        a = sub(rows[seven]["chartA"], rows[six]["chartA"])
        b = sub(rows[seven]["chartB"], rows[six]["chartB"])
        assert abs(a[0]) < TOLERANCE and abs(a[1]) < TOLERANCE and a[2] > .45
        depth_aliases.append({"nativeAddresses":[PIPE+str(six),PIPE+str(seven)],
                              "deltaA":a,"deltaB":b,"sharedInsetAxes":"native X/UP",
                              "samePoint":False})
    data = {
        "source":{"print":PRINT,"precedingBillSeal":PREDECESSOR,"actualOrdinary":raw["executable"],
                  "ordinarySeal":GOBBS_SEAL,"actualOrdinaryEvidence":PIVOT_RECEIPT,
                  "namespace":OFFICE+"<n>","nativeRingRevision":raw["ring"]["revision"],
                  "nativeSources":{key:f"{ROOT}/blob/{raw['executable']}/{path}" for key,path in SOURCE_FILES.items()},
                  "precision":{"idealDecimalDigits":PRECISION,"piAsSupplied":PI,
                               "native":"binary64 source and native Jason representation",
                               "numericAssertionTolerance":TOLERANCE,"units":["EX-TENT","degrees"]}},
        "standing":offices(), "human":{"from":"own HERE","toward":OFFICE+"24",
                                     "interference":"FOR Particularizing","return":OFFICE+"32",
                                     "reference":"TWO and EYE BAR","canElectNext":True,
                                     "turn":"ZERO","availableParticularizing":"0.01"},
        "chartAxes":AXIS,"ringCenterA":CENTER,"ringCenterB":chart_b(CENTER),
        "stations":rows,"spans":spans,"regionSources":raw["ring"]["region_sources"],
        "reciprocity":reciprocity,"independentReturnCourse":capture_return(rows),
        "fixed":raw["fixed"],"eyeBar":eye_bar(),"worldSources":world_sources(),
        "ribbon":raw["ribbon"],"pivot":raw["native_pivot"],
        "sharedScreenMarks":{"witness":f"{ROOT}/blob/00394c3421c2d61465bc17b2d4b5ca90cf80d23a/docs/correspondencing/projectioning-mobs/cr292-stationing-26/interim.md",
                             "pairs":depth_aliases},
        "gates":{"hinge24":"known finite interference. Actual owner-local mounting and support held.",
                 "receiving28":"known finite prepared stock and refusal. Directed same-occurrence owner phase, receiver and LOCK held.",
                 "ordinaryMap0to19":"native source available. Coverage in the older ordinary Stationing reader is unavailable.",
                 "authoredFive":"signed_door_receiving_transform and inverse held",
                 "materialToCoil":"signed_material_to_coil_and_receiving_transform held",
                 "publication":"documentary register and existing source pointers. No change to ordinary integration or custody."}
    }
    cells = data["worldSources"].pop("documentaryCells")
    data["worldSources"]["documentaryCells"] = "prepared cell array"
    encoded = json.dumps(data,ensure_ascii=False,indent=2,default=str)
    cell_rows = [json.dumps(cell,ensure_ascii=False,default=str,separators=(",",":")) for cell in cells]
    encoded = encoded.replace('"prepared cell array"', "[\n      " + ",\n      ".join(cell_rows) + "\n    ]", 1)
    def compact_vector(match):
        value = json.loads(match.group())
        return json.dumps(value,ensure_ascii=False,separators=(",",":")) if len(value) <= 5 else match.group()
    encoded = re.sub(r'\[\n[^\[\]\{\}]*?\n[ ]*\]', compact_vector, encoded)
    (out/"stationing-localities.json").write_text(encoded+"\n")
    (out/"plates/stationing-localities.svg").write_text(svg(data))
print("33 native addresses, both signed charts and inverses, 512 prepared index cells, and the sole Stationing Plating verified")
