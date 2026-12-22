"""Reproduce detached CR-166 sections from the native read and public synthetic archive."""
import argparse
import json
import re
from math import acos, cos, dist, radians, sin, sqrt
from pathlib import Path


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
    i, j, k = b
    return [y*k - z*j, z*i - x*k, x*j - y*i]


def norm(a):
    return sqrt(dot(a, a))


def unit(a):
    return scale(a, 1 / norm(a))


def transverse(v, axis):
    return sub(v, scale(axis, dot(axis, v)))


def bend(points):
    a, b, c = points
    ab, bc, ac = sub(b, a), sub(c, b), sub(c, a)
    return {
        "length": norm(ac), "developed": norm(ab) + norm(bc),
        "turnRadians": acos(max(-1, min(1, dot(unit(ab), unit(bc))))),
        "bendVector": scale(cross(ab, bc), 2 / (norm(ab) * norm(bc) * norm(ac))),
        "sagitta": norm(transverse(ab, unit(ac))),
    }


def closest_to_road(point, road):
    def segment(a, b):
        delta = sub(b, a)
        t = max(0, min(1, dot(sub(point, a), delta) / dot(delta, delta)))
        return dist(point, add(a, scale(delta, t))), t

    return min((distance, i, t) for i, (a, b) in enumerate(zip(road, road[1:]))
               for distance, t in [segment(a, b)])


def cut(eye, point, corners):
    a, b, _, d = corners
    u, v = sub(b, a), sub(d, a)
    normal = unit(cross(u, v))
    ray = sub(point, eye)
    den = dot(ray, normal)
    if abs(den) < 1e-12:
        return {"state": "parallel or coincident", "parameter": None, "uv": None}
    t = dot(sub(a, eye), normal) / den
    hit = add(eye, scale(ray, t))
    x = dot(sub(hit, a), unit(u))
    y = dot(sub(hit, a), unit(v))
    margin = min(x, y, norm(u)-x, norm(v)-y)
    return {"point": hit, "uv": [x, y], "parameter": t, "margin": margin,
            "finiteForwardRay": t >= 0 and margin >= 0,
            "between": 0 <= t <= 1}


