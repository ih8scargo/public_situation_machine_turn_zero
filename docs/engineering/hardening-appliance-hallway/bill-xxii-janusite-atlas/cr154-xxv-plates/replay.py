"""Rebuild CR-154 XXV finite source checks and six SVG plates from public Git objects."""
from itertools import product
import json
from math import atan2, degrees, hypot, pi
from pathlib import Path
import re
import subprocess

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle
import numpy as np

BUILD="09eae29bd99b3e261cbacc5e82bdd23ef48ef1dd"
SEAL="3eec4e1f85d902caabc6a39ebc10be44b2111d19"
ARCH="lib/public_situation_machine_turn_zero/architecture"
WORK="lib/public_situation_machine_turn_zero/workshop"
WORLD="docs/architecture/inspectioning/machine-atlas/source-world.json"
FILED="priv/grounding/twentieth/lawful-relationings.json"
CARD="priv/grounding/twentieth/twentieth-c-relationings.json"
CONTINUING="priv/grounding/twentieth/continuing-relationings.json"
BAR_RECEIPT="docs/engineering/hardening-appliance-hallway/bill-xxii-receiving-bar/verification.json"
CR153="docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/finite-seam-cr153-a-b.json"
OUT=Path(__file__).resolve().parent
TOL=1e-12

def read(path, ref=BUILD):
    return subprocess.check_output(["git","show",f"{ref}:{path}"],text=True)

def filed(path,ref=BUILD):
    return json.loads(read(path,ref))

def check(a,b):
    np.testing.assert_allclose(a,b,atol=TOL,rtol=0)

def unit(v):
    return v/np.linalg.norm(v)

def fmt(v, digits=6):
    return "(" + ", ".join(f"{x:.{digits}f}".rstrip("0").rstrip(".") if abs(x) >= .5*10**-digits else "0" for x in v) + ")"

filing=filed(FILED)
world=filed(WORLD)
sections=filed(CARD)
native_153=filed(CR153,"d2648068f3155675586c791e994a4cff24d8177a")
record=filed(BAR_RECEIPT)["ordinary"]["course"]
probes_path=OUT/"native-probe.json"
probe=json.loads(probes_path.read_text()) if probes_path.exists() else None
qa=filing["chart"]
q=np.array(qa["basis"]).T
a0,b0=np.array(qa["native"]),np.array(qa["table"])
east,up,south=np.eye(3)
north=-south
eye=np.array(world["eye"])
check(q.T@q,np.eye(3))
check(np.linalg.det(q),1)

def point_b(p):
    return b0+(np.asarray(p)-a0)@q.T

def point_a(p):
    return a0+(np.asarray(p)-b0)@q

def check_path(path):
    a=np.asarray(path)
    b=point_b(a)
    check(point_a(b),a)
    check(point_b(point_a(b)),b)
    check(np.diff(b,axis=0),np.diff(a,axis=0)@q.T)
    check(np.diff(b[::-1],axis=0),-np.diff(b,axis=0)[::-1])
    return float(np.max(np.linalg.norm(point_a(b)-a,axis=-1)))

def angle(direction,basis):
    x,y,z=basis.T@direction
    run=hypot(x,z)
    return {"native_plan":degrees(atan2(z,x))%360 if run>TOL else None,
            "compass_preview":degrees(atan2(x,-z))%360 if run>TOL else None,
            "elevation":degrees(atan2(y,run)),"run":run}

def angular_error(a,b):
    return abs((a-b+180)%360-180)

def sign_about(a,b,axis):
    return degrees(atan2(np.cross(a,b)@axis,a@b))

def projection(v):
    return v-(v@up)*up

def vector_packet(a):
    a=np.array(a)
    b=q@a
    f,g=angle(a,np.eye(3)),angle(b,q)
    assert all((x is None)==(g[k] is None) for k,x in f.items())
    check([v for v in f.values() if v is not None],[v for v in g.values() if v is not None])
    r=angle(-b,q)
    check(r["elevation"],-f["elevation"])
    if f["native_plan"] is not None:
        check(angular_error(f["native_plan"]+90,f["compass_preview"]),0)
        check(angular_error(r["native_plan"],f["native_plan"]+180),0)
    return {"A":a,"B":b,"forward":f,"reverse":r,
            "plan_delta_about_positive_up_from_bar":sign_about(east,projection(a),up) if f["native_plan"] is not None else None,
            "directed_3D_angle_from_bar":degrees(np.arccos(np.clip(unit(a)@east,-1,1)))}

def rotate(p,axis,deg):
    t=np.radians(deg)
    return p*np.cos(t)+np.cross(axis,p)*np.sin(t)+axis*(axis@p)*(1-np.cos(t))

basis_examples={name:vector_packet(v) for name,v in [("Guide E",east),("HERE / preview N",north),("historical U13",south),("West",-east),("UP",up)]}
check(rotate(east,up,90),north)
check(rotate(q@east,q@up,90),q@north)
assert basis_examples["UP"]["forward"]["native_plan"] is None
assert angle(q@north,np.eye(3))["native_plan"] is None
assert angular_error(angle(np.array([10**-6,0,-1]),np.eye(3))["compass_preview"],
                     angle(np.array([-10**-6,0,-1]),np.eye(3))["compass_preview"])<.00012
