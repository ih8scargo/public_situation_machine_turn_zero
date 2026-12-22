"""Compare the signed sources without assigning an installed Handle or Cage mount."""
import json
import math
from pathlib import Path
import subprocess
import sys

HERE = Path(__file__).resolve().parent
NATIVE = "93b55e5f68ff60c9950417eb110e2a65b72e90a0"
GOBBS = "c7c2ef80c56ed80be81990243f006cca890e868d"
BILL = "228c360b59c47438009b0af0634dc545000c347a"
BILL_FILE = ("docs/engineering/hardening-appliance-hallway/"
             "bill-xxii-janusite-atlas/gallery-handle-cr161-xxv.json")
GOBBS_FILE = ("docs/engineering/hardening-appliance-hallway/"
              "gobbs-groundward-standing/cr173-w-seam-cob-a-b.json")
SOURCE_READ = """
alias PublicSituationMachineTurnZero.Architecture.{AtRestTableGauge, CardMotor, Computatorium, FurnishingSurface, InscriptionResolution, ResponsiveApproach, TransverseRegarding}
cards = CardMotor.initial()
proposal = FurnishingSurface.ordinary_proposal(cards)
road = FurnishingSurface.road_registration(proposal)
charts = InscriptionResolution.transport(road["path"], road["developed"], 2, road["projection"])
target = ~w(inscription-letter-11 inscription-letter-13 inscription-letter-16)
select = fn cages -> Enum.filter(cages, &(&1["id"] in target)) end
pose = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))
locks =
  for {direction, station} <- [{"from", 1}, {"toward", -1}], into: %{} do
    elected = %{pose | curvature_lock: direction, bar_scan: station}
    curve = TransverseRegarding.locked_curve(Computatorium.reference(), elected, proposal, "A")
    {direction, Map.drop(curve, [:revision, :pinning])}
  end
data = %{
  "locks" => locks,
  "native" => select.(InscriptionResolution.curved_cages()),
  "transported" => select.(InscriptionResolution.cages(charts, road["fromFrame"]["basis"])),
  "preparedRoad" => Map.take(road, ~w(identity source interval developed fromFrame receivingFrame)),
  "sourceLetterCount" => length(InscriptionResolution.letters()),
  "table" => AtRestTableGauge.table()
}
File.write!(System.fetch_env!("EARLINE_CAGE_DUMP"), Jason.encode_to_iodata!(data))
"""


def git_object(commit, path):
    return json.loads(subprocess.check_output(["git", "show", f"{commit}:{path}"], cwd=HERE))


def b(point):
    x, y, z = point
    return x + 3, z + 5.02, .4 - y


def a(point):
    x, y, z = point
    return x - 3, .4 - z, y - 5.02


def inverse(points):
    exchanged = [b(p) for p in reversed(points)]
    restored = [a(p) for p in exchanged]
    residual = max(math.dist(p, q) for p, q in zip(reversed(points), restored))
    assert residual < 1e-12
    return {"A": points, "reverseB": exchanged, "returnedA": restored, "residual": residual}


def handle_and_table(data):
    bill = git_object(BILL, BILL_FILE)
    handle = bill["handle"]
    q, p = handle["a"]
    assert math.dist(q, p) == 6 and p == handle["issue_a"][0]
    compare = bill["table"]
    origin = compare["a"]["origin"]
    t = (origin[1] - q[1]) / (p[1] - q[1])
    foot = [q[0], origin[1], q[2]]
    margin = compare["radius"] - math.dist(foot, origin)
    assert math.isclose(t, compare["handle_plane_parameter"]) and t < 0
    assert math.isclose(margin, -compare["handle_radial_residual"]) and margin < 0
    finished = data["table"]["finished_table"]
    end = [finished[0] - 1.50, finished[1] - .04, -1]
    w = [3, 2.4, -1]
    box_gap = math.dist(w, end)
    assert box_gap > 1.50
    return {
        "directedSIX": inverse(handle["a"]), "issue": inverse(handle["issue_a"]),
        "separateNativeStart": handle["native_a"][0], "nativeGap": math.dist(handle["native_a"][0], p),
        "preparedTable": {"center": origin, "outline": compare["a"]["outline"],
                          "t": t, "cut": foot, "rimMargin": margin,
                          "footingRemainder": compare["hypothetical_toward_table_from_footing"]["remaining_distance"]},
        "actualTable": data["table"], "W": w, "closestStockBox": end, "stockBoxGap": box_gap,
        "rimRadius": 1.50, "boreRadius": .32, "thickness": .04,
        "fittedHandle": None, "linkedCageFrame": None,
    }


