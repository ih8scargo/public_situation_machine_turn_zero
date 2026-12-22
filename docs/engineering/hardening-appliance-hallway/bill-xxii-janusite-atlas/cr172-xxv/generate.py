"""Generate CR-172 reciprocal PRETEND plates."""
from hashlib import sha256
from html import escape
from math import atan, atan2, cos, degrees, dist, pi, sin, sqrt
from pathlib import Path
from fractions import Fraction
import json
import subprocess

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[4]
BASE = "621953e4adc7a9d8f26f24c6fc0bf655521ef706"
URL = "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/"
SOURCES = {}


def read(commit, path):
    data = subprocess.check_output(["git", "show", f"{commit}:{path}"], cwd=ROOT)
    SOURCES[path] = dict(url=f"{URL}{commit}/{path}", sha256=sha256(data).hexdigest())
    return data


def archive(name):
    return json.loads(read(BASE, (HERE.parent / name).relative_to(ROOT).as_posix()))


def sub(a, b):
    return [x-y for x, y in zip(a, b)]


def plus(a, b, scale=1):
    return [x + scale*y for x, y in zip(a, b)]


def dot(a, b):
    return sum(x*y for x, y in zip(a, b))


def cross(a, b):
    x, y, z = a
    X, Y, Z = b
    return [y*Z-z*Y, z*X-x*Z, x*Y-y*X]


def length(a):
    return sqrt(dot(a, a))


def unit(a):
    return [x / length(a) for x in a]


def chart(p):
    x, y, z = p
    return [x+3, z+5.02, .4-y]


def inverse(p):
    x, y, z = p
    return [x-3, .4-z, y-5.02]


def bary(p, corners):
    a, b, _, d = corners
    u, v = sub(b, a), sub(d, a)
    diff = sub(p, a)
    return [dot(diff, axis)/dot(axis, axis) for axis in (u,v)]


def cut(ray, corners):
    a, b = ray
    u, v = sub(corners[1], corners[0]), sub(corners[3], corners[0])
    normal = unit(cross(u, v))
    direction = sub(b, a)
    signed = dot(direction, normal)
    if abs(signed) < 1e-12:
        return None
    t = dot(sub(corners[0], a), normal)/signed
    point = plus(a, direction, t)
    uv = bary(point, corners)
    margins = [min(value, 1-value)*length(axis) for value, axis in zip(uv, (u,v))]
    return dict(t=t, point=point, uv=uv, edge_margin=min(margins), finite_face=min(margins)>=-1e-12,
                finite_segment=0<=t<=1, incidence=signed, normal=normal)


def trace(points, color, dashed=False):
    return points, color, dashed


def loop(points, color, dashed=False):
    return trace(points+points[:1], color, dashed)


def side(p):
    return p[2],p[1]


def front(p):
    return p[0],p[1]


def plan(p):
    return p[0],-p[2]


def projected_b(p):
    return -p[0],-p[2]


PALETTE = {"ink": "#173849", "teal": "#14605e", "violet": "#534393",
           "red": "#a33e21", "quiet": "#52616d"}


