"""Recompute the signed CR-292 closing controls and render the Station 25 Plating."""
import argparse
import json
import math
import runpy
from html import escape
from pathlib import Path

ROOT = Path(__file__).resolve().parent
DATA = ROOT / "closing-register.json"
PLATE = ROOT / "closing-register.svg"
EPS = 1e-9
helpers = runpy.run_path(str(ROOT / "groundward-six.py"))
add, sub, scale, dot, unit, c, ci, vec, rotate, cut = (
    helpers[name] for name in ("add","sub","scale","dot","unit","c","c_inverse","direction","yaw","line_face")
)
UP = [0,1,0]


def read(path):
    return json.loads(path.read_text())


def signed(points):
    b = [c(p) for p in points]
    return {"A":points,"B":b,"inverse_A":[ci(p) for p in b],
            "inverse_residual":max(math.dist(p,ci(q)) for p,q in zip(points,b))}


def turn(p, pivot, axis, degrees):
    return add(pivot,rotate(sub(p,pivot),axis,math.radians(degrees)))


def azimuth(direction):
    return math.degrees(math.atan2(direction[0],direction[2]))


def angle(a,b):
    return math.degrees(math.atan2(math.hypot(*helpers["cross"](a,b)),dot(a,b)))


def depth_face(bounds, z):
    (x0,y0,_),(x1,y1,_) = bounds
    return [[x0,y0,z],[x1,y0,z],[x1,y1,z],[x0,y1,z]]


def ray_to_point(source, direction, p):
    direction = unit(direction)
    t = dot(sub(p,source),direction)
    q = add(source,scale(direction,max(t,0)))
    return {"parameter":t,"nearest":signed([q]),"distance":math.dist(q,p),
            "target_displacement_A":sub(q,p),"target_displacement_B":vec(sub(q,p))}


def frames(world):
    g = [3,0,-3]
    y = 1.75
    centers = [g,[3,0,0],[3,0,3]]
    here = [[0,0,-6],[6,0,-6],[6,0,0],[0,0,0]]
    over = [[0,0,0],[6,0,0],[6,0,6],[0,0,6]]
    cubes = []
    for name, floor in (("HERE",here),("OVER-ACROSS",over)):
        candidate = []
        for i,p in enumerate(floor,1):
            interface = p[2]==0
            candidate.append({"address":f"{name}:post/{i}","foot_office":"joint floor" if interface else
                              ("Groundward HERE trial" if name=="HERE" else "OVER ACROSS trial"),
                              "course":signed([p,[p[0],6,p[2]]]),
                              "ground_to_candidate_ceiling":signed([p,[p[0],y,p[2]]]),
                              "shared_position_only":interface,"original_folder_receipt":None,"physical_post_id":None})
        cubes.append({"office":name,"posts":candidate,"ordered_floor":signed(floor),
                      "internal_plane":signed([[p[0],y,p[2]] for p in floor]),
                      "roof":signed([[p[0],6,p[2]] for p in floor])})
    perimeter = [[0,0,0],[6,0,0],[6,6,0],[0,6,0]]
    near = [[0,0,-6],[6,0,-6],[6,6,-6],[0,6,-6]]
    far = [[0,0,6],[6,0,6],[6,6,6],[0,6,6]]
    native_bound = world["six"]
    joins = []
    for i,label in enumerate(("Groundward sill","Right edge","Top frame rail","Left edge")):
        a,b = [perimeter[i],perimeter[(i+1)%4]]
        if a[0]==b[0]:
            within = 6 if native_bound[0][0] <= a[0] <= native_bound[1][0] else 0
        else:
            within = min(native_bound[1][0],max(a[0],b[0]))-max(native_bound[0][0],min(a[0],b[0]))
        joins.append({"id":f"JOIN/{i+1}","reference":label,"endpoints":signed([a,b]),
                      "inverse_order":signed([b,a]),"finite_length":math.dist(a,b),
                      "length_inside_native_six":within,"paired_owner_joint":None,
                      "front_to_back_axial_control":signed([near[i],perimeter[i],far[i]])})
    plan=[signed([[3,0,start],[3,0,start+step]]) for step in (3,1.5)
          for start in (-6+i*step for i in range(int(12/step)))]
    assert [row["length_inside_native_six"] for row in joins]==[4.5,6,4.5,0]
    assert native_bound[0]==[1.5,0,-5.5]
    assert native_bound[1]==[7.5,6,.5]
    return {"cubes":cubes,"join_edges":joins,"centerline_intervals":plan,"candidate_centers":signed(centers),
            "appointed_fifth":signed([[3,0,0],[3,y,0]]),
            "native_groundward_post":signed(world["fixed"]["post"]),
            "reference_ones":signed(world["fixed"]["zero_one"]),
            "native_six":native_bound,"native_eight":world["eight"],
            "fixed_six_floor_overlap":{"HERE":4.5*5.5,"OVER-ACROSS":4.5*.5},
            "internal_ceiling_to_roof":6-y,"mounted":None,"groundward_folder_retained":True}


