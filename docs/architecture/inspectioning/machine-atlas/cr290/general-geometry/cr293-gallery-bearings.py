"""Compose sourced Gallery poses and compare the fixed /05 Camera and PRETEND pivots."""
import argparse
import json
import math
import runpy
from pathlib import Path

ROOT = Path(__file__).resolve().parent
DATA = ROOT / "cr293-gallery-bearings.json"
EPS = 1e-9
UP = [0, 1, 0]
G = runpy.run_path(str(ROOT / "cr293-eye-glass.py"))
add, sub, scale, dot, unit, cross, signed, vec, depth_face, finite, first_stock = (
    G[key] for key in ("add", "sub", "scale", "dot", "unit", "cross", "signed", "vec",
                       "depth_face", "finite", "first_stock")
)
RECORD = json.loads((ROOT / "cr293-eye-glass.json").read_text())
DEFLECTION = json.loads((ROOT / "cr293-pretend-deflectioning.json").read_text())
FOLD = json.loads((ROOT / "cr293-folded-square.json").read_text())
ARCHIVE = json.loads((ROOT.parent / "ledge-gap-evidence.json").read_text())
STOCK = RECORD["native"]["stock"]


def wrap(degrees):
    return (degrees + 180) % 360 - 180


def heading(direction):
    x, y, z = direction
    return {
        "from_plus_Z_to_plus_X": math.degrees(math.atan2(x,z)),
        "from_plus_X_to_plus_Z": math.degrees(math.atan2(z,x)),
        "elevation": math.degrees(math.atan2(y,math.hypot(x,z))),
    }


def angle(a,b):
    return math.degrees(math.atan2(math.hypot(*cross(a,b)),dot(a,b)))


def spin(v, degrees):
    t = math.radians(degrees)
    c,s = math.cos(t),math.sin(t)
    x,y,z = v
    return [c*x+s*z,y,-s*x+c*z]


def orbit(p, origin, degrees):
    return add(origin,spin(sub(p,origin),degrees))


def basis(forward):
    right = unit(cross(forward,UP))
    up = unit(cross(right,forward))
    return [right,up,forward]


def projected(camera,p):
    origin = camera["origin"]
    right,up,rear = [camera["matrix"][i:i+3] for i in (0,4,8)]
    v = sub(p,origin)
    depth = -dot(v,rear)
    pmat = camera["projection"]
    w,h = camera["viewport"]
    if abs(depth)<EPS:
        return {"depth":depth,"clipped":True,"ndc":None,"css":None}
    triplet = [(pmat[0]*dot(v,right)-pmat[8]*depth)/depth,
               (pmat[5]*dot(v,up)-pmat[9]*depth)/depth,
               (-pmat[10]*depth+pmat[14])/depth]
    return {"depth":depth,"clipped":depth<=0 or any(abs(n)>1 for n in triplet),
            "ndc":triplet,"css":[(triplet[0]+1)*w/2,(1-triplet[1])*h/2]}


