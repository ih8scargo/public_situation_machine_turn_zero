"""Reproduce the reciprocal CR-176 source comparisons without a Machine writer."""
import json
import math
from pathlib import Path
import runpy

prior = runpy.run_path(str(Path(__file__).resolve().parents[1] / "cr175-xxv/verify.py"))
source, add, sub, times, dot, cross, unit, point_b, point_a, vector_b, hit, uv = (
    prior[name] for name in (
        "source", "add", "sub", "times", "dot", "cross", "unit",
        "point_b", "point_a", "vector_b", "segment_hit", "uv",
    )
)
BUILD, BELLOWS, SEAL, FILED = (prior[name] for name in ("BUILD", "BELLOWS", "SEAL", "FILED"))
GAUGE = "53f01552b2d9ab0f86c64a39e61fa174b141a261"
ATLAS = "d955736c30fcefe5866790aa8444bf6517dfe44a"
BAR = ("docs/engineering/hardening-appliance-hallway/bill-xxii-janusite-atlas/"
       "cr173-xxv/handle-cage/evidence.json")
EPS = 1e-9


def close(a, b):
    assert abs(a - b) < EPS, (a, b)


def rotate(point, pivot, axis, degrees):
    rad = math.radians(degrees)
    v = sub(point, pivot)
    part = add(times(math.cos(rad), v), times(math.sin(rad), cross(axis, v)))
    return add(pivot, add(part, times((1 - math.cos(rad)) * dot(axis, v), axis)))


def bellows(rows):
    baseline = rows[0]
    results = []
    for row in rows:
        eye, end = row["sight"]
        direction = sub(end, eye)
        section = hit(eye, direction, row["section"])
        opening = hit(eye, direction, row["opening"])
        reverse = hit(end, times(-1, direction), row["opening"])
        eye_b, end_b = point_b(eye), point_b(end)
        corners_b = [point_b(p) for p in row["opening"]]
        opening_b = hit(eye_b, sub(end_b, eye_b), corners_b)
        close(section["t"], 1)
        close(math.dist(section["uv"], (.5, .5)), 0)
        close(opening["t"], 1 - reverse["t"])
        close(opening["t"], opening_b["t"])
        close(math.dist(point_a(opening_b["point"]), opening["point"]), 0)

        monitor = row["nativeOcclusion"]
        assert (monitor is not None) == opening["finite"]
        if monitor is not None:
            close(math.dist(monitor, opening["point"]), 0)
            assert opening["t"] < section["t"] and reverse["t"] > 0
        else:
            assert opening["t"] > 1 and reverse["t"] < 0

        common = None
        if row["index"]:
            first, second = baseline["basis"][2], row["basis"][2]
            axis = unit(cross(first, second))
            z = baseline["reference"][2]
            x = (dot(row["reference"], second) - z * second[2]) / second[0]
            center = (x, baseline["reference"][1], z)
            u0, u1 = (uv(center, plate["section"])[0] for plate in (baseline, row))
            overruns = [(u - 1) * math.dist(p["section"][0], p["section"][1])
                        for u, p in zip((u0, u1), (baseline, row), strict=True)]
            for overrun in overruns:
                close(overrun, .59)
            close(prior["angle"](axis, baseline["basis"][0], row["basis"][0]), row["angle"])
            common = {"supportingPointA": (x, 0, z), "axisA": axis, "overrun": overruns}
        results.append({
            "angle": row["angle"], "centerA": end, "centerB": end_b,
            "section": section, "opening": opening, "reverseOpening": reverse,
            "monitor": monitor, "commonWithZero": common,
            "pretendTarget": {"A": end, "B": end_b, "actualLight": None},
        })
    return results


def gauge(record, survey):
    center = survey["table"]["point"]
    structural = record["fixed"]["center"]
    close(math.dist(center, structural), .02)
    four, six, eight = record["references"]
    axis, _, _ = record["fixed"]["basis"]
    displaced = add(center, (0, 0, 1))  # Diagnostic OUT BY ONE in the seated +Z reference.
    for index in record["reading"]["addresses"]:
        fixed = six["overlay"][index]
        radial = unit(sub(fixed, center))
        for ref, expected in ((four, -.5), (eight, .5)):
            p = ref["overlay"][index]
            close(dot(sub(p, fixed), radial), expected)
            close(dot(sub(fixed, p), radial), -expected)
            moved = rotate(p, center, axis, 90)
            rotated_fixed = rotate(fixed, center, axis, 90)
            rotated_radial = unit(sub(rotated_fixed, center))
            close(dot(sub(moved, rotated_fixed), rotated_radial), expected)
            close(math.dist(rotate(moved, center, axis, -90), p), 0)

    address = 8
    reference, mark = six["overlay"][address], eight["overlay"][address]
    delta = sub(mark, reference)
    shown = rotate(mark, center, axis, 90)
    wrong_return = rotate(shown, displaced, axis, -90)
    close(math.dist(wrong_return, mark), math.sqrt(2))
    free_depth = add(mark, (0, 0, 1))
    assert free_depth[:2] == tuple(mark[:2]) and free_depth[2] != mark[2]
    return {
        "address": address, "degrees": 90 * address / 24,
        "referenceA": reference, "markA": mark, "referenceB": point_b(reference), "markB": point_b(mark),
        "acrossUpOutA": delta, "oppositeA": times(-1, delta), "signedDeltaB": vector_b(delta),
        "reverseRadial": -.5, "displayMarkA": shown, "wrongOutByOnePivotA": displaced,
        "wrongReturnError": math.dist(wrong_return, mark),
        "originalReferenceA": reference, "planeOnlyDepth": None,
    }


