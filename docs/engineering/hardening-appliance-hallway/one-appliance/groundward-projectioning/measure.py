"""Signed Groundward sections using the detached native replay and exact archived blobs."""

import json
from hashlib import sha256
from math import atan2, degrees, sqrt
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parent
BUILD = "46ba59f27e7cbfa360e59f9bb7956e0459abe55d"
PRIOR = "cc36665bb0ae80d09a7a47fc11a9f665784ed621"
CORRECTION = "f1e49934fd463447c69378e1d2ec27bd02956a46"
HALL = "docs/engineering/hardening-appliance-hallway/one-appliance"
SOURCES = {}


def read(key, revision, path):
    source = subprocess.check_output(["git", "show", f"{revision}:{path}"])
    SOURCES[key] = {"revision": revision, "path": path, "sha256": sha256(source).hexdigest()}
    return json.loads(source)


def sub(a, b):
    return [x - y for x, y in zip(a, b)]


def add(a, b):
    return [x + y for x, y in zip(a, b)]


def mul(a, n):
    return [x * n for x in a]


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def norm(a):
    return sqrt(dot(a, a))


def bvector(v):
    x, y, z = v
    return [x, z, -y]


def bpoint(p):
    return add(bvector(p), [3, 5.02, .4])


def inverse(p):
    x, y, z = p
    return [x - 3, .4 - z, y - 5.02]


def point(p):
    return {"A": p, "B": bpoint(p), "inverse_residual": norm(sub(p, inverse(bpoint(p))))}


def measure(a, b, comparison=None):
    delta = sub(b, a)
    out = {"from": point(a), "toward": point(b), "delta_A": delta, "delta_B": bvector(delta),
           "chord": norm(delta)}
    if comparison is not None:
        signed = sub(delta, comparison)
        out.update({"chord_less_file_extent": norm(delta) - norm(comparison),
                    "difference_from_file_vector_A": signed,
                    "difference_from_file_vector_B": bvector(signed),
                    "vector_residual": norm(signed)})
    return out


def course(points):
    return {"stations": [point(x) for x in points],
            "segments": [measure(a, b) for a, b in zip(points, points[1:])],
            "developed": sum(norm(sub(b, a)) for a, b in zip(points, points[1:]))}


def closest_point(points, target):
    def on_segment(a, b):
        delta = sub(b, a)
        t = max(0, min(1, dot(sub(target, a), delta) / dot(delta, delta)))
        p = add(a, mul(delta, t))
        return p, norm(sub(p, target))
    p, gap = min((on_segment(a, b) for a, b in zip(points, points[1:]) if a != b), key=lambda row: row[1])
    return {"point": point(p), "distance": gap}


