"""Recompute signed archived arms and independent current read-only controls."""
import json
import math
from pathlib import Path
import subprocess
import sys

import numpy as np

BODY = "e4131b805e4a64642c4e7734697cf418113f96ee"
PATH = "docs/architecture/inspectioning/machine-atlas/third/human/body-witness.json"
Q = np.array([[1,0,0],[0,0,1],[0,-1,0]])
SHIFT = np.array([3,5.02,.4])


def unit(vector):
    return vector / np.linalg.norm(vector)


def plane_test(corners, start, aim):
    points = np.array(corners)
    begin, e, _, n = points
    direction = aim - start
    matrix = np.column_stack((e-begin,n-begin,-direction))
    u,v,t = np.linalg.solve(matrix,start-begin)
    return dict(parameter=float(t),uv=[float(u),float(v)],
                forward_inside=bool(t>=0 and 0<=u<=1 and 0<=v<=1))


def bilateral(checkout, plane, target):
    source = json.loads(subprocess.check_output(["git","-C",checkout,"show",f"{BODY}:{PATH}"]))
    points=source["landmarks"]
    names={"L":"archived left","R":"archived right"}
    eye=np.array([4.584612031,1.63,-1.703499248])
    light=np.array([4.766750718,2.215672371,-.968804314])
    handles=[eye+(light-eye)*fraction for fraction in (.25,.75)]
    assert math.isclose(np.linalg.norm(handles[1]-handles[0]),.478529851,abs_tol=1e-8)
    result=[]
    for side in ("L","R"):
        native=np.array([points[side+item] for item in ("shoulder","elbow","wrist","fingers")])
        reciprocal=native@Q.T+SHIFT
        assert np.allclose((reciprocal-SHIFT)@Q,native)
        archive_view=np.array([source["reciprocalLandmarks"][side+item] for item in ("shoulder","elbow","wrist","fingers")])
        assert not np.allclose(archive_view,reciprocal)
        lengths=np.linalg.norm(np.diff(native,axis=0),axis=1)
        assert abs(lengths.sum()-.583) < .001
        shoulder,_,wrist,tip=native
        distances=[float(np.linalg.norm(point-shoulder)) for point in handles]
        assert min(distances)>.583
        reach=float(np.linalg.norm(target-shoulder))
        assert reach>.583
        cmp_a=plane_test(plane,wrist,tip)
        cmp_b=plane_test(np.array(plane)@Q.T+SHIFT,wrist@Q.T+SHIFT,tip@Q.T+SHIFT)
        assert np.allclose(cmp_a["uv"],cmp_b["uv"]) and math.isclose(cmp_a["parameter"],cmp_b["parameter"])
        aim_a=unit(target-tip)
        aim_b=Q@aim_a
        assert np.allclose(Q.T@aim_b,aim_a)
        result.append(dict(role=names[side], A=native.tolist(), B=reciprocal.tolist(),
            historic_comparison=archive_view.tolist(), link_lengths=lengths.tolist(), grip_distances=distances,
            outer_reach=.583, target_distance=reach, target_excess=reach-.583,
            aggregate_axis=unit(tip-wrist).tolist(), detached_common_target_direction_A=aim_a.tolist(),
            detached_common_target_direction_B=aim_b.tolist(), aggregate_ray_test=cmp_a,
            index_origin=None, physical_pivot=None, measured_finger_axis=None))
    assert not np.allclose(result[0]["detached_common_target_direction_A"],result[1]["detached_common_target_direction_A"])
    return result


