"""Read the exact native Geometries without writing state; output a signed JSON witness."""
import itertools
import json
import math
from pathlib import Path
import subprocess
import sys

root = Path(sys.argv[1])
canonical = "668968cffeb1c8d7168ded60b20253298baea407"
build = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=root, text=True).strip()
assert build == canonical

def read(path):
    return json.loads((root / path).read_text())

def add(a, b):
    return [x + y for x, y in zip(a, b)]

def sub(a, b):
    return [x - y for x, y in zip(a, b)]

def mul(a, scalar):
    return [x * scalar for x in a]

def dot(a, b):
    return sum(x * y for x, y in zip(a, b))

def cross(a, b):
    return [a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0]]

def unit(a):
    return mul(a, 1/math.hypot(*a))

def point_b(a):
    x, y, z = a
    return [x+3, z+5.02, .40-y]

def point_a(b):
    x, y, z = b
    return [x-3, .40-z, y-5.02]

def vector_b(a):
    x, y, z = a
    return [x, z, -y]

def length(points):
    return sum(math.dist(a, b) for a, b in itertools.pairwise(points))

def bounds(points):
    return [[fn(axis) for axis in zip(*points)] for fn in (min, max)]

def rotate(p, origin, axis, degrees):
    q = sub(p, origin)
    t = math.radians(degrees)
    return add(origin, add(add(mul(q, math.cos(t)), mul(cross(axis, q), math.sin(t))),
                           mul(axis, dot(q, axis)*(1-math.cos(t)))))

def course(a, b):
    delta = sub(b, a)
    return {"A": [a, b], "B": [point_b(a), point_b(b)], "delta_A": delta,
            "delta_B": vector_b(delta), "reverse_A": [b, a],
            "reverse_B": [point_b(b), point_b(a)], "extent": math.dist(a, b)}

def extrema_angles(q, origin, axis, angles):
    """Each Cartesian coordinate is a constant plus cosine and sine."""
    rel = sub(q, origin)
    a = sub(rel, mul(axis, dot(rel, axis)))
    b = cross(axis, rel)
    start, end = sorted(angles)
    candidates = {start, end}
    for x, y in zip(a, b):
        if x or y:
            phase = math.degrees(math.atan2(y, x))
            candidates.update(phase+180*k for k in range(-3, 4) if start < phase+180*k < end)
    return [rotate(q, origin, axis, degrees) for degrees in candidates]

atlas = "docs/architecture/inspectioning/machine-atlas/source-world.json"
witness = "docs/architecture/inspectioning/one-working-machine/operating-witness.json"
register = "priv/grounding/nineteenth-registration.json"
twentieth = "priv/grounding/twentieth/twentieth-c-relationings.json"
rail_file = "priv/floatationing/round-one-sources.json"
history_file = "docs/engineering/hardening-appliance-hallway/gobbs-camera-monitor-incidence/hip-sacral-verification.json"
landing = read(register)
model = read(witness)
stock = read(atlas)["stock"]
rail_data = read(rail_file)
left, right = landing["seam"]
center = mul(add(left, right), .5)
axis_x = unit(sub(right, left))
axis_y = [0, 1, 0]
normal = [0, 0, 1]
assert center == [3, 2.4, -1] and math.dist(left, center) == math.dist(right, center) == 2
assert math.dist(left, right) == 4
monitor = stock["cb:monitor"]["bounds"]
stock_size = sub(monitor[-1], monitor[0])
assert math.dist(mul(add(*monitor), .5), center) < 1e-12

