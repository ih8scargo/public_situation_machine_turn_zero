"""Replay the signed CR-158 transverse SEAM geometry in the exact Gobbs checkout."""
import argparse
from itertools import combinations, pairwise, product
import json
import math
from pathlib import Path

TOLERANCE = 1e-9
CENTER = [3, 2.4, -1]
BAR_PIVOT = [3, 1.1, -1]
BAR_RATE = .4 / math.radians(9)
WITNESS = "docs/architecture/inspectioning/one-working-machine/operating-witness.json"
HISTORICAL = "docs/engineering/hardening-appliance-hallway/gobbs-camera-monitor-incidence/hip-sacral-verification.json"
BUILD = "668968cffeb1c8d7168ded60b20253298baea407"


def add(a, b):
    return [x + y for x, y in zip(a, b, strict=True)]


def sub(a, b):
    return [x - y for x, y in zip(a, b, strict=True)]


def dot(a, b):
    return sum(x * y for x, y in zip(a, b, strict=True))


def scale(v, factor):
    return [x * factor for x in v]


def cross(a, b):
    x, y, z = a
    u, v, w = b
    return [y*w-z*v, z*u-x*w, x*v-y*u]


def unit(v):
    return scale(v, 1/math.hypot(*v))


def vector_b(a):
    x, y, z = a
    return [x, z, -y]


def point_b(a):
    return add(vector_b(a), [3, 5.02, .4])


def from_b(b):
    x, y, z = sub(b, [3, 5.02, .4])
    return [x, -z, y]


def near(a, b):
    return math.dist(a, b) < TOLERANCE


def pose(point, angle, pivot=BAR_PIVOT):
    x, y, z = sub(point, pivot)
    c, s = math.cos(angle), math.sin(angle)
    return add(pivot, [x+BAR_RATE*angle, c*y-s*z, s*y+c*z])


def candidate_roots(a, b, target, low, high):
    amplitude = math.hypot(a, b)
    if amplitude < TOLERANCE or abs(target) > amplitude:
        return []
    phase = math.atan2(b, a)
    offset = math.acos(max(-1., min(1., target/amplitude)))
    roots = (phase + sign*offset + turn*math.tau for sign in (-1,1) for turn in (-1,0,1))
    return sorted(set(value for value in roots if low < value < high))


def vertex_sweep(point, low, high, lower, upper, pivot):
    """Exact-form crossing candidates for one tracked vertex under the Bar trial."""
    x, y, z = sub(point, pivot)
    roots = [low, high]
    for boundary in (lower, upper):
        projection = sub(boundary, pivot)
        crossing = (projection[0]-x)/BAR_RATE
        if low < crossing < high:
            roots.append(crossing)
        roots.extend(candidate_roots(y, -z, projection[1], low, high))
        roots.extend(candidate_roots(z, y, projection[2], low, high))
    hits = []
    for first,last in pairwise(sorted(set(roots))):
        if last-first < 1e-12:
            continue
        middle = (first+last)/2
        sample = pose(point,middle,pivot)
        if all(a < b < c for a,b,c in zip(lower,sample,upper,strict=True)):
            hits.append({"open_angle_interval_degrees":[math.degrees(first),math.degrees(last)],
                         "witness_angle_degrees":math.degrees(middle), "A":sample,"B":point_b(sample)})
    extrema = [low,high]
    extrema.extend(candidate_roots(-z,-y,0,low,high))
    extrema.extend(candidate_roots(y,-z,0,low,high))
    return hits,[pose(point, angle,pivot) for angle in extrema]


def bounds(points):
    return [[min(v),max(v)] for v in zip(*points,strict=True)]


def projected_sweep(points, axis, low, high, pivot):
    extrema = []
    for point in points:
        _, y, z = sub(point, pivot)
        cosine = axis[1]*y + axis[2]*z
        sine = -axis[1]*z + axis[2]*y
        angles = [low, high, *candidate_roots(sine,-cosine,-axis[0]*BAR_RATE,low,high)]
        extrema.extend(dot(axis,pose(point,angle,pivot)) for angle in angles)
    return min(extrema),max(extrema)


