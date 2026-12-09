"""Independent signed comparisons. Run with an exact native checkout and fresh Gobs JSON."""
import json
import math
import re
import subprocess
import sys
from pathlib import Path

TOL = 1e-9
NATIVE = "d6e37b6b165f369da9bcdaa40cbe79e14483495f"
root = Path(sys.argv[1])
assert subprocess.check_output(["git", "-C", root, "rev-parse", "HEAD"], text=True).strip() == NATIVE
returned = json.loads(Path(sys.argv[2]).read_text())


def source(path):
    return json.loads((root / path).read_text())


def sub(a, b):
    return [x - y for x, y in zip(a, b, strict=True)]


def add(a, b):
    return [x + y for x, y in zip(a, b, strict=True)]


def scale(a, t):
    return [t * x for x in a]


def lerp(a, b, t):
    return add(a, scale(sub(b, a), t))


def unit(a):
    return scale(a, 1 / math.hypot(*a))


def cross(a, b):
    x, y, z = a
    u, v, w = b
    return [y * w - z * v, z * u - x * w, x * v - y * u]


def dot(a, b):
    return math.fsum(x * y for x, y in zip(a, b, strict=True))


def near(a, b):
    assert math.isclose(a, b, abs_tol=TOL, rel_tol=0), (a, b)


def interval(constraints):
    """Clip a source parameter in [0,1] by affine half-spaces, strict interior."""
    lo, hi = 0.0, 1.0
    for start, stop in constraints:
        slope = stop - start
        if abs(slope) <= TOL:
            if start <= TOL:
                return None
            continue
        boundary = (TOL - start) / slope
        if slope > 0:
            lo = max(lo, boundary)
        else:
            hi = min(hi, boundary)
    return [lo, hi] if hi - lo > TOL else None


def trace(segment, triangle, normal, *, origin=None, direction=None):
    """Clip in the source interval, including forward-only projector and finite face."""
    a, b, c = triangle
    u, v = sub(b, a), sub(c, a)
    signed_area = dot(cross(u, v), normal)

    def bary(point):
        offset = sub(point, a)
        s = dot(cross(offset, v), normal) / signed_area
        t = dot(cross(u, offset), normal) / signed_area
        return [1 - s - t, s, t]

    constraints = []
    if origin is None:
        denom = dot(direction, normal)
        if abs(denom) <= TOL:
            return {"disposition": "parallel or grazing"}
        travel = [dot(sub(a, p), normal) / denom for p in segment]
        hits = [add(p, scale(direction, d)) for p, d in zip(segment, travel, strict=True)]
        constraints.extend(zip(*map(bary, hits), strict=True))
        constraints.append(travel)
    else:
        plane_distance = dot(sub(a, origin), normal)
        if abs(plane_distance) <= TOL:
            return {"disposition": "projector on comparison plane"}
        oriented = math.copysign(1, plane_distance)
        denominators = [dot(sub(p, origin), normal) for p in segment]
        # Numerators of the projected barycentrics in homogeneous coordinates.
        numerators = [
            scale(add(scale(bary(origin), d - plane_distance), scale(bary(p), plane_distance)), oriented)
            for p, d in zip(segment, denominators, strict=True)
        ]
        constraints.extend(zip(*numerators, strict=True))
        constraints.append(scale(denominators, oriented))
    qualified = interval(constraints)
    # The lower envelope of the half-space margins is piecewise affine.
    # Its maximum lies at an endpoint or a pairwise crossing.
    stations = [0.0, 1.0]
    for i, (a0, a1) in enumerate(constraints):
        for b0, b1 in constraints[i + 1:]:
            delta = (a1 - a0) - (b1 - b0)
            if abs(delta) > TOL and 0 < (b0 - a0) / delta < 1:
                stations.append((b0 - a0) / delta)
    best = max(min(a + (b - a) * t for a, b in constraints) for t in stations)
    return {"disposition": "forward finite projection comparison" if qualified else "empty or grazing",
            "open_source_interval": qualified, "best_half_space_margin_in_trial_units": best}


rest = returned["rest"]
atlas = "docs/architecture/inspectioning/"
world = source(atlas + "machine-atlas/source-world.json")["stock"]
pan = world["cb:seat"]["bounds"]
back = world["cb:seat-back"]["bounds"]
axle = world["cb:square-axle"]["bounds"]
bearing_ex = (root / "lib/public_situation_machine_turn_zero/workshop/co_building.ex").read_text()
bearing_source = re.search(r"def seat_bearing do(.*?)\n  end", bearing_ex, re.S)[1]
bearing = {key: float(re.search(rf"{key}: ([\d.]+)", bearing_source)[1])
           for key in ("inner_radius", "outer_radius", "sides")}
