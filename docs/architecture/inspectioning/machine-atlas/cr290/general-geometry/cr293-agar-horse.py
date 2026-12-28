"""CR-293 Station 25 source comparison and coordinated cutaway."""
import argparse
import json
import math
import runpy
from html import escape
from itertools import combinations
from pathlib import Path

ROOT = Path(__file__).resolve().parent
DATA = ROOT / "cr293-agar-horse.json"
PLATE = ROOT / "cr293-agar-horse.svg"
GEOMETRY = runpy.run_path(str(ROOT / "closing-register.py"))
add, sub, scale, dot, unit, signed, turn = (
    GEOMETRY[name] for name in ("add", "sub", "scale", "dot", "unit", "signed", "turn")
)
chart_vector = GEOMETRY["vec"]
cross = GEOMETRY["helpers"]["cross"]
UP, X, REAR = [0, 1, 0], [1, 0, 0], [0, 0, -1]
EPS = 1e-9


def mean(points):
    return [sum(axis) / len(points) for axis in zip(*points)]


def face(corners):
    u, v = unit(sub(corners[1], corners[0])), unit(sub(corners[3], corners[0]))
    normal = cross(u, v)
    return {"corners": signed(corners), "center": signed([mean(corners)]),
            "basis_A": [u, v, normal], "basis_B": [chart_vector(axis) for axis in (u, v, normal)],
            "edges": [math.dist(corners[0], corners[i]) for i in (1, 3)]}


def perpendiculars(native):
    (sx, _, sz), (tx, y, tz) = native["apparatus"]["cb:seat"]["bounds"]
    (mx, my, mz), (nx, ny, _) = native["apparatus"]["cb:monitor"]["bounds"]
    pan = face([[sx,y,tz],[tx,y,tz],[tx,y,sz],[sx,y,sz]])
    monitor = face([[mx,ny,mz],[nx,ny,mz],[nx,my,mz],[mx,my,mz]])
    ground = face(native["native_squares"][0]["boundary"][:4])
    frame = native["prepared"]["offices"][0]["a"]["corners"]
    z = min(point[2] for point in frame)
    xl, xr = min(p[0] for p in frame), max(p[0] for p in frame)
    floor_y = native["prepared"]["frame"]["floor"][1]
    ceil_y = native["prepared"]["frame"]["ceiling"][1]
    wall = face([[xl,ceil_y,z],[xr,ceil_y,z],[xr,floor_y,z],[xl,floor_y,z]])
    first = {"source": "Seat Pan top to finite native near Monitor", "from":pan, "to":monitor, "axis_A":X,
             "axis_B":chart_vector(X), "pivot":signed([[3,y,mz]]), "degrees":-90,
             "extended_planes_common_line":signed([[mx,y,mz],[nx,y,mz]]),
             "finite_closest_pair":signed([[3,y,tz],[3,my,mz]]),
             "finite_distance":math.dist([3,y,tz],[3,my,mz]), "mounted":None}
    second = {"source": "Groundward HERE to near ruled plane of prepared ClosingFraming SIX",
              "from":ground, "to":wall, "axis_A":X, "axis_B":chart_vector(X),
              "pivot":signed([[3,floor_y,z]]), "degrees":-90,
              "finite_common_segment":signed([[1,floor_y,z],[5,floor_y,z]]),
              "finite_distance":0, "mounted":None,
              "floor_to_ceiling_dot":dot(native["prepared"]["offices"][0]["a"]["normal"],
                                         native["prepared"]["offices"][1]["a"]["normal"])}
    for pair in (first, second):
        p = pair["pivot"]["A"][0]
        f, t = pair["from"]["center"]["A"][0], pair["to"]["center"]["A"][0]
        nf, nt = pair["from"]["basis_A"][2], pair["to"]["basis_A"][2]
        assert math.dist(turn(nf, [0,0,0], pair["axis_A"], pair["degrees"]), nt) < EPS
        pair["normal_dot"] = dot(nf, nt)
        pair["center_fit_translation_A"] = sub(t, turn(f, p, X, -90))
        pair["center_fit_translation_B"] = chart_vector(pair["center_fit_translation_A"])
        pair["axis_angle_residual"] = abs(math.degrees(math.acos(dot(nf, nt))) - 90)
    def forward(point, pair):
        return add(turn(point, pair["pivot"]["A"][0], X, -90), pair["center_fit_translation_A"])

    def back(point, pair):
        return turn(sub(point, pair["center_fit_translation_A"]), pair["pivot"]["A"][0], X, 90)

    bridge = sub(ground["center"]["A"][0], monitor["center"]["A"][0])
    selected = pan["corners"]["A"][0]
    through_first = forward(selected, first)
    on_ground_chart = add(through_first, bridge)
    output = forward(on_ground_chart, second)
    recovered = back(sub(back(output, second), bridge), first)
    wrong = forward(add(forward(selected, second), bridge), first)
    assert math.dist(recovered, selected) < EPS and math.dist(wrong, output) > EPS
    return {"seat_monitor":first, "groundward_restep":second, "reliable_existing_seam":native["incidence"],
            "order":{"bridge_after_first_A":bridge,"bridge_after_first_B":chart_vector(bridge),
                     "forward":signed([selected,through_first,on_ground_chart,output]),
                     "return":signed([output,back(output,second),through_first,recovered]),
                     "inverse_residual":math.dist(recovered,selected),
                     "wrong_order_point":signed([wrong]), "wrong_order_residual":math.dist(wrong,output),
                     "translation_at_world_ZERO":signed([forward(add(forward([0,0,0],first),bridge),second)]),
                     "installed_transform":None}}


