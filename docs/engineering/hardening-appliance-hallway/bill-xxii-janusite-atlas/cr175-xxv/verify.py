"""Read the exact public CR-174 receipts and source geometry without running a Machine."""

import json
import math
import subprocess

BUILD = "ed7687086aa3a02ca5edbce42a83fad18980f74b"
SEAL = "ee38fe460d4026696dbb51f8616fdf7ae26d532f"
HALLWAY = "docs/engineering/hardening-appliance-hallway"
SURVEY = "priv/grounding/eighteenth/responsive-registration.json"
BELLOWS = "priv/grounding/twentieth/twentieth-c-relationings.json"
FILED = f"{HALLWAY}/gobbs-groundward-standing/cr174-yt-evidence.json"
EPS = 1e-9


def source(commit, path):
    return json.loads(subprocess.check_output(["git", "show", f"{commit}:{path}"]))


def add(a, b):
    return tuple(x + y for x, y in zip(a, b, strict=True))


def sub(a, b):
    return tuple(x - y for x, y in zip(a, b, strict=True))


def times(k, a):
    return tuple(k * x for x in a)


def dot(a, b):
    return sum(x * y for x, y in zip(a, b, strict=True))


def cross(a, b):
    x, y, z = a
    bx, by, bz = b
    return (y * bz - z * by, z * bx - x * bz, x * by - y * bx)


def unit(v):
    return times(1 / math.hypot(*v), v)


def point_b(p):
    x, y, z = p
    return (x + 3, z + 5.02, .4 - y)


def point_a(p):
    x, y, z = p
    return (x - 3, .4 - z, y - 5.02)


def vector_b(v):
    x, y, z = v
    return (x, z, -y)


def angle(k, u, v):
    return math.degrees(math.atan2(dot(k, cross(u, v)), dot(u, v)))


def projected(v, k):
    return unit(sub(v, times(dot(v, k), k)))


def determinant(basis):
    u, v, n = basis
    return dot(cross(u, v), n)


def measure(point, origin, basis):
    return tuple(dot(sub(point, origin), v) for v in basis)


def embed(coords, origin, basis):
    point = origin
    for c, v in zip(coords, basis, strict=True):
        point = add(point, times(c, v))
    return point


def uv(point, corners):
    p, q, _, r = corners[:4]
    u, v = sub(q, p), sub(r, p)
    offset = sub(point, p)
    assert abs(dot(u, v)) < EPS
    return (dot(offset, u) / dot(u, u), dot(offset, v) / dot(v, v))


def segment_hit(start, direction, corners):
    p, q, _, r = corners[:4]
    normal = unit(cross(sub(q, p), sub(r, p)))
    denominator = dot(direction, normal)
    if abs(denominator) < EPS:
        return None
    t = dot(sub(p, start), normal) / denominator
    point = add(start, times(t, direction))
    a, b = uv(point, corners)
    return {"t": t, "uv": (a, b), "point": point,
            "finite": all(-EPS <= x <= 1 + EPS for x in (t, a, b))}


def receiver(step):
    return step["receipt"]["headTail"]["receiving"]["frame"]


