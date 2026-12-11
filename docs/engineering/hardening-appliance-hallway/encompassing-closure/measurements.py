"""Re-derive the source-addressed comparisons without changing the appliance."""
import json
from math import atan2, degrees, dist, hypot, isclose
from pathlib import Path
from subprocess import check_output

SHELL = "98d4c1040a9bc1f0f9d188003b0faec6ee75e169"
RETURN = "11643b9aa1a506ec9bdd71df797140e2bce7ad56"
C_IV = "priv/grounding/twentieth/twentieth-c-relationings.json"
CIVIC = "priv/grounding/eighteenth/civic-registration.json"
WORLD = "docs/architecture/inspectioning/machine-atlas/source-world.json"
VIEW_B = "docs/engineering/hardening-appliance-hallway/view-b-remainders"


def read(ref, path):
    return json.loads(check_output(["git", "show", f"{ref}:{path}"], text=True))


def point_b(point):
    x, y, z = point
    return [x + 3, z + 5.02, 0.4 - y]


def point_a(point):
    x, y, z = point
    return [x - 3, 0.4 - z, y - 5.02]


def paired(point):
    opposite = point_b(point)
    assert dist(point, point_a(opposite)) < 1e-12
    return {"A": point, "B": opposite}


def difference(left, right):
    return [a - b for a, b in zip(left, right)]


def flat_corner(center, side):
    half = side / 2
    x, y, z = center
    return paired([x + half, y + half, z])


def floor_geometry(closed):
    vertices = closed[:-1]
    edges = list(zip(closed, closed[1:]))
    weights = [left[0]*right[2] - right[0]*left[2] for left, right in edges]
    twice_area = sum(weights)
    centroid = [sum((left[i] + right[i])*w for (left, right), w in zip(edges, weights)) / (3*twice_area)
                if i != 1 else 0 for i in range(3)]
    rendered = [sum(p[i] for p in closed) / len(closed) for i in range(3)]

    def plane_limits(anchor):
        intervals = []
        for fixed, free in ((0, 2), (2, 0)):
            intersections = []
            for a, b in edges:
                if a[fixed] != b[fixed] and min(a[fixed], b[fixed]) <= anchor[fixed] <= max(a[fixed], b[fixed]):
                    t = (anchor[fixed] - a[fixed]) / (b[fixed] - a[fixed])
                    intersections.append(a[free] + t*(b[free] - a[free]))
            assert len(intersections) == 2
            intervals.append(sorted(intersections))
        return {"zAtHeldX": intervals[0], "xAtHeldZ": intervals[1]}

    return {"area": abs(twice_area)/2, "vertices": [paired(p) for p in vertices],
            "renderAnchor": paired(rendered), "centroid": paired(centroid),
            "atRenderAnchor": plane_limits(rendered), "atCentroid": plane_limits(centroid)}


