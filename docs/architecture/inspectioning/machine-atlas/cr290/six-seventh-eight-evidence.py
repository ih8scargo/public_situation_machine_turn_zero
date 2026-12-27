#!/usr/bin/env python3
"""Reconcile one native capture with the signed documentary pivot."""
import json
import math
import sys
from decimal import Decimal as D, getcontext
from pathlib import Path

getcontext().prec = 65

CAPTURE = Path(sys.argv[1])
OUTPUT = Path(sys.argv[2])
source = json.loads(CAPTURE.read_text())
decimals = json.loads(CAPTURE.read_text(), parse_float=D)


def add(a, b):
    return [x + y for x, y in zip(a, b)]


def sub(a, b):
    return [x - y for x, y in zip(a, b)]


def scale(a, k):
    return [x * k for x in a]


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def cross(a, b):
    x, y, z = a
    u, v, w = b
    return [y * w - z * v, z * u - x * w, x * v - y * u]


def unit(a):
    return scale(a, 1 / math.hypot(*a))


def distance(a, b):
    return math.hypot(*sub(a, b))


def decimal_vector(*values):
    return [D(v) for v in values]


def vector_b(v):
    x, y, z = v
    return [x, z, -y]


def chart_b(p):
    zero = [3, D("5.02"), D(".4")] if isinstance(p[0], D) else [3, 5.02, .4]
    return add(vector_b(p), zero)


def chart_a(p):
    x, y, z = p
    return [x - 3, .4 - z, y - 5.02]


def rotate_vector(v, angle, axis="radial"):
    exact = {0: (1, 0), 90: (0, 1), -90: (0, -1)}
    c, s = exact[angle] if angle in exact else (
        math.cos(math.radians(angle)), math.sin(math.radians(angle))
    )
    x, y, z = v
    if axis == "tangent":
        return [c * x + s * y, -s * x + c * y, z]
    return [x, c * y + s * z, -s * y + c * z]


def pivot(p, hinge, angles, axis="radial"):
    return add(hinge, rotate_vector(sub(p, hinge), angles, axis))


def distance_to_segment(p, a, b):
    direction = sub(b, a)
    t = max(0, min(1, dot(sub(p, a), direction) / dot(direction, direction)))
    return distance(p, add(a, scale(direction, t)))


def distance_to_triangle(p, a, b, c):
    n = unit(cross(sub(b, a), sub(c, a)))
    height = dot(sub(p, a), n)
    foot = sub(p, scale(n, height))
    if all(dot(cross(sub(v, u), sub(foot, u)), n) >= 0 for u, v in ((a,b), (b,c), (c,a))):
        return abs(height)
    return min(distance_to_segment(p, u, v) for u, v in ((a,b), (b,c), (c,a)))


def section_distance(p, section):
    distances = []
    for i in range(8):
        j = (i + 1) % 8
        a, b, c, d = (section[k] for k in (i, j, j + 8, i + 8))
        distances.extend((distance_to_triangle(p, a, b, c), distance_to_triangle(p, a, c, d)))
    return min(distances)


def section_normal(section):
    return unit(cross(sub(section[2], section[0]), sub(section[4], section[0])))


def angle_between(u, v):
    u, v = unit(u), unit(v)
    return math.degrees(math.atan2(math.hypot(*cross(u, v)), dot(u, v)))


def rings(chart):
    return {int(row["address"][1]): row["point"] for row in source["rings"][chart]["stations"]}


native_a, native_b = rings("A"), rings("B")
h_a, h_b = native_a[24], native_b[24]
roundtrip = max(distance(p, chart_a(chart_b(p))) for p in native_a.values())
chart_residual = max(distance(chart_b(native_a[i]), p) for i, p in native_b.items())
assert max(roundtrip, chart_residual) < 2e-14

# Derive directly from the filed decimal endpoints, preserving the independent stored corners.
floor, mouth, cage, exit_rim = decimals["motor"]
assert [row["id"] for row in (floor, mouth, cage, exit_rim)] == [
    "Gallery Floor", "Cage mouth", "CUBICAL Letter Cage", "Cage jamb exit"
]
f, c = floor["point"], cage["point"]
delta = sub(c, f)
size_squared = dot(delta, delta)
half = D(".15")
root = size_squared.sqrt()
model_head = sub(c, scale(delta, half / root))
model_exit = add(c, scale(delta, half / root))
model_residual = model_head[0] - D("3") - D("1.275")
native_residual = decimals["nativeHead"][0] - D("3") - D("1.275")
extra_travel = model_residual * root / delta[0]
native_corners = decimals["opening"]
corner_mean = [sum(axis) / 4 for axis in zip(*native_corners)]
motor_midpoint = scale(add(mouth["point"], exit_rim["point"]), D(".5"))
assert abs(model_residual - D(".000128256761430118519")) < D("1e-21")
assert distance(corner_mean, model_head) < 1e-14
assert distance(motor_midpoint, c) < 1e-14

