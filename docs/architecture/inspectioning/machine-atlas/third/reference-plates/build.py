"""Reproduce the static PRETEND registration and bounded SEAM comparison."""
from math import dist, sqrt
from pathlib import Path
import json
import runpy

HERE = Path(__file__).resolve().parent
THIRD = HERE.parent
BASE = runpy.run_path(str(THIRD / "ninth-plates/build.py"))
Plate, WORLD, JOINTS = (BASE[key] for key in ("Plate", "WORLD", "JOINTS"))
NATIVE, HELD, TRIAL, STOP, MUTED = (
    BASE[key] for key in ("NATIVE", "HELD", "TRIAL", "STOP", "MUTED")
)


def subtract(a, b):
    return [p - q for p, q in zip(a, b)]


def dot(a, b):
    return sum(p * q for p, q in zip(a, b))


def cross(a, b):
    x, y, z = a
    u, v, w = b
    return [y * w - z * v, z * u - x * w, x * v - y * u]


def unit(a):
    return [v / sqrt(dot(a, a)) for v in a]


def frame(origin, axes, point):
    local = [dot(subtract(point, origin), axis) for axis in axes]
    reconstructed = [
        v + sum(offset * axis[i] for offset, axis in zip(local, axes))
        for i, v in enumerate(origin)
    ]
    error = dist(reconstructed, point)
    assert error < 1e-12 and dist(cross(*axes[:2]), axes[2]) < 1e-12
    return {"origin": origin, "axes": axes, "local": local, "inverseError": error}


def bearing(origin, target, point):
    forward = unit(subtract(target, origin))
    right = unit(cross([0, 1, 0], forward))
    return frame(origin, [right, cross(forward, right), forward], point)


def at_z(a, b, z):
    t = (z - a[2]) / (b[2] - a[2])
    return [p + t * (q - p) for p, q in zip(a, b)]


def hits(a, b, bounds):
    """Finite segment against the native axis-aligned solid envelope."""
    lo, hi = 0.0, 1.0
    for p, q, lower, upper in zip(a, b, *bounds):
        if p == q:
            if p < lower or p > upper:
                return False
            continue
        enter, exit_ = sorted(((lower - p) / (q - p), (upper - p) / (q - p)))
        lo, hi = max(lo, enter), min(hi, exit_)
    return lo <= hi


def length(points):
    return sum(dist(a, b) for a, b in zip(points, points[1:]))


def plate(data):
    p = Plate("A", "One Holly Tree through three reference offices",
              "PRETEND coordinates in the retained World · Groundward plan and signed readback")
    p.panel(40, 130, 575, 488, "XZ plan · +Z toward Field-side")
    p.panel(633, 130, 447, 488, "The same appointed root and crown")

    def plan(v):
        return (76 + 60 * (v[0] - .5), 569 - 46 * (v[2] + 6.5))

    outline = [[.5, 0, -6.5], [8.5, 0, -6.5], [8.5, 0, 1.5], [.5, 0, 1.5]]
    p.shape(plan, outline, MUTED)
    p.line([plan(v) for v in data["rearXT"]], HELD, width=4)
    p.text(82, 590, "Rear XT · full EIGHT, ZERO lower edge", HELD, 13)
    p.line([plan([x, 0, -1]) for x in (1.8, 4.2)], NATIVE, width=7)
    p.text(84, 304, "Native monitor", NATIVE, 13)
    p.line([plan([x, 0, -.2]) for x in (.5, 8.5)], MUTED, dash=True, width=1)
    p.text(82, 267, "Field-side", MUTED, 13)
    optics = data["holly"]
    crown = optics["crown"]
    eye = WORLD["eye"]
    mobile = optics["alternateMobile"]["origin"]
    camera = data["central"]["origin"]
    table = data["tableTHREE"]
    p.line([plan(eye), plan(crown)], STOP, dash=True, arrow=True)
    p.line([plan(mobile), plan(crown)], TRIAL, arrow=True)
    p.line([plan(camera), plan(table), plan(at_z(camera, table, -1.25))], HELD, dash=True, arrow=True)
    for point, label, color, dx, dy in (
        (crown, "Tree", TRIAL, 10, -10),
        (eye, "Seat / Eye", NATIVE, -79, 19),
        (mobile, "Alternate mobile", TRIAL, -21, 24),
        (camera, "EIGHT center", HELD, -20, 24),
        (table, "Table THREE", HELD, -9, -20),
    ):
        x, y = plan(point)
        p.dot((x, y), color, 5)
        p.text(x + dx, y + dy, label, color, 13)
    for y, title, lines, color in (
        (192, "Groundward · Y = 0", ("Root (3, 0, −.2)", "Local (+X, +Z, −Y) from the rear XT midpoint"), NATIVE),
        (273, "Field-side · z = −.2", ("Crown remains 2.05 extents above the root.", "Local (+X, +Y, +Z) at the root"), TRIAL),
        (354, "Projectioning Crossing", ("EIGHT center (4.5, 4, −2.5) → Table (6, 3, −2)", "Extended axis meets z = −1 outside monitor stock."), HELD),
        (435, "Optical negative and alternate", ("The seated Eye ray to the crown hits opaque stock.", "The alternate clears the checked monitor and Glass."), STOP),
        (516, "Retained appointment", ("One illustrative source address and WEDGING.", "A changed Regarding leaves the root and receipt fixed."), HELD),
    ):
        p.text(653, y, title, color, 16, bold=True)
        for i, line in enumerate(lines, 1):
            p.text(653, y + i * 20, line, size=13)
    p.footer("Plan suppresses height. Intersections were tested with native 3D bounds. The central axis is clipped to this plan.",
             "The trial supplies reversible coordinates and selected-stock negatives. Physical camera pose, scale and field coverage remain YELLOW.")
    (HERE / "a-groundward-field-and-crossing.svg").write_text("\n".join(p.parts + ["</g></svg>", ""]))