n = int(bearing["sides"])
ri, ro = bearing["inner_radius"], bearing["outer_radius"]
axle_half_diagonal = math.hypot(*[value / 2 for value in sub(*axle[::-1])[::2]])
strip = [max(0, min(pan[1][k], back[1][k]) - max(pan[0][k], back[0][k])) for k in (0, 2)]
near(strip[0], .70)
near(strip[1], .01)
native_stock = rest["nativeStock"]
near(math.prod(strip), native_stock["backOnPan"]["area"])
near(native_stock["cushionOnPanTrial"]["area"], .68 ** 2)
near(ri * math.cos(math.pi / n) - axle_half_diagonal, native_stock["oneBearing"]["axleBoreMargin"])
near(n * math.sin(math.tau / n) * (ro**2 - ri**2) / 2, native_stock["oneBearing"]["panFaceArea"])
assert native_stock["oneBearing"]["axleFaceArea"] == 0
assert native_stock["axleBaseToZero"] == [0, 0, 1]
near(native_stock["panThickness"], pan[1][1] - pan[0][1])
near(native_stock["axleToPanGap"], pan[0][1] - axle[1][1])
for measured, expected in zip(native_stock["axleSection"], [.12, .12], strict=True):
    near(measured, expected)

handle_report = []
for readings, expected in zip(
    [returned["opposedHandleComparisons"][0], rest["wedgings"], returned["opposedHandleComparisons"][1]],
    [[.2249804849, -1.9170937823], [0, 0], [.1640585860, 1.5280547114]],
    strict=True,
):
    signed_changes = []
    for row, wedging, target in zip(readings, rest["wedgings"], expected, strict=True):
        handle = row["handleComparison"]
        displacement = sub(handle["toward"]["A"], handle["from"]["A"])
        change = dot(displacement, wedging["normalA"])
        near(change, handle["signedNormalChange"])
        near(change, target)
        signed_changes.append(change)
    handle_report.append({"degrees": readings[0]["handleComparison"]["degrees"], "XT_YT": signed_changes})
assert all(not hit["finiteInterior"] for pair in rest["preparedBinding"] for hit in pair["sectionTests"])

lawful = source("priv/grounding/twentieth/lawful-relationings.json")
fittings = lawful["piece"]["fittings"]
eye, eye_tip = fittings["human-bearing"][0]
light, light_tip = fittings["main-projection"][0]
projection = []
for index, pair in enumerate(rest["preparedBinding"]):
    segment = [pair[key]["A"] for key in ("from", "toward")]
    for wedging in rest["wedgings"]:
        corners = [p["A"] for p in wedging["comparison"]]
        normal = wedging["normalA"]
        near(math.hypot(*normal), 1)
        trials = {"native_parallel_eye": trace(segment, corners, normal, direction=unit(sub(eye_tip, eye))),
                   "native_parallel_projector": trace(segment, corners, normal, direction=unit(sub(light_tip, light))),
                   "central_projector": trace(segment, corners, normal, origin=light)}
        projection.append({"segment": index, "side": wedging["office"], "trials": trials})

# Deliberate analytic controls isolate clipping from native assemblage.
triangle = [[0, 0, 1], [1, 0, 1], [0, 1, 1]]
assert trace([[.2, .2, 0], [.3, .3, 0]], triangle, [0, 0, 1], direction=[0, 0, 1])["open_source_interval"] == [0, 1]
assert trace([[.2, .2, 0], [.3, .3, 0]], triangle, [0, 0, 1], direction=[0, 0, -1])["open_source_interval"] is None
assert trace([[.2, 0, 0], [.3, 0, 0]], triangle, [0, 0, 1], direction=[0, 0, 1])["open_source_interval"] is None
assert trace([[2, 2, 0], [3, 3, 0]], triangle, [0, 0, 1], direction=[0, 0, 1])["open_source_interval"] is None
assert trace([[.2, .2, 0], [.3, .3, 0]], triangle, [0, 0, 1], direction=[1, 0, 0])["disposition"] == "parallel or grazing"
assert trace([[.4, .4, 2], [.6, .6, 2]], triangle, [0, 0, 1], origin=[0, 0, 0])["open_source_interval"] == [0, 1]

