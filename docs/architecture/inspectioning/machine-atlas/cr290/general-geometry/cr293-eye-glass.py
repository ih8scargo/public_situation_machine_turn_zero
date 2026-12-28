"""Compute the signed CR-293 Eye Bar, Monitor, Glass and Groundward controls."""
import argparse
import json
import math
import runpy
from html import escape
from pathlib import Path

ROOT=Path(__file__).resolve().parent
DATA=ROOT/"cr293-eye-glass.json"
ART=ROOT/"cr293-eye-glass.svg"
G=runpy.run_path(str(ROOT/"closing-register.py"))
add,sub,scale,dot,unit,signed,vec,turn=(G[key] for key in ("add","sub","scale","dot","unit","signed","vec","turn"))
cross=G["helpers"]["cross"]
EPS=1e-9
Y=[0,1,0]
Z=[0,0,1]


def angle(a,b):
    a,b=unit(a),unit(b)
    return math.degrees(math.atan2(math.hypot(*cross(a,b)),dot(a,b)))


def finite(origin,direction,corners):
    a,b,_,d=corners
    u,v=sub(b,a),sub(d,a)
    n=unit(cross(u,v))
    den=dot(n,direction)
    if abs(den)<EPS:
        return {"normal_A":n,"plane_state":"parallel"}
    t=dot(n,sub(a,origin))/den
    hit=add(origin,scale(direction,t))
    uv=[dot(sub(hit,a),axis)/dot(axis,axis) for axis in (u,v)]
    margins=[min(x,1-x)*math.hypot(*axis) for x,axis in zip(uv,(u,v))]
    inside=all(m>EPS for m in margins)
    return {"depth":t,"point":signed([hit]),"uv":uv,"normal_A":n,"normal_B":vec(n),
            "margin":min(margins),"inside":inside,"forward":t>EPS}


def depth_face(bounds,z):
    (x,y,_),(u,v,_)=bounds
    return [[x,y,z],[u,y,z],[u,v,z],[x,v,z]]


def top_face(bounds,y):
    (x,_,z),(u,_,v)=bounds
    return [[x,y,z],[x,y,v],[u,y,v],[u,y,z]]


def first_stock(start, direction, limit, stock):
    contacts=[]
    for name,descriptor in stock.items():
        low,high=descriptor["bounds"]
        toward=0
        away=limit
        valid=True
        for x,d,a,b in zip(start,direction,low,high):
            if abs(d)<EPS:
                valid=valid and a-EPS<=x<=b+EPS
            else:
                alpha,beta=sorted(((a-x)/d,(b-x)/d))
                toward=max(toward,alpha)
                away=min(away,beta)
        if valid and toward<=away+EPS and away>EPS and toward<limit-EPS:
            contacts.append({"stock":name,"entry_depth":toward,"exit_depth":away,
                             "entry":signed([add(start,scale(direction,toward))])})
    return sorted(contacts,key=lambda contact:contact["entry_depth"])


def wedge(origin,center,mark):
    a,b=sub(center,origin),sub(mark,origin)
    n=cross(a,b)
    return {"vertex_and_arms":signed([origin,center,mark]),
            "arm_units_A":[unit(a),unit(b)],"arm_units_B":[vec(unit(a)),vec(unit(b))],
            "included_degrees":angle(a,b),"lengths":[math.hypot(*a),math.hypot(*b)],
            "signed_offset_A":sub(mark,center),"signed_offset_B":vec(sub(mark,center)),
            "normal_A":unit(n) if math.hypot(*n)>EPS else None,
            "normal_B":vec(unit(n)) if math.hypot(*n)>EPS else None,
            "mirror_order":signed([mark,origin,center]),"material_finger_contact":None}


def reflect(d,n):
    return sub(d,scale(n,2*dot(d,n)))


def at_receiver(origin,direction,target):
    to=sub(target,origin)
    t=dot(to,direction)
    nearest=add(origin,scale(direction,max(0,t)))
    same_height=None
    if abs(direction[1])>EPS:
        height=(target[1]-origin[1])/direction[1]
        at=add(origin,scale(direction,height))
        same_height={"signed_depth":height,"point":signed([at]),
                     "offset_A":sub(at,target),"offset_B":vec(sub(at,target))}
    residual=sub(nearest,target)
    return {"target":signed([target]),"nearest_forward":signed([nearest]),
            "projection_depth":t,"offset_A":residual,"offset_B":vec(residual),
            "distance":math.hypot(*residual),"same_height":same_height}


