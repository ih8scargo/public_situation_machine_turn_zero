"""Plate exact source geometry and independently verify the scoped comparisons."""

import argparse
import json
import math
from html import escape
from pathlib import Path

ROOT = Path(__file__).parent
DATA = ROOT / "groundward-six.json"
PLATE = ROOT / "groundward-six.svg"
TOL = 1e-9


def add(a, b):
    return [x + y for x, y in zip(a, b)]


def sub(a, b):
    return [x - y for x, y in zip(a, b)]


def scale(v, k):
    return [x * k for x in v]


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def cross(a, b):
    return [a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0]]


def unit(v):
    return scale(v, 1 / math.hypot(*v))


def average(points):
    return [sum(axis) / len(points) for axis in zip(*points)]


def c(p):
    x, y, z = p
    return [x+3, z+5.02, .4-y]


def c_inverse(p):
    x, y, z = p
    return [x-3, .4-z, y-5.02]


def direction(v):
    x, y, z = v
    return [x, z, -y]


def yaw(p, axis, angle):
    return add(add(scale(p, math.cos(angle)), scale(cross(axis, p), math.sin(angle))),
               scale(axis, dot(axis, p)*(1-math.cos(angle))))


def half_turn(p, center):
    return [2*center[0]-p[0], p[1], 2*center[2]-p[2]]


def line_face(a, b, corners):
    origin = corners[0]
    u, v = sub(corners[1], origin), sub(corners[3], origin)
    normal = unit(cross(u, v))
    vector = sub(b, a)
    denominator = dot(normal, vector)
    if abs(denominator) < TOL:
        return {"kind": "parallel", "normal": normal, "signed_origin_gap": dot(sub(a, origin), normal)}
    t = dot(sub(origin, a), normal) / denominator
    point = add(a, scale(vector, t))
    d = sub(point, origin)
    uv = [dot(d, u)/dot(u, u), dot(d, v)/dot(v, v)]
    in_face = all(-TOL <= value <= 1+TOL for value in uv)
    position = "behind" if t < 0 else "beyond" if t > 1 else "within"
    return {"kind": "finite_plane_cut", "t": t, "point_A": point, "point_B": c(point),
            "uv": uv, "inside": in_face, "position": position, "normal": normal}