# Decimal exchange is an arithmetic scissors. Its intervening blend is not a rigid rotation.
swap = [delta[1], delta[0], delta[2]]
end = add(f, swap)
p = scale(add(c, end), D(".5"))
q = decimal_vector("4.565", ".40", "-3")
opposite = add(q, sub(q, p))
table = []
for k in range(13):
    a = D(".49") + D(".0375") * k
    b = D("1.43") - a
    squared = dot([a, b, delta[2]], [a, b, delta[2]])
    table.append({"station": 20 + k, "fromHere": a, "fromAcross": b,
                  "lengthSquared": squared, "length": squared.sqrt()})
assert all(row["fromHere"] == table[-1-i]["fromAcross"] for i, row in enumerate(table))
assert table[6]["length"] < table[0]["length"] == table[-1]["length"]
assert table[5]["fromHere"] - table[6]["fromHere"] == -D(".0375")

# The two decimal remainders have their own source offices even when numerically close.
collar = D("1.275")
arbitrary = list(map(D, ("1.23", "1.32", "1.275", "1.275000000000000000000001",
                         "1.2123456789123456789123456789", "1.40123456789123456789")))
reflections = [{"entered": u, "offsetFromCollar": u - collar, "reflected": 2 * collar - u,
                "roundTrip": 2 * collar - (2 * collar - u)} for u in arbitrary]
assert all(row["entered"] == row["roundTrip"] for row in reflections)

fixed_a = {key: val for key, val in source["fixed"].items() if key != "returnArc"}
fixed_a |= {"ringSix": [native_a[i] for i in range(20, 25)],
            "ringEight": [native_a[i] for i in range(28, 33)],
            "returnArc": source["fixed"]["returnArc"]["points"]}
fixed_b = {key: chart_b(value) if isinstance(value[0], (float, int)) else list(map(chart_b, value))
           for key, value in fixed_a.items()}

sections = source["pipe"]["sections"]
p_a, q_a, opposite_a = ([float(v) for v in point] for point in (p, q, opposite))
half_a = [p_a, q_a, opposite_a]
half_b = [chart_b(point) for point in half_a]
section_24, section_28 = sections[4], sections[8]
normal_24, normal_28 = map(section_normal, (section_24, section_28))
assert all(not face["boundary"] for face in source["drafted_faces"])
frames = []
for degrees in (0, 45, 90, 45, 0):
    raised_a = {i: pivot(native_a[i], h_a, degrees) for i in range(24, 29)}
    raised_b = {i: pivot(native_b[i], h_b, degrees) for i in range(24, 29)}
    moved_half_a = [pivot(point, h_a, degrees) for point in half_a]
    moved_half_b = [pivot(point, h_b, degrees) for point in half_b]
    moving_rim = [pivot(point, h_a, degrees) for point in section_28]
    normal_departure = lambda normal: angle_between(normal, rotate_vector(normal, degrees))
    commutes = max(distance(chart_b(raised_a[i]), raised_b[i]) for i in raised_a)
    inverse_a = max(distance(native_a[i], pivot(raised_a[i], h_a, -degrees)) for i in raised_a)
    inverse_b = max(distance(native_b[i], pivot(raised_b[i], h_b, -degrees)) for i in raised_b)
    half_commutes = max(distance(chart_b(a), b) for a, b in zip(moved_half_a, moved_half_b))
    half_inverse = max(distance(a, pivot(b, h_a, -degrees)) for a,b in zip(half_a, moved_half_a))
    half_inverse_b = max(distance(a, pivot(b, h_b, -degrees)) for a,b in zip(half_b, moved_half_b))
    distances = {"moving28Annulus": [section_distance(point, moving_rim) for point in moved_half_a],
                 "fixed28Annulus": [section_distance(point, section_28) for point in moved_half_a],
                 "moving28AnnulusB": [section_distance(point, list(map(chart_b, moving_rim))) for point in moved_half_b],
                 "fixed28AnnulusB": [section_distance(point, list(map(chart_b, section_28))) for point in moved_half_b]}
    for key in ("moving28Annulus", "fixed28Annulus"):
        assert max(abs(a-b) for a,b in zip(distances[key], distances[key+"B"])) < 2e-14
    assert max(commutes, inverse_a, inverse_b, half_commutes, half_inverse, half_inverse_b) < 2e-14
    assert math.isclose(distance(moved_half_a[0], moved_half_a[2]), .01, abs_tol=2e-15)
    frames.append({"degrees": degrees, "A": raised_a, "B": raised_b,
                   "halfA": moved_half_a, "halfB": moved_half_b,
                   "halfVectorA": sub(moved_half_a[0], moved_half_a[1]),
                   "halfVectorB": sub(moved_half_b[0], moved_half_b[1]),
                   "halfSeparation": distance(moved_half_a[0], moved_half_a[2]),
                   "fixed28ToTrial28": distance(native_a[28], raised_a[28]),
                   "departures": {"fixed24NormalVsTrial": normal_departure(normal_24),
                                  "fixed28NormalVsTrial": normal_departure(normal_28),
                                  "ideal24Tangent": abs(degrees),
                                  "ideal28Tangent": angle_between([math.sqrt(.5), 0, math.sqrt(.5)],
                                                                  rotate_vector([math.sqrt(.5), 0, math.sqrt(.5)], degrees))},
                   "distanceToFiniteAnnulus": distances,
                   "residuals": {"commutes": commutes, "inverseA": inverse_a, "inverseB": inverse_b,
                                 "halfCommutes": half_commutes, "halfInverseA": half_inverse, "halfInverseB": half_inverse_b}})