def point_row(stop, source, observations):
    eye = stop["regarding"]["eye"]
    p = [pocket["center"] for pocket in stop["pockets"]]
    direction = unit(sub(p[0],eye))
    outstand = unit(sub(p[1],eye))
    assert math.dist(direction,outstand) < EPS
    chart = signed(p)
    discrepancy = max(math.dist(a,b) for a,b in zip(p,source["points"]))
    discrepancy_B = max(math.dist(a,b) for a,b in zip(chart["B"],source["pointsB"]))
    assert discrepancy<EPS and discrepancy_B<EPS
    frame = basis(direction)
    distance = math.dist(*p)
    views = {}
    for run in observations:
        camera = next(row for row in run["legs"] if row["door"] == stop["id"])
        views[run["input"]] = {
            "Pocket_ONE_aim": heading(camera["one"]["forward"]),
            "Pocket_TWO_aim": heading(camera["two"]["forward"]),
            "Door_aim": heading(camera["initial"]["forward"]),
            "eye_from_points_direction_error": angle(camera["one"]["forward"],direction),
            "door_from_points_direction_error": angle(camera["initial"]["forward"],direction),
            "ONE_p1_p2": [projected(camera["one"],endpoint) for endpoint in p],
            "Table_from_fixed_door": ({
                "forward_A": camera["table"]["forward"], "forward_B": vec(camera["table"]["forward"]),
                "aim": heading(camera["table"]["forward"]),
                "difference_from_Eye_deg": angle(camera["table"]["forward"],direction),
                "pockets": [projected(camera["table"],endpoint) for endpoint in p],
                "Pocket_TWO_camera_aim": heading(camera["tableTwo"]["forward"]),
            } if "table" in camera else None),
        }
    return {
        "room": stop["id"], "signed_eye": signed([eye]), "signed_Pocket_pair": signed(p),
        "unit_direction_A": direction, "unit_direction_B": vec(direction),
        "eye_basis_A": frame, "eye_basis_B": [vec(x) for x in frame],
        "bearing": heading(direction), "source_error_A": discrepancy,"source_error_B": discrepancy_B,
        "depths": [math.dist(eye,x) for x in p],"gap":distance,
        "gap_minus_1_72": distance-1.72, "absolute_door_yaw": stop["entered_azimuth"],
        "browser_views":views,
    }


def course(native, rows):
    starts = native["stops"]
    fixed = starts[0]["route"]["charts"]["A"]["fixed"]
    seat = fixed["seat"]
    eye = fixed["eye"]
    carried = starts[0]["pockets"][0]["center"]
    carried_d = rows[0]["unit_direction_A"]
    source = carried
    running = 0
    legs = []
    for i,(before,after) in enumerate(zip(starts,starts[1:]),start=1):
        delta = wrap(rows[i]["bearing"]["from_plus_Z_to_plus_X"]-rows[i-1]["bearing"]["from_plus_Z_to_plus_X"])
        running += delta
        carried = orbit(carried,seat,delta)
        carried_d = spin(carried_d,delta)
        p1,p2 = (p["center"] for p in after["pockets"])
        local = sub(p2,p1)
        placed = add(carried,local)
        # Remove the destination Pocket leg before inverting its ROOMING transform.
        restored = orbit(sub(placed,local),seat,-delta)
        wrong = sub(orbit(placed,seat,-delta),local)
        old_p1 = before["pockets"][0]["center"]
        native_from = after["route"]["charts"]["A"]["from_prior_door"]["from_first"]
        legs.append({
            "from":before["id"],"to":after["id"],"relative_yaw":delta,"accumulated_yaw":running,
            "signed_Pocket_ONE":signed([carried]),"signed_Pocket_TWO":signed([placed]),
            "origin_Pocket_ONE":signed([old_p1]),"reversed_origin_Pocket_ONE":signed([restored]),
            "filled_camera_origin":signed([eye]),"signed_direction_A":carried_d,"signed_direction_B":vec(carried_d),
            "destination_local_offset":signed([p1,p2]),"inverse_translation_A":scale(local,-1),
            "inverse_translation_B":vec(scale(local,-1)),
            "position_residual":math.dist(carried,p1),"second_Pocket_residual":math.dist(placed,p2),
            "angle_residual":angle(carried_d,rows[i]["unit_direction_A"]),
            "original_inverse_error":math.dist(restored,old_p1),"wrong_order_inverse_error":math.dist(wrong,old_p1),
            "native_inferred_from_vs_actual_source":math.dist(native_from,old_p1),
        })
    assert starts[0]["id"] == starts[-1]["id"] == "ROOMING/02"
    assert abs(running+360)<EPS
    assert math.dist(carried,source)<EPS
    return {"legs":legs,"angular_sum":running,"position_wrap_residual":math.dist(carried,source),
            "direction_wrap_residual_degrees":angle(carried_d,rows[0]["unit_direction_A"]),
            "fixed":fixed,"wrong_absolute_sum":sum(r["absolute_door_yaw"] for r in rows[1:]),
            "actual_owner_Pocketing":None,"actual_ALONGSIDE_relation":None}