def elevation_controls(standing, frame):
    out = []
    cap = standing["captured"]["native"]["charts"]["A"]["groundward"]["cap"]["columns"]
    for cube,chart in zip(frame["cubes"],("A","B")):
        owner = "FT / HERE" if chart=="A" else "TF / OVER ACROSS"
        rows = []
        for post in cube["posts"]:
            foot,end = post["ground_to_candidate_ceiling"]["A"]
            normal = UP if chart=="A" else vec(UP)
            rows.append({"office":owner,"candidate_id":post["address"],
                         "elected_holding":None,"authored_phase":None,
                         "trial_endpoints":post["ground_to_candidate_ceiling"],
                         "trial_inverse_order":signed([end,foot]),"normal_signed":normal,
                         "stock_control_distances":[{"operand":s["id"],
                                                     "depth_A":round(end[2]-s["forward"][1][2],12),
                                                     "delta_A":sub(end,s["forward"][1]),
                                                     "gap":math.dist(end,s["forward"][1])} for s in cap],
                         "appointed_ordered_ceiling_receiver":None,"same_occurrence_material_mate":None,
                         "loaded_support":None})
        out.append({"chart":chart,"owner_trial":owner,"four_addressed_ceiling_candidates":rows,
                    "four_native_cap_controls":standing["captured"]["native"]["charts"][chart]["groundward"]["cap"]["columns"]})
    return out


