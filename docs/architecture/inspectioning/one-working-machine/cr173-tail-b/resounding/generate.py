"""Rebuild Tail B's Round ONE inspection plates from pinned sources and measured observations."""
import argparse
from hashlib import sha256
from html import escape
import json
from math import dist
from pathlib import Path
import subprocess

OUT = Path(__file__).resolve().parent
BASE = "9585af4fa4701a840adbf588b0abc7891fe9e681"
ATLAS = "docs/architecture/inspectioning/one-working-machine"
TAIL = ATLAS + "/cr173-tail-b"
CI = "docs/architecture/constitutional-invariants/register.json"
SOURCES = {}


def source(commit, path):
    data = subprocess.check_output(["git", "show", f"{commit}:{path}"], cwd=OUT)
    SOURCES[path] = {"commit": commit, "sha256": sha256(data).hexdigest()}
    return json.loads(data)


def bpoint(p):
    return [p[0]+3, p[2]+5.02, .4-p[1]]


def apoint(p):
    return [p[0]-3, .4-p[2], p[1]-5.02]


def subtract(a, b):
    return [x-y for x, y in zip(a,b)]


parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--baseline", type=Path)
parser.add_argument("--retained", type=Path)
parser.add_argument("--increment", type=Path)
args = parser.parse_args()
evidence_path = OUT / "evidence.json"
previous = json.loads(evidence_path.read_text()) if evidence_path.exists() else {}


def reading(arg, name):
    return json.loads(arg.read_text()) if arg else previous.get(name)


baseline = reading(args.baseline, "baselineOrdinary")
retained = reading(args.retained, "retainedOrdinary")
increment = reading(args.increment, "incrementOrdinary")
ordinary = baseline["observations"] if baseline else []
by_name = {row["name"]: row for row in ordinary}
expected = "93b55e5f68ff60c9950417eb110e2a65b72e90a0"
if baseline:
    assert baseline["build"] == expected
    for row in ordinary:
        assert all(snap["turn"] == 0 and snap["material"] is None
                   for snap in row.values() if isinstance(snap, dict) and "turn" in snap)

latest = source(BASE, TAIL + "/loaded-rest/evidence.json")
six = source(BASE, TAIL + "/six-through-five/evidence.json")
bounds = source(BASE, TAIL + "/handle/evidence.json")
xxv = source("43237dabb97f6da76d2fb98ad38ac1458ac1ab15",
             "docs/engineering/hardening-appliance-hallway/bill-xxii-janusite-atlas/cr173-xxv/six-five/evidence.json")
registry = source(BASE, CI)
old_overlay = source("fa933c5b69e82556ea3f913a6043acaa290aab26",
                     "docs/architecture/inspectioning/earline-toy-box-sweep/proposed-overlay.json")
assert registry["currentRevision"] == "constitutional-invariants/2026-12-12.1"
assert len(registry["records"]) == 145 and len(old_overlay["proposals"]) == 7

center = bounds["sourceGeometry"]["table"]["center"]
monitor = [3, 2.39615, -1.01]  # Human printed comparison address, distinct from prior first TOUCH.
d_a, d_b = subtract(center,monitor), subtract(bpoint(center),bpoint(monitor))
length = dist(center,monitor)
assert abs(length-dist(bpoint(center),bpoint(monitor))) < 1e-12
assert dist(apoint(bpoint(monitor)),monitor)<1e-12
assert dist(apoint(bpoint(center)),center)<1e-12
go = {"monitorA": monitor, "monitorB": bpoint(monitor), "boreA": center, "boreB": bpoint(center),
      "outwardA": d_a, "outwardB": d_b, "inverseA": subtract(monitor,center),
      "inverseB": subtract(bpoint(monitor),bpoint(center)), "separation": length,
      "wristBasis": None, "installedHinge": None, "finiteCommonTransform": None}
first_offset = latest["wristReanchor"]

