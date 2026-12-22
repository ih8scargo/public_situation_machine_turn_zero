"""Recompute the signed comparisons and combine exact source and browser witnesses."""
import json
import math
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ATLAS = "docs/architecture/inspectioning/one-working-machine/round-one"
CANONICAL = "3a480cff26a2526cb6deb32b5799b750dbb29b98"
NATIVE = "f7d7c5c5f5f10435bc5cc5517b46c80d0cd1f261"


def read(path):
    return json.loads(path.read_text())


def canonical(name):
    return json.loads(subprocess.check_output(
        ["git", "show", f"{CANONICAL}:{ATLAS}/{name}"], cwd=HERE, text=True))


def chart_b(point):
    x, y, z = point
    return x + 3, z + 5.02, .40 - y


def chart_a(point):
    x, y, z = point
    return x - 3, .40 - z, y - 5.02


def inverse_route(points):
    descending = points[::-1]
    reciprocal = [chart_b(point) for point in descending]
    returned = [chart_a(point) for point in reciprocal]
    residual = max(math.dist(expect, actual) for expect, actual in zip(descending, returned))
    assert residual < 1e-13
    return {"A": points, "reverseB": reciprocal, "returnedA": returned, "residual": residual}


def ordinary(path):
    records = []
    for run in read(path):
        before = run["before"]
        readback = run["readState"]
        assert before == run["returned"] and run["enteredAtlas"] == run["restoredAtlas"]
        assert all(readback[k] == before[k] for k in ("selected", "reference", "currentFile", "turn", "acquired"))
        assert before["selected"] == "ninth-perch" and before["turn"] == 0
        bounds = run["enteredBounds"]
        assert bounds["aperture"] == bounds["canvas"] and bounds["apertureAspect"] == 1
        assert bounds["viewport"][0] == bounds["pageWidth"]
        records.append({
            "input": run["input"], "viewport": bounds["viewport"], "aperture": bounds["aperture"],
            "first": run["startStation"]["index"], "next": run["nextStation"]["index"],
            "before": before, "read": readback, "returned": run["returned"],
            "enteredAtlas": run["enteredAtlas"], "restoredAtlas": run["restoredAtlas"],
        })
    assert len(records) == 3
    return records


def main(browser_path):
    w = read(HERE.parent / "earline-head-cr173-w-seam/evidence.json")
    half = read(HERE.parent / "earline-head-cr168-platings/half-cob-evidence.json")
    retention = read(HERE.parent / "earline-head-cr164.json")["connected_retention"]
    references = canonical("squares-evidence.json")
    contacts = canonical("head-tail-evidence.json")["contacts"]
    net, fold = w["netting"], w["fold"]
    common = fold["common"]
    first, second = [s["centerA"] for s in net["sections"] if s["address"] in ("0", "1")]
    ground = references["squares"]["grounded"]
    edge_z = ground[0][2]
    fraction = (edge_z - first[2]) / (second[2] - first[2])
    x = first[0] + fraction * (second[0] - first[0])
    assert 0 < fraction < 1 and ground[0][0] < x < ground[1][0]
    crossing = [[x, ground[0][1], edge_z], [x, first[1], edge_z]]
    assert crossing[0][1] != crossing[1][1] and first[1] == second[1]
    eye = net["sections"][0]["EyeToWControl"]["reverseFromCut"]["A"][-1]
    separated = [[eye[0], eye[1], -1.2], [eye[0], eye[1], -1.0]]
    u13 = common["appointedU13"]
    nearest = [u13[0], fold["W"][0][1], fold["W"][0][2]]
    radius = math.dist(u13, nearest)
    assert math.isclose(radius, common["radiusToW"], abs_tol=1e-13)
    toes = common["fourToes"]
    inner = [toes["I11 trailing"], toes["I16 leading"]]
    assert math.isclose(math.dist(*inner), common["rawInnerToeGap"], abs_tol=1e-13)
    assert net["actualCatchingOrPinning"] is None
    arc = references["arc"]["curves"]["gauge-6-x"]
    historic = references["table"]["inherited_comparison"]
    sight = references["table"]["sight_tests"]["0"]
    data = {
        "source": {"canonical": CANONICAL, "native": NATIVE,
                   "W": "d431615a5d6dd4492dbc829a5504f5ab4c323ab6",
                   "story": "c95077cff36dd7f2788ef89ba1037f25008d011e"},
        "plan": {"ground": ground, "HERE": references["squares"]["here_flat"]["corners"],
                 "THERE": references["squares"]["there_prepared"]["corners"],
                 "referenceAtTHREE": {key: arc[key] for key in
                                      ("points", "start", "end", "radius", "analytic_length", "chord")},
                 "nativeArcMetric": references["arc"]["native_three_metric"],
                 "bellows": [{"address": s["address"], "center": s["centerA"]} for s in net["sections"]],
                 "crossing": inverse_route(crossing), "signedHeight": crossing[1][1] - crossing[0][1],
                 "segmentFraction": fraction},
        "civic": {"W": fold["W"], "commonU13": u13, "toes": toes, "rawU13ToW": radius,
                  "innerChord": inverse_route(inner), "innerGap": math.dist(*inner),
                  "shiftedU13": [u13[0] + .20, *u13[1:]],
                  "equalFlatControl": inverse_route(separated), "depthDifference": math.dist(*separated),
                  "mountedLoop": None, "orderedPreviousNextMaterialMarks": None,
                  "materialSectionNormals": None, "signedFiniteEntryExit": None},
        "section": {"EyeToW": net["sections"][0]["EyeToWControl"],
                    "entry": net["sections"][0]["directTipThroughEntrance"],
                    "detachedPatch": [net["patchReference"][key] for key in ("width", "thickness")],
                    "midpointMargin": net["sections"][1]["detachedCenteredMinimumMargin"],
                    "centerWall": net["analyticFixedRayWall"]["center"],
                    "earliestCornerWall": net["analyticFixedRayWall"]["earliestFixedCorner"],
                    "motions": {k: v["firstStock"] for k, v in fold["motions"].items()},
                    "twoContacts": {k: contacts[k] for k in ("actual_C1", "actual_C2", "bound_intervals")},
                    "dollMargins": half["rooming"]["inheritedDollMargins"],
                    "groundTouchEvidenced": common["actualTipOnGround"], "mountedCatch": None},
        "table": {"pivot": references["table"]["native_pivot"],
                  "axis": references["table"]["native_axis"],
                  "historic": historic,
                  "sight": {key: value["surface"] for key, value in sight.items()}},
        "historicalConnectedControl": {side: {k: retention[side][k] for k in
                                       ("exactReturn", "ordinaryStateUnchanged", "retainedFirst")}
                                       for side in ("A", "B")},
        "ordinary": ordinary(browser_path),
    }
    (HERE / "evidence.json").write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n")


if __name__ == "__main__":
    main(Path(sys.argv[1]))