assert not np.allclose(point_b(north),q@north)

bar_record=record["bar"]
sequence=record["sequence"]["ordered"]
saved_xt=record["sequence"]["offset_reference"]["xt_to_xt"]
historic_road=np.array(sequence[2]["directed_reference"])
bar_points=np.array(bar_record["points"])
check(bar_points,[ [1.8,1.1,-1],[3,1.1,-1],[4.2,1.1,-1] ])
check(np.linalg.norm(bar_points[-1]-bar_points[0]),2.4)
upper_pivot=filed(CONTINUING)["pivot"]["upper"]
axis=np.array(upper_pivot["axis"])
step=upper_pivot["step"]
check(axis,east)
check(step,45)
seam_center=bar_points[1]
for point in bar_points:
    check(seam_center+rotate(point-seam_center,axis,step),point)
pivot_vector=rotate(up,axis,step)
check(pivot_vector,[0,2**-.5,2**-.5])
check(rotate(pivot_vector,axis,-step),up)
check(sign_about(up,pivot_vector,axis),45)

dated_paths={
    "XT TO XT · World ZERO to foot":world["fixed"]["zero_one"][:2],
    "XT TO XT · archived saved TWO":saved_xt,
    "XT TOWARD YT · archived Medium":sequence[0]["directed_reference"],
    "YT TOWARD YT · archived Little":sequence[1]["directed_reference"],
    "Road terminal · archived /stations/4→5":historic_road,
    "Transverse Bar · commissioned neutral":bar_points[[0,2]],
    "N18→U13 · historical Steeling":[[0,0,0],[-3,3,0]],
}
if probe:
    for name,tag in [("XT TO XT","xtToXt"),("XT TOWARD YT","xtTowardYt"),("YT TOWARD YT","ytTowardYt")]:
        path=probe["charts"]["A"]["collar"][tag]
        check(point_b(path),probe["charts"]["B"]["collar"][tag])
        dated_paths[name+" · native initial proposal"]=path
    check(probe["charts"]["A"]["bar"],bar_points[[0,2]])
    check(point_b(bar_points[[0,2]]),probe["charts"]["B"]["bar"])
paths={}
for label,path in dated_paths.items():
    p=np.asarray(path)
    paths[label]={"endpoints_a":p,"endpoints_b":point_b(p),"reverse_a":p[::-1],"reverse_b":point_b(p)[::-1],
                 "inverse":check_path(p),"length":np.linalg.norm(p[1]-p[0]),"direction":vector_packet(p[1]-p[0])}

def nearest(p,a,b):
    v=b-a
    return a+np.clip((p-a)@v/(v@v),0,1)*v

def closest(a,b,c,d):
    u,v=b-a,d-c
    pairs=[(a,nearest(a,c,d)),(b,nearest(b,c,d)),(nearest(c,a,b),c),(nearest(d,a,b),d)]
    x,y=np.linalg.lstsq(np.column_stack((u,-v)),c-a,rcond=None)[0]
    if 0<x<1 and 0<y<1:
        pairs.append((a+x*u,c+y*v))
    return min(pairs,key=lambda row:np.linalg.norm(row[1]-row[0]))

pair=closest(*historic_road,bar_points[0],bar_points[-1])
gap=np.linalg.norm(pair[1]-pair[0])
check(gap,bar_record["road_comparison"]["nearest"]["residual"])
check(np.array(closest(*point_b(historic_road),*point_b(bar_points[[0,2]]))),point_b(pair))
check(abs(5.0-bar_record["station_limit"]),0)
assert not bar_record["road_comparison"]["contacts"]
pivot_provenance={"axis_a":axis,"axis_b":q@axis,"center_a":seam_center,"center_b":point_b(seam_center),
                  "native_body_step_degrees":step,"historical_station_step":.40,"historical_station_angle_degrees":9,
                  "native_UP_after_positive_Bar_pivot":vector_packet(pivot_vector),"physical_plus_UP_control":vector_packet(north),
                  "held_station_limit":bar_record["station_limit"],
                  "incidence_intervals":{"I11":[.40,.44],"I16":[.60,.64]},
                  "physical_NE_binding":None,"material_pivot":None}

authored=re.findall(r'"((?:THIS ONE MACHINE FOU?R EVERY ONE)|(?:THE PUBLIC SITUATION MACHINE))"',
                    read(ARCH+"/seventh_reference.ex"))
assert authored==["THIS ONE MACHINE FOR EVERY ONE","THIS ONE MACHINE FOUR EVERY ONE","THE PUBLIC SITUATION MACHINE"]
for_,four,civic=[line.replace(" ","") for line in authored]
assert [len(civic),len(for_),len(four)]==[25,25,26]
assert (civic[12],for_[12],four[12:14],four[16],authored[1][19])==("U","N","NE","U","U")
assert four[:16]+four[17:]==for_ and four[18:23]=="EVERY"
assert civic[17]=="N"
inscriptions={"civic":authored[2],"FOR":authored[0],"FOUR":authored[1],"lexical_NE":[13,14],
              "added_u":[17,20],"historical_situation_n":18,"physical_anchor":None}