stage = read(RETURN, f"{VIEW_B}/staging.json")
quarter = read(RETURN, f"{VIEW_B}/geometry.json")
threshold = read(SHELL, C_IV)
world = read(SHELL, WORLD)
civic = read(SHELL, CIVIC)
receiving = threshold["pockets"][0]
origin = receiving["center"]
assert dist(origin, stage["selected"]["plane"]["center"]) < 1e-12
nearest = stage["tailToBar"]["A"]["nearest"]
assert dist(nearest["point"], origin) < 1e-12
vector = difference(nearest["point"], nearest["closest"])
measured = dist(nearest["point"], nearest["closest"])
bar = stage["bar"]["A"]
bar_length = dist(*bar)
assert isclose(measured, nearest["residual"], abs_tol=1e-12)
assert isclose(hypot(*vector), measured, abs_tol=1e-12)
assert all(sweep["charts"]["A"]["bar"]["lockings"]["UP"] == "held" for sweep in stage["sweep"])
monitor_z = threshold["slate"]["monitorPlane"]
stock = world["stock"]
perch = stage["ninth"]["point"]["A"][0]
turn = quarter["medium"]["path"]["A"][0]
assert threshold["seam"]["tenthCorner"] is None
ninth_rect = [perch[0] - 0.85, perch[1] + 0.37, perch[2]]
ninth_square = [perch[0] - 0.37, perch[1] + 0.37, perch[2]]
assert stage["ordinaryConsumer"]["A"]["seams"] == stage["ordinaryConsumer"]["B"]["seams"]
cab_anchor = [world["aperture"]["x"][1], world["aperture"]["y"][0], world["aperture"]["z"][1]]
monitor_bounds = stock["cb:monitor"]["bounds"]
glass_bounds = stock["cb:glass"]["bounds"]
result = {
    "source": {"exactShell": SHELL, "previousReturn": RETURN, "civic": CIVIC, "threshold": C_IV, "world": WORLD},
    "appointingOne": {"receivingSource": receiving["key"], "zeroAddress": [0,0], "zero": paired(origin),
        "seat": paired(threshold["here"]["seat"]), "sacralPittoning": paired(threshold["here"]["sacral"]),
        "reliableHere": paired([3,2.4,-3]), "reliableHereMinusMonitorZ": -3-monitor_z,
        "historicalInclinedHere": paired(threshold["here"]["center"]),
        "zeroMinusZPlanes": {"monitorPlane":origin[2]-monitor_z,
            "monitorStock":[origin[2]-p[2] for p in monitor_bounds],
            "glassStock":[origin[2]-p[2] for p in glass_bounds], "slate":origin[2]-cab_anchor[2]},
        "bar": [paired(p) for p in bar], "nativeBarLength": bar_length,
        "footOnBar": paired(nearest["closest"]), "barToSelectedA": vector,
        "barToSelectedB": difference(point_b(nearest["point"]),point_b(nearest["closest"])),
        "arcTailReachingBar": stage["tailToBar"]["A"]["distinctContacts"],
        "selectedToFiniteBar": measured, "doubledComparator": 2*measured,
        "barMinusDoubledComparator": bar_length-2*measured,
        "perSideIfCentered": (bar_length-2*measured)/2,
        "zeroToReliableSeamCenter": dist(origin, turn),
        "zeroToReliableSeamPerpendicular": hypot(origin[1]-turn[1], origin[2]-turn[2]),
        "bellows": [{k:b[k] for k in ["index","angle","reference","section","opening","nativeOcclusion","rayFits"]}
                    for b in threshold["bellows"]],
        "sectionSide":dist(*threshold["bellows"][0]["section"][:2])},
    "appointingTwo": {"tenthCorner": threshold["seam"]["tenthCorner"], "perch": paired(perch),
        "canonicalLocalR05_A_upperRight": [6,6,0], "cabLowerRight45Pivot": paired(cab_anchor),
        "undeformedTWOupperRight": flat_corner(turn,2), "undeformedFOURMonitorupperRight": flat_corner(turn,4),
        "NINTHrectangularUpperRight": paired(ninth_rect), "NINTHrectangularDiagonalDegrees":degrees(atan2(.37,.85)),
        "NINTHinscribedComparisonUpperRight": paired(ninth_square)},
    "appointingThree": {"directedMounted": stage["ordinaryConsumer"]["A"]["seams"],
        "prospectiveTail": stage["directedRoadTail"], "station24": stage["station24"],
        "allocatedRemainder": stage["seven"], "previousOriginatingFrame": stage["originatingHere"]},
    "appointingSix": {"survey":floor_geometry(civic["floor"]), "historicalEighteenthFiling":[3.76,-.32,-2.51],
        "historicalFloorComparison":world["gallery"][0],
        "pocketing":{"id":receiving["key"],"halfSpans":receiving["halfSpans"],
           "normalizedHalf":threshold["address"]["addressHalf"],"basis":receiving["basis"],
           "normalizedJacobian":[span/threshold["address"]["addressHalf"] for span in receiving["halfSpans"]]}}
}
assert isclose(result["appointingOne"]["sectionSide"], 0.62, abs_tol=1e-12)
assert [record["angle"] for record in result["appointingOne"]["bellows"]] == [0,12,24,36]
print(json.dumps(result, indent=2, ensure_ascii=False))