def run():
    current = json.loads((ROOT / "native.json").read_bytes())
    assert current["build"] == BUILD
    world = read("native World stock", BUILD, "docs/architecture/inspectioning/machine-atlas/source-world.json")
    old = read("prior signed embodied and receiver work", PRIOR, HALL + "/embodied-wedge-tail/measurements.json")
    carried = read("prior body and optical correction", CORRECTION, HALL + "/central-ray/voicing-regarding.json")
    optics = read("five exact optical registrations", CORRECTION, HALL + "/central-ray/results.json")["optics"]
    filing = read("signed Computer offices", BUILD, "priv/grounding/eighteenth/configurationings.json")["things"]
    older = read("Fifteenth closest SIX to Axle", "3b6ecaac90a0dfe03f8ea59dc50654967e884ce4",
                 "docs/engineering/bill-fifteen/thirty-second-compose-menting/mixing-region-tail-pinning/evidence/section.json")

    turned = current["detached"][0]
    seat = current["body"]["seat"]
    foot = current["body"]["foot"]
    seam = current["reliable_six"]["path"][0]
    axle_box = world["stock"]["cb:square-axle"]["bounds"]
    axle_top = [foot[0], axle_box[1][1], foot[2]]
    axle_edge = [foot[0], axle_box[1][1], axle_box[1][2]]
    pan = world["stock"]["cb:seat"]["bounds"]
    floor = current["charts"]["A"]["floor_route"][0]
    door = current["charts"]["A"]["floor_route"][-1]
    foot_return = current["reliable_six"]["path"]
    valve = current["valve"]["references"]["Valve site"]
    onset = current["valve"]["route"]["origin"]
    destination = turned["terminal"]["charts"]["A"]["terminal"]
    file_center = turned["turns"][1]["file_tail"]["center"]
    delta = sub(destination, file_center)
    assert abs(norm(delta) - 1.7445553182563238) < 1e-10
    assert old["tail"]["file_reservation_to_receiver"]["A"] == delta
    assert norm(sub(foot_return[-1], seat)) < 1e-12
    assert all(x["contact"] is None for x in current["body"]["feet"])

    target_from_seat = add(seat, delta)
    tests = {
        "Seat ONE to Square Axle top": measure(seat, axle_top, delta),
        "Seat ONE to Groundward foot": measure(seat, foot, delta),
        "Seat ONE to World ZERO": measure(seat, [3, 0, -2], delta),
        "Seat ONE to Mixing ONWARD": measure(seat, onset, delta),
        "Seat ONE to Valve site": measure(seat, valve, delta),
        "Seat ONE to native Gallery Floor": measure(seat, floor, delta),
        "Seat ONE to REAL PRETEND filed point": measure(seat, filing["rp-computer"]["point"], delta),
        "this authored receiver to Seat ONE": measure(destination, seat, delta),
        "issuing SEAM to Seat ONE": measure(seam, seat, delta),
    }
    assert min(test["vector_residual"] for test in tests.values()) > 1
    out_axis = current["charts"]["A"]["out_axis"]
    assert abs(degrees(atan2(out_axis[1], out_axis[2])) - 45) < 1e-10
    assert abs(current["charts"]["A"]["table"]["cob_up"] - 1) < 1e-10

    floor_route = current["charts"]["A"]["floor_route"]
    route = current["course"]["sections"]
    physics = current["phase"]["opened_yt_toward_yt"]
    assert all(physics[key] is None for key in
               ("moving_pan_polygon", "finite_forward_interval", "carried_emitter_transform", "signed_assent"))
    assert current["pending_phase"]["opened"] is False

    cloth = turned["cloth_succession"]
    first, second = [row["collar"]["A"]["cupToCollar"] for row in turned["turns"]]
    pairs = [(0, 1), (1, 2), (2, 3), (3, 0), (0, 2), (1, 3)]
    prior = [norm(sub(first["transported"][i], first["transported"][j])) for i, j in pairs]
    later = [norm(sub(second["transported"][i], second["transported"][j])) for i, j in pairs]
    maximum_strain_residual = max(abs(a - b) for a, b in zip(prior, later))
    assert maximum_strain_residual < 1e-12
    assert abs(cloth["relativeBearing"] + 1.25) < 1e-12
    assert cloth["inverseResidual"] < 1e-12
    assert all(row["collar"]["A"]["valve"]["matchedAttachment"] is None for row in turned["turns"])
    assert all(not row["collar"]["A"]["valve"]["nativeThrough"]["collarPlane"]["forwardInsideSection"] for row in turned["turns"])

    files = {key: {"name": filing[key]["name"], "office": filing[key]["office"], "position": point(filing[key]["point"])}
             for key in ("rp-computer", "pp-computer", "computer", "main-projection", "lower-door", "gallery-floor", "gallery-door")}
    optical = {key: {k: item[k] for k in ("origin_A", "origin_B", "direction_A", "direction_B", "surfaces")}
               for key, item in optics.items()}
    return {
        "source_inventory": SOURCES,
        "build": current["build"], "geometry": current["digest"],
        "computering": files,
        "reference": {"seat": point(seat), "SEAM": point(seam), "axle_top": point(axle_top),
                      "axle_stock": [point(p) for p in axle_box], "pan": [point(p) for p in pan],
                      "footing_tenth": current["footing"], "fixed_four_feet": current["body"]["feet"],
                      "closest_prior_axle_keys": list(older)},
        "groundward": {
            "Rail_Line_origin_to_axle_foot": measure([3, 0, -2], foot),
            "axle_top_to_seat_gap": measure(axle_top, seat),
            "threshold_extent": current["valve"]["interval"],
            "ordered_gallery_floor_to_door": course(floor_route),
            "door_to_floor_read_only_inverse": course(floor_route[::-1]),
            "filed_floor_and_door": measure(filing["gallery-floor"]["point"], filing["gallery-door"]["point"]),
            "separate_mixing_valve": course([onset, valve, current["valve"]["route"]["toward"]]),
            "ribbon_course": [{"source": row["id"], "center": point(row["center"])} for row in route],
            "reliable_SIX": course(foot_return),
            "closest_reliable_SIX_to_upper_axle_edge": closest_point(foot_return, axle_edge),
            "table_to_seated_prepared_recursion": current["body"]["down"],
        },
        "fourth_leg_candidate": {
            "file_delta": measure(file_center, destination), "source_based_tests": tests,
            "vertical_component": -delta[1], "horizontal_component": norm([delta[0], 0, delta[2]]),
            "angle_from_world_DOWN": degrees(atan2(norm([delta[0], 0, delta[2]]), -delta[1])),
            "displaced_from_seat_only_as_control": point(target_from_seat),
            "control_miss_from_existing_SIX": closest_point(foot_return, target_from_seat),
            "appointed_order": "Groundward Fashioning before UP FROM DOWN UNDER and one-way Projectioning",
            "verified_common_basis": None, "verified_installed_Fourth_leg": None
        },
        "projectioning": {
            "out_45_A": out_axis, "out_45_B": bvector(out_axis),
            "UP_ONE_ordinary_comparison": current["charts"]["A"]["table"]["cob_up"],
            "distinct_prepared_stage_min_depth": min(current["prepared_upstanding"]["stageSignedDepths"]),
            "table_cob_structural": [point(p) for p in current["body"]["a"][:2]],
            "table_half": current["half"], "cameras_and_lights": optical,
            "Nozzle_reference_and_separate_mount": current["charts"]["A"]["origins"]["machine"],
            "apparent_crossing": carried["optics"]["historical"]["in_side_view"],
            "closed_and_pending": {"closed_margin": current["phase"]["margin"],
                                   "pending": current["pending_phase"], "opened": physics},
            "tail_to_same_receiver_Camera": {k: old["tail"][k] for k in
                ("archive_table_camera_at_receiver_plane", "archive_bellows_at_receiver_plane")},
        },
        "collar_and_cloth": {
            "ordered_edge_and_diagonal_pairs": pairs,
            "turn1_lengths": prior, "turn2_lengths": later,
            "max_intrinsic_length_change": maximum_strain_residual,
            "relative_bearing": cloth["relativeBearing"],
            "transport_inverse_residual": cloth["inverseResidual"],
            "transport_from_native_comparison_residual": cloth["nativeTransportResidual"],
            "vertices_before": [point(p) for p in first["transported"]],
            "vertices_after": [point(p) for p in second["transported"]],
            "per_point_shift": [measure(a, b) for a, b in zip(first["transported"], second["transported"])],
            "mounted_Valve_attachment": None, "loaded_Cloth_deformation": None,
        },
        "authored": {"forward_regardings": [
            {key: case[key] for key in ("earlier_retained", "reverse_writer_refused", "foreign_holding_refused",
                                         "duplicate_refused", "extension", "exact_return", "entered",
                                         "regarded", "returned", "terminal", "onward_refusal")}
            for case in current["detached"]
        ], "static_groundward_geometry_changed": False,
                     "road_developed_change_in_fixture": 0.0, "legal_equivalence_of_26_to_25": None,
                     "law_refusals": current["law"]["refusal"]}
    }


if __name__ == "__main__":
    print(json.dumps(run(), indent=2))