def ground_and_cap(source):
    world = source["world"]
    frames = {r["id"]: r for r in world["groundward"]["references"]}
    here, next_ = (frames[key]["points"] for key in ("HERE", "NEXT"))
    ground, seat = source["card_geometry"]["A"]["stanchion"]
    m = average(world["six"])
    midway = average([average(here), average(next_)])
    assert all(p[1] == 0 for p in here + next_)
    assert math.dist(average(here), ground) < TOL
    assert midway == [3, 0, 0]
    assert average(world["eight"])[::2] == m[::2] == [4.5, -2.5]
    shared_edge = [p for p in here if p in next_]
    assert len(shared_edge) == 2 and math.dist(*shared_edge) == 6
    squares = {r["id"]: r for r in source["card_geometry"]["A"]["squares"]}
    floor, inclined = (squares[r] for r in ("grounded-HERE", "constitutional:HERE"))
    four = floor["corners"]
    assert abs(math.dist(four[0], four[2]) - 4*math.sqrt(2)) < TOL
    assert math.dist(*world["fixed"]["flat"]["endpoints"]) == 6
    native_low, native_high = world["six"]
    overlap = [min(max(p[i] for p in here), native_high[i])
               - max(min(p[i] for p in here), native_low[i]) for i in (0, 2)]
    margins = {"x_near": min(p[0] for p in four)-native_low[0], "x_far": native_high[0]-max(p[0] for p in four),
               "z_near": min(p[2] for p in four)-native_low[2], "z_far": native_high[2]-max(p[2] for p in four)}
    [x0, _, z0], [x1, height, z1] = source["stock"]["cb:seat-back"]["bounds"]
    cap = [[x0,height,z1], [x1,height,z1], [x1,height,z0], [x0,height,z0]]
    cap_normal = unit(cross(sub(cap[1],cap[0]), sub(cap[3],cap[0])))
    assert cap_normal == [0, 1, 0]
    cap_pairs = []
    for index, top in enumerate(cap, 1):
        foot = [top[0], 0, top[2]]
        b_start, b_top = c(foot), c(top)
        assert abs(dot(sub(b_top,b_start),[0,0,-1])-1.75)<TOL
        assert math.dist(c_inverse(b_top),top)<TOL
        other = half_turn(top, seat)
        cut = line_face(foot, top, inclined["corners"])
        cap_pairs.append({
            "address_A": f"cap:top/{index}/A", "address_B": f"cap:top/{index}/B",
            "phase": "source-backed native stock comparison", "A": [foot,top], "B_chart": [b_start,b_top],
            "C_after_R_candidate": [c(half_turn(foot,seat)),c(other)],
            "C_after_R_separation":math.dist(b_top,c(other)),
            "elevation_A": dot(sub(top,foot),cap_normal),
            "elevation_B": dot(sub(b_top,b_start),direction(cap_normal)),
            "vertical_cut_on_inclined_plane": cut,
            "equal_elevation_depth_ray_to_inclined": line_face(top,add(top,[0,0,4]),inclined["corners"]),
            "occupying_owner_A": None, "occupying_owner_B": None, "human_appointed_mate": None
        })
    assert len(cap_pairs)==4
    pan_low, pan_high = source["stock"]["cb:seat"]["bounds"]
    sacral = source["body_frame"]["sacral"]
    return {
        "candidate_here_A": here, "candidate_next_A": next_,
        "candidate_here_B": [c(p) for p in here], "candidate_next_B": [c(p) for p in next_],
        "shared_edge_A": shared_edge, "shared_edge_B": [c(p) for p in shared_edge],
        "shared_midpoint_A": midway, "shared_midpoint_B": c(midway),
        "centers_A": {"H": ground, "M_plan": [m[0],0,m[2]], "NEXT": average(next_)},
        "grounded_four": floor, "inclined_four": inclined,
        "native_fixed_SIX": world["six"], "native_EIGHT": world["eight"], "native_flat_SIX": world["fixed"]["flat"],
        "native_six_overlap_here": {"plan_spans":overlap, "square_extents":math.prod(overlap)},
        "groundward_four_margin_to_native_SIX": margins,
        "width_trials": {"half_each_side":3, "H_centered_x":[ground[0]-3,ground[0]+3],
            "M_centered_x":[m[0]-3,m[0]+3], "M_centered_relative_to_original_H":[m[0]-3-ground[0],m[0]+3-ground[0]],
            "H_centered_near_native_six_overhang":native_low[0]-(ground[0]-3),
            "height":None,"actual_support":None,"appointed_tenth_corners":None},
        "cap": {"source":"source-world.json#/stock/cb:seat-back", "normal_A":cap_normal,
                "normal_B":direction(cap_normal),"pairs":cap_pairs,
                "elevation_match_depth_range":[inclined["center"][2]-z1,inclined["center"][2]-z0],
                "dimensions":[x1-x0,z1-z0], "sum_four_ordinates":sum(row["elevation_A"] for row in cap_pairs),
                "actual_4_to_4_owner_join": None},
        "pan_sacral": {"pan_depth":pan_high[2]-pan_low[2],"sacral_from_pan_rear":sacral[2]-pan_low[2],
            "seat_to_sacral_A":sub(sacral,seat),"seat_to_sacral_B":direction(sub(sacral,seat))}
    }


