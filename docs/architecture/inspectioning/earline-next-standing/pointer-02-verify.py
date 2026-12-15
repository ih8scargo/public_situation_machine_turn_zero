"""Compare signed native Pointer receipt fields with the appointed chart source."""

import hashlib
import json
import math
from pathlib import Path
import subprocess
import sys

CANDIDATE = "bb7b1e1804afee689b683da7a992711ec41d744a"
CHART_SOURCE = "priv/grounding/twentieth/lawful-relationings.json"
STATUS = "The inherited /01 TERM 1 Pointer chart awaits its matching File and receiver."


def source(path):
    return subprocess.check_output(["git", "show", f"{CANDIDATE}:{path}"])


def close(expected, actual):
    residual = math.dist(expected, actual)
    assert residual <= 1e-12, (expected, actual, residual)
    return residual


def subtract(left, right):
    return [a - b for a, b in zip(left, right, strict=True)]


raw = Path(sys.argv[1]).read_bytes()
trace = json.loads(raw)
assert trace["build"] == CANDIDATE and trace["isolated"]
desktop, portrait = trace["evidence"]
assert desktop["viewport"] == [1280, 920] and portrait["viewport"] == [390, 844]
native = desktop["trace"]
control = portrait["trace"]
chart = json.loads(source(CHART_SOURCE))["chart"]
file_source = native["firstReceipt"]["groundward"]["weaving"]["file"]["file"]
file_revision = "sha256:" + hashlib.sha256(source(file_source["source"])).hexdigest()
assert file_revision == file_source["revision"]


def linear(vector):
    return [sum(amount * axis[i] for amount, axis in zip(vector, chart["basis"], strict=True))
            for i in range(3)]


def forward(point):
    return [a + b for a, b in zip(chart["table"], linear(subtract(point, chart["native"])), strict=True)]


def inverse(point):
    offset = subtract(point, chart["table"])
    return [coordinate + sum(x * y for x, y in zip(axis, offset, strict=True))
            for coordinate, axis in zip(chart["native"], chart["basis"], strict=True)]


def receipt(prepared, acquired, turn, pocket, count):
    weaving = acquired["groundward"]["weaving"]
    at_rest = prepared["groundward"]
    groundward = acquired["groundward"]
    assert (prepared["preceding"], acquired["turn"]) == (turn - 1, turn)
    assert (weaving["predecessor"], weaving["turn"], weaving["material"]) == (
        turn - 1, turn, acquired["material"])
    assert len({prepared["pocket"], acquired["pocket"], weaving["pocket"], pocket}) == 1
    assert prepared["address"] == acquired["address"] == weaving["address"] == [0, 0]
    assert prepared["draft_revision"] == acquired["draft_revision"] == weaving["file"]["authoredRevision"]
    assert acquired["marks"]["revision"] == acquired["draft_revision"]
    assert prepared["mark_count"] == acquired["marks"]["count"] == count
    assert weaving["file"]["file"] == file_source
    assert acquired["authored_origin"]["descriptor"]["revision"] == file_revision
    assert prepared["documented_source"]["descriptor"]["revision"] == file_revision
    assert len({x["identity"] for x in acquired["entries"]}) == count
    assert [{"address": m["address"], "identity": m["identity"]} for m in acquired["entries"]] == weaving["file"]["entries"]
    assert [m["address"] for m in acquired["entries"]] == acquired["marks"]["reservedMarkAddresses"] == list(range(1, count + 1))
    assert prepared["reservation"] == acquired["reservation"] == acquired["marks"]["road"]
    assert acquired["marks"]["extentPerMark"] is None and acquired["marks"]["markDerivedExtent"] is None
    assert at_rest["receiving"] == groundward["receiving"]
    assert at_rest["pointer"] == groundward["pointer"]
    assert prepared["plane"] == acquired["plane"]
    a, b = acquired["plane"], groundward["receiving"]
    assert b["purpose"] == "FOR RESERVATIONING" and b["chart"] == "B"
    assert b["predecessor"] == turn - 1 and b["pocket"] == pocket
    assert groundward["originating"]["chart"] == "A"
    point_forward = [close(forward(x), y) for x, y in zip(a["corners"], b["corners"], strict=True)]
    point_inverse = [close(x, inverse(y)) for x, y in zip(a["corners"], b["corners"], strict=True)]
    basis_residual = [close(linear(x), y) for x, y in zip(a["basis"], b["basis"], strict=True)]
    handle = groundward["handle"]
    assert handle["handedness"] == "XT TOWARD YT IS ALWAYS FROM LEFT TO RIGHT."
    assert [handle["from"], handle["toward"]] == a["corners"][:2]
    assert max(close(forward(x), y) for x, y in zip(a["corners"][:2], handle["presented"], strict=True)) <= 1e-12
    difference = subtract(handle["toward"], handle["from"])
    assert close([x / math.hypot(*difference) for x in difference], handle["direction"]) <= 1e-12
    return {"turn": turn, "material": acquired["material"], "acceptedOccurrences": count,
            "pointForwardMaxResidual": max(point_forward), "pointInverseMaxResidual": max(point_inverse),
            "basisMaxResidual": max(basis_residual), "road": acquired["reservation"],
            "pointer": groundward["pointer"]}


