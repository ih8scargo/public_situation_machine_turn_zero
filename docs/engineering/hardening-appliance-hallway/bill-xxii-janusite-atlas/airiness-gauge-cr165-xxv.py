"""Recover CR-165 A04 and seated geometry from the native and historical reads."""
import argparse
import json
from math import atan2, cos, degrees, dist, radians, sin, sqrt
from pathlib import Path

TOLERANCE = 1e-9
CENTRE = (6, 3.02, -2)
RADII = {4: 1, 6: 1.5, 8: 2}


def sub(a, b):
    return tuple(x - y for x, y in zip(a, b, strict=True))


def add(a, b):
    return tuple(x + y for x, y in zip(a, b, strict=True))


def times(v, scalar):
    return tuple(x * scalar for x in v)


def dot(a, b):
    return sum(x * y for x, y in zip(a, b, strict=True))


def unit(v):
    return times(v, 1 / sqrt(dot(v, v)))


def chart_b(p):
    x, y, z = p
    return x + 3, z + 5.02, 0.4 - y


def from_b(p):
    x, y, z = p
    return x - 3, 0.4 - z, y - 5.02


def rotate_x(p, phase):
    x, y, z = p
    angle = radians(phase)
    return x, cos(angle) * y - sin(angle) * z, sin(angle) * y + cos(angle) * z


def project(source, phase):
    _, y, z = source
    return add(CENTRE, rotate_x((z, 0, -y), phase))


def recover(point, reference, phase, chart):
    if chart == "B":
        point, reference = from_b(point), from_b(reference)
    ref = rotate_x(sub(reference, CENTRE), -phase)
    sample = rotate_x(sub(point, CENTRE), -phase)
    angle = degrees(atan2(-ref[2], ref[0]))
    address = round(angle / 3.75)
    if not 0 <= address <= 24:
        raise ValueError("outside the A04 arc")
    expected_angle = radians(3.75 * address)
    radial = cos(expected_angle), 0, -sin(expected_angle)
    if dist(ref, times(radial, 1.5)) > TOLERANCE:
        raise ValueError("reference disagrees with the address or the phase")
    radius = dot(radial, sample)
    bearing = min(RADII, key=lambda key: abs(RADII[key] - radius))
    if dist(sample, times(radial, RADII[bearing])) > TOLERANCE:
        raise ValueError("point disagrees with the signed A04 radial section")
    delta = dot(radial, sub(sample, ref))
    return address, bearing, delta, (15, -sample[2], sample[0])


def face_intersection(origin, target, axis, coordinate):
    course = sub(target, origin)
    parameter = (coordinate - origin[axis]) / course[axis]
    return parameter, add(origin, times(course, parameter))


def section(origin, target, bounds, axis, side):
    parameter, point = face_intersection(origin, target, axis, bounds[side][axis])
    margin = min(
        min(point[i] - bounds[0][i], bounds[1][i] - point[i])
        for i in range(3) if i != axis
    )
    return {"t": parameter, "point": point, "edge_margin": margin,
            "hit": 0 <= parameter <= 1 and margin >= 0}


def aperture(origin, target, corners):
    _, point = face_intersection(origin, target, 2, corners[0][2])
    margins = [min(point[i] - min(p[i] for p in corners), max(p[i] for p in corners) - point[i])
               for i in (0, 1)]
    return point, min(margins)


def refuse(operation):
    try:
        operation()
    except ValueError as error:
        return str(error)
    raise AssertionError("adverse geometry recovered as an A04 reading")