def optical(world, seat, body, trial):
    eye = body["eye"]["origin"]
    glass = world["stock"]["cb:glass"]["bounds"]
    monitor = world["stock"]["cb:monitor"]["bounds"]
    outer = [depth_face(glass,z) for z in [glass[0][2],glass[1][2]]]
    monitor_faces = [depth_face(monitor,z) for z in [monitor[0][2],monitor[1][2]]]
    forward = sub(trial,eye)
    outgoing = [cut(eye,trial,f) for f in outer]
    assert all(not r["inside"] for r in outgoing)
    short = [glass[0][1]-r["point_A"][1] for r in outgoing]
    assert all(abs(a-b)<EPS for a,b in zip(short,[.041360,.041000]))
    moved = seat["signed"]["body"]["head"]["eye"]["unposed_and_pose"]["A"][1]
    fixed = body["eye"]["direction"]
    head_direction = rotate(rotate(fixed,[1,0,0],math.radians(-40)),UP,math.radians(-35))
    light = body["light"]
    returning = scale(forward,-1)
    from_light = add(light["origin"],light["direction"])
    cut_light = [cut(light["origin"],from_light,f) for f in outer]
    reverse_supported = [cut(trial,eye,f) for f in outer]
    for result,back in zip(outgoing,reverse_supported):
        assert math.isclose(result["t"]+back["t"],1,abs_tol=EPS)
        assert math.dist(result["point_A"],back["point_A"]) < EPS
    table = world["stock"]["cb:table"]["bounds"]
    table_controls = []
    table_center=[6,3.02,-2]
    for level in (table[0][1],3,table[1][1]):
        parameter=(level-eye[1])/forward[1]
        hit=add(eye,scale(forward,parameter))
        radial=math.hypot(hit[0]-table_center[0],hit[2]-table_center[2])
        table_controls.append({"Y":level,"parameter":parameter,"plane_cut":signed([hit]),
                               "radial_distance":radial,"inside_table_rim":radial<=1.5})
    needle=[[2.30,1.20,-1.40],[2.30,1.55,-1.40]]
    return {"eye_to_trial":signed([eye,trial]),"direction_A":forward,"direction_B":vec(forward),
            "slope_dimensionless":forward[1]/forward[2],"fixed_bar":body["eyeBar"],
            "bar_tip_to_aim_lift":forward[1]/forward[2]*(body["eyeBar"]["tip"][2]-eye[2]),
            "bar_aim_angle_degrees":angle(fixed,forward),
            "at_monitor_centre_gap":glass[0][1]-(eye[1]+forward[1]/forward[2]*2),
            "glass":outgoing,"glass_shortfalls":short,"then_opaque_monitor":[cut(eye,trial,f) for f in monitor_faces],
            "ideal_inverse_direction_A":returning,"ideal_inverse_direction_B":vec(returning),
            "inverse_same_glass_miss":reverse_supported,"actual_receiver":None,"actual_authorized_return_light":None,
            "filed_light":{"line":signed([light["origin"],from_light]),"direction_A":light["direction"],
                           "direction_B":vec(light["direction"]),
                           "degrees_vs_ideal_return":angle(light["direction"],returning),
                           "glass":cut_light,"to_entering_eye":ray_to_point(light["origin"],light["direction"],eye)},
            "moving_eye":{"line":signed([moved,add(moved,head_direction)]),
                          "direction_A":head_direction,"direction_B":vec(head_direction),
                          "glass_on_own_direction":[cut(moved,add(moved,head_direction),f) for f in outer],
                          "glass_if_aimed_at_trial":[cut(moved,trial,f) for f in outer],
                          "degrees_to_trial":angle(head_direction,sub(trial,moved)),
                          "fixed_bar_ordinary_identity_unchanged":True},
            "water_table_comparison":table_controls,"quilling_stitching_needle":{
                "source":"Third Machine Atlas / localities.md · native axis",
                "line":signed(needle),"axis_A":unit(sub(needle[1],needle[0])),"receiver":None,
                "maximum_below_ceiling":trial[1]-needle[1][1],
                "axis_horizontal_gap_to_ceiling_center":math.hypot(needle[0][0]-trial[0],needle[0][2]-trial[2])},
            "appointed_one":{"native_expression":"1.10(1-1/sqrt(2))","value":1.1*(1-1/math.sqrt(2)),
                             "same_course_calibration":None}}


def parent_local(source,frame):
    rows=source["rows"]
    pivot=rows[0]["seat"]["A"]
    original,second=[row["center"] for row in rows[0]["candidates"]]
    shift=sub(second,original)
    posts=[]
    edges=[edge["endpoints"]["A"] for edge in frame["join_edges"]]
    for row in rows:
        degrees=row["rotation"]["degrees"]
        turned=lambda p: turn(p,pivot,UP,degrees)
        undo=lambda p: turn(p,pivot,UP,-degrees)
        delta=rotate(shift,UP,math.radians(degrees))
        after=lambda p: add(turned(p),delta)
        back=lambda p: undo(sub(p,delta))
        wrong=lambda p: turned(add(p,delta))
        inverse_error=max(math.dist(back(after(p)),p) for edge in edges for p in edge)
        assert math.dist(after(original),row["candidates"][1]["center"])<EPS and inverse_error<EPS
        posts.append({"door":row["id"],"parent_degrees_about_A_UP":degrees,"pivot":signed([pivot]),
                      "pivot_residual":math.dist(turned(pivot),pivot),
                      "local_displacement_A":delta,"local_displacement_B":vec(delta),
                      "composed_center":signed([after(original)]),
                      "wrong_order_residual":math.dist(wrong(original),after(original)),
                      "candidate_edges":[{"id":f"JOIN/{i+1}","forward":signed([after(p) for p in edge]),
                                          "return":signed([back(after(p)) for p in edge])} for i,edge in enumerate(edges)],
                      "inverse_residual":inverse_error,"native_receiver":row["live_registry"],
                      "authored_shared_post_endpoint":None,"same_occurrence_support":None})
    return posts


