"""Register eight seated ROOMING comparisons and generate four linked Platings."""
import argparse
import json
import math
import re
import runpy
from html import escape
from pathlib import Path

ROOT = Path(__file__).resolve().parent
DATA = ROOT / "cr293-eight-roomings.json"
PLATE = ROOT / "cr293-eight-roomings.svg"
EPS = 1e-9
helpers = runpy.run_path(str(ROOT / "closing-register.py"))
add, sub, scale, dot, unit, vec, rotate, signed, turn, cut, depth_face = (
    helpers[key] for key in ("add","sub","scale","dot","unit","vec","rotate","signed","turn","cut","depth_face")
)
UP = [0, 1, 0]


def read(path):
    return json.loads(path.read_text())


def flooring(world):
    four = []
    for lid, near, far in (("F-H", -5, -1), ("F-O", 1, 5)):
        floor = [[1,0,near],[5,0,near],[5,0,far],[1,0,far]]
        points = []
        for i, floor_point in enumerate(floor, 1):
            x,_,z = floor_point
            ceil = [x,1.75,z]
            points.append({"id":f"{lid}{i}", "floor_and_internal_ceiling":signed([floor_point,ceil]),
                           "ordered_return":signed([ceil,floor_point]),"face_normal_A":UP,"face_normal_B":vec(UP),
                           "joined_receiver":None,"holding":None,"physical_support":None})
        extents = [[1,5],[near,far]]
        overlaps = {}
        for name in ("six","eight"):
            bounds=world[name]
            overlaps[name]=math.prod(max(0,min(b,a1)-max(a,a0)) for (a,b),(a0,a1) in
                                    zip(extents,((bounds[0][0],bounds[1][0]),(bounds[0][2],bounds[1][2]))))
        four.append({"office":"HERE" if lid=="F-H" else "OVER ACROSS","points":points,"ordered_floor":signed(floor),
                     "ordered_edge_sides":[math.dist(floor[i],floor[(i+1)%4]) for i in range(4)],
                     "floor_area":16,"fixed_envelope_plan_overlap":overlaps,
                     "inside_here_or_over_across_trial":True,"mounted_frame":None})
    assert four[0]["fixed_envelope_plan_overlap"]=={"six":14.0,"eight":16.0}
    assert four[1]["fixed_envelope_plan_overlap"]=={"six":0.0,"eight":2.0}
    return {"squares":four,"centerline_gap":signed([[3,0,-1],[3,0,0],[3,0,1]]),
            "candidate_fifth":signed([[3,0,0],[3,1.75,0]]),
            "native_ground_post":signed(world["fixed"]["post"]),"fixed_six":world["six"],"fixed_eight":world["eight"],
            "prior_ones":signed(world["fixed"]["zero_one"]),
            "inside_six_a_near_x_overhang":.5,"over_across_near_depth_gap_to_native_six":.5}