def body_and_pointing(source, plan, inherited):
    archive = source["archived_body"]
    landmarks = archive["landmarks"]
    seat = source["body_frame"]["seat"]
    assert len(landmarks)==29 and set(landmarks)==set(archive["reciprocalLandmarks"])
    rows = []
    for name, p in landmarks.items():
        r = half_turn(p,seat)
        assert math.dist(r,archive["reciprocalLandmarks"][name])<TOL
        assert math.dist(half_turn(c_inverse(c(r)),seat),p)<TOL
        rows.append({"id":name,"A_archived":p,"grounded_A":[p[0],0,p[2]],"height_from_ground":p[1],
                     "relative_to_sacral_A":sub(p,source["body_frame"]["sacral"]),
                     "R_archived_world":r,"C_chart":c(p),"C_after_R":c(r),
                     "same_place_after_R":math.dist(p,r)<TOL,"independent_loaded_B":None})
    assert [row["id"] for row in rows if row["same_place_after_R"]]==["eye"]
    eye = landmarks["eye"]
    assert math.dist(average([landmarks["Leye"],landmarks["Reye"]]),eye)<TOL
    common = plan["shared_midpoint_A"]
    assert [*inherited["denominators"]["occurrence_rows"].values()][:3]==[29,29,24]
    bar = source["card_geometry"]["A"]["bar"]
    forward = source["pointing"]["outComparison"]
    backward = source["pointing"]["reciprocalComparison"]
    lo, hi = source["stock"]["cb:glass"]["bounds"]
    faces = [[ [lo[0],lo[1],z],[hi[0],lo[1],z],[hi[0],hi[1],z],[lo[0],hi[1],z] ]
              for z in (lo[2],hi[2])]
    eye_ray = source["card_geometry"]["A"]["standing"]["two"]["forward"]
    cuts = [{key:line_face(*course, face) for key,course in
             (("filed_bar",bar),("forward_pointer",forward),("reciprocal_pointer",backward),("eye_ray",eye_ray))}
            for face in faces]
    p_axis = unit(sub(forward[1],forward[0]))
    b_axis = unit(sub(bar[1],bar[0]))
    b_closest = add(bar[0],scale(b_axis,dot(sub(forward[0],bar[0]),b_axis)))
    parameter = dot(sub(b_closest,forward[0]),p_axis)
    point_on_pointer_line = add(forward[0],scale(p_axis,parameter))
    clamped = add(forward[0],scale(p_axis,max(-source["pointing"]["extent"],min(source["pointing"]["extent"],parameter))))
    return {
        "body_rows":rows,"center_keys":sum(p[0]==seat[0] for p in landmarks.values()),
        "common_eye_A":eye,"eye_height_above_seat":eye[1]-seat[1],
        "matched_archive_landmarks":29,"ordinary_display_references_previous_scope":31,
        "actuarial_scope":inherited["denominators"],
        "common_I_appointee":{"candidate_ground_center":common,"eye_to_ground_center":sub(common,eye),
            "comparison_distance":math.dist(eye,common),"parallel_up_axis_plan_separation":math.dist(eye[::2],common[::2]),
            "appointed_native_I_line":None,"through_center_support":None},
        "scissor":{"bar_A":bar,"bar_B":[c(p) for p in bar],"forward_A":forward,
            "forward_B":[c(p) for p in forward],"reverse_A":backward,"reverse_B":[c(p) for p in backward],
            "oriented_axis_angle_degrees":math.degrees(math.acos(dot(b_axis,p_axis))),
            "infinite_lines_closest_points":[b_closest,point_on_pointer_line],
            "infinite_lines_minimum_distance":math.dist(b_closest,point_on_pointer_line),
            "filed_segments_closest_points":[b_closest,clamped],
            "filed_segments_minimum_distance":math.dist(b_closest,clamped),
            "glass_both_depths":cuts,"shared_bodily_issued_mate":None}
    }


def room_control(data, ground):
    one,five = (data["rooming"][i] for i in (0,4))
    h,m = (ground["centers_A"][key] for key in ("H","M_plan"))
    A,B = one["survey"],five["survey"]
    table = data["table_and_camera"]["invariant_camera"]
    half_h = half_turn(h,m)
    assert math.dist(half_h[::2],table[::2])<TOL
    assert one["opposite"]["cut_residual"]<TOL and five["opposite"]["cut_residual"]<TOL
    assert math.dist(half_turn(B["center"],m),A["center"])>2.79
    reverse_bearing=B["from_h"]+180
    adjustment=A["from_h"]-reverse_bearing
    assert abs(adjustment-15.1729153455)<TOL
    rays=data["room_rays"]
    assert abs(rays["from_original_eye"]["jamb_margin"]+.8274576271186435)<TOL
    assert abs(rays["from_turned_plan_eye"]["jamb_margin"]+.25968412251551204)<TOL
    assert rays["original_eye_forward_aim"]["incidence"]["inside"]
    assert rays["original_eye_opposite_sense"]["incidence"]["parameter"] < 0
    original = rays["from_original_eye"]["origin"]
    d = rays["from_original_eye"]["direction"]
    both_yaw_senses = {}
    for sign in [1,-1]:
        changed = yaw(d,[0,1,0],math.radians(adjustment)*sign)
        both_yaw_senses[str(sign)] = {"direction_A":changed,"direction_B":direction(changed),
            "door_cut":line_face(original,add(original,scale(changed,10)),one["corners"]),
            "inverse_residual":math.dist(yaw(changed,[0,1,0],-math.radians(adjustment)*sign),d)}
    assert both_yaw_senses["1"]["door_cut"]["inside"]
    assert not both_yaw_senses["-1"]["door_cut"]["inside"]
    assert five["opening"] is None
    return {"seat_H":h,"plan_M":m,"H_half_turn_plan":half_h,"Camera_A":table,"Camera_B":c(table),
        "centered_bearing_half_turn_degrees":180,"reversed_five_H_degrees":reverse_bearing,
        "H_local_survey_adjustment_degrees":adjustment,"signed_yaw_trials":both_yaw_senses,
        "unreplaced_owner_B_opening":None,"common_camera_mount":None}


