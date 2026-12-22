"""Contrast ordinary Returns with a detached, two-step correction on one preserved source."""
import hashlib
import json
import math
from pathlib import Path
import subprocess
import sys

HERE = Path(__file__).resolve().parent
NATIVE = "93b55e5f68ff60c9950417eb110e2a65b72e90a0"
RECEIPT = "c7c2ef80c56ed80be81990243f006cca890e868d"
SWEEP = "fa933c5b69e82556ea3f913a6043acaa290aab26"
CI = "docs/architecture/constitutional-invariants/register.json"
IDS = ("CI-098","CI-099","CI-133","CI-139","CI-140","CI-141","CI-142","CI-143","CI-145")


def git_object(ref,path):
    return subprocess.check_output(["git","show",f"{ref}:{path}"],cwd=HERE)


def b(p):
    x,y,z=p
    return [x+3,z+5.02,.4-y]


def a(p):
    x,y,z=p
    return [x-3,.4-z,y-5.02]


def delta(q,p):
    return [x-y for x,y in zip(q,p)]


def diff(before,after,fields):
    return {k:{"before":before.get(k),"after":after.get(k),"same":before.get(k)==after.get(k)}
            for k in fields}


def check_ordinary(raw):
    rows=json.loads(raw.read_text())
    assert len(rows)==5
    fields=("selected","selectedSource","view","door","phase","preparedGallery","prepared","lock",
            "detent","restepPrepared","restepAvailable","reference","file","term","turn","acquired")
    evidence=[]
    for row in rows:
        assert row["build"]==NATIVE and row["exactUnderstageReturn"]
        before,after=row["starting"],row["backAtNinth"]
        assert before["turn"]==after["turn"]==0
        assert all(before[k]==after[k] for k in ("file","term","turn","acquired"))
        if row["accepted"]:
            assert row["afterTouch"]["phase"]=="seated"
            assert not row["preSwirlDoor"] and not row["preSwirlDoors"]
            assert row["afterDirect"]["door"] is None
        phase=row["swirlAndSeparateDoor"]
        if phase:
            assert phase["doorWasUnselected"]
            assert phase["prepared"]["prepared"]["address"]==[0,0]
            assert phase["locked"]["lock"] and phase["locked"]["detent"] is None
            assert not phase["locked"]["restepAvailable"]
            assert phase["unlocked"]["prepared"]==phase["prepared"]["prepared"]
            assert phase["withdrawn"]["prepared"] is None
            row["separateDiffs"]={
                "BackFromRegard":diff(phase["addressed"],phase["backed"],fields),
                "PrepareToLock":diff(phase["prepared"],phase["locked"],fields),
                "LockToReleaseOnly":diff(phase["locked"],phase["unlocked"],fields),
                "ReleasedToWithdrawn":diff(phase["unlocked"],phase["withdrawn"],fields),
            }
        if "returned" in row:
            row["nativeReturnDiff"]=diff(row["firstEntry"],row["returned"],fields)
        row["reselectedNinthDiff"]=diff(before,after,fields)
        evidence.append(row)
    return evidence


def correction():
    p=[3,2.39615,-1.01]
    bore=[6,3.02,-2]
    direction=delta(bore,p)
    distance=math.dist(p,bore)
    axis=[v/distance for v in direction]
    original={"source":"Human appointment · Monitor Pointer prior standing",
              "pointA":p,"pointB":b(p),"owner":"detached single source comparison",
              "file":None,"term":None,"turn":0,"tail":None,"acquired":None}
    offsets=(.20,.10,.04)
    steps=[]
    prev=None
    for n,extent in enumerate(offsets):
        point=[x+extent*t for x,t in zip(p,axis)]
        q=b(point)
        assert math.dist(a(q),point)<1e-12
        steps.append({"operation":"displaced preview" if n==0 else f"correction {n}",
                      "pointA":point,"pointB":q,"fromOriginalA":delta(point,p),
                      "fromOriginalB":delta(q,b(p)),"distance":extent,
                      "deltaFromPrevious":delta(point,prev) if prev is not None else None,
                      "sameSource":original["source"],"originalAvailable":True,"consequence":None})
        prev=point
    return {"original":original,"TableBoreA":bore,"TableBoreB":b(bore),
            "originalToBoreA":direction,"originalToBoreB":delta(b(bore),b(p)),"distanceToBore":distance,
            "experimentalSteps":steps,"resetProposalTo":p,
            "actualLoadedTransform":None,"materialTurn":0,
            "detachedClothControl":{"centered":.11,"shift":.20,"separateAdverse":-.09}}


def main(raw,guard_path,direct_path):
    registry_bytes=git_object("HEAD",CI)
    registry=json.loads(registry_bytes)
    assert registry["currentRevision"]=="constitutional-invariants/2026-12-12.1"
    assert len(registry["records"])==145
    proposals=json.loads(git_object(SWEEP,
        "docs/architecture/inspectioning/earline-toy-box-sweep/proposed-overlay.json"))["proposals"]
    assert len(proposals)==7
    guard=guard_path.read_text().strip()
    assert guard=="INITIAL CROSS · Recover the exact authored File and elected same-Pocketing prospect."
    ordinary=check_ordinary(raw)
    direct,=json.loads(direct_path.read_text())
    assert direct["build"]==NATIVE and direct["accepted"] and direct["exactUnderstageReturn"]
    assert direct["directCandidate"] and not direct["preSwirlDoor"]
    assert direct["afterDirect"]["phase"]=="seated" and direct["afterDirect"]["door"] is None
    assert direct["afterFirstDoorContact"]["selected"]=="ninth-perch"
    assert direct["afterDirect"]["prepared"] is None and not direct["afterDirect"]["lock"]
    assert direct["swirlAndSeparateDoor"] is None and direct["backAtNinth"]["turn"]==0
    prior=json.loads((HERE.parent/"earline-head-cr173-scoop/evidence.json").read_text())
    six=json.loads((HERE.parent/"earline-head-cr173-six/evidence.json").read_text())
    marked=next(item for item in six["crossings"] if item["C"]==0 and item["L"]==114)
    result={
        "witnessBuild":NATIVE,"nativeSeal":RECEIPT,"ordinary":ordinary,"directDoorContact":direct,"missingFileGuard":guard,
        "correctingSameParticular":correction(),"boundedSuccessor":None,
        "registry":{"revision":registry["currentRevision"],"count":len(registry["records"]),
                    "fileSha256":hashlib.sha256(registry_bytes).hexdigest(),
                    "offices":{record["id"]:record["canonicalName"] for record in registry["records"] if record["id"] in IDS},
                    "proposals":proposals},
        "inherited":{"standingTip":prior["scene"]["standingTip"],"marks":prior["markReadback"][0],
                     "ordinaryOverflow":prior["markReadback"][2]["openedDetail"][2],
                     "C0L114":marked["deltaVsHelix"],"analytic":marked["detachedCircular"]["deltaVsHelix"],
                     "heads":six["leaves"]["native"]["registry"],"firstWStock":six["leaves"]["comparisons"],
                     "clothGap":prior["J06"]["shortfall_depth"]},
    }
    (HERE/"evidence.json").write_text(json.dumps(result,indent=2,ensure_ascii=False)+"\n")


if __name__=="__main__":
    main(Path(sys.argv[1]),Path(sys.argv[2]),Path(sys.argv[3]))