sections = model["assembly"]["ribbon"]
all_vertices = list(itertools.chain.from_iterable(row["vertices"] for row in sections))
assembly = []
for i, row in enumerate(sections):
    corners = row["vertices"]
    a, b, c, d = corners
    w, h = math.dist(a, b), math.dist(a, d)
    assert abs(w-.12) < 1e-12 and abs(h-.02) < 1e-12
    n = unit(cross(sub(b, a), sub(d, a)))
    assert dot(n, row["normal"]) > 1-1e-12
    following = sections[i+1] if i+1 < len(sections) else None
    strip = None
    if following:
        e, f, _, _ = following["vertices"]
        strip_n = unit(cross(sub(b, a), sub(e, a)))
        strip = {"addresses": [row["id"], following["id"]], "vertices_A": [a,b,f,e],
                 "vertices_B": [point_b(v) for v in (a,b,f,e)], "normal_A": strip_n,
                 "reciprocal_vertices_A": [e,f,b,a], "reciprocal_vertices_B": [point_b(v) for v in (e,f,b,a)],
                 "reciprocal_normal_A": mul(strip_n,-1), "normal_B": vector_b(strip_n),
                 "reciprocal_normal_B": vector_b(mul(strip_n,-1)),
                 "skew_from_entering_triangle": dot(sub(f, a), strip_n)}
    assembly.append({"id": row["id"], "point_A": row["point"], "point_B": point_b(row["point"]),
                     "axes_A": [row["width"],row["up"],n],
                     "axes_B": [vector_b(direction) for direction in (row["width"],row["up"],n)],
                     "ordered_vertices_A":corners,"ordered_vertices_B":[point_b(v) for v in corners],
                     "return_vertices_A":corners[::-1],"return_vertices_B":[point_b(v) for v in corners[::-1]],
                     "section_width":w,"section_normal_to_strip_depth":h,
                     "z_depth":max(p[2] for p in corners)-min(p[2] for p in corners),
                     "outgoing_strip": strip})

def in_box(p, box):
    return all(lo <= value <= hi for lo, value, hi in zip(box[0],p,box[1]))

def vertex_box_witness(point, origin, axis, interval, box):
    """Check endpoints and midpoint of every sign-constant angular interval."""
    lo, hi = sorted(interval)
    rel = sub(point, origin)
    axis_part = mul(axis, dot(rel, axis))
    anchor = add(origin, axis_part)
    a = sub(rel, axis_part)
    b = cross(axis, rel)
    angles = {lo, hi}
    for idx, (x, y) in enumerate(zip(a, b)):
        radius = math.hypot(x, y)
        if not radius:
            continue
        phase = math.degrees(math.atan2(y, x))
        for limit in (box[0][idx], box[1][idx]):
            fraction = (limit-anchor[idx])/radius
            if abs(fraction) <= 1:
                angle = math.degrees(math.acos(fraction))
                angles.update(candidate for sign in (-1, 1) for k in range(-2, 3)
                              if lo <= (candidate := phase+sign*angle+360*k) <= hi)
    sequence = sorted(angles)
    test_angles = sequence + [(a+b)/2 for a,b in itertools.pairwise(sequence)]
    for angle in sorted(test_angles, key=abs):
        candidate = rotate(point,origin,axis,angle)
        if in_box(candidate,box):
            return {"angle":angle,"point_A":candidate}
    return None

turns = []
for name, endpoint, degrees in [("left/XT", left, -24), ("right/YT", right, 24)]:
    raised = rotate(endpoint, center, axis_y, degrees)
    returned = rotate(raised, center, axis_y, -degrees)
    moved = [rotate(p, center, axis_y, degrees) for p in all_vertices]
    inverse = max(math.dist(p, rotate(q,center,axis_y,-degrees)) for p,q in zip(all_vertices,moved))
    b_residual = max(math.dist(point_b(q),rotate(point_b(p),point_b(center),vector_b(axis_y),degrees))
                     for p,q in zip(all_vertices,moved))
    envelope = bounds([q for p in all_vertices for q in extrema_angles(p,center,axis_y,[0,degrees])])
    example_hits = [{"angle": t, "section": row["id"], "vertex": k, "point": q}
                    for t in (0,degrees)
                    for row in sections for k,p in enumerate(row["vertices"])
                    if in_box(q := rotate(p,center,axis_y,t), monitor)]
    swept_hits = [{"section":row["id"],"vertex":k,**hit}
                  for row in sections for k,p in enumerate(row["vertices"])
                  if (hit := vertex_box_witness(p,center,axis_y,[0,degrees],monitor))]
    assert math.dist(raised,center) >= 2-1e-12 and math.dist(returned,endpoint) < 1e-12
    assert inverse < 1e-12 and b_residual < 1e-12
    turns.append({"side":name,"degrees":degrees,"rotation_scope":"comparison about +Y at the fixed seam center",
                  "axis_A":axis_y,"axis_B":vector_b(axis_y),"radius":course(center,raised),
                  "point_return_residual":math.dist(returned,endpoint),"ribbon_vertex_inverse":inverse,
                  "B_conjugation_residual":b_residual,"swept_assembly_world_AABB":envelope,
                  "moved_sections_Z_depth":[bounds(moved[i:i+4])[1][2]-bounds(moved[i:i+4])[0][2]
                                            for i in range(0,len(moved),4)],
                  "monitor_occupied_vertex_examples":example_hits,"monitor_checked_vertex_sweeps":swept_hits,
                  "seam_physical_rotary_fit":None})
