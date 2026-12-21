"""Reproduce the nine XXV source plates with Python, NumPy and Matplotlib.

Run from the repository root with the sealed executable object available.
The replay uses committed public geometry only.
"""
from itertools import product
import json
from pathlib import Path
import re
import subprocess

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
import numpy as np

BUILD = "d2e4bf4334f8ccfe37e24fb7ff2422c680fa65b4"
SEAL = "d2648068f3155675586c791e994a4cff24d8177a"
PREDECESSOR = "9b7170b6cc41c8ed5ad9fc806d3352399142d725"
FILING = "priv/grounding/twentieth/lawful-relationings.json"
WORLD = "docs/architecture/inspectioning/machine-atlas/source-world.json"
COMPUTERS = "priv/grounding/eighteenth/configurationings.json"
HIP = "priv/grounding/eighteenth/civic-registration.json"
CARD_C = "priv/grounding/twentieth/twentieth-c-relationings.json"
ARCH = "lib/public_situation_machine_turn_zero/architecture"
CAB = "docs/architecture/floatationing/round-one.md"
OUT = Path(__file__).resolve().parent
TOL = 1e-12

def source(path):
    return subprocess.check_output(["git", "show", f"{BUILD}:{path}"], text=True)

def filed(path):
    return json.loads(source(path))

def check(actual, wanted):
    np.testing.assert_allclose(actual, wanted, atol=TOL, rtol=0)

def fmt(point, digits=6):
    return "(" + ", ".join(f"{x:.{digits}f}".rstrip("0").rstrip(".") if abs(x) >= .5*10**-digits else "0" for x in point) + ")"

filing, world, computers = filed(FILING), filed(WORLD), filed(COMPUTERS)["things"]
stock = world["stock"]
frozen = filing["frozen"]["rest"]["paths"]
a0 = np.array(filing["chart"]["native"])
b0 = np.array(filing["chart"]["table"])
q = np.array(filing["chart"]["basis"]).T
check(q.T @ q, np.eye(3))
check(np.linalg.det(q), 1)

def to_b(a):
    return b0 + (np.asarray(a) - a0) @ q.T

def to_a(b):
    return a0 + (np.asarray(b) - b0) @ q

def residual(a):
    a = np.asarray(a)
    b = to_b(a)
    return float(max(np.max(np.linalg.norm(to_a(b)-a, axis=-1)), np.max(np.linalg.norm(to_b(to_a(b))-b, axis=-1))))

ground = filing["squares"][0]
o = np.array(ground["center"])
ground_corners = np.array(ground["boundary"][:4])
ground_frame = np.array([[1.,0,0],[0,0,1],[0,-1,0]])
check(np.linalg.det(ground_frame), 1)
local_order = np.array([[-1,-1,0],[1,-1,0],[1,1,0],[-1,1,0]])
check(o + 2 * local_order @ ground_frame.T, ground_corners)
world_zero = np.array(world["fixed"]["zero_one"][0])
foot = np.array(filing["groundward"])
eye = np.array(world["eye"])
mouth = np.array(filed(CARD_C)["paths"]["c-voice"][0][0])
sacral = np.array(filing["pivot"])

# The offset uses two independently filed lengths: the World ZERO chord and
# the Landinging radius. The second candidate is a finite-envelope limit.
landing = np.unique(np.concatenate(frozen["landinging"]), axis=0)
radius = np.max(np.linalg.norm(landing-o, axis=1))
check(radius, 1.5)
direction = (world_zero-o)/np.linalg.norm(world_zero-o)
check(direction, [0,0,1])
folder_half = radius/np.sqrt(2)
requested_offset = np.linalg.norm(world_zero-o)
max_offset = 2-folder_half
folder_center = o + direction*max_offset
folder_corners = folder_center + folder_half*local_order @ ground_frame.T
adverse_folder = o + direction*requested_offset + folder_half*local_order @ ground_frame.T
check(folder_corners[0]-ground_corners[0], [max_offset,0,0])
margin = lambda corners: float(np.min(2-np.abs(((corners-o) @ ground_frame)[:,:2])))
check(margin(folder_corners), 0)
assert margin(adverse_folder) < 0
check(to_b(folder_center)-to_b(o), q @ (folder_center-o))
folder_scale=folder_half/2
restored_b=to_b(o)+(to_b(folder_corners)-to_b(folder_center))/folder_scale
check(restored_b,to_b(ground_corners))
check(to_a(restored_b),ground_corners)
folder_round_trip=float(np.max(np.linalg.norm(to_a(restored_b)-ground_corners,axis=1)))