def pivot_trials(native, five, row):
    # Use the prepared /05 Pocket ONE as a nominated local anchor, not as an installed Purchase.
    point = five["pockets"][0]["center"]
    f = row["unit_direction_A"]
    r = row["eye_basis_A"][0]
    start_u = scale(f,-1)
    assert angle(spin(start_u,90),r)<EPS
    width = 4
    def four(anchor,u,limits):
        left,right = limits
        return [add(add(anchor,scale(u,x)),scale(UP,y))
                for x,y in ((left,-2),(right,-2),(right,2),(left,2))]
    edge_before = four(point,start_u,[0,width])
    edge_after = [orbit(q,point,90) for q in edge_before]
    leftward = scale(r,-2)
    edge_centered = [add(q,leftward) for q in edge_after]
    mid_before = four(point,start_u,[-2,2])
    mid_after = [orbit(q,point,90) for q in mid_before]
    widest = max(math.dist(a,b) for a,b in zip(edge_centered,mid_after))
    edge_return = [orbit(sub(q,leftward),point,-90) for q in edge_centered]
    mid_return = [orbit(q,point,-90) for q in mid_after]
    assert widest < EPS and max(math.dist(a,b) for a,b in zip(edge_return,edge_before)) < EPS
    spacings = {"left":1,"right":1,"bottom":1,"top":1}
    slot = [add(add(point,scale(r,u)),scale(UP,v)) for u,v in ((-3,-3),(3,-3),(3,3),(-3,3))]
    return {"trial_anchor":signed([point]),"actual_Purchase_origin":None,"structural_FIVE":native["purchasing_five"],
            "bearing_axis":signed([point,add(point,UP)]),"signed_pivot_degrees":90,
            "basis_before_A":[start_u,UP],"basis_after_A":[r,UP],
            "basis_before_B":[vec(start_u),vec(UP)],"basis_after_B":[vec(r),vec(UP)],
            "detached_four_by_four":{"endpoint_initial":signed(edge_before),"endpoint_after_yaw":signed(edge_after),
                                     "endpoint_centered":signed(edge_centered),"endpoint_inverse":signed(edge_return),
                                     "center_initial":signed(mid_before),"center_after_yaw":signed(mid_after),
                                     "center_inverse":signed(mid_return)},
            "detached_six":signed(slot),"edge_shift_A":leftward,"edge_shift_B":vec(leftward),
            "midpoint_shift_A":[0,0,0],"centered_difference":widest,"centered_clearance":spacings,
            "first_constraint":"The endpoint pivot would have to cease fixing its screen attachment for the translated view.",
            "physical_support":None}


def five_depth_candidates(stop, row):
    eye = stop["regarding"]["eye"]
    forward = row["unit_direction_A"]
    target = stop["pockets"][1]["center"]
    p1 = stop["pockets"][0]["center"]
    on_separation = add(p1,scale(forward,1.72))
    choices = {
        "OPTIONAL_Pocket_TWO_comparison":target,
        "surveyed_Door_center":stop["door_center"],
        "finite_shell_centerline_limit":add(eye,scale(forward,stop["finite_shell_limit"])),
        "rooming_threshold":stop["regarding"]["toward"],
        "1_72_step_from_prepared_Pocket_ONE":on_separation,
    }
    candidates = {}
    for name, point in choices.items():
        delta = sub(point,eye)
        candidates[name] = {"point":signed([point]),"horizontal_axial_depth":dot(delta,forward),
                            "distance_from_Eye":math.dist(point,eye),"residual_to_Pocket_TWO_A":sub(point,target)}
    table = stop["door_table_camera"]["A"]
    return {"comparisons":candidates,"separate_Pointing_purchase":None,
            "first_Eye_stock":stop["pockets"][0]["eye_cap"]["entry"],
            "first_Eye_stock_inverse":stop["pockets"][0]["eye_cap"]["charts"]["B"]["reverse"],
            "Table_first_finite_target":table["aimed"]["ray"],
            "local_opening":stop["survey"]["opening"],"actual_OUTSTANDING":None}