assert frames[0] == frames[-1]
assert math.isclose(frames[2]["fixed28ToTrial28"], 1.30, abs_tol=2e-15)

# Pipe stock is inside the centerline plus the outer section radius. In the Y/Z plane
# all fixed EIGHT centers are at or beyond z28, so the distance to the rotated ray
# bounds the clearance of the full moved span for every phase past this threshold.
radius = source["pipe"]["outerRadius"]
z28 = native_a[28][2] - h_a[2]
threshold = math.degrees(math.asin(2 * radius / z28))
certificate_7 = z28 * math.sin(math.radians(7)) - 2 * radius
certificate_90 = z28 - 2 * radius
assert certificate_7 > 0 and 6 < threshold < 7
assert [row["degrees"] for row in source["pipe"]["contacts"] if row["six"]] == list(range(1,91))
assert [row["degrees"] for row in source["pipe"]["contacts"] if row["eight"]] == list(range(1,7))
assert not any(row["other"] for row in source["pipe"]["contacts"])

sqrt_two = D(2).sqrt()
rise = D("1.30") * (D(2) - sqrt_two).sqrt() / 2
offsets = [{"entries": [s, s[::-1]], "values": [D("."+s), D("."+s[::-1])]}
           for s in ("23","34","45","56")]
paired_axis = {"A": [delta, swap], "B": [vector_b(delta), vector_b(swap)]}
eye_at = source["stockEyeBar"]["eye"]
eye_left = sub(eye_at, [1.2,0,0])
eye_right = add(eye_at, [1.2,0,0])
trial_28 = frames[2]["A"][28]
other_axis_28 = pivot(native_a[28], h_a, 90, "tangent")
wrong_origin_28 = pivot(native_a[28], [0,0,0], 90)
double_28 = pivot(trial_28, h_a, 90)
reflection_28 = add(h_a, [trial_28[0]-h_a[0], trial_28[1]-h_a[1], -(native_a[28][2]-h_a[2])])
assert all(distance(trial_28, candidate) > .5
           for candidate in (other_axis_28, wrong_origin_28, double_28, reflection_28))