def pitch_controls():
    rows=[]
    for z in (.025,.145):
        p=[0,0,z]
        a=rotate(p,[1,0,0],math.pi/4)
        b=rotate(p,[1,0,0],-math.pi/4)
        returned=rotate(b,[1,0,0],math.pi/4)
        assert math.dist(returned,p)<EPS and abs(b[1]-z/math.sqrt(2))<EPS
        rows.append({"moment_arm":z,"active_RX_positive_height":a[1],"active_RX_negative_height":b[1],
                     "projectioning_positive_height":b[1],"B_signed_displacement_Z_prime":-b[1],
                     "inverse_vector_A":returned})
    return rows


def compute():
    world=read(ROOT.parents[1]/"source-world.json")
    seat=read(ROOT/"seat-contact-fifth-point.json")
    fixed=read(ROOT/"standing-geometry.json")["charts"]["A"]["fixed_body"]
    room=read(ROOT/"eight-roomings.json")
    frame=frames(world)
    return {"frames":frame,"elevations":elevation_controls(seat,frame),
            "optics":optical(world,seat,fixed,frame["appointed_fifth"]["A"][1]),
            "roomings":{"opposed":seat["signed"]["roomings"],"parent_local":parent_local(room,frame)},
            "pitch":pitch_controls(),"retained_scope":seat["signed"]["body"]["counts"]}


def agree_with_native(result, readings):
    """Compare the signed independently measured control with Gobbs's successor."""
    def same_sequence(expected, actual):
        assert len(expected)==len(actual)
        assert all(math.dist(a,b)<EPS for a,b in zip(expected,actual))

    for chart, reading in readings.items():
        frame=result["frames"]
        ceiling=reading["ceiling"]
        same_sequence(frame["native_groundward_post"][chart],reading["post"]["forward"])
        same_sequence(frame["reference_ones"][chart],reading["floor"]["reference_ones"]["forward"])
        same_sequence(frame["appointed_fifth"][chart][-1:], [ceiling["proposed_fifth_point"]])
        same_sequence(result["optics"]["eye_to_trial"][chart],ceiling["trial_forward"])
        for trial, native in zip(frame["join_edges"],reading["floor"]["candidate_edges"]):
            same_sequence(trial["endpoints"][chart],native["endpoints"])
            same_sequence(trial["inverse_order"][chart],native["inverse"])
            assert native["supported_post"] is None
        for trial, native in zip(result["optics"]["glass_shortfalls"],ceiling["glass"]):
            assert abs(trial-native["shortfall"])<EPS and not native["cut"]["inside"]
        assert all(ceiling[field] is None for field in
                   ("actual_issuer","actual_receiver","actual_returning_light"))
        assert reading["post"]["over_across_mate"] is None
        assert reading["post"]["bottom_post_comparison"]["ordered_physical_edges"] is None
        assert reading["post"]["folder_world_point"] is None


