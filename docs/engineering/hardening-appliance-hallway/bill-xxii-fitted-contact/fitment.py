"""Evaluate dimensioned read-only fitment using the exact native source witness."""
import argparse
import itertools
import json
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Circle, Polygon, Rectangle
import numpy as np
from scipy.optimize import linprog

EPS = 1e-9


def vec(values):
    return np.array(values, dtype=float)


def norm(value):
    return float(np.linalg.norm(value))


def unit(value):
    return value / norm(value)


def bpoint(points):
    x, y, z = np.moveaxis(points, -1, 0)
    return np.stack([x + 3, z + 5.02, .4 - y], axis=-1)


def bvector(points):
    x, y, z = np.moveaxis(points, -1, 0)
    return np.stack([x, z, -y], axis=-1)


def outline(points):
    return points[:-1] if norm(points[0] - points[-1]) < EPS else points


def frame(points):
    border = outline(vec(points))
    edges = np.roll(border, -1, axis=0) - border
    normal = unit(np.cross(edges[0], edges[1]))
    inside = np.cross(normal, edges)
    inside /= np.linalg.norm(inside, axis=1)[:, None]
    return border, normal, inside


def cut(vertices, sheet):
    border, normal, inside = sheet
    depths = (vertices - border[0]) @ normal
    points = [point for point, h in zip(vertices, depths) if abs(h) <= EPS]
    for a, b in itertools.combinations(range(len(vertices)), 2):
        if depths[a] * depths[b] < -EPS ** 2:
            t = depths[a] / (depths[a] - depths[b])
            points.append(vertices[a] + t * (vertices[b] - vertices[a]))
    if not points:
        return None
    points = np.unique(np.round(points, 11), axis=0)
    margins = np.einsum("pej,ej->pe", points[:, None, :] - border, inside)
    return points, margins


def native_spans(letters, width):
    for letter in letters:
        native = letter["native"]
        amount = np.linspace(*letter["interval"], len(native["centerline"])) * width
        edges = vec(native["ribbon"])
        for i in range(len(native["centerline"]) - 1):
            sides = vec(native["faces"][2 + 4*i: 6 + 4*i])
            yield {
                "letter": letter["id"],
                "glyph": letter["letter"],
                "s": list(amount[i:i+2]),
                "cage": np.vstack([sides[:, 0], sides[:, 1]]),
                "ribbon": np.vstack([edges[:, i], edges[:, i+1]]),
                "rotation_normals": [unit(sides[3,0]-sides[0,0]), unit(sides[3,1]-sides[0,1])],
            }


def face_sweep(spans, key, corners):
    a, b = frame(corners), frame(bpoint(corners))
    rows = []
    low_depth, high_depth = float("inf"), -float("inf")
    for span in spans:
        vertices = span[key]
        depth = (vertices-a[0][0])@a[1]
        reflected_depth = (bpoint(vertices)-b[0][0])@b[1]
        assert np.max(np.abs(depth-reflected_depth)) < 1e-8
        low_depth, high_depth = min(low_depth,float(depth.min())), max(high_depth,float(depth.max()))
        result = cut(vertices, a)
        reflected = cut(bpoint(vertices), b)
        if result is None:
            assert reflected is None
            continue
        points, margins = result
        assert reflected is not None
        assert abs(float(margins.min() - reflected[1].min())) < 1e-8
        outside = int(np.count_nonzero(np.min(margins, axis=1) < -EPS))
        rows.append({
            "letter": span["letter"], "glyph": span["glyph"], "sample_s_range": span["s"],
            "cut_A": points, "cut_B": bpoint(points), "min_edge_margin": float(margins.min()),
            "outside_vertices": outside, "cut_extents_in_plane": np.ptp(points @ np.array(
                [unit(a[0][1] - a[0][0]), unit(np.cross(a[1], a[0][1] - a[0][0]))]).T, axis=0),
        })
    return {"A_ordered_corners": a[0], "B_ordered_corners": b[0], "A_normal": a[1],
            "B_normal": b[1], "swept_signed_depth_range": [low_depth,high_depth], "cuts": rows,
            "min_edge_margin": min((r["min_edge_margin"] for r in rows), default=None)}