def ribbon_control(source):
    by_station = {section["station"]:section for section in source["ribbon"]}
    spine = source["body_frame"]["seat"]
    chosen = [by_station[i] for i in (24,27,30)]
    stations = []
    for i, row in enumerate(chosen):
        p = row["point"]
        axis = unit(row["normal"])
        au, av = row["vertices"][:2]
        thickness = math.dist(av,row["vertices"][2])
        width = math.dist(au,av)
        heading = math.degrees(math.atan2(p[2]-spine[2],p[0]-spine[0]))
        trials = {}
        for sense in (1,-1):
            phase = i*math.pi/2*sense
            vertices = [add(p,yaw(sub(v,p),axis,phase)) for v in row["vertices"]]
            rebuilt = [add(p,yaw(sub(v,p),axis,-phase)) for v in vertices]
            residual = max(math.dist(a,b) for a,b in zip(rebuilt,row["vertices"]))
            assert residual<TOL
            assert math.dist(average(vertices),p)<TOL
            assert abs(math.dist(*vertices[:2])-width)<TOL and abs(math.dist(*vertices[1:3])-thickness)<TOL
            trials[str(sense)]={"diagnostic_angle":math.degrees(phase),"corners_A":vertices,
                "corners_B":[c(v) for v in vertices],"returned_A":rebuilt,
                "inverse_residual":residual,"centerline_unchanged":True}
        stations.append({"station":row["station"],"source_id":row["id"],"A":p,"B":c(p),
            "normal_A":axis,"normal_B":direction(axis),"heading_plus_x_toward_plus_z":heading,
            "native_width":width,"native_thickness":thickness,"section_rotation_test":trials,
            "same_course_authorized_receiver":None})
    adverse = math.dist(half_turn(chosen[0]["point"],spine),chosen[2]["point"])
    assert abs(adverse-4.432349213)<TOL
    return {"stations":stations,"angular_separation":stations[-1]["heading_plus_x_toward_plus_z"]-stations[0]["heading_plus_x_toward_plus_z"],
        "seat_half_turn_24_to_30_residual":adverse,
        "body_yaw_24_A":half_turn(chosen[0]["point"],spine),"body_yaw_24_B":c(half_turn(chosen[0]["point"],spine)),
        "native_course": [r["point"] for r in source["ribbon"] if 24<=r["station"]<=30],
        "separate_pan_24":{"A":source["pan_24"]["nativeRefusal"]["hit"],
           "B":c(source["pan_24"]["nativeRefusal"]["hit"]),
           "R":half_turn(source["pan_24"]["nativeRefusal"]["hit"],spine),
           "native_refusal":source["pan_24"]["nativeRefusal"],"same_course_30_receiver":None}}