def receipt_chain(filed):
    chain = filed["chain"]
    first, second, exhausted = chain["steps"]
    prior_account = None
    prior_result = {"material": None, "revision": None, "turn": 0}
    prior_tail = None
    rows = []
    for step in (first, second):
        receipt = step["receipt"]
        account = step["account"]
        saved = receipt["savedRooming"]
        head_tail = receipt["headTail"]
        result = head_tail["result"]
        turn = result["turn"]
        frame = receiver(step)
        basis = frame["basis"]
        u, _, _ = basis

        assert step["accountBefore"] == prior_account
        assert saved["predecessor"] == step["tail"]["antecedent"] == prior_result
        assert receipt["predecessor"] == {
            "material": prior_result["material"], "tail": prior_tail, "turn": turn - 1
        }
        assert step["prior"] + 1 == turn == receipt["turn"] == step["consumed"]["index"]
        assert saved["pending"] == account["pending"] == account["receipt"]
        assert account["receipt"] == receipt["isolatedExtent"]["receipt"]
        assert step["head"]["comparisonReceipt"] == saved["head"] == step["tail"]["headComparison"]
        assert step["head"]["roomingFrame"] == saved["frame"] == step["tail"]["roomingFrame"]
        assert step["pin"] == saved["pin"]
        assert step["consumed"]["aperture"] == saved["receiver"] == head_tail["receiving"]["pocket"]
        assert step["consumed"]["address"] == saved["address"] == head_tail["receiving"]["address"]
        assert saved["authoredRevision"] == account["term"] == receipt["authoredMarks"]["revision"]
        assert result["material"] == account["material"] == receipt["material"]
        assert receipt["authoredMarks"]["source"]["descriptor"] == receipt["ordinaryResource"]
        assert len(receipt["authoredMarks"]["marks"]) == receipt["authoredMarks"]["count"] == 10
        assert step["roomRevisions"] == [2, 3, 4]
        assert step["sequenceAfter"] == step["sequenceBefore"] + 1
        assert account["opening"] == (chain["opening"] if prior_account is None else prior_account["remaining"])
        assert account["issued"] == 1 and account["remaining"] == account["opening"] - 1
        assert account["carried"] == 0 and account["physicalPayout"] is None
        assert [event["operation"] for event in step["continuity"]] == ["surface_open", "preserve"]
        assert all(event["turn"] == turn and event["material"] == result["material"]
                   for event in step["continuity"])
        assert [event["occasion"] for event in step["continuity"]] == [2 * turn - 1, 2 * turn]
        assert step["tail"]["materialTailAngle"] is step["tail"]["materialTailReceipt"] is None

        face_a, face_b = receipt["faceA"], receipt["faceB"]
        forward = max(math.dist(point_b(a), b) for a, b in zip(face_a, face_b, strict=True))
        inverse = max(math.dist(a, point_a(b)) for a, b in zip(face_a, face_b, strict=True))
        assert max(forward, inverse) < EPS
        assert abs(determinant(basis) - 1) < EPS
        assert abs(determinant([vector_b(v) for v in basis]) - 1) < EPS
        projected_head = head_tail["head"]["projected"]
        start, target = projected_head["point"], projected_head["toward"]
        hit = segment_hit(start, sub(target, start), face_a)
        assert hit["finite"] and abs(hit["t"] - 1) < EPS and math.dist(hit["uv"], (.5, .5)) < EPS
        reverse = segment_hit(target, sub(start, target), face_a)
        assert reverse["finite"] and abs(reverse["t"]) < EPS
        tail = head_tail["tail"]
        axis = tail["charts"]["A"]["axis"]
        tail_direction = unit(sub(tail["point"], tail["from"]))
        raw, toward = projected(tail_direction, axis), projected(u, axis)
        angles = [angle(axis, raw, toward),
                  angle(vector_b(axis), vector_b(raw), vector_b(toward))]
        expected = head_tail["receiving"]["signedTailPurchase"]
        assert math.dist(angles, [expected["A"], expected["B"]]) < EPS

        rows.append({
            "turn": turn, "motor": [step["sequenceBefore"], step["sequenceAfter"]],
            "rooming": step["roomRevisions"],
            "extent": [account["opening"], account["issued"], account["remaining"]],
            "continuity": [event["occasion"] for event in step["continuity"]],
            "A": frame, "B": {"center": point_b(frame["center"]), "basis": [vector_b(v) for v in basis]},
            "cornerResidualAtoB": forward, "cornerResidualBtoA": inverse,
            "forwardHead": hit, "reverseHead": reverse,
            "filedRoadPurchaseDegreesAB": angles, "reverseRoadPurchaseDegreesA": angle(axis, toward, raw),
            "pinning": receipt["pinning"], "lowestY": min(p[1] for p in face_a),
            "tailRibbonDotLocalXT": dot(unit(step["tail"]["directionA"]), u),
        })
        prior_account, prior_result, prior_tail = account, result, tail["point"]

    assert first["account"]["receipt"] != second["account"]["receipt"]
    assert first["receipt"]["firstXt"]["origin"] == second["receipt"]["firstXt"]["origin"]
    assert second["receipt"]["pinning"] == first["receipt"]["headTail"]["tail"]["point"]
    assert exhausted["accountBefore"] == exhausted["account"] == prior_account
    assert "Insufficient" in exhausted["refused"] and "receipt" not in exhausted
    for lane in ("held", "empty"):
        assert "refused" in filed[lane]["steps"][0]
        assert all(row["turn"] == 0 and row["receipt"] is None for row in filed[lane]["connected"]["rows"])
    connected = chain["connected"]
    assert connected["build"] == filed["served"] == BUILD
    before, after = connected["rows"]
    assert before == after and before["receipt"]["receipt"] == prior_account["receipt"]
    assert before["turn"] == exhausted["prior"] and before["sequence"] == exhausted["sequenceBefore"]
    assert [view["turn"] for view in chain["views"]] == [2, 1, 2]

    f0, f1 = receiver(first), receiver(second)
    u0, v0, _ = f0["basis"]
    u1, v1, _ = f1["basis"]
    offset = sub(second["receipt"]["pinning"], first["receipt"]["pinning"])
    receiver_yaw = angle(v0, u0, u1)
    assert abs(receiver_yaw) > EPS and math.dist(v0, v1) < EPS
    assert abs(rows[1]["tailRibbonDotLocalXT"]) > EPS
    assert math.hypot(*offset) > EPS
    face_a = second["receipt"]["faceA"]
    face_b = second["receipt"]["faceB"]
    mismatched = first["receipt"]["faceB"]
    cross_turn = max(math.dist(point_b(a), b) for a, b in zip(face_a, mismatched, strict=True))
    assert cross_turn > EPS
    head_ray = second["receipt"]["headTail"]["head"]["projected"]
    start, end = head_ray["point"], head_ray["toward"]
    u_b = vector_b(u1)
    shifted = [add(p, times(4, u_b)) for p in face_b]
    displaced_hit = segment_hit(point_b(start), vector_b(sub(end, start)), shifted)
    assert not displaced_hit["finite"] and math.dist(displaced_hit["uv"], (-.5, .5)) < EPS
    reversed_residual = max(math.dist(point_b(a), b)
                            for a, b in zip(face_a, reversed(face_b), strict=True))
    assert reversed_residual > EPS
    assert abs(dot(u0, u1)) > .99
    return {
        "differentOccurrenceCornerResidual": cross_turn,
        "reversedOrderCornerResidual": reversed_residual,
        "translatedReceiverAdverse": displaced_hit,
        "wrongAxisDotOfTransverseWithFirstU": dot(u0, u1),
        "purchases": rows, "exhaustedConnected": [before["turn"], before["sequence"]],
        "lookBackOrder": [view["turn"] for view in chain["views"]],
        "pinTranslationA": offset, "pinTranslationB": vector_b(offset),
        "pinTranslationExtent": math.hypot(*offset),
        "receiverYawAboutReferenceUpDegrees": receiver_yaw,
        "sameUpBasis": True, "materialAngle": None,
    }