def current(raw):
    summaries=[]
    for owner in raw["owners"]:
        signed=owner["tamp"]
        for chart in ("A","B"):
            start,stop=signed[chart]
            assert start["held_here"]==stop["held_here"] and stop["joint"] is None
            assert math.isclose(np.linalg.norm(np.array(stop["center"])-start["center"]),1.0)
        a0,a1=signed["A"]
        b0,b1=signed["B"]
        assert np.allclose(np.array(a0["center"])@Q.T+SHIFT,b0["center"])
        assert np.allclose(np.array(a1["center"])@Q.T+SHIFT,b1["center"])
        point_a=(np.array(a0["center"])+a1["center"])/2
        point_b=(np.array(b0["center"])+b1["center"])/2
        assert np.allclose((point_b-SHIFT)@Q,point_a)
        assert math.isclose(np.linalg.norm(point_a-a0["center"]),.5)
        assert math.isclose(np.linalg.norm(point_a-a1["center"]),.5)
        pairs=[]
        for offset,chart in [(0,"B"),(7,"A")]:
            trials=owner["pairs"][offset:offset+7]
            neutral=np.array(trials[0]["corners"])
            changes=[]
            for trial in trials:
                changed=[i for i,(p,q) in enumerate(zip(neutral,trial["corners"],strict=True))
                         if not np.allclose(p,q)]
                changes.append(dict(common=trial["common"],differential=trial["differential"],changed_corners=changed))
            assert changes[1]["changed_corners"]==[0,3] and changes[2]["changed_corners"]==[1,2]
            assert changes[0]["changed_corners"]==changes[-1]["changed_corners"]==[]
            pairs.append(dict(chart=chart,trials=changes))
        receiver_a,receiver_b=owner["current_receiver_a"],owner["current_receiver_b"]
        assert np.allclose(np.array(receiver_a["center"])@Q.T+SHIFT,receiver_b["center"])
        assert np.allclose(Q@receiver_a["normal"],receiver_b["normal"])
        summaries.append(dict(owner=owner["owner"],turn=owner["turn"],authored_graphemes=owner["authored_graphemes"],
            exact_literal_E_occurs=owner["ordinary_e_present"],e14_geometry=None,current_receiver_a=receiver_a,
            current_receiver_b=receiver_b, stop=owner["stop"],horn_refusal=owner["horn_refusal"],
            tamp=signed, half_allocation=dict(A=point_a.tolist(),B=point_b.tolist()),edge_controls=pairs))
    first,second=(row["current_receiver_a"] for row in summaries)
    assert np.allclose(first["center"],second["center"]) and np.allclose(first["normal"],second["normal"])
    return summaries


def figure_comparisons(raw, last):
    neutral, raised = [[np.array(t["points"]) for t in pair] for pair in raw["triangles"]]
    assert np.array_equal(neutral[1], raised[1])
    assert np.array_equal(neutral[0][[0,2,3]], raised[0][[0,2,3]])
    sides = np.linalg.norm(np.diff(neutral[0], axis=0), axis=1)
    assert np.allclose(sides,np.linalg.norm(np.diff(raised[0], axis=0),axis=1))
    assert math.isclose(sides[1],6.0)
    assert math.isclose(sides[2],6*math.sqrt(2))
    pivot = neutral[0][0]
    axis = unit(neutral[0][2]-pivot)
    backward = raised[0]-pivot
    inverse = pivot + np.cross(axis,backward) + np.outer(backward@axis,axis)
    residual = float(np.linalg.norm(inverse-neutral[0],axis=1).max())
    assert residual<1e-10
    # Boundary perturbation in the actual native TAMP face. This is a geometric
    # edge test, independent of a planted COB or the unbound E path.
    corners=np.array(last["boundary"])
    edge=(corners[2]+corners[3])/2
    out=unit(edge-corners.mean(axis=0))
    normal=unit(np.cross(corners[1]-corners[0], corners[3]-corners[0]))
    along=[]
    for displacement in (-.001,0,.001):
        point=edge+displacement*out
        cut=plane_test(corners,point+normal,point)
        along.append(dict(displacement=displacement,point=point.tolist(),cut=cut))
    assert along[0]["cut"]["forward_inside"] and not along[2]["cut"]["forward_inside"]
    assert np.allclose(along[1]["cut"]["uv"], [.5,1])
    return dict(drawbridge=dict(ordered_diagonal=math.sqrt(72), edges=sides.tolist(),
        retained_triangle_exact=True, raised_source_separate=True, inverse_residual=residual), ledge=along)


if __name__ == "__main__":
    raw=json.loads(Path(sys.argv[1]).read_text())
    rows=current(raw)
    last=rows[0]["tamp"]["A"][1]
    print(json.dumps(dict(build=raw["build"], exact_rows=raw["exact_rows"], owners=rows,
        bilateral=bilateral(sys.argv[2],last["boundary"],np.array(last["center"])),
        comparisons=figure_comparisons(raw,last), separate_owner_same_display_plane=True),indent=2))