def optics(source):
    eye=source["body"]["A"]["eye"]["origin"]
    ebar=source["body"]["A"]["eyeBar"]
    p,seat,ground=(source["medium"][key] for key in ("sacral","seat","groundward"))
    nf=source["monitor"]["faces"]["A"]["origin"]
    monitor=source["stock"]["cb:monitor"]["bounds"]
    glass=source["stock"]["cb:glass"]["bounds"]
    faces={"glass_near":depth_face(glass,glass[0][2]),"glass_rear":depth_face(glass,glass[1][2]),
           "monitor_near":depth_face(monitor,monitor[0][2]),"monitor_rear":depth_face(monitor,monitor[1][2])}
    named={"eye_bar":(eye,ebar["direction"]),
           "light":(source["rays"]["light"]["origin"],source["rays"]["light"]["direction"])}
    for name,contact in source["contact"].items():
        d=contact["record"]["presentation"]["rayA"]["direction"]
        named[name]=(eye,d)
    cases={}
    for name,(origin,d) in named.items():
        cuts={key:finite(origin,d,corners) for key,corners in faces.items()}
        c=cuts["monitor_near"]
        scalar=cuts["glass_near"]
        front=[(key,x) for key,x in cuts.items() if x.get("forward") and x.get("inside")]
        front=sorted(front,key=lambda pair:pair[1]["depth"])
        result={"origin":signed([origin]),"direction_A":d,"direction_B":vec(d),"forward_finite_faces":cuts,
                "ordered_finite_front_hits":[x[0] for x in front],"monitor_lawful_hit":False,
                "first_native_opaque_stock":None,"physical_receiver":None}
        if scalar.get("inside") and scalar.get("forward"):
            gm=reflect(d,scalar["normal_A"])
            gh=scalar["point"]["A"][0]
            result["detached_mirror_at_glass_near"]={"direction_A":gm,"direction_B":vec(gm),
                "point":signed([gh]),"distance_to_sacral":at_receiver(gh,gm,p)["distance"],
                "reverse_error":math.dist(reflect(scale(gm,-1),scalar["normal_A"]),scale(d,-1))}
        if c.get("forward") and c.get("inside"):
            h=c["point"]["A"][0]
            n=c["normal_A"]
            mirror=reflect(d,n)
            toward=unit(sub(p,h))
            reverse=reflect(scale(mirror,-1),n)
            assert math.dist(reverse,scale(d,-1))<EPS
            assert math.dist(vec(mirror),reflect(vec(d),vec(n)))<EPS
            targets={"sacral":p,"seat":seat,"groundward":ground}
            solid={k:v for k,v in source["stock"].items() if k!="cb:glass"}
            contacts=first_stock(origin,d,c["depth"]+1e-8,solid)
            aimed_return={key:finite(h,toward,face) for key,face in faces.items() if key.startswith("glass")}
            pan=finite(h,toward,top_face(source["stock"]["cb:seat"]["bounds"],1.1))
            result.update({"monitor_lawful_hit":True,"first_native_opaque_stock":contacts[0] if contacts else None,
                "first_return_stock_before_sacral":first_stock(h,toward,math.dist(h,p),solid),
                "mirror":{"direction_A":mirror,"direction_B":vec(mirror),
                    "reversed_incident_A":reverse,"involution_residual":math.dist(reverse,scale(d,-1)),
                    "target_misses":{key:at_receiver(h,mirror,t) for key,t in targets.items()}},
                "proposed":{"direction_A":toward,"direction_B":vec(toward),
                    "mirror_angle_difference":angle(toward,mirror),
                    "target_misses":{key:at_receiver(h,toward,t) for key,t in targets.items()},
                    "return_glass_cuts":aimed_return,"pan_top_plane_cut":pan,
                    "segmented_centers":signed([h,p,seat,ground]),
                    "segmented_inverse":signed([ground,seat,p,h]),
                    "sacral_redirection_degrees":angle(sub(p,h),sub(seat,p)),
                    "seat_redirection_degrees":angle(sub(seat,p),sub(ground,seat)),
                    "mounted_redirection":None,"returning_light":None}})
        cases[name]=result

    center=source["monitor"]["center"]
    path=source["unmeasured"]["chaining"]["A"]
    arms=[sub(path[1],path[0]),sub(path[2],path[1])]
    hips=source["medium"]["hips"]
    return {"cases":cases,"fixed_eye_bar":ebar,"seat_groundward":signed([seat,ground]),
            "commissioned_human_one_and_over_across_one":{"lengths":[1,1],
                "prepared_centerward_from_eye":signed([eye,center]),
                "centerward_native":math.dist(eye,center),"centerward_inclination":angle(sub(center,eye),Z),
                "seat_to_eye_rise":eye[1]-seat[1],"eye_to_screen_rise":center[1]-eye[1],
                "horizontal_reach":center[2]-eye[2],"same_scale_or_transform":None},
            "first_touch_halves":{"source_order":source["unmeasured"]["chaining"]["sourceOrder"],
                                  "geometry":signed(path),"chord":math.dist(*path[::2]),
                                  "developed":sum(math.hypot(*a) for a in arms),"angle":angle(*arms),
                                  "normal_A":unit(cross(*arms)),"normal_B":vec(unit(cross(*arms))),
                                  "actual_joint":None,"actual_finger":None},
            "wedges":{name:{"eye":wedge(eye,nf,contact["target"]),"seat":wedge(seat,nf,contact["target"]),
                             "admitted_finite_mark":contact["record"]["presentation"]["finitePoint"]}
                       for name,contact in source["contact"].items()},
            "bodily_hip_wedge":wedge(p,hips["left"],hips["right"]),
            "seat_sacral_ground_collinearity":math.hypot(*cross(sub(p,seat),sub(ground,seat))),
            "native_support_intervals":source["landing"]["intervals"],
            "four_elevation_references":signed([[3,1.75,-3.37],[3,1.75,-2.0875],[3,1.75,-1.0295],[3,1.75,0]]),
            "foot_bottom_control":.210,"physical_foot_receiver":None,
            "structural_table_cob":signed([source["optics"]["structural_table"],
                                          add(source["optics"]["structural_table"],Y)]),
            "finished_table":signed([source["optics"]["finished_table"]]),
            "groundward_file_world_point":None}