# Whole common reference remains ordered and independent of the constructed yaw trials.
seventh = read(history_file)["acquired"]
seventh_corners = seventh["seventh"]["carried_corners"]
seventh_center = mul([sum(axis) for axis in zip(*seventh_corners)],.25)
s0,s1,_,s3 = seventh_corners
su, sv = unit(sub(s1,s0)), unit(sub(s3,s0))
sn = cross(su,sv)
seventh_frame = [su,sv,sn]
def seam_in_seventh(p):
    return [dot(sub(p,seventh_center),axis) for axis in seventh_frame]
def intersection(a, b, origin, plane):
    d = sub(b,a)
    sigma = dot(d,plane)
    if abs(sigma) < 1e-12:
        return {"parameter":None,"signed_incidence":sigma}
    t = dot(sub(origin,a),plane)/sigma
    p = add(a,mul(d,t))
    u,v,n = seam_in_seventh(p)
    return {"parameter":t,"point_A":p,"point_B":point_b(p),"signed_incidence":sigma,
            "local":[u,v,n],"finite_margin":min(2-abs(u),2-abs(v)),
            "on_finite_segment":0<=t<=1}

quarter = read(twentieth)["paths"]["c-seam-quarter"]
rail = rail_data["rail"]
def nearest(p, starts_and_ends):
    candidates = []
    for a,b in starts_and_ends:
        move = sub(b["point"],a["point"])
        t = max(0,min(1,dot(sub(p,a["point"]),move)/dot(move,move)))
        q = add(a["point"],mul(move,t))
        candidates.append({"segment":[a["id"],b["id"]],"parameter":t,"point_A":q,
                           "distance":math.dist(p,q)})
    return min(candidates, key=lambda value:value["distance"])
ground = landing["planes"][0]
constitutional = landing["planes"][1]
rail_results = []
for i,(a,b) in enumerate(((0,10),(10,20),(20,30),(30,40))):
    path = rail[a:b+1]
    rail_results.append({"source_interval":[path[0]["id"],path[-1]["id"]],
                         "ground_corner":ground["boundary"][i],"constitutional_corner":constitutional["boundary"][i],
                         "ground_gap":nearest(ground["boundary"][i],itertools.pairwise(path)),
                         "constitutional_gap":nearest(constitutional["boundary"][i],itertools.pairwise(path))})
mark_seal = "cd4b81eaa818d010606a86171689b48d2b48626d"
mark_path = "docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/akimbo-cr158-a-b.json"
mark_file = json.loads(subprocess.check_output(["git","show",f"{mark_seal}:{mark_path}"],cwd=root,text=True))
assert mark_file["build"] == build
synthetic = mark_file["synthetic_restep"]
mark = synthetic["writing"]
assert synthetic["turn"] == 1 and mark["A"] == left
assert math.dist(point_b(mark["A"]),mark["B"]) < 1e-12 and mark["inverseToA"] == mark["A"]
assert math.dist(synthetic["optical"]["target"],seventh_center) < 1e-12