# A/B are chart expressions. Each row retains its own office and source point.
computer_geometry={}
for name in ["rp-computer","pp-computer"]:
    bounds = np.stack([np.min(np.concatenate(frozen[name]),axis=0),np.max(np.concatenate(frozen[name]),axis=0)])
    site = np.array(computers[name]["point"])
    top = np.array([bounds[:,0].mean(),bounds[1,1],bounds[:,2].mean()])
    half = min(np.ptp(bounds, axis=0)[[0,2]])/2
    square = top + half*local_order @ ground_frame.T
    computer_geometry[name]={"site_a":site,"site_b":to_b(site),"bounds_a":bounds,"square_center_a":top,
                             "square_a":square,"square_b":to_b(square),"side":2*half,"inverse":residual(square),
                             "square_to_site_b":to_b(site)-to_b(top)}
filed_rp=computer_geometry["rp-computer"]
rp_folder_center=filed_rp["site_a"].copy()
rp_folder_center[1]=o[1]
rp_folder_corners=(to_b(rp_folder_center)+filed_rp["side"]/2*local_order @ (q@ground_frame).T)
rp_folder_corners_a=to_a(rp_folder_corners)
rp_offset_b=to_b(rp_folder_center)-to_b(o)
check(rp_offset_b,[0,-.052,0])
check(margin(rp_folder_corners_a),1.548)
check(to_b(rp_folder_corners_a),rp_folder_corners)
top_rp_panels=[np.array(x) for x in frozen["rp-computer"] if all(abs(p[1]-.85)<TOL for p in x)]
assert top_rp_panels
assert all(not (panel[:,0].min()<=3<=panel[:,0].max() and panel[:,2].min()<=-3<=panel[:,2].max())
           for panel in top_rp_panels)

monitor = np.array(stock["cb:monitor"]["bounds"])
glass = np.array(stock["cb:glass"]["bounds"])
table = np.array(stock["cb:table"]["bounds"])
center = monitor.mean(axis=0)
cab_numbers = re.search(r"panel planes lie at Z = (−\d+\.\d+) and (−\d+\.\d+)",source(CAB))
cab = np.array([float(v.replace("−","-")) for v in cab_numbers.groups()])
check(center, a0)
check(np.ptp(monitor,axis=0)[2], .02)
check(np.ptp(glass,axis=0)[2], .009)
check(np.ptp(table,axis=0)[1], .04)
check(glass.mean(axis=0)-center, [0,0,-.0295])
check(np.ptp(cab), .04)
assert "normal extrusion ±0.02" in source("docs/material-ribbon-construction-2026-11-13.md")
assert "0.04-sided registration cubes" in source("docs/architecture/geometry/janusite-engineering-report-2026-11-14.md")
assert "planar_sweep(path, 0.04, 0.04" in source("lib/public_situation_machine_turn_zero/workshop/one_cubical_doorway.ex")

