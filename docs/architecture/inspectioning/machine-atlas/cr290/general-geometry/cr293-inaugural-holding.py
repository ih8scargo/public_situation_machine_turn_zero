"""Reproduce Station 25's signed Inaugural Holding source readings."""
import argparse
import json
import math
from pathlib import Path
import re
import subprocess

ENTERING = "f32688f4592302d77ee802eb10aa3a259cfbeff4"
STATION_25 = "77f38959e8fc727f41793d0e8077108114dc263e"
ARCHIVE = "21eb2f57cf57fb39f92441b6f63052ef894249d2"
AUTHORITY = "f76d6110e31f596a86bf800a4d25a3abe11edb75"
ATLAS = "docs/architecture/inspectioning/machine-atlas/cr290/general-geometry"
WORLD = "docs/architecture/inspectioning/machine-atlas/source-world.json"
BODY = "docs/architecture/inspectioning/machine-atlas/third/human/body-witness.json"
CIVIC = "priv/grounding/eighteenth/civic-registration.json"
LAWFUL = "priv/grounding/twentieth/lawful-relationings.json"
LEDGE = "assets/js/at-rest-groundward-ledge.js"
APP = "lib/public_situation_machine_turn_zero"
EXPLORATION = f"{APP}/workshop/geometry_exploration.ex"
DEFLECTIONING = f"{APP}/architecture/at_rest_deflectioning.ex"


def source(commit, path):
    return subprocess.check_output(["git", "show", f"{commit}:{path}"], cwd=Path(__file__).parent, text=True)


def filed(commit, path):
    return json.loads(source(commit, path))


def add(a, b):
    return [x + y for x, y in zip(a, b)]


def sub(a, b):
    return [x - y for x, y in zip(a, b)]


def scale(v, amount):
    return [x * amount for x in v]


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def cross(a, b):
    x, y, z = a
    u, v, w = b
    return [y * w - z * v, z * u - x * w, x * v - y * u]


def midpoint(a, b):
    return scale(add(a, b), 0.5)


def signed(point):
    x, y, z = point
    return [x + 3, z + 5.02, 0.4 - y]


def native(point):
    x, y, z = point
    return [x - 3, 0.4 - z, y - 5.02]


def signed_vector(vector):
    x, y, z = vector
    return [x, z, -y]


def reciprocal(point):
    b = signed(point)
    returned = native(b)
    assert math.dist(point, returned) < 2e-15
    return {"A": point, "B": b, "return": returned}


def section(points):
    normal = cross(sub(points[1], points[0]), sub(points[2], points[0]))
    unit = scale(normal, 1 / math.hypot(*normal))
    return {
        "vertices": [reciprocal(point) for point in points],
        "twice_area": math.hypot(*normal),
        "normal_A": unit,
        "normal_B": signed_vector(unit),
        "plan_XZ": [[x, z] for x, _, z in points],
        "elevation_XY": [[x, y] for x, y, _ in points],
        "alongside_ZY": [[z, y] for _, y, z in points],
    }


def face_hit(start, end, z, limits):
    parameter = (z - start[2]) / (end[2] - start[2])
    hit = add(start, scale(sub(end, start), parameter))
    low, high = limits
    return {
        "point": reciprocal(hit),
        "forward_parameter": parameter,
        "inverse_parameter": 1 - parameter,
        "eye_ray_extent": math.dist(start, hit),
        "inside_face": all(a < x < b for a, x, b in zip(low[:2], hit[:2], high[:2])),
        "within_aim_segment": 0 <= parameter <= 1,
    }


def reference_points(text, name):
    pattern = rf'"{name}",\s*"[^"]+",\s*(\[\[[^\n]+\]\])'
    return json.loads(re.search(pattern, text)[1])


def course(points, center):
    direction = sub(points[1], points[0])
    developed = math.hypot(*direction)
    unit = scale(direction, 1 / developed)
    return {
        "points": [reciprocal(point) for point in points],
        "center": reciprocal(center),
        "direction_A": unit,
        "direction_B": signed_vector(unit),
        "reverse_A": scale(unit, -1),
        "reverse_B": scale(signed_vector(unit), -1),
        "angle_from_positive_X": math.degrees(math.atan2(unit[1], unit[0])),
        "developed": developed,
    }