def bar(fixture, limit, step):
    curves = fixture["curves"]
    road = curves["neutral"]["A"]["approaching"]
    axis = unit(sub(*reversed(fixture["seam"])))
    chord = math.dist(road[0], road[-1])
    developed = sum(math.dist(a, b) for a, b in zip(road, road[1:]))
    close(developed, fixture["road"]["developed"])
    assert fixture["turn"] is fixture["term"] is None
    rows = []
    for lock, pivot, name, sign in (
        ("from", road[0], "push", 1), ("toward", road[-1], "pull", -1)
    ):
        for travel in (0, 1, 3, limit):
            station = sign * travel
            angle = step * station / limit
            fraction = abs(station) / limit
            resolved = [rotate(p, pivot, axis, angle) for p in road]
            close(math.dist(resolved[0 if lock == "from" else -1], pivot), 0)
            inverse = [rotate(p, pivot, axis, -angle) for p in resolved]
            error = max(math.dist(p, q) for p, q in zip(road, inverse, strict=True))
            close(error, 0)
            if travel == 1:
                for p, a, b in zip(resolved, curves[name]["A"]["approaching"],
                                   curves[name]["B"]["approaching"], strict=True):
                    close(math.dist(p, a), 0)
                    close(math.dist(point_b(p), b), 0)
            other = road[-1] if lock == "from" else road[0]
            wrong = max(math.dist(p, rotate(q, other, axis, -angle))
                        for p, q in zip(road, resolved, strict=True))
            q = max(0, developed - chord) * fraction
            rows.append({
                "lock": lock, "station": station, "degrees": angle, "heldA": pivot, "heldB": point_b(pivot),
                "developed": developed, "unscrolled": developed * fraction,
                "comparisonFraction": fraction, "nativeCarriedFraction": None,
                "inverseLengthRatio": chord / (chord + q),
                "inverseResidual": error, "wrongHeldEndResidual": wrong,
            })
    for a, b in zip(rows[:4], rows[4:], strict=True):
        close(a["inverseLengthRatio"], b["inverseLengthRatio"])
        close(a["degrees"], -b["degrees"])
    close(rows[1]["wrongHeldEndResidual"], .191872370570768)
    assert fixture["command_readback"]["exact_neutral_restore"]
    return {"rows": rows, "chord": chord, "releaseToOriginalMarks": True}


def occurrence():
    first, second, _ = source(SEAL, FILED)["chain"]["steps"]
    a, b = (row["receipt"]["savedRooming"] for row in (first, second))
    same_address = all(a[key] == b[key] for key in ("holding", "receiver", "address"))
    assert same_address and a["pending"] != b["pending"] and a["pin"] != b["pin"]
    assert a["authoredRevision"] != b["authoredRevision"] and a["frame"] != b["frame"]
    return {
        "samePocketAddress": same_address, "substitution": "refused by source identity",
        "samePending": False, "samePin": False, "sameTerm": False, "sameFrame": False,
        "toneAndBell": None,
    }


def main():
    parts = source(BUILD, BELLOWS)
    print(json.dumps({
        "build": BUILD, "bellows": bellows(parts["bellows"]),
        "gauge": gauge(source(GAUGE, "docs/architecture/constitutional-invariants/ninth-geometry-witness.json")["gauge"],
                       source(BUILD, prior["SURVEY"])),
        "bar": bar(source(ATLAS, BAR)["native_fixture"], len(parts["seam"]["halfSections"]),
                   source(BUILD, "priv/grounding/twentieth/continuing-relationings.json")["pivot"]["upper"]["step"]),
        "occurrence": occurrence(),
    }, indent=2, allow_nan=False))


if __name__ == "__main__":
    main()