def surveyed_plan(source):
    grid=source["fold"]["A"]
    rows=[]
    for room in source["rooms"]:
        eye=room["regarding"]["eye"]
        d=unit(room["regarding"]["direction"])
        limit=math.dist(eye,room["eye_reading"]["hit"])
        tdir=unit(sub(room["table_reading"]["render"]["target"],room["table_reading"]["render"]["origin"]))
        table=room["table_reading"]["render"]["origin"]
        outer=finite(eye,d,grid["before"])
        cells=[]
        if outer.get("forward") and outer.get("inside"):
            for cell in grid["cells"]:
                hit=finite(eye,d,cell["ordered_boundary"])
                if hit.get("inside") and hit.get("forward"):
                    cells.append(cell["id"])
        nearby=[]
        for vertex in grid["vertices"]:
            point=vertex["before"]
            t=dot(sub(point,eye),d)
            if 0<=t<=limit:
                q=add(eye,scale(d,t))
                offset=sub(point,q)
                nearby.append((math.hypot(*offset),vertex["id"],point,t,offset))
        nearest=min(nearby,key=lambda r:r[0]) if nearby else None
        corner=None
        if nearest:
            distance,address,point,t,offset=nearest
            corner={"vertex":address,"near_depth":t,"separation":distance,"point":signed([point]),
                    "signed_plan_lateral":dot(offset,cross(Y,d)),"vertical_offset":offset[1],
                    "adjacent_cells":[cell["id"] for cell in grid["cells"] if address in cell["vertices"]]}
        solids={k:v for k,v in source["stock"].items() if k!="cb:glass"}
        blockers=first_stock(eye,d,limit,solids)
        rows.append({"room":room["id"],"native_bearing":room["survey"]["entered_azimuth"],
                     "camera":signed([eye,room["eye_reading"]["hit"]]),"camera_direction_A":d,"camera_direction_B":vec(d),
                     "camera_threshold":signed([room["regarding"]["toward"]]),
                     "table_camera":signed([table,room["table_reading"]["render"]["target"]]),
                     "table_camera_direction_A":tdir,"table_source_ray":room["table_reading"]["ray"],
                     "door_depth":limit,"corner_candidate":corner,
                     "grid_plane":outer,"cell_hits_interior":cells,
                     "first_native_opaque_stock":blockers[0] if blockers else None,
                     "survey_probe_reaches_door_on_tested_stock":not blockers,
                     "own_first":room["own_first"],"mounted_horse_corner":None})
    assert len(rows)==8
    horse=source["horse"]
    hp=finite(horse[0],unit(sub(horse[1],horse[0])),grid["before"])
    return {"rooms":rows,"cells":[{"source_address":cell["id"],"corners":signed(cell["ordered_boundary"]),
                      "shared_vertices":cell["vertices"]} for cell in grid["cells"]],
            "display_descriptor":{"separation_full_px":4,"screen_break_length_px":12,
                                  "symmetric_each_side_px":2,"zero_gap_overlay":True,"material_opening":None},
            "horse_segment":signed(horse),"horse_grid_extension":hp,
            "horse_segment_reaches_grid":hp.get("forward",False) and hp.get("inside",False) and
                                         hp["depth"]<=math.dist(*horse),"actual_aperture":None}