measurements = {
    "at_rest": {"turn_changes":0,"material_writes":0,"body_handle_pose":None,"mounted_support":None},
    "build":build,"sources":[register,atlas,witness,twentieth,rail_file,history_file],
    "invariant":{"center_A":center,"center_B":point_b(center),"normal_A":normal,"normal_B":vector_b(normal),
                 "left_to_center":course(left,center),"right_radius":course(center,right),
                 "left_radius":course(center,left),"full_span":course(left,right),
                 "monitor_dimensions":stock_size,"monitor_centered_corner_radius":math.hypot(stock_size[0]/2,stock_size[1]/2),
                 "radius_overhang_each_side":2-stock_size[0]/2,
                 "framing_FOUR_diagonal_deficit":2*math.sqrt(2)-2},
    "rotational_comparisons":turns,
    "deterministic":{"centered_addresses":[{"index":j,"signed_index":j-6,"x":1+4*j/12,
                                           "reciprocal_index":12-j} for j in range(13)],
                     "bar_signed_station_angle":9,"bar_slide":.4,"view_aliases":{"left/XT":-24,"right/YT":24},
                     "table_handle_angle_range":[0,90],"mounted_seam_joints":None},
    "seventh":{"historical_binding":seventh["binding"],"origin_A":seventh_center,"origin_B":point_b(seventh_center),
               "ordered_corners_A":seventh_corners,"ordered_corners_B":[point_b(p) for p in seventh_corners],
               "basis_A":seventh_frame,"basis_B":[vector_b(d) for d in seventh_frame],
               "invariant_center_in_receiver":seam_in_seventh(center),
               "distance_between_centers":math.dist(seventh_center,center),
               "invariant_to_historical":intersection(left,right,seventh_center,sn),
               "elected_radius_to_historical":intersection(center,right,seventh_center,sn),
               "opposed_radius_to_historical":intersection(center,left,seventh_center,sn),
               "rotated_radial_trials_to_historical":[intersection(center,row["radius"]["A"][1],seventh_center,sn)
                                                     for row in turns],
               "invariant_reciprocal":intersection(right,left,seventh_center,sn),
               "quarter_seam": [{"index":i,"developed":length(p),"ordered_A":p,
                                  "return_B":[point_b(q) for q in reversed(p)]} for i,p in enumerate(quarter)],
               "mounted_receiver":None,
               "ordinary_akimbo_synthetic":{"seal":mark_seal,"path":mark_path,
                 "mark_origin_exactly_XT":True,"receipt":synthetic,
                 "distance_XT_mark_to_diagnostic_cut":math.dist(mark["A"],intersection(left,right,seventh_center,sn)["point_A"])}},
    "through":{"assembly_sections":assembly,"developed":length([row["point"] for row in sections]),
               "end_to_end":course(sections[0]["point"],sections[-1]["point"]),
               "normal_depth_min_max_Z":[fn(row["z_depth"] for row in assembly) for fn in (min,max)],
               "assembled_stock_section":[.12,.02],"aligned_assembly_vs_015":.015-.02,
               "independent_CR156_Ribbon_thickness":.04,"CR156_axial_opening":.015,
               "CR156_difference":.015-.04,"central_cube_edge":.04,"monitor_normal_stock":stock_size[2],
               "glass_normal_stock":stock["cb:glass"]["bounds"][1][2]-stock["cb:glass"]["bounds"][0][2],
               "table_normal_stock":stock["cb:table"]["bounds"][1][1]-stock["cb:table"]["bounds"][0][1],
               "actual_through_first_collision":None,"actual_through_receiver":None},
    "rail":{"samples":len(rail),"developed":length([r["point"] for r in rail]),
            "endpoint":course(rail[0]["point"],rail[-1]["point"]),"corner_trials":rail_results,"load_envelope":None},
    "helical_comparison":{"radii":[1.5,2],"pitch":-1,
                         "developed_at_fixed_1_pitch":[math.hypot(math.tau*r,1) for r in (1.5,2)],
                         "actual_interpolation_law":None}}
assert len(assembly)==49 and len(rail)==169
assert all(r["ground_gap"]["distance"]>0 and r["constitutional_gap"]["distance"]>0 for r in rail_results)
assert max(math.dist(point_a(point_b(p)),p) for p in all_vertices)<1e-12
print(json.dumps(measurements,indent=2,sort_keys=True))
