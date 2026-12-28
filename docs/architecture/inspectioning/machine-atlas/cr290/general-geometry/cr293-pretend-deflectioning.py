"""Signed CR-293 gap, three marks, Camera and NEAR-side controls."""
import argparse
import json
import math
import runpy
from pathlib import Path

ROOT = Path(__file__).resolve().parent
G = runpy.run_path(str(ROOT / "cr293-eye-glass.py"))
add, sub, scale, unit, dot, cross, signed, vec, finite, depth_face, first_stock = (
    G[k] for k in ("add", "sub", "scale", "unit", "dot", "cross", "signed", "vec",
                   "finite", "depth_face", "first_stock")
)
ARCHIVE = json.loads((ROOT.parent / "ledge-gap-evidence.json").read_text())
EYE = json.loads((ROOT / "cr293-eye-glass.json").read_text())
WATER = json.loads((ROOT / "cr293-water-table.json").read_text())
FOLD = json.loads((ROOT / "cr293-folded-square.json").read_text())
STOCK = EYE["native"]["stock"]
EPS = 1e-9
UP = [0, 1, 0]
OUT = [0, 0, 1]


def acquire(path):
    return json.loads(next(line.removeprefix("DEFLECTION ") for line in path.read_text().splitlines()
                           if line.startswith("DEFLECTION ")))


def signs(point):
    return signed([point])


def point_sum(origin, basis, components):
    for axis, component in zip(basis, components):
        origin = add(origin, scale(axis, component))
    return origin


def polygon_hit(start, direction, corners):
    a, b, *_, d = corners
    normal = unit(cross(sub(b, a), sub(d, a)))
    denominator = dot(direction, normal)
    if abs(denominator) < EPS:
        return None
    depth = dot(sub(a, start), normal) / denominator
    point = add(start, scale(direction, depth))
    edges = [dot(cross(sub(end, begin), sub(point, begin)), normal)
             for begin, end in zip(corners, corners[1:] + corners[:1])]
    if min(edges) < -EPS:
        return None
    incidence = "edge" if min(edges) <= EPS else "inside"
    return {"depth": depth, "point": signs(point), "incidence": incidence}


def planes(capture):
    glass, monitor = (STOCK[key]["bounds"] for key in ("cb:glass", "cb:monitor"))
    return {
        "Glass_NEAR_native_boundary": depth_face(glass, glass[0][2]),
        "Glass_other_native_boundary": depth_face(glass, glass[1][2]),
        "Monitor_NEAR": depth_face(monitor, monitor[0][2]),
        "NINTH_aperture_NEAR": capture["aperture"][0],
        "NINTH_aperture_REAR": capture["aperture"][1],
    }


def edge_points():
    left, right = [ARCHIVE["pointIds"][label] for label in ("Wall L inner", "Wall R inner")]
    return {"L": left, "CENTER": scale(add(left, right), .5), "R": right}


def inverse_points(origin, direction, sample_depth, apertures):
    result = {}
    for key, corners in apertures.items():
        face = finite(origin, direction, corners)
        face["beyond_gap"] = face.get("depth", -math.inf) > sample_depth + EPS
        result[key] = face
    return result


def boundary_account(points, width):
    left, right = sorted((points["L"], points["R"]))
    return {
        "L_CENTER_R": points,
        "signed_order": ["L", "R"] if points["L"] <= points["R"] else ["R", "L"],
        "unclipped_span_fraction": (right - left)/width,
        "viewport_clipped_span_fraction": max(0, min(width, right)-max(0, left))/width,
        "boundary_residual_px": [left, right-width],
    }


