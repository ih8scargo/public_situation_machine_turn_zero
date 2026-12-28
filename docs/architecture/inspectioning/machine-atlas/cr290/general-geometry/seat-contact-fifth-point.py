"""Recompute the Station 25 Seat-contact supplement and render the signed Plating."""
import argparse
import json
import math
import runpy
from html import escape
from pathlib import Path

ROOT = Path(__file__).resolve().parent
DATA = ROOT / "seat-contact-fifth-point.json"
PLATE = ROOT / "seat-contact-fifth-point.svg"
BODY = ROOT.parents[1] / "third/human/body-witness.json"
EPS = 1e-9

geometry = runpy.run_path(str(ROOT / "groundward-six.py"))
add, sub, scale, dot, cross, unit, average, c, ci, vector, rotate, half_turn, cut = (
    geometry[name] for name in
    ("add", "sub", "scale", "dot", "cross", "unit", "average", "c", "c_inverse",
     "direction", "yaw", "half_turn", "line_face")
)
UP = [0, 1, 0]


def read(path):
    return json.loads(path.read_text())


def signed(points):
    b = [c(p) for p in points]
    return {"A": points, "B_chart": b, "inverse_A": [ci(p) for p in b],
            "max_inverse_error": max(math.dist(p, ci(q)) for p, q in zip(points, b))}


def pivot(point, origin, axis, degrees):
    return add(origin, rotate(sub(point, origin), axis, math.radians(degrees)))


def nearest_segment(point, a, b):
    axis = sub(b, a)
    t = max(0, min(1, dot(sub(point, a), axis) / dot(axis, axis)))
    return add(a, scale(axis, t))


def contact_patch(points, pan, plane):
    edges = [sub(points[1], points[0]), sub(points[-1], points[0])]
    area = math.hypot(*cross(*edges))
    signed_gaps = [p[1] - plane for p in points]
    plan_margin = min(min(p[i] - pan[0][i], pan[1][i] - p[i]) for i in (0, 2) for p in points)
    coplanar = max(map(abs, signed_gaps)) <= EPS
    return {"ordered_corners": signed(points), "center": signed([average(points)]),
            "winding_normal_A": unit(cross(*edges)), "winding_normal_B": vector(unit(cross(*edges))),
            "area": area, "edge": math.hypot(*edges[0]), "plan_margin": plan_margin,
            "signed_corner_gaps": signed_gaps, "finite_coplanar_area": area if coplanar and plan_margin >= 0 else 0,
            "gap": "coplanar" if coplanar else ("separation" if min(signed_gaps) > 0 else
                                                "penetration" if max(signed_gaps) < 0 else "straddles"),
            "pressure": None, "loaded_contact": None}


def face_z(stock, z):
    (x0, y0, _), (x1, y1, _) = stock
    return [[x0, y0, z], [x1, y0, z], [x1, y1, z], [x0, y1, z]]


def hand_trials(body, hips, scissor):
    rows = {}
    for name, trial in body["hands"].items():
        target = trial["target"]
        # The historical Human consumer uses LEFT for Wheel and RIGHT for the other targets.
        match = "L" if name == "grip to Wheel" else "R"
        points = [body["landmarks"][match+end] for end in ("shoulder", "elbow", "wrist", "fingers")]
        joints = [math.dist(a, b) for a, b in zip(points, points[1:])]
        wrist, digit = points[-2:]
        nearest = nearest_segment(target, wrist, digit)
        hand_radius = next(r for name, *_, r in body["segments"] if name == match+" hand")
        posed_clearance = math.dist(target, nearest) - hand_radius
        margin = trial["outer_reach"] - math.dist(points[0], target)
        assert math.isclose(margin, trial["margin"], abs_tol=EPS)
        rows[name] = {**trial, "side": match, "shoulder_wrist_digit": signed(points),
                      "segment_lengths": joints, "archive_envelope_margin": margin,
                      "rigid_chain_length_plus_hand_radius": sum(joints) + hand_radius,
                      "nearest_hand_centerline": signed([nearest]),
                      "capsule_clearance_trial": posed_clearance,
                      "archive_surface_minus_capsule": trial["posed_surface_distance"]-posed_clearance,
                      "actual_contact": None}
    held = rows["grip to held Needle"]["margin"]
    return {"rows": rows, "held_minus_left_hip_x": held-hips["L"]["delta_A"][0],
            "scissoring_minus_held": scissor-held,
            "one_750_minus_archived_cage_clearance": 1.75-rows["grip to local Cage"]["posed_surface_distance"],
            "hand_receiver": None}


