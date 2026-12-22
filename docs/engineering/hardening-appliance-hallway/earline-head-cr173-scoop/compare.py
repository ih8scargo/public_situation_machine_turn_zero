"""Assemble owner-local ordinary readback and signed, detached Round ONE controls."""
import json
import math
import re
from pathlib import Path
import subprocess
import sys

HERE = Path(__file__).resolve().parent
NATIVE = "93b55e5f68ff60c9950417eb110e2a65b72e90a0"
FORWARD = "088ed5ffd68dfdf939b82cb061ad76ecea2cbce8"
BODY = "docs/architecture/inspectioning/machine-atlas/third/human/body-witness.json"
ATLAS = "docs/architecture/inspectioning/one-working-machine/round-one"
CUP = "priv/grounding/twentieth/twentieth-c-relationings.json#/tongue/cup"

STAGES = [
    ("Seated Standing", "I take Standing from the Traversaling Seat and PRETEND the Handle held there.",
     "Existing NINTH and Touch", "#at-rest-choice-ninth-perch · #at-rest-native-iii:touch",
     "Opening the view leaves the Handle fit open."),
    ("TOUCH and SWIRL", "I TOUCH from my Seat, then use the desktop SWIRL and separately point to Door 1.",
     "Existing ordinary route", "at-rest-aperture.js · nativeAction · ROOMING/01",
     "Before separate Door election the projected Door stays unselected."),
    ("Pocketing", "I would TOUCH a particular Pocket independently of SWIRL.",
     "Existing staged control, withheld", "at_rest_live_ordinary.html.heex · data-native-iii=pocket",
     "The witness stops at the separate Door Regard. Pocket preparation was left held."),
    ("Loaded Detent", "I regard the appointed Detent OVER ACROSS and can pause while ready.",
     "Human appointment, load unregistered", "at-rest-aperture.js · claspReceipt · #at-rest-detent",
     "The native Detent receipt follows a signed sweep. No sweep or receipt was exercised."),
    ("SCOOP DOWN UNDER", "I imagine reaching through the screen, taking Purchase, sweeping DOWN UNDER and raising the path TOWARD HERE.",
     "Human PRETEND, gesture unavailable", "W Netting finite section · ordinary first-Touch offset",
     "A screen ray and the curved Tip course have independent finite sections."),
    ("Pause and Understage", "I pause and open Understage, regard the Crossing and return.",
     "Native view and Return", "data-understage=cross · data-understage=return",
     "The observed view Return carries no separate Freeze Time command or loaded act."),
    ("Pointer → Wrist", "I appoint my next Wrist where the Pointer was.",
     "Detached archive translation", "body-witness.json · Rwrist → Rfingers",
     "Rfinger is an archived fingertip marker. Index identity and supported continuation remain open."),
    ("Whole Hand", "I PRETEND Fashioning around the Table and Doll Upstanding Stand.",
     "Filed comparison and Storybooking", "F18 · Center Bar / XT / YT · GIRAFFE 7696–7704",
     "The Table pivot is sourced. The triangular platter and supported Hand pivot have no joined frame."),
    ("Character and FIRST Cup", "I regard one Character standing through a reserved Cage and toward Cup at the end of Slate.",
     "Existing Cage source, Cup appointment", "InscriptionResolution · I13 .48→.52 · tongue/cup",
     "The dated Cup axes and prepared Cage do not furnish a common turning fixture."),
    ("Backing up through TERMS", "I regard the predecessor and the next reserved extent while the COB stays standing.",
     "Discrete ledger and fixed Mark", "ribbon-source-25 · prior 24→27 prepared/filed phases",
     "One Character and one spatial reservation require no new temporal receipt."),
    ("Sail Cloth receives", "I PRETEND the succeeding Cloth receiving through the preceding loop and invariant U13.",
     "Human receiver appointment, finite fit held", "GIRAFFE 7544–7552 · J06 detached depth check",
     "Both EYES, four Toes, Valve/Collar and elected Tail require the same supported occurrence."),
    ("Withholding and Return", "I return the camera and reselect NINTH when a Door remains selected. Qualified RE-STEP is a separate election.",
     "Existing Return, advancement withheld", "Return from Understage · Return to prior view · 27 TO 24 guard",
     "No authored BACK ARROW, new acquisition, CATCH or consequential TURN in this witness."),
]


def exact(rev, path):
    return json.loads(subprocess.check_output(["git","show",f"{rev}:{path}"],cwd=HERE))


def local(folder):
    return json.loads((HERE.parent/folder/"evidence.json").read_text())


def b(point):
    x,y,z=point
    return [x+3,z+5.02,.40-y]


def a(point):
    x,y,z=point
    return [x-3,.40-z,y-5.02]


def route(points):
    reverse=[b(p) for p in points[::-1]]
    restored=[a(p) for p in reverse]
    error=max(math.dist(p,q) for p,q in zip(points[::-1],restored))
    assert error<1e-12
    return {"A":points,"reverseB":reverse,"restoredA":restored,"residual":error}


def detached_hand(landmarks):
    sides={}
    for side in "LR":
        pointer=landmarks[side+"fingers"]
        wrist=landmarks[side+"wrist"]
        delta=[p-q for p,q in zip(pointer,wrist)]
        next_pointer=[p+d for p,d in zip(pointer,delta)]
        sides[side]={"wrist":wrist,"priorPointer":pointer,"appointedWrist":pointer,
                     "translatedPointer":next_pointer,"displacement":delta,
                     "displacementB":[delta[0],delta[2],-delta[1]],
                     "extent":math.hypot(*delta),"route":route([wrist,pointer,next_pointer]),
                     "physicalReach":None,"anatomicalIndexResolved":None}
    return sides