def archive_views(capture):
    """Recreate K-02's existing fixed orthographic crop, separate from its sight rays."""
    result = {}
    edges = edge_points()
    center = edges["CENTER"]
    width, height, ratio = 314, 145, 155
    apertures = planes(capture)
    for name, view in ARCHIVE["views"].items():
        origin = view["origin"]
        forward = unit(sub(center, origin))
        across = unit(cross(forward, UP))
        up = cross(across, forward)
        basis = [across, up, forward]
        samples = {}
        for name_edge, point in edges.items():
            dx, dy, dz = [dot(sub(point, origin), axis) for axis in basis]
            start = point_sum(origin, basis, [dx, dy, 0])
            screen = [width/2+ratio*dx, 77-ratio*dy]
            archived_hits = [dict(hit, face=face) for face, corners in enumerate(ARCHIVE["wallSkin"])
                             if (hit := polygon_hit(start, forward, corners)) is not None and
                             EPS < hit["depth"] < dz-EPS]
            # The archived source also has its independent pinhole sight origin.
            sight_dir = unit(sub(point, origin))
            sight_dist = math.dist(point, origin)
            sight_hits = [dict(hit, face=face) for face, corners in enumerate(ARCHIVE["wallSkin"])
                          if (hit := polygon_hit(origin, sight_dir, corners)) is not None and
                          EPS < hit["depth"] < sight_dist-EPS]
            samples[name_edge] = {
                "point": signs(point), "screen_local_px": screen, "depth": dz,
                "clipped": not (0 <= screen[0] <= width and 0 <= screen[1] <= height),
                "orthographic_stock_before_edge": min(archived_hits, key=lambda hit: hit["depth"], default=None),
                "pinhole_stock_before_edge": min(sight_hits, key=lambda hit: hit["depth"], default=None),
                "orthographic_aperture_and_Monitor": inverse_points(start, forward, dz, apertures),
                "pinhole_aperture_and_Monitor": inverse_points(origin, sight_dir, sight_dist, apertures),
                "exact_orthographic_inverse": signs(point_sum(origin, basis, [dx, dy, dz])),
            }
            assert math.dist(samples[name_edge]["exact_orthographic_inverse"]["A"][0], point) < EPS
        read = boundary_account({label: values["screen_local_px"][0] for label, values in samples.items()}, width)
        result[name] = {
            "source": "K-02 ledge-gap.js • existing held throat pane",
            "origin": signs(origin), "axes_A": basis, "axes_B": [vec(x) for x in basis],
            "projection": "orthographic UV sketch; separate pinhole sight and finite stock",
            "clip_rect_svg": [23 if name == "ledge" else 383, 23, width, height],
            "lateral_bounds_EX_TENT": [-width/(2*ratio), width/(2*ratio)],
            "vertical_bounds_EX_TENT": [(77-height)/ratio, 77/ratio],
            "depth_clips": None, "physical_Screen_binding": None, "boundary_account": read,
            "samples": samples,
        }
        assert read["viewport_clipped_span_fraction"] < 1
    return result


def perspective(view, capture):
    origin = view["origin"]
    right, up, rear = view["axes"]
    forward = scale(rear, -1)
    _, _, width, height = view["screen"]
    p = view["projection"]
    samples = {}
    for label, point in edge_points().items():
        delta = sub(point, origin)
        horizontal, vertical, depth = dot(delta, right), dot(delta, up), dot(delta, forward)
        ndc = None
        px = None
        inverse = None
        if abs(depth) > EPS:
            ndc = [(p[0]*horizontal - p[8]*depth)/depth,
                   (p[5]*vertical - p[9]*depth)/depth, (-p[10]*depth+p[14])/depth]
            px = [(ndc[0]+1)*width/2, (1-ndc[1])*height/2]
            inverse = point_sum(origin, [right, up, forward],
                                [depth*(ndc[0]+p[8])/p[0], depth*(ndc[1]+p[9])/p[5], depth])
            assert math.dist(inverse, point) < EPS
        direction = unit(delta)
        distance = math.dist(point, origin)
        stock = first_stock(origin, direction, distance, STOCK)
        screens = inverse_points(origin, direction, distance, planes(capture))
        samples[label] = {
            "signed": signs(point), "ndc": ndc, "camera_depth": depth, "screen_local_css_px": px,
            "clipped": depth <= EPS or any(abs(x) > 1 for x in ndc),
            "projection_available": ndc is not None,
            "first_opaque_stock": next((x for x in stock if x["stock"] != "cb:glass"), None),
            "actual_native_planes": screens, "inverse": signs(inverse) if inverse else None,
        }
    coords = {name: x["screen_local_css_px"][0] if x["screen_local_css_px"] else None
              for name,x in samples.items()}
    if coords["L"] is not None and coords["R"] is not None:
        summary = boundary_account(coords, width)
    else:
        summary = {"L_CENTER_R": coords, "signed_order": None, "unclipped_span_fraction": None,
                   "viewport_clipped_span_fraction": None, "boundary_residual_px": None}
    usable = all(not x["clipped"] and x["first_opaque_stock"] is None for x in samples.values())
    summary["visible_span_fraction"] = summary["viewport_clipped_span_fraction"] if usable else None
    return {"origin": signs(origin), "axes_A": view["axes"], "axes_B": [vec(x) for x in view["axes"]],
            "boundary_account": summary, "samples": samples}


