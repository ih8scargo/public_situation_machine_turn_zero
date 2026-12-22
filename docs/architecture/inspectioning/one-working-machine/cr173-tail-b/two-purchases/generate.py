"""Generate Tail B's source-addressed handoff, removal control and one Round ONE plate."""
import argparse
from hashlib import sha256
from html import escape
import json
from math import dist, hypot
from pathlib import Path
import subprocess

HERE = Path(__file__).resolve().parent
BASE = "ae7ab8c438c81538ccdc25b4233fa2bfff7a9ed9"
GOBBS = "295f5488d3c18e974018213bb99977b70ade8487"
EXEC = "0a829369257fc31626ce896aad16e120f4bae614"
ATLAS = "docs/architecture/inspectioning/one-working-machine"
TAIL = ATLAS + "/cr173-tail-b"
paths = {}


def git(*args):
    return subprocess.check_output(["git", *args], cwd=HERE)


def source(commit, path):
    raw = git("show", f"{commit}:{path}")
    paths[path] = {"commit": commit, "sha256": sha256(raw).hexdigest()}
    return json.loads(raw)


def to_b(a):
    return [a[0] + 3, a[2] + 5.02, .4 - a[1]]


def to_a(b):
    return [b[0] - 3, .4 - b[2], b[1] - 5.02]


def signed(from_, toward):
    return [b - a for a, b in zip(from_, toward)]


def dated(ref):
    return {"commit": ref, "committedUTC": git("show", "-s", "--date=iso-strict",
                                              "--format=%cI",ref).decode().strip()}


parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--replay", type=Path)
args = parser.parse_args()
packet_path = HERE / "evidence.json"
prior = json.loads(packet_path.read_text()) if packet_path.exists() else {}
replayed = json.loads(args.replay.read_text()) if args.replay else prior.get("independentReplay")
if replayed:
    assert replayed["build"] == EXEC

ordinary = source(BASE, TAIL + "/resounding/evidence.json")
loaded = source(BASE, TAIL + "/loaded-rest/evidence.json")
gobbs = source(GOBBS, "docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr173-human-resounding-evidence.json")
baseline = next(row for row in ordinary["baselineOrdinary"]["observations"] if row["name"] == "center")
history = loaded["ownerLocalTime"]
assert baseline["entering"]["preparedGalleryCenter"] is None
a_prepared = baseline["seated"]["preparedGalleryCenter"]
assert a_prepared is not None and baseline["seated"]["phase"] == "seated"
assert baseline["seated"]["electedDoor"] is None and not baseline["seated"]["lock"]
assert baseline["directDoorVisible"] is False
assert dist(a_prepared,to_a(to_b(a_prepared))) < 1e-12
assert history["termDistinct"] and history["oneFilePath"] and not history["roadDistinct"]
assert history["priorStoredExactly"] and not history["previousReaderStillResolves"]

pointer = ordinary["proposedPointToTable"]
eye = [3, 1.63, -3]
printed_pointer = ordinary["proposedPointToTable"]["monitorA"]
bore = ordinary["proposedPointToTable"]["boreA"]
ray_t = (bore[1] - eye[1]) / (printed_pointer[1] - eye[1])
ray_cut = [start + ray_t * (end - start) for start, end in zip(eye, printed_pointer)]
rim_margin = 1.50 - hypot(ray_cut[0] - bore[0], ray_cut[2] - bore[2])
assert ray_t > 1 and rim_margin < 0

known_scope = {
    "owner": "one disposable introductory profile, paired A/B chart in its own source",
    "door": baseline["seated"]["galleryDoor"],
    "preparedA": a_prepared,
    "preparedB": to_b(a_prepared),
    "electedDoorAtPrepared": None,
    "lockAtPrepared": False,
    "centeringSource": "observed presentation frame after separate CENTER",
    "centered": baseline["centered"]["center"],
    "returnedCameraCenter": baseline["returned"]["center"],
    "enteredCameraCenter": baseline["entering"]["center"],
    "returnedDoor": baseline["returned"]["electedDoor"],
    "returnedLock": baseline["returned"]["lock"],
    "returnedProspect": baseline["returned"]["prospect"],
    "enteredRevision": baseline["entering"]["regardRevision"],
    "preparedRevision": baseline["seated"]["regardRevision"],
    "returnedRevision": baseline["returned"]["regardRevision"],
    "materialTurn": baseline["returned"]["turn"],
}
assert known_scope["returnedCameraCenter"] == known_scope["enteredCameraCenter"]
assert known_scope["returnedDoor"] == "ROOMING/01"
assert known_scope["returnedRevision"][2] == 3
assert known_scope["preparedA"] != known_scope["centered"]

def revision_point(row):
    return row["center"]