prefix = "rooming:pretend/01/pocketing/"
first = receipt(native["firstPrepared"], native["firstReceipt"], 1, prefix + "02", 23)
second = receipt(native["secondPrepared"], native["secondReceipt"], 2, prefix + "02", 50)
one = receipt(control["firstPrepared"], control["firstReceipt"], 1, prefix + "01", 23)
assert first["pointer"] == second["pointer"] == {"status": STATUS}
assert one["pointer"]["status"] == "SOURCE-BOUND PREPARED SEVENTH"
assert len(one["pointer"]["cage"]) == one["acceptedOccurrences"]
assert one["pointer"]["cage"][-1]["trailingToe"] == one["pointer"]["interimTail"]
assert native["exactReopened"] and "signed native context has changed" in native["oldSweepRefusal"]
assert control["exactReopened"]

staged = native["firstStagedStand"]
committed = native["firstCommittedStand"]
assert staged["view"] == "A" and committed["view"] == "B"
assert staged["string"]["material"]["pointer"] == committed["string"]["material"]["pointer"] == first["pointer"]
assert staged["authored"] == committed["authored"] == native["firstReceipt"]["groundward"]["weaving"]["file"]
assert staged["preparedReceiving"] == native["firstReceipt"]["groundward"]["receiving"]
assert staged["string"]["material"]["interim_tail"] == native["firstPrepared"]["tail"]["charts"]["A"]
assert committed["string"]["material"]["terminal"] == native["firstReceipt"]["pointingable"]
assert "interim_tail" not in committed["string"]["material"]
assert staged["string"]["interim_head_reappointment"] is None
assert first["road"]["interval"] == second["road"]["interval"]
assert first["road"]["developed"] == second["road"]["developed"]

transport = native["secondTransport"]
assert transport["terminal"]["material"] == first["material"]
assert transport["head"]["material"] == second["material"]
assert transport["charts"]["A"]["terminal"] == native["firstReceipt"]["pointingable"]["point"]
assert desktop["archway"]["from"]["point"] == transport["charts"]["A"]["terminal"]

assert native["secondReceipt"]["authored_origin"]["predecessor"]["material"] == first["material"]
assert native["secondReceipt"]["authored_origin"]["predecessor"]["revision"] == native["firstReceipt"]["draft_revision"]
assert native["secondReceipt"]["authored_origin"]["predecessor"]["turn"] == 1
assert native["firstPrepared"]["tail"]["charts"]["A"] == native["secondPrepared"]["tail"]["charts"]["A"]

GOBBS_VERIFICATION = ("ff83347e96998a642e857046b68e367af05c9497:docs/engineering/"
                      "hardening-appliance-hallway/gobbs-cr006-prepared-operationing/verification.json")
published = json.loads(subprocess.check_output(["git", "show", GOBBS_VERIFICATION]))
assert published["executable"] == CANDIDATE
published_desktop = published["ordinary"]["1-1280"]
our_received = native["firstReceipt"]["groundward"]
assert published_desktop["groundward"]["receiving"] == our_received["receiving"]
assert published_desktop["groundward"]["pointer"] == our_received["pointer"]
assert published_desktop["groundward"]["weaving"]["file"]["entries"] == our_received["weaving"]["file"]["entries"]
assert published_desktop["archway"]["from"]["point"] == transport["charts"]["A"]["terminal"]

one_pointer = one.pop("pointer")
one["pointer"] = {key: one_pointer[key] for key in ["status", "source", "term", "pointerInterval", "interimTail"]}
one["pointer"]["developedSeventh"] = one_pointer["preparedSeventh"]["developed"]
one["pointer"]["lastCageEntry"] = one_pointer["cage"][-1]


def condensed(prepared, acquired):
    g = acquired["groundward"]
    return {
        "preparation": {key: prepared[key] for key in
                        ["pocket", "address", "preceding", "draft_revision", "head", "reservation"]},
        "preparedRoadTailA": prepared["tail"]["charts"]["A"],
        "preparedReceiverB": g["receiving"],
        "acquiredPlaneA": acquired["plane"],
        "acquired": {key: acquired[key] for key in
                     ["turn", "pocket", "address", "material", "draft_revision", "authored_origin", "pointingable", "reservation"]},
        "acceptedOccurrences": acquired["entries"],
        "markDerivedExtent": acquired["marks"]["markDerivedExtent"],
        "extentPerMark": acquired["marks"]["extentPerMark"],
        "socketReadbackPointer": g["pointer"] if "cage" not in g["pointer"] else one["pointer"],
        "leftToRightHandle": g["handle"]
    }


evidence = {"exactCandidate": CANDIDATE, "scope": "Private authorized isolated fixture",
            "chartSource": CHART_SOURCE, "chart": chart, "fileRevisionVerified": file_revision,
            "nativeTraceSHA256": hashlib.sha256(raw).hexdigest(),
            "publishedGobbsComparison": GOBBS_VERIFICATION,
            "exactReconstructionAfterReload": native["exactReopened"],
            "oldSweepRefusal": native["oldSweepRefusal"],
            "independentResults": {"turn1": first, "turn2": second, "portrait01": one,
                                   "priorTerminalToSuccessorFrom": transport["charts"]["A"]["terminal"]},
            "desktopTurn1": condensed(native["firstPrepared"], native["firstReceipt"]),
            "desktopTurn2": condensed(native["secondPrepared"], native["secondReceipt"]),
            "portrait01": condensed(control["firstPrepared"], control["firstReceipt"]),
            "nativeStringOfficeViews": {"stagedA": staged["string"], "committedB": committed["string"]}}
print(json.dumps(evidence, indent=2))