def assemble(browser_path, marks_path):
    ordinary=json.loads(browser_path.read_text())
    assert len(ordinary)==4
    for row in ordinary:
        ending=row["backAtNinth"]
        initial=row["starting"]
        assert row["build"]==NATIVE and row["exactUnderstageReturn"]
        assert row["starting"]["turn"]==0 and row["starting"]["acquired"] is None
        assert all(initial[k]==ending[k] for k in ("turn","file","term","acquired"))
        assert row["nativeCameraRestored"]
        assert initial["reference"][:2]==ending["reference"][:2]
        assert initial["reference"][-1]==ending["reference"][-1]=="ninth-perch"
        row["regardRevisionChange"] = ending["reference"][2]-initial["reference"][2]
        match=re.search(r"A point \(([^)]+)\), B point \(([^)]+)\)",row["first"])
        if match:
            points=[[float(v) for v in item.split(", ")] for item in match.groups()]
            assert math.dist(b(points[0]),points[1])<2e-6
            row["monitorTouch"]={"A":points[0],"B":points[1],"precision":"DOM rounded to six places"}
        else:
            row["monitorTouch"]=None
    body=exact(NATIVE,BODY)
    forward=exact(FORWARD,f"{ATLAS}/cr173-layering-zero.json")
    cup=exact(NATIVE,CUP.split("#")[0])["tongue"]["cup"]
    six=local("earline-head-cr173-six")
    handle=local("earline-head-cr173-handle")
    before=local("earline-head-cr173-replatings")
    native=handle["nativeSeam"]
    marks=[]
    for row in json.loads(marks_path.read_text()):
        observed=row["neutral"]["seam"]
        assert row["build"]==NATIVE and row["exactReturn"]
        assert row["entering"]["turn"]==0 and row["entering"]["acquired"] is None
        assert observed["marks"]==native["marks"]
        assert all(phase["exactNeutral"] for phase in row["reports"].values())
        marks.append({"input":row["input"],"viewport":row["before"]["viewport"],
                      "openedDetail":row["opened"]["detail"],"documentWidth":row["opened"]["documentWidth"],
                      "exactReturn":row["exactReturn"],"standing":observed["marks"]["cob"],
                      "bar":observed["marks"]["bar"],"acquired":observed["marks"]["acquired"]})
    assert len(marks)==4
    net=native["netting"]
    eye=before["section"]["EyeToW"]
    eye_pair=eye["reverseFromCut"]["A"]
    tip=native["marks"]["cob"]
    assert tip["tip"][1]>0 and net["capture"] is None
    assert all(not section["finite_forward"] for section in net["sections"])
    hand=detached_hand(body["landmarks"])
    initial_material={k:ordinary[0]["starting"][k] for k in ("file","term","turn","acquired")}
    ledger=[
        {"relation":"preceding filed source","currentFixture":initial_material,"mounted":False},
        {"relation":"retained preceding loop through invariant Stitch","currentFixture":initial_material,
         "stitch":native["registry"]["normalized_center"],"materialSection":None},
        {"relation":"succeeding appointment through Cloth receiver","currentFixture":initial_material,
         "electedTail":None,"successorReceipt":None,"mounted":False},
    ]
    stages=[]
    for index,(name,voice,kind,address,boundary) in enumerate(STAGES,1):
        stages.append({"number":index,"name":name,"voice":voice,"scope":kind,"address":address,
                       "withheldDisposition":boundary,"fixtureMaterial":initial_material,
                       "loadedTransform":None})
    scene={
        "seat":native["seat"],"eyeToW":route(eye_pair[::-1]),"standingTip":tip,
        "tipRay":route([tip["point"],tip["tip"]]),"netSections":net["sections"],
        "sameContact":None,"actualCapture":None,"eyeWindow":eye["margins"],
        "detachedTip":{"entry":before["section"]["entry"],"wall":before["section"]["earliestCornerWall"]},
    }
    return {"stages":stages,"ordinary":ordinary,"markReadback":marks,"scene":scene,
            "hand":{"source":BODY,"archiveScope":body["scope"],"translations":hand,
                    "grips":body["hands"],"archivedOpposedLandmarks":body["reciprocalLandmarks"]},
            "cup":{"source":CUP,"centers":cup["centers"],"frame":route([cup["centers"]["rear"],
                    cup["centers"]["issuing"],cup["centers"]["tableSurface"]]),
                    "sameSlateContact":None,"globularTransitionReceipt":None},
            "table":handle["handle"],"caging":handle["caging"],"barMeasure":native["marks"]["bar"],
            "threeHoldSources":forward["motion"]["locks"],"cloth":forward["enclosure"]["cloth"],
            "J06":six["leaves"]["J06"],"registry":native["registry"],"materialLedger":ledger,
            "phase":six["phase"],"fourToes":six["leaves"]["toes"],
            "crossingCount":len(six["crossings"]),"planGroups":six["planGroups"]}


if __name__=="__main__":
    result=assemble(Path(sys.argv[1]),Path(sys.argv[2]))
    (HERE/"evidence.json").write_text(json.dumps(result,indent=2,ensure_ascii=False)+"\n")