def doors(source):
    rows = source["rooming"]
    start = [6, 1.63, -2]
    results = []
    for index, row in enumerate(rows):
        opposite = rows[(index+4) % 8]
        end = add(start, scale(opposite["source_bearing"], -1))
        face = row["corners"]
        ray = cut(start, end, face)
        width = math.dist(face[0], face[1])
        u = ray["uv"][0]
        margin = min(u, 1-u)*width
        assert ray["t"] > 0
        assert ray["inside"] == (margin >= 0)
        inverse = cut(ray["point_A"], start, face)
        results.append({"door": row["id"], "source": row["source"], "opposite_bearing": opposite["id"],
                        "finite_face": signed(face), "ray_start": signed([start]),
                        "unit_direction_A": sub(end, start), "unit_direction_B": vector(sub(end, start)),
                        "ray": ray, "finite_jamb_margin": margin, "inverse_through_hit": inverse,
                        "forward_distance": ray["t"], "directed_own_first_receipt_source": row["opening"],
                        "filed_first_eye_and_light": row["first_optics"], "mounted": row["mounted"]})
    expected = [-.259684, .292519, .122880, -.187553, .338959, -.284101, -.620923, .146613]
    assert all(abs(row["finite_jamb_margin"] - n) < 8e-7 for row, n in zip(results, expected))
    assert sum(r["ray"]["inside"] for r in results) == 4
    return results