governing = {
    "print": "97a2dba34ebd5a83a54abeb3e02b22d11519d58a",
    "enteringOrdinary": "67f9d3e75a43572a151ff26c9389d3db45102619",
    "ordinary": source["executable"],
    "precedingReturn": "c4db872f3140e2932f750f16ff2efb5a943614b5",
    "nativeRingRevision": source["rings"]["A"]["revision"],
    "units": "EX-TENT, degrees",
    "arithmetic": "Decimal precision 65 for stated endpoints and roots. Native Jason/binary64 retained. Pose math binary64 with exact quarter-turn component rules. Tolerance 2e-14 is an assertion and does not replace residuals."
}
evidence = {
    "source": governing,
    "cage": {"motorRows": source["motor"], "openingCorners": source["opening"],
             "nativeHead": source["nativeHead"], "storedCornerMeanDecimal": corner_mean,
             "motorMidpoint": motor_midpoint, "deltaA": delta, "deltaB": vector_b(delta),
             "normSquared": size_squared, "root": root, "half": half,
             "exactHeadExpression": "C − .15(C−F)/√1.2837",
             "modelHead": model_head, "modelExit": model_exit,
             "modelHeadB": chart_b(model_head), "decimalModelHeadRemainder": model_residual,
             "nativeComputationHeadRemainder": native_residual, "extraInclinedTravel": extra_travel,
             "openingToMotorMouth": distance(corner_mean, mouth["point"]),
             "motorVsModelMouth": distance(mouth["point"], model_head),
             "motorVsModelExit": distance(exit_rim["point"], model_exit),
             "motorMouthToExit": distance(mouth["point"], exit_rim["point"]),
             "collar": collar, "reflectionTrials": reflections, "eyeBar": [eye_left, eye_right],
             "eyeBarFiniteMiss": distance_to_segment(source["nativeHead"], eye_left, eye_right),
             "eyeStockOrigin": source["stockEyeBar"]["monitor"]["origin"],
             "nominalEyeSetback": "2.00", "stockEyeSetback": "1.99",
             "projectedCobRemainder": ".49", "stockActualEyeRemainder": "1.01",
             "projectedCobDirectionA": [0,0,1], "transverseDirectionA": [1,0,0],
             "projectedCobDirectionB": [0,1,0], "transverseDirectionB": [1,0,0]},
    "scissors": {"axis": paired_axis, "center": c, "swapEndpoint": end, "midpoint": p,
                 "midpointB": chart_b(p), "sum": D("1.43"), "spread": D(".45"),
                 "decimalReversals": offsets, "adjacentRemainder": D(".02"),
                 "purchaseBracket": [D(".385"), D(".39"), D(".395")], "ledger": table,
                 "centerLengthLoss": table[0]["length"] - table[6]["length"],
                 "angularStep": 11.25, "rise26Expression": "1.30 sin(22.5°)",
                 "rise26": rise, "halfExtentRemainder": D(".50")-rise},
    "native": {"A": native_a, "B": native_b, "fixedA": fixed_a, "fixedB": fixed_b,
               "hingeA": h_a, "hingeB": h_b, "returnArcSource": source["fixed"]["returnArc"]["id"],
               "sourceRing": source["rings"]["A"]["regions"], "physicalJoin": source["rings"]["A"]["physical_join"],
               "draftedFaces": source["drafted_faces"], "section24": section_24, "section28": section_28,
               "normal24": normal_24, "normal28": normal_28,
               "maximumChartResidual": chart_residual, "maximumRoundTripResidual": roundtrip},
    "trial": {"frames": frames, "halfOriginalDecimalA": [p,q,opposite],
              "halfOriginalDecimalB": list(map(chart_b, [p,q,opposite])),
              "stockSamples": source["pipe"]["contacts"], "checkedOtherStock": source["pipe"]["checkedStock"],
              "radius": radius, "innerRadius": source["pipe"]["innerRadius"],
              "continuousEightClearAfterDegrees": threshold, "eightClearanceBoundAt7": certificate_7,
              "eightClearanceBoundAt90": certificate_90, "tipRadius": z28,
              "arcLength28": z28 * math.pi/2, "abnormalTrials28": {
                  "tangent": other_axis_28, "wrongOrigin": wrong_origin_28,
                  "double": double_28, "reflection": reflection_28}},
    "disposition": {"eight": "Indexed prepared pipe stock and shared annular comparison at zero. Native common supported receiving face, phase and eligible LOCK remain held.",
                    "firstMissing": "A signed 27→28 receiving face for the actual owner occurrence, including ordered finite attachment and evidenced support at the selected phase.",
                    "halfPurchase": "The .005 remains a free comparison displacement. No same-occurrence mounted HALF or transfer."}
}

OUTPUT.write_text(json.dumps(evidence, indent=2, default=str, ensure_ascii=False) + "\n")
print("13 addresses, both charts and inverses, native finite stock and exact decimal comparisons verified")