def screen_trial(views):
    monitor = STOCK["cb:monitor"]["bounds"]
    z = monitor[0][2]
    screen_corners = depth_face(monitor,z)
    y = (monitor[0][1]+monitor[1][1])/2
    screen_marks = {"L":[monitor[0][0],y,z],"R":[monitor[1][0],y,z]}
    gap_marks = {key:ARCHIVE["pointIds"][ident] for key,ident in (("L","Wall L inner"),("R","Wall R inner"))}
    throat = gap_marks["L"][1]
    x0,x1 = gap_marks["L"][0],gap_marks["R"][0]
    readings = {}
    for run in views:
        five = next(x for x in run["legs"] if x["door"] == "ROOMING/05")
        cuts = {}
        for name,key in (("Eye","one"),("Table","table")):
            cam = five[key]
            origin = cam["origin"]
            edge_results = {}
            for label in ("L","R"):
                physical = screen_marks[label]
                dy = physical[1]-origin[1]
                proportion = (throat-origin[1])/dy
                traced = add(origin,scale(sub(physical,origin),proportion))
                named = gap_marks[label]
                ray_direction = unit(sub(named,origin))
                span = math.dist(named,origin)
                opaque = [hit for hit in first_stock(origin,ray_direction,span,STOCK) if hit["stock"]!="cb:glass"]
                finite_screen = finite(origin,ray_direction,screen_corners)
                edge_results[label] = {
                    "physical_screen_edge":signed([physical]),"screen_in_camera":projected(cam,physical),
                    "required_gap_point":signed([traced]),"required_parameter":proportion,
                    "gap_expected_x_range":[x0,x1],"gap_edge_residual_A":sub(traced,named),
                    "physical_screen_to_gap_inverse":signed([physical,traced,origin]),
                    "named_gap_in_camera":projected(cam,named),
                    "named_gap_to_screen":finite_screen,
                    "first_opaque_before_named_edge":opaque[0] if opaque else None,
                }
            w = cam["viewport"][0]
            edge_projected = [edge_results[label]["named_gap_in_camera"] for label in ("L","R")]
            if any(x["css"] is None or x["depth"]<=0 for x in edge_projected):
                clip = None
                residuals = None
            else:
                lo,hi = sorted(x["css"][0] for x in edge_projected)
                clip = max(0,min(w,hi)-max(0,lo))/w
                residuals = [lo,hi-w]
            cuts[name] = {"edges":edge_results,"x_clipped_viewport_span":clip,"boundary_residual_CSS_px":residuals,
                          "whole_width":False,"qualified_receiver":None}
        readings[run["input"]] = cuts
    return {"named_gap":signed(list(gap_marks.values())),"physical_screen":signed(screen_corners),
            "views":readings,
            "retained_deflectioning_vertex_span":{key:read["native"]["clipped_span"]
                for key,read in DEFLECTION["integrated_candidate"]["matched"].items()},
            "retained_split_SVG_px":[-2,2],"retained_zero_gap_SVG_px":[0,0]}