def bellows_comparison(slices, ground):
    clear, blocked = slices[:2]
    first, second = clear["basis"], blocked["basis"]
    p, q = clear["reference"], blocked["reference"]
    u, up, n = first
    v, _, m = second
    assert abs(determinant(first) - 1) < EPS and abs(determinant(second) - 1) < EPS

    # Fix y=0 on the common supporting line, then clip in each finite section.
    axis = unit(cross(n, m))
    fixed_z = p[2]
    fixed_x = (dot(q, m) - fixed_z * m[2]) / m[0]
    common = (fixed_x, 0, fixed_z)
    assert math.dist(axis, up) < EPS
    common_mid = add(common, times(p[1], axis))
    lateral = [uv(common_mid, row["section"]) for row in (clear, blocked)]
    assert all(a > 1 and abs(b - .5) < EPS for a, b in lateral)
    overrun = [(a - 1) * math.dist(row["section"][0], row["section"][1])
               for (a, _), row in zip(lateral, (clear, blocked), strict=True)]
    assert math.dist(overrun, [.59, .59]) < EPS

    reading = angle(axis, u, v)
    reverse = angle(axis, v, u)
    reciprocal = angle(vector_b(axis), vector_b(u), vector_b(v))
    assert abs(reading - 12) < EPS and abs(reverse + 12) < EPS and abs(reciprocal - reading) < EPS
    signed_translation = sub(q, p)
    assert math.hypot(*signed_translation) > EPS
    # Transport a signed point with its normal ordinate, then recover its source.
    witness = blocked["comparator"][1]
    local = measure(witness, q, second)
    in_first = measure(embed(local, q, second), p, first)
    returned = embed(measure(embed(in_first, p, first), q, second), q, second)
    round_trip = math.dist(witness, returned)
    assert round_trip < EPS and abs(local[2]) > EPS
    flipped = (times(-1, v), second[1], m)
    assert determinant(flipped) < 0 and abs(dot(u, n)) < EPS
    # Same 12-degree basis rotation can accompany a different translated axis.
    displaced = add(q, (.12, 0, 0))
    displaced_x = (dot(displaced, m) - fixed_z * m[2]) / m[0]
    assert abs(displaced_x - fixed_x - .12) < EPS
    projections = []
    for row in (clear, blocked):
        eye, end = row["sight"]
        hit = segment_hit(eye, sub(end, eye), row["opening"])
        assert math.dist(hit["uv"], (.5, .5)) < EPS
        obstacle = row["nativeOcclusion"]
        error = None if obstacle is None else math.dist(hit["point"], obstacle)
        assert error is None or error < EPS
        projections.append({"slice": row["index"], "eye": eye, "openingIncidence": hit,
                            "archivedMonitorOcclusion": obstacle, "occlusionResidual": error})
    assert projections[0]["eye"] == projections[1]["eye"]
    assert projections[0]["openingIncidence"]["t"] > 1
    assert projections[1]["openingIncidence"]["finite"]

    return {
        "frames": [{"origin": row["reference"], "basis": row["basis"],
                    "originB": point_b(row["reference"]), "basisB": [vector_b(v) for v in row["basis"]]}
                   for row in (clear, blocked)],
        "supportingLineA": common, "supportingLineB": point_b(common),
        "axisA": axis, "axisB": vector_b(axis),
        "edgeUV": lateral, "lateralOverrun": overrun,
        "degreesA_B_reverse": [reading, reciprocal, reverse],
        "originOffset": signed_translation, "localNormalOrdinate": local[2],
        "relativeRoundTrip": round_trip, "reflectedDeterminant": determinant(flipped),
        "translatedAxisA": (displaced_x, 0, fixed_z), "fromRegisteredGround": sub(common, ground),
        "projection": projections, "sameOwnerMaterialOccurrence": None,
    }