def pixel_read(earlier):
    # This is the filed Cap affine projection at its held depth.
    def project(point):
        u, v = point
        return [406 + 37 * u + 14 * v, 120 - 27 * v]

    def inverse(point):
        x, y = sub(point, [406, 120])
        v = -y / 27
        return [(x - 14 * v) / 37, v]

    o, p = earlier["origin"], earlier["tail"]
    pp = project(p)
    trace = []
    for prior in earlier["phases"]:
        t = prior["address"]
        q = [0.075, -0.025 + t * (0.025 - 0.075 * 7 / 23)]
        projected = project(q)
        cap = earlier["exact_limit"][1]
        fraction = min(1, (cap - pp[0]) / (projected[0] - pp[0]))
        visible = add(pp, scale(sub(projected, pp), fraction))
        recovered = inverse(projected)
        assert math.dist(recovered, q) < 5e-15
        assert math.dist(projected, prior["display"]) < 1e-12
        assert math.dist(visible, prior["visible"]) < 1e-12
        trace.append({
            "detent": t, "Q": q, "intended_px": projected, "visible_px": visible,
            "signed_clip_px": sub(projected, visible),
            "signed_clip_native": sub(recovered, inverse(visible)),
            "P_to_Q_px": math.dist(pp, projected),
            "intended_Q_inverse": recovered,
        })
    assert trace[0] == trace[-1]
    return {
        "O": o, "P": p, "O_to_P_px": math.dist(project(o), pp),
        "scale_554_max_css_delta": earlier["exact_max_display_step_css"],
        "determinant": -999,
        "trace": trace,
        "source_display_only": True,
        "actual_owner_local_joined_I": None,
        "actual_pixel_center_corner_and_density": None,
        "actual_signed_limiting_face": None,
        "exact_reference_return_px": math.dist(trace[0]["intended_px"], trace[-1]["intended_px"]),
        "filed_clipped_accumulator_error_px": earlier["accumulated_clipped_return_pixel_error"],
        "filed_rounding_error_css": earlier["rounded_return_error_to_exact_css"],
    }


