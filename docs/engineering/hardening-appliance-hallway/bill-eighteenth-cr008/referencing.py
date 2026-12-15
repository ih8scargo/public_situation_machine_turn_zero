"""CR-008 isolated operand and staging proof.

Run from the receiving checkout: python3 <path>/referencing.py > evidence.json
All Git inputs are pinned below. The fixture never runs an application or writer.
"""
import copy
import json
import math
import subprocess

CANDIDATE = "b647190f903d855456669932986c885f9d8c063d"
GOBBS = "7c6bfd600bc55bdc71ed0876b1c325594d32da9a"
EARLINE = "fa933c5b69e82556ea3f913a6043acaa290aab26"
TOY_BOX = "d6e37b6b165f369da9bcdaa40cbe79e14483495f"
LOOM = "docs/engineering/hardening-appliance-hallway/gobbs-cr006-semantical-loom/verification.json"
NATIVE = "priv/grounding/twentieth/twentieth-c-relationings.json"
CHART = "priv/grounding/twentieth/lawful-relationings.json"
TOY_LEDGER = "docs/architecture/inspectioning/one-working-machine/toy-box.json"
INVENTORY = "docs/architecture/inspectioning/earline-toy-box-sweep/inventory.json"
CONTINUING = "priv/grounding/twentieth/continuing-relationings.json"

def source(revision, path):
    return json.loads(subprocess.check_output(["git", "show", f"{revision}:{path}"]))

def add(a, b):
    return [x + y for x, y in zip(a, b, strict=True)]

def sub(a, b):
    return [x - y for x, y in zip(a, b, strict=True)]

def scale(a, x):
    return [v * x for v in a]

def dot(a, b):
    return sum(x * y for x, y in zip(a, b, strict=True))

def cross(a, b):
    return [a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0]]

def unit(v):
    return scale(v, 1 / math.sqrt(dot(v, v)))

def distance(a, b):
    return math.sqrt(dot(sub(a, b), sub(a, b)))

def rotate(p, axis, angle):
    return add(add(scale(p, math.cos(angle)), scale(cross(axis, p), math.sin(angle))),
               scale(axis, dot(axis, p) * (1 - math.cos(angle))))

chart = source(CANDIDATE, CHART)["chart"]

def b_point(p):
    delta = sub(p, chart["native"])
    return add(chart["table"], [dot(c, delta) for c in zip(*chart["basis"], strict=True)])

def a_point(p):
    delta = sub(p, chart["table"])
    return add(chart["native"], [dot(axis, delta) for axis in chart["basis"]])

def b_vector(v):
    return sub(b_point(v), b_point([0, 0, 0]))

def plane_coordinates(point, corners):
    a, b, _, d = corners
    u, v = sub(b, a), sub(d, a)
    delta = sub(point, a)
    return [dot(delta, u) / dot(u, u), dot(delta, v) / dot(v, v),
            dot(delta, unit(cross(u, v)))]

def intersection(line, corners):
    start, end = line
    start_local, end_local = [plane_coordinates(p, corners) for p in line]
    normal_change = end_local[2] - start_local[2]
    if abs(normal_change) < 1e-12:
        return {"kind": "parallel or contained"}
    t = -start_local[2] / normal_change
    point = add(start, scale(sub(end, start), t))
    u, v, depth = plane_coordinates(point, corners)
    return {"t": t, "point": point, "receiver_uv_depth": [u, v, depth],
            "in_closed_segment": -1e-12 <= t <= 1 + 1e-12,
            "in_finite_receiver": -1e-12 <= u <= 1 + 1e-12 and -1e-12 <= v <= 1 + 1e-12}