def draw(data):
    g = data["computed"]["groundward"]
    body = data["computed"]["body"]
    rooms = data["computed"]["reciprocal_rooming"]
    ribbon = data["computed"]["ribbon"]
    out = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1250 1100" role="img" aria-labelledby="title desc">',
           '<title id="title">Groundward SIX plus SIX, signed CAP rows and reciprocal ROOMINGS</title>',
           '<desc id="desc">Two signed plans show the candidate ground squares and separate surveyed envelope. Elevation compares the four equal CAP heights and the inclined FOUR. Sections distinguish the Ribbon axis from Seat yaw.</desc>',
           '<style>text{font:14px sans-serif;fill:#1b3530}.title{font:bold 30px sans-serif}.head{font:bold 19px sans-serif}.sub{font:13px sans-serif;fill:#3e574b}.small{font:12px sans-serif}.ground{fill:#e1ebdf;stroke:#345d49;stroke-width:1.5}.bounds{fill:none;stroke:#846246;stroke-dasharray:6 4}.six{fill:none;stroke:#6f784a;stroke-dasharray:3 4}.four{fill:none;stroke:#1f6b5b;stroke-width:2}.eye{fill:none;stroke:#926123;stroke-width:1.8}.door{fill:none;stroke:#9c3649;stroke-width:3}.axis{fill:none;stroke:#6c8378;stroke-dasharray:3 4}.native{fill:none;stroke:#254e68;stroke-width:2}.tilt{fill:none;stroke:#936843;stroke-width:2}.miss{fill:none;stroke:#9c3649;stroke-dasharray:3 3}.call{font:bold 13px sans-serif;fill:#7f2f3a}</style>',
           '<rect width="1250" height="1100" fill="#f5f1e6"/>']

    def text(x,y,label,css="small"):
        out.append(f'<text x="{x:.2f}" y="{y:.2f}" class="{css}">{escape(str(label))}</text>')

    def poly(points,css):
        coords=" ".join(f"{p[0]:.2f},{p[1]:.2f}" for p in points)
        out.append(f'<polyline points="{coords}" class="{css}"/>')

    def marker(point,color,radius=4):
        out.append(f'<circle cx="{point[0]:.2f}" cy="{point[1]:.2f}" r="{radius}" fill="{color}"/>')

    def closed(points,screen,css):
        poly([screen(p) for p in points+[points[0]]],css)

    def rect(low,high,y=0):
        return [[low[0],y,low[2]],[high[0],y,low[2]],[high[0],y,high[2]],[low[0],y,high[2]]]

    text(43,54,"Groundward SIX + SIX · FOUR · reciprocal ROOMINGS","title")
    text(43,79,"Bill Green XXVI · Station 25 · A-first · AT REST YELLOW · TURN ZERO","sub")
    text(43,103,"Candidate ground squares, fixed envelopes, CAP elevations and signed finite Door comparisons.", "sub")

    for chart, panel in [("A",55),("B",650)]:
        sign=(lambda p:p) if chart=="A" else c
        vertical=2 if chart=="A" else 1
        mid=sign([3,0,0])
        def screen(p):
            p=sign(p)
            return (panel+210+31*(p[0]-mid[0]), 338-31*(p[vertical]-mid[vertical]))
        text(panel,140,f"{chart} plan · "+("+X right / +Z up" if chart=="A" else "+X′ right / +Y′ up"),"head")
        closed(g["candidate_here_A"],screen,"ground")
        closed(g["candidate_next_A"],screen,"ground")
        closed(rect(*g["native_EIGHT"]),screen,"bounds")
        closed(rect(*g["native_fixed_SIX"]),screen,"six")
        closed(g["grounded_four"]["corners"],screen,"four")
        circle=next(r["points"] for r in data["world"]["groundward"]["references"] if r["id"]=="human-circle")
        closed(circle,screen,"axis")
        poly([screen(p) for p in g["shared_edge_A"]],"native")
        for room,color in zip((data["rooming"][0],data["rooming"][4]),["native","door"]):
            poly([screen(p) for p in room["corners"][:2]],color)
            poly([screen(rooms["seat_H"]),screen(room["boundary"]["point"])],"eye")
            pt=screen(room["boundary"]["point"])
            marker(pt,"#963849")
            text(pt[0]+7,pt[1]-4,room["id"][-2:]+" shell")
        for p, name,dx,dy in [
            (rooms["seat_H"],"H",4,15),(rooms["plan_M"],"M",6,-7),
            (rooms["H_half_turn_plan"],"T plan",7,13),(g["shared_midpoint_A"],"candidate common center",7,-7)]:
            pt=screen(p)
            marker(pt,"#244d63")
            text(pt[0]+dx,pt[1]+dy,name)
        text(panel+68,204,"NEXT")
        text(panel+75,388,"HERE")
        text(panel,566,"Solid green · Groundward FOUR. Dashed · fixed SIX and EIGHT envelopes.")
        text(panel,589,"M exchanges the shell cuts. The transformed Door centers miss by 2.795849474.","call")

    text(55,645,"A depth section · the CAP shares an elevation with inclined FOUR CENTER","head")
    def elev(p):
        return [89+(p[2]+3.8)*140,929-p[1]*85]
    cap=g["cap"]["pairs"]
    rear,front=cap[-1]["A"][1],cap[0]["A"][1]
    for point in (rear,front):
        poly([elev([point[0],0,point[2]]),elev(point)],"axis")
    poly([elev(rear),elev(front)],"native")
    f=g["inclined_four"]
    poly([elev(f["corners"][0]),elev(f["corners"][3])],"tilt")
    poly([elev(rear),elev(f["center"])],"miss")
    marker(elev(f["center"]),"#963849")
    marker(elev(body["common_eye_A"]),"#276b57")
    marker(elev(body["common_I_appointee"]["candidate_ground_center"]),"#274a6d")
    p=elev(rear)
    text(p[0]-30,p[1]-9,"CAP 1.750")
    p=elev(f["center"])
    text(p[0]+8,p[1]-8,"Inclined FOUR center")
    p=elev(body["common_eye_A"])
    text(p[0]+7,p[1]+19,"Common Eye")
    p=elev(body["common_I_appointee"]["candidate_ground_center"])
    text(p[0]-60,p[1]+20,"Groundward common-center candidate")
    text(55,990,"CAP A elevation +1.750. The equivalent B heights lie at Z′=−1.350.")
    text(55,1011,"Ordered top and foot coordinates use C once. The actual 4↔4 owner join is unset.")
    text(55,1032,"CAP→inclined center separates by 1.2525–1.3125 in A depth and B Y′.", "call")

    text(657,645,"A section frames · Ribbon 24, 27, 30","head")
    for station,x in zip(ribbon["stations"],[703,892,1083]):
        axis=station["normal_A"]
        u=unit(sub(station["section_rotation_test"]["1"]["returned_A"][1],station["section_rotation_test"]["1"]["returned_A"][0]))
        v=unit(cross(axis,u))
        def section(p):
            d=sub(p,station["A"])
            return [x+380*dot(d,u),767-380*dot(d,v)]
        ref=station["section_rotation_test"]["1"]["returned_A"]
        trial=station["section_rotation_test"]["1"]["corners_A"]
        poly([section(p) for p in ref+[ref[0]]],"native")
        poly([section(p) for p in trial+[trial[0]]],"miss")
        marker(section(station["A"]),"#406544",3)
        text(x-28,824,station["source_id"])
        text(x-37,845,f"{station['native_width']:.3f} × {station['native_thickness']:.6f}")
    text(657,872,"Blue · filed section. Dashed · one local test sense around its filed normal.")
    text(657,896,"The opposite sense and reverse preserve the same centerline.")
    text(657,934,"Plan bearing span 9.508437303° from +X toward +Z.")
    text(657,956,"Seat half-turn brings 24 to a center 4.432349213 EX-TENTS from filed 30.", "call")
    text(657,981,"No same-course mounted receiver or occupied transfer at 30.")
    text(657,1005,"Independent Pan 24 remains at its own refused native contact.")
    out.append("</svg>")
    return "\n".join(out)+"\n"


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--capture",type=Path)
    parser.add_argument("--check",action="store_true")
    args=parser.parse_args()
    source=json.loads((args.capture or DATA).read_text())
    inherited=json.loads((ROOT/"actuarial.json").read_text())
    ground=ground_and_cap(source)
    source["computed"]={"groundward":ground,"body":body_and_pointing(source,ground,inherited),
                        "reciprocal_rooming":room_control(source,ground),"ribbon":ribbon_control(source)}
    encoded=json.dumps(source,sort_keys=True,ensure_ascii=False,separators=(",",":"))+"\n"
    picture=draw(source)
    if args.check:
        assert DATA.read_text()==encoded and PLATE.read_text()==picture
    else:
        DATA.write_text(encoded)
        PLATE.write_text(picture)
    print("Groundward SIX + SIX, 4 × 1.750 paired chart controls, all eight surveys and 24/27/30")
    print("Historical Body 29 · no owner-local 4↔4 fit inferred")


if __name__=="__main__":
    main()