def axle_and_diagonal(native):
    axle = native["axle"]
    center = axle["origin"]
    k = axle["basis"][-1]
    half_side = axle["width"] / 2
    mark = add(center, [half_side, 0, half_side])
    xt, yt = [next(course for course in native["ribbon_sources"] if course["id"] == key)
              for key in ("xt-toward-yt", "yt-toward-yt")]
    end = xt["points"][-1]
    start = yt["points"][0]
    xt_dir, yt_dir = [unit(sub(course["points"][-1], course["points"][0])) for course in (xt,yt)]
    difference = sub(start,end)
    basis = native["reliable"]["here"]["basis"]
    constitutional = native["native_squares"][1]["boundary"][:4]
    named = dict(zip(("LL","LR","UR","UL"), constitutional))
    constitutional_face = face(constitutional)
    turned_rows = []
    for address in (0,1):
        degrees = address * 360 * native["footing_turn"]
        spun = turn(mark,center,k,degrees)
        moved_points = {key:turn(point,center,k,degrees) for key,point in named.items()}
        original_again = [turn(point,center,k,-degrees) for point in moved_points.values()]
        candidate_datum = turn(end,center,k,degrees)
        direction_a = turn(xt_dir,[0,0,0],k,degrees)
        direction_b = turn(basis[0],[0,0,0],k,degrees)
        assert math.dist(candidate_datum,end)<EPS and math.dist(direction_a,xt_dir)<EPS
        assert abs(dot(sub(spun,center),k)) < EPS
        assert abs(math.dist(spun,center)-math.dist(mark,center)) < EPS
        assert max(math.dist(p,q) for p,q in zip(named.values(),original_again)) < EPS
        turned_rows.append({"address":address,"degrees":degrees,"pivot":signed([center]),
                            "stock_mark":signed([mark,spun,turn(spun,center,k,-degrees)]),
                            "plane_residual":dot(sub(spun,center),k),
                            "radius_residual":math.dist(spun,center)-math.dist(mark,center),
                            "axis_origin":signed([end,candidate_datum]),
                            "axis_direction_A":direction_a,"axis_direction_B":chart_vector(direction_a),
                            "transverse_direction_A":direction_b,"transverse_direction_B":chart_vector(direction_b),
                            "diagonal_A":signed([moved_points["LL"],moved_points["UR"]]),
                            "diagonal_A_return":signed([moved_points["UR"],moved_points["LL"]]),
                            "diagonal_B":signed([moved_points["UL"],moved_points["LR"]]),
                            "diagonal_center":signed([mean(moved_points.values())]),
                            "marked_corners":{key:signed([v]) for key,v in moved_points.items()},
                            "lower_left_source_return":signed([original_again[0]]),
                            "mounted_outlet":None,"receiving_occurrence":None})
    assert math.dist(cross(xt_dir,yt_dir),[0,0,0]) < EPS
    separation = math.dist(sub(difference, scale(xt_dir,dot(difference,xt_dir))),[0,0,0])
    assert math.isclose(separation,1.5,abs_tol=EPS)
    return {"stock_centerline":signed([[center[0],axle["stock"]["bounds"][0][1],center[2]],
                                      [center[0],axle["stock"]["bounds"][1][1],center[2]]]),
            "coupon_pivot":signed([center]),"axis_A":k,"axis_B":chart_vector(k),
            "evidenced_stock_mark_radius":math.dist(center,mark),
            "installed_radius":None,"mounted_axis":native["horse"]["mounted_axis"],
            "detents":turned_rows,"source_detent_limit":"Detached footing-turn trial. Mounted XT order is NIL.",
            "filed_gimbal_axis_and_step":native["body"]["medium"]["gimbalizing"],
            "filed_wobble_local_degrees":native["fold"]["A"]["trial_degrees"],
            "filed_wobble_bend_degrees":native["fold"]["A"]["fold_degrees"],
            "prepared_xt":{"source":xt["source"],"points":signed(xt["points"])},
            "prepared_yt":{"source":yt["source"],"points":signed(yt["points"])},
            "prepared_terminal_difference":signed([end,start]),
            "terminal_delta_A":difference, "terminal_delta_B":chart_vector(difference),
            "terminal_gap":math.dist(start,end),"terminal_axis_component":dot(difference,xt_dir),
            "parallel_axis_separation":separation,"offset_receiver":None,"loaded_support":None,
            "direction_after_turn":"Axial bearing remains +Y. The marked stock point and transverse reference rotate.",
            "diagonal_face":constitutional_face,"diagonal_face_id":"constitutional:HERE",
            "canonical_example_A":signed([[0,0,0],[6,6,0]]),"canonical_example_B":signed([[0,6,0],[6,0,0]]),
            "u13_distinct_native_center":signed([native["u13"]["charts"]["A"]["center"]])}