def collection(native, archive):
    origin, ex, ey, ez = native["chart_B_probe"]
    bx, by, bz = [sub(axis, origin) for axis in (ex, ey, ez)]

    def in_b(point):
        x, y, z = point
        return add(origin, add(scale(bx, x), add(scale(by, y), scale(bz, z))))

    def in_a(point):
        return [dot(sub(point, origin), axis) for axis in (bx, by, bz)]

    workshop = native["workshop"]
    r = workshop["specimen"]
    section = workshop["matched_section"]
    source = workshop["comparison"]["source_line"]
    assert source["points"] == workshop["comparison"]["cob_course"]["points"]
    toes_r = [toe["point"] for toe in r["toes"]]
    assert toes_r == r["wedge"]["hinge"]["endpoints"]
    loop = r["loop"]["points"]
    loop_center = scale([sum(coords) for coords in zip(*loop[:-1])], 1 / (len(loop)-1))
    rail = workshop["comparison"]["guide_rail"][2]
    r_bend = bend([workshop["toe_sections"][0]["point"], section["point"],
                   workshop["toe_sections"][1]["point"]])
    r_axis = unit(sub(toes_r[1], toes_r[0]))
    r_bend["signedAboutAcross"] = dot(r_bend["bendVector"], section["across"])

    transform = workshop["transformations"]
    assert len({row["source_hash"] for row in transform}) == 1
    assert transform[0]["material_pose"] == transform[1]["material_pose"] == transform[3]["material_pose"]
    assert transform[1]["Regarding"] != transform[0]["Regarding"]
    assert transform[4]["material_pose"] != transform[0]["material_pose"]
    assert transform[6]["material_pose"] == transform[0]["material_pose"]
    assert {tuple(t["allocation"]["measure"]) for t in transform} == {(1, 1, 1)}

    replay = archive["fresh_synthetic_restep"]
    rows = next(phase["addressRows"] for phase in replay["phases"] if "addressRows" in phase)
    occurrence = rows[0]
    assert len(rows) == 31 and sum(row["position"] is None for row in rows) == 30
    assert occurrence["glyph"] == "A" and occurrence["position"] == replay["acquired_head"]["point"]
    assert occurrence["transverse_letter_orientation"] is None
    other = next(row for row in archive["elected_regarding"]["retained"] if row["marks"] == 17)
    road = replay["road"]["geometry"]["forward"]
    leading, middle, trailing = road[1:4]
    axis = unit(sub(trailing, leading))
    guide_offset = scale(unit(transverse([0, 1, 0], axis)), .25)
    guide = add(middle, guide_offset)
    material = [leading, middle, trailing, guide]
    rolled_guide = add(leading, add(
        scale(axis, dot(sub(guide, leading), axis)),
        add(scale(transverse(sub(guide, leading), axis), cos(radians(30))),
            scale(cross(axis, sub(guide, leading)), sin(radians(30))))))
    reflected = sub(middle, scale(transverse(sub(middle, leading), axis), 2))
    candidate_bend = bend(material[:3])
    reversed_bend = bend([leading, reflected, trailing])
    assert dist(candidate_bend["bendVector"], scale(reversed_bend["bendVector"], -1)) < 1e-12

    head = replay["acquired_head"]
    alongside, filed_tip = native["scene"]["bodily-cob"]["registration"]["relation"]["interval"]
    stage_data = [
        ("Before", alongside),
        ("Trace and compare", head["point"]),
        ("COB departs", road[-1]),
        ("Return alongside", alongside),
    ]
    stages = [{"label": label, "cob": {"A": cob, "B": in_b(cob)},
               "material": {"A": material, "B": [in_b(p) for p in material]},
               "eyeFixed": True, "currentTurnChanged": False}
              for label, cob in stage_data]
    assert stages[0]["cob"] == stages[-1]["cob"]
    assert all(row["material"] == stages[0]["material"] for row in stages)

    eye = native["perch"]["groundward"]["eye"]
    surfaces = {"Glass": native["ordinary_glass"]["glass"]["face"],
                "NINTH": native["perch"]["readable"]["corners"],
                "Archived receiver": replay["acquired_receiver"]["corners"]}
    projections = {}
    for label, corners in surfaces.items():
        hits = [cut(eye, p, corners) for p in material]
        a, b, c = [row["uv"] for row in hits[:3]]
        uv_axis = unit(sub(c, a))
        uv_chord = sub(b, a)
        changed_eye = [cut(add(eye, [.10, 0, 0]), p, corners) for p in material]
        b_hits = [cut(in_b(eye), in_b(p), [in_b(q) for q in corners]) for p in material]
        assert max(dist(result["uv"], br["uv"]) for result, br in zip(hits, b_hits)) < 1e-11
        projections[label] = {
            "corners": corners, "fixedEye": hits, "flatChordSagitta": 0,
            "projectedMiddleSignedOffChord": uv_axis[0] * uv_chord[1] - uv_axis[1] * uv_chord[0],
            "shiftedEyeComparison": changed_eye,
        }
    five = native["five"]["point"]
    table = native["five"]["table"]["center"]
    elevator = native["helix"]
    station = elevator["stations"][5]
    helix_bend = bend([row["point"] for row in elevator["stations"][4:7]])
    approach = sub(five, alongside)
    approach_tangent = unit(approach)
    table_tangent = unit(sub(five, table))
    stock = native["five"]["table"]
    stock_cuts = {}
    for role, start in (("filed COB", alongside), ("Table center", table)):
        leg = sub(five, start)
        t = (stock["top"] - start[1]) / leg[1]
        p = add(start, scale(leg, t))
        radius = dist([p[0], p[2]], [table[0], table[2]])
        stock_cuts[role] = {"point": p, "parameter": t, "radialDistance": radius,
                            "radialMargin": min(stock["radius"] - radius, radius - stock["bore"]),
                            "withinLeg": 0 <= t <= 1}
    residual = max(dist(in_a(in_b(p)), p) for p in
                   [*material, *road, five, table, alongside, station["point"], eye])
    return {
        "build": native["build"], "geometryRevision": native["geometry_revision"],
        "nativeMaterialTurn": native["material_turn"],
        "workshop": {"id": r["id"], "source": source["id"],
                     "orderedToeAddresses": [t["address"] for t in r["toes"]],
                     "toeFrames": workshop["toe_sections"], "centerFrame": section,
                     "flatFrame": workshop["flat_section"], "toePoints": toes_r,
                     "toeSolidBounds": [[min(axis), max(axis)] for axis in zip(*r["toes"][0]["solid"]["vertices"])],
                     "loop": loop, "loopCenter": loop_center, "guideRail": rail,
                     "loopToRailResidual": dist(loop_center, rail),
                     "loopOffToeAxis": norm(transverse(sub(loop_center, toes_r[0]), r_axis)),
                     "wedgeHinge": r["wedge"]["hinge"], "sourceBend": r_bend,
                     "toeCenterToSourceFrame": [dist(p, frame["point"]) for p, frame in
                                                zip(toes_r, workshop["toe_sections"])],
                     "materialPoseComparisons": [{k: row[k] for k in ("Regarding", "Door", "material_pose")} for row in transform],
                     "unitROrigin": transform[0]["source_identity"],
                     "unitPuffRefusal": workshop["puff_refusal"]},
        "retained": {"file": replay["file"], "term": replay["term"],
                     "address": occurrence, "otherSlots": rows[1:],
                     "independent17": {"marks": other["marks"], "term": other.get("term")},
                     "road": replay["road"]["geometry"], "head": head,
                     "headToTrialLeading": dist(head["point"], leading),
                     "headToRoad": closest_to_road(head["point"], road),
                     "hold": "No same-occurrence ordered Toe pair, Doll transform, or carried signed guide.",
                     "candidateSamples": [1, 2, 3], "candidateGuide": guide,
                     "bend": candidate_bend, "stages": stages,
                     "controls": {"missingToe": "orientation underdetermined",
                                  "swappedToeMaxError": dist(leading, trailing),
                                  "unkeyedRollToeError": 0, "unkeyedRollGuideShift": dist(guide, rolled_guide),
                                  "reflectedMiddle": reflected, "reflectedBend": reversed_bend,
                                  "mismatchedAddressRefused": rows[1]["identity"] != occurrence["identity"],
                                  "detachedCOBReturnResidual": dist(stages[-1]["cob"]["A"], stages[0]["cob"]["A"]) }},
        "optics": {"eye": eye, "sections": projections, "nativeDollMiss": native["ordinary_doll_miss"],
                   "eyePivot": "Fixed origin and target define the same world ray; the camera chart can change separately."},
        "wharf": {"signed": {"A": [alongside, five], "B": [in_b(alongside), in_b(five)]},
                  "approachDirectionA": approach_tangent, "length": norm(approach),
                  "table": table, "tableToFive": sub(five, table),
                  "tableToFiveDot": dot(approach_tangent, table_tangent),
                  "tableTopComparison": stock_cuts,
                  "filedFifth": native["filed_five"], "filedPointing": [alongside, filed_tip],
                  "preparedOrdinal5": station, "ordinal5ToFive": dist(station["point"], five),
                  "preparedHelixBend": helix_bend, "helixSource": elevator["source"],
                  "gaugeStationBinding": elevator["gauge_station_binding"], "opening": elevator["opening"],
                  "standing": "Detached comparison of a filed COB center and purchasing FIVE.",
                  "firstUnbound": "Same Hailing identity → finite FIVE support/oriented outline → elected Pocketing approach.",
                  "permission": "Guarded by existing owner-local saved TWO, elected Facing and source scope."},
        "a_b_a_max": residual,
    }