monitor=np.array(world["stock"]["cb:monitor"]["bounds"])
glass=np.array(world["stock"]["cb:glass"]["bounds"])
monitor_center=monitor.mean(axis=0)
g=glass[:,2]-monitor_center[2]
m=monitor[:,2]-monitor_center[2]
depth_gap=m[0]-g[1]
check(depth_gap,.015)
def overlap(a,b):
    return max(0,min(a[1],b[1])-max(a[0],b[0]))
check(overlap([-.04,.04],g),.009)
check(overlap([-.02,.02],m),.020)
wrong_center=glass.mean(axis=0)[2]-monitor_center[2]
check(overlap([wrong_center-.02,wrong_center+.02],m),.0005)

def finite_plane(path,plane,coordinates,normal):
    a,b=path
    v=b-a
    incidence=unit(v)@normal
    if abs(v@normal)<TOL:
        return {"standing":"coplanar" if abs((plane-a)@normal)<TOL else "parallel","signed_incidence":incidence}
    t=(plane-a)@normal/(v@normal)
    hit=a+t*v
    return {"point":hit,"t":t,"signed_incidence":incidence,
            "inside":bool(np.all((hit[:2]>=coordinates[0,:2]-TOL)&(hit[:2]<=coordinates[1,:2]+TOL))),
            "within_segment":bool(0<=t<=1)}

road_glass=finite_plane(historic_road,glass[0],glass,south)
road_reverse=finite_plane(historic_road[::-1],glass[0],glass,south)
check(road_glass["point"],road_reverse["point"])
check(road_glass["t"]+road_reverse["t"],1)
check(road_glass["signed_incidence"],-road_reverse["signed_incidence"])
assert road_glass["within_segment"] and not road_glass["inside"]
aperture_source=read(WORK+"/alongside_staging.ex")
assert 'id: "un-vanishing-aperture"' in aperture_source
assert "center: [3, 3, 0]" in aperture_source and "normal: [0, 0, 1]" in aperture_source
assert "radius: 0.4" in aperture_source
native_road=np.asarray(probe["charts"]["A"]["road"])
check(point_b(native_road),probe["charts"]["B"]["road"])
def road_packet(path):
    pairs=[closest(a,b,bar_points[0],bar_points[-1]) for a,b in zip(path,path[1:])]
    distances=[np.linalg.norm(a-b) for a,b in pairs]
    index=int(np.argmin(distances))
    return {"A":path,"B":point_b(path),"reverse_A":path[::-1],"reverse_B":point_b(path)[::-1],
            "nearest_segment":[index,index+1],"minimum_bar_gap":distances[index],"minimum_pair_A":pairs[index],
            "developed":float(np.linalg.norm(np.diff(path,axis=0),axis=1).sum()),
            "glass_depth_shortfall":float(glass[0,2]-np.max(path[:,2])),"inverse":check_path(path)}
road_controls={"neutral":road_packet(native_road)}
for lock,index in [("from",0),("toward",-1)]:
    a=probe["charts"]["A"]["endpoint_controls"][lock]
    b=probe["charts"]["B"]["endpoint_controls"][lock]
    held=native_road[index]
    check(a["held"],held)
    resolved=np.array([held+rotate(p-held,axis,45) for p in native_road])
    check(a["approaching"],resolved)
    check(a["returning"],resolved[::-1])
    check(b["approaching"],point_b(resolved))
    check(b["returning"],point_b(resolved[::-1]))
    issued=resolved if lock=="from" else resolved[::-1]
    check(a["road"]["path"],issued)
    reversed_native=np.array([held+rotate(p-held,axis,-45) for p in resolved])
    check(reversed_native,native_road)
    road_controls[lock]=road_packet(issued)
    check(road_controls[lock]["developed"],road_controls["neutral"]["developed"])
np.testing.assert_allclose([x["minimum_bar_gap"] for x in road_controls.values()],
                           [1.176308200,1.729082386,1.164910363],atol=5e-10,rtol=0)
bar_plane=finite_plane(bar_points[[0,2]],monitor_center,monitor,south)
assert bar_plane["standing"]=="coplanar"

# Retained drawn root and the historical finite stock controls are separate.
rail=np.array([p["point"] for p in world["rail"]])
tangents=np.array([p["tangent"] for p in world["rail"]])
for a in (rail,rail[::-1]):
    check_path(a)
arch_file=read(WORK+"/one_cubical_doorway.ex")
assert "inner = arch(0.8)" in arch_file and "outer = arch(0.9)" in arch_file
def arch(radius):
    theta=np.linspace(pi,0,33)
    hoop=np.column_stack([5.6+radius*np.cos(theta),5.02+radius*np.sin(theta),np.full(len(theta),-2.65)])
    return np.vstack([[5.6-radius,3.02,-2.65],hoop,[5.6+radius,3.02,-2.65]])

