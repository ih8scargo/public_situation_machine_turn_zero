"""Compute the inherited elevation, independent transverse/roll controls, and named throat bounds."""
import json
from math import atan2, cos, degrees, hypot, sin, sqrt
from pathlib import Path

d = Path(__file__).resolve().parent
root = d.parent.parent
native = json.loads((d / "native.json").read_text())
terminal = json.loads((root / "terminal-tunnel/recovery.json").read_text())
prior = json.loads((d.parent / "geometry.json").read_text())
stage = json.loads((root / "view-b-remainders/staging.json").read_text())


def add(a, b):
    return [x + y for x, y in zip(a, b, strict=True)]


def mul(a, s):
    return [x * s for x in a]


def sub(a, b):
    return add(a, mul(b, -1))


def dot(a, b):
    return sum(x * y for x, y in zip(a, b, strict=True))


def cross(a, b):
    x, y, z = a
    l, m, n = b
    return [y*n-z*m, z*l-x*n, x*m-y*l]


def unit(a):
    return mul(a, 1 / hypot(*a))


def b_point(a):
    x, y, z = a
    return [x+3, z+5.02, .4-y]


def b_vector(a):
    x, y, z = a
    return [x, z, -y]


def angles_and_vectors(origin, target, up):
    displacement = sub(target, origin)
    rise = dot(displacement, up)
    run = hypot(*sub(displacement, mul(up, rise)))
    return {"origin": origin, "target": target, "displacement": displacement, "unit": unit(displacement),
            "up": up, "rise": rise, "run": run, "length": hypot(*displacement),
            "elevation": degrees(atan2(rise, run))}


start, end = native["body"]["endpoints"]
a = angles_and_vectors(start, end, [0,1,0])
b = angles_and_vectors(b_point(start), b_point(end), [0,0,-1])
assert abs(a["elevation"] - b["elevation"]) < 1e-12
assert sum(abs(x-y) for x,y in zip(b["unit"],b_vector(a["unit"]))) < 1e-12
ref45 = [end[0], start[1] + a["run"], end[2]]
a45 = angles_and_vectors(start, ref45, [0,1,0])
b45 = angles_and_vectors(b_point(start), b_point(ref45), [0,0,-1])
assert abs(a45["elevation"]-45.0) < 1e-12
transverse = unit([-1,1,0])
third = cross(a["unit"], transverse)
assert abs(dot(a["unit"], transverse)) < 1e-12
assert abs(dot(a45["unit"], transverse) - .1464466094067262) < 1e-12

seventh = native["seventh"]["A"]["bar"]["points"]
receiving = seventh[-1]
baseline = sub(receiving,start)
axial = dot(baseline,a["unit"])
off_axis = hypot(*sub(baseline,mul(a["unit"],axial)))
assert abs(hypot(*sub(b_point(receiving), add(b_point(start), mul(b["unit"],axial)))) - off_axis) < 1e-12

wall = terminal["tunnel"]["wall"]["pinned"]
n = wall["basis"]["a"][-1]
o = wall["origin"]["a"]
t = dot(sub(o,start),n) / dot(a["unit"],n)
hit = add(start,mul(a["unit"],t))
t_b = dot(sub(b_point(o),b_point(start)),b_vector(n)) / dot(b["unit"],b_vector(n))
assert abs(t - t_b) < 1e-12
u,v,w = [dot(sub(hit,o),axis) for axis in wall["basis"]["a"]]
radius = hypot(.06,.04)
angle = atan2(.06,.04)
minimum = .07 - abs(-.06*sin(angle)-.04*cos(angle))
assert abs(minimum-(.07-radius)) < 1e-12 and minimum < 0
throat_center = [3.60,5.02,-4.2]
body_at_r80 = add(start,mul(a["unit"],(throat_center[0]-start[0])/a["unit"][0]))
assert abs(body_at_r80[1]-throat_center[1]) > .07
r58 = hypot(.06,.01)
assert .07 - r58 > 0
print(json.dumps({
  "body_elevation":{"a":a,"b":b,"matched_horizontal_45_a":a45,"matched_horizontal_45_b":b45,
    "pitch_change_degrees":a["elevation"]-45, "signed_height_difference_at_equal_run":end[1]-ref45[1],
    "rotation_axis":{"a":unit([1,0,-1]),"b":b_vector(unit([1,0,-1]))}},
  "seventh_order": {"source":native["seventh"]["A"]["bar"]["source"],"centers_a":seventh,
    "centers_b":native["seventh"]["B"]["bar"]["points"],"terminal_comparative_receiver_a":receiving,
    "receiver_body_axis_parameter":axial,"receiver_perpendicular_miss":off_axis,
    "developed_minus_chord":native["seventh"]["A"]["remainder"],
    "native_carrier":native["carrier"],
    "seated_hinge_a":stage["seatedHinge"]["A"],
    "seated_hinge_b":stage["seatedHinge"]["B"]},
  "pinned_wall_body_control":{"a":hit,"b":b_point(hit),"t_a":t,"t_b":t_b,
    "local_ordinates":[u,v,w],"forward_interior":t>0 and max(abs(u),abs(v))<2},
  "slice":{"transverse_a":transverse,"transverse_b":b_vector(transverse),
    "transverse_dot_resolved_tangent":dot(a["unit"],transverse),
    "transverse_dot_unresolved_45":dot(a45["unit"],transverse),
    "signed_section_start_a":[transverse,third],"signed_section_end_a":[mul(transverse,-1),mul(third,-1)],
    "signed_section_start_b":[b_vector(transverse),b_vector(third)],
    "signed_section_end_b":[b_vector(mul(transverse,-1)),b_vector(mul(third,-1))],
    "offset_toward_three":terminal["tunnel"]["proposed_offset"]["extent"],
    "prior_pinned_face_135":prior["opening_slice_comparison"]["finite_pinned_plane_center"]},
  "throat_controls":{"opening":[.18,.14,.04],"reservation":[.12,.08,.02],"aligned_edge_margin":.03,
    "r80_center_a":throat_center,"r80_center_b":b_point(throat_center),"r80_axis_a":[1,0,0],
    "r80_x_interval":[3.58,3.62],"body_ray_at_r80_center_plane":body_at_r80,
    "triangle_in_place_roll_control_degrees":degrees(angle),"triangle_in_place_roll_margin":minimum,
    "centered_r58_stock":[.12,.02], "centered_r58_analytic_roll_clearance":.07-r58,
    "scope":"Comparable dimensions only; the installed current terminal transform and sweep path require the exact acceptance address."}
},indent=2))