# Candidate transverse census using the native radii and height. Phase zero is
# chosen for this comparison in World A +X. Operational phase remains open.
base, top = [native_stock["oneBearing"][key]["A"] for key in ("from", "toward")]


def vertex(radius, phase, axis):
    return add(axis, [radius * math.cos(phase), 0, radius * math.sin(phase)])


sectors = []
for sector in range(8):
    start, end = sector * math.tau / 8, (sector + 1) * math.tau / 8
    facets = []
    for i in (2 * sector, 2 * sector + 1):
        p, q = i * math.tau / n, (i + 1) * math.tau / n
        radial = [math.cos((p + q) / 2), 0, math.sin((p + q) / 2)]
        facets.append({
            "comparison_face": i,
            "source": "CoBuilding.seat_bearing/0 · cb:pivot-one · comparison facet",
            "angular_bounds_degrees": [math.degrees(p), math.degrees(q)],
            "reciprocal_chart": "reversed edge order on the same four corners; same face normal",
            "outer_bounds_A": [vertex(ro, p, base), vertex(ro, q, base), vertex(ro, q, top), vertex(ro, p, top)],
            "inner_bounds_A": [vertex(ri, p, base), vertex(ri, q, base), vertex(ri, q, top), vertex(ri, p, top)],
            "outer_normal_A": radial,
            "bore_facing_normal_A": scale(radial, -1),
            "preceding_face": (i - 1) % n,
            "succeeding_face": (i + 1) % n,
        })
    for u in (0, .25, .5, 1):
        near(u, 1 - (1 - u))
        near(start + u * (end - start), end - (1 - u) * (end - start))
    sectors.append({"id": sector, "phase_degrees": [math.degrees(start), math.degrees(end)],
                    "adjacent": [(sector - 1) % 8, (sector + 1) % 8], "facets": facets,
                    "reciprocal": "u → 1−u within the same registered interval"})

historic = source(atlas + "gobs-twenty-eighth-originating-standing.json")
landmarks = historic["charts"]["A"]["landmarks"]
responsive = source("priv/grounding/eighteenth/responsive-registration.json")
door = responsive["doors"][0]
# Same sightline first and threshold, using an explicitly addressed Door.
for i in range(3):
    near(lerp(eye, door["threshold"], .5)[i], door["first"][i])
pointer = responsive["pointer"]
near(math.dist(pointer["from"], pointer["point"]), pointer["extent"])
fixed_sections = [{"index": s, "quartet": [[-2, -2, s], [2, -2, s], [2, 2, s], [-2, 2, s]]} for s in range(5)]
assert all(math.dist(p["quartet"][0], p["quartet"][1]) == 4 for p in fixed_sections)
angles = [math.degrees(math.atan2(x, 2)) for x in (-1, 0, 1)]

print(json.dumps({
    "native_revision": NATIVE,
    "raw_stock_A": {"pan": pan, "back": back, "axle": axle},
    "support": {"strip": strip, "strip_area": math.prod(strip), "bearing": native_stock["oneBearing"],
                "one_two_edge_trial": native_stock["panRearEdge"], "held_sacrum": rest["sacrum"],
                "anatomical_hips": rest["hips"], "comparison_normals": [w["normalA"] for w in rest["wedgings"]]},
    "handle_comparisons": handle_report,
    "direct_binding_count": 0,
    "projection_trials": projection,
    "wharf_geometric_comparison": {"phase_zero": "comparison World A +X", "sectors": sectors},
    "approach": {"constitutional_over_up": [[0, 8], [8, 0]], "comparison_exchange": "(o,u) → (u,o)",
                 "door_one_threshold_and_reference": [door["threshold"], door["first"]],
                 "seated_support_A": landmarks["seatedSupport"], "far_door_threshold_A": landmarks["eighthThreshold"],
                 "historical_approach_axis": historic["human"]["axis"]},
    "fixed_section_chart_template": fixed_sections,
    "pointing_extent": pointer["extent"],
    "tamping": {"two_depth_corner_angles_degrees": angles, "box_bounds": [[-1, -1, 0], [1, 1, 2]],
                "native_cross_A": landmarks["crossing"], "registered_target_qualification": "local box comparison"},
}, indent=2, ensure_ascii=False))