# Local axes use the filed monitor and card chart. Indices are fixed corner IDs.
signs=np.array(list(product([-1,1],repeat=3)))
edge_pairs=[(i,j) for i,a in enumerate(signs) for j,b in enumerate(signs) if i<j and np.count_nonzero(a!=b)==1]
assert len(edge_pairs)==12
names=["−X","+X","−Y","+Y","−Z","+Z"]
def finite_faces(half):
    points=center+half*signs
    faces={}
    for axis in range(3):
        for sign in [-1,1]:
            axial=np.eye(3)[axis]*sign
            u=np.eye(3)[(axis+1)%3]
            v=np.cross(axial,u)
            indices=[int(np.flatnonzero(np.all(signs==axial+i*u+j*v, axis=1))[0]) for i,j in local_order[:,:2]]
            part=points[indices]
            n=np.cross(part[1]-part[0],part[3]-part[0])
            check(n/np.linalg.norm(n),axial)
            check(np.cross(to_b(part)[1]-to_b(part)[0],to_b(part)[3]-to_b(part)[0])/(2*half)**2,q@axial)
            assert axial @ np.cross(part[3]-part[0],part[1]-part[0])<0
            name=names[axis*2+(sign+1)//2]
            faces[name]={"role":"end" if axis==2 else "lateral","corner_ids":[i+1 for i in indices],
                         "a":part,"b":to_b(part),"normal_a":axial,"normal_b":q@axial,
                         "offset":half,"area":(2*half)**2,"inverse":residual(part)}
    return points,faces

cubes={}
for half in [.02,.04]:
    points, faces=finite_faces(half)
    cubes[half]={"edge":2*half,"half":half,"area":(2*half)**2,"volume":(2*half)**3,
                 "corners_a":points,"corners_b":to_b(points),"faces":faces,"inverse":residual(points)}

check(np.linalg.det(np.diag([1,-1,1])), -1)
wrong_corner_distance=np.linalg.norm(cubes[.02]["corners_a"][0]-cubes[.02]["corners_a"][1])
check(wrong_corner_distance,.04)
depth=lambda bounds: np.asarray(bounds)[...,2]-center[2]
glass_z=depth(glass)
monitor_z=depth(monitor)
cab_z=cab-center[2]
gap=monitor_z[0]-glass_z[1]
check(gap,.015)
def overlap(left,right):
    return max(0., min(left[1],right[1])-max(left[0],right[0]))
check(overlap([-.02,.02],glass_z),0)
check(overlap([-.04,.04],glass_z),.009)
wrong_center_z=depth(glass.mean(axis=0))
wrong_monitor_overlap=overlap([wrong_center_z-.02,wrong_center_z+.02],monitor_z)
check(wrong_monitor_overlap,.0005)

# Exact orthogonal test at shared x/y footprint. Finite XY bounds of both
# stock boxes include center and all corners of either prospective cube.
for bounds in (glass,monitor):
    assert np.all(bounds[0,:2] < center[:2]-.04) and np.all(bounds[1,:2] > center[:2]+.04)
first_hit_a_forward=np.r_[center[:2],glass[0,2]]
first_hit_a_reverse=np.r_[center[:2],monitor[1,2]]

hip=filed(HIP)["registration"]["hips"]
support=np.array([hip["left"],hip["right"],sacral])
top_bounds=np.array(json.loads(re.search(r'"cushionTrial" => (\[\[.*?\]\])',source(ARCH+"/seat_equalization.ex")).group(1)))
top=top_bounds[1,1]
plane=support.copy()
plane[:,1]=top
t=(top-foot[1])/(sacral[1]-foot[1])
probe=foot + t*(sacral-foot)
def margins(points, query):
    n=np.cross(points[1]-points[0],points[2]-points[0])
    n=n/np.linalg.norm(n)
    return np.array([np.dot(query-a,v/np.linalg.norm(v)) for a,b in zip(points,np.roll(points,-1,axis=0)) for v in [np.cross(n,b-a)]])
margins_a=margins(plane,probe)
check(margins_a,margins(to_b(plane),to_b(probe)))
np.testing.assert_allclose(margins_a,[.113201313,-.023194740,-.027539883],atol=5e-10,rtol=0)
historical_hips=np.array([[3.175,1.18,-3.09],[2.825,1.18,-3.09]])
hip_offsets=np.linalg.norm(support[:2]-historical_hips,axis=1)

conjoint=source(ARCH+"/at_rest_conjoint.ex")
motor_pairs=re.findall(r'motor_interface\(\s*"([^"]+)",\s*"([^"]+)",\s*"([^"]+)"',conjoint)
assert len(motor_pairs)==7 and "fitted_joint: nil" in conjoint and "mounting: nil" in conjoint
history_u13=np.array([15.,3.,0.])
x_gaps=[history_u13[0]-max(p[0] for p in square["boundary"]) for square in filing["squares"]]
check(x_gaps,[10,10,10,7])

# Source-level equality controls only. No call to an ordinary writer or
# authentic owner. Identity is deliberately separate from chart coordinates.
fixture = ("owner A", "holding A", ("personal","garden"), "different-document-id", "revision A")
changes = [
    ("different owner", ("owner B", *fixture[1:])),
    ("different Holding", (fixture[0], "holding B", *fixture[2:])),
    ("skipped Folder", (*fixture[:2], ("garden",), *fixture[3:])),
    ("wrong File", (*fixture[:3], "substituted-id", fixture[4])),
    ("changed revision", (*fixture[:4], "revision B")),
]
assert all(value != fixture for _,value in changes)

def serial(value):
    if isinstance(value,np.ndarray):
        return value.tolist()
    if isinstance(value,np.generic):
        return value.item()
    raise TypeError(type(value))

evidence={
    "executable":BUILD,"seal":SEAL,"predecessor":PREDECESSOR,"units":"EX-TENT","owner_scope":"Source comparisons only; chart B is a coordinate expression, not another owner.",
    "referenced_sources":{"filing":FILING,"stock":WORLD,"computering":COMPUTERS,"CAB":CAB,
                          "current_hips":HIP,"lower_zero":CARD_C+"#/paths/c-voice/0/0",
                          "current_motor":ARCH+"/at_rest_conjoint.ex"},
    "chart":{"a_origin":a0,"b_origin":b0,"vector_map":q,"inverse":q.T},
    "computer_references":computer_geometry,
    "xxvi_folder_crosscheck":{"side":filed_rp["side"],"center_a":rp_folder_center,"center_b":to_b(rp_folder_center),
                              "corners_a":rp_folder_corners_a,"corners_b":rp_folder_corners,
                              "offset_b":rp_offset_b,"reverse_b":-rp_offset_b,
                              "parent_edge_margin":margin(rp_folder_corners_a),"inverse":residual(rp_folder_corners_a),
                              "descriptor_binding":None},
    "folder_trial":{"home_a":o,"home_b":to_b(o),"home_A_corners":ground_corners,"frame_a":ground_frame,"frame_b":q@ground_frame,
                    "circle_radius":radius,"side":2*folder_half,"scale_vs_four":folder_half/2,
                    "center_a":folder_center,"center_b":to_b(folder_center),"corners_a":folder_corners,"corners_b":to_b(folder_corners),
                    "offset_a":folder_center-o,"inverse_a":o-folder_center,"offset_b":to_b(folder_center)-to_b(o),
                    "inverse_b":to_b(o)-to_b(folder_center),"adverse_one_extent_margin":margin(adverse_folder),
                    "boundary_limited_margin":margin(folder_corners),"parent_square_residual":residual(ground_corners),
                    "folder_square_residual":residual(folder_corners),"parent_scale_and_offset_round_trip":folder_round_trip,"altered_identity_controls":[name for name,_ in changes],
                    "authored_descriptor_binding":None,"descriptor_world_coordinate":None,"loaded_support":None},
    "stock":{"monitor_a":monitor,"glass_a":glass,"table_a":table,"native_table_center_a":table.mean(axis=0),
             "monitor_center_a":center,"monitor_center_b":to_b(center),"glass_center_a":glass.mean(axis=0),"cab_a_z":cab,
             "open_depth_between_stock":gap,"full_edge_interference_with_depth":.04-gap,
             "half_extent_interference_with_depth":.08-gap,"monitor_centered_full_edge_glass_overlap":0.,
             "monitor_centered_half_extent_glass_overlap":overlap([-.04,.04],glass_z),
             "wrong_glass_center_full_edge_monitor_overlap":wrong_monitor_overlap,
             "centerline_first_forward_a":first_hit_a_forward,"centerline_first_reverse_a":first_hit_a_reverse,
             "centerline_first_forward_b":to_b(first_hit_a_forward),"centerline_first_reverse_b":to_b(first_hit_a_reverse),
             "ribbon_normal_thickness":.04,"measured_ring_aperture":None,"installed_seam_clearance":None,
             "actual_material_sweep":None,"signed_negative_control_corner_displacement":wrong_corner_distance},
    "cubes":cubes,"sacral":{"current_hips_and_sacral_a":support,"current_hips_and_sacral_b":to_b(support),
                             "historical_hips_a":historical_hips,"hip_source_distances":hip_offsets,
                             "upper_cushion_bounds_a":top_bounds,"trial_a":probe,"trial_b":to_b(probe),
                             "triangle_a":plane,"edge_margins_a_and_b":margins_a,"t":t,"loaded":None},
    "closure":{"world_zero_a":world_zero,"foot_a":foot,"eye_a":eye,"mouth_a":mouth,
               "reference_chain_a":[foot,sacral,mouth],"reference_chain_b":to_b([foot,sacral,mouth]),
               "reference_chain_inverse":residual([foot,sacral,mouth]),"historical_u13_x_gaps":x_gaps,
               "operative_resolutionings":None,"finite_line":None},
    "native_motor_rows":[{"from":a,"toward":b,"relation":k,"fitted_joint":None} for a,b,k in motor_pairs],
}
# Match the sealed native A/B export to the independently recovered operands.
native_path="docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/finite-seam-cr153-a-b.json"
native=json.loads(subprocess.check_output(["git","show",f"{SEAL}:{native_path}"],text=True))
assert native["build"]==BUILD
native_checks={}
for chart_name, transform, vector_map in [("A",np.asarray,np.eye(3)),("B",to_b,q)]:
    chart_native=native["charts"][chart_name]
    assert chart_native["mounted"] is None
    parts={item["id"]:item["evidence"] for item in chart_native["plates"]}
    assert list(parts)==list(range(1,17))
    for native_name, local_name in [("real_pretend","rp-computer"),("pretend_pretend","pp-computer")]:
        check(parts[4]["computers"][native_name]["point"]["signed"],transform(computer_geometry[local_name]["site_a"]))
    assert parts[4]["physical_support"] is None
    for key, bounds in [("monitor",monitor),("glass",glass),("table",table)]:
        check(parts[6][key]["center"],transform(bounds.mean(axis=0)))
        check(parts[6][key]["dimensions"],np.ptp(bounds,axis=0))
    for item, half in zip(parts[7]["cubes"],[.02,.04]):
        local=cubes[half]
        vertices=np.asarray(item["vertices"])
        expected=transform(local["corners_a"])
        matches=[int(np.argmin(np.linalg.norm(expected-v,axis=1)))+1 for v in vertices]
        assert len(set(matches))==8
        check(vertices,expected[np.array(matches)-1])
        check(item["signed_offsets"],[-half,half])
        assert item["edges"]==12 and len(item["faces"])==6
        for face in item["faces"]:
            ids=np.asarray(face["order"])-1
            a,b,c,d=vertices[ids]
            n=np.cross(b-a,d-a)/(2*half)**2
            check(n,face["normal"])
            independent=next(x for x in local["faces"].values() if np.dot(vector_map@x["normal_a"],n)>.999)
            address=[matches[i] for i in ids]
            expected_order=independent["corner_ids"]
            assert any(address==expected_order[i:]+expected_order[:i] for i in range(4))
    assert parts[8]["operative_receiver"] is None
    assert parts[9]["opening"] is parts[9]["clearance"] is None
    assert parts[10]["earliest_collision"] is parts[10]["mounted_passage"] is None
    folder_native=parts[12]["folder"]
    check(folder_native["corners"],transform(adverse_folder))
    check(folder_native["forward"],vector_map@(world_zero-o))
    check(folder_native["reverse"],-np.asarray(folder_native["forward"]))
    assert folder_native["actual_descriptor_point"] is folder_native["actual_support"] is folder_native["authorized_acquired_file"] is None
    check(parts[14]["body"]["probe"]["support_edge_margins"],margins_a)
    assert [(i["from"],i["toward"],i["relation"]) for i in parts[15]["interfaces"]]==motor_pairs
    assert all(i["fitted_joint"] is None for i in parts[15]["interfaces"])
    assert parts[16]["read_only"] and parts[16]["entering_turn"]==0 and parts[16]["authored_receiver"] is None
    native_checks[chart_name]={"plates":len(parts),"cube_order_matches":True,
                              "native_folder_parent_edge_margin":margin(adverse_folder),
                              "settled_return_scope":"Gobbs sealed fixture only","fitted_joint":None}
evidence["native_export_crosscheck"]={"path":native_path,"seal":SEAL,"charts":native_checks}
(OUT/"evidence.json").write_text(json.dumps(evidence,ensure_ascii=False,indent=2,default=serial)+"\n")

# Coordinated plates, each independently readable as a standalone SVG.
plt.rcParams.update({"font.family":"DejaVu Sans","svg.fonttype":"none","svg.hashsalt":"xxv-cr153",
                     "axes.spines.top":False,"axes.spines.right":False,"axes.labelcolor":"#263749",
                     "text.color":"#162333","axes.edgecolor":"#aebcca","grid.alpha":.20})
ink="#152537"
navy="#225c91"
green="#087b69"
orange="#b7411d"
purple="#6d4c8e"
grey="#697b89"
light="#edf3f7"
axes_a=("A X","A Y","A Z")
axes_b=("B X","B Y","B Z")

def figure(number,title,subtitle,source_ids):
    f=plt.figure(figsize=(11.7,7.0),facecolor="white")
    f.text(.055,.94,f"CR-153   /   REGARDING PLATE {number:02}",fontsize=10,color=navy,fontweight="bold")
    f.text(.055,.879,title,fontsize=24,fontweight="bold")
    f.text(.055,.825,subtitle,fontsize=10,color=grey)
    f.text(.055,.065,source_ids,fontsize=8.3,color=grey)
    f.text(.055,.039,f"Source executable {BUILD}  ·  EX-TENTS  ·  Bill Green XXV",fontsize=8.3,color=grey)
    f.add_artist(plt.Line2D([.055,.945],[.095,.095],color="#d5dfe7",transform=f.transFigure,lw=1))
    return f

def finish(f,n):
    p=OUT/f"plate-{n:02}.svg"
    f.savefig(p,metadata={"Date":None})
    p.write_text("\n".join(line.rstrip() for line in p.read_text().splitlines())+"\n")
    plt.close(f)

def ax2(f,area,title,labels=None):
    ax=f.add_axes(area)
    ax.set_title(title,loc="left",fontsize=11,fontweight="bold",pad=10)
    if labels:
        ax.set(xlabel=labels[0],ylabel=labels[1])
        ax.grid()
        ax.set_axisbelow(True)
        ax.set_aspect("equal",adjustable="box")
    return ax

def note(f,x,y,heading,text):
    f.text(x,y,heading,fontsize=10,fontweight="bold",color=navy)
    f.text(x,y-.035,text,fontsize=10,va="top",linespacing=1.52)

def outline(ax,points,ij,color,label=None,style="-",lw=1.7):
    u,v=ij
    p=np.vstack([points,points[0]])
    ax.plot(p[:,u],p[:,v],color=color,ls=style,lw=lw,label=label)

def arrow(ax,start,end,ij,color,style="-"):
    u,v=ij
    ax.annotate("",xy=(end[u],end[v]),xytext=(start[u],start[v]),
                arrowprops={"arrowstyle":"-|>","color":color,"lw":1.4,"linestyle":style,"shrinkA":2,"shrinkB":2})

def point(ax,p,ij,color,mark="o",label=None):
    ax.scatter(p[ij[0]],p[ij[1]],color=color,s=34,marker=mark,zorder=5,label=label)

def legend(ax):
    ax.legend(loc="upper left",bbox_to_anchor=(0,-.17),ncol=2,frameon=False,fontsize=8)

f=figure(4,"Two Computer Standings","A and B are signed expressions of each filed office. The seated Eye remains a separate origin.","Source  ·  lawful-relationings / frozen/rest/paths  ·  configurationings / things  ·  TwoZeroLocalities.computering")
for area,title,ij,transform,labels in [([.075,.33,.39,.42],"A · plan X/Z",(0,2),lambda p:p,("A X","A Z")),
                                        ([.55,.33,.39,.42],"B · reciprocal X/Y",(0,1),to_b,("B X","B Y"))]:
    ax=ax2(f,area,title,labels)
    for (key,record),color,label in zip(computer_geometry.items(),[navy,green],["REAL PRETEND envelope","PRETEND PRETEND filed face"]):
        outline(ax,transform(record["square_a"]),ij,color,label,style="--" if key=="rp-computer" else "-")
        point(ax,transform(record["site_a"]),ij,color,"x")
    point(ax,transform(eye),ij,purple,"D","Seated Eye")
    point(ax,transform(center),ij,orange,"+","Fixed Monitor")
    ax.margins(.12)
    legend(ax)
note(f,.075,.177,"REAL PRETEND", "A site (3, .462, −3.052) · B site (6, 1.968, −.062).\n.80 square spans two top strips; the center lies in the intervening opening.")
note(f,.55,.177,"PRETEND PRETEND","A site (6, 1.5, −2) · B site (9, 3.02, −1.1).\nFiled 3 × 3 upper face at A Y=3; installed support remains NIL.")
finish(f,4)

f=figure(6,"Finite SEAM edge section","A Z and B Y share the same signed normal coordinate about the Monitor CENTER.","Source  ·  source-world / cb:monitor, cb:glass, cb:table  ·  CoBuilding stock  ·  Floatationing CAB round one")
ax=ax2(f,[.21,.32,.70,.38],"")
intervals=[("Native Monitor",monitor_z,navy),("Native Glass",glass_z,green),("Detached CAB",cab_z,purple),
           (".04 full-edge cube",[-.02,.02],orange),(".08 full-edge sensitivity",[-.04,.04],grey)]
for y,(label,(lo,hi),color) in enumerate(intervals[::-1]):
    ax.barh(y,hi-lo,left=lo,height=.39,color=color,alpha=.82)
    ax.text(hi+.002,y,f"{hi-lo:.3f}",va="center",fontsize=9,color=color)
ax.set_yticks(range(5),[r[0] for r in intervals[::-1]])
ax.axvline(0,color=ink,lw=1,ls=":")
ax.set(xlim=(-.085,.058),xlabel="Signed normal offset from Monitor CENTER")
ax.grid(axis="x")
sec=ax.secondary_xaxis("top",functions=(lambda v:v-1,lambda v:v+1))
sec.set_xlabel("World A Z  ·  B Y = A Z + 5.02",fontsize=9)
note(f,.075,.18,"FIRST FINITE DEPTH LIMIT","Native Glass to Monitor gap .015. A .04 normal span exceeds it by .025; .08 exceeds it by .065.")
finish(f,6)

f=figure(7,"Quadrangling the local cube","Exploded A isometrics preserve corner IDs and outward orientation. The two panels use the same metric scale.","Source  ·  signed axis from fixed Monitor  ·  CR-153 conventions  ·  ordered corner arrays and inverses in evidence.json")
face_colors=[navy,navy,green,green,orange,orange]
for subplot,half in enumerate([.02,.04],1):
    ax=f.add_axes([.075+.452*(subplot-1),.275,.39,.49],projection="3d")
    ax.set_title(f"Edge {2*half:.2f}  ·  offsets ±{half:.2f}",fontweight="bold")
    for (name,data),color in zip(cubes[half]["faces"].items(),face_colors):
        displacement=.009*data["normal_a"]
        coords=data["a"]-center+displacement
        ax.add_collection3d(Poly3DCollection([coords],facecolor=color,edgecolor=color,alpha=.24))
        for index,p in zip(data["corner_ids"],coords):
            ax.scatter(*p,color=color,s=6)
        ax.text(*coords.mean(axis=0),name,color=color,fontsize=9)
    for i,j in edge_pairs:
        segment=cubes[half]["corners_a"][[i,j]]-center
        ax.plot(*segment.T,color=ink,alpha=.24,lw=.7)
    ax.set(xlim=(-.055,.055),ylim=(-.055,.055),zlim=(-.055,.055),
           xlabel="A ΔX",ylabel="A ΔY",zlabel="A ΔZ")
    for a in (ax.xaxis,ax.yaxis,ax.zaxis):
        a.set_ticks([-.04,0,.04])
    ax.set_box_aspect((1,1,1))
    ax.view_init(27,-52)
note(f,.075,.177,"FULL EDGE .04","6 faces · 8 corners · 12 edges. Face area .0016, volume .000064.")
note(f,.55,.177,"HALF EXTENT .04","Full edge .08. Face area .0064, volume .000512. Election held.")
finish(f,7)

f=figure(8,"Four lateral faces and two ends","Forward through-bearing +Z in A is +Y in B. Normals and corner loops are exterior-facing.","Source  ·  local Monitor basis and Card chart  ·  face order / corner IDs / exact A-B inverse in evidence.json")
ax=ax2(f,[.075,.26,.85,.48],"B face addresses at full edge .04")
ax.axis("off")
rows=[]
for name,row in cubes[.02]["faces"].items():
    rows.append([name,row["role"],fmt(row["normal_b"],2)," → ".join(map(str,row["corner_ids"])),
                 f'{row["inverse"]:.2g}'])
t=ax.table(cellText=rows,colLabels=["A face","Office","Outward B normal","Ordered corners","A/B residual"],
           loc="upper center",cellLoc="left",colLoc="left",colWidths=[.11,.15,.22,.28,.24],bbox=[0,.05,1,.85])
t.auto_set_font_size(False); t.set_fontsize(11)
for (row,col),cell in t.get_celld().items():
    cell.set_edgecolor("white")
    cell.set_facecolor(navy if row==0 else (light if row%2 else "#f7fafb"))
    if row==0: cell.get_text().set_color("white"); cell.get_text().set_fontweight("bold")
note(f,.075,.185,"ORDER AND HANDEDNESS","A one-axis reflection has determinant −1. Swapping C1/C2 displaces .04. Reversing a face loop flips its oriented normal.")
finish(f,8)

f=figure(9,"Weddinging Ring and the unmeasured opening","A frontal projection of required footprints. The Ring's actual opening, axial section and attachments are NIL.","Source  ·  CoBuilding Glass / Monitor  ·  CR-123 Gallery decoder record  ·  CR-153 cubical comparison")
ax=ax2(f,[.075,.33,.38,.40],"A frontal · retained finite stock",("A X","A Y"))
for bounds,color,label in [(monitor,navy,"Native Monitor"),(glass,green,"Native Glass")]:
    ax.add_patch(Rectangle(bounds[0,:2],*np.ptp(bounds,axis=0)[:2],fill=False,edgecolor=color,lw=2,label=label))
point(ax,center,(0,1),orange,"+","Common projected X/Y")
ax.set(xlim=(1.55,4.45),ylim=(1.25,3.55))
legend(ax)
close=ax2(f,[.59,.33,.34,.40],"A frontal · enlarged footprint",("A ΔX","A ΔY"))
for half,color,label in [(.02,orange,".04 footprint"),(.04,purple,".08 footprint")]:
    close.add_patch(Rectangle((-half,-half),2*half,2*half,fill=False,edgecolor=color,lw=2,label=label))
close.set(xlim=(-.055,.055),ylim=(-.055,.055))
close.axhline(0,color=grey,lw=.6); close.axvline(0,color=grey,lw=.6)
legend(close)
note(f,.075,.175,"OPENING TO MEASURE","A finite opening must meet the elected footprint in its own signed plane and retain positive clearance through the section.")
finish(f,9)

f=figure(10,"Ribbon passaging · finite stock stops","Central normal control through the shared X/Y footprint. The modeled path meets the fixed source geometry in different orders.","Source  ·  Material Ribbon normal extrusion ±.02  ·  source-world: cb:glass and cb:monitor  ·  current stock intersection control")
ax=ax2(f,[.1,.31,.8,.42],"A Z / B Y travel through the proposed site")
ax.axvspan(*glass_z,color=green,alpha=.34,label="Native Glass")
ax.axvspan(*monitor_z,color=navy,alpha=.31,label="Native Monitor")
ax.axvline(0,color=grey,ls=":",lw=1)
ax.annotate("Forward +Z / +B Y stops at Glass",xy=(glass_z[0],.69),xytext=(-.078,.69),arrowprops={"arrowstyle":"-|>","color":green},color=green,va="bottom")
ax.annotate("Reverse −Z / −B Y stops at Monitor",xy=(monitor_z[1],.28),xytext=(.057,.28),ha="right",arrowprops={"arrowstyle":"-|>","color":navy},color=navy,va="top")
ax.set(xlim=(-.082,.06),ylim=(0,1),xlabel="Signed distance from filed Monitor CENTER")
ax.set_yticks([])
ax.legend(loc="lower left",frameon=False,fontsize=9)
note(f,.075,.183,"FIRST STOCK HIT AND DEPTH REFUSAL","Forward A Z=−1.034; reverse A Z=−.990. .04 stock exceeds the .015 intervening depth by .025.\nThe actual swept material and ring throat remain NIL.")
finish(f,10)

f=figure(12,"B-first Return to the source Square","Groundward / grounded-HERE is the retained source. The Folder geometry is a perimeter-limited PRETEND comparator.","Source  ·  lawful-relationings / squares/0 and Landinging perimeter  ·  source-world / fixed/zero_one")
for area,title,ij,transform,labels in [([.075,.33,.39,.43],"B · source first",(0,1),to_b,("B X","B Y")),
                                        ([.55,.33,.39,.43],"A · exact inverse",(0,2),lambda p:p,("A X","A Z"))]:
    ax=ax2(f,area,title,labels)
    outline(ax,transform(ground_corners),ij,navy,"Filed FOUR")
    outline(ax,transform(folder_corners),ij,green,"PRETEND edge 2.12132")
    outline(ax,transform(adverse_folder),ij,orange,"Native +1 preview / overhang","--")
    outline(ax,transform(rp_folder_corners_a),ij,purple,"XXVI .80 preview",":")
    arrow(ax,transform(o),transform(folder_center),ij,green)
    for n,p in enumerate(transform(folder_corners),1):
        ax.annotate(f"C{n}",(p[ij[0]],p[ij[1]]),xytext=(5,5),textcoords="offset points",color=green,fontsize=8)
    legend(ax)
note(f,.075,.164,"SIGNED OFFSET AND REVERSE","A Δ=(0,0,+.939340); B Δ=(0,+.939340,0). The opposite vector recovers the original Square.\nAt one full extent the preview overhangs .060660; the limit has zero edge margin and no physical PIN.")
finish(f,12)

f=figure(14,"Sacral PITTONING and the loaded-support refusal","Projected hip and sacral references compared with the Cushion upper plane at A Y=1.28.","Source  ·  CivicInstrument hips  ·  lawful-relationings pivot / Groundward  ·  SeatEqualization  ·  ConjointZero")
ax=ax2(f,[.08,.32,.42,.43],"A plan · finite Cushion and probe",("A X","A Z"))
ax.add_patch(Rectangle((top_bounds[0,0],top_bounds[0,2]),np.ptp(top_bounds,axis=0)[0],np.ptp(top_bounds,axis=0)[2],fill=False,edgecolor=navy,lw=2))
outline(ax,plane,(0,2),green,"Three projected references")
point(ax,probe,(0,2),orange,"v","Trial intersection")
for p,label in zip(plane,["Left hip","Right hip","Sacral"]):
    ax.annotate(label,(p[0],p[2]),xytext=(5,5),textcoords="offset points",fontsize=8)
ax.set(xlim=(2.59,3.41),ylim=(-3.42,-2.58))
legend(ax)
bar=ax2(f,[.59,.35,.34,.38],"Signed edge margins in A and B")
for i,m in enumerate(margins_a):
    bar.barh(i,m,color=green if m>=0 else orange,height=.42)
    bar.text(m+(.004 if m>=0 else -.003),i,f"{m:+.6f}",ha="left" if m>=0 else "right",va="center",fontsize=9)
bar.set_yticks(range(3),["Left → right","Right → sacral","Sacral → left"])
bar.tick_params(axis="y",labelsize=8)
bar.axvline(0,color=ink,lw=1)
bar.set(xlim=(-.065,.15),xlabel="EX-TENTS")
note(f,.075,.157,"FINITE OUTSIDE","Two edge margins are negative. The stock rectangle contains the point, while the projected support does not.")
finish(f,14)

f=figure(15,"One Motor · seven native interfaces","Read from Groundward toward the originating office. The native relation kind controls what can be reversed.","Source  ·  AtRestConjoint.with_motor_course  ·  source-world  ·  AuthoredOrigin  ·  ContinuityProduction")
ax=ax2(f,[.065,.255,.88,.50],"Exact native row order and disposition")
ax.axis("off")
indices=[1,2,3,4,5,6,7]
kinds=[r[2] for r in motor_pairs]
endpoints=["Tip and EX-TENT → U13 and four faces","Upper ZERO → lower ZERO",
           "Sacral and hips → Seat/Pan/Cushion","Voice/Needle/Valve → Collar/Cloth/XT–YT",
           "Sacral support → Groundward","Groundward → Folder and File",
           "Entering Standing → next FROM"]
t=ax.table(cellText=[[str(i),n,k,"NIL"] for i,n,k in zip(indices,endpoints,kinds)],
           colLabels=["Native order","FROM → TOWARD","Relation kind","Fitted"],loc="upper center",
           cellLoc="left",colLoc="left",colWidths=[.13,.49,.26,.12],bbox=[0,.03,1,.89])
t.auto_set_font_size(False); t.set_fontsize(10.6)
for (row,col),cell in t.get_celld().items():
    cell.set_edgecolor("white")
    cell.set_facecolor(navy if row==0 else (light if row%2 else "#f7fafb"))
    if row==0: cell.get_text().set_color("white"); cell.get_text().set_fontweight("bold")
note(f,.075,.178,"RECIPROCAL CHECKPOINT","B foot → sacral (0, −.175, −1.1) → mouth (0, +.218, −.468); reverse in opposite order.\nTable center A=(6,3,−2) is a separate datum. Folder/File remain provenance; actual PIN and mounted Closure are NIL.")
finish(f,15)