def tested_stock(a,b):
    tangent=unit(b-a)
    lateral=unit(np.array([-tangent[2],0,tangent[0]]))
    normal=np.cross(tangent,lateral)
    offsets=np.array([i*.08*lateral+j*.02*normal for i,j in [(-1,-1),(1,-1),(1,1),(-1,1)]])
    return np.vstack([a+offsets,b+offsets]),np.stack([tangent,lateral,normal]),np.array([np.linalg.norm(b-a)/2,.08,.02])

def section_at(v,z):
    pairs=[(face*4+i,face*4+(i+1)%4) for face in (0,1) for i in range(4)]+[(i,4+i) for i in range(4)]
    hits=[]
    for i,j in pairs:
        a,b=v[i],v[j]
        da,db=a[2]-z,b[2]-z
        if abs(da)<TOL and abs(db)<TOL:
            hits.extend([a,b])
        elif da*db<=0:
            hits.append(a+(b-a)*da/(da-db))
    return np.array(hits)

def sat_overlap(a,b):
    va,axes_a,half_a=a
    vb,axes_b,half_b=b
    delta=va.mean(axis=0)-vb.mean(axis=0)
    normals=list(axes_a)+list(axes_b)+[np.cross(i,j) for i in axes_a for j in axes_b]
    for n in (unit(n) for n in normals if np.linalg.norm(n)>TOL):
        reach=np.abs(axes_a@n)@half_a + np.abs(axes_b@n)@half_b
        if abs(delta@n)>=reach-TOL:
            return False
    return True

local_hinge=np.array([3.,3.,3.])
yellow=tested_stock(local_hinge,np.array([0.,0.,6.]))
bearing_trials={}
for key,point in [("A face",[3,3,0]),("B transverse",[3/np.sqrt(2),3,3/np.sqrt(2)]),("historical",[3,3,3])]:
    green=tested_stock(np.zeros(3),np.array(point))
    hits=section_at(green[0],3)
    radial=np.max(np.linalg.norm(hits-local_hinge,axis=1)) if len(hits) else None
    bearing_trials[key]={"endpoint":point,"angles":angle(np.asarray(point),np.eye(3)),
       "endpoint_gap":np.linalg.norm(point-local_hinge),"reaches_seam_plane":bool(len(hits)),
       "trial_disk_margin":.4-radial if radial is not None else None,
       "overlap_with_yellow":sat_overlap(green,yellow),"lowest_occupied_y":min(green[0][:,1])}
assert not bearing_trials["A face"]["reaches_seam_plane"]
assert not bearing_trials["B transverse"]["reaches_seam_plane"]
assert bearing_trials["historical"]["overlap_with_yellow"]

ground=np.array(filing["squares"][0]["center"])
folder_u=np.array([1.,0,0])
folder_v=np.array([0.,0,-1])
loops=np.array([[-1,-1],[1,-1],[1,1],[-1,1]])
folders={}
for name,side,offset in [
    ("XXVI filing envelope",.8,[0,0,-.052]),
    ("Gobbs landinging preview",3/np.sqrt(2),[0,0,1]),
    ("Tail B HALF/HALF",.5,[.25,1,-.25]),
    ("XXV edge limit",3/np.sqrt(2),[0,0,2-1.5/np.sqrt(2)]),
]:
    center=ground+offset
    square=center+side/2*(loops@np.vstack([folder_u,folder_v]))
    view_margin=float(np.min(2-np.abs((square-ground)[:,[0,2]])))
    folders[name]={"side":side,"center_a":center,"center_b":point_b(center),"corners_a":square,
        "corners_b":point_b(square),"offset_a":offset,"offset_b":q@offset,"reverse_a":-np.array(offset),
        "reverse_b":-(q@offset),"parent_plan_margin":view_margin,"axial_plane_displacement":offset[1],
        "inverse":check_path(square),"owner_file_pin":None}
check(folders["XXVI filing envelope"]["parent_plan_margin"],1.548)
check(folders["Gobbs landinging preview"]["parent_plan_margin"],-.0606601717798214)
check(folders["XXV edge limit"]["parent_plan_margin"],0)
check(folders["Tail B HALF/HALF"]["offset_b"],[.25,-.25,-1])
native_folder=native_153["charts"]["B"]["plates"][11]["evidence"]["folder"]
check(native_folder["corners"],folders["Gobbs landinging preview"]["corners_b"])
assert native_folder["actual_descriptor_point"] is native_folder["actual_support"] is None
assert probe is not None
assert probe["build"]==BUILD
optics={}
for key in ("eye","aimed_light"):
    source_ray=probe["optics"][key]
    launch,aim=np.array([source_ray["from"],source_ray["toward"]])
    optics[key]={"A":[launch,aim],"B":point_b([launch,aim]),"angles":vector_packet(aim-launch),
                 "glass":finite_plane([launch,aim],glass[0],glass,south)}
assert not optics["eye"]["glass"]["inside"]
assert optics["aimed_light"]["glass"]["t"]<0

cr154_export="docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/ne-azimuth-cr154-a-b.json"
current_native=filed(cr154_export,SEAL)
assert current_native["build"]==BUILD
comparison={}
grips=[]
for n in range(-5,6):
    site=seam_center+n*.4*east
    excess=max(0.,abs(n*.4)-1.2)
    grips.append({"station":n,"fold":n*9,"site_a":site,"site_b":point_b(site),
                  "extent_overrun":excess,"within":excess<=TOL})