def verify_clear_cells(rows,pivot,low,high,stock):
    """Certify separation of each chord-cell convex envelope or report unresolved cells."""
    world_axes = [[1,0,0],[0,1,0],[0,0,1]]
    box = list(product(*zip(*stock,strict=True)))

    def separate(native, first,last, depth):
        middle = (first+last)/2
        current = [pose(p,middle,pivot) for p in native]
        edges = [sub(b,a) for a,b in combinations(current,2)]
        normals = (cross(sub(b,a),sub(c,a)) for a,b,c in combinations(current,3))
        candidates = [*world_axes,*normals,*(cross(edge,axis) for edge in edges for axis in world_axes)]
        for raw in candidates:
            if math.hypot(*raw)<TOLERANCE:
                continue
            axis = unit(raw)
            cuts = [dot(axis,p) for p in box]
            current_cuts = [dot(axis,p) for p in current]
            if max(current_cuts)>=min(cuts) and min(current_cuts)<=max(cuts):
                continue
            swept_low,swept_high = projected_sweep(native,axis,first,last,pivot)
            gap = max(min(cuts)-swept_high,swept_low-max(cuts))
            if gap>TOLERANCE:
                return gap
        if depth==0:
            return None
        left=separate(native,first,middle,depth-1)
        right=separate(native,middle,last,depth-1)
        return min(left,right) if left is not None and right is not None else None

    results=[]
    for first,last in pairwise(rows):
        corners=first["vertices"]+last["vertices"]
        gap=separate(corners,low,high,5)
        results.append({"span":[first["id"],last["id"]],"certified_projection_margin":gap})
    return results


def assembly_report(witness, packets):
    assembly=witness["assembly"]
    rows=assembly["ribbon"]
    a_sections=packets["A"]["ribbon"]["sections"]
    b_sections=packets["B"]["ribbon"]["sections"]
    assert len(rows)==len(a_sections)==len(b_sections)==49
    assert packets["A"]["ribbon"]["side_order"] == {"outside":[0,1,2,3],"inside":[3,2,1,0]}
    sections=[]
    for row,sa,sb in zip(rows,a_sections,b_sections,strict=True):
        corners=row["vertices"]
        width=sub(corners[1],corners[0])
        thickness=sub(corners[3],corners[0])
        assert near(corners[2],add(corners[0],add(width,thickness)))
        assert abs(math.hypot(*width)-.12)<TOLERANCE
        assert abs(math.hypot(*thickness)-.02)<TOLERANCE
        assert abs(dot(width,thickness))<TOLERANCE
        assert row["id"]==sa["id"]==sb["id"]
        assert near(row["point"],sa["center"]) and near(from_b(sb["center"]),row["point"])
        assert all(near(point_b(c),b) and near(from_b(b),a) for c,a,b in zip(corners,sa["vertices"],sb["vertices"],strict=True))
        assert all(near(point_b(a),b) for a,b in zip(sa["open_strip"]["vertices"],sb["open_strip"]["vertices"],strict=True))
        normal=sa["open_strip"]["normal"]
        assert near(vector_b(normal),sb["open_strip"]["normal"])
        assert near(scale(normal,-1),sa["open_strip"]["inverse_normal"])
        outside=sa["open_strip"]["vertices"]
        inside=list(reversed(outside))
        assert inside==[outside[j] for j in (3,2,1,0)]
        # The native inside face uses the identical vertices and an opposite normal.
        # Test the opposite triangle directly, because some ruled quads do not lie in one plane.
        reversed_winding=unit(cross(sub(outside[3],outside[0]),sub(outside[1],outside[0])))
        assert near(reversed_winding,scale(normal,-1))
        sections.append({"id":row["id"],"A":corners,"B":sb["vertices"],"center":row["point"],
                         "width":math.hypot(*width),"thickness":math.hypot(*thickness),
                         "section_normal_A":row["normal"],"section_normal_B":vector_b(row["normal"]),
                         "strip_addresses":sa["open_strip"]["along"],"strip_outside_A":outside,
                         "strip_inside_A":inside,"strip_normal_A":normal,"strip_inverse_normal_A":scale(normal,-1),
                         "axial_Z_projection":max(p[2] for p in corners)-min(p[2] for p in corners)})
    reverse_centers=[from_b(s["center"]) for s in reversed(b_sections)]
    assert all(near(a,b["point"]) for a,b in zip(reverse_centers,reversed(rows),strict=True))
    developed=sum(math.dist(a["point"],b["point"]) for a,b in pairwise(rows))
    assert abs(developed-assembly["mappedLength"])<TOLERANCE

    monitor=([1.8,1.5,-1.01],[4.2,3.3,-.99])
    glass=([2.2,1.75,-1.034],[3.8,3.05,-1.025])
    diagnostics = {}
    for pivot_name,pivot in (("prepared_lower_Bar_K",BAR_PIVOT),("transplanted_Monitor_center_W",CENTER)):
        branches = {}
        for label,low,high in (("negative",math.radians(-9),0),("positive",0,math.radians(9))):
            hits = {}
            envelope = []
            for name,(lower,upper) in (("Monitor",monitor),("Glass",glass)):
                contacts = []
                for row in rows:
                    for index,p in enumerate(row["vertices"]):
                        portions,extrema = vertex_sweep(p,low,high,lower,upper,pivot)
                        if name=="Monitor":
                            envelope.extend(extrema)
                        for result in portions:
                            contacts.append({"section":row["id"],"vertex_index":index,**result})
                hits[name] = contacts
            cell_bounds = {}
            if not any(hits.values()):
                for name,stock in (("Monitor",monitor),("Glass",glass)):
                    cell_bounds[name] = verify_clear_cells(rows,pivot,low,high,stock)
            branches[label] = {"convex_cell_separation":cell_bounds,"angles":[math.degrees(low),math.degrees(high)],
                "pivot_A":pivot,"pivot_B":point_b(pivot),"occupied_envelope_A":bounds(envelope),
                "occupied_envelope_B":bounds([point_b(p) for p in envelope]),"strict_vertex_stock_intersections":hits,
                "disposition":"strict comparison intrusion" if any(hits.values()) else "see chord-cell projection certificates and unresolved spans"}
        diagnostics[pivot_name] = branches
    assert all(branch["strict_vertex_stock_intersections"]["Monitor"] for branch in diagnostics["transplanted_Monitor_center_W"].values())
    return {"source":WITNESS+"#/assembly/ribbon","sections":sections,"ordered_sections":len(rows),
            "spans":len(rows)-1,"B_first_reverse_A_centers":reverse_centers,
            "developed_mapped_length":developed,"native_reference_prefix_length":assembly["nativePrefixLength"],
            "legacy_corridor_sweep":assembly["swept"],"legacy_trial_transitions":assembly["transitions"],
            "native_A_envelope":bounds([p for row in rows for p in row["vertices"]]),
            "maximum_Z_projected_assembly_span":max(s["axial_Z_projection"] for s in sections),
            "bar_motion_diagnostic":diagnostics,
            "qualification":"The filed whole assembly was compared under an assumed common rigid Bar motion. Interior vertex witnesses suffice for refusal; no mounting or receiving assignment is asserted."}