# Detached numeric sequence to check ordering and preserve the unmodified FROM.
# This ledger offers no mapping to the appliance correction controls.
origin = {"standingFrom": monitor, "turnedMaterial": 0, "carriedMaterial": 0}
proposal_offset = .20
preview = [monitor[0]+proposal_offset, *monitor[1:]]
correction_one = [monitor[0]+.05, *monitor[1:]]
correction_two = list(monitor)
revisions = []
for i, (a,b) in enumerate([(monitor,preview),(preview,correction_one),(correction_one,correction_two)]):
    revisions.append({"order":i,"AFrom":a,"ATo":b,"BFrom":bpoint(a),"BTo":bpoint(b),
                      "signedA":subtract(b,a),"signedB":subtract(bpoint(b),bpoint(a)),
                      "reverseA":subtract(a,b),"standingFrom":list(monitor),"materialTurn":0})
assert revisions[-1]["ATo"]==origin["standingFrom"]
cloth = {"centered": .11, "shifted": .20, "shiftedMargin": .11-.20,
         "scope":"Human's detached XXV comparator; not the separate +.03 U13 borrowed aperture"}
marked = next(row for row in six["crossings"] if row["segments"]==[0,114])
xxv_mark = next(row for row in xxv["crossings"] if row["address"] == [0,114])
operands = {
    "displayedRoundedOperandAbsolute": ".000283834",
    "strictCenterlineGapA": marked["signedA"],
    "strictCenterlineGapB": marked["signedB"],
    "strictCenterlineRemainder": marked["remainderFOUR"],
    "strictSignedResidual": marked["minusContinuous"],
    "analyticCircularRecutSignedResidualA": xxv_mark["smooth_circle_test"]["residual_continuous"],
    "sourceAuthoredAnalyticRecord": xxv_mark,
    "sampledSignedResidual": marked["minusThreeChords"],
    "scope":"separately rounded absolute and analytic signed residual have distinct operand and measure"
}

observation = [
    ("changed operand reopened","Door hidden at seated baseline; exact exposing control and stable center need connected replay."),
    ("settled active / finite qualification held","The two bodily ZERO offices, monitor registration and two EYES retain source. A fitted Wrist and bodily range remain open."),
    ("settled active / detached comparison only","Signed SIXTH and SEVENTH comparisons retain their own sources. A pending correction supplies no new closed material computation."),
    ("changed operand reopened","Surveyed Door and current prepared Pocketing are distinct. Withdrawal and a camera Return vary the Door record differently."),
    ("dormant / election required","Storybooking Hailing may be elected. Silent on-demand read is the independent witness, with no automatic bell."),
    ("refused imposter / checked scope","Treating restored camera as full Return fails the Door, lock and revision audit. Signed cut and actual receipt remain separate."),
    ("settled active / newly proposed correction lineage","Stored original authored material and prior TERM retain exact identity. The ordered two-correction link needs the same Particular and its current receipt."),
]
proposals = [{"office": row["office"],"existingStanding": row["relationStanding"],
              "dependencies": row["dependencies"], "tailDisposition": status, "reason": reason,
              "nextWitness": row["proposedPositiveWitness"], "adverse": row["proposedAdverseWitness"]}
              for row, (status, reason) in zip(old_overlay["proposals"], observation)]
state_fields = ["camera","selected","center","electedDoor","phase","prospect","lock","detent",
                "regardRevision","material","turn","precedingLocativeReceipt","source"]
return_diffs = {}
for name in ["inverse","withholding","reset","withdrawal","back"]:
    row = by_name.get(name,{})
    if "returned" in row and "prepared" in row:
        prior = row.get("locked",row["prepared"])
        next_state = row["returned"]
        return_diffs[name] = {
            "fromPreparedOrLocked": [k for k in state_fields if prior.get(k)!=next_state.get(k)],
            "fromEntering": [k for k in state_fields if row["entering"].get(k)!=next_state.get(k)],
            "sameCameraAsEntering": row["entering"].get("camera")==next_state.get("camera")
        }