def stock_sweep(spans, key, stock):
    hits = {}
    for name, solid in stock.items():
        low, high = vec(solid["bounds"])
        contacts = []
        minimum_axis_gap = float("inf")
        for span in spans:
            points = span[key]
            side_gaps = np.maximum(low - points.max(axis=0), points.min(axis=0) - high)
            minimum_axis_gap = min(minimum_axis_gap, float(max(0, side_gaps.max())))
            if max(side_gaps) > EPS:
                continue
            n = len(points)
            center_s = np.repeat(span["s"], n//2)
            left, right = [], []
            for factor, store in [(1, left), (-1, right)]:
                answer = linprog(factor*center_s,
                    A_ub=np.vstack([points.T, -points.T]), b_ub=np.r_[high, -low],
                    A_eq=[np.ones(n)], b_eq=[1], method="highs")
                if answer.success:
                    store.append((float(answer.x @ center_s), answer.x @ points))
            if left and right:
                contacts.append((left[0], right[0], span["letter"]))
        if contacts:
            first = min(contacts, key=lambda row: row[0][0])
            last = max(contacts, key=lambda row: row[1][0])
            hits[name] = {"status": "surveyed box intersection",
                          "first_s": first[0][0], "last_s": last[1][0],
                          "entry_A": first[0][1], "entry_B": bpoint(first[0][1]),
                          "exit_A": last[1][1], "exit_B": bpoint(last[1][1]),
                          "first_letter": first[2], "last_letter": last[2]}
        else:
            hits[name] = {"status": "no box intersection", "axis_separation_floor": minimum_axis_gap}
    return hits


def segment_pair(a, b, p, q):
    d, e = b - a, q - p
    matrix = np.stack([d, -e], axis=1)
    unconstrained = np.linalg.lstsq(matrix, p - a, rcond=None)[0]
    candidates = [unconstrained] if np.all((unconstrained >= 0) & (unconstrained <= 1)) else []
    for u in (0., 1.):
        v = np.clip(np.dot(a + u*d - p, e) / np.dot(e, e), 0, 1)
        candidates.append((u, v))
    for v in (0., 1.):
        u = np.clip(np.dot(p + v*e - a, d) / np.dot(d, d), 0, 1)
        candidates.append((u, v))
    t, u = min(candidates, key=lambda xy: norm(a + xy[0]*d - p - xy[1]*e))
    x, y = a + t*d, p + u*e
    return {"residual": norm(x-y), "a": x, "b": y, "signed_gap_A": x-y,
            "signed_gap_B": bvector(x-y), "subject_t": float(t), "reference_t": float(u)}


def pair_courses(first, second):
    return min((segment_pair(a, b, p, q) for a, b in zip(first, first[1:])
                for p, q in zip(second, second[1:])), key=lambda row: row["residual"])


def point_on(path, extent):
    distance = 0.
    for a, b in zip(path, path[1:]):
        run = norm(b-a)
        if distance + run + EPS >= extent:
            return a + (extent-distance)*unit(b-a)
        distance += run
    raise ValueError("Outside the developed interval")


def shaft_plane(path, sheet):
    border, axis, axes = sheet
    direction = path[1]-path[0]
    t = float(np.dot(border[0]-path[0], axis)/np.dot(direction, axis))
    p = path[0] + t*direction
    return {"t": t, "point_A": p, "point_B": bpoint(p), "signed_direction": float(axis@direction),
            "edge_margins": np.einsum("ij,ij->i", p-border, axes),
            "in_interval": EPS < t <= 1 + EPS}


def finite_centerline(path, sheet):
    border, normal, inward = sheet
    result = []
    extent = 0.
    for i, (a,b) in enumerate(zip(path,path[1:])):
        direction = b-a
        signed = float(normal@direction)
        if abs(signed) > EPS:
            t = float(normal@(border[0]-a)/signed)
            if -EPS <= t <= 1+EPS:
                p = a+t*direction
                margins = np.einsum("ij,ij->i",p-border,inward)
                result.append({"segment":i,"t":t,"s":extent+t*norm(direction),
                               "point_A":p,"point_B":bpoint(p),"edge_margins":margins,
                               "signed_forward_product":signed,
                               "directed_finite":bool(t>EPS and signed>EPS and margins.min()>EPS)})
        extent += norm(direction)
    return result


def cage_thickness(head, ribbons):
    border, axis, edge_tests = frame(head["opening"])
    along, across, depth = vec(head["frame"]["basis"])
    center = vec(head["openingCenter"])
    # Oblique section on the Cage plane under axial movement.
    projected = lambda axis_vector: axis_vector - along * (axis @ axis_vector) / (axis @ along)
    width_coeff = np.abs(edge_tests @ projected(across))
    depth_coeff = np.abs(edge_tests @ projected(depth))
    no_profile = np.einsum("ij,ij->i", center-border, edge_tests)
    widths = sorted({round(x, 6) for x in ribbons})
    candidates = []
    for width in widths:
        strip = no_profile - width*width_coeff/2
        positive = bool(np.min(strip) > 0)
        limit = float(np.min(strip[depth_coeff > EPS]/depth_coeff[depth_coeff > EPS])) if positive else 0.
        candidates.append({"width": width, "plane_strip_margins": strip,
                           "maximum_centered_rectangular_thickness": 2*limit, "strip_inside": positive})
    return {"plane_normal": axis, "A_source_frame": head["frame"], "opening_edge_distances": no_profile,
            "normalized_direction_dot": float(axis @ along), "capacity_alternatives": candidates,
            "mount_or_working_tolerance": None}


def with_thickness(spans, value):
    rows = []
    for row in spans:
        ribbon = row["ribbon"]
        up_from, up_toward = row["rotation_normals"]
        shift = np.repeat([up_from, up_toward], 2, axis=0) * (value/2)
        # Interleave each end's positive and negative cap vertices so that
        # stock_sweep assigns both of those vertices the same source station.
        vertices = np.vstack([ribbon[:2]+shift[:2], ribbon[:2]-shift[:2],
                              ribbon[2:]+shift[2:], ribbon[2:]-shift[2:]])
        rows.append({**row,"thick_coupon":vertices})
    return rows


def point_on_reference(point, reference):
    best = None
    for a,b in zip(reference, reference[1:]):
        delta = b-a
        t = float(np.clip((point-a)@delta / (delta@delta),0,1))
        q = a+t*delta
        candidate = norm(point-q), q, t
        if best is None or candidate[0] < best[0]:
            best = candidate
    return {"residual": best[0], "point_A":point, "reference_A":best[1],
            "point_B":bpoint(point), "reference_B":bpoint(best[1]),
            "signed_gap_A":point-best[1], "signed_gap_B":bvector(point-best[1]), "reference_t":best[2]}


def r59_bore(route, u, v, table):
    center = vec(table["center"])

    def swept_radius(width, thickness):
        offsets = vec([a*width*u/2 + b*thickness*v/2
                       for a,b in ((-1,-1),(1,-1),(1,1),(-1,1))])
        hull = np.vstack([route[0]+offsets, route[-1]+offsets])
        lower, upper = table["underside"], table["top"]
        candidates = [p for p in hull if lower <= p[1] <= upper]
        for boundary in (lower, upper):
            for a,b in itertools.combinations(hull,2):
                if (a[1]-boundary) * (b[1]-boundary) < -EPS**2:
                    t = (boundary-a[1])/(b[1]-a[1])
                    candidates.append(a+t*(b-a))
        point = max(candidates,key=lambda p:norm((p-center)[[0,2]]))
        return norm((point-center)[[0,2]]), point

    def limit(which):
        low, high = 0., 1.
        for _ in range(45):
            trial = (low+high)/2
            width, thickness = (trial, 0.) if which == "width" else (.12, trial)
            if swept_radius(width,thickness)[0] < table["bore"]:
                low = trial
            else:
                high = trial
        return low

    rows = {}
    for name, w, t in [("registered_wide_strip",.36,0.),("narrow_source_reference",.12,0.),
                       ("narrow_at_Cage_oblique_limit",.12,.015309466219074598)]:
        extent, witness = swept_radius(w,t)
        rows[name] = {"width":w,"thickness":t,"maximum_radius_while_in_table_slab":extent,
                      "signed_inner_bore_margin":table["bore"]-extent,"witness_A":witness,"witness_B":bpoint(witness)}
    return {"tests":rows,"maximum_zero_thickness_width":limit("width"),
            "maximum_depth_for_registered_narrow_width":limit("thickness"),
            "native_bore_radius":table["bore"],"fit_and_support_appointment":None}


def fitment(data):
    road, head = vec(data["road"]["path"]), data["cage"]["head"]
    total = data["road"]["developed"]
    spans = list(native_spans(data["letters"], total))
    theta = data["squares"][0]
    r59 = data["harbor_issuing"]["A"]
    registered = vec(r59["prepared_route"])
    inlet = vec([3.42, 1.55, -2.18])
    sequence = {
        "upper_minus45": theta["pivot_upper"], "lower_minus45": theta["pivot_lower"],
        "upper_neutral": data["squares"][1]["pivot_upper"], "upper_plus45": data["squares"][2]["pivot_upper"],
        "saved_TWO": data["owners"][1]["receiver_A"]["corners"], "R59_FOUR": r59["boundary"],
        "FIFTH_entry_outer": data["fifth"]["A"]["entry"]["outer"],
        "FIFTH_entry_opening": data["fifth"]["A"]["entry"]["inner"],
        "FIFTH_exit_outer": data["fifth"]["A"]["exit"]["outer"],
        "FIFTH_exit_opening": data["fifth"]["A"]["exit"]["inner"],
    }
    sections = {name:{key:face_sweep(spans,key,face) for key in ("cage","ribbon")}
                for name,face in sequence.items()}
    width_at = lambda letter: max(norm(a-b) for a,b in zip(*vec(letter["native"]["ribbon"])))
    widths = [width_at(letter) for letter in data["letters"]]
    prepared_widths = data["owners"][1]["head_tail"]["carrier"]["widthRegistrations"]
    width_limit = max(widths)
    opening = frame(head["opening"])
    physical_side = min(norm(a-b) for a,b in zip(opening[0], np.roll(opening[0],-1,axis=0)))
    normal_diagonal_limit = np.sqrt(2)*physical_side-width_limit
    # Propagate the limiting Cage-normal design thickness solely as a geometric
    # upper-bound coupon. It is not the actual mounted thickness.
    thickness = with_thickness(spans, normal_diagonal_limit)
    # Capacity coupon at R59 uses the actual measured range of the civic strip
    # and the native one-unit Cage outline, offered along the existing R59 axis.
    u, v, n = vec(r59["prepared_basis"])
    axis = unit(registered[-1]-registered[0])
    assert abs(float(axis@n)-1) < EPS
    square = vec([s*u+t*v for s,t in ((-.5,-.5),(.5,-.5),(.5,.5),(-.5,.5))])
    wide_strip = vec([-u, u])*max(widths)/2
    coupon_spans = [{"letter": "R59 capacity coupon", "glyph": None, "s": [0,norm(registered[-1]-registered[0])],
                     "cage": np.vstack([registered[0]+square, registered[-1]+square]),
                     "ribbon": np.vstack([registered[0]+wide_strip, registered[-1]+wide_strip])}]
    coupling = {key:face_sweep(coupon_spans,key,r59["boundary"]) for key in ("cage","ribbon")}
    upper_border, upper_normal, _ = frame(theta["pivot_upper"])
    r59_upper_distances = (registered-upper_border[0]) @ upper_normal
    assert np.min(r59_upper_distances) > 0
    road_stock = {key:stock_sweep(spans, key,data["supporting_stock"]) for key in ("cage","ribbon")}
    r59_stock = {key:stock_sweep(coupon_spans,key,data["supporting_stock"]) for key in ("cage","ribbon")}
    thick_stock = stock_sweep(thickness, "thick_coupon", data["supporting_stock"])
    thick_sheets = {name:face_sweep(thickness,"thick_coupon",sequence[name])
                    for name in ("upper_minus45","lower_minus45","saved_TWO","R59_FOUR")}
    structural_table = data["couch_table"]
    slab = data["supporting_stock"]["cb:table"]["bounds"]
    table_contact_checks = {}
    for key in ("ribbon","cage"):
        witness = vec(r59_stock[key]["cb:table"]["exit_A"])
        center = vec(structural_table["center"])
        r = norm((witness-center)[[0,2]])
        table_contact_checks[key] = {
            "point_A": witness, "point_B": bpoint(witness), "radius_at_box_witness":r,
            "within_registered_annular_profile":bool(structural_table["bore"] < r < structural_table["radius"])}
    table_contact_checks["profile"] = {x:structural_table[x] for x in ("center","bore","radius","top","underside")}
    table_contact_checks["surveyed_stock_slab"] = slab
    derived_opening = frame(head["opening"])
    native_shaft = vec(data["cage"]["native_needle_survey"])
    reference_edge = vec(theta["seam"])
    shaft_d = unit(native_shaft[1]-native_shaft[0])
    pin = vec(data["owners"][1]["head_tail"]["tail"]["point"])
    prior_zero = vec([3.,2.4,-1.])
    stage_a = vec(data["seventh"]["A"]["corners"])
    stage_b = vec(data["seventh"]["B"]["corners"])
    centers = stage_a.mean(axis=0), stage_b.mean(axis=0)
    bump_medium = vec(data["collars"]["A"]["xtTowardYt"])
    bump_little = vec(data["collars"]["A"]["ytTowardYt"])
    head_s = vec([point_on(road, s) for s in (0,.01)])
    tail_s = vec([point_on(road, s) for s in (total-.01,total)])
    assert norm(head_s[1]-head_s[0]) > .00999999
    assert norm(tail_s[1]-tail_s[0]) > .00999999
    assert sections["upper_minus45"]["ribbon"]["cuts"], "the registered projected strip must meet upper"
    assert sections["saved_TWO"]["ribbon"]["cuts"], "the strip must reach the endpoint section"

    centerline_flags = {key:finite_centerline(road,frame(corners)) for key,corners in sequence.items()}
    reversed_upper = finite_centerline(road[::-1],frame(sequence["upper_minus45"]))
    assert sum(row["directed_finite"] for row in centerline_flags["upper_minus45"]) == 1
    assert not any(row["directed_finite"] for row in reversed_upper)
    seam_edge = finite_centerline(vec([[3,1.1,-2],[3,1.1,0]]),frame(sequence["upper_minus45"]))
    assert len(seam_edge)==1 and not seam_edge[0]["directed_finite"]
    return {
        "centerline_and_adverse": {"by_plane":centerline_flags,"reversed_upper":reversed_upper,"shared_seam_edge":seam_edge},
        "needle_and_cage": {
            "survey_shaft_A": native_shaft, "survey_shaft_B": bpoint(native_shaft), "survey_axis_A": shaft_d,
            "shaft_length": norm(native_shaft[1]-native_shaft[0]),
            "survey_shaft_to_opening_plane": shaft_plane(native_shaft,derived_opening),
            "survey_shaft_to_Cage_rim": pair_courses(native_shaft, vec(head["opening"])),
            "Cage_opening_A": derived_opening[0], "Cage_opening_B": bpoint(derived_opening[0]),
            "opening_edge_lengths": np.linalg.norm(np.roll(derived_opening[0],-1,axis=0)-derived_opening[0],axis=1),
            "existing_unmounted_body_to_cage": head["proposedVoiceTransform"],
            "source_Cage_leading_cap_A": head["leadingCap"], "source_Cage_cap_depths": head["capSignedDepths"],
            "source_Cage_rim_margins": head["capRimMargins"],
            "centered_cage_axis_capacity": cage_thickness(head,widths + prepared_widths),
            "face_normal_diagonal_capacity": {
                "relative_rotation_degrees":float(np.degrees(np.arccos(opening[1] @ vec(head["frame"]["basis"][0])))),
                "in_plane_roll_degrees":45., "opening_side":physical_side, "retained_wide_strip":width_limit,
                "max_centered_thickness_at_zero_working_margin":normal_diagonal_limit,
                "strip_only_edge_margin":(physical_side-width_limit/np.sqrt(2))/2,
                "position_fixed_A":head["openingCenter"],"position_fixed_B":bpoint(vec(head["openingCenter"])),
                "mounted_turn_and_support":None,
            },
            "head_toe": head["toe"], "exact_contacted_mark_and_supported_loading": None,
        },
        "section_sweeps": sections, "actual_course_stock": road_stock,
        "dimensioned_thick_coupon": {
            "dimension_source":"Upper bound of centered .36 u strip on the native .30 × .30 Cage face with diagonal roll",
            "width":width_limit, "tested_thickness":normal_diagonal_limit,
            "cuts":thick_sheets,"stock":thick_stock,"mounted_material":None},
        "R59": {
            "A": registered, "B": bpoint(registered), "axis_A": axis, "axis_B": bvector(axis),
            "length": norm(registered[-1]-registered[0]), "two_thirds": registered[1], "three_thirds": registered[-1],
            "signed_distance_to_upper_plane_at_three_four_five":r59_upper_distances,
            "minimum_signed_distance_to_upper_plane":float(np.min(r59_upper_distances)),
            "directed_route_to_actual_road": pair_courses(registered, road),
            "two_thirds_to_medium": pair_courses(registered[:2], bump_medium),
            "two_thirds_to_little": pair_courses(registered[:2], bump_little),
            "at_two_thirds_to_medium": point_on_reference(registered[1],bump_medium),
            "at_two_thirds_to_little": point_on_reference(registered[1],bump_little),
            "registered_table_profile_check":table_contact_checks,
            "through_Table_bore":r59_bore(registered,u,v,structural_table),
            "road_medium": pair_courses(road,bump_medium), "road_little": pair_courses(road,bump_little),
            "terminal_to_provisional_tail_gap_A": registered[-1]-prior_zero,
            "terminal_to_provisional_tail_gap_B": bvector(registered[-1]-prior_zero),
            "terminal_to_provisional_tail_distance": norm(registered[-1]-prior_zero),
            "capacity_only": coupling, "stock": r59_stock,
            "actual_issuing_sections_or_contact_registered": None,
        },
        "seventh_and_gauge": {
            "min_upper_vertical_bound_minus_inlet": 1.536-inlet[1],
            "seventh_center_A": centers[0], "owner_B_center_in_B_chart": centers[1],
            "mapped_center_residual": norm(bpoint(centers[0])-centers[1]),
            "mapped_SEVENTH_corners_max_residual": float(np.linalg.norm(bpoint(stage_a)-stage_b,axis=1).max()),
            "current_SEVENTH_native_interpolation_centers": [
                {"fraction":row["fraction"],"centroid_A":vec(row["A"]).mean(axis=0),
                 "centroid_B":vec(row["B"]).mean(axis=0),
                 "same_owner_A_to_B_inverse_residual":float(np.linalg.norm(bpoint(vec(row["A"]))-vec(row["B"]),axis=1).max())}
                for row in data["seventh"]["existing_interpolation_family"]],
            "hypothetical_relative_shift_on_signed_plane_normal": .014/np.sqrt(2),
            "same_hypothesis_opposite_007_bound": .014, "actual_applied_moves": None,
            "road_reference_seam_min_distance": pair_courses(road,reference_edge),
            "closest_road_to_fixed_Gauge": pair_courses(road,vec(data["gauge"]["fixed"]["section"])),
            "registered_Footing_Ceiling": data["framing"]["A"]["ceiling"],
            "finite_upper_top_high_at_minus45": float(np.max(vec(theta["pivot_upper"])[:,1])),
            "computed_return_to_saved_center": road[-1],
            "literal_saved_center_match": norm(road[-1]-vec(data["owners"][1]["receiver_A"]["origin"])),
            "actual_Tail_end": pin,
        },
        "paired_point_zero_one": {
            "existing_Road_first_interval": [0,.01], "first_A": head_s, "first_B": bpoint(head_s),
            "existing_Road_final_interval": [total-.01,total],"final_A": tail_s,"final_B": bpoint(tail_s),
            "actual_Tip_patch_or_stitched_Toe": None,
        },
    }


def plate(data, result, output):
    ink, blue, teal, red, ochre, slate = "#172f39", "#236596", "#097a73", "#a44036", "#a66d19", "#62757a"
    fig=plt.figure(figsize=(15,11.7),facecolor="#f7f5ef")
    grid=fig.add_gridspec(2,6,left=.07,right=.967,bottom=.10,top=.852,hspace=.50,wspace=.72)
    plan, elev = fig.add_subplot(grid[0,:3]),fig.add_subplot(grid[0,3:])
    cax, uax, rax = [fig.add_subplot(grid[1,i:i+2]) for i in (0,2,4)]
    fig.text(.07,.951,"Dimensioned contact and finite passage",size=24,weight="semibold",color=ink)
    fig.text(.07,.911,"Bill XXII  /  Exact native geometry  /  TURN ZERO  /  AT REST YELLOW",size=12,color=slate)
    fig.text(.07,.882,"The .36 ribbon coupon clears upper FOUR and saved TWO in the measured stock envelope. The whole Cage interferes and the R59 route remains separately blocked.",size=9.6,color=slate)
    road=vec(data["road"]["path"])
    r59=vec(data["harbor_issuing"]["A"]["prepared_route"])
    upper=vec(data["squares"][0]["pivot_upper"])
    lower=vec(data["squares"][0]["pivot_lower"])
    seam=vec(data["squares"][0]["seam"])
    shaft=vec(result["needle_and_cage"]["survey_shaft_A"])
    opening=vec(data["cage"]["head"]["openingCenter"])
    table=result["R59"]["registered_table_profile_check"]["profile"]

    def setup(ax,title,xlabel,ylabel):
        ax.set_facecolor("#fdfbf6")
        ax.set_title(title,loc="left",fontweight="semibold",color=ink,pad=11)
        ax.set(xlabel=xlabel,ylabel=ylabel)
        ax.grid(color="#dce2dd",lw=.65)
        ax.set_axisbelow(True)
        for spine in ax.spines.values():
            spine.set_color("#bac6c2")

    def line(ax,path,dims,color,**kw):
        x, y = vec(path)[:, list(dims)].T
        ax.plot(x,y,color=color,**kw)

    def tag(ax,p,dims,label,color,offset):
        xy = vec(p)[list(dims)]
        ax.scatter(*xy,s=23,color=color,zorder=7)
        ax.annotate(label,xy,xytext=offset,textcoords="offset points",color=color,
            fontsize=8,ha="left" if offset[0]>=0 else "right",
            bbox={"facecolor":"#fdfbf6","alpha":.91,"edgecolor":"none","pad":1.5},
            arrowprops={"arrowstyle":"-","color":color,"lw":.7},zorder=9)

    setup(plan,"A   Native plan · source and routes","Native X (u)","Native Z (u)")
    dims=(0,2)
    plan.add_patch(Polygon(upper[:,dims],facecolor=teal,edgecolor=teal,alpha=.11))
    plan.add_patch(Polygon(lower[:,dims],facecolor=red,edgecolor=red,alpha=.09))
    plan.add_patch(Circle(vec(table["center"])[list(dims)],table["radius"],facecolor=ochre,edgecolor=ochre,alpha=.11))
    plan.add_patch(Circle(vec(table["center"])[list(dims)],table["bore"],facecolor="#fdfbf6",edgecolor=ochre,linewidth=1.3))
    line(plan,seam,dims,slate,lw=1.2)
    line(plan,road,dims,ink,lw=2,marker=".",label="Authored Road")
    line(plan,r59,dims,ochre,lw=2,ls="--",label="R59 THREE→FOUR→FIVE")
    line(plan,shaft,dims,red,lw=2)
    tag(plan,opening,dims,"CAGE opening",teal,(7,-12))
    tag(plan,shaft[0],dims,"Survey Needle",red,(8,14))
    tag(plan,road[-1],dims,"Saved TWO",blue,(8,15))
    tag(plan,r59[1],dims,"TWO THIRDS",ochre,(7,12))
    tag(plan,[3.42,1.55,-2.18],dims,"Surveyed Harbor inlet",ochre,(-8,18))
    plan.set(xlim=(.7,7.72),ylim=(-4,2.0),aspect="equal")
    plan.legend(loc="upper left",fontsize=8,frameon=False)

    setup(elev,"B   Native elevation · quarter and support","Native Z (u)","Native Y (u)")
    dims=(2,1)
    line(elev,upper[0:4:3],dims,teal,lw=4,label="Upper FOUR at −45°")
    line(elev,lower[0:4:3],dims,red,lw=4,label="Lower FOUR")
    line(elev,road,dims,ink,lw=2,marker=".")
    line(elev,r59,dims,ochre,lw=1.8,ls="--")
    for key,color in [("cb:monitor",red),("cb:table",ochre)]:
        lo, hi = vec(data["supporting_stock"][key]["bounds"])
        elev.add_patch(Rectangle(lo[list(dims)],*(hi-lo)[list(dims)],
                                 facecolor=color,edgecolor=color,alpha=.18))
    tag(elev,seam[0],dims,"S-E-A-M Y=1.10",red,(17,10))
    tag(elev,r59[0],dims,"THREE / Table Y=3.00",ochre,(-13,15))
    tag(elev,road[-1],dims,"Saved TWO",blue,(13,13))
    elev.axhline(6,color=slate,lw=1.2,ls=":")
    elev.text(-3.8,6.12,"Cubical Framing ceiling Y=6.00",color=slate,fontsize=8.5)
    elev.set(xlim=(-4.1,2.08),ylim=(-1.82,6.4))
    elev.legend(loc="upper right",bbox_to_anchor=(.98,.91),fontsize=8,frameon=False)

    setup(cax,"C   Cage opening","Local U (u)","Local V (u)")
    cage=result["needle_and_cage"]
    cax.add_patch(Rectangle((-.15,-.15),.30,.30,edgecolor=ink,facecolor="none",lw=2))
    e=np.sqrt(.5); normal=np.array([e,e]); across=np.array([-e,e])
    thick=cage["face_normal_diagonal_capacity"]["max_centered_thickness_at_zero_working_margin"]
    p=vec([i*.18*normal+j*thick/2*across for i,j in ((-1,-1),(1,-1),(1,1),(-1,1))])
    cax.add_patch(Polygon(p,facecolor=teal,edgecolor=teal,alpha=.3,label="Diagonal test coupon"))
    border, normal_3d, _ = frame(cage["Cage_opening_A"])
    u_3d = unit(border[1] - border[0])
    v_3d = np.cross(normal_3d,u_3d)
    along_3d, across_3d, _ = vec(cage["centered_cage_axis_capacity"]["A_source_frame"]["basis"])
    oblique = across_3d - along_3d * (normal_3d@across_3d)/(normal_3d@along_3d)
    end = .18 * vec([oblique@u_3d,oblique@v_3d])
    cax.plot([-end[0],end[0]],[-end[1],end[1]],color=red,ls="--",lw=1.9,label="Current .36 oblique strip")
    cax.text(-.142,-.193,"Opening .30 × .30",color=ink,fontsize=8.5)
    cax.set(xlim=(-.45,.45),ylim=(-.35,.35),aspect="equal")
    cax.legend(loc="lower right",fontsize=7.3,frameon=False)

    def local_sheet(ax,name,face,groups):
        setup(ax,name,"Signed face U (u)","Signed face V (u)")
        a,n,_=frame(face)
        u=unit(a[1]-a[0]); v=unit(np.cross(n,u)); transform=np.array([u,v]).T
        b=(a-a[0]) @ transform
        ax.add_patch(Polygon(b,edgecolor=ink,facecolor="none",lw=1.6))
        for rows,color,label in groups:
            points=np.vstack([r["cut_A"] for r in rows])
            q=(points-a[0]) @ transform
            ax.scatter(q[:,0],q[:,1],s=7,color=color,alpha=.65,label=label)
        ax.set_aspect("equal")
        ax.legend(loc="upper right",bbox_to_anchor=(.98,.97),fontsize=7.2,frameon=False)

    upper_rows=result["section_sweeps"]["upper_minus45"]
    local_sheet(uax,"D   Authored sweep at upper FOUR",upper_rows["cage"]["A_ordered_corners"],
        [(upper_rows["cage"]["cuts"],red,"1 u Cage"),(result["dimensioned_thick_coupon"]["cuts"]["upper_minus45"]["cuts"],teal,".36 × .06426 coupon")])
    r59_rows=result["R59"]["capacity_only"]
    local_sheet(rax,"E   R59 FOUR capacity coupon",r59_rows["cage"]["A_ordered_corners"],
        [(r59_rows["cage"]["cuts"],ochre,"Prepared 1 u Cage"),(r59_rows["ribbon"]["cuts"],teal,"Prepared .36 strip")])
    fig.text(.07,.039,"Cage and Table limits are geometric comparisons. R59’s .36 strip intersects the structural Table annulus. No new mount, contact or issued material is registered.",fontsize=9,color=slate)
    fig.savefig(output,dpi=164,facecolor=fig.get_facecolor())
    plt.close(fig)


def condensed(data, result):
    def compact(section):
        cuts=section["cuts"]
        selected=[]
        if cuts:
            for item in (cuts[0],min(cuts,key=lambda cut:cut["min_edge_margin"]),cuts[-1]):
                if not any(cut is item for cut in selected):
                    selected.append(item)
        return {**section,"cut_count":len(cuts),"cuts":selected}
    summary={**result}
    summary["section_sweeps"]={key:{kind:compact(section) for kind,section in rows.items()}
                              for key,rows in result["section_sweeps"].items()}
    coupon=result["dimensioned_thick_coupon"]
    summary["dimensioned_thick_coupon"]={**coupon,"cuts":{key:compact(value) for key,value in coupon["cuts"].items()}}
    natives={k:v for k,v in data.items() if k not in ("letters","gauge","cage","couch_table","framing")}
    natives["native_letter_addresses"]=[{key:row[key] for key in ("id","index","letter","interval","allocation")}
                                        for row in data["letters"]]
    natives["gauge"]={k:v for k,v in data["gauge"].items() if k!="native_scope"}
    natives["framing"]={k:v for k,v in data["framing"].items() if k!="footing_stock_trials"}
    return {"native":natives,"fitment":summary,"full_rings_and_cuts":"Reproduce with contact-native.exs and fitment.py without --summary."}


def json_value(value):
    if isinstance(value, np.ndarray):
        return value.tolist()
    raise TypeError(type(value))


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("native", type=Path)
    parser.add_argument("evidence", type=Path)
    parser.add_argument("--plate", type=Path)
    parser.add_argument("--summary",action="store_true")
    args = parser.parse_args()
    data = json.loads(args.native.read_text())
    result = fitment(data)
    packet=condensed(data,result) if args.summary else {"native":data,"fitment":result}
    args.evidence.write_text(json.dumps(packet, default=json_value, indent=2)+"\n")
    if args.plate:
        plate(data, result, args.plate)


if __name__ == "__main__":
    main()