def cylinder_comparison(survey, bellows):
    receiver = survey["cylinder"]
    origin = receiver["threshold"]
    direction = receiver["bearing"]
    start = sub(origin, times(.15, direction))
    span = times(.30, direction)
    own = segment_hit(start, span, receiver["points"])
    assert own["finite"] and abs(own["t"] - .5) < EPS
    cuts = [segment_hit(start, span, row["section"]) for row in bellows[:2]]
    assert all(cut is not None and not cut["finite"] and cut["t"] > 1 for cut in cuts)
    return {
        "address": receiver["id"], "point": origin, "direction": direction,
        "segmentA": [start, add(start, span)], "ownFiniteCut": own, "bellowsCuts": cuts,
        "installed": receiver["installed"],
    }


def gallery(survey):
    doors = survey["doors"]
    addresses = [row["id"] for row in doors]
    assert addresses == [f"ROOMING/{i:02}" for i in range(1, 9)]
    eye = add(survey["origin"], (0, 1.63, 0))
    bearings = [math.degrees(math.atan2(row["bearing"][0], row["bearing"][2])) % 360
                for row in doors]
    gaps = [(a - b) % 360 for a, b in zip(bearings, bearings[1:] + bearings[:1], strict=True)]
    assert abs(sum(gaps) - 360) < EPS and min(gaps) < 45 < max(gaps)
    plan = []
    for i, row in enumerate(doors):
        points = row["points"]
        ray = times(4.60, row["bearing"])
        own = segment_hit(eye, ray, points)
        reverse = segment_hit(eye, times(-1, ray), points)
        assert own["finite"] and (reverse is None or not reverse["finite"])
        assert all(
            hit is None or not hit["finite"]
            for hit in (segment_hit(eye, times(-1, ray), other["points"]) for other in doors)
        )
        plan.append({"address": row["id"], "surveyIndex": i, "barHeadingDegrees": 45 * i,
                     "nativeYawDegrees": bearings[i], "nextGapDegrees": gaps[i],
                     "centerA": times(.25, add(add(points[0], points[1]), add(points[2], points[3]))),
                     "signedHitA": own["point"], "signedHitB": point_b(own["point"]),
                     "uv": own["uv"]})
    return {"seatedEyeA": eye, "seatedEyeB": point_b(eye), "doorOrder": addresses,
            "survey": plan, "tableSurfaceA": survey["table"]["point"]}


def main():
    survey = source(BUILD, SURVEY)
    filed = source(SEAL, FILED)
    bellows = source(BUILD, BELLOWS)["bellows"]
    result = {
        "sources": {"build": BUILD, "seal": SEAL, "filed": FILED, "gallery": SURVEY, "bellows": BELLOWS},
        "filedChain": receipt_chain(filed),
        "bellows": bellows_comparison(bellows, survey["origin"]),
        "cylinder": cylinder_comparison(survey, bellows),
        "gallery": gallery(survey),
    }
    print(json.dumps(result, indent=2, allow_nan=False))


if __name__ == "__main__":
    main()