monitor_square=np.array(filing["squares"][2]["boundary"][:4])
square_bounds=np.stack([monitor_square.min(axis=0),monitor_square.max(axis=0)])
zero_foot=np.array(world["fixed"]["zero_one"][:2])
xt_forward=finite_plane(zero_foot,monitor_center,square_bounds,south)
xt_reverse=finite_plane(zero_foot[::-1],monitor_center,square_bounds,south)
check([xt_forward["t"],xt_reverse["t"]],[-1,2])
for chart,trans,basis in [("A",np.asarray,np.eye(3)),("B",point_b,q)]:
    r=current_native["charts"][chart]
    assert r["physical_alignment"] is None
    parts={row["id"]:row["evidence"] for row in r["studies"]}
    assert list(parts)==list("ABCDEFGH")
    assert [item["text"] for item in parts["A"]["inscriptions"]]==[authored[2],authored[0],authored[1]]
    check(parts["B"]["origin"],trans(eye))
    check(parts["B"]["basis"]["east"],basis@east)
    check(parts["B"]["basis"]["north"],basis@north)
    check(parts["B"]["basis"]["up"],basis@up)
    check(parts["B"]["right_hand_test"],90)
    for control in parts["B"]["controls"]:
        raw=control["bearing"]
        for local,key in [("native_plan","native_azimuth"),("compass_preview","preview_azimuth"),("elevation","elevation")]:
            computed=angle(raw["vector"],basis)[local]
            wanted=raw[key]
            if computed is None:
                assert wanted is None
            elif local=="elevation":
                check(computed,wanted)
            else:
                check(angular_error(computed,wanted),0)
    bar=parts["C"]["bar"]
    assert bar["physical_hinge"] is None
    check(bar["course"]["endpoints"],trans(bar_points[[0,2]]))
    for n,test in zip(bar["grip_stations"],grips):
        check([n["station"],n["fold"]],[test["station"],test["fold"]])
        check(n["grip"],trans(test["site_a"]))
        assert n["within_bar_extent"]==test["within"]
    courses={c["id"]:c for c in parts["C"]["courses"]}
    for k,p in [("xt-to-xt",zero_foot),
                ("xt-toward-yt",probe["charts"]["A"]["collar"]["xtTowardYt"]),
                ("yt-toward-yt",probe["charts"]["A"]["collar"]["ytTowardYt"])]:
        check(courses[k]["endpoints"],trans(p))
        check(courses[k]["inverse"],trans(np.asarray(p)[::-1]))
        assert courses[k]["actual_support"] is None
        if k!="xt-to-xt":
            assert courses[k]["forward_cut"] is None and courses[k]["reverse_cut"] is None
    for key,computed in [("forward_cut",xt_forward),("reverse_cut",xt_reverse)]:
        cut=courses["xt-to-xt"][key]
        check(cut["parameter"],computed["t"])
        check(cut["point"],trans(computed["point"]))
        assert not cut["inside"] and not cut["within_signed_segment"]
    native_r=parts["D"]["ordinary_road"]
    check(native_r["forward_path"],trans(native_road))
    check(native_r["reverse_path"],trans(native_road[::-1]))
    check(native_r["neutral_bar_nearest"]["residual"],road_controls["neutral"]["minimum_bar_gap"])
    assert native_r["e14_binding"] is None and parts["D"]["swept_section"] is None
    assert parts["E"]["mounted_clearance"] is None
    check(parts["E"]["stock"]["glass"]["dimensions"][2],.009)
    for emitted,local in zip(parts["F"]["independent_previews"],folders.values()):
        check(emitted["edge"],local["side"])
        check(emitted["forward"],basis@local["offset_a"])
        check(emitted["reverse"],-basis@local["offset_a"])
        assert emitted["support"] is None
    check(parts["G"]["source_square"]["boundary"],trans(filing["squares"][0]["boundary"]))
    assert parts["G"]["physical_pivot"] is None
    assert parts["H"]["entering_turn"]==0 and parts["H"]["read_only"] and not parts["H"]["motor_turned"]
    comparison[chart]={"matched_studies":"A–H","Bar_grip_comparison":"−3…+3 extent only",
                       "XT_forward_cut":xt_forward,"XT_reverse_cut":xt_reverse,"physical_alignment":None}

def serial(x):
    if isinstance(x,np.ndarray):
        return x.tolist()
    if isinstance(x,np.generic):
        return x.item()
    raise TypeError(type(x))