def current_paired_deflectioning(capture):
    native = capture.get("integrated_deflectioning")
    if native is None:
        return None
    vertex = next(row["point"] for row in EYE["native"]["fold"]["A"]["vertices"]
                  if row["id"] == "vertex/1/3")
    across = EYE["native"]["fold"]["A"]["basis"][0]
    edges = {name: add(vertex, scale(across, delta))
             for name, delta in (("L", -.24), ("CENTER", 0), ("R", .24))}
    views = {}
    # Independently intersect the same finite source points against the native Screen in each view.
    for key, view in native["views"].items():
        here = view["charts"]["A"]
        frame = here["screen"]
        origin, normal = frame[0], unit(cross(sub(frame[1], frame[0]), sub(frame[-1], frame[0])))
        center = scale(add(frame[0], frame[2]), .5)
        horizontal = unit(sub(frame[1], frame[0]))
        vertical = unit(sub(frame[-1], frame[0]))
        width, height = native["screen_size"]
        origin_camera = here["origin"]
        independently = {}
        for row in here["ordered"]:
            edge = edges[row["label"]]
            assert math.dist(edge, row["edge"]) < EPS
            direction = unit(sub(edge, origin_camera))
            depth = dot(sub(origin, origin_camera), normal) / dot(direction, normal)
            point = add(origin_camera, scale(direction, depth))
            projected = sub(point, center)
            u, v = dot(projected,horizontal), dot(projected,vertical)
            distance = math.dist(edge,origin_camera)
            inverse_edge = add(point, scale(direction,distance-depth))
            assert abs(row["u"]-u) < EPS and abs(row["v"]-v) < EPS
            assert math.dist(point,row["screen"]) < EPS and math.dist(inverse_edge,edge) < EPS
            independently[row["label"]] = {"edge":signs(edge),"terminal":signs(point),"u":u,"v":v,
                                            "gap_distance":distance, "screen_distance":depth,
                                            "inverse_gap":signs(inverse_edge),
                                            "clip": abs(u) > width/2 or abs(v) > height/2,
                                            "first_opaque_stock": next((x for x in first_stock(origin_camera,direction,depth,STOCK)
                                                                        if x["stock"] != "cb:glass"),None)}
        u0, u1 = sorted((independently["L"]["u"], independently["R"]["u"]))
        expected = [u0+width/2,u1-width/2]
        assert math.dist(expected,here["residuals"]) < EPS
        assert here["full_width_trial"] is False
        views[key] = {"SCREEN_size":native["screen_size"],"native":here,"independent":independently,
                      "expected_boundary_residuals":expected,
                      "reciprocal_signed_chart":view["charts"]["B"]}
    return {"gap_source":native["source"], "screen_source":native["screen_source"],
            "matched":views,"installed_gap":native["installed_gap"],
            "installed_second_Camera":native["installed_camera_pair"],"directed_HEAD":native["actual_directed_head"]}