def hip_sections(seat):
    pivot=seat["signed"]["datum"]["sacral"]["A"][0]
    records={}
    for side in ("L","R"):
        patch=seat["signed"]["contact_squares"][side]
        original=patch["center"]["A"][0]
        archived=seat["signed"]["hips"][side]["archive"]["A"][0]
        civic=seat["signed"]["hips"][side]["current"]["A"][0]
        delta=sub(civic,original)
        mid_archive=add(original,[0,.04,0])
        civic_mid=add(original,scale(delta,.5))
        segments=[original,civic_mid,civic]
        vertical_foot=[civic[0],original[1],civic[2]]
        vertical_mid=add(vertical_foot,[0,.04,0])
        patch_corners=patch["ordered_corners"]["A"]
        foot_margin=min(min(vertical_foot[i]-min(p[i] for p in patch_corners),
                            max(p[i] for p in patch_corners)-vertical_foot[i]) for i in (0,2))
        assert foot_margin>0
        lifted_foot=[]
        for degrees in (-45,-.001,0,.001,45):
            next_foot=turn(vertical_foot,pivot,[1,0,0],degrees)
            lifted_foot.append({"active_pitch":degrees,"point":signed([next_foot]),
                                "gap_above_fixed_pan":next_foot[1]-original[1]})
        poses=[]
        for rotation,axis,datum,angles in (
            ("active Sacral pitch +X",[1,0,0],pivot,(-45,-1,0,1,45)),
            ("seated yaw +Y",UP,seat["signed"]["datum"]["seat"]["A"][0],(-180,-45,0,45,180))
        ):
            for degrees in angles:
                subject=[turn(p,datum,axis,degrees) for p in segments]
                returned=[turn(p,datum,axis,-degrees) for p in subject]
                corners=[turn(p,datum,axis,degrees) for p in patch["ordered_corners"]["A"]]
                controls=[sub(subject[i+1],subject[i]) for i in (0,1)]
                assert all(math.dist(p,q)<EPS for p,q in zip(segments,returned))
                poses.append({"motion":rotation,"degrees":degrees,"axis_A":axis,"axis_B":vec(axis),
                              "segments":signed(subject),"signed_up_A":[v[1] for v in controls],
                              "signed_up_B_Zprime":[vec(v)[2] for v in controls],
                              "corner_gaps_to_fixed_pan":[p[1]-1.1 for p in corners],
                              "inverse_A":returned,"mounted":None})
        records[side]={"archived_ordered_corners":patch["ordered_corners"],
                       "vertical_hip_reference":signed([original,mid_archive,archived]),
                       "vertical_down_reference":signed([archived,mid_archive,original]),
                       "civic_hip_trial":signed(segments),"civic_delta_A":delta,"civic_delta_B":vec(delta),
                       "civic_plan_residual":math.hypot(delta[0],delta[2]),"civic_signed_up":delta[1],
                       "civic_true_length":math.hypot(*delta),"civic_true_half_length":math.hypot(*delta)/2,
                       "directly_beneath_civic_hip_detached":signed([vertical_foot,vertical_mid,civic]),
                       "directly_beneath_interior_margin":foot_margin,"projected_foot_first_departure":lifted_foot,
                       "archived_versus_civic_Hip_source":"archived Body L/R → civic TraversalingPurchase medium left/right → XT/YT",
                       "face_winding_A":patch["winding_normal_A"],"supported_HERE_half":None,
                       "supported_OVER_ACROSS_half":None,"pose":poses}
    return {"L":records["L"],"R":records["R"],
            "sacral_pivot":signed([pivot]),"wm":seat["signed"]["wm_seam"],
            "actual_ordered_five_endpoints":None,"supported_pin":None}