def compute(captured):
    exact = captured["native"]
    body = read(BODY)
    previous = read(ROOT / "groundward-six.json")
    standing = read(ROOT / "standing-geometry.json")
    u13 = read(ROOT / "u13-center.json")
    frame = captured["frame"]
    stock = captured["stock"]
    archive = body["landmarks"]
    seat, sacral, ground, eye = (frame[k] for k in ("seat", "sacral", "groundward", "eye"))
    pan, glass = (stock[k]["bounds"] for k in ("cb:seat", "cb:glass"))
    plate_height = pan[1][1]
    cap = exact["charts"]["A"]["groundward"]["cap"]
    here = previous["computed"]["groundward"]
    corners = cap["face"]["corners"]
    inclined = here["inclined_four"]["corners"]
    cap_low, cap_high = stock["cb:seat-back"]["bounds"]
    lower_glass = [[x, glass[0][1], z] for x,z in
                   ((glass[0][0],glass[0][2]), (glass[0][0],glass[1][2]),
                    (glass[1][0],glass[1][2]), (glass[1][0],glass[0][2]))]
    height = corners[0][1]
    assert math.isclose(height-plate_height, .65)
    assert math.isclose(height-eye[1], .12)

    patches = {side: contact_patch(points, pan, plate_height) for side, points in body["contactPatches"].items()}
    assert all(math.isclose(p["finite_coplanar_area"], .0144) for p in patches.values())
    l_center,r_center = (patches[side]["center"]["A"][0] for side in ("L", "R"))
    contact_metrics = {"midpoint": signed([average([l_center,r_center])]),
                       "centre_spacing": math.dist(l_center, r_center),
                       "half": patches["L"]["edge"]/2, "third": patches["L"]["edge"]/3,
                       "interior_gap": min(v[0] for v in body["contactPatches"]["L"])-max(v[0] for v in body["contactPatches"]["R"]),
                       "outer_span": max(v[0] for v in body["contactPatches"]["L"])-min(v[0] for v in body["contactPatches"]["R"]),
                       "lateral_pan_margin": min(p["plan_margin"] for p in patches.values()),
                       "p_to_rear_depth": min(v[2] for v in body["contactPatches"]["L"])-sacral[2],
                       "p_to_midpoint_depth": l_center[2]-sacral[2],
                       "midpoint_to_seat_axis_depth": seat[2]-l_center[2],
                       "historical_hip_above_contact": archive["hip"][1]-plate_height,
                       "nominal_pan": signed([[x,plate_height,z] for x,z in
                                              ((pan[0][0],pan[0][2]), (pan[0][0],pan[1][2]),
                                               (pan[1][0],pan[1][2]), (pan[1][0],pan[0][2]))])}
    hips = {}
    for side, label in (("L", "left"), ("R", "right")):
        p = frame["hips"][label]
        hips[side] = {"source": "civic-registration.json#/registration/hips", "current": signed([p]),
                      "archive": signed([archive[side+"hip"]]), "delta_A": sub(p,archive[side+"hip"]),
                      "sacral_to_hip": signed([sacral, p])}
    trials = []
    for motion, origin, axis, angles in (
        ("held Sacral pitch about +X", sacral, [1,0,0], [-45,-1,0,1,45]),
        ("archive seated yaw about UP", seat, UP, [-180,-90,-45,0,45,90,180])
    ):
        for angle in angles:
            transformed = lambda p: pivot(p, origin, axis, angle)
            revert = lambda p: pivot(p, origin, axis, -angle)
            sections = {side:contact_patch([transformed(p) for p in sequence], pan, plate_height)
                        for side, sequence in body["contactPatches"].items()}
            named = {side:transformed(h["current"]["A"][0]) for side,h in hips.items()}
            inverse = max(math.dist(revert(transformed(p)), p)
                          for patch in body["contactPatches"].values() for p in patch)
            trials.append({"motion":motion,"degrees":angle,"source_axis_A":axis,"axis_B":vector(axis),
                           "pivot":signed([origin]),"patches":sections,"hips":signed([named["L"],named["R"]]),
                           "YT_minus_XT_height_in_prepared_L_to_R_read": named["R"][1]-named["L"][1],
                           "inverse_residual":inverse})
            assert inverse < EPS
    archive_rows = {}
    for key,p in archive.items():
        opposite = half_turn(p, seat)
        assert math.dist(opposite, body["reciprocalLandmarks"][key]) < EPS
        archive_rows[key] = {"A":p,"archive_R":opposite,"C":c(p),"C_after_R":c(opposite),"active_own_join":None}
    assert [k for k,v in archive_rows.items() if math.dist(v["A"],v["archive_R"]) < EPS] == ["eye"]
    current = {**archive,"Lhip":hips["L"]["current"]["A"][0],"Rhip":hips["R"]["current"]["A"][0]}
    segments = [{"name":name,"endpoints":signed([archive[a],archive[b]]),"ids":[a,b],"archive_length":math.dist(archive[a],archive[b]),
                 "current_reference_length":math.dist(current[a],current[b]),"radius":radius}
                for name,a,b,radius in body["segments"]]
    assert len(segments) == 15
    thigh_left, thigh_right = [r["current_reference_length"] for r in segments if "thigh" in r["name"]]
    thigh_difference = thigh_left-thigh_right
    assert math.isclose(thigh_difference,.039459640,abs_tol=EPS)

    scissor = .42-1.5*(16/59)
    assert math.isclose(scissor,.013220339,abs_tol=EPS)
    hands = hand_trials(body, hips, scissor)
    head = {}
    neck = archive["neck"]
    for key in ("head","mouth","eye","Leye","Reye","Lear","Rear"):
        p = archive[key]
        moved = pivot(pivot(p,neck,[1,0,0],-40),neck,UP,-35)
        restored = pivot(pivot(moved,neck,UP,35),neck,[1,0,0],40)
        assert math.dist(restored,p)<EPS
        head[key] = {"unposed_and_pose":signed([p,moved]),"inverse_A":restored,"neck_radius":math.dist(p,neck)}
    workshop = u13["charts"]["A"]["workshop"]
    cage = u13["charts"]["A"]["centers"]["cage"]
    glass_faces = [face_z(glass,z) for z in (glass[0][2],glass[1][2])]
    winding = u13["charts"]["A"]["winding"]
    baseline = winding[0]["point"]["a"]
    maximum = max(winding, key=lambda row: row["point"]["a"][1])
    from_max = maximum["point"]["a"]
    assert maximum["degrees"] == 720 and math.isclose(from_max[1]-baseline[1], 2)
    projected = []
    for side, patch in body["contactPatches"].items():
        for ordinal,p in enumerate(patch,1):
            over = [p[0],height,p[2]]
            across = [p[0],plate_height,glass[1][2]+1]
            projected.append({"side":side,"source_corner":ordinal,"corner":signed([p]),
                              "vertical_to_1_750":signed([p,over]),"cap":cut(p,over,corners),
                              "inclined_four":cut(p,over,inclined),
                              "direct_horizontal_glass":[cut(p,across,f) for f in glass_faces],
                              "aim_through_workshop_center_glass":[cut(p,workshop["center"],f) for f in glass_faces],
                              "aim_through_cage_center_glass":[cut(p,cage,f) for f in glass_faces],
                              "from_prepared_maximum":{"source_line":signed([from_max,p]),
                                                       "cap":cut(from_max,p,corners),
                                                       "lower_glass":cut(from_max,p,lower_glass),
                                                       "inclined_four":cut(from_max,p,inclined)},
                              "installed_u13_path":None,"tenth_receiver":None})
    control_owners = {}
    for office,chart in (("XT", "A"),("YT","B")):
        witness = exact["charts"][chart]["groundward"]["cap"]
        control_owners[office] = {"reference_chart":chart,"owner_local_holding":None,"same_occurrence":None,
                                  "four_stock_operands":witness["columns"],"authorized_support":None,
                                  "appointed_role_for_each":None,"directed_tenth_receiver":None}
    assert all(len(x["four_stock_operands"])==4 for x in control_owners.values())
    assert all(r["inclined_four"]["inside"] for r in projected)
    assert all(not r["cap"]["inside"] for r in projected)
    assert all(not cutrow["inside"] for r in projected for cutrow in r["aim_through_workshop_center_glass"])

    for row in projected:
        trial = row["from_prepared_maximum"]
        assert not trial["cap"]["inside"] and not trial["lower_glass"]["inside"]
        assert trial["inclined_four"]["inside"] and trial["inclined_four"]["t"] > 1
    counts = standing["derived"]["counts"]
    occurrence = counts["actuarial"]["occurrence_rows"]
    body_counts = {"historical_named":len(archive_rows),
                   "current_gallery_refs":counts["currently_presented_landmarks"],
                   "ordinary_card_roles":len(captured["ordinary_body_roles"]),
                   "actuarial_occurrences":occurrence["identified"],"actuarial_joined":occurrence["registered_source"],
                   "raw_nil_ids":standing["derived"]["five_raw_nil_joins"]}
    hip_gap = max(p[2]-sacral[2] for patch in body["contactPatches"].values() for p in patch)
    first_pan_bottom_degrees = math.degrees(math.asin((plate_height-pan[0][1])/hip_gap))
    yaw_radius = max(math.hypot(p[0]-seat[0],p[2]-seat[2])
                     for patch in body["contactPatches"].values() for p in patch)
    contact_metrics.update({"continuous_yaw_max_radius":yaw_radius,
                            "continuous_yaw_min_radial_clearance":.35-yaw_radius,
                            "first_reaches_pan_bottom_degrees_positive_pitch":first_pan_bottom_degrees})
    wm = captured["wm"]
    w_points, waist_points = wm["wedge"]["seam"],wm["waist"]
    wm_gap = [sub(w,waist) for w,waist in zip(w_points,waist_points)]
    assert all(math.isclose(gap[1],1.3) for gap in wm_gap)
    difference_from_face = abs(cage[0]-ground[0])
    return {"datum":{"ground":signed([ground]),"seat":signed([seat]),"sacral":signed([sacral]),"eye":signed([eye]),
                    "pan":pan,"stock_cap":{"bounds":[cap_low,cap_high],"ordered_top":signed(corners)},
                    "glass_lower":signed(lower_glass),"inclined_four":signed(inclined),"fixed_six":here["native_fixed_SIX"],
                    "candidate_here":here["candidate_here_A"],"candidate_next":here["candidate_next_A"],"grounded_four":here["grounded_four"]},
            "contact_squares":patches,"contact_measures":contact_metrics,"hips":hips,"signed_pose_trials":trials,
            "elevations":{"cap_above_contact":height-plate_height,"cap_above_eye":height-eye[1],"both_office_controls":control_owners,
                          "eight_lower_corner_trials":projected,"ordinary_tenth":captured["card_tenth"],
                          "native_reverse_glass":previous["computed"]["body"]["scissor"]["glass_both_depths"],
                          "sacral_depth_times_four":(.175*4),"native_rise_times_four":(1.75*4)},
            "body":{"counts":body_counts,"source_keys":archive_rows,"segments":segments,"thigh_difference":thigh_difference,
                    "remainder_to_point04":.04-thigh_difference,"hands":hands,"neck":signed([neck]),"head":head,
                    "fixed_controls":{"eye":signed([eye]),"bar":previous["computed"]["body"]["scissor"]["bar_A"],
                                      "camera":previous["table_and_camera"],"rear_cup":standing["archive_voicing_companions"]}},
            "u13":{"ordinal":13,"display":14,"normalized_center":.5,"reserved_one":1,
                   "separate_windings":winding,"cage_center":signed([cage]),
                   "highest_prepared":{"station":maximum["degrees"],"datum_and_maximum":signed([baseline,from_max]),
                                       "rise_from_first":from_max[1]-baseline[1]},
                   "cage_center_x_gap_to_stanchion_axis":difference_from_face,
                   "prepared_workshop":workshop,"mounted_height":u13["original"]["maximum_projectioning_height"],
                   "mounted_finite_line":u13["original"]["actual_return"]["finite_line"],
                   "material_fifth_point":None,"authorized_stanchion_join":None,
                   "structural_fifth":{s:row["fifth_structural"] for s,row in exact["charts"].items()}},
            "roomings":{"door_trials":doors(captured),
                        "constant_jamb":{"run_zero":.42/(16/59),"bounds":[[d,.42-d*16/59] for d in (1.50,3,4.6)]},
                        "reciprocal":exact["reciprocal"]["adjustments"]},
            "wm_seam":{"reliable_w":signed(w_points),"waist":signed(waist_points),
                       "waist_to_w_A":wm_gap,"waist_to_w_B":[vector(gap) for gap in wm_gap],
                       "inverse_order":signed(list(reversed(w_points))),
                       "lip_discrepancy":wm["wedge"]["lip_discrepancy"],
                       "same_owner_five_strokes":None,"loaded_join":wm["joint"]["actualPinning"]},
            "common_I":previous["computed"]["body"]["common_I_appointee"],
            "ribbon_24_27_30":previous["computed"]["ribbon"],
            "aft_repinning":None}