def historical_cut(left,right):
    past=load(HISTORICAL)["acquired"]
    corners=past["seventh"]["carried_corners"]
    origin=[sum(values)/4 for values in zip(*corners,strict=True)]
    u=unit(sub(corners[1],corners[0]))
    v=unit(sub(corners[3],corners[0]))
    normal=unit(cross(u,v))
    uv=[(dot(sub(p,origin),u),dot(sub(p,origin),v)) for p in corners]
    limits=bounds(uv)
    cuts={}
    for label,a,b in (("XT_to_YT",left,right),("YT_to_XT",right,left),
                      ("center_to_YT",CENTER,right),("center_to_XT",CENTER,left)):
        d=sub(b,a)
        sigma=dot(d,normal)
        parameter=dot(sub(origin,a),normal)/sigma
        hit=add(a,scale(d,parameter))
        values=[dot(sub(hit,origin),axis) for axis in (u,v)]
        margin=min(min(value-lo,hi-value) for value,(lo,hi) in zip(values,limits,strict=True))
        cuts[label]={"t":parameter,"A":hit,"B":point_b(hit),"margin":margin,"signed_incidence":sigma,
                     "inside_Monitor_stock":all(lo<value<hi for value,(lo,hi) in zip(hit,((1.8,4.2),(1.5,3.3),(-1.01,-.99)),strict=True))}
    assert abs(cuts["XT_to_YT"]["t"]+cuts["YT_to_XT"]["t"]-1)<TOLERANCE
    assert near(cuts["XT_to_YT"]["A"],from_b(cuts["YT_to_XT"]["B"]))
    assert cuts["center_to_YT"]["margin"]>0 and cuts["center_to_YT"]["inside_Monitor_stock"]
    assert cuts["center_to_XT"]["t"]<0
    binding=past["binding"]
    return {"source":HISTORICAL,"TURN":binding["turn"],"bearing":binding["bearing"],
            "source_address":binding["address"],"pocketing":binding["pocketing"],
            "A_corners":corners,"B_corners":list(map(point_b,corners)),"A_origin":origin,
            "cuts":cuts,"same_current_occurrence":None}