def body_and_six(capture):
    three = capture["signed_three"]["A"]
    ground = three["ground"]
    table = capture["table_camera"]["mount"]["origin"]
    xt, yt = three["XT"], three["YT"]
    lifted = add(yt, scale(UP, .05))
    medial = scale(add(xt, lifted), .5)
    centering = scale(UP, -.025)
    marks = {}
    for title, points in {
        "native": three,
        "prepared_lift": {**three, "YT": lifted},
        "centered_prepared": {**three, "XT": add(xt, centering), "YT": add(lifted, centering)},
    }.items():
        marks[title] = {
            key: {"point": signs(value), "height": dot(sub(value, ground), UP),
                  "above_seat": dot(sub(value, three["seat"]), UP),
                  "minus_fixed_camera_A": sub(value, table)}
            for key, value in points.items()
        }
    hip_plan = sub(yt, xt)
    hip_plan[1] = 0
    transverse = unit(hip_plan)
    hip_basis = [transverse, UP, unit(cross(transverse, UP))]
    trials = {}
    # The filed Groundward Gallery's drafted [1,1,0] and the native OUT retain different bearings.
    native_out = capture["outlet_and_up"]["out"]
    level_out = unit(sub(native_out, scale(UP, dot(native_out, UP))))
    for name, outward in {"gallery_XT_45": [1,0,0], "level_OUT_45": level_out}.items():
        trials[name] = {}
        for measure, leg in {"six_inclined": 3*math.sqrt(2), "six_per_leg": 6, "one_per_leg": 1}.items():
            rise = add(ground, scale(UP, leg))
            end = add(rise, scale(outward, leg))
            trials[name][measure] = {"ordered_path": signed([ground,rise,end]),
                                     "inverse_path": signed([end,rise,ground]),
                                     "developed_straight": math.dist(ground,end), "dogleg_extent": 2*leg,
                                     "UP": leg, "OUT": leg}
    eye_bar = EYE["native"]["body"]["A"]["eyeBar"]
    seat = three["seat"]
    up_out = [seat, add(seat, UP), add(add(seat, UP), OUT)]
    register = [3, 2.4, -1.01]
    display_displacement = sub(eye_bar["tip"], register)
    presented = {label: signs(add(three[label], display_displacement))
                 for label in ("XT", "YT", "sacral")}
    for name, displacement in presented.items():
        assert math.dist(sub(displacement["A"][0], display_displacement), three[name]) < EPS
    presentation = {
        "held_Eye_Bar": signed([eye_bar["origin"], eye_bar["tip"]]),
        "fixed_Human_Seat": signs(seat), "fixed_Groundward": signs(ground),
        "copied_Monitor_CENTER": signs(register), "PRETEND_display_translation_A": display_displacement,
        "PRETEND_display_translation_B": vec(display_displacement),
        "inverse_A": scale(display_displacement,-1), "inverse_B": vec(scale(display_displacement,-1)),
        "translated_display_marks": presented, "physical_move": None, "first_installed_receiver": None
    }
    return {"marks": marks, "XT_to_YT_seated_plan_basis_A": hip_basis,
            "XT_to_YT_seated_plan_basis_B": [vec(x) for x in hip_basis],
            "lifted_midpoint": signs(medial), "centering_A": centering, "centering_B": vec(centering),
            "physical_hip_difference": None, "physical_gaze": None, "physical_Seat_motion": None,
            "appointed_six_measure": None, "signed_section_trials": trials,
            "native_inclined_OUT": signed([native_out]), "level_OUT_A": level_out, "level_OUT_B": vec(level_out),
            "prior_cushion_minimum": ARCHIVE["seat"]["cushionMinimum"],
            "independent_calibrated_bobbining_travel": None,
            "Seat_ONE_UP_and_OUT": {
                "source": "AtRestObservationaryNetting offset_from_one",
                "ordered": signed(up_out), "inverse": signed(up_out[::-1]),
                "UP": 1, "OUT": 1, "chord": math.dist(up_out[0],up_out[-1])
            },
            "standing_meets_Bar_display_trial": presentation}