def crisp(source):
    result={}
    for chart in ("A","B"):
        row=source["ribbon"][chart]["e"]
        original=row["forward"]
        axis=Z if chart=="A" else vec(Z)
        comparisons=[]
        for amount in (0,45,90,135,180):
            new=[turn(point,original[0],axis,amount) for point in original]
            returned=[turn(point,original[0],axis,-amount) for point in new]
            comparisons.append({"detached_bearing":amount,"ordered_endpoints":new,
                                "inverse_error":max(math.dist(a,b) for a,b in zip(original,returned))})
        result[chart]={"original_E":original,"restore_from_original":original,"named_origin":row["source"],
                       "phase_matched_file":None,"comparisons":comparisons}
    return {"E":result,"J":{"catalogue_match":any(row["letter"]=="J" for row in source["e_and_j"]),
                            "fifth_point_trial":signed([[3,1.75,0]]),
                            "same_occurrence_ordered_strokes":None},
            "material_restore":None}


def first_pin(record):
    source=record["native"]
    stored=record["first_pinning_sources"]
    optical=source["body"]["A"]["eye"]["origin"]
    table=source["optics"]["invariant_camera"]
    post=source["world"]["fixed"]["post"]
    ground=source["medium"]["groundward"]
    grid=source["fold"]["A"]
    target=next(v["before"] for v in grid["vertices"] if v["id"]=="vertex/1/3")
    angles=(15,33.75)
    rays=[]
    for amount in angles:
        radians=math.radians(amount)
        direction=[math.sin(radians),0,math.cos(radians)]
        monitor=source["stock"]["cb:monitor"]["bounds"]
        glass=source["stock"]["cb:glass"]["bounds"]
        cuts={name:finite(optical,direction,depth_face(bounds,bounds[0][2]))
              for name,bounds in (("Monitor_near",monitor),("Glass_near",glass))}
        grid_hit=finite(optical,direction,grid["before"])
        delta=sub(target,optical)
        t=dot(delta,direction)
        closest=add(optical,scale(direction,max(0,t)))
        rays.append({"synthetic_relative_address_deg":amount,"origin":signed([optical]),
                     "direction_A":direction,"direction_B":vec(direction),"face_controls":cuts,
                     "grid":grid_hit,"target_closest_forward":signed([closest]),"target_depth":t,
                     "target_miss":math.dist(target,closest),"pin_receipt":None})
    beta=rays[1]["direction_A"]
    frames=[]
    for name,center in (("native_post_Y_1.750",[3,1.75,-3]),("CAP_trial",[3,1.75,-3.37]),
                        ("Constitutional_FOUR",[3,1.75,-2.0875]),("Glass_trial",[3,1.75,-1.0295]),
                        ("J_trial",[3,1.75,0])):
        vector=sub(center,ground)
        end=add(center,beta)
        assert math.dist(sub(end,vector),add(ground,beta))<EPS
        frames.append({"source_office":name,"origin_and_directed_reference":signed([center,end]),
                       "translation_A":vector,"translation_B":vec(vector),"inverse_translation_A":scale(vector,-1),
                       "installed_transform":None})

    def bearing(direction):
        return math.degrees(math.atan2(direction[0],direction[2]))

    aim={}
    for name,origin in (("EYE",optical),("TABLE",table)):
        d=unit(sub(target,origin))
        yaw=bearing(d)
        elevation=math.degrees(math.atan2(d[1],math.hypot(d[0],d[2])))
        blocks=first_stock(origin,d,math.dist(origin,target),
            {key:stock for key,stock in source["stock"].items() if key!="cb:glass"})
        aim[name]={"origin":signed([origin]),"direction_A":d,"direction_B":vec(d),
                   "required_azimuth":yaw,"required_elevation":elevation,
                   "difference_from_synthetic_beta":(yaw-angles[1]+180)%360-180,
                   "corner_only":finite(origin,d,grid["before"]),
                   "first_native_opaque_stock":blocks[0] if blocks else None,"admissible_installed_pitch":None}

    # A disposable preview record tests the guard contract without changing any live File or Wheel state.
    record_id=("detached-fixture","source-revision","begin-issuing-trial")
    preview={}
    def compare(action,key,angle_value=None):
        if action=="pause":
            return None
        if key!=record_id or action!="detached-begin":
            return None
        if "head" in preview and angle_value!=preview["head"]:
            return None
        return preview.setdefault("head",angle_value)
    assert compare("pause",record_id,angles[0]) is None and not preview
    assert compare("detached-begin",record_id,angles[1])==angles[1]
    assert compare("detached-begin",record_id,angles[1])==angles[1]
    assert compare("detached-begin",record_id,angles[1]+1) is None
    assert compare("detached-begin",("foreign",*record_id[1:]),angles[1]) is None
    assert compare("detached-begin",(record_id[0],"stale",record_id[2]),angles[1]) is None
    wrapped=[358,359.5,360,360.5]
    return {"scope":"Detached two-bearing and exact-inverse rehearsal. Actual pause/resume traces are separate.",
            "rays":rays,"kept_preview_head":angles[1],"actual_issuing_boundary":None,"actual_first_pin":None,
            "post":signed(post),"groundward_frame_origin":signed([ground]),"groundward_file_point":None,
            "placed_reference_frames":frames,"candidate_corner":signed([target]),
            "candidate_corner_address":"vertex/1/3","aim_back_from_corner":aim,
            "wrap_control":{"unwrapped":wrapped,"normalised":[x%360 for x in wrapped],
                            "return_raw":list(reversed(wrapped)),"occurrence_retained":True},
            "guard_tests":["pause","duplicate begin","changed angle on duplicate","foreign owner","stale revision"],
            "catalogue_Toes":stored["toes"],"owned_Toes":None,"character_angle":None,
            "angle_contract":"Project both owner-authorized Toe offsets perpendicular to the same U13 axis. Use atan2(axis dot cross(leading radial,trailing radial), leading radial dot trailing radial).",
            "first_missing_character_operand":"Same-occurrence ordered authored Toe endpoints and finite U13 origin, axis and inverse transform."}