evidence = {
    "sources":SOURCES, "registryRevision":registry["currentRevision"],"registeredOffices":145,
    "baselineOrdinary":baseline,"retainedOrdinary":retained,"incrementOrdinary":increment,
    "returnDeltas":return_diffs,"twelveEnteringStages":latest["stages"],
    "independentOwnerHistory":latest["ownerLocalTime"],"sameChartIsNotOwnerTransfer":True,
    "proposedPointToTable":go,"priorFirstTouchExtension":first_offset,
    "orderedDetachedCorrection": {"origin":origin, "increments":revisions, "ordinaryExecution":None},
    "cagingIntervals":latest["caging"]["successiveSpatialBoundaries"],
    "clothComparator":cloth,"preparedCloth": latest["cloth"]["preparedReference"],
    "u13ToWCM":xxv["retained"]["four_diagnostic"],"crossingOperands":operands,"signedCrossings":six["crossings"],
    "referencePins":six["pinning"],"pads":six["pads"],"periodicity":six["recurrence"],
    "finiteEndpointControls":six["endpointControls"],"precedingStitch":latest["cloth"]["priorLoop"],
    "nativeTIPAndStock":latest["netting"],"priorFlaps":six["stockStops"],
    "differentiatedReferenceMeasures":six["measures"],
    "macaroniAdverse":{"BellowsToCivic":.968877445,"HandToSlate":.983,
                       "roleIssue":7969600928,"physicalCATCH":None},
    "proposals":proposals, "staticLayout":previous.get("staticLayout",[])
}
evidence_path.write_text(json.dumps(evidence,indent=2)+"\n")

INK="#193241"
BLUE="#235990"
GREEN="#0b6656"
AMBER="#8f4a12"
LINE="#aebfc6"
PAPER="#f6fafb"


def label(x,y,value,size=21,color=INK):
    return f'<text x="{x}" y="{y}" fill="{color}" font-size="{size}">{escape(str(value))}</text>'


def line(points,color=LINE,width=1,dash="",closed=False):
    tag="polygon" if closed else "polyline"
    vertices=" ".join(f"{x:.2f},{y:.2f}" for x,y in points)
    d=f' stroke-dasharray="{dash}"' if dash else ""
    return f'<{tag} points="{vertices}" fill="none" stroke="{color}" stroke-width="{width}"{d}/>'


def mark(p,color, hollow=False):
    x,y=p
    fill=PAPER if hollow else color
    return f'<circle cx="{x:.2f}" cy="{y:.2f}" r="5" fill="{fill}" stroke="{color}" stroke-width="2"/>'


def rule(y):
    return line([(31,y),(729,y)])


def svg(name,title,desc,items,height):
    body=[f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 760 {height}" role="img" aria-labelledby="title desc">',
          f'<title id="title">{escape(title)}</title><desc id="desc">{escape(desc)}</desc>',
          f'<rect width="760" height="{height}" fill="{PAPER}"/>','<g font-family="system-ui,sans-serif">',
          label(29,51,title,34),label(30,84,desc,20,BLUE),rule(105),*items,rule(height-55),
          label(30,height-24,"EARLINE FROM HERE, FROM HERE · TAIL B · CR-173 ROUND ONE",18,GREEN),
          '</g></svg>']
    (OUT/name).write_text("\n".join(body)+"\n")


items=[label(30,143,"Ordinary encounter",22),label(420,143,"Source reading",22)]
pointer_row=by_name.get("pointer",{})
back_row=by_name.get("back",{})
return_row=by_name.get("inverse",{})
for idx,(caption,readout) in enumerate([
    ("TOUCH at restored entry", "Door 01 hidden at seated" if pointer_row.get("directDoorVisible") is False else "See exact source record"),
    ("Independent SWIRL", "Door selection becomes available" if pointer_row.get("selected") else "See lane-specific result"),
    ("Pocketing and LOCK", "[0, 0] prepared · LOCK separate" if pointer_row.get("locked") else "Check the separate prepared source"),
    ("Return to prior view", "Door and LOCK retained" if return_row.get("returned",{}).get("lock") else "Check the returned fields"),
    ("Back to Gallery", "Camera returns in selected ROOMING" if back_row.get("returned") else "Check the named navigation"),
    ("Proposal reset", "Separate qualification required"),
]):
    y=190+54*idx
    items.extend([label(30,y,caption,20),label(420,y,readout,18,AMBER if idx>=3 else GREEN),rule(y+20)])