def apparatus(native):
    shoulder = native["body"]["medium"]
    points=[shoulder["hips"]["left"],shoulder["sacral"],shoulder["hips"]["right"]]
    norm_axis=unit(cross(sub(points[1],points[0]),sub(points[2],points[0])))
    trial=shoulder["seat"]
    heights={side:mean(corners)[1] for side,corners in native["body"]["archive"]["contactPatches"].items()}
    limits=native["stock"]["six"]
    centered=native["horse"]["reference"][0]
    fixed=mean(limits)
    comparisons={}
    for dim,name in ((0,"X"),(2,"Z")):
        span=[limits[lo][dim]-centered[dim] for lo in (0,1)]
        comparisons[name]=[{"centered_band":band,"inside_fixed_interval":
                             [max(span[0],band[0]),min(span[1],band[1])]
                             if max(span[0],band[0]) <= min(span[1],band[1]) else None,
                             "fixed_bounds_relative_to_horse":span}
                            for band in ([-3,-2],[2,3])]
    squares={}
    for row in native["native_squares"]:
        square=face(row["boundary"][:4])
        square["office"]=row["office"]
        square["separately_filed_source_boundary"]=row.get("sourceBoundary")
        squares[row["id"]]=square
    separation={}
    for left,right in combinations(squares,2):
        a,b=squares[left],squares[right]
        relation=dot(a["basis_A"][2],b["basis_A"][2])
        offset=sub(b["center"]["A"][0],a["center"]["A"][0])
        separation[f"{left} → {right}"]={"normal_dot":relation,"center_delta_A":offset,
                                           "signed_center_to_first_plane":dot(offset,a["basis_A"][2]),
                                           "same_authorized_plane":None}
    glass={}
    for name,path in (("face_origin",[-1.010,-.990,-.970]),("centered",[-1.020,-1.000,-.980])):
        order=path+path[-2::-1]
        glass[name]=[{"office":face_id,"from_A_Z":s,"toward_A_Z":t,
                      "from_B_Y_prime":s+5.02,"toward_B_Y_prime":t+5.02,
                      "normal_A":REAR if label=="return" else [0,0,1],
                      "direction_A":[0,0,1] if t>s else [0,0,-1],
                      "signed_delta":t-s,"inverse":[t,s],"actual_owner":None,
                      "mounted_receiver":None,"physical_incidence":None}
                     for face_id,label,s,t in zip(("NEAR","REAR","REAR","NEAR"),
                                                  ("out","out","return","return"),order,order[1:])]
        assert math.isclose(sum(abs(row["signed_delta"]) for row in glass[name]),.08,abs_tol=EPS)
        assert abs(sum(row["signed_delta"] for row in glass[name]))<EPS
    return {"hip_triangle":{"points":signed(points),"normal_A":norm_axis,"normal_B":chart_vector(norm_axis),
                            "area":math.dist(cross(sub(points[1],points[0]),sub(points[2],points[0])),[0,0,0])/2,
                            "seat_trial_apex":signed([trial]),"seat_signed_plane_offset":dot(sub(trial,points[0]),norm_axis),
                            "supported_apex":None,"loaded_pan":None,
                            "patch_center_height":heights,"vertical_half_pair":[.040,.040]},
            "horse":native["horse"],"post":signed(native["stock"]["fixed"]["post"]),
            "cob_source":native.get("cob_reference"),
            "seat_to_groundward":signed([shoulder["seat"],shoulder["groundward"]]),
            "seat_to_monitor":signed([shoulder["seat"],[3,1,-1.01]]),
            "eye_to_monitor":signed([shoulder["eye"],[3,1.63,-1.01]]),
            "four_squares":squares,"pairwise_four_comparisons":separation,"mounted_three_four_assignment":None,
            "three_readable_duties":{"supporting":"grounded-HERE","signed_RE_PINNING":"constitutional:HERE",
                                      "transverse":"monitor-FOUR-projected-HERE",
                                      "fourth_reference":"field-side"},
            "band":{"whole":[4,5,6],"half":[2,2.5,3],"native_six_center":signed([fixed]),
                    "horse_to_fixed_center_A":[fixed[0]-centered[0],0,fixed[2]-centered[2]],
                    "centered_band_in_fixed_six":comparisons,"mounted_incidence":None},
            "glass":{"ordered_prepared":glass,"actual_glass_bounds":native["apparatus"]["cb:glass"]["bounds"],
                     "magnitude_total":.080,"signed_roundtrip_net":0,"returning_light":None,
                     "supported_material_paths":[], "direct_trial_misses":[.041360,.041000]}}