def verify_integrated(result, captured):
    """Check the independently computed points against the changed ordinary reader."""
    def near_point(expected, actual):
        assert math.dist(expected, actual) < EPS

    for chart, reading in captured.items():
        chart_key = "A" if chart == "A" else "B_chart"
        trial_point = "point_A" if chart == "A" else "point_B"
        assert reading["owner_binding"] is None and reading["independently_filed_b"] is None
        assert reading["contact_pressure"] is None and reading["load"] is None
        for side, patch in result["contact_squares"].items():
            integrated = reading["patches"][side]
            assert math.isclose(integrated["finite_contact_area"], patch["finite_coplanar_area"])
            for expected, actual in zip(patch["ordered_corners"][chart_key], integrated["corners"]):
                near_point(expected, actual)
            for expected, returned in zip(patch["ordered_corners"]["A"], integrated["native_inverse"]):
                near_point(expected, returned)
        for pose in reading["pitch"]:
            trial = next(t for t in result["signed_pose_trials"]
                         if t["motion"] == "held Sacral pitch about +X" and t["degrees"] == pose["degrees"])
            assert abs(trial["YT_minus_XT_height_in_prepared_L_to_R_read"]-pose["yt_minus_xt"]) < EPS
            for side, patch in trial["patches"].items():
                for expected, actual in zip(patch["signed_corner_gaps"], pose["patches"][side]["corner_pan_heights"]):
                    assert abs(expected-actual) < EPS
        for name, hand in reading["hands"].items():
            archived_trial = result["body"]["hands"]["rows"][name]
            assert math.isclose(hand["margin"], archived_trial["archive_envelope_margin"], abs_tol=EPS)
            assert hand["contact"] is None
        prepared = reading["prepared"]
        maximum = result["u13"]["highest_prepared"]
        assert prepared["maximum"]["degrees"] == maximum["station"]
        near_point(maximum["datum_and_maximum"][chart_key][1], prepared["maximum"]["point"])
        near_point(maximum["datum_and_maximum"][chart_key][0], prepared["height_datum"])
        assert math.isclose(prepared["maximum"]["elevation"], maximum["rise_from_first"])
        assert all(prepared[key] is None for key in
                   ("fifth_point", "owner_local_join", "highest_installed", "fitted_tenth"))
        for trial in result["elevations"]["eight_lower_corner_trials"]:
            landings = prepared["lower_corner_trials"][trial["side"]][trial["source_corner"]-1]["landings"]
            for surface, native in landings.items():
                computed = trial["from_prepared_maximum"][surface]
                assert native["inside"] == computed["inside"]
                assert not native["on_segment"]
                assert abs(native["parameter"]-computed["t"]) < EPS
                near_point(computed[trial_point], native["point"])