def all_rooming_rows(previous, retained):
    doors=previous["rows"]
    native_center=lambda row,index: row["candidates"][index]["center"]
    p=doors[0]["seat"]["A"]
    results=[]
    kept=retained["signed"]["roomings"]["door_trials"]
    for i,row in enumerate(doors):
        start=native_center(row,0)
        stop=native_center(row,1)
        local=sub(stop,start)
        fixed_eye=[3,1.63,-3]
        ray_a,ray_b=sub(start,fixed_eye),sub(stop,fixed_eye)
        same_sight=math.dist(unit(ray_a),unit(ray_b))
        assert same_sight<EPS
        local_opening=kept[i]["directed_own_first_receipt_source"]
        from_each=[]
        for origin in doors:
            base=native_center(origin,0)
            degrees=row["rotation"]["degrees"]-origin["rotation"]["degrees"]
            intermediate=turn(base,p,UP,degrees)
            end=add(intermediate,local)
            undo=turn(sub(end,local),p,UP,-degrees)
            wrong=turn(add(base,local),p,UP,degrees)
            assert math.dist(intermediate,start)<EPS and math.dist(end,stop)<EPS
            assert math.dist(undo,base)<EPS
            from_each.append({"from":origin["id"],"toward":row["id"],"pivot":signed([p]),"signed_turn_A_UP":degrees,
                              "parent_only_delta_A":sub(intermediate,base),"local_delta_A":local,"local_delta_B":vec(local),
                              "before_and_after":signed([base,intermediate,end]),
                              "inverse":signed([end,sub(end,local),undo]),
                              "wrong_world_frame_order_residual":math.dist(wrong,end)})
        results.append({"id":row["id"],"reference_from":from_each[0],
                        "from_all_eight":from_each,"entering_survey_bearing":row["bearings"]["entered_azimuth"],
                        "finite_face":kept[i]["finite_face"],"jamb_margin_from_T":kept[i]["finite_jamb_margin"],
                        "same_sightline_from_fixed_eye":{"pocket_centres":signed([start,stop]),
                                                       "depth_difference":math.dist(start,stop),
                                                       "unit_direction_residual":same_sight},
                        "prepared_receiver":row["candidates"][1]["center"],"own_initializer":local_opening,
                        "further_native_receiver":row["live_registry"][1] if len(row["live_registry"])>1 else None,
                        "loaded_support":None,"authored_receipt_before_THROUGH":None,"own_material_yield":None})
    assert sum(row["own_initializer"] is not None for row in results)==1
    jumps=[path for row in results for path in row["from_all_eight"]
           if abs(int(path["from"][-1])-int(path["toward"][-1]))==4]
    assert len(jumps)==8
    return {"rows":results,"all_reciprocal_jumps":jumps,"tested_geometric_paths":64,
            "same_seat_pivot":signed([p]),"comparison_kind":"prepared geometric Regarding; selection and committed operation each have their own source"}


def eye_experiment(world):
    eye=[3,1.63,-3]
    joint=[3,1.75,0]
    bounds=world["stock"]["cb:glass"]["bounds"]
    rows=[]
    for move_eye,move_joint,case in (
        (0,0,"commissioned no lift"),(.04,0,"only trial Eye +.04"),
        (0,.04,"only trial joint +.04"),(.04,.04,"both trial endpoints +.04")
    ):
        a=add(eye,[0,move_eye,0])
        b=add(joint,[0,move_joint,0])
        cuts=[cut(a,b,depth_face(bounds,z)) for z in (bounds[0][2],bounds[1][2])]
        gaps=[bounds[0][1]-hit["point_A"][1] for hit in cuts]
        assert all(gap>0 for gap in gaps)
        rows.append({"case":case,"ordered_line":signed([a,b]),"reverse_same_line":signed([b,a]),
                     "signed_below_glass":gaps,"finite_glass":cuts,"actual_light_return":None})
    return {"trials":rows,"bar_source":"native fixed Eye Bar","actual_support":None}


def inscription_register(native):
    letters=read(ROOT/"u13-center.json")["letters"][9:18]
    assert "".join(leaf["glyph"] for leaf in letters)=="SITUATION"
    source=[leaf["id"] for leaf in letters]
    word=native["word"]
    assert "".join(row["letter"] for row in word)=="SITUATION"
    assert [row["index"] for row in word]==list(range(10,19))
    for first,next_letter in zip(word,word[1:]):
        assert math.dist(first["samples"][-1]["point"],next_letter["samples"][0]["point"])<EPS
    sequence=[row["samples"][0]["point"] for row in word]+[word[-1]["samples"][-1]["point"]]
    lanes=[]
    for direction,order in (("forward",source),("reverse",source[::-1])):
        lanes.extend({"comparison_address":f"{direction}/{i+1}","letter_addresses":order,
                      "first_source_boundary":order[0],"last_source_boundary":order[-1],
                      "ordered_boundaries":signed(sequence if direction=="forward" else sequence[::-1]),
                      "actual_path_entry":None,"actual_path_exit":None,"ROOMING_join":None} for i in range(4))
    return {"bank":"single inherited 9-letter civic SITUATION source, reused as reading",
            "repeat_reset_gap":math.dist(sequence[0],sequence[-1]),
            "eight_ordered_comparison_addresses":lanes,"regarding_focus":"EYE","letter_I_office":"PINNING",
            "actual_ribbon_entry_mark":None,"theoretical_through_along_read":{
                "text_order":"OUT by ONE FROM HERE, UP by ONE, OUT by ONE",
                "first_eligible_axis":None,"ordered_world_endpoints":None,"spoken_last_out":"unresolved",
                "added_displacement":False}}