class Sheet:
    def __init__(self, number, title, subtitle):
        self.title = title
        self.parts = []
        self.text(17, 28, f"CR-172  /  XXV-{number}  ·  ROUND ONE", 14, "teal", 700)
        self.text(17, 60, title, 24, "ink", 700)
        self.text(17, 84, subtitle, 14)
        self.y = 101

    def text(self, x, y, value, size=14, color="ink", weight=400):
        self.parts.append(f'<text x="{x:.2f}" y="{y:.2f}" font-size="{size}" font-weight="{weight}" '
                          f'fill="{PALETTE[color]}">{escape(value)}</text>')

    def note(self, title, lines):
        self.text(17, self.y + 20, title, 16, "teal", 700)
        for i, line in enumerate(lines):
            self.text(17, self.y + 42 + i * 20, line)
        self.y += 57 + 20 * len(lines)

    def view(self, title, paths, project, labels=(), height=193, fixed_bounds=None):
        self.parts.append(f'<rect x="12" y="{self.y}" width="336" height="{height}" rx="9" fill="#e9f0ef"/>')
        self.text(22, self.y + 21, title, 14, "teal", 700)
        bounds = fixed_bounds or [point for path, _, _ in paths for point in path]
        xs, ys = zip(*(project(point) for point in bounds))
        sx = max(xs) - min(xs)
        sy = max(ys) - min(ys)
        scale = min(278 / max(sx, .001), (height - 53) / max(sy, .001))
        center = (min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2

        def display(point):
            x, y = project(point)
            return 180 + (x - center[0]) * scale, self.y + (height + 24) / 2 - (y - center[1]) * scale

        for path, color, dotted in paths:
            coords = [display(point) for point in path]
            if len(coords) == 1:
                x, y = coords[0]
                self.parts.append(f'<circle cx="{x:.2f}" cy="{y:.2f}" r="3.2" fill="{PALETTE[color]}"/>')
                continue
            points = " ".join(f"{x:.2f},{y:.2f}" for x, y in coords)
            dash = ' stroke-dasharray="4 3"' if dotted else ""
            self.parts.append(f'<polyline points="{points}" fill="none" stroke="{PALETTE[color]}" '
                              f'stroke-width="1.8" stroke-linejoin="round"{dash}/>')
        for label, point, dx, dy in labels:
            x, y = display(point)
            self.text(x + dx, y + dy, label, 12, "ink", 700)
        self.y += height + 12

    def save(self, name):
        content = "\n".join(self.parts)
        (HERE / name).write_text(
            f'<svg xmlns="http://www.w3.org/2000/svg" width="360" height="{self.y}" '
            f'viewBox="0 0 360 {self.y}" role="img" aria-labelledby="title">\n'
            f'<title id="title">{escape(self.title)}</title>\n'
            f'<rect width="360" height="{self.y}" fill="#fbfaf3"/>\n'
            f'<g font-family="system-ui, sans-serif">\n{content}\n</g>\n</svg>\n'
        )


def read_json(commit,path):
    return json.loads(read(commit,path))




def vec_b(v):
    x,y,z=v
    return [x,z,-y]


def length_of(points):
    return sum(dist(a,b) for a,b in zip(points,points[1:]))


def local(point, origin, axes):
    return [dot(sub(point,origin),axis) for axis in axes]


def restore(values, origin, axes):
    return [value+sum(v*a[i] for v,a in zip(values,axes)) for i,value in enumerate(origin)]


def incl(u,v):
    return degrees(atan2(length(cross(u,v)),dot(u,v)))


def x_pivot(point, pivot, angle):
    x,y,z=sub(point,pivot)
    return plus(pivot,[x,y*cos(angle)-z*sin(angle),y*sin(angle)+z*cos(angle)])


def section(points):
    assert all(dist(inverse(chart(p)),p)<1e-12 for p in points)
    return dict(A=points,B=list(map(chart,points)),B_return=list(map(chart,points[::-1])))


atlas="docs/architecture/inspectioning/one-working-machine/"
round_one=atlas+"round-one/"
gobbs="4646a580d3a6ad52363013408d288a55070b9dd9"
tail_seal="382d981f923f7497448910d6b6b2bc39f69568c1"
read("b3aae50c18243f40fe0c070f74b9e5fd9c7ed219",
     "docs/correspondencing/conjoint-cr172-first-touch-two-halves-pretending-bar-re-stepping-2026-12-22.md")
read("b8ed21f791d584d15099ea02b07b6362765d2996",
     "docs/correspondencing/cr172-emergency-recovery-first-touch-monitor-offset-2026-12-22.md")
world = read_json(BASE, "docs/architecture/inspectioning/machine-atlas/source-world.json")
layering = read_json(BASE, "docs/architecture/inspectioning/machine-atlas/third/conjoint/layering-zero.json")
for path in ("assets/js/at-rest-aperture.js",
             "assets/js/at-rest-decoder.js",
             "lib/public_situation_machine_turn_zero/architecture/at_rest_storybooking.ex",
             "lib/public_situation_machine_turn_zero/architecture/seventh_staging.ex"):
    read(gobbs,path)
for path in ("docs/first-puffing-witness.md","docs/machine-instructionings/inaugural-approach-source.txt",
             "docs/workshop-seat-to-spiral-emergence.md"):
    read("c95077cff36dd7f2788ef89ba1037f25008d011e",path)
for name in ("footings-accretion-folding","lawful-acquisition"):
    read("03e356429609ce12a2f623da522b338eae709c64","docs/architecture/geometry/"+name+".md")
prior=archive("cr171-xxv/evidence.json")
halves=read_json(BASE,round_one+"half-tip-evidence.json")
forward=read_json(BASE,round_one+"cr171.json")
tail=read_json(tail_seal,atlas+"cr171-tail-b/evidence.json")
read(tail_seal,atlas+"cr171-tail-b/README.md")
read("f8499fd1d74852bbfcbb7f8b52b3836100c6cba0",
     "docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr171-working-appliance.md")
j06=archive("reciprocal-workshop/eighth-turn-j06-witness.json")["latestNativeVerification"]

Q=Fraction
W=[3,2.4,-1]
P=[3,1.10,-3.175]
G=[3,0,-3]
scale=Q("2.4")/(Q("2.4")-Q("1.10"))
controls={}
for name,dz in (("fixed",Q(0)),("toward_W",Q(1,120)),("away",Q(-1,120))):
    p=plus(P,[0,0,float(dz)])
    exact_z=Q("-1")+scale*(Q("-3.175")+dz-Q("-1"))
    point=[3,0,float(exact_z)]
    assert dist(plus(W,sub(p,W),float(scale)),point)<1e-12
    assert dist(plus(p,sub(W,p),float(1-scale)),point)<1e-12
    controls[name]=dict(course=section([W,p,point]),shift_P_z=str(dz),X_z=str(exact_z),
                        HERE_margin=str(exact_z+5),World_margin=str(exact_z+Q(11,2)),
                        Landinging_far_margin=str(exact_z+Q(9,2)))
assert controls["fixed"]["HERE_margin"]=="-1/65"
assert controls["toward_W"]["HERE_margin"]=="0"
assert controls["away"]["HERE_margin"]=="-2/65"
portion=[Q(1,2)-Q(1,65),Q(1,2)+Q(1,65)]
assert sum(portion)==1

g=prior["OAG"]
gauge_a=g["ray_A"]
ga,gb=gauge_a
gd=sub(gb,ga)
ts=sorted((z-ga[2])/gd[2] for z in (-3.40,-3.34))
block=[plus(ga,gd,t) for t in ts]
ray_shift=sub(block[1],block[0])
assert abs(length(ray_shift)-.066900188)<1e-9
assert all(dist(plus(gb,sub(ga,gb),1-t),p)<1e-12 for t,p in zip(ts,block))
u04=g["proxy_samples"]
assert [round(v["delta"],6) for v in u04]==[-.5,0,.5]

station=prior["stationing"]
nodes=station["endpoints_A"]
arc_length=sum(station["arc_steps"])
chord_length=length_of(nodes)
coil = next(piece for piece in layering["pieces"] if piece["id"]=="snail:coil")["paths"][0]
coil_arc=3*sqrt((1.5*2*pi/96)**2+(1/96)**2)
registries=[
    dict(source="fixed SIX associated cb:EIGHT-region-7",metric="radius-derived arc",length=arc_length),
    dict(source="fixed SIX associated cb:EIGHT-region-7",metric="sample chords",length=chord_length),
    dict(source="Layering ZERO snail:coil",metric="analytic three increments",length=coil_arc,
         chord_length=length_of(coil[24:28]),course=section(coil[24:28])),
    dict(source="assembly Ribbon",metric="PRINT comparison; underlying sampling still open",length=.306476164),
]
for row in registries:
    row["detached_scale_to_one"]=1/row["length"]
datum=forward["station"]["gauge"]
native_bar=tail["seventh"]["bar"]
native_seams=tail["seventh"]["sourceSeams"]
assert native_bar["approaching"]==native_bar["returning"][::-1]
assert native_seams["commonPoint"] is None

angle=atan(1/sqrt(2))-pi/4
low=[2.52,1.81,-3.49]
high=[2.52,2.03,-3.49]
cloth=[low,[3.48,1.81,-3.49],[3.48,2.03,-3.49],high]
folds={}
for name,pivot in (("lower held",low),("upper held",high)):
    rotated=[x_pivot(p,pivot,angle) for p in cloth]
    inverse_points=[x_pivot(p,pivot,-angle) for p in rotated]
    assert all(dist(p,q)<1e-12 for p,q in zip(cloth,inverse_points))
    folds[name]=dict(hinge=section([pivot,plus(pivot,[.96,0,0])]),
                     source=section(cloth),trial=section(rotated),
                     inverse=section(inverse_points),
                     max_displacement=max(dist(p,q) for p,q in zip(cloth,rotated)))
b_gap=j06["B_native_gap"]
assert abs(b_gap["depth"]+b_gap["distance"]-2)<1e-12
b_t=(b_gap["depth"]-2)/8
near_dot=2.583689934
perp=abs(b_t*near_dot)
corners_B=[[8.560557190,6.699123229,-.203911795],[11.093508351,3.603294032,-.203911795],
           [8.436165442,1.429104379,-2.256088205],[5.903214281,4.524933576,-2.256088205]]
face_a=list(map(inverse,corners_B))
b_closest=plus(plus(corners_B[0],sub(corners_B[1],corners_B[0]),.956708058),
               sub(corners_B[3],corners_B[0]),.256356229)

purchase=prior["purchase"]
row=purchase["rows"][0]
door=row["door_A"]
origin=[sum(p[i] for p in door)/4 for i in range(3)]
door_u=unit(sub(door[1],door[0]))
up=[0,1,0]
door_n=cross(door_u,up)
camera=plus(origin,door_n,-2)
# Detached pinhole with 90° vertical field and square viewport. Its optical right
# is the screen right viewed toward the positive Door normal.
right=cross(door_n,up)
directions={}
for name,ndc in (("center",[0,0]),("touch_trial",[.16,-.10]),
                 ("opposite",[-.16,.10]),("far_edge",[.80,0])):
    direction=unit(plus(plus(door_n,right,ndc[0]),up,ndc[1]))
    path=[camera,plus(camera,direction,3)]
    a=cut(path,door)
    b=cut(list(map(chart,path)),list(map(chart,door)))
    assert dist(a["point"],inverse(b["point"]))<1e-12
    reverse=cut(path[::-1],door)
    assert abs(reverse["t"]+a["t"]-1)<1e-12
    signed=degrees(atan2(dot(direction,right),dot(direction,door_n)))
    directions[name]=dict(ndc=ndc,css_360_square=[180*(1+ndc[0]),180*(1-ndc[1])],
                          origin_A=camera,origin_B=chart(camera),
                          unit_A=direction,unit_B=vec_b(direction),
                          signed_plan_angle=signed,incidence_from_positive_normal=incl(direction,door_n),
                          A=a,B=b,reverse_A=reverse)
assert directions["touch_trial"]["A"]["finite_face"]
assert not directions["far_edge"]["A"]["finite_face"]

point=purchase["C_A"]
door_axes=[door_u,up,door_n]
resolved=local(point,origin,door_axes)
assert dist(restore(resolved,origin,door_axes),point)<1e-12
post_foot=purchase["F_A"]
assert abs(local(post_foot,origin,door_axes)[2])<1e-12
wrong=next(r for r in purchase["rows"] if r["id"]=="ROOMING/06")
wrong_face=wrong["door_A"]
wrong_origin=[sum(p[i] for p in wrong_face)/4 for i in range(3)]
wrong_u=unit(sub(wrong_face[1],wrong_face[0]))
wrong_axes=[wrong_u,up,cross(wrong_u,up)]
wrong_point=restore(resolved,wrong_origin,wrong_axes)
new_ray=[point,plus(point,door_n,1)]
assert dist(restore(local(new_ray[1],origin,door_axes),origin,door_axes),new_ray[1])<1e-12

def stock_face(part):
    (x0,y0,z0),(x1,y1,_) = world["stock"][part]["bounds"]
    return [[x0,y0,z0],[x1,y0,z0],[x1,y1,z0],[x0,y1,z0]]


def offset_camera(camera, target, css, viewport, angle):
    left,top,width,height = viewport
    u,v=(css[0]-left)/width,(css[1]-top)/height
    f=unit(sub(target,camera))
    right=unit(cross(f,up))
    view_up=cross(right,f)
    direction=unit(plus(plus(f,right,(2*u-1)*width/height*angle),view_up,(1-2*v)*angle))
    return direction,[2*u-1,1-2*v]


eye=[3,1.63,-3]
monitor=stock_face("cb:monitor")
glass=stock_face("cb:glass")
near_W=[W[0],W[1],monitor[0][2]]
screen_A=[3.20,1.78,-3.25]  # declared detached presentation Eye
screen = {}
viewport=[12,80,360,360]
rotated_viewport=[35,20,520,320]
for name,relative in (("center", [.5,.5]),("off_center",[.56,.46]),
                      ("opposite",[.44,.54]),("outside",[.99,.95])):
    css=[viewport[i]+relative[i]*viewport[i+2] for i in range(2)]
    direction,ndc=offset_camera(screen_A,near_W,css,viewport,.5)
    path=[screen_A,plus(screen_A,direction,4)]
    sb=list(map(chart,path))
    hit=cut(path,monitor)
    glass_first=cut(path,glass)
    b=cut(sb,list(map(chart,monitor)))
    reverse=cut(path[::-1],monitor)
    assert dist(inverse(b["point"]),hit["point"])<1e-12
    assert abs(hit["t"]+reverse["t"]-1)<1e-12
    assert dist(reverse["point"],hit["point"])<1e-12
    # Preserve the ray under aspect change by remapping the actual horizontal NDC.
    rx=(ndc[0]*viewport[2]/viewport[3]*rotated_viewport[3]/rotated_viewport[2]+1)/2
    css_rotated=[rotated_viewport[0]+rx*rotated_viewport[2],rotated_viewport[1]+relative[1]*rotated_viewport[3]]
    resized,_=offset_camera(screen_A,near_W,css_rotated,rotated_viewport,.5)
    assert dist(resized,direction)<1e-12
    unchanged_relative=[rotated_viewport[i]+relative[i]*rotated_viewport[i+2] for i in range(2)]
    changed_direction,_=offset_camera(screen_A,near_W,unchanged_relative,rotated_viewport,.5)
    changed=cut([screen_A,plus(screen_A,changed_direction,4)],monitor)
    screen[name] = dict(css=css,viewport=viewport,ndc=ndc,axis_A=direction,axis_B=vec_b(direction),
                        ray=section(path),A=hit,B=b,reversed_A=reverse,
                        near_center_delta_A=sub(hit["point"],near_W),
                        near_center_delta_B=vec_b(sub(hit["point"],near_W)),
                        offset_from_bodily_eye_A=sub(hit["point"],eye),
                        offset_from_bodily_eye_B=vec_b(sub(hit["point"],eye)),
                        earlier_glass=glass_first,rotated_viewport=rotated_viewport,
                        css_for_same_ray_rotated=css_rotated,
                        unchanged_fraction_displacement=dist(changed["point"],hit["point"]))
assert screen["center"]["A"]["finite_face"] and screen["off_center"]["A"]["finite_face"]
assert screen["off_center"]["earlier_glass"]["t"]<screen["off_center"]["A"]["t"]
assert not screen["outside"]["A"]["finite_face"]
assert dist(screen["center"]["A"]["point"],near_W)<1e-12

screen_regards=[]
for k in range(8):
    theta=k*pi/4
    target=plus(near_W,[.45*cos(theta),.45*sin(theta),0])
    l=[eye,target]
    hit=cut(l,monitor)
    assert abs(hit["t"]-1)<1e-12 and hit["finite_face"]
    screen_regards.append(dict(index=k+1,nominal_degrees=k*45,course=section(l),UV=hit["uv"],
                               offset_A=sub(target,eye),offset_B=vec_b(sub(target,eye))))

out=dict(units=dict(length="EX-TENT",angle="degree",phase="dimensionless native fraction"),
         Groundward=dict(G=G,W=W,W_ground=[3,0,-1],P=P,controls=controls,
                         forward_parameter=str(scale), reverse_parameter=str(1-scale),
                         HALF_partition=list(map(str,portion)),shift_origin="detached P only",
                         retained_rim_sequence=section(halves["halves"]["ground_chain"]),
                         seated_HALF_course=section(halves["halves"]["seated_chain"]),
                         mounted_HALF_transfer=None,
                         two_references=dict(ground_radius=1.5,monitor_reference=1.5,
                                             center_offset=2,ring_plane_gap=.5,
                                             bar_center=[3,1.1,-1],bar_radius=2),
                         needle=0.015,needle_difference=str(Q(1,65)-Q(".015")),
                         needle_ratio=str(Q(1,65)/Q(".015"))),
         Bar=dict(registries=registries,ordinals=[24,25,26,27],return_order=[27,26,25,24],
                  course=section(nodes),housing_Pan=dict(A=[3.18,1.04,-3.02],B=chart([3.18,1.04,-3.02]),margin=-.15),
                  native_THREE_FOUR=section(native_bar["approaching"]),
                  native_mounted_bar=section(native_seams["mountedBar"]),native_stage_source=native_seams,
                  phase_history=dict(prepared=dict(fraction=.20,turn=2),filed=dict(fraction=.20,turn=3),carried_fraction=0),
                  prospect_native_Gauge_ray=section(datum),
                  A04_prospective_reference=section([g["reference_A"]]),actual_same_occurrence_mark=None,
                  mounted_27_to_24=None),
         Gauge=dict(ray=section(gauge_a),block=section(block),forward_interval=ts,
                    inverse_interval=[1-t for t in ts[::-1]],signed_A_chord=ray_shift,
                    signed_B_chord=vec_b(ray_shift),length=length(ray_shift),plane_t=-12.9,
                    plane_inverse_t=13.9,actual_qualified_ray=None,A04=u04),
         J06=dict(prepared_angle=45,reference_angle=degrees(angle)+45,signed_delta=degrees(angle),
                  return_delta=-degrees(angle), detached_Cloth=folds,
                  B_prepared_face=section(face_a),B_nearest_UV=[.956708058,.256356229],
                  B_nearest_rounded_comparison=b_closest, B_prepared_depth=b_gap["depth"],
                  normalized_t=b_t,reverse_t=1-b_t,perpendicular_miss=perp,
                  shortfall_depth=b_gap["distance"],actual_B_collar_pivot=None,
                  actual_same_phase_receiver=None),
         Monitor_OFFSET=dict(fixed_E_A=eye,fixed_W_A=W,projection_A=[3,0,-1],center_reference_A=sub(W,eye),
                             center_reference_B=vec_b(sub(W,eye)),elevation=incl(sub(W,eye),[0,0,1]),
                             near_monitor=section(monitor),face_revision=world["stock"]["cb:monitor"]["revision"],
                             near_glass=section(glass),presentation_eye_A=screen_A,
                             presentation_eye_B=chart(screen_A), aperture_controls=screen,
                             eight_prospective_regards=screen_regards, actual_active_screen_contact=None,
                             actual_appointed_offset_receipt=None),
         touch=dict(fixed_eye_A=eye,fixed_eye_B=chart(eye),
                    detached_camera_A=camera,face_A=door,face_B=list(map(chart,door)),
                    actual_touch_face=None,actual_finger_angle=None,controls=directions,
                    keyboard_source_policy="named target; no inferred pixel/ray",
                    swirl_keyboard_signed_angle=24*pi/14,
                    swirl_reverse_signed_angle=-24*pi/14),
         re_reference=dict(subject=row["id"],fixed_F=section([post_foot]),signed_C=section([point]),
                           local_C=resolved,prepared_outward_unit=section(new_ray),
                           wrong_room=wrong["id"],reused_coordinates_wrong_point=section([wrong_point]),
                           wrong_room_displacement=dist(wrong_point,point),Horse_Stanchion_mount=None),
         R12=dict(radius=.75,width=.16,thickness=.04,
                  depths=[3*(1-.5**n) for n in range(1,6)],
                  second_candidate="collision refusal",
                  connector_points=65,connector_faces=64,connector_length=1.9819191643,
                  mean_per_face=1.9819191643/64,physical_law_binding=None),
         carried=dict(purchase=prior["purchase"]["controls"],G_W=prior["regarding"]["ring_W_distances"],
                      room_sequence=prior["regarding"]["phases"],
                      actual_Detent_pair=None,audible_conjoint_Tone=None,
                      fixed_SIX=prior["straight_SIX_A"]),sources=SOURCES)

s=Sheet("41","Groundward TWO HALVES","Fixed P and detached ±1/120 controls")
chain=out["Groundward"]["retained_rim_sequence"]["B"]
s.view("VIEW B · W, P and Groundward extension",
       [trace(chain,"teal")]+[trace(v["course"]["B"],color,i>0)
          for i,(v,color) in enumerate(zip(controls.values(),["ink","red","violet"]))],
       lambda p:(p[1],-p[2]), [("W",chart(W),-15,13),("P",chart(P),-9,-7)])
fixed_rim = chart([3,0,-5])[1]
rim_trials = [(v["course"]["B"][-1][1], y, 0) for y,v in zip([2,1,0],controls.values())]
s.view("Ground endpoints · detail at the HERE rim",
       [trace([(fixed_rim,-.2,0),(fixed_rim,2.2,0)],"quiet",True)]
       + [trace([p],color) for p,color in zip(rim_trials,["ink","teal","red"])],
       lambda p:(p[0],p[1]),
       [(label,p,8,-1) for label,p in zip(("fixed −1/65","toward W · rim","away −2/65"),rim_trials)],
       height=135,fixed_bounds=[(fixed_rim-.04,-.2,0),(fixed_rim+.05,2.2,0)])
s.note("The signed remainder survives Return",[
    "X lies 1/65 past the fixed HERE edge.",
    "The positive portions are 63/130 + 67/130.",
    "Detach P toward W by 1/120 for a rim hit.",
    "Away by 1/120 doubles the deficit.",
    "Fixed P, seated HERE and stock stay put.",
])
s.note("Three different HALF readings",[
    "Groundward Z: +.50 and +.50 after ONE.",
    "Seated axes: −.50 Z, then +.50 X.",
    "A04 radii: 1 → 1.50 → 2.",
    "The common mounted transfer is open.",
])
s.save("xxv-41-halves.svg")

s=Sheet("42","PRETENDING · 27 TO 24","Three signed intervals · optional carry")
s.view("VIEW B · read 27 toward 24",
       [trace(list(map(chart,nodes[::-1])),"teal")]+[trace([chart(p)],"red") for p in nodes],
       lambda p:(p[0],p[1]),[(str(i),chart(p),-14,10) for i,p in zip(range(24,28),nodes)])
s.note("Length, count and phase",[
    f"Native arc {arc_length:.9f}; chords {chord_length:.9f}.",
    "Layering ZERO and assembly Ribbon differ.",
    "ONE interpolation is a proposed transform.",
    "Native Pan Station 24 still refuses at −.15.",
    "Prior .20 prepared, .20 filed, zero carried.",
])
s.note("J06 · detached Collar comparison",[
    f"Reference departs {degrees(angle):+.6f}° from 45°.",
    f"Free edge moves {folds['lower held']['max_displacement']:.6f}.",
    f"B depth shortfall {b_gap['distance']:.6f}.",
    "The actual B hinge and receiver stay open.",
    "Paired Detents and audible Tone stay open.",
])
s.save("xxv-42-bar.svg")

s=Sheet("43","FIRST TOUCH · OFFSET","Bodily Eye, presentation Eye and Monitor")
m=screen["off_center"]
s.view("VIEW B · near Monitor and Glass sections",
       [loop(list(map(chart,monitor)),"teal"),loop(list(map(chart,glass)),"quiet",True),
        trace([chart(screen_A),m["B"]["point"]],"red"),
        trace([chart(eye),chart(W)],"violet",True),
        trace([m["B"]["point"]],"red")],
       lambda p:(p[1],-p[2]),[("Monitor",chart(W),-46,-12)])
s.note("Same point, different viewport",[
    f"Fixed E→W elevation {incl(sub(W,eye),[0,0,1]):.4f}°.",
    "The center ray hits the near-face center.",
    "Off-center ray meets Glass before Monitor.",
    "Aspect change requires a pixel remapping.",
    "Actual first contact and receipt stay open.",
])
first=directions["touch_trial"]
c=first["B"]["point"]
s.view("Surveyed /01, ray and signed hit",
       [loop(list(map(chart,door)),"teal"),trace([first["origin_B"],c],"red"),
        trace([first["origin_B"],directions["opposite"]["B"]["point"]],"violet",True),trace([c],"red")],
       lambda p:(p[0],p[1]),[("hit",c,6,-8)])
s.note("Input available for selection",[
    f"Detached plan incidence {first['signed_plan_angle']:+.6f}°.",
    "Opposite screen offset reverses the sign.",
    "A named key target supplies its address.",
    "A screen ray gives no finger angle.",
])
s.note("FROM remains in the exact source",[
    "A matched /01 basis restores the C mark.",
    "Reusing that tuple on /06 changes the point.",
    "SWIRL, Door and LOCK are separate elections.",
    "Withhold or Return with the source retained.",
])
s.save("xxv-43-purchase.svg")
(HERE/"evidence.json").write_text(json.dumps(out,indent=2)+"\n")