def file_map(record, axle):
    fixture=record.get("connected_file_fixture",{}).get("published_fixture")
    if not fixture:
        return {"report":"File-to-angle comparison waiting for exact fixture descriptor"}
    source_key={key:fixture[key] for key in ("id","revision","scope","source","path")}
    source_key.update({"action":"file","handler":"at-rest-groundward","operation":"Grounding.ordinary_resources/6"})
    rows=[{"file":source_key,"comparison_address":detent["address"],"angle":detent["degrees"],
           "selected_local_mark":detent["stock_mark"],"plane_normal_A":axle["axis_A"],
           "return_file":source_key,"return_address":0} for detent in axle["detents"]]
    def lookup(candidate, address):
        if candidate != source_key:
            return None
        return next((row for row in rows if row["comparison_address"] == address),None)

    assert lookup(source_key,1)["return_file"]==source_key
    assert lookup(dict(source_key,revision="stale"),1) is None
    assert lookup(dict(source_key,id="foreign"),1) is None
    assert lookup(dict(source_key,path=["foreign"]),1) is None
    assert lookup(source_key,2) is None
    return {"source":source_key,"register":rows,"native_file_to_angle":None,"material_term":None,
            "refuses":["stale revision","foreign File","foreign path","unappointed comparison address"],
            "scope":"Opt-in detached comparison. The angle comes from the selected footing address."}