def frame(origin, basis, half):
    tangent, across, normal = basis
    dot = lambda u, v: sum(x * y for x, y in zip(u, v))
    assert all(math.isclose(math.hypot(*axis), 1, abs_tol=1e-12) for axis in basis)
    assert all(abs(dot(u, v)) < 1e-12 for u, v in [(tangent, across), (across, normal), (normal, tangent)])
    rim = [[o + half * (s * ax + t * nx) for o, ax, nx in zip(origin, across, normal)]
           for s, t in [(-1, -1), (1, -1), (1, 1), (-1, 1)]]
    assert all(math.isclose(math.dist(u, v), 2 * half) for u, v in zip(rim, rim[1:] + rim[:1]))
    return {"origin": origin, "basis": basis, "rim": inverse(rim)}


def cage_read(cage, chart):
    record = cage[chart]
    begin, end = record["from"], record["toward"]
    centerline = record["centerline"]
    half = cage["allocation"][0][1]
    frames = [frame(begin["origin"], begin["basis"], half),
              frame(centerline[len(centerline) // 2], record["glyph"]["basis"], half),
              frame(end["origin"], end["basis"], half)]
    assert all(math.dist(p, q) < 1e-12 for p, q in zip(record["faces"][0], frames[0]["rim"]["A"]))
    assert all(math.dist(p, q) < 1e-12 for p, q in zip(
        record["faces"][1], [frames[-1]["rim"]["A"][i] for i in (0, 3, 2, 1)]))
    return {"frames": frames, "centerline": centerline, "leading": record["leadingToe"],
            "trailing": record["trailingToe"], "faceCount": len(record["faces"]), "half": half}



def section_controls(cage):
    """Detached signed trials on the prepared I13 middle section."""
    middle = cage["preparedNative"]["frames"][1]
    origin = middle["origin"]
    tangent, across, normal = middle["basis"]
    half = cage["preparedNative"]["half"]

    def point(d, u, v):
        return [o + d*t + u*a + v*n for o, t, a, n in zip(origin, tangent, across, normal)]

    def cut(start, end, aperture):
        if aperture <= 0:
            return {"result": "degenerate", "t": None, "margin": None}
        first, last = start[0], end[0]
        if first == last:
            return {"result": "tangent", "t": None, "margin": None}
        t = -first / (last - first)
        u, v = [x + t * (y - x) for x, y in zip(start[1:], end[1:])]
        margin = aperture - max(abs(u), abs(v))
        result = "interior" if 0 < t < 1 and margin > 0 else "refused"
        return {"result": result, "t": t, "margin": margin, "point": point(0, u, v)}

    trials = {}
    for label, start, end, aperture in [
        ("center", (-.2, 0, 0), (.2, 0, 0), half),
        ("overEdge", (-.2, half + .02, 0), (.2, half + .02, 0), half),
        ("tangent", (0, -.2, 0), (0, .2, 0), half),
        ("short", (-.2, 0, 0), (-.1, 0, 0), half),
        ("degenerate", (-.2, 0, 0), (.2, 0, 0), 0),
    ]:
        trials[label] = {"forward": cut(start, end, aperture), "reverse": cut(end, start, aperture),
                         "segment": inverse([point(*start), point(*end)])}
    assert trials["center"]["forward"]["result"] == "interior"
    assert all(row["forward"]["result"] != "interior" for name, row in trials.items() if name != "center")
    rim = middle["rim"]["A"]
    stale_rim = [point(0, -v, u) for u, v in [(-half, -half), (half, -half), (half, half), (-half, half)]]
    return {"cuts": trials, "sameOriginRotatedRim": stale_rim,
            "orderedCornerDisplacement": max(math.dist(x, y) for x, y in zip(rim, stale_rim))}


def registration(data):
    comparison = {}
    for source, transported in zip(data["native"], data["transported"], strict=True):
        assert source["source"] == transported["source"] and source["id"] == transported["id"]
        assert source["interval"] == transported["interval"]
        transported_native = cage_read(transported, "native")
        transported_projection = cage_read(transported, "projection")
        pairs = zip(transported_native["frames"], transported_projection["frames"])
        maximum_origin_gap = max(math.dist(f["origin"], g["origin"]) for f, g in pairs)
        comparison[source["id"]] = {
            "source": source["source"], "interval": source["interval"],
            "civic": cage_read(source, "native"),
            "preparedNative": transported_native, "preparedProjection": transported_projection,
            "neutralProjectedOriginGap": maximum_origin_gap,
        }
    assert data["sourceLetterCount"] == 25
    return {"cages": comparison, "sourceLetterCount": data["sourceLetterCount"],
            "preparedRoad": data["preparedRoad"], "authoredAddressRelation": ["Trailing 26", "Leading 27"],
            "equalProjectionControl": inverse([[3, 1.63, -1.2], [3, 1.63, -1.0]]),
            "detachedSection": section_controls(comparison["inscription-letter-13"]),
            "actualGripRegistration": None}


def main(native_file, browser_file):
    data = json.loads(native_file.read_text())
    measured = json.loads(browser_file.read_text())
    assert len(measured) == 4
    baseline = measured[0]["neutral"]["seam"]
    # The browser executes existing controls. The source read supplies the
    # producer's developed-length account independently of the DOM.
    for item in measured:
        assert item["build"] == NATIVE and item["exactReturn"]
        assert item["entering"]["turn"] == item["reopened"]["turn"] == 0
        assert item["neutral"]["seam"] == baseline
    locks = data["locks"]
    for lock, direction in (("from", "approaching"), ("toward", "returning")):
        assert locks[lock][direction] == baseline["bar_course"]["push" if lock == "from" else "pull"]["path"]
        road = locks[lock]["road"]
        assert math.isclose(road["unscrolled"] + road["re_rolled"], road["source_length"])
    witness = git_object(GOBBS, GOBBS_FILE)
    earlier_plan = json.loads((HERE.parent / "earline-head-cr173-replatings/evidence.json").read_text())["plan"]
    assert all(not section["finite_forward"] for section in baseline["netting"]["sections"])
    assert baseline["registry"]["mounted_stitch"] is None
    ordinary_summary = [
        {key: item[key] for key in ("input", "build", "labels", "entering", "reopened",
                                   "before", "opened", "exactReturn")} |
        {"edgeChecks": {k: {item: v[item] for item in ("lockedCurveGap", "exactNeutral", "refusedCross")}
                        for k, v in item["reports"].items()}}
        for item in measured
    ]
    payload = {
        "sources": {"native": NATIVE, "gobbs": GOBBS, "bill": BILL},
        "handle": handle_and_table(data), "caging": registration(data),
        "retainedPlan": earlier_plan,
        "locks": locks, "ordinary": ordinary_summary, "nativeSeam": baseline,
        "electionControls": measured[0]["reports"],
        "inheritedGuard": {"priorWallCatch": witness["wallCatchControl"],
                           "connectedPriorTurn": witness["connected"]["a"]["turn"]},
    }
    (HERE / "evidence.json").write_text(json.dumps(payload, indent=2, ensure_ascii=False) + "\n")


if __name__ == "__main__":
    if sys.argv[1:] == ["--emit-source-read"]:
        print(SOURCE_READ)
    else:
        main(Path(sys.argv[1]), Path(sys.argv[2]))