def draw(data):
    svg=[]
    navy,teal,rust,ochre,grey="#18363d","#186661","#a44937","#88632a","#758a85"

    def text(x,y,value,size=13,color=navy,weight=400):
        svg.append(f'<text x="{x:.2f}" y="{y:.2f}" font-size="{size}" fill="{color}" font-weight="{weight}">{escape(value)}</text>')

    def line(a,b,color,width=1.5,dash=False):
        decor=' stroke-dasharray="5 5"' if dash else ""
        svg.append(f'<path d="M {a[0]:.2f} {a[1]:.2f} L {b[0]:.2f} {b[1]:.2f}" stroke="{color}" stroke-width="{width}" fill="none"{decor}/>')

    def mark(p,color,r=4):
        svg.append(f'<circle cx="{p[0]:.2f}" cy="{p[1]:.2f}" r="{r}" fill="{color}" stroke="#fffdf7"/>')

    def grid(x,y,w,h,heading,subtitle):
        svg.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="8" fill="#fffdf7" stroke="#c7d9cf"/>')
        text(x+21,y+30,heading,21,navy,700)
        text(x+21,y+54,subtitle,12)

    text(34,36,"CR-293  /  STATION 25  /  EYE BAR FOR REGARDING",13,teal,700)
    text(34,75,"Glass, Sacral CENTER and Groundward",31,navy,700)
    text(34,100,"Native A EX-TENTS. The same source points return through the signed B chart.",13)
    grid(32,124,610,460,"Plan · EIGHT split bearings","4 px display separation. Dashed centerlines give the exact zero-gap overlay.")
    grid(655,124,565,460,"Depth · two different returns","A +Z right, +Y up. The red straight extension follows the proposed downward aim.")
    grid(32,597,610,353,"SIXTEEN signed squares and Horse","Native Constitutional FOUR grid. Indicated candidates are source vertices.")
    grid(655,597,565,353,"TWO Wedges · same face and Mark","The synthetic mark is +.50 along the near Monitor’s transverse axis.")

    plan=lambda p:(340+39*(p[0]-3),374-36*(p[2]+3))
    for row in data["survey"]["rooms"]:
        start,end=map(plan,row["camera"]["A"])
        dx,dy=end[0]-start[0],end[1]-start[1]
        length=math.hypot(dx,dy)
        u=(dx/length,dy/length)
        ortho=(-u[1],u[0])
        line(start,end,grey,1,dash=True)
        for side in (-2,2):
            offset=lambda t:(start[0]+u[0]*t+ortho[0]*side,start[1]+u[1]*t+ortho[1]*side)
            line(offset(17),offset(length*.63-6),teal if side>0 else ochre)
            line(offset(length*.63+6),offset(length),teal if side>0 else ochre)
        mark(end,rust if row["first_native_opaque_stock"] else teal)
        text(end[0]+(-34 if dx<0 else 9),end[1]+(-9 if dy<0 else 14),row["room"][-2:],13,navy,700)
    e=plan(data["optics"]["fixed_eye_bar"]["origin"])
    mark(e,rust,5)
    text(e[0]-45,e[1]-16,"EYE",12,rust,700)
    text(52,554,"Red marks flag intervening tested native stock. Open drawings grant no aperture.",12)

    center=data["optics"]["cases"]["center"]
    h=center["forward_finite_faces"]["monitor_near"]["point"]["A"][0]
    seat_center=center["proposed"]["target_misses"]["seat"]["target"]["A"][0]
    sacral=center["proposed"]["target_misses"]["sacral"]["target"]["A"][0]
    p_ground=center["proposed"]["target_misses"]["groundward"]["target"]["A"][0]
    hit_ground=center["proposed"]["target_misses"]["groundward"]["same_height"]["point"]["A"][0]
    depth=lambda p:(1002+82*(p[2]+3),526-114*p[1])
    line(depth([3,0,-5.2]),depth([3,0,-0.75]),grey)
    line(depth([3,1.5,-1.01]),depth([3,3.05,-1.01]),navy,4)
    line(depth([3,1.75,-1.034]),depth([3,3.05,-1.034]),teal,1.7,True)
    line(depth(center["origin"]["A"][0]),depth(h),teal,2.5)
    line(depth(h),depth(hit_ground),rust,2,True)
    m= center["mirror"]["direction_A"]
    line(depth(h),depth(add(h,scale(m,1.3))),ochre,2,True)
    mark(depth(h),navy)
    mark(depth(center["origin"]["A"][0]),teal)
    mark(depth(sacral),rust)
    mark(depth(seat_center),teal)
    mark(depth(p_ground),teal)
    mark(depth(hit_ground),rust)
    text(1124,236,"Monitor",12,navy,700)
    text(1020,242,"mirror",12,ochre,700)
    text(966,329,"EYE",12,teal,700)
    text(908,386,"Sacral",12,rust,700)
    text(1011,425,"Seat",12,teal,700)
    text(1012,516,"Groundward",12,teal,700)
    text(815,514,"straight miss",12,rust,700)
    text(676,558,"A supported redirect at the centered receiver remains NIL.",12)

    inset=lambda local:(156+61*local[0],888-46*local[1])
    for row in range(4):
        for col in range(4):
            corners=[inset(p) for p in ((col,row),(col+1,row),(col+1,row+1),(col,row+1))]
            for a,b in zip(corners,corners[1:]+corners[:1]):
                line(a,b,grey,1)
            x,y=inset((col+.1,row+.46))
            text(x,y,f"{col}/{row}",12,teal,700)
    for room in data["survey"]["rooms"]:
        near=room["corner_candidate"]
        if near:
            col,row=map(int,near["vertex"].split("/")[-2:])
            mark(inset((col,row)),ochre,3)
    hp=data["survey"]["horse_grid_extension"]
    u,v=hp["uv"]
    mark(inset((4*u,4*v)),rust,5)
    text(417,743,"Horse extension",12,rust,700)
    text(417,764,"u=.500000",12)
    text(417,785,"v=.234232",12)
    text(417,810,"Y=1.204598",12)
    text(417,831,"Horse ends at Y=1.000",12)
    text(53,931,"Labels retain source square/column/row. A red extension marks geometric comparison.",12)

    text(679,717,"EYE wedge",16,teal,700)
    text(679,743,"13.187970° · arms 2.133776 and 2.191575",13,teal)
    text(679,785,"SEAT wedge",16,ochre,700)
    text(679,810,"11.612451° · exact same Mark from the Seat",13,ochre)
    text(679,849,"The .50 + .50 FIRST TOUCH comparison keeps its own right angle.",12)
    text(679,877,"Eye, Finger and Sacral–Hip support keep their separate origins.",12)
    text(679,908,"Monitor face center admits the prepared ray; outside finite Mark refuses.",12,rust)
    grid(32,963,1188,195,"FIRST PINNING · raw view and detached bearing",
         "Observed ROUNDABOUT pauses retained the same FIRST. The preview stores a separate read-only candidate.")
    foot=(152,1117)
    for index,row in enumerate(data["first_pin"]["rays"]):
        d=row["direction_A"]
        end=(foot[0]+130*d[0],foot[1]-92*d[2])
        color=teal if index==0 else rust
        line(foot,end,color,2.2,index==1)
        mark(end,color)
        text(end[0]+7,end[1]+(18 if index else -8),str(row["synthetic_relative_address_deg"])+"°",12,color,700)
    mark(foot,navy)
    text(69,1140,"Detached +Z frame",11)
    text(350,1049,"Pause   →   Resume   →   Pause   →   Exact Return",15,teal,700)
    text(350,1079,"The 33.75° placement sample is distinct from the rendered Camera direction.",13)
    text(350,1107,"The first catalogue T orders Leading → Trailing at addresses 0 → .04.",13)
    text(350,1135,"Actual Issuing event, FIRST PIN and same-owner Toe-to-U13 transform remain NIL.",12,rust)
    return ('<svg xmlns="http://www.w3.org/2000/svg" width="1252" height="1180" viewBox="0 0 1252 1180" role="img" aria-labelledby="title">'
            '<title id="title">CR-293 Eye Bar, Glass and Groundward signed comparisons</title>'
            '<style>text{font-family:system-ui,sans-serif}</style><rect width="1252" height="1180" fill="#eef4ee"/>'
            '<view id="plan" viewBox="23 115 627 474"/><view id="depth" viewBox="647 115 582 474"/>'
            '<view id="corner" viewBox="23 589 627 369"/><view id="first-pin" viewBox="23 958 1205 208"/>'
            +"\n".join(svg)+"</svg>\n")


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check",action="store_true")
    args=parser.parse_args()
    record=json.loads(DATA.read_text())
    source=record["native"]
    record["computed"]={"optics":optics(source),"survey":surveyed_plan(source),"crisp":crisp(source),
                        "first_pin":first_pin(record)}
    image=draw(record["computed"])
    content=json.dumps(record,ensure_ascii=False,sort_keys=True,indent=2)+"\n"
    if args.check:
        assert content==DATA.read_text(),"Signed data changed"
        assert image==ART.read_text(),"Signed Plating changed"
    else:
        DATA.write_text(content)
        ART.write_text(image)
    print("Two chart returns · finite Eye/Glass comparisons · eight surveyed rays · sixteen source cells")


if __name__=="__main__":
    main()