def screen_and_pins(capture):
    faces = planes(capture)
    corners = faces["Monitor_NEAR"]
    screen_center = scale([sum(q[i] for q in corners) for i in range(3)], .25)
    eye = EYE["native"]["body"]["A"]["eye"]["origin"]
    direction = unit(sub(screen_center, eye))
    pin_trial = {label: finite(eye, direction, plane) for label, plane in faces.items()}
    normal = [0, 0, -1]
    near_boundary = faces["Glass_NEAR_native_boundary"]
    reaches = pin_trial["Glass_NEAR_native_boundary"]
    x = reaches["point"]["A"][0]
    reoriented = {
        "same_plane_point": signs(x),
        "outer_NEAR_normal_A": normal, "other_side_normal_A": scale(normal,-1),
        "outer_NEAR_normal_B": vec(normal), "other_side_normal_B": vec(scale(normal,-1)),
        "side_of_eye": dot(sub(eye, near_boundary[0]), normal),
        "side_of_monitor_CENTER": dot(sub(screen_center, near_boundary[0]), normal),
    }
    ground_normal = UP
    within_corners = []
    for point in corners:
        foot = [point[0], 0, point[2]]
        within_corners.append({"corner_and_groundward_normal_projection": signed([point,foot]),
                               "inverse": signed([foot,point]),
                               "right_angle_dot": dot(normal, ground_normal),
                               "axes_A": [[1,0,0], ground_normal, normal],
                               "axes_B": [vec(axis) for axis in ([1,0,0],ground_normal,normal)]})
    authored = {"positions": {"THREE":.003,"FIVE":.005,"SIX":.006,"NINE":.009,"TEN":.010},
                "retained_halves": [[0,.005],[.005,.010]],
                "remaining_after_nine": .001,
                "arithmetic_not_a_stock_transform": [.000625,.000375],
                "stock_depth": .009, "previous_incidence": .009625, "previous_remainder": .000375,
                "ribbon_trial_sides": [-.020,.020], "ribbon_trial_span": .040,
                "arms_and_gap": {"developed_reference": .20, "installed_opening": None},
                "native_NINTH_opening_dimensions": [math.dist(capture["aperture"][0][0],capture["aperture"][0][1]),
                                                  math.dist(capture["aperture"][0][0],capture["aperture"][0][-1])],
                "purchasing_point_binding": None}
    return {"monitor_CENTER": signs(screen_center), "signed_Monitor_ground_perpendicular_at_four_corners": within_corners,
            "detached_CENTER_course": pin_trial, "near_reversed_orientation": reoriented,
            "registered_NINTH_surface_signed": {label:signed(points) for label,points in faces.items()},
            "installed_other_side_receiver": None, "owner_bound_pin": None, "arithmetic_and_opening": authored,
            "earlier_Eye_Bar_control": EYE["computed"]["optics"]["fixed_eye_bar"],
            "earlier_45_deg_ground_to_FIVE": WATER["direction_controls"]["fixed_source_45"],
            "unchanged_crossing_depth_signs": FOLD["signed_section"]["comparisons"]}