def drawing(data):
    panes = [
        ("Workshop R · Toe and supporting loop",
         [data["workshop"]["toePoints"], data["workshop"]["loop"]], (2, 1)),
        ("Archived A · detached Road and ordered samples",
         [data["retained"]["road"]["forward"], data["retained"]["stages"][0]["material"]["A"][:3]], (0, 2)),
        ("Wharf · OVER ACROSS toward purchasing FIVE",
         [data["wharf"]["signed"]["A"], data["wharf"]["filedPointing"],
          [data["wharf"]["preparedOrdinal5"]["point"]]], (0, 2)),
    ]
    parts = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1110 298" role="img" aria-labelledby="title">',
             '<title id="title">CR-166 signed sections in native chart A</title>',
             '<rect width="1110" height="298" fill="#f2eee5"/>',
             '<style>text{font:14px system-ui;fill:#202720} .panel{fill:#fffdf7;stroke:#a8aa99}</style>']
    for i, (name, lines, axes) in enumerate(panes):
        left = 10 + 368 * i
        x, y = axes
        points = [p for line in lines for p in line]
        low_x, low_y = min(p[x] for p in points), min(p[y] for p in points)
        high_x, high_y = max(p[x] for p in points), max(p[y] for p in points)
        factor = min(297 / (high_x-low_x), 155 / (high_y-low_y))
        parts.extend([f'<rect class="panel" x="{left}" y="10" width="354" height="278" rx="10"/>',
                      f'<text x="{left+15}" y="36">{name}</text>'])
        for line, color in zip(lines, ("#276756", "#a74628", "#575498")):
            mapped = [(left+28 + (p[x]-low_x)*factor, 225 - (p[y]-low_y)*factor) for p in line]
            coords = " ".join(f"{a:.2f},{b:.2f}" for a, b in mapped)
            parts.append(f'<polyline points="{coords}" fill="none" stroke="{color}" stroke-width="3"/>')
            for a, b in (mapped if len(mapped) < 10 else mapped[::8]):
                parts.append(f'<circle cx="{a:.2f}" cy="{b:.2f}" r="4" fill="{color}"/>')
        labels = ("z →   y ↑ · Toe chord / guide loop", "x →   z ↑ · Road / trial toe samples",
                  "x →   z ↑ · FIVE / pointing / helix ordinal 5")
        parts.append(f'<text x="{left+15}" y="265">{labels[i]}</text>')
    return "\n".join([*parts, '</svg>', ''])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("native", type=Path)
    parser.add_argument("archive", type=Path)
    parser.add_argument("--out", type=Path, default=Path(__file__).parent)
    args = parser.parse_args()
    data = collection(json.loads(args.native.read_text()), json.loads(args.archive.read_text()))
    args.out.mkdir(parents=True, exist_ok=True)
    (args.out / "evidence.json").write_text(json.dumps(data, indent=2, sort_keys=True) + "\n")
    (args.out / "sections.svg").write_text(drawing(data))
    embedded = json.dumps({"stages": data["retained"]["stages"], "optics": data["optics"],
                           "wharf": data["wharf"]}, separators=(",", ":")).replace("<", "〈")
    template = Path(__file__).with_name("readout.html").read_text()
    pattern = r'(<script type="application/json" id="evidence">).*?(</script>)'
    readout, matches = re.subn(pattern, lambda m: m[1] + embedded + m[2], template, flags=re.S)
    assert matches == 1
    (args.out / "readout.html").write_text(readout)


if __name__ == "__main__":
    main()