def verify(native, historic):
    a04 = native["charts"]["A"]["gauge"]["a04"]
    assert a04 == native["charts"]["B"]["gauge"]["a04"]
    residuals, addresses = [], []
    for item, snapshots in zip(a04["addresses"], historic, strict=True):
        address = item["address"]
        assert address == len(addresses)
        views = {}
        for snapshot in snapshots:
            phase = snapshot["pivot"]
            station = snapshot["station"]
            assert snapshot["thresholds"] is None and station["address"] == address
            assert abs(station["angle"] - address * 3.75) < TOLERANCE
            reference = station["reference"]
            residuals.append(dist(reference, project(item["reference"], phase)))
            views[str(phase)] = {"A": [], "B": []}
            for source, reading in zip(item["samples"], station["readings"], strict=True):
                bearing = reading["bearing"]
                position = reading["toward"]
                expected_delta = RADII[bearing] - 1.5
                residuals.extend([dist(position, project(source, phase)),
                                  dist(reading["from"], reference),
                                  abs(reading["delta"] - expected_delta)])
                for chart, transport in (("A", tuple), ("B", chart_b)):
                    point, fixed = transport(position), transport(reference)
                    found, marker, delta, inverse = recover(point, fixed, phase, chart)
                    assert (found, marker) == (address, bearing)
                    residuals.extend([dist(source, inverse), abs(delta - expected_delta)])
                    views[str(phase)][chart].append({
                        "bearing": bearing, "reference": fixed, "point": point,
                        "delta": expected_delta, "source": source,
                    })
        addresses.append({"address": address, "degrees": address * 3.75, "views": views})
    assert len(addresses) == 25 and max(residuals) < TOLERANCE
    selected = addresses[12]["views"]["15"]["A"][0]
    last = addresses[24]["views"]["0"]["A"][2]
    wrong_extremity = addresses[23]["views"]["0"]["A"][2]
    wrong_chart = addresses[12]["views"]["15"]["B"][0]
    assert recover(selected["point"], selected["reference"], 15, "A")[2] < 0
    controls = {
        "wrong_phase": refuse(lambda: recover(selected["point"], selected["reference"], 0, "A")),
        "wrong_chart": refuse(lambda: recover(wrong_chart["point"], wrong_chart["reference"], 15, "A")),
        "outside_arc": refuse(lambda: recover(project((15, 0, -2), 0), project((15, 0, -1.5), 0), 0, "A")),
        "foreign_target": refuse(lambda: recover(native["charts"]["A"]["bear"], selected["reference"], 15, "A")),
        "previous_address_at_final_extremity": refuse(lambda: recover(wrong_extremity["point"], last["reference"], 0, "A")),
        "reversed_radial_sign": {
            "four": recover(selected["point"], selected["reference"], 15, "A")[2],
            "reversed_basis": dot(unit(sub(CENTRE, selected["reference"])),
                                  sub(selected["point"], selected["reference"])),
        },
        "terminal_angle_and_radial_extremum": {
            "terminal_angle": 90, "terminal_delta": last["delta"],
            "previous_delta": wrong_extremity["delta"],
        },
    }
    return addresses, controls, max(residuals)