native = source(CANDIDATE, NATIVE)
loom = source(GOBBS, LOOM)["signedDesktop02Operands"]
reading_a, reading_b = loom["readingA"], loom["readingB"]
file = loom["file"]
assert loom["build"] == CANDIDATE and loom["turn"] == reading_a["predecessor"] == 0
assert reading_a["pocket"].endswith("/02") and reading_a["authored_revision"] == file["authoredRevision"]
assert len(file["entries"]) == 23 and len({entry["identity"] for entry in file["entries"]}) == 23
assert all(reading_a["pointer"][key] is None and reading_b["pointer"][key] is None
           for key in ("reserved_extent", "chart_source", "interim_tail", "exact_file_wall_crossing",
                       "fitted_segment_pinning"))
line_a = [reading_a["road_tail"][slot] for slot in ("from", "point")]
line_b = [reading_b["road_tail"][slot] for slot in ("from", "point")]
corners_a, corners_b = reading_a["receiver"]["corners"], reading_b["receiver"]["corners"]
error = max(distance(b_point(a), b) for a, b in zip(line_a + corners_a, line_b + corners_b, strict=True))
inverse = max(distance(a_point(b), a) for a, b in zip(line_a + corners_a, line_b + corners_b, strict=True))
assert error < 1e-12 and inverse < 1e-12
assert distance(b_vector(reading_a["road_tail"]["direction"]), reading_b["road_tail"]["direction"]) < 1e-12
hit_a, hit_b = intersection(line_a, corners_a), intersection(line_b, corners_b)
assert hit_a["in_closed_segment"] and hit_a["in_finite_receiver"]
assert hit_b["in_closed_segment"] and hit_b["in_finite_receiver"]
assert distance(b_point(hit_a["point"]), hit_b["point"]) < 1e-12

# Deliberately scoped Groundward record. The addressed line cites an observed Road
# comparator. It makes no inherited File-wall or constitutional Pointer claim.
binding = {
    "role": "isolated authored /02 Road terminal comparator",
    "folder": file["folder"], "file": file["file"], "authoredRevision": file["authoredRevision"],
    "addressedLine": {"commit": GOBBS, "path": LOOM,
                      "pointer": "/signedDesktop02Operands/readingA/road_tail",
                      "reciprocal": "/signedDesktop02Operands/readingB/road_tail"},
    "scope": "cr008-engineering-prospective", "pocket": reading_a["pocket"],
    "address": reading_a["address"], "receiver": reading_a["receiver"]["source"],
    "predecessor": reading_a["predecessor"], "acceptedOccurrences": len(file["entries"]),
    "prepared": {"chart": "A", "line": line_a, "direction": reading_a["road_tail"]["direction"]},
    "reciprocal": {"chart": "B", "line": line_b, "direction": reading_b["road_tail"]["direction"]},
    "pointerReservation": None, "wallAndPinning": None, "acquiredReceipt": None,
}
source_snapshot = copy.deepcopy(binding)
axes = {key.upper(): native["direction"][key]["bearing"] for key in ("up", "out")}
axes_b = {key: b_vector(value) for key, value in axes.items()}
fixture_range = [-0.125, 0.0, 0.125]

def stage(candidate, operations):
    if candidate != source_snapshot:
        raise ValueError("stale or foreign source, receiver or election")
    if not operations or len(operations) > 2 or len({op for op, _ in operations}) != len(operations):
        raise ValueError("expected a single adjustment or an ordered pair of distinct adjustments")
    moving = candidate["prepared"]["line"]
    intermediates = []
    for axis, amount in operations:
        if axis not in axes or amount not in fixture_range:
            raise ValueError("unqualified fixture adjustment")
        moving = [add(p, scale(axes[axis], amount)) for p in moving]
        a = intersection(moving, corners_a)
        b = intersection([b_point(p) for p in moving], corners_b)
        assert abs(a["t"] - b["t"]) < 1e-12
        assert distance(b_point(a["point"]), b["point"]) < 1e-12
        assert a["in_closed_segment"] == b["in_closed_segment"]
        intermediates.append({"action": axis, "by": amount, "lineA": moving,
                              "A": a, "B": b})
    return {"status": "prospective Engineering comparison", "binding": candidate,
            "order": operations, "steps": intermediates, "receipt": None}