def camera_pose(view):
    horizontal=view["range"]*math.cos(view["elevation"])
    offset=[horizontal*math.sin(view["yaw"]),view["range"]*math.sin(view["elevation"]),
            horizontal*math.cos(view["yaw"])]
    return add(view["center"],offset)


def camera_witness(profiles):
    result=[]
    for profile in profiles:
        for trace in profile["traces"]:
            fields=("beforeView","selectedView","regardView","localPreviewView","afterWithholdView","afterBackView")
            poses=[camera_pose(trace[label]) for label in fields]
            assert math.dist(poses[0],poses[1])<EPS
            assert math.dist(poses[1],poses[-1])<EPS
            assert math.dist(poses[2],[3,1.63,-3])<EPS
            result.append({"input":profile["input"],"chart":profile["chart"],"door":trace["toward"],
                           "stages":dict(zip(fields,poses)),"focus":trace["focus"],"next_tab":trace["nextTab"]})
    return result


def enclosing_eight(world):
    (x0,y0,z0),(x1,y1,z1)=world["eight"]
    assert [x1-x0,y1-y0,z1-z0]==[8,8,8]
    split=(x0+x1)/2

    def rectangle(a,b,y):
        return [[a,y,z0],[b,y,z0],[b,y,z1],[a,y,z1]]

    halves=[]
    for name,a,b,owner in (("FOR HERE",x0,split,"XT"),("FOR OVER ACROSS",split,x1,"YT")):
        lower,upper=rectangle(a,b,y0),rectangle(a,b,y1)
        halves.append({"trial_office":name,"owner_office":owner,"owner_local_holding":None,
                       "floor":signed(lower),"ceiling":signed(upper),
                       "supported_floor":None,"receiving_ceiling":None,"area_each":32,
                       "floor_normal_A":UP,"ceiling_normal_A":[0,-1,0],
                       "floor_normal_B":vec(UP),"ceiling_normal_B":vec([0,-1,0])})
    grid=[]
    for j in range(8):
        for k in range(8):
            for i in range(8):
                centre=[x0+i+.5,y0+j+.5,z0+k+.5]
                point=helpers["c"](centre)
                assert math.dist(helpers["ci"](point),centre)<EPS
                grid.append({"ijk":[i,j,k],"centre_A":centre,"centre_B":point})
    return {"source":"native source-world.json#/eight · complete envelope comparison",
            "origin":signed([[x0,y0,z0]]),"axes_A":[[1,0,0],[0,1,0],[0,0,1]],
            "axes_B":[vec([1,0,0]),vec([0,1,0]),vec([0,0,1])],
            "pitch":1,"top_above_ground":8,"full_floor":signed(rectangle(x0,x1,y0)),
            "full_ceiling":signed(rectangle(x0,x1,y1)),"area_each":64,
            "working_split_x":split,"owner_halves":halves,
            "common_seam_floor":signed([[split,y0,z0],[split,y0,z1]]),
            "common_seam_ceiling":signed([[split,y1,z0],[split,y1,z1]]),
            "trial_floor_to_ceiling":{"displacement_A":[0,8,0],"displacement_B":vec([0,8,0]),
                                      "reverse_A":[0,-8,0],"opposed_receiving_normals":True,
                                      "finite_common_support":None,"authored_through_transport":None},
            "enclosed_unit_cell_count":len(grid),"unit_cell_addresses":grid,
            "same_cage_identity":None,"mounted_shared_seam":None}