def evaluate(native, registration, witness):
    assert native["build"] == BUILD and native["exact_akimbo_packets_match_sealed_export"]
    assert native["current_turn"]==0
    left,right=registration["seam"]
    bar_left,bar_right=native["native_seam"]
    assert near(scale(add(bar_left,bar_right),.5),BAR_PIVOT)
    assert near(sub(CENTER,BAR_PIVOT),[0,1.3,0])
    assert near(sub(right,left),sub(bar_right,bar_left))
    assert near(scale(add(left,right),.5),CENTER)
    ordered=[left,CENTER,right]
    reverse_a=[from_b(point_b(p)) for p in reversed(ordered)]
    assert all(near(a,b) for a,b in zip(reverse_a,reversed(ordered),strict=True))
    radius=math.dist(CENTER,right)
    assert abs(radius-2)<TOLERANCE and abs(math.dist(left,right)-4)<TOLERANCE
    assert not near(add(CENTER,[4,0,0]),right)
    monitor_half=(4.2-1.8)/2
    rotary=[]
    for index,row in zip((-1,1),(native["directed_stations"]["left"],native["directed_stations"]["right"]),strict=True):
        angle=math.radians(9*index)
        assert abs(row["fold"]-9*index)<TOLERANCE
        assert near(row["grip"],pose(BAR_PIVOT,angle))
        points=[bar_left,bar_right,native["face"][0]]
        assert all(near(pose(a,angle),b) for a,b in zip(points,row["points"],strict=True))
        assert all(near(a,b) for a,b in zip(points,row["inverse"],strict=True))
        rotated=[pose(p,angle) for p in [bar_left,BAR_PIVOT,bar_right]]
        assert abs(math.dist(rotated[1],rotated[2])-2)<TOLERANCE
        rotary.append({"station":index,"degrees":row["fold"],"A":rotated,"B":list(map(point_b,rotated)),
                       "B_inverse_A":row["inverse"],"held_reference":[bar_left,BAR_PIVOT,bar_right]})
    rgba=assembly_report(witness,native["chart_packets"])
    stock=native["chart_packets"]["A"]["stock"]
    assert stock["open_axial"]==.015 and abs(native["route_thickness"]-.04)<TOLERANCE
    opposed=native["bar_cases"][-2:]
    assert opposed[0]["registration"]["common"]==opposed[1]["registration"]["common"]==0
    assert opposed[0]["registration"]["differential"]==-opposed[1]["registration"]["differential"]
    for case in native["bar_cases"]:
        r=case["registration"]
        assert r["width"] is None and r["station_arrival"] is None and r["residual"]<TOLERANCE
        assert (r["cuts"] is not None)==(case["stations"][0]==case["stations"][1])
    return {"build":BUILD,"source_akimbo_packets_match":["A","B"],"turn":0,
            "historical_SEVENTH_cut":historical_cut(left,right),
            "seam":{"registered_A":ordered,"registered_B":list(map(point_b,ordered)),
                "B_first_recovery_of_right_to_left":reverse_a,"plus_and_minus_radius_A":[[2,0,0],[-2,0,0]],
                "diameter":4,"radius":radius,"diameter_as_radius_A_wrong_target":[7,2.4,-1],
                "diameter_as_radius_B_wrong_target":[10,4.02,-2],"overshoot":2,
                "Monitor_width":2*monitor_half,"reference_overhang_each_side":radius-monitor_half,
                "projected_HERE_offset_from_Ground_A":sub(CENTER,[3,0,-3]),
                "offset_from_seated_eye_A":sub(CENTER,[3,1.63,-3]),
                "offset_from_constitutional_HERE_A":sub(CENTER,[3,1.75,-2.0875])},
            "prepared_bar_station_trials":rotary,"paired_bar_differential_controls":native["bar_cases"],
            "prepared_bar_pivot_A":BAR_PIVOT,"prepared_bar_pivot_B":point_b(BAR_PIVOT),
            "bar_pivot_to_Monitor_center_A":sub(CENTER,BAR_PIVOT),
            "table_reference":native["table"],"assembly_Ribbon":rgba,
            "route_stock":{"gap":.015,"route_Ribbon_normal_thickness":.04,"route_Ribbon_shortfall":.025,
                "assembly_thickness_margin_if_normal_aligned_to_gap":.015-.02,
                "separate_center_cube_edge":.04,"glass_thickness":.009,"Monitor_thickness":.02,"Table_thickness":.04,
                "filed_controls":stock},
            "groundward_comparison":{"old_placed_radius":1.5,"transverse_radius":2.0,
                "cardinal_gap_in_old_plan_check":0.,"diagonal_gap_in_old_plan_check":2*(math.sqrt(2)-1),
                "native_height_change_on_plan_repeat":-1.},
            "source_offices":{"same_occurrence_SEVENTH_material_binding":None,"two_radii_to_material_faces_binding":None,
                "installed_rotary_axis_and_contact":None,"double_material_furnishing":None,
                "prepared_cloth":native["chart_packets"]["A"]["cloth"]}}


def load(path):
    return json.loads(Path(path).read_text())


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("native")
    parser.add_argument("output",type=Path)
    args=parser.parse_args()
    report=evaluate(load(args.native),load("priv/grounding/nineteenth-registration.json"),load(WITNESS))
    args.output.write_text(json.dumps(report,sort_keys=True,ensure_ascii=False,indent=1)+"\n")
    print("Verified signed radius, 49 ordered sections, 48 spans, finite Monitor refusals for transplanted center and prepared inverses.")


if __name__=="__main__":
    main()