out_up = stage(binding, [("OUT", 0.125), ("UP", 0.125)])
up_out = stage(binding, [("UP", 0.125), ("OUT", 0.125)])
equal = max(distance(a, b) for a, b in zip(out_up["steps"][-1]["lineA"],
                                           up_out["steps"][-1]["lineA"], strict=True))
assert equal < 1e-12
assert out_up["steps"][0]["A"]["in_closed_segment"] != up_out["steps"][0]["A"]["in_closed_segment"]
refused = {}
for key, patch in [("scope", "foreign"), ("pocket", "other"), ("authoredRevision", "stale"),
                   ("receiver", "other"), ("predecessor", 1)]:
    try:
        stage({**binding, key: patch}, [("UP", 0.125)])
    except ValueError as reason:
        refused[key] = str(reason)
for key, operations in [("outside", [("UP", 0.126)]), ("unknown", [("ACROSS", 0)]),
                        ("duplicate", [("UP", 0), ("UP", 0)])]:
    try:
        stage(binding, operations)
    except ValueError as reason:
        refused[key] = str(reason)
assert len(refused) == 8
# A-to-B open/return touches only the comparison lane. The source is exact.
assert binding == source_snapshot and binding["acquiredReceipt"] is None
restored = [a_point(b_point(p)) for p in out_up["steps"][-1]["lineA"]]
assert max(distance(a, b) for a, b in zip(restored, out_up["steps"][-1]["lineA"], strict=True)) < 1e-12

seam = native["seam"]["halfSections"]
step = source(CANDIDATE, CONTINUING)["pivot"]["upper"]["step"]
# Actual native SEAM carrier supplied independently of the finite Bar display.
# The witness receives native centers from the compiled candidate, if provided.
import sys
native_operands = json.load(open(sys.argv[1], encoding="utf-8")) if len(sys.argv) > 1 else None
oag = {"station": [-len(seam), len(seam)], "degrees": [-step, step],
       "sectionTerminals": [{"extent": x["extent"], "a": x["path"][-1],
                             "b": b_point(x["path"][-1])} for x in seam],
       "namedQuadrangleX": [1, 2, 3, 4, 5], "nativeComparison": native_operands}
if native_operands:
    l, r = native_operands["seam"]
    mid = scale(add(l, r), 0.5)
    axis = unit(sub(r, l))
    oag["sectionAxis"] = axis
    sample = line_a[-1]
    angle = math.radians(step)
    grip = r
    sweep = add(grip, rotate(sub(sample, mid), axis, angle))
    sweep_up = add(sweep, scale(axes["UP"], 0.125))
    up_sweep = add(grip, rotate(sub(add(sample, scale(axes["UP"], 0.125)), mid), axis, angle))
    oag["foldVsUpOrderDistance"] = distance(sweep_up, up_sweep)
    assert distance(sample, add(mid, rotate(sub(sweep, grip), axis, -angle))) < 1e-12

ledger = source(TOY_BOX, TOY_LEDGER)
comparison = source(EARLINE, INVENTORY)
assert len(ledger) == len(comparison["rows"]) == 86
print(json.dumps({
    "candidate": CANDIDATE, "sourceSeals": {"gobbs": GOBBS, "earline": EARLINE, "toyBox": TOY_BOX},
    "inventory": {"inherited": ledger, "earline": comparison, "count": len(ledger)},
    "binding": binding, "forwardResidual": error, "inverseResidual": inverse,
    "originalIncidence": {"A": hit_a, "B": hit_b}, "oag": oag, "axesA": axes, "axesB": axes_b,
    "engineeringFixtureOnlyRange": fixture_range, "outThenUp": out_up, "upThenOut": up_out,
    "finalOrderResidual": equal, "refused": refused, "exactSourceReturn": binding == source_snapshot,
    "materialAcquisition": None
}, indent=2))
