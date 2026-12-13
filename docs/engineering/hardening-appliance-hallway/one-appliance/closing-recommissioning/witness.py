"""Reproduce the Seat Cushion fit and bind Earline's measured controls to their sources."""

from hashlib import sha256
import json
from math import dist, hypot, isclose
from pathlib import Path
import re
from subprocess import check_output

OUT = Path(__file__).resolve().parent
GOBBS = "e669a9cda601b781c6910fd0139a087c043b3f5f"
BUILD = "31ed0c90e4cab4352eebc813abe646a7154f5aad"
GEOMETRY = "b4953629968702c9e07a7a1db1a5f37f847b26b29c78a46261069303cc6b4741"
BILL = "b28a795b77b0c7df6f57478b6804eb451603c780"
SEAT_APPOINTMENT = "12821bd4c151322b8133832e03c69e11844aeae3"
EARLINE = "6574d77b92c4521442de7166f518499d40e8bad5"
SOURCES = {}


def source(name, commit, path, parse=json.loads):
    address = commit + ":" + path
    raw = check_output(["git", "show", address], cwd=OUT)
    SOURCES[name] = {"commit": commit, "path": path, "sha256": sha256(raw).hexdigest(),
                     "blob": check_output(["git", "rev-parse", address], cwd=OUT, text=True).strip()}
    return parse(raw)


def point_b(point):
    x, y, z = point
    return [x+3, z+5.02, .4-y]


def vector_b(vector):
    x, y, z = vector
    return [x, z, -y]


def box_b(box):
    points = [point_b(point) for point in box]
    return [[mode(col) for col in zip(*points)] for mode in (min, max)]


def box_from_producer(producer, key):
    match = re.search(r'"'+key+r'"\s*=>\s*(\[\[[^\n]+?\]\])', producer)
    assert match
    return json.loads(match[1])