def draw(data):
    fig=[]
    ink, teal, rust, gold = "#17333c","#146461","#a44d3c","#976e22"

    def text(x,y,label,size=12,weight=400,color=ink):
        fig.append(f'<text x="{x}" y="{y}" font-size="{size}" font-weight="{weight}" fill="{color}">{escape(label)}</text>')

    def line(points,color=ink,width=2,fill="none",closed=False,dash=False):
        pts=" ".join(f"{x:.2f},{y:.2f}" for x,y in points)
        tag="polygon" if closed else "polyline"
        style=' stroke-dasharray="6 4"' if dash else ""
        fig.append(f'<{tag} points="{pts}" fill="{fill}" stroke="{color}" stroke-width="{width}"{style}/>')

    def mark(p,color,radius=4):
        fig.append(f'<circle cx="{p[0]:.2f}" cy="{p[1]:.2f}" r="{radius}" fill="{color}" stroke="#fffdf6"/>')

    def panel(x,y,w,h,title,sub):
        fig.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="9" fill="#fffdf7" stroke="#cad8d0"/>')
        text(x+22,y+32,title,20,700)
        text(x+22,y+55,sub)

    text(32,35,"CR-292   /   MACHINE ATLAS   /   STATION 25",13,700,teal)
    text(32,77,"Two CUBICAL frames and the proposed ceiling",32,700)
    text(32,102,"Bill Green XXVI · native EX-TENTS and signed chart B · AT REST YELLOW · TURN ZERO",13)
    model=data["frames"]
    here,across=model["cubes"]
    floor1,floor2=here["ordered_floor"]["A"],across["ordered_floor"]["A"]
    target=model["appointed_fifth"]["A"][1]
    g=model["native_groundward_post"]["A"][0]

    panel(32,128,530,385,"Plan · the two floors","A +Z right, +X up · each side SIX")
    plan=lambda p:(284+29*p[2],388-29*p[0])
    line(list(map(plan,floor1)),teal,2,"#dceee7",closed=True)
    line(list(map(plan,floor2)),gold,2,"#f5e8c9",closed=True)
    (x0,_,z0),(x1,_,z1)=model["native_six"]
    line(list(map(plan,[[x0,0,z0],[x1,0,z0],[x1,0,z1],[x0,0,z1]])),rust,1.5,closed=True,dash=True)
    for x in (0,6):
        for z in (-6,0,6):
            mark(plan([x,0,z]),teal if z<0 else gold)
    mark(plan(g),ink)
    mark(plan(target),rust)
    text(142,247,"HERE",13,700,teal)
    text(317,247,"OVER ACROSS",13,700,gold)
    text(115,317,"G",13,700,ink)
    text(294,317,"Joint center",13,700,rust)
    for i in range(9):
        z=-6+i*1.5
        x,_=plan([0,0,z])
        line([(x,414),(x,425)],ink if i%2==0 else teal,1)
        if i%2==0:
            text(x-7,442,str(round(z)),11)
    line([(110,419),(458,419)],ink,1)
    text(54,477,"TWELVE = four THREES = eight 1.50 intervals",12,700)
    text(54,497,"Dashed outline: native fixed SIX in plan.",12)

    panel(582,128,610,385,"Elevation · common ordinate and finite miss","A +Z right, +Y up · B +Y′ right, −Z′ up")
    optical=data["optics"]
    eye=optical["eye_to_trial"]["A"][0]
    elev=lambda p:(1110+119*p[2],442-102*p[1])
    top=1.75
    for z,name,color in [(-3.37,"CAP",teal),(-2.0875,"Inclined FOUR",gold),(-1.0295,"Glass",teal),(0,"Fifth trial",rust)]:
        x,y=elev([3,top,z])
        mark((x,y),color)
        text(x-15,y-16,name,11,650,color)
    line([elev([3,top,-3.50]),elev(target)],gold,1,dash=True)
    line([elev([3,0,-3.65]),elev([3,0,.12])],teal,1.3)
    line([elev([3,top,-1.03]),elev([3,2.4,-1.03])],teal,2)
    line([elev(eye),elev(target)],rust,2)
    line([elev(eye),elev(optical["fixed_bar"]["tip"])],teal,2)
    for surface in optical["glass"]:
        mark(elev(surface["point_A"]),rust,3.5)
    mark(elev(eye),ink)
    text(739,293,"Eye and fixed Bar",12,700,teal)
    text(1000,293,"Ceiling aim",12,700,rust)
    text(608,473,"Glass shortfalls: .041360 and .041000 native EX-TENT",12,700)
    text(608,495,"A y=1.750 · B z′=−1.350 · actual returning Light still open.",12)

    panel(32,536,720,410,"Oblique · ordered Posts and four common-face edges","Candidate frame corners and fixed native Post stand at separate addresses.")
    oblique=lambda p:(385+36*(p[0]-3)+27*p[2],782-16*p[1]-6*p[2]+9*(p[0]-3))
    for frame,color,fill in ((here,teal,"#dceee7"),(across,gold,"#f5e8c9")):
        line(list(map(oblique,frame["ordered_floor"]["A"])),color,1.5,fill,closed=True)
        line(list(map(oblique,frame["internal_plane"]["A"])),color,1.4,closed=True,dash=True)
        line(list(map(oblique,frame["roof"]["A"])),color,1.2,closed=True)
        for post in frame["posts"]:
            line(list(map(oblique,post["course"]["A"])),color,1.8)
    for edge in model["join_edges"]:
        line(list(map(oblique,edge["endpoints"]["A"])),rust,3)
    line(list(map(oblique,model["native_groundward_post"]["A"])),ink,2.6)
    mark(oblique(target),rust,5)
    mark(oblique(g),ink)
    text(55,873,"JOIN perimeter inside fixed SIX: Groundward 4.50 · right 6.00 · top 4.50 · left 0.00.",12,700)
    text(55,898,"Dashed sections show internal Y=1.750. The roof is Y=6.",12)
    text(55,922,"The fixed Groundward Post at (3,0,−3) is THREE from the joint in plan.",12)

    panel(772,536,420,410,"Signed inverse · unresolved joints","Common chart C(x,y,z) = (x+3, z+5.02, .4−y)")
    text(797,625,"FOUR + FOUR addressed trial columns",13,700,teal)
    text(797,650,"A +1.750 on Y   ·   B −1.750 on Z′",13)
    text(797,672,"Owner-local receiver, source occurrence and load: NIL",12)
    text(797,712,"FROM HERE",13,700,rust)
    text(797,736,"Finite Glass miss precedes the opaque Monitor.",12)
    text(797,762,"TOWARD HERE",13,700,rust)
    text(797,786,"The reverse control meets the same missed cuts.",12)
    text(797,808,"An actual returning Light source remains unregistered.",12)
    text(797,850,"Parent rotation → local displacement",13,700,teal)
    text(797,875,"Undo the local displacement, then the parent.",12)
    text(797,902,"Wrong order changes the world point for /02–/08.",12)
    return ('<svg xmlns="http://www.w3.org/2000/svg" width="1224" height="976" viewBox="0 0 1224 976" '
            'role="img" aria-labelledby="title desc"><title id="title">CR-292 closing Plating</title>'
            '<desc id="desc">Plan, elevation and oblique of the two CUBICAL frames, four joining edges, '
            'internal ceiling, both signed controls and the finite Glass miss.</desc>'
            '<style>text{font-family:system-ui,sans-serif}</style><rect width="1224" height="976" fill="#eef4ed"/>'
            + "".join(fig) + "</svg>\n")


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check",action="store_true")
    args=parser.parse_args()
    record=read(DATA)
    record["signed"]=compute()
    if "changed_native" in record:
        agree_with_native(record["signed"],record["changed_native"])
    content=json.dumps(record,ensure_ascii=False,sort_keys=True,indent=2)+"\n"
    svg=draw(record["signed"])
    if args.check:
        assert DATA.read_text()==content, "Closing geometry JSON changed"
        assert PLATE.read_text()==svg, "Closing Plating changed"
    else:
        DATA.write_text(content)
        PLATE.write_text(svg)
    print("TWO CUBICAL · FOUR joining edges · eight signed ceiling operands · eight inverses · finite Glass miss")


if __name__=="__main__":
    main()