def main():
    authority = source(AUTHORITY, "docs/correspondencing/cr293-inaugural-holding-first-touch-ready-through-turn-two-all-eight-2026-12-28.md")
    assert "0.009 EX-TENT FROM HERE" in authority and "0.75 EX-TENT" in authority
    assert "1.23" in authority and "1.32" in authority

    stock = filed(ENTERING, WORLD)["stock"]
    civic = filed(ENTERING, CIVIC)["registration"]
    fittings = filed(ENTERING, LAWFUL)["piece"]["fittings"]
    ledge = source(ENTERING, LEDGE)
    anatomy = filed(ARCHIVE, BODY)["landmarks"]
    prior = filed(STATION_25, f"{ATLAS}/standing-geometry.json")
    references = filed(STATION_25, f"{ATLAS}/cr293-pre-referencing.json")["computed"]["references"]
    exploration = source(ENTERING, EXPLORATION)
    deflectioning = source(ENTERING, DEFLECTIONING)
    assert "one: section(1)" in deflectioning

    seat, eye, cross_center = (civic[key] for key in ("seat", "eye", "perch"))
    eye_bar = fittings["human-bearing"][0]
    assert eye_bar[0] == eye
    assert math.isclose(math.dist(*eye_bar), 1.30)
    head = anatomy["head"]
    sacral = civic["sacral"]
    xt, yt = (civic["hips"][key] for key in ("left", "right"))
    knee = midpoint(anatomy["Lknee"], anatomy["Rknee"])
    ankle = midpoint(anatomy["Lankle"], anatomy["Rankle"])
    sagittal = section([head, sacral, knee])
    hip = section([sacral, xt, yt])
    eye_delta = dot(sub(eye, head), sagittal["normal_A"])
    assert abs(eye_delta) < 1e-15
    same_plane_eye_substitution = section([eye, sacral, knee])

    seat_bounds = stock["cb:seat"]["bounds"]
    back_bounds = stock["cb:seat-back"]["bounds"]
    front_z = seat_bounds[1][2]
    back_depths = [front_z - z for z in (back_bounds[0][2], back_bounds[1][2])]
    assert math.isclose(back_depths[0], 0.75, abs_tol=1e-15)
    assert math.isclose(back_depths[1], 0.69, abs_tol=1e-15)
    assert math.isclose(seat[2] - back_bounds[0][2], 0.4, abs_tol=1e-15)

    monitor = stock["cb:monitor"]["bounds"]
    glass = stock["cb:glass"]["bounds"]
    assert civic["monitor"]["origin"][2] == monitor[0][2]
    assert civic["monitor"]["normal"] == [0, 0, 1]
    names = ("glass_here", "glass_there", "monitor_here", "monitor_there")
    planes = {
        name: face_hit(eye, cross_center, bounds[end][2], bounds)
        for name, bounds, end in zip(names, [glass, glass, monitor, monitor], [0, 1, 0, 1])
    }
    far_glass = planes["glass_there"]["point"]["A"]
    glass_offset = far_glass[1] - midpoint(*glass)[1]
    assert math.isclose(glass_offset, -0.009625, abs_tol=1e-15)
    assert math.isclose(planes["glass_there"]["forward_parameter"], 0.9875)

    appointment = 0.009
    origins = {
        "filed_eye": eye,
        "glass_here_center": [3, 2.4, glass[0][2]],
        "monitor_here_face": civic["monitor"]["origin"],
        "monitor_midplane": cross_center,
        "monitor_there_face": [3, 2.4, monitor[1][2]],
    }
    trials = {}
    for key, origin in origins.items():
        direction = [0, 0, 1]
        candidate = add(origin, scale(direction, appointment))
        reverse = sub(candidate, scale(direction, appointment))
        reversed_sign = sub(origin, scale(direction, appointment))
        assert math.dist(origin, reverse) < 2e-15
        trials[key] = {
            "datum": reciprocal(origin), "plus": reciprocal(candidate), "minus": reciprocal(reversed_sign),
            "clearance_from_monitor_there": candidate[2] - monitor[1][2],
        }

    diagonal_a = reference_points(exploration, "diagonal-A")
    diagonal_b = reference_points(exploration, "diagonal-B")
    pivot = midpoint(*diagonal_b)
    assert pivot == midpoint(*diagonal_a)
    a = course(diagonal_a, pivot)
    b = course(diagonal_b, pivot)
    assert a["angle_from_positive_X"] == 45 and b["angle_from_positive_X"] == -45
    assert abs(dot(a["direction_A"], b["direction_A"])) < 1e-15
    inner = [3, 3, 0]
    assert inner == pivot and abs(dot(sub(diagonal_b[0], inner), [0, 1, 0])) > 0
    assert 'circle([3, 3, 0], 0.4, "xz")' in exploration
    assert 'circle([3, 3, 0.3], 0.6, "xy")' in exploration
    assert "const ledgeHeight = -30" in ledge
    assert "const ledgeBounds = {across: [-60, 60], depth: [10, 140]}" in ledge
    scale_one = 1.10
    leg = scale_one / math.sqrt(2)
    shortfall = scale_one - leg
    assert math.isclose(shortfall + leg, scale_one)
    one_up_vector = [0, 1, 1]
    up_trial_ground = [3, 0, -3]
    assert add(up_trial_ground, one_up_vector) != add(seat, one_up_vector)

    raw_nils = prior["derived"]["five_raw_nil_joins"]
    assert len(raw_nils) == 5
    ledger = {
        "provenance": {
            "authority": AUTHORITY, "executable": ENTERING, "station_25_antecedent": STATION_25,
            "body_archive": ARCHIVE, "source_files": [WORLD, BODY, CIVIC, LAWFUL, EXPLORATION, DEFLECTIONING, LEDGE],
        },
        "body": {
            "head_archive": reciprocal(head), "eye_native": reciprocal(eye),
            "seat_native": reciprocal(seat), "sacral_native": reciprocal(sacral),
            "xt_hip": reciprocal(xt), "yt_hip": reciprocal(yt),
            "ankle_midpoint_archive": reciprocal(ankle), "knee_midpoint_archive": reciprocal(knee),
            "mixed_source_section_trial": sagittal,
            "sagittal_vertices_through_glass_eye_rays": {
                name: face_hit(eye, point, glass[0][2], glass)
                for name, point in (("HEAD", head), ("Sacral", sacral), ("knee_midpoint", knee))
            },
            "hip_triangle_native": hip,
            "eye_signed_distance_to_trial": eye_delta,
            "eye_substitution_same_plane_area_change": same_plane_eye_substitution["twice_area"] - sagittal["twice_area"],
            "head_to_eye_extent": math.dist(head, eye),
            "ankle_signed_distance_to_trial": dot(sub(ankle, head), sagittal["normal_A"]),
            "appointed_seat_back_depth": 0.75,
            "rear_face_depth_from_front": back_depths[0],
            "inner_face_depth_from_front": back_depths[1],
            "rear_face_Z": back_bounds[0][2], "seat_front_Z": front_z,
            "knee_to_ankle_extent": math.dist(knee, ankle),
            "ledge_prepared_mm": {"height": -30, "across": [-60, 60], "depth": [10, 140],
                "same_occurrence_world_basis": None},
            "doll_head_receipt": None, "loaded_tail_fin": None, "actual_ledge": None,
        },
        "glass_and_groundward": {
            "eye_to_nominal_two": sub(cross_center, eye), "plane_incidences": planes,
            "forward_A": [0, 0, 1], "forward_B": signed_vector([0, 0, 1]),
            "outward_HERE_A": [0, 0, -1], "outward_HERE_B": signed_vector([0, 0, -1]),
            "groundward_normal_A": [0, 1, 0], "groundward_normal_B": signed_vector([0, 1, 0]),
            "stock_table": stock["cb:table"]["bounds"][1][1] - stock["cb:table"]["bounds"][0][1],
            "stock_monitor": monitor[1][2] - monitor[0][2], "stock_glass": glass[1][2] - glass[0][2],
            "whole_reference": 0.010,
            "half_witnesses": [0.005, 0.005],
            "glass_incidence_from_center_A_Y": glass_offset,
            "glass_incidence_from_center_B_Z": -glass_offset,
            "glass_incidence_remainder_to_whole": 0.010 - abs(glass_offset),
            "appointed_over_across_magnitude": appointment,
            "datum_trials_at_given_normal": trials,
            "actual_origin": None, "actual_same_owner_normal_and_receiver": None,
        },
        "projection_limit": pixel_read(references),
        "bars_and_turns": {
            "appointment_extent": scale_one, "projection_45": leg, "complement_45": shortfall,
            "fixed_eye_bar": course_in_3d(eye_bar[0], sub(eye_bar[1], eye_bar[0])),
            "independent_main_projection_fitting": [reciprocal(point) for point in fittings["main-projection"][0]],
            "civic_globular_model_anchor": reciprocal(civic["cob"]["point"]),
            "pointing_able_thing_source": "ResponsiveApproach.cob_base/2",
            "prepared_one_up_and_one_out_groundward": course_in_3d(up_trial_ground, one_up_vector),
            "translated_seat_trial": course_in_3d(seat, one_up_vector),
            "exploration_XY_diagonal_A": a, "exploration_XY_diagonal_B": b,
            "B_through_inner_aperture_center": reciprocal(inner),
            "B_inner_circumference_gap_at_plane_crossing": 0.4,
            "B_material_aperture_parallel_plane_gap": 0.3,
            "measured_common_two_additional_bars": None, "first_actual_purchase_each": None,
        },
        "five_raw_nil_joins": raw_nils,
    }
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    path = Path(__file__).with_suffix(".json")
    rendered = json.dumps(ledger, indent=2, sort_keys=True) + "\n"
    if args.check:
        assert json.loads(path.read_text()) == ledger, "signed ledger differs from source readback"
    else:
        path.write_text(rendered)
    print("Inaugural Holding signed source readback passed")


def course_in_3d(origin, direction):
    end = add(origin, direction)
    return {
        "from": reciprocal(origin), "toward": reciprocal(end),
        "signed_direction": direction,
        "signed_reciprocal_direction": signed_vector(direction),
        "length": math.hypot(*direction),
        "return_error": math.dist(sub(end, direction), origin),
    }


if __name__ == "__main__":
    main()