evidence={
    "executable":BUILD,"seal":SEAL,"units":"EX-TENTS and degrees",
    "native_detached_probe_build":probe["build"],"native_probe_source":"probe.exs",
    "reference_sources":{"chart":FILED,"world":WORLD,"card":CARD,"pivot":CONTINUING,
                         "bar_capture":BAR_RECEIPT,"bar_capture_build":filed(BAR_RECEIPT)["executable"],
                         "native_prior_16_plates":CR153},
    "axes":{"transport":q,"A_East":east,"A_Up":up,"A_preview_North":north,"B_East":q@east,
            "B_Up":q@up,"B_preview_North":q@north,"determinant":np.linalg.det(q),
            "source_eye_a":eye,"source_eye_b":point_b(eye),
            "conventions":"A-native atan2(z,x). Preview atan2(x,−z). Signed physical +UP is opposite increasing A plan from +X."},
    "basis_controls":basis_examples,"directions":paths,"optics":optics,"inscriptions":inscriptions,
    "bar":{**pivot_provenance,"tested_grip_stations":grips},"sealed_native_recheck":{"path":cr154_export,"charts":comparison},"Bar_Road":{"native_initial_road":probe["road_identity"],"native_endpoint_controls":road_controls,"archived_road":historic_road,"archive_nearest_pair":pair,
        "nearest_pair_b":point_b(pair),"distance":gap,"contacts":0,"road_glass_incidence":road_glass,
        "road_glass_reciprocal":road_reverse,"bar_monitor_plane":bar_plane,
        "retained_rail_end_tangents":[tangents[0],tangents[-1]],"upper_arch_plane_z":-2.65,"UN_VANISHING_trial_disk":{"A":[3,3,0],"B":point_b([3,3,0]),"orientation_A":south,"radius":.4},
        "E14_physical_station":None,"actual_tunnel_sweep":None},
    "seam":{"monitor_normal_bounds":m,"glass_normal_bounds":g,"open_depth":depth_gap,
        "full_edge_excess":.04-depth_gap,"half_extent_excess":.08-depth_gap,
        "wrong_center_overlap":overlap([wrong_center-.02,wrong_center+.02],m),
        "historic_ribbon_trials":bearing_trials,"actual_clearance":None},
    "folder_alternatives":folders,"receipt_comparison":"Source only; exact ordinary settled Return/reload at TURN 0 is an inherited witness. The intermediate B pivot change is retained.",
}
(OUT/"evidence.json").write_text(json.dumps(evidence,ensure_ascii=False,indent=2,default=serial)+"\n")

plt.rcParams.update({"font.family":"DejaVu Sans","svg.fonttype":"none","svg.hashsalt":"xxv-cr154","grid.alpha":.22,
                     "axes.spines.top":False,"axes.spines.right":False,"axes.edgecolor":"#a9b8c3","text.color":"#172737"})
blue,green,orange,purple,grey,ink="#23558b","#086f63","#aa4124","#68468d","#657b8b","#172737"

def canvas(code,title,subtitle,sources):
    f=plt.figure(figsize=(11.7,7),facecolor="white")
    f.text(.055,.94,f"CR-154   /   OAG REGARDING VIEW {code}",fontsize=10,color=blue,fontweight="bold")
    f.text(.055,.879,title,fontsize=24,fontweight="bold")
    f.text(.055,.82,subtitle,fontsize=10,color=grey)
    f.add_artist(plt.Line2D([.055,.945],[.095,.095],color="#d7e1ea",transform=f.transFigure,lw=1))
    f.text(.055,.065,sources,fontsize=8.2,color=grey)
    f.text(.055,.038,f"Executable {BUILD} · EX-TENTS and degrees · Bill Green XXV",fontsize=8.2,color=grey)
    return f

def save(f,code):
    path=OUT/f"view-{code.lower()}.svg"
    f.savefig(path,metadata={"Date":None})
    path.write_text("\n".join(line.rstrip() for line in path.read_text().splitlines())+"\n")
    plt.close(f)

def ax(f,where,title,labels=None,equal=True):
    a=f.add_axes(where)
    a.set_title(title,loc="left",fontsize=11,fontweight="bold",pad=8)
    if labels:
        a.set(xlabel=labels[0],ylabel=labels[1])
        a.grid()
        a.set_axisbelow(True)
        if equal: a.set_aspect("equal",adjustable="box")
    return a

def caption(f,x,y,label,content):
    f.text(x,y,label,fontsize=10,fontweight="bold",color=blue)
    f.text(x,y-.035,content,fontsize=10,va="top",linespacing=1.48)

def polygon(a,points,ij,color,label=None,style="-"):
    p=np.vstack([points,points[0]])
    a.plot(p[:,ij[0]],p[:,ij[1]],color=color,ls=style,lw=1.65,label=label)

def arrow(a,start,end,ij,color,label=None):
    i,j=ij
    a.annotate("",xy=(end[i],end[j]),xytext=(start[i],start[j]),arrowprops={"arrowstyle":"-|>","lw":1.8,"color":color})
    if label:
        a.annotate(label,(end[i],end[j]),xytext=(5,4),textcoords="offset points",fontsize=8,color=color)

def table_plot(a,columns,rows,widths,fontsize=10):
    a.axis("off")
    table=a.table(cellText=rows,colLabels=columns,loc="upper center",cellLoc="left",colLoc="left",
                  colWidths=widths,bbox=[0,.03,1,.90])
    table.auto_set_font_size(False)
    table.set_fontsize(fontsize)
    for (row,_),cell in table.get_celld().items():
        cell.set_edgecolor("white")
        cell.set_facecolor(blue if row==0 else ("#edf4f7" if row%2 else "#f6f9fb"))
        if row==0:
            cell.get_text().set_color("white")
            cell.get_text().set_fontweight("bold")