def plate(data):
    art = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1040 510" role="img" aria-labelledby="title">',
           '<title id="title">CR-293 paired gap boundaries and three signed marks</title>',
           '<rect width="1040" height="510" fill="#fcfaf4"/>',
           '<g font-family="sans-serif" fill="#203336" font-size="15">',
           '<text x="25" y="39" font-size="23">CR-293 · PRETEND Deflectioning and reciprocal gap limits</text>']

    def text(x, y, label):
        art.append(f'<text x="{x}" y="{y}">{label}</text>')

    for i, (key, view) in enumerate(data["archived_gap_views"].items()):
        x = 30 + 360*i
        boundary = view["boundary_account"]
        text(x, 77, ("Ledge" if key == "ledge" else "Down under") + " · fixed archived crop")
        art.append(f'<rect x="{x}" y="95" width="314" height="145" fill="none" stroke="#52686b"/>')
        for name, point in view["samples"].items():
            px, py = point["screen_local_px"]
            color = {"L":"#176876","CENTER":"#333333","R":"#ac5440"}[name]
            art.append(f'<circle cx="{x+px:.3f}" cy="{95+py:.3f}" r="4.5" fill="{color}"/>')
            text(x+px-7, 153 if name != "CENTER" else 200, name)
        text(x, 269, f'Gap spans {100*boundary["unclipped_span_fraction"]:.3f}% of this pane.')
        text(x, 295, f'Left / right residuals {boundary["boundary_residual_px"][0]:+.2f} / {boundary["boundary_residual_px"][1]:+.2f} px')

    text(30, 350, "Named marks · elevations from A Groundward · Seat and Bar fixed")
    for col, (name, marks) in enumerate(data["three_marks_and_six"]["marks"].items()):
        x = 30 + 325*col
        text(x, 386, name.replace("_", " "))
        for row, key in enumerate(("XT","YT","sacral")):
            text(x, 413 + row*24, f'{key}: +{marks[key]["height"]:.3f} EX-TENT')
    art.append('</g></svg>\n')
    return "\n".join(art)


def main():
    cli = argparse.ArgumentParser()
    cli.add_argument("--runs", type=Path)
    cli.add_argument("--check", action="store_true")
    args = cli.parse_args()
    dest = ROOT / "cr293-pretend-deflectioning.json"
    if args.runs:
        keys = ["glass","water","folded"]
        if (args.runs/"successor.log").exists():
            keys.append("successor")
        captures = {key: acquire(args.runs/f"{key}.log") for key in keys}
    else:
        captures = json.loads(dest.read_text())["native"]
    ordinary = json.loads((ROOT/"cr293-pretend-deflectioning-ordinary.json").read_text())
    camera_frames = [row for row in ordinary["observations"] if "eye" in row]
    newest = captures["folded"]
    assert all(cut["saves"] == newest["saves"] and cut["rails"] == [None]*20 for cut in captures.values())
    data = {
        "native": captures, "archived_gap_views": archive_views(newest), "three_marks_and_six": body_and_six(newest),
        "ordinary_candidate_projections": [
            {"input": view["input"], "door": view["door"], "Eye": perspective(view["eye"], newest),
             "Table": perspective(view["table"], newest)} for view in camera_frames
        ],
        "screen_pin_and_opening": screen_and_pins(newest),
        "integrated_candidate": current_paired_deflectioning(captures.get("successor",{})),
        "inherited_fold": {"Relationings":16, "Cards":10, "signed_COB_RAIL_NIL":20,
                           "shared_projected_FIVE_depths_EX_TENT":[-math.sqrt(8),math.sqrt(8)],
                           "separation_EX_TENT":4*math.sqrt(2),
                           "prepared_Tails":FOLD["native"]["tails"],
                           "owners_bound":None},
        "render_controls": {"signed_split_SVG_px":[-2,2],"zero_gap_SVG_px":[0,0],
                            "global_scale_changes":0,"material_clearance_from_split":None},
        "open": {"same_owner_common_gap_receiver": None, "physical_optical_deflection": "withdrawn",
                 "directed_HEAD": None, "actual_Whole_Screen_fit": None,
                 "installed_Nozzling_tip": None, "loaded_COB_sweep": None},
    }
    outputs = {dest: json.dumps(data, indent=2, sort_keys=True)+"\n",
               dest.with_suffix(".svg"): plate(data)}
    for file, content in outputs.items():
        if args.check:
            assert file.read_text() == content, file
        else:
            file.write_text(content)


if __name__ == "__main__":
    main()