def knees(hip_sections):
    archive=read(ROOT.parents[1]/"third/human/body-witness.json")["landmarks"]
    out={}
    for side in ("L","R"):
        old_hip,old_knee,ankle,toe=(archive[side+part] for part in ("hip","knee","ankle","toe"))
        hip=hip_sections[side]["civic_hip_trial"]["A"][-1]
        r1,r2=.520,.570
        axis=unit(sub(ankle,hip))
        distance=math.dist(hip,ankle)
        ahead=(r1*r1-r2*r2+distance*distance)/(2*distance)
        circle=add(hip,scale(axis,ahead))
        radius=math.sqrt(r1*r1-ahead*ahead)
        toward_old=sub(old_knee,circle)
        rejection=sub(toward_old,scale(axis,dot(toward_old,axis)))
        arc_choices=[]
        for sign in (1,-1):
            knee=add(circle,scale(unit(rejection),radius*sign))
            assert math.isclose(math.dist(knee,hip),r1,abs_tol=EPS)
            assert math.isclose(math.dist(knee,ankle),r2,abs_tol=EPS)
            arc_choices.append({"knee":signed([knee]),"move_from_archive":math.dist(old_knee,knee)})
        flex=lambda span:math.degrees(math.acos((span*span-r1*r1-r2*r2)/(2*r1*r2)))
        out[side]={"archived_order":signed([old_hip,old_knee,ankle,toe]),"civic_hip_and_retained_foot":signed([hip,ankle,toe]),
                   "bend_from_straight":{"archived":flex(math.dist(old_hip,ankle)),"civic":flex(distance)},
                   "nearest_and_opposed_knee_trials":arc_choices,"ankle_height":ankle[1],"toe_height":toe[1],
                   "supported_foot_floor":None}
    assert math.isclose(out["L"]["bend_from_straight"]["civic"],10.204988,abs_tol=1e-6)
    assert math.isclose(out["R"]["bend_from_straight"]["civic"],28.651289,abs_tol=1e-6)
    return out


def joins(nav):
    source=read(ROOT/"actuarial.json")["rows"]
    missing=[row for row in source if row["registered"] is False]
    assert [row["id"] for row in missing]==["ALCOVE","GLASS","POINTING-BAR","JOINED-I","COB-RAIL"]
    assert len(source)==29 and sum(row["registered"] for row in source)==24
    assert all(row["rawValue"] is None for row in missing)
    road=next(row for row in source if row["id"]=="ROAD")
    assert road["registered"] and road["rawValue"] is None
    assert len(nav)==20 and all(row["rail"]["cob_course"] is None for row in nav)
    return {"registered":24,"occurrences":29,"raw_unregistered_rows":missing,
            "road":{"registered":road["registered"],"standing":road["standing"],"rawValue":road["rawValue"]},
            "nav_twenty_signed_readbacks":nav,"owned_cob_course":None}


def compute(record):
    seat=read(ROOT/"seat-contact-fifth-point.json")
    world=read(ROOT.parents[1]/"source-world.json")
    closing=read(ROOT/"closing-register.json")
    historical=read(ROOT/"standing-geometry.json")
    hips=hip_sections(seat)
    return {"flooring":flooring(world),"hip_sections":hips,"knees":knees(hips),
            "enclosing_eight":enclosing_eight(world),"source_joins":joins(record["native_nav_readbacks"]),
            "roomings":all_rooming_rows(read(ROOT/"eight-roomings.json"),seat),
            "view_and_motion":{"eye_and_glass_test":eye_experiment(world),
                               "fixed_body":historical["charts"]["A"]["fixed_body"],
                               "table_and_camera":seat["signed"]["body"]["fixed_controls"]["camera"],
                               "actual_move_by_ordinary_selection":None},
            "inscription":inscription_register(record["native_inscription_controls"]),
            "camera_witness_derived_from_native_orbit_state":camera_witness(record["entering_runtime"]["profiles"]),
            "carried_limits":{"native_closing_order":closing["source"],
                              "unchanged_body_scope":seat["signed"]["body"]["counts"],
                              "ribbon_control":seat["signed"]["ribbon_24_27_30"]}}