def plating(result):
    shapes = []
    sea, ink, rust, mint, gold = "#146461", "#183845", "#aa4f3d", "#e1efea", "#aa731e"

    def label(x,y,txt,size=13,kind="",color=ink):
        shapes.append(f'<text x="{x}" y="{y}" class="{kind}" font-size="{size}" fill="{color}">{escape(txt)}</text>')

    def stroke(coords, color, width=2, fill="none", dashed=False, closed=False):
        tag = "polygon" if closed else "polyline"
        points = " ".join(f"{x:.2f},{y:.2f}" for x,y in coords)
        dash = ' stroke-dasharray="6 5"' if dashed else ""
        shapes.append(f'<{tag} points="{points}" fill="{fill}" stroke="{color}" stroke-width="{width}"{dash}/>')

    def mark(position, color, radius=4):
        x,y = position
        shapes.append(f'<circle cx="{x:.2f}" cy="{y:.2f}" r="{radius}" fill="{color}" stroke="#fffdf8" stroke-width="1"/>')

    def panel(x,y,w,h,number,title,subtitle):
        shapes.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="10" fill="#fffdf8" stroke="#d0dbd5"/>')
        label(x+24,y+32,number,12,"caps",sea)
        label(x+65,y+32,title,20,"title")
        label(x+24,y+58,subtitle,12)

    def legend(x,y,color,txt):
        stroke([(x,y-4),(x+22,y-4)],color,2.5)
        label(x+30,y,txt,12)

    label(32,37,"MACHINE ATLAS  /  CR-292  /  STATION 25",13,"caps",sea)
    label(32,78,"Two Seat contact Squares and the FIFTH POINT",34,"title")
    label(32,106,"Native EX-TENTS · signed source comparisons · Bill Green XXVI · AT REST YELLOW",14)

    contact = result["contact_squares"]
    measures = result["contact_measures"]
    refs = result["datum"]
    pan = measures["nominal_pan"]["A"]
    cap = refs["stock_cap"]["ordered_top"]["A"]
    glass = refs["glass_lower"]["A"]
    four = refs["inclined_four"]["A"]
    sacral = refs["sacral"]["A"][0]
    eye = refs["eye"]["A"][0]
    seat = refs["seat"]["A"][0]
    ground = refs["ground"]["A"][0]
    hips = [result["hips"][side]["current"]["A"][0] for side in ("L","R")]

    panel(32,134,420,450,"01","Plan","A: +X to the right, +Z toward the top")
    plan = lambda p: (242+346*(p[0]-3), 355-346*(p[2]+3))
    stroke(list(map(plan,pan)),sea,2,mint,closed=True)
    stroke(list(map(plan,cap)),rust,2,"#f0d9cf",closed=True)
    stroke([plan([2.64,0,-3]),plan([3.36,0,-3])],sea,1,dashed=True)
    stroke([plan([3,0,-3.36]),plan([3,0,-2.64])],sea,1,dashed=True)
    for side, color in (("L",sea),("R",gold)):
        patch = contact[side]
        pp = list(map(plan,patch["ordered_corners"]["A"]))
        stroke(pp,color,2,"#fff5d9" if side=="R" else "#9dcfcb",closed=True)
        cx,cy=plan(patch["center"]["A"][0])
        mark((cx,cy),color,3)
        label(cx-3,cy-10,side,12,"strong",color)
    x,y = plan(sacral)
    mark((x,y),rust)
    label(x+9,y+15,"P",12,"strong",rust)
    mark(plan(seat),ink)
    label(60,242,"PAN",12,"caps",sea)
    label(60,506,"Seat-back stock",12,"strong",rust)
    label(56,538,".120 each   ·   .350 centers   ·   .230 clear gap",13,"strong")
    label(56,560,"Top overlap .0144 square EX-TENT per side",12)

    panel(472,134,720,450,"02","Elevation","A: +Z to the right, +Y up · B′: +Y′ right, −Z′ up")
    elev = lambda p: (586+188*(p[2]+3.4), 482-111*p[1])
    stroke([elev([0,0,-3.55]),elev([0,0,-.83])],sea,2)
    stroke([elev(ground),elev(seat)],sea,3)
    stroke([elev([0,1.75,-3.4]),elev([0,1.75,-1.02])],rust,1,dashed=True)
    stroke(list(map(elev,[cap[0],[0,1.10,-3.4],[0,1.10,-3.34],[0,1.75,-3.34]])),rust,2,"#f0d9cf",closed=True)
    stroke(list(map(elev,[glass[0],[0,3.05,-1.034],[0,3.05,-1.025],glass[1]])),sea,2,"#c3e5e1",closed=True)
    stroke([elev(four[0]),elev(four[3])],gold,2.5)
    stroke([elev([0,1.1,-3.15]),elev([0,1.1,-3.03])],ink,5)
    for point,color in ((sacral,rust),(eye,ink),(ground,sea)):
        mark(elev(point),color)
    label(649,466,"G",13,"strong",sea)
    label(669,297,"Eye",12,"strong")
    label(670,382,"Contact y=1.100",12,"strong")
    label(548,268,"CAP",12,"strong",rust)
    label(1042,291,"Lower Glass",12,"strong",sea)
    label(799,251,"Inclined FOUR center",12,"strong",gold)
    label(496,537,"Equal ordinate: A y=1.750   /   B z′=−1.350",13,"strong")
    label(496,560,"The CAP, inclined FOUR and Glass occupy three separate depths.",12)

    panel(32,605,728,395,"03","Oblique","A native sources and stock · comparison lines carry their own endpoints")
    oblique = lambda p: (370+97.68*(p[0]-3)+39.6*(p[2]+3),
                         876-46.2*p[1]-16.8*(p[2]+3)+11.2*(p[0]-3))
    stroke(list(map(oblique,four)),gold,1.6,"#fbf4de",closed=True)
    stroke(list(map(oblique,pan)),sea,1.5,mint,closed=True)
    stroke(list(map(oblique,cap)),rust,2,"#f0d9cf",closed=True)
    stroke([oblique(ground),oblique(seat)],sea,3)
    for side,color in (("L",sea),("R",gold)):
        stroke(list(map(oblique,contact[side]["ordered_corners"]["A"])),color,1.6,mint,closed=True)
    stroke(list(map(oblique,[hips[0],sacral,hips[1]])),rust,2)
    for point in [ground,seat,sacral,*hips]:
        mark(oblique(point),ink,3.5)
    for row in result["elevations"]["both_office_controls"]["XT"]["four_stock_operands"]:
        stroke(list(map(oblique,row["forward"])),rust,1.25,dashed=True)
    stroke(list(map(oblique,glass)),sea,2,mint,closed=True)
    legend(56,944,rust,"CAP’s four vertical controls and Hip–Sacral THREE")
    legend(56,968,gold,"Inclined FOUR")
    legend(262,968,sea,"Pan, contact Squares, lower Glass and Stanchion")

    panel(780,605,412,395,"04","Signed readback","Same source A and C(A) · appointed owners retain their own scope")
    label(804,694,"C(x,y,z) = (x+3, z+5.02, .4−y)",15,"strong")
    label(804,724,"CAP rise     A (0, +1.750, 0)",14)
    label(804,747,"                     B (0, 0, −1.750)",14)
    label(804,779,"Sacral pitch about +X",13,"caps",sea)
    label(804,805,"−45° separates both Squares from the Pan.",13)
    label(804,829,"+45° penetrates the fixed Pan top plane.",13)
    label(804,855,"YT minus XT at −45° ≈ +.042976",13,"strong")
    label(804,890,"First missing loaded joint",13,"caps",rust)
    label(804,916,"Owner-local contact, supporting pose and ordered",13)
    label(804,936,"FIFTH POINT / U13 receiver at that occurrence.",13)
    label(804,966,"Geometric controls carry no assigned mounted mate.",12)

    return ('<svg xmlns="http://www.w3.org/2000/svg" width="1224" height="1032" viewBox="0 0 1224 1032" '
            'role="img" aria-labelledby="title desc"><title id="title">Two Seat contact Squares and FIFTH POINT</title>'
            '<desc id="desc">Signed plan, elevation and oblique of the two Seat contacts, Hip–Sacral reference, '
            'CAP, lower Glass and inclined FOUR, with separate native and owner-local scope.</desc>'
            '<style>text{font-family:system-ui,sans-serif}.title,.strong{font-weight:650}'
            '.caps{font-weight:700;letter-spacing:1px}</style><rect width="1224" height="1032" fill="#f1f5f0"/>'
            + "".join(shapes) + "</svg>\n")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    packet = read(DATA)
    packet["signed"] = compute(packet["captured"])
    if "changed_native" in packet:
        verify_integrated(packet["signed"], packet["changed_native"])
    written = json.dumps(packet, ensure_ascii=False, sort_keys=True, indent=2) + "\n"
    svg = plating(packet["signed"])
    if args.check:
        assert DATA.read_text() == written, "Seat contact JSON changed"
        assert PLATE.read_text() == svg, "Seat contact Plating changed"
    else:
        DATA.write_text(written)
        PLATE.write_text(svg)
    print("Two contact Squares · 8 lower corners · 4 signed rises per chart · 15 segments · 8 Door trials")


if __name__ == "__main__":
    main()