items.extend([label(30,541,"Withhold preserves material · no consequential TURN",21,GREEN),
              label(30,576,"A restored camera supplies one field of Return.",20),
              label(30,608,"Track selection, center, LOCK, revision, receipt and TURN together.",18,AMBER)])
svg("encounter.svg","Return and the same Particular","Connected Door, selection, and entered versus returned fields",items,690)

items=[label(30,143,"B acquired receipt · same owner, separate temporal standing",21)]
for idx,(heading,note) in enumerate([
    ("Prior File · TERM 1 · TURN 1","Stored in ordered history"),
    ("Current File · next authored TERM · TURN 2","Same Tail coordinates. The prior active reader refuses."),
    ("Withheld next receiving","Sail Cloth appointment and ordered native Caging stay visible."),
]):
    y=199+72*idx
    items.extend([label(30,y,heading,21),label(30,y+28,note,18,BLUE if idx<2 else AMBER),rule(y+43)])
items.extend([label(30,446,"Human → discussion → Human handoff → PRINT → five Returns",19,GREEN),
              label(30,480,"C Panel / Cup · elect Hailing or inspect the saved outreading quietly",18),
              label(30,526,"Detached order: +.20 → −.15 → −.05 from one reference",20,BLUE),
              label(30,558,"The original FROM and the two ordered adjustments are retained.",18),
              label(30,589,"Same-Particular native proof requires the applied correction and history.",18,AMBER)])
svg("inheritance.svg","Keep the earlier standing","File, TERM, elected Tail and the preceding loop THROUGH U13",items,668)


def b_plan(p):
    return [193+57*(p[0]-6),319-53*(p[1]-2.02)]


items=[label(30,142,"B PLAN · X / Y and distinct source addresses",22)]
for row in six["pinning"]:
    a,b=[b_plan(bpoint(row[key])) for key in ["start","end"]]
    items.extend([line([a,b],BLUE,1.4),mark(b,BLUE)])
for pad in ["here","there"]:
    items.append(line([b_plan(bpoint(p)) for p in six["pads"][pad]["corners"]],LINE,1.1,"5 4",True))
for pair in six["projectedPointGroups"]:
    x,z=pair["APlanXZ"]
    items.append(mark(b_plan(bpoint([x,0,z])),AMBER))
a,b=b_plan(go["monitorB"]),b_plan(go["boreB"])
items.extend([line([a,b],GREEN,3,"5 5"),mark(a,GREEN),mark(b,GREEN,True),
              label(402,189,"Monitor Pointer to TABLE bore",20,GREEN),
              label(402,224,f"{length:.6f} EX-TENTS",20),
              label(402,259,"B vector (+3, −.99, −.62385)",18,BLUE),
              label(402,305,"Six strict depth cuts",20,AMBER),
              label(402,337,"Three Civic addresses · two plan points",17),
              label(402,369,"Endpoint vertices 24/120 are separate",17),
              rule(443),label(30,479,"Marked sampled residual −.000283834587",20),
              label(30,514,"Analytic recut −.000264259310132 in its own frame",19,BLUE),
              label(30,548,"Detached Cloth +.11 centered · −.09 after shift .20",19),
              label(30,582,"Both leaf locks inverse separately. Actual finite passage remains open.",18,AMBER)])
svg("sections.svg","Signed sections from B","Eight pivots · independent Pointer and bore · measured adverse controls",items,659)