def draw(data):
    shapes=[]
    ink, teal, gold, rust = "#17333b","#146461","#996d25","#a44936"

    def label(x,y,text,size=12,weight=400,color=ink):
        shapes.append(f'<text x="{x}" y="{y}" font-size="{size}" font-weight="{weight}" fill="{color}">{escape(str(text))}</text>')

    def line(points,color=ink,width=2,fill="none",closed=False,dashed=False):
        tag="polygon" if closed else "polyline"
        coords=" ".join(f"{x:.2f},{y:.2f}" for x,y in points)
        dash=' stroke-dasharray="6 5"' if dashed else ""
        shapes.append(f'<{tag} points="{coords}" stroke="{color}" stroke-width="{width}" fill="{fill}"{dash}/>')

    def mark(p,color):
        shapes.append(f'<circle cx="{p[0]:.2f}" cy="{p[1]:.2f}" r="4" fill="{color}" stroke="#fffdf7"/>')

    def panel(key,x,y,w,h,title,caption):
        shapes.append(f'<g id="plate-{key}"><rect x="{x}" y="{y}" width="{w}" height="{h}" rx="10" fill="#fffdf7" stroke="#ccdcd3"/>')
        label(x+21,y+32,title,19,700)
        label(x+21,y+54,caption)

    floor=data["flooring"]
    here,over=floor["squares"]
    panels=(here,over)
    colors=(teal,gold)
    fills=("#dcefe7","#faeed0")
    trial=floor["candidate_fifth"]["A"][1]
    verticals=[row for square in panels for row in square["points"]]

    label(31,36,"CR-293  /  STATION 25  /  FROM THE OCCUPIED SEAT",13,700,teal)
    label(31,78,"Eight ROOMINGS · enclosing EIGHT and local FOURs",32,700)
    label(31,105,"Native EX-TENTS · shared point IDs in all four signed Platings · C(x,y,z) = (x+3, z+5.02, .4−y)",13)

    panel("plan",32,133,559,384,"Plan","A +Z right, +X up · full EIGHT and local FOURs within candidate SIX frames")
    plan=lambda p:(315+30*p[2],423-26*p[0])
    eight=data["enclosing_eight"]
    for half,color in zip(eight["owner_halves"],("#8ea99e","#9c957f")):
        line(list(map(plan,half["floor"]["A"])),color,1.6,closed=True)
    line(list(map(plan,eight["common_seam_floor"]["A"])),ink,1,dashed=True)
    for z0,z1,color in ((-6,0,teal),(0,6,gold)):
        line(list(map(plan,[[0,0,z0],[6,0,z0],[6,0,z1],[0,0,z1]])),color,1.1,closed=True,dashed=True)
    (sx,_,sz),(tx,_,tz)=floor["fixed_six"]
    line(list(map(plan,[[sx,0,sz],[tx,0,sz],[tx,0,tz],[sx,0,tz]])),ink,1.3,closed=True,dashed=True)
    for sq,color,fill in zip(panels,colors,fills):
        line(list(map(plan,sq["ordered_floor"]["A"])),color,2,fill,closed=True)
        for reg in sq["points"]:
            p=reg["floor_and_internal_ceiling"]["A"][0]
            xy=plan(p)
            mark(xy,color)
            label(xy[0]+(-36 if p[2] < 0 else 7),xy[1]-8,reg["id"],11,700,color)
    joint=plan(trial)
    mark(joint,rust)
    label(joint[0]-15,joint[1]-12,"J",12,700,rust)
    g=plan(floor["native_ground_post"]["A"][0])
    mark(g,ink)
    label(g[0]+8,g[1]-6,"G",12,700)
    label(53,449,"Local FOURs: Z −5…−1 and +1…+5. Their gap is two ONEs.",12,700)
    label(53,474,"Native EIGHT outline includes two geometric 4×8 halves.",12)
    label(53,497,"Dark dashed: fixed SIX. Colored dashed: two trials spanning TWELVE.",11)
    shapes.append("</g>")

    panel("elevation",609,133,600,384,"Elevation · separate supporting and receiving levels","A +X right, +Y up · EIGHT stock, native Post and prepared Contraption")
    elev=lambda p:(642+43*p[0],443-18*p[1])
    for level,name,color in ((0,"EIGHT floor 0",teal),(8,"EIGHT ceiling 8",teal),(1.75,"Local 1.750",gold)):
        a=elev([.5,level,0])
        b=elev([8.5,level,0])
        line([a,b],color,1.6,dashed=level==1.75)
        label(b[0]+10,b[1]+4,name,11,700,color)
    for x in (.5,8.5):
        line([elev([x,0,0]),elev([x,8,0])],teal,1.2)
    for level,text in ((0,"Prepared floor Y=0"),(6,"Prepared boundary Y=6"),(12,"Approaching ceiling Y=12")):
        a=elev([2.6,level,0])
        b=elev([5.2,level,0])
        line([a,b],rust,1.5,dashed=True)
        label(b[0]+8,b[1]+4,text,11,700,rust)
    native=floor["native_ground_post"]["A"]
    line(list(map(elev,native)),ink,2)
    mark(elev(native[0]),ink)
    mark(elev(native[1]),ink)
    label(689,321,"Native Post",11,700)
    for x,above,below in ((1,"F-H1 / F-H4","F-O1 / F-O4"),(5,"F-H2 / F-H3","F-O2 / F-O3")):
        left,floor_y=elev([x,0,0])
        _,trial_y=elev([x,1.75,0])
        line([(left,trial_y),(left,floor_y)],gold,1.4)
        mark((left,trial_y),gold)
        mark((left,floor_y),gold)
        label(left+6,trial_y-28,above,10,700,teal)
        label(left+6,trial_y-16,below,10,700,gold)
    for x,y,label_text in ((1073,366,"Hip 1.18"),(1073,387,"HALF 1.14"),(1073,408,"Pan 1.10")):
        line([(x,y),(x+28,y)],gold,1.5,dashed=False)
        label(x+34,y+4,label_text,10)
    label(635,468,"Native floor and ceiling span 8×8. Prepared Contraption contacts are separate.",12,700)
    label(635,491,"Local 1.750 and the Hip inset are trials. Actual supporting and receiving faces remain unplaced.",11)
    shapes.append("</g>")

    panel("longitudinal",32,539,559,472,"Longitudinal section","A +Z right, +Y up at X=3 · depths and returning-ray control")
    long=lambda p:(345+43*p[2],909-139*p[1])
    for color,x0,x1 in ((teal,-5,-1),(gold,1,5)):
        line([long([3,0,x0]),long([3,0,x1])],color,4)
    line([long([3,1.75,-5.4]),long([3,1.75,4.45])],gold,1.4,dashed=True)
    for z,obj_label,color in ((-5,"F-H1 / F-H2",teal),(-1,"F-H3 / F-H4",teal),
                              (1,"F-O1 / F-O2",gold),(5,"F-O3 / F-O4",gold)):
        top=long([3,1.75,z])
        base=long([3,0,z])
        line([top,base],color,1,dashed=True)
        mark(top,color)
        mark(base,color)
        label(base[0]-24,base[1]-15,obj_label,10,700,color)
    for z,txt,color in ((-3.37,"CAP",teal),(-2.0875,"FOUR",gold),(-1.0295,"Glass",teal),(0,"J",rust)):
        point=long([3,1.75,z])
        mark(point,color)
        label(point[0]-14,point[1]-14,txt,11,700,color)
    line([long([3,1.75,-1.03]),long([3,2.18,-1.03])],teal,2)
    fwd=data["view_and_motion"]["eye_and_glass_test"]["trials"][0]
    line(list(map(long,fwd["ordered_line"]["A"])),rust,2.2)
    mark(long(fwd["ordered_line"]["A"][0]),ink)
    label(208,698,"Neutral EYE",12,700)
    label(337,695,"Trial FIFTH POINT",12,700,rust)
    floor_y=long([3,0,0])[1]
    label(112,floor_y+27,"HERE",12,700,teal)
    label(442,floor_y+27,"OVER ACROSS",12,700,gold)
    label(54,962,"Neutral Glass misses: .041360 and .041000 below the pane.",12,700)
    label(54,986,"Hypothetical +.04 at both ends still falls .001360 and .001000 short.",12)
    shapes.append("</g>")

    panel("oblique",609,539,600,472,"Oblique","Common point IDs · signed frame comparison, physical joins still open")
    obj=lambda p:(878+27*(p[0]-3)+30*p[2],843-41*p[1]-9*p[2]+7*(p[0]-3))
    for sq,color,fill in zip(panels,colors,fills):
        line(list(map(obj,sq["ordered_floor"]["A"])),color,1.6,fill,closed=True)
        ordered=[]
        for reg in sq["points"]:
            down,top=reg["floor_and_internal_ceiling"]["A"]
            base,end=obj(down),obj(top)
            line([base,end],color,1.35)
            mark(base,color)
            mark(end,color)
            label(end[0]-20,end[1]-9,reg["id"],10,700,color)
            ordered.append(end)
        line(ordered,color,1.25,closed=True,dashed=True)
    native=floor["native_ground_post"]["A"]
    line([obj(native[0]),obj([3,1.75,-3])],ink,2.6)
    mark(obj(native[0]),ink)
    mark(obj(trial),rust)
    label(obj(trial)[0]+8,obj(trial)[1]+4,"J",12,700,rust)
    label(633,922,"Each floor and trial ceiling has an ordered inverse in chart B.",12,700)
    label(633,946,"Independent B Flooring, loaded contact and returning Light remain open.",12)
    label(633,974,"Native Post H: floor Y=0, actual frame reference roof Y=6.",12)
    shapes.append("</g>")
    views=''.join(f'<view id="{key}" viewBox="{box}"/>' for key,box in
                  (("plan","23 124 578 403"),("elevation","600 124 618 403"),
                   ("longitudinal","23 530 578 491"),("oblique","600 530 618 491")))
    return ('<svg xmlns="http://www.w3.org/2000/svg" width="1240" height="1038" viewBox="0 0 1240 1038" '
            'role="img" aria-labelledby="title desc"><title id="title">CR-293 Station 25 coordinated Platings</title>'
            '<desc id="desc">Plan, elevation, longitudinal section and oblique comparing paired Flooring Squares, '
            'fixed seat and Hip levels, eight trial rises and the Glass refusal.</desc>'
            '<style>text{font-family:system-ui,sans-serif}</style><rect width="1240" height="1038" fill="#edf4ee"/>'
            +views+"".join(shapes)+"</svg>\n")


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check",action="store_true")
    args=parser.parse_args()
    record=read(DATA)
    record["measured"]=compute(record)
    content=json.dumps(record,ensure_ascii=False,sort_keys=True,indent=2)
    number=r"-?\d+(?:\.\d+)?(?:e[+-]?\d+)?"
    numeric_array=rf"\[\s+({number}(?:\s*,\s*{number})*)\s+\]"
    content=re.sub(numeric_array,lambda item:"["+" ".join(item[1].split())+"]",content)+"\n"
    svg=draw(record["measured"])
    if args.check:
        assert DATA.read_text()==content,"CR-293 signed geometry data changed"
        assert PLATE.read_text()==svg,"CR-293 SVG changed"
    else:
        DATA.write_text(content)
        PLATE.write_text(svg)
    print("8 ROOMINGS · 64 inverse comparisons · 4 coordinated Platings · 8 floor/ceiling points · two Hip .04 trials")


if __name__=="__main__":
    main()