lanes = replayed["results"] if replayed else []
retained = next((row for row in lanes if row["station"]=="Tail B retained"), None)
new_center = revision_point(retained or lanes[0]) if lanes else [6.560204, 1.025, -.087106]
transfer = signed(a_prepared,new_center)
old_office = {
    "firstSource": dated("03d74606fe0b739c5aa515ad5b470d42b7319b61"),
    "standingFrom": dated(BASE),
    "handoff": dated("a89e133b236774a2bf9b0fde06c58fd0a324f329"),
    "nativeSuccessor": dated(EXEC),
    "nativeSealedReturn": dated(GOBBS),
    "priorInsufficient": "TURN 0, phase rest: no prepared native Gallery packet in this ordinary capture",
    "earliestSufficient": "TURN 0, seated first TOUCH: the packet supplies preparation; actual election is still absent",
    "ordinaryFirstOpportunity": "entering build: WITHIN after SWIRL; successor exposes separate Direct Door TOUCH",
    "noticeInterval": "recorded in the frozen baseline; an earlier actual Human notice or action remains unknown",
}
changes = {
    "practice": "Separate selected, prepared and held reference at the first phase where each exists. Preserve both the source address and the independent acceptance/Return witness.",
    "tradeoff": "A narrow Door handoff can hide alternate paths found during SWIRL or other signed leaf comparisons. Keep neighboring sources linked and optional.",
    "forStanding": "Head A can re-enter the same source, see prepared before election and compare full BACK with a camera-only Return. Gobbs can check ordinary scope and proposal history. XXV can compare signed A/B and finite support.",
    "removal": {"omit": ["preparedA","owner","preparedRevision","returnedDoor","returnedLock"],
                "retained": {"door":"ROOMING/01","returnedCamera":known_scope["returnedCameraCenter"]},
                "answerable": {"whichDoor":True,"whichOwnerAndReference":False,"wasNativeLockRetained":False},
                "counterexample": "The signed survey center still exists at its original address without this handoff. A registered recipient can recover it by re-reading the raw source. The handoff reduces reassembly and distinguishes its meaning; it does not create the center."},
    "sameGeometryDifferentStanding": history,
    "comparisonCost": "Descriptive source-removal check, not a timed usability trial.",
}
evidence = {
    "sources": paths, "office": old_office, "commonExample":known_scope, "furnishingChange":changes,
    "doorReferences": {"preparedPacketA":a_prepared,"preparedPacketB":to_b(a_prepared),
        "surveyedCenterA":new_center,"surveyedCenterB":to_b(new_center),
        "signedDifferenceA":transfer,"signedDifferenceB":signed(to_b(a_prepared),to_b(new_center)),
        "separation":dist(a_prepared,new_center),
        "meaning":"numeric difference between separately authored registered points, not an executed correction"},
    "priorPointerAndBore": pointer, "inheritedTwelve": loaded["stages"],
    "independentPrintedEyeExtension": {"t":ray_t, "inverseT":1-ray_t, "A":ray_cut,
        "B":to_b(ray_cut),"rimMargin":rim_margin,"finiteHit":False},
    "inheritedProofs": {"crossings":ordinary["signedCrossings"],"u13":ordinary["precedingStitch"],
        "cloth":ordinary["preparedCloth"],"clothRefusal":ordinary["clothComparator"],
        "finite":ordinary["nativeTIPAndStock"],"registeredAtoB":ordinary["referencePins"],
        "signedReferenceMeasures":ordinary["differentiatedReferenceMeasures"]},
    "independentReplay":replayed,
    "gobbsAttributedKeys":list(gobbs),
    "relatedExecutiveHolds":{"mountedSailCloth":None,"loadedDetent":None,"physicalCATCH":None,
                              "newMaterialTURN":None},
    "staticLayout":prior.get("staticLayout",[])
}
packet_path.write_text(json.dumps(evidence,indent=2)+"\n")

INK="#193241"
BLUE="#235990"
GREEN="#0b6656"
AMBER="#8f4a12"
GRID="#aebfc6"
PAPER="#f6fafb"


def label(x,y,text,size=21,color=INK):
    return f'<text x="{x}" y="{y}" fill="{color}" font-size="{size}">{escape(str(text))}</text>'


def line(x,y,z,w,color=GRID,width=1):
    return f'<path d="M {x} {y} L {z} {w}" stroke="{color}" stroke-width="{width}" fill="none"/>'


def dot(x,y,color):
    return f'<circle cx="{x}" cy="{y}" r="5" fill="{color}"/>'


def rule(y):
    return line(30,y,730,y)


items = [
    label(31,146,"TURN 0 · same Party and source",22),
    label(31,186,"AT REST",21),
    label(284,186,"First TOUCH",21),
    label(537,186,"Direct Door TOUCH",21),
    line(42,205,708,205),dot(43,205,BLUE),dot(296,205,BLUE),dot(549,205,GREEN),
    label(31,243,"No prepared packet",18),
    label(284,243,"Prepared Pocketing 1",18),
    label(537,243,"Surveyed Door center",18),
    label(284,274,"LOCK remains empty",18,AMBER),
    label(537,274,"Separate local PRETEND",18,GREEN),
    rule(304),
    label(31,344,"Tail B · same Door, same retained TURN 2",23,GREEN),
    label(31,386,"Preview +.10 → first PULL +.05 → second PULL 0.00",22,BLUE),
    label(31,424,"Understage Return keeps both adjustments and the original Mark.",19),
    label(31,462,"BACK restores entered view and selection, advancing Regard.",19),
    label(31,502,"Re-entering recovers the same center. The prior proposal list is empty.",18,AMBER),
    rule(532),
    label(31,573,"FOR Head A · carry owner, Door, prior FROM, revision and kept LOCK.",18,GREEN),
    label(31,611,"Without those fields, a restored camera leaves the election unresolved.",18),
    label(31,649,"U13 and actual Sail Cloth receiving remain separate from this replay.",18,AMBER),
]
height=727
svg = [
    f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 760 {height}" role="img" aria-labelledby="title desc">',
    '<title id="title">Two Purchases from the same Door</title>',
    '<desc id="desc">The first furnished Pocketing, ordinary successor correction and reversible owner-local return</desc>',
    f'<rect width="760" height="{height}" fill="{PAPER}"/>',
    '<g font-family="system-ui,sans-serif">',
    label(30,51,"Two Purchases from one Door",35),
    label(31,85,"The early source and a locality for the next Standing",20,BLUE),
    rule(105),*items,rule(height-55),
    label(31,height-23,"EARLINE FROM HERE, FROM HERE · TAIL B · CR-173 ROUND ONE",18,GREEN),
    '</g></svg>'
]
(HERE/"purchases.svg").write_text("\n".join(svg)+"\n")