f=canvas("B","Azimuth from the seated Eye",
         "B coordinates are resolved in transported E / Up / N. Angles are local previews.",
         "Sources · source-world / eye · ProjectioningManifold · Bearingings · filed Card chart")
a=ax(f,[.08,.28,.45,.46],"Transported B plan · E right, N up",("Local E","Local N"))
theta=np.linspace(0,2*pi,180)
for rad in [.5,1]:
    a.plot(rad*np.cos(theta),rad*np.sin(theta),color="#b7c7d0",lw=.7)
for dx,dy,label,color in [(1,0,"Guide E · 0°/90°",blue),(0,1,"HERE N · 270°/0°",green),
                           (0,-1,"U13 S · 90°/180°",orange),(-1,0,"W · 180°/270°",grey)]:
    arrow(a,[0,0],[dx,dy],(0,1),color,label)
a.set(xlim=(-1.22,1.55),ylim=(-1.23,1.25))
b=ax(f,[.59,.33,.31,.39],"Signed convention")
table_plot(b,["Control","A native","Preview"],[
    ["Guide +X","0°","90°"],["HERE −Z","270°","0°"],["U13 +Z","90°","180°"],
    ["Reverse +X","180°","270°"],["UP only","NIL","NIL"]],[.45,.27,.28],10)
caption(f,.075,.174,"TURN SIGN","Physical +90° about transported UP takes E toward preview N. Native plan decreases by 90°.\nThe local PRETEND OAG plan has no geographic north election.")
save(f,"B")

f=canvas("C","XT and YT have source-local directions",
         "The native initial Collar proposal and archived receiving course keep different terminal addresses.",
         "Sources · CollarRegistration.prospective · source-world fixed/zero_one · FurnishingSurface.geometry · archived course")
a=ax(f,[.075,.25,.85,.50],"Signed forward read · B coordinates resolved in transported A basis")
keys=["XT TO XT · World ZERO to foot","XT TO XT · native initial proposal","XT TOWARD YT · native initial proposal",
      "YT TOWARD YT · native initial proposal","Road terminal · archived /stations/4→5",
      "Transverse Bar · commissioned neutral","N18→U13 · historical Steeling"]
display=["Groundward XT TO XT","Initial Collar XT TO XT","Initial Collar XT TOWARD YT","Initial Collar YT TOWARD YT",
         "Archived Road terminal","Neutral transverse Bar","Historical N18→U13"]
def deg(value):
    return "NIL" if value is None else f"{value:.3f}°"
table_plot(a,["Source office","B direction","Plan","Preview","Elevation"],
           [[name,fmt(paths[k]["direction"]["B"],4),*(deg(paths[k]["direction"]["forward"][f]) for f in ["native_plan","compass_preview","elevation"])]
            for k,name in zip(keys,display) if k in paths],[.34,.24,.14,.14,.14],10)
caption(f,.075,.176,"BAR HINGE VERSUS PLAN ROTATION",
        "The native two-square Regard pivots ±45° about +X through the Bar. The Bar’s own tangent stays +X.\nThe .40/9° scan fits only −3…+3 by position. ±4 and ±5 overrun .40 and .80. Actual hinge and LOCKING are NIL.")
save(f,"C")

f=canvas("D","Road, arch and the unresolved E14 station",
         "Archived terminal directions and the doorway arch are separately registered. Neither assigns E14 to the Road.",
         "Sources · archived receiving_bar /stations/4→5 · source-world rail · Cubical Doorway arch(.80/.90)")
a=ax(f,[.08,.36,.39,.33],"A plan · source trajectories",("A X","A Z"))
a.plot(rail[:,0],rail[:,2],lw=1.1,color=grey,label="Filed rail samples")
a.plot(native_road[:,0],native_road[:,2],lw=1.4,color=green,label="Native initial Road")
a.plot(bar_points[:,0],bar_points[:,2],color=blue,lw=2,label="Bar (Y=1.10)")
arrow(a,*historic_road,(0,2),orange,"Archived terminal")
a.plot(np.array(pair)[:,0],np.array(pair)[:,2],ls=":",lw=1.4,color=orange,label="Nearest pair in 3D")
a.set(xlim=(1.55,5.95),ylim=(-3.25,-.65));a.legend(loc="upper left",bbox_to_anchor=(0,-.20),ncol=2,frameon=False,fontsize=8)
b=ax(f,[.59,.305,.30,.40],"A doorway elevation · Z=−2.65",("A X","A Y"))
for r,color in [(.8,blue),(.9,green)]:
    ar=arch(r);b.plot(ar[:,0],ar[:,1],color=color,label=f"Radius {r:.2f}")
b.set(xlim=(4.55,6.65),ylim=(2.9,6.1));b.legend(loc="upper left",frameon=False,fontsize=8)
caption(f,.075,.160,"DIRECTED FINITE REFUSAL","Native initial / +5 FROM / +5 TOWARD gaps: 1.176308 / 1.729082 / 1.164910.\nArchived terminal gap 1.319541; its Glass plane hit is outside. E14 physical address remains NIL.")
save(f,"D")