def seated_sections(native):
    box = native["fitted_doll_bounds"]
    front = tuple((lo + hi) / 2 for lo, hi in zip(*box, strict=True))
    a = native["charts"]["A"]
    eye, seat, bear, foot = a["eye"], a["seat"], a["bear"], a["circle"]["center"]
    t, comparison = face_intersection(eye, bear, 2, front[2])
    transverse = dist(front, comparison)
    assert 0 < t < 1
    slab = section(eye, bear, box, 2, 0)
    assert not slab["hit"] and max(eye[0], bear[0]) < box[0][0]
    inverse = section(bear, eye, box, 2, 1)
    assert not inverse["hit"]
    _, _, upper_right, upper_left, _ = native["card_wall"]
    wall = times(add(upper_right, upper_left), 0.5)
    perch = a["perch"]
    wall_cut = section(perch, wall, box, 2, 1)
    wall_reverse = section(wall, perch, box, 2, 1)
    assert not wall_cut["hit"] and not wall_reverse["hit"]
    assert dist(wall_cut["point"], wall_reverse["point"]) < TOLERANCE
    assert abs(wall_cut["t"] + wall_reverse["t"] - 1) < TOLERANCE
    cosine = dot(unit(sub(front, eye)), unit(sub(bear, front)))
    bend = degrees(atan2(sqrt(1 - cosine ** 2), cosine))
    optical = native["perch_optics"]["eye"]
    assert optical["through"]
    aperture_margins = []
    for corners, hit in zip(native["perch_faces"], optical["hits"], strict=True):
        point, margin = aperture(eye, bear, corners)
        reverse, _ = aperture(bear, eye, corners)
        assert margin > 0 and dist(point, hit["point"]) < TOLERANCE
        assert dist(point, reverse) < TOLERANCE
        aperture_margins.append(margin)
    results = {}
    for chart, transport in (("A", tuple), ("B", chart_b)):
        c = native["charts"][chart]
        fixed, land = transport(seat), transport(foot)
        assert dist(fixed, c["seat"]) < TOLERANCE
        assert dist(land, c["circle"]["center"]) < TOLERANCE
        assert all(dist(p, q) < TOLERANCE for p, q in zip((land, fixed), c["foot"]["points"], strict=True))
        assert dist(transport(eye), c["eye"]) < TOLERANCE
        assert dist(transport(bear), c["bear"]) < TOLERANCE
        results[chart] = {
            "seat": fixed, "eye": transport(eye), "land": land, "doll": transport(front),
            "bear": transport(bear), "perch": c["perch"], "working_seam": c["cross"]["point"],
            "down": sub(land, fixed), "support_up": sub(fixed, land),
            "optical_hits": [transport(hit["point"]) for hit in optical["hits"]],
            "doll_comparison": transport(comparison), "doll_inverse_plane": transport(inverse["point"]),
        }
    return {"charts": results, "land_radius": a["circle"]["radius"], "optical_aperture_margins": aperture_margins,
            "doll_forward": slab, "doll_inverse": inverse, "doll_cross_section_residual": transverse,
            "doll_minimum_x_separation": box[0][0] - max(eye[0], bear[0]),
            "pretend_bend_degrees": bend, "substitute_seat_for_eye": dist(seat, eye),
            "working_seam_vs_first_aperture": dist(a["cross"]["point"], optical["hits"][0]["point"]),
            "substitute_upper_reference": dist(native["bearing_source"]["perch"], bear),
            "longhouse_wall": {
                "perch": perch, "target": wall, "distinct_from_opening": dist(wall, bear),
                "from_perch": wall_cut, "from_wall": wall_reverse, "doll_origin_offset": dist(front, perch),
                "B": {key: chart_b(point) for key, point in
                      (("perch", perch), ("wall", wall), ("cut", wall_cut["point"]))},
            }}


def stock_sections(historic):
    stock = historic[0][0]["returnInspection"]
    bounds = stock["stock"]["bounds"]
    rear, eye = stock["fromThere"]["from"], stock["fromThere"]["toward"]
    raised = (0, 0.10, 0)
    results = {
        "forward": section(rear, eye, bounds, 2, 0),
        "inverse": section(eye, rear, bounds, 2, 1),
        "raised_forward": section(add(rear, raised), add(eye, raised), bounds, 2, 0),
        "raised_inverse": section(add(eye, raised), add(rear, raised), bounds, 2, 1),
    }
    assert [r["hit"] for r in results.values()] == [True, True, False, False]
    for measured, filed in zip(results.values(), (stock["fromThere"], stock["fromTwo"],
                                                   stock["raisedControl"])):
        assert dist(measured["point"], filed["point"]) < TOLERANCE
        assert abs(measured["edge_margin"] - filed["edgeMargin"]) < TOLERANCE
    return results


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("native", "historical_plate", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    native, historical_plate = (json.loads(p.read_text()) for p in (args.native, args.historical_plate))
    addresses, controls, residual = verify(native, historical_plate)
    result = {"build": native["build"], "seal": native["seal"], "native_turn": native["native_turn"],
              "maximum_coordinate_residual": residual, "address_phase_chart_bearing_checks": 300,
              "addresses": addresses, "gauge_controls": controls,
              "seat_and_perch": seated_sections(native), "seat_back": stock_sections(historical_plate)}
    # Keep each address together in the committed witness for a usable diff.
    address_rows = ",\n".join("    " + json.dumps(item, separators=(",", ":")) for item in addresses)
    result["addresses"] = "MATCHED_ADDRESSES"
    args.output.write_text(json.dumps(result, indent=2).replace('"MATCHED_ADDRESSES"',
                           "[\n" + address_rows + "\n  ]") + "\n")


if __name__ == "__main__":
    main()