def plate(data):
    rows=data["bearing_rows"][:-1]
    eye=rows[0]["signed_eye"]["A"][0]
    path=[row["signed_Pocket_pair"]["A"][1] for row in data["bearing_rows"]]
    render=['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1000 620" role="img" aria-labelledby="title">',
            '<title id="title">CR-293 Gallery bearings and Return to TWO</title>',
            '<rect width="1000" height="620" fill="#fcfaf4"/><g fill="#273839" font-family="sans-serif" font-size="15">']
    def txt(x,y,s):
        render.append(f'<text x="{x}" y="{y}">{s}</text>')
    def line(points,project,color,width=1.5):
        coordinates=' '.join(f'{x:.3f},{y:.3f}' for x,y in map(project,points))
        render.append(f'<polyline points="{coordinates}" fill="none" stroke="{color}" stroke-width="{width}"/>')
    txt(28,40,"CR-293 · Gallery bearings · /02 start and exact /02 return")
    a=lambda q:(290+(q[0]-3)*64,305-(q[2]+3)*64)
    b=lambda q:(738+(q[0]-6)*51,303-(q[1]-2.02)*51)
    txt(30,80,"A · signed X/Z plan · Eye and two Pocket depths")
    txt(532,80,"B · signed X′/Y′ plan · reciprocal chart")
    line(path,a,"#84908d")
    line(signed(path)["B"],b,"#84908d")
    for row in rows:
        pair=row["signed_Pocket_pair"]
        accent="#a1433e" if row["room"].endswith("05") else "#237583" if row["room"].endswith("02") else "#5f6f57"
        line([eye,*pair["A"]],a,accent,2)
        line([row["signed_eye"]["B"][0],*pair["B"]],b,accent,2)
        for chart,project in (("A",a),("B",b)):
            for i,q in enumerate(pair[chart]):
                x,y=project(q)
                render.append(f'<circle cx="{x:.3f}" cy="{y:.3f}" r="{3+i}" fill="{accent}"/>')
            x,y=project(pair[chart][-1])
            txt(x+6,y-8,row["room"].split("/")[1])
    txt(28,561,"/05 Eye depth 1.500 → 3.228035085 EX-TENT · both at one screen aim")
    txt(28,589,"/05 Table Camera has a separate origin and basis · installed Purchase and whole-Screen fit held")
    render.append('</g></svg>\n')
    return '\n'.join(render)


def main():
    cli=argparse.ArgumentParser()
    cli.add_argument("--runs",type=Path)
    cli.add_argument("--check",action="store_true")
    args=cli.parse_args()
    if args.runs:
        raw=json.loads((args.runs/"native.json").read_text().splitlines()[-1])
        # Retain the /05 detailed finite cuts and exact source geometry without other verbose cap faces.
        for stop in raw["stops"]:
            if stop["id"]!="ROOMING/05":
                for pocket in stop["pockets"]:
                    for name in ("eye_cap","camera_cap","light_cap","optics","table_camera"):
                        pocket.pop(name)
                stop.pop("door_table_camera")
                stop.pop("door_seated_aperture")
                for chart in stop["route"]["charts"].values():
                    chart.pop("ordered")
        source=json.loads((args.runs/"station26.json").read_text())
    else:
        old=json.loads(DATA.read_text())
        raw,source=old["native"],old["station26"]
    ordinary=json.loads((ROOT/"cr293-gallery-bearings-ordinary.json").read_text())["entering"]
    sources={row["id"]:row for row in source}
    rows=[point_row(stop,sources[stop["id"]],ordinary) for stop in raw["stops"]]
    five=next(stop for stop in raw["stops"] if stop["id"]=="ROOMING/05")
    five_row=next(row for row in rows if row["room"]==five["id"])
    assert raw["nil_rails"]==[None]*20
    output={"native":raw,"station26":source,"bearing_rows":rows,"course":course(raw,rows),
            "pivots":pivot_trials(raw,five,five_row),"five_extremity_candidates":five_depth_candidates(five,five_row),
            "screen_boundaries":screen_trial(ordinary),
            "continued":{"six_measure":None,"fold_depths":[-math.sqrt(8),math.sqrt(8)],
                         "prepared_XT_YT_sacral":[1.155,1.205,1.1],
                         "native_XT_YT_sacral":[1.18,1.18,1.1],
                         "directed_HEAD":None,"installed_Purchase":None,"registered_OUTSTANDING_extremity":None,
                         "prior_all_pairings":320,"prior_raw_COB_RAIL_NIL":20,
                         "all_five_raw_NILs":["ALCOVE","GLASS","POINTING-BAR","JOINED-I","COB-RAIL"],
                         "ordinary_first_qualified_consumer":"Read-only Gallery route and existing Perch Regarding"}}
    files={DATA:json.dumps(output,indent=1,sort_keys=True)+'\n',DATA.with_suffix(".svg"):plate(output)}
    for file,content in files.items():
        if args.check:
            assert file.read_text()==content,file
        else:
            file.write_text(content)

if __name__=="__main__":
    main()