f=canvas("E","Opposed SEAM directions on the same stock",
         "Signed offsets are relative to Monitor CENTER. Reverse changes the sign of the measured normal, preserving stock.",
         "Sources · fixed Monitor/Glass bounds · historical BearingRegistrationStudy · Ribbon normal thickness")
for i,(normal,title) in enumerate([(1,"Forward · +A Z / +B Y"),(-1,"Reverse · −A Z / −B Y")]):
    a=ax(f,[.19+i*.40,.31,.32,.40],title)
    for y,(label,ext,color) in enumerate([("Monitor .020",m,blue),("Glass .009",g,green),
                                          ("Cube .04",[-.02,.02],orange),("Cube .08",[-.04,.04],purple)]):
        lo,hi=sorted(normal*np.asarray(ext))
        a.barh(3-y,hi-lo,left=lo,height=.39,color=color,alpha=.82)
    a.set_yticks(range(4),["Cube .08","Cube .04","Glass .009","Monitor .020"])
    a.set(xlim=(-.050,.050),xlabel="Signed normal offset")
    a.axvline(0,color=grey,ls=":",lw=1)
    a.grid(axis="x")
caption(f,.075,.170,"DEPTH, COLLISION AND REVERSE","Open stock interval .015. Ribbon .04 exceeds it by .025; cube .08 by .065.\nHistorical diagonal stocks overlap at the separately filed trial SEAM. Actual Monitor-local sweep remains NIL.")
save(f,"E")

f=canvas("F","EIGHT retains distinct source Squares",
         "B-first plan shows comparable offsets. The Tail B HALF/HALF has an independent +1 bodily UP in A.",
         "Sources · filed Squares · Gobbs 16 native Plates · XXVI Filing preview · Tail B HALF/HALF · XXV edge control")
a=ax(f,[.075,.36,.45,.40],"B plan · preview and parent bounds",("B X","B Y"))
polygon(a,point_b(filing["squares"][0]["boundary"][:4]),(0,1),ink,"Grounded FOUR")
for (name,x),color,style in zip(folders.items(),[blue,orange,purple,green],["-","--","-",":"]):
    polygon(a,x["corners_b"],(0,1),color,name,style)
a.set(xlim=(3.7,8.35),ylim=(-.25,4.45))
a.legend(loc="upper left",bbox_to_anchor=(0,-.18),ncol=2,frameon=False,fontsize=8)
b=ax(f,[.56,.32,.39,.39],"A offices · plane and footprint kept distinct")
table_plot(b,["Reference","Elevation A","Status"],[
    ["Grounded FOUR","Y = 0","Filed"],
    ["Monitor FOUR","vertical","Filed"],
    ["Tail B HALF/HALF","Y = 1","Preview"],
    ["Other three previews","Y = 0","Preview"],
    ["Folder real descriptor","NIL world point","Authorized path"]],
    [.43,.24,.33],9.5)
caption(f,.075,.159,"EARLIEST GROUNDWARD CONTRARY","Gobbs +1 overhangs by .060660. XXV edge limit has zero margin. XXVI .80 leaves +1.548.\nAll preserve their own offset and reverse; actual Folder PIN and scale election remain held.")
save(f,"F")

f=canvas("G","B first, exact reverse to the originating Square",
         "Chart re-expression preserves directed geometry. A changed intermediate camera pivot is a separate ordinary witness.",
         "Sources · Card chart · archived Road · native Blade/Bar reference · actual CR-153 settled Return/reload")
a=ax(f,[.075,.33,.41,.40],"B first · X/Y transverse plan",("B X","B Y"))
b=ax(f,[.55,.33,.41,.40],"A reverse · X/Z transverse plan",("A X","A Z"))
for p,ij,trans,reverse in [(a,(0,1),point_b,False),(b,(0,2),np.asarray,True)]:
    polygon(p,trans(filing["squares"][0]["boundary"][:4]),ij,blue,"Originating FOUR")
    polygon(p,trans(folders["XXV edge limit"]["corners_a"]),ij,green,"Preview limit")
    s,t=trans(historic_road[::-1] if reverse else historic_road)
    arrow(p,s,t,ij,orange,"Road inverse" if reverse else "Road forward")
    origin=trans(eye)
    p.scatter(origin[ij[0]],origin[ij[1]],color=purple,marker="D",label="Seated Eye",s=26)
    light=trans(optics["aimed_light"]["A"][0])
    p.scatter(light[ij[0]],light[ij[1]],color=grey,marker="x",label="Independent Light",s=30)
    p.set_xlim((3.8,9.15) if not reverse else (.8,6.15))
    p.legend(loc="upper left",bbox_to_anchor=(0,-.18),ncol=2,frameon=False,fontsize=8)
caption(f,.075,.164,"EXACT SOURCE RETURN","Point transport carries translation; tangent transport does not. Reverse returns the same ordered endpoints and source addresses.\nOrdinary settled Return/reload at TURN 0 has its own connected witness; no free Navigationing or mounted TURN.")
save(f,"G")