def main():
    lo, hi = WORLD["eight"]
    center = [(a + b) / 2 for a, b in zip(lo, hi)]
    source = json.loads((THIRD / "measurements.json").read_text())
    table = source["table"]
    zero, foot, seat = WORLD["fixed"]["zero_one"]
    monitor = WORLD["stock"]["cb:monitor"]["bounds"]
    glass = WORLD["stock"]["cb:glass"]["bounds"]
    root, crown = [3, 0, -.2], [3, 2.05, -.2]
    alternate = [7.4, 1.7, -2.8]
    eye = WORLD["eye"]
    field_eye = [3, 1.7, .4]
    seam_string = JOINTS["seam"]["string"]
    i = next(i for i, (a, b) in enumerate(zip(seam_string, seam_string[1:])) if a[2] < -1 < b[2])
    split = at_z(seam_string[i], seam_string[i + 1], -1)
    below = length([*seam_string[:i + 1], split])
    across = length([split, *seam_string[i + 1:]])
    assert abs(below + across - length(seam_string)) < 1e-12
    assert hits(eye, crown, monitor) and hits(eye, crown, glass)
    assert not hits(alternate, crown, monitor) and not hits(alternate, crown, glass)
    assert not hits(field_eye, crown, monitor) and not hits(field_eye, crown, glass)
    axis_at_monitor = at_z(center, table, -1)
    assert axis_at_monitor[0] > monitor[1][0]
    rail = json.loads((THIRD / "rail-source.json").read_text())
    s0, s40, send = (rail["samples"][i] for i in (0, 40, -1))
    seventh = WORLD["seventh"][0]["points"]
    shaped = [[x, y + dy, z] for (x, y, z), dy in zip(seventh, (0, .0375, .05, .0375, 0))]
    assert shaped[0] == seventh[0] and shaped[-1] == seventh[-1]
    assert [dist(zero, foot), dist(foot, seat)] == [1, 1]
    data = {
        "world": WORLD["world"], "frozenPose": WORLD["frozen"],
        "eight": WORLD["eight"], "six": WORLD["six"],
        "zeroFootSeatEye": [zero, foot, seat, eye], "post": WORLD["fixed"]["post"],
        "rearXT": [[lo[0], 0, lo[2]], [hi[0], 0, lo[2]]],
        "rearXTTrialLeftToRight": "+World X",
        "tableTHREE": table, "monitorBounds": monitor, "glassBounds": glass,
        "central": bearing(center, table, root),
        "centralAxisAtMonitor": axis_at_monitor,
        "holly": {
            "id": "PRETEND/holly-tree", "revision": "static-1", "root": root, "crown": crown,
            "groundward": frame([center[0], 0, lo[2]], [[1, 0, 0], [0, 0, 1], [0, -1, 0]], root),
            "fieldSide": frame(root, [[1, 0, 0], [0, 1, 0], [0, 0, 1]], crown),
            "seatedMobile": bearing(eye, crown, crown),
            "alternateMobile": bearing(alternate, crown, crown),
            "fieldSideDirectTrial": bearing(field_eye, crown, crown),
            "seatedNearFace": at_z(eye, crown, monitor[0][2]),
            "alternateNearFace": at_z(alternate, crown, monitor[0][2]),
            "seatHitsMonitorAndGlass": True, "alternateClearsMonitorAndGlass": True,
            "fittedPhysicalCamera": None, "physicalScale": None,
        },
        "accountComparisons": {
            "seam": {"address": "joints-witness.json:seam.string", "point": split,
                     "before": below, "after": across, "total": below + across},
            "cupFixture": {key: source["assembly"][key] for key in ("hookBudget", "hookAllocation")},
            "rail": {"revision": rail["revision"], "samples": len(rail["samples"]),
                     "start": s0["id"], "selected": s40["id"], "end": send["id"],
                     "selectedPoint": s40["point"], "prefix": s40["distance"],
                     "remaining": send["distance"] - s40["distance"], "developed": send["distance"]},
            "seventh": {"id": WORLD["seventh"][0]["id"], "stations": [24, 28],
                        "native": length(seventh), "endFixedTrial": length(shaped),
                        "delta": length(shaped) - length(seventh)},
            "actualInitialIssuedString": None, "actualAvailableChain": None,
        },
    }
    plate(data)
    (HERE / "measurements.json").write_text(json.dumps(data, indent=2) + "\n")


if __name__ == "__main__":
    main()