def main():
    appointment = source("Human Seat Cushion pivot appointment", SEAT_APPOINTMENT,
        "docs/correspondencing/seat-cushion-needle-pivot-appointmenting-2026-12-13.md", bytes.decode)
    assert "The Needle pivots ON the Seat Cushion." in appointment
    source("Continued Thirty-Third Human charge", "1b25cdb5e13fa477049db93d3b20c3979dd2ebf8",
        "docs/correspondencing/bill-seventeenth-thirty-third-closing-recommissioning-2026-12-13.md", bytes.decode)
    source("Official ROUNDABOUT Gallery FORBEARING draft", "a67efdf52b7893e9afddded29d1d6d6109c39510",
        "docs/architecture/geometry/roundabout-gallery-forbearing-inscriptioning-draft-2026-12-12.md", bytes.decode)
    source("Current authored origin transaction", BUILD,
        "lib/public_situation_machine_turn_zero/grounding.ex", bytes.decode)
    producer = source("Native Seat Cushion and Pan trial", BUILD,
        "lib/public_situation_machine_turn_zero/architecture/seat_equalization.ex", bytes.decode)
    cushion = box_from_producer(producer, "cushionTrial")
    pan = box_from_producer(producer, "seatPan")
    assert '"occupiedDisplacement" => nil' in producer and '"transmissionRatio" => nil' in producer
    assert isclose(cushion[0][1], pan[1][1])
    release = source("Gobbs's completed bounded verification", GOBBS,
        "docs/engineering/hardening-appliance-hallway/gobbs-needle-mixing/verification.json")
    prior = source("Signed XT, four Cloth purchases and Wall controls", BILL,
        "docs/engineering/hardening-appliance-hallway/one-appliance/groundward-fitmenting/registrations.json")
    assert release["executable"] == BUILD and release["geometry"] == GEOMETRY
    shaft = prior["needle_and_XT"]["native_shaft_A"]
    valve = release["nativeSections"]["A"]["valve"]
    center = valve["native_lower"]["intersection"]
    assert not valve["native_needle"]["finiteContact"]
    assert valve["native_lower"]["finiteContact"] and valve["native_upper_reverse"]["finiteContact"]
    assert valve["installed_actuation"] is None
    assert all(lo < n < hi for n, lo, hi in zip(center, *cushion))
    horizontal_misses = [cushion[0][0]-shaft[0][0], shaft[0][2]-cushion[1][2]]
    shared_y = [max(cushion[0][1], shaft[0][1]), min(cushion[1][1], shaft[1][1])]
    assert shared_y[0] < shared_y[1]
    assert isclose(hypot(*horizontal_misses), 1.3104197805703345, abs_tol=1e-9)
    assert dist(*shaft) > valve["native_lower"]["signedSpan"]
    cloth = prior["mixing_collar_cloth"]
    wall = prior["wall_to_surfacing"]
    assert cloth["mounted_valve_to_collar"] is None and cloth["loaded_cloth_deformation"] is None
    assert wall["directed_installed_transform"] is None and wall["recurring_FOUR"] is None
    filing = "docs/architecture/inspectioning/earline-recursive-pocketing/"
    source("Earline's recursive reading scope", EARLINE, filing+"scope.md", bytes.decode)
    beam = source("Earline's independent BEAM measurements", EARLINE, filing+"beam.json")
    browser = source("Earline's independent Browser measurements", EARLINE, filing+"browser.json")
    assert beam["executable"] == BUILD
    assert beam["controls"]["dynamic_recursive_writer"] == "absent"
    assert beam["controls"]["eight_concurrent_pairs_have_one_receipt_each"]
    desktop = browser["served"]["desktop"]
    assert desktop["roundaboutDeterministic"] and desktop["exactEntryUnderDelay"]
    reads = beam["read_workloads"]
    assert reads["roundabout_signed_spatial"]["queries"]["max"] == 0
    assert all(reads[case]["writes"]["max"] == 0 for case in ("owner_root_folder", "owner_depth_2_file"))

    result = {
        "source_inventory": SOURCES, "executable": BUILD, "geometry": GEOMETRY,
        "cushion": {"appointed_locality": "PIVOTING ON the Seat Cushion",
                    "bounds_A": cushion, "bounds_B": box_b(cushion), "native_Pan_A": pan,
                    "native_Pan_B": box_b(pan), "Pan_Cushion_meeting_Y": pan[1][1],
                    "Pan_Cushion_prepared_interface_area": (cushion[1][0]-cushion[0][0])*(cushion[1][2]-cushion[0][2]),
                    "native_shaft_A": shaft, "native_shaft_B": [point_b(p) for p in shaft],
                    "shared_vertical_interval_A_Y": shared_y,
                    "nearest_plan_residual_A": [horizontal_misses[0], 0, -horizontal_misses[1]],
                    "nearest_plan_residual_B": vector_b([horizontal_misses[0], 0, -horizontal_misses[1]]),
                    "minimum_segment_to_Cushion_distance": hypot(*horizontal_misses),
                    "Valve_center_A": center, "Valve_center_B": point_b(center),
                    "Valve_center_inside_Cushion_trial": True,
                    "fixed_X_axis_rotation_residual_to_Valve_X": min(p[0] for p in valve["face"])-shaft[0][0],
                    "fixed_Z_axis_rotation_residual_to_Valve_Z": shaft[0][2]-max(p[2] for p in valve["face"]),
                    "fixed_Y_axis_rotation_residual_to_Valve_Y": shaft[0][1]-center[1],
                    "mounted_axis": None, "loaded_contact": None, "installed_sweep": None},
        "signed_Valve": valve, "cloth": cloth, "wall_to_fifth": wall,
        "both_XT_connections": prior["needle_and_XT"],
        "earline": {"interpretation": "Independent reference timing, not a dynamic nested Pocketing writer benchmark.",
                    "runtime": beam["runtime"], "controls": beam["controls"], "ordinary_stock": beam["ordinary_stock"],
                    "authorized_root": reads["owner_root_folder"],
                    "authorized_depth_two": reads["owner_depth_2_file"],
                    "signed_roundabout": reads["roundabout_signed_spatial"],
                    "conjoint_geometry": reads["conjoint_geometry_A"],
                    "conjoint_geometry_plus_encoding": reads["conjoint_geometry_A_and_jason"],
                    "current_acquisition": beam["acquisition_workloads"],
                    "parallel": beam["parallel_fashioning_and_read"],
                    "served_desktop": desktop, "served_mobile": browser["served"]["mobile"],
                    "isolated_parallel_contexts": len(browser["isolated"]["parallel"])},
    }
    (OUT/"evidence.json").write_text(json.dumps(result, ensure_ascii=False, indent=2, sort_keys=True)+"\n",encoding="utf-8")


if __name__ == "__main__":
    main()
