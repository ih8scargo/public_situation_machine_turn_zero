"""Coordinates for the first un-sealed joints Inspectioning, in the retained World frame."""
from math import acos, atan2, degrees, dist, hypot

from reinspection import dot, sub, unit


def segment_length(points):
    return sum(dist(a, b) for a, b in zip(points, points[1:]))


def bearing(points):
    delta = sub(points[-1], points[0])
    x, y, z = delta
    return {"direction": unit(delta), "length": hypot(x, y, z),
            "azimuth": degrees(atan2(x, z)), "elevation": degrees(atan2(y, hypot(x, z)))}


def intersect_z(points, z):
    start, end = points
    t = (z - start[2]) / (end[2] - start[2])
    assert 0 <= t <= 1
    return [a + (b - a) * t for a, b in zip(start, end)]


def face_at_z(bounds, z):
    (x, y, _), (X, Y, _) = bounds
    return [[a, b, z] for a, b in ((x, y), (X, y), (X, Y), (x, Y))]


def build_joints(world, data, mixing):
    recovery = data["reinspection"]
    staging, optics = recovery["staging"], recovery["aperture"]
    stock = {key: part["bounds"] for key, part in world["stock"].items()}
    lo, hi = stock["cb:square-axle"]
    edge = [(lo[0] + hi[0]) / 2, hi[1], lo[2]]
    approach = [edge[0] + .37, edge[1] - .43, edge[2] - .59]
    inherited = [mixing["r58"]["shared"][key] for key in ("from", "toward")]
    old_crossing = intersect_z(inherited, lo[2])
    assert old_crossing[0] > hi[0]
    assert approach[2] < lo[2] and approach[1] < hi[1]

    portal = staging["portal"]
    width, cubical = staging["reservationPortalWidth"], staging["cageSide"]
    pan_lo, pan_hi = stock["cb:seat"]
    cube = [[a - cubical / 2 for a in edge], [a + cubical / 2 for a in edge]]
    overlap = [[max(a, b) for a, b in zip(cube[0], pan_lo)],
               [min(a, b) for a, b in zip(cube[1], pan_hi)]]
    assert all(a < b for a, b in zip(*overlap))
    portal_box = [[portal[0] - width / 2, portal[1] - .16, portal[2] - width / 2],
                  [portal[0] + width / 2, portal[1] + .16, portal[2] + width / 2]]

    midpoint = (world["eight"][0][2] + world["eight"][1][2]) / 2
    monitor = stock["cb:monitor"]
    faces = [monitor[0][2], monitor[1][2]]
    gap = sum(faces) / 2 - midpoint
    assert gap == 1.5
    seams = [
        {"label": "Shell · FOUR + FOUR", "z": midpoint,
         "outline": face_at_z(world["eight"], midpoint)},
        {"label": "Native monitor · near face", "z": faces[0],
         "outline": face_at_z(monitor, faces[0])},
    ]
    for seam in seams:
        seam["axleHit"] = intersect_z([optics["axle"][0], optics["axle"][-1]], seam["z"])

    passage = staging["passage"]
    bends = [degrees(acos(max(-1, min(1, dot(unit(sub(b, a)), unit(sub(c, b)))))))
             for a, b, c in zip(passage, passage[1:], passage[2:])][:2]
    floor = mixing["floor"]["inlet_trial"]
    needle = data["assembly"]["needle"]
    inkwell = mixing["collar"]["pointing_trial"]["terminal"]
    axis = unit(sub(inkwell, needle[0]))
    aimed = [needle[0], [a + b * dist(*needle) for a, b in zip(needle[0], axis)]]
    return {
        "authority": "Regarding only. All new trials remain YELLOW.",
        "world": world["world"], "six": world["rigid_six"], "frozen": world["frozen"],
        "stock": stock, "stockRevisions": {key: part["revision"] for key, part in world["stock"].items()},
        "eight": world["eight"], "sixBounds": world["six"], "seventh": world["seventh"],
        "eighthFaces": [facet["face"] for facet in world["facets"]],
        "seat": data["seat"], "eye": world["eye"], "post": world["fixed"]["post"],
        "seam": {"gap": gap, "references": seams, "chartZ": [midpoint - z for z in faces],
                 "axle": optics["axle"], "ray": [world["eye"], optics["sections"][0]["center"]],
                 "string": optics["string"],
                 "nearLength": optics["nearLength"], "farLength": optics["farLength"],
                 "monitorHit": optics["existingMonitorHit"]},
        "mix": {"sectionFrames": mixing["r58"]["section_frames"],
                "developed": mixing["r58"]["union"],
                "shared": inherited, "basin": mixing["basin"]["envelope"], "course": passage,
                "trialLength": segment_length(passage), "bends": bends,
                "bag": {"bounds": [[2.21, .56, -3.26], [2.49, .90, -2.90]],
                        "ports": [[2.36, .76, -3.23], [2.36, .82, -2.94]]},
                "basinHits": mixing["r58"]["cells_with_face_contact_on_survey_box"],
                "onwardLowY": mixing["r58"]["onward_low_y"]},
        "axle": {"route": [approach, edge, portal, [portal[0], portal[1] + .21, portal[2]]],
                 "bearing": bearing([approach, edge]),
                 "edge": [[lo[0], hi[1], lo[2]], [hi[0], hi[1], lo[2]]],
                 "crossing": old_crossing, "cubeAtRise": cube, "panOverlap": overlap,
                 "portal": portal_box, "clearance": (width - cubical) / 2,
                 "cushion": staging["cushion"]},
        "exchange": {"floor": world["gallery"][0], "door": world["gallery"][1],
                     "longhouse": world["gallery"][3], "gauge": floor,
                     "rim": mixing["floor"]["rim_center"]},
        "needle": {"retained": needle, "aimed": aimed, "retainedBearing": bearing(needle),
                   "aimedBearing": bearing(aimed), "inkwell": inkwell,
                   "wheel": data["assembly"]["wheel"], "wheelAxis": data["assembly"]["wheelTrialAxis"],
                   "radius": data["assembly"]["needleRadius"], "regarding": mixing["collar"]["pointing_trial"],
                   "harbor": staging["harbor"][-1], "tableContact": staging["plateContact"],
                   "hubOffset": data["assembly"]["needleDistanceOffHubAxis"],
                   "gimbal": staging["gimbal"]},
    }