def draw(native, data):
    ink, teal, ochre, red, grey = "#173339", "#1b6964", "#946b22", "#ad4e32", "#80918f"
    svg = []
    def label(x, y, words, size=13, color=ink, weight=400):
        svg.append(f'<text x="{x}" y="{y}" font-size="{size}" fill="{color}" font-weight="{weight}">{escape(words)}</text>')

    def stroke(points, project, color, dash=False, fill="none", width=2):
        values = " ".join(f"{x:.2f},{y:.2f}" for x,y in map(project,points))
        pattern = ' stroke-dasharray="5 4"' if dash else ""
        svg.append(f'<polyline points="{values}" fill="{fill}" stroke="{color}" stroke-width="{width}"{pattern}/>')

    def pin(point, project, color, text, dx=6, dy=-7):
        x,y=project(point)
        svg.append(f'<circle cx="{x:.2f}" cy="{y:.2f}" r="4" fill="{color}" stroke="#fffdf8"/>')
        if text:
            label(x+dx,y+dy,text,12,color,650)

    def tile(x,y,heading,caption):
        svg.append(f'<rect x="{x}" y="{y}" width="570" height="386" rx="9" fill="#fffdf8" stroke="#cedbd6"/>')
        label(x+20,y+30,heading,21,weight=700)
        label(x+20,y+54,caption,12)

    def loop(points):
        return points + [points[0]]

    apparatus, axle, pairs = (data[key] for key in ("apparatus","axle","perpendiculars"))
    stock=native["stock"]
    x0,_,z0=stock["eight"][0]
    x1,_,z1=stock["eight"][1]
    medium=native["body"]["medium"]
    floor=pairs["groundward_restep"]["from"]["corners"]["A"]
    monitor=pairs["seat_monitor"]["to"]["corners"]["A"]
    pan=pairs["seat_monitor"]["from"]["corners"]["A"]
    body=apparatus["hip_triangle"]["points"]["A"]
    points={**dict(zip(("XT Hip","P","YT Hip"),body)),"Seat":medium["seat"],"Eye":medium["eye"],
            "XT":axle["prepared_xt"]["points"]["A"][0],"YT":axle["prepared_yt"]["points"]["A"][0]}
    label(30,34,"CR-293  /  STATION 25  /  NATIVE A EX-TENTS",13,teal,700)
    label(30,70,"Agar, the Horse and the next File",32,weight=700)
    label(31,96,"Signed cutaway from one retained Seat. Prepared courses are dashed. Physical mounts remain unplaced.",13)
    tile(30,119,"Plan","A +X right · +Z up · footprint, retained source and signed depth")
    plan=lambda p:(103+43*p[0],288-24*p[2])
    stroke(loop([[x0,0,z0],[x1,0,z0],[x1,0,z1],[x0,0,z1]]),plan,grey)
    stroke([[x0,0,-2.5],[x1,0,-2.5]],plan,grey,True)
    (sx,_,sz),(tx,_,tz)=stock["six"]
    stroke(loop([[sx,0,sz],[tx,0,sz],[tx,0,tz],[sx,0,tz]]),plan,ink,True)
    stroke(loop(floor),plan,teal)
    stroke(loop(pan),plan,ink,False,"#e0efec",1)
    stroke(loop(monitor),plan,red)
    stroke([points["XT"],points["YT"]],plan,ochre,True)
    pin(points["XT"],plan,ink,"XT / Horse",8,21)
    pin(points["YT"],plan,ochre,"YT prepared",8,-8)
    far_glass=native["apparatus"]["cb:glass"]["bounds"]
    line=[far_glass[0], [far_glass[1][0],far_glass[1][1],far_glass[0][2]]]
    stroke(line,plan,grey,True, width=4)
    label(51,460,"EIGHT split Z=−2.5. The darker dashed outline is fixed SIX.",12)
    label(51,481,"Parallel XT and YT comparison axes have 1.50 plan separation.",12,ochre,650)
    if "source" in data["file_to_angle"]:
        label(485,255,"File Pointer",12,teal,650)
        label(485,273,"Garden Notes",12)
        label(485,291,"Native angle NIL",11,red)

    tile(615,119,"Elevation","A +X right · +Y up · source and proposed sections")
    elev=lambda p:(715+47*p[0],443-28*p[1])
    stroke(loop([[x0,0,0],[x1,0,0],[x1,8,0],[x0,8,0]]),elev,grey,width=1)
    stroke([[0,6,0],[6,6,0]],elev,teal,True)
    stroke(apparatus["post"]["A"],elev,ink)
    stroke(axle["stock_centerline"]["A"],elev,red,width=4)
    stroke(axle["prepared_xt"]["points"]["A"],elev,teal,True)
    stroke(axle["prepared_yt"]["points"]["A"],elev,ochre,True)
    stroke([body[0],body[1],body[2],body[0]],elev,teal)
    pin(axle["prepared_xt"]["points"]["A"][-1],elev,teal,"P(n) trial")
    pin(points["YT"],elev,ochre,"YT origin",10,-14)
    pin(points["Eye"],elev,ink,"Eye",8,-14)
    label(635,468,"Fixed Post and native Axle remain separate courses.",12)
    label(635,485,"Axial issue can keep a center. A stock mark sweeps its own arc.",12,ochre,650)

    tile(30,521,"Longitudinal","A +Z right · +Y up · finite Pan / Monitor and Frame comparison")
    long=lambda p:(382+44*p[2],827-27*p[1])
    stroke([[3,0,-6],[3,0,1.5]],long,teal)
    stroke([[3,0,-5],[3,6,-5],[3,6,1]],long,teal,True)
    stroke(pairs["seat_monitor"]["finite_closest_pair"]["A"],long,red,True)
    stroke([[3,1.1,-3.35],[3,1.1,-2.65]],long,ink,width=4)
    stroke([[3,1.5,-1.01],[3,3.3,-1.01]],long,red,width=4)
    stroke([[3,1.75,-1.034],[3,3.05,-1.034]],long,grey,True)
    stroke(apparatus["horse"]["reference"],long,ink)
    ribbon=next(row["points"] for row in native["ribbon_sources"] if row["id"]=="xt-to-xt")
    stroke(ribbon,long,ochre,width=3)
    label(290,849,"XT ground reference",11,ochre)
    pin(points["Eye"],long,ink,"Eye",-32,-10)
    pin([3,3.3,-1.01],long,red,"Monitor")
    if apparatus["cob_source"]:
        pin(apparatus["cob_source"]["reference"],long,grey,"Filed COB",7,-5)
    pin([3,0,-5],long,teal,"Frame ruled section",-58,-95)
    label(52,873,"Pan and Monitor planes are perpendicular. Their finite surfaces miss.",12)
    label(52,892,"The Groundward square meets the prepared near ruled face at Z=−5.",12,teal,650)

    tile(615,521,"Oblique","Native point IDs · body support, initial/turned mark and Diagonal A")
    projection=lambda p:(880+44*(p[0]-3)+20*(p[2]+3),802-35*p[1]-9*(p[2]+3)+9*(p[0]-3))
    stroke(loop(floor),projection,teal,width=1)
    stroke(loop(monitor),projection,grey,width=1)
    stroke(loop(axle["diagonal_face"]["corners"]["A"]),projection,teal,False,"#e0efec",1)
    stroke(axle["detents"][0]["diagonal_A"]["A"],projection,teal,width=2.5)
    stroke(axle["detents"][1]["diagonal_A"]["A"],projection,ochre,True,width=2.5)
    stroke(axle["detents"][0]["diagonal_B"]["A"],projection,grey,True,width=1)
    for key,name in (("LL","LL"),("UR","UR")):
        pin(axle["detents"][0]["marked_corners"][key]["A"][0],projection,teal,name)
        pin(axle["detents"][1]["marked_corners"][key]["A"][0],projection,ochre,name+"′",8,10)
    stroke(loop(body),projection,red,width=2)
    pin(points["P"],projection,red,"P",2,20)
    trace=axle["detents"][1]["stock_mark"]["A"]
    inset=lambda p:(1100+400*(p[0]-3),674-400*(p[2]+3))
    label(1026,619,"Stock mark · enlarged",12,weight=650)
    stroke([axle["coupon_pivot"]["A"][0],trace[0],trace[1]],inset,ochre,True)
    pin(axle["coupon_pivot"]["A"][0],inset,ink,"axis",-31,17)
    pin(trace[0],inset,teal,"0°",3,-7)
    pin(trace[1],inset,ochre,"45°",6,13)
    label(637,861,"LL → UR is Diagonal A. BACK returns to the same LL.",12,teal,650)
    label(637,882,"The Hip triangle is shown. Its supported apex remains NIL.",12)
    svg.insert(0,'<svg xmlns="http://www.w3.org/2000/svg" width="1215" height="930" viewBox="0 0 1215 930" role="img" aria-labelledby="title desc"><title id="title">CR-293 Agar and Horse signed cutaway</title><desc id="desc">Plan, elevation, longitudinal and oblique views of the retained Seat, Horse, Axle, separate axes and Diagonal A.</desc><style>text{font-family:system-ui,sans-serif}</style><rect width="1215" height="930" fill="#eff5ef"/>')
    svg.insert(1,'<view id="plan" viewBox="25 114 580 396"/><view id="elevation" viewBox="610 114 580 396"/><view id="longitudinal" viewBox="25 516 580 396"/><view id="oblique" viewBox="610 516 580 396"/>')
    return "\n".join(svg)+"\n</svg>\n"


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check",action="store_true")
    args=parser.parse_args()
    record=json.loads(DATA.read_text())
    native=record["native_source_capture"]
    axle=axle_and_diagonal(native)
    record["computed"]={"perpendiculars":perpendiculars(native),"apparatus":apparatus(native),
                        "axle":axle,"file_to_angle":file_map(record,axle)}
    svg=draw(native,record["computed"])
    contents=json.dumps(record,indent=2,sort_keys=True,ensure_ascii=False)+"\n"
    if args.check:
        assert contents==DATA.read_text(),"Agar/Horse source and mapping changed"
        assert svg==PLATE.read_text(),"Agar/Horse cutaway changed"
    else:
        DATA.write_text(contents)
        PLATE.write_text(svg)
    print("Two signed perpendiculars · two detached Axle addresses · four coordinated views")


if __name__=="__main__":
    main()
