"""Generate ROUND ONE reciprocal PRETEND plates."""
from hashlib import sha256
from html import escape
from math import atan, atan2, cos, degrees, dist, pi, sin, sqrt
from pathlib import Path
import json
import subprocess

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[5]
BASE = "23a82950f9a701bfd45e42263dedb5a55a058925"
URL = "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/"
SOURCES = {}


def read(commit, path):
    data = subprocess.check_output(["git", "show", f"{commit}:{path}"], cwd=ROOT)
    SOURCES[path] = dict(url=f"{URL}{commit}/{path}", sha256=sha256(data).hexdigest())
    return data


def archive(name):
    return json.loads(read(BASE, (HERE.parent.parent / name).relative_to(ROOT).as_posix()))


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
        self.text(17, 28, f"CR-173  /  XXV-{number}  ·  ROUND ONE", 14, "teal", 700)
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


def signed(points):
    cast=list(map(chart,points))
    assert all(dist(inverse(p),q)<1e-11 for p,q in zip(cast,points))
    return {"A":points,"B":cast,"B_return":cast[::-1]}


def coordinates(p,o,basis):
    return [dot(sub(p,o),v) for v in basis]


def place(p,o,basis):
    return [v+sum(w*b[i] for w,b in zip(p,basis)) for i,v in enumerate(o)]


def length_of(points):
    return sum(dist(a,b) for a,b in zip(points,points[1:]))


def mean(points):
    return [sum(v)/len(points) for v in zip(*points)]


def cut_loop(line,polygon):
    # Loop chords are zero thickness. This is a finite-polygon test only.
    a,b=line
    u=sub(b,a)
    normal=[0,0,1]
    t=-a[2]/dot(u,normal)
    p=plus(a,u,t)
    distances=[]
    for s,e in zip(polygon,polygon[1:]):
        edge=sub(e,s)
        distances.append(dot(cross(edge,sub(p,s)),normal)/length(edge))
    return dict(t=t,point=p,finite_line=0<=t<=1,
                inside_closed_outline=min(distances)>=-1e-12,edge_margin=min(distances))


def cross2(v,w):
    return v[0]*w[1]-v[1]*w[0]


def projected_crossings(one,two):
    results=[]
    for i,(p,q) in enumerate(zip(one,one[1:])):
        u=sub(q,p)
        for j,(a,b) in enumerate(zip(two,two[1:])):
            v=sub(b,a)
            at=lambda point:(point[0],point[2])
            denom=cross2(at(u),at(v))
            if abs(denom)<1e-12:
                continue
            r=sub(a,p)
            f,g=(cross2(at(r),at(direction))/denom for direction in (v,u))
            if 1e-9<f<1-1e-9 and 1e-9<g<1-1e-9:
                x,y=plus(p,u,f),plus(a,v,g)
                assert dist(at(x),at(y))<1e-11
                results.append(dict(segment_one=i,segment_two=j,t=f,s=g,
                                    pair=signed([x,y]),signed_A_height_gap=y[1]-x[1],
                                    signed_B_depth_gap=chart(y)[2]-chart(x)[2]))
    return results


h="docs/engineering/hardening-appliance-hallway/"
arch="docs/architecture/"
atlas=arch+"inspectioning/one-working-machine/round-one/"
historic="c95077cff36dd7f2788ef89ba1037f25008d011e"
print_rev="89a5a868f1f5de085d3d959c204549b082f96a30"
read(print_rev,"docs/correspondencing/conjoint-cr173-machine-atlas-replatings-projectioning-crossing-preceding-loop-2026-12-22.md")
read("2f0dce64511e5950cb258246ae1d22e21e868f80",
     "docs/correspondencing/cr173-machine-atlas-yellow-joint-retreading-2026-12-22.md")
read("3b1632150812b2836c1787f3c04f3233cae6fc03",
     "docs/correspondencing/conjoint-cr168-machine-atlas-round-one-platings-2026-12-21.md")
for p in ("docs/machine-instructionings/inaugural-approach-source.txt","giraffe/video-one/GIRAFFE-VIDEO-ONE.md",
          "docs/workshop-wedging-geometry-round-two.md","docs/architecture/geometry/janusite-material.md"):
    read(historic,p)
profile=archive("cr166-toes/evidence.json")["workshop"]
w=archive("cr173-xxv/w-seam/evidence.json")
mark=archive("cr173-xxv/two-marks/evidence.json")
prev=archive("cr173-xxv/evidence.json")
squares=archive("cr168-xxv/two-squares/evidence.json")
gallery=archive("groundward-gallery-cr164-xxv.json")
pads=archive("stage-lily-cr167-xxv.json")["lily"]
road=archive("cr172-xxv/evidence.json")
u=archive("cr170-xxv/evidence.json")
whole=read_json(BASE,arch+"inspectioning/machine-atlas/source-world.json")
ring_trial=read_json(BASE,arch+"inspectioning/machine-atlas/third/conjoint/layering-zero.json")
elbow=read_json(BASE,"test/fixtures/wedging_round_two_contract.json")["room"]["pairs"][0]
assert all(len(elbow[k]["centerline"])==97 for k in ("ordinary","up_over"))
assert all(len(elbow[k]["rings"])==97 and all(len(x)==12 for x in elbow[k]["rings"]) for k in ("ordinary","up_over"))
assert all(len(elbow[k]["faces"])==1152 for k in ("ordinary","up_over"))
eye_data=read_json(BASE,atlas+"cr170.json")["optical"]
valve_data=read_json(BASE,atlas+"cr170.json")["rodding"]["corridor"]
here_square=squares["squares"]["A"]["here"]
diagonals=[signed([here_square[i],here_square[i+2]]) for i in (0,1)]
assert all(abs(dist(*diagonal["A"])-4*sqrt(2))<1e-12 for diagonal in diagonals)

guide_outline=profile["loop"]
origin=profile["loopCenter"]
assert len(guide_outline)==25 and dist(guide_outline[0],guide_outline[-1])<1e-12
x=unit(sub(guide_outline[0],origin))
z=unit(cross(x,sub(guide_outline[1],origin)))
y=cross(z,x)
basis=[x,y,z]
local_loop=[coordinates(p,origin,basis) for p in guide_outline]
assert max(abs(p[2]) for p in local_loop)<1e-12
assert all(dist(place(q,origin,basis),p)<1e-12 for p,q in zip(guide_outline,local_loop))
center_line=[[0,0,-.20],[0,0,.20]]
displaced_line=[[.20,0,-.20],[.20,0,.20]]
depth_line=[[0,0,.04],[0,0,.20]]
test_lines={
    "centered_zero_gauge":center_line,
    "displaced_.20":displaced_line,
    "same_projection_unequal_depth":depth_line,
}
loop_controls={}
for name,line in test_lines.items():
    forward=cut_loop(line,local_loop)
    reverse=cut_loop(line[::-1],local_loop)
    assert abs(forward["t"]+reverse["t"]-1)<1e-12
    assert dist(forward["point"],reverse["point"])<1e-12
    loop_controls[name]=dict(path=line,forward=forward,reverse=reverse)
assert loop_controls["centered_zero_gauge"]["forward"]["inside_closed_outline"]
assert not loop_controls["displaced_.20"]["forward"]["inside_closed_outline"]
assert not loop_controls["same_projection_unequal_depth"]["forward"]["finite_line"]
assert all(abs(dist(guide_outline[i],origin)-.08)<1e-12 for i in range(len(guide_outline)))
world_lines={k:signed([place(p,origin,basis) for p in line]) for k,line in test_lines.items()}

G=[3,0,-3]
W=[3,2.4,-1]
U=u["civic_U"]["center"]
foot=[U[0],W[1],W[2]]
raw_vector=sub(U,foot)
raw_r=length(raw_vector)
assert abs(raw_r-4.102338989384047)<1e-12
assert abs(raw_r-4-.1-.002338989384047)<1e-12

path=w["tunnel"]["curve"]["A"]
helix=next(p["paths"][0] for p in ring_trial["pieces"] if p["id"]=="snail:coil")
ring=prev["Purchasing"]["eight"]
ring_refs=[r["ground_reference"]["A"][1] for r in sorted(ring,key=lambda x:x["matched_Groundward_pin"])]
ground_paths=[[r[k] for k in ("under_center","bend","intersection","table","post_top")] for r in gallery["ground_first"]["trials"]]
bellows_paths=gallery["projection_first"]["outward_paths"]
conflicts=projected_crossings(path,helix)
nonzero=[x for x in conflicts if abs(x["signed_A_height_gap"])>1e-7]
assert nonzero
false_example=max(nonzero,key=lambda v:abs(v["signed_A_height_gap"]))

pad=pads["civic_pads"]
assert abs(dot(*[x["pointing"] for x in pad])-1)<1e-12
cloth=road["J06"]
bellows=squares["bellows"]["rows"]
bellows_results=[]
for r in bellows:
    test=r["cuts"]["opening"]
    bellows_results.append(dict(angle=r["angle"],forward=test["A_forward"],reverse=test["A_reverse"],
                                opening=signed(r["opening"]),section=signed(r["section"])))
assert [item["forward"]["finite_face"] for item in bellows_results]==[True,True,False,False]
hip=w["seat"]
oag=mark["common_reference_controls"]
eq_depth=u["civic_U"]["projected_equal_normal_probe"]
flaps=w["flaps"]["trials"]
four=whole["eight"]

out=dict(
  early_scope="Round ONE, detached loop throughing test uses its workshop guide, Fig 1–3 represent ordered offices only",
  loop=dict(source=profile["source"],named_id=profile["id"],original_workshop=signed(guide_outline),
            local_origin=origin,basis=basis,local_chords=local_loop,
            invariant_civic_center=signed([U]), actual_transform_workshop_to_U13=None,
            proposed_states=[
                dict(phase="prior Stitch",retained_reference="archived 25 point guide outline",source_material_identity=None),
                dict(phase="preceding loop THROUGH invariant Stitch",finite_fixture=loop_controls["centered_zero_gauge"],mounted=False),
                dict(phase="succeeding Stitch takes Purchase through preceding loop",same_unchanged_boundary=True,
                     succeeding_opening_measured=None,actual_purchase=None),
            ],closure_boundary_required=True,open_outline_refuses=True,controls=loop_controls,
            exact_workshop_inverse_cases=world_lines, actual_width=None,actual_thickness=None,
            independent_sources=dict(material_ribbon_thickness=.04,paired_elbow_radius=.04,normalized_letter_interval=.04)),
  plan=dict(common_bounds=signed(four),G=signed([G]),W=signed([W]),two_candidate_squares={k:signed(p) for k,p in squares["squares"]["A"].items()},
            ground_pin_offers=signed(ring_refs),actual_post_offices=[r["fixed_post"] for r in ring],
            civic_tunnel=signed(path),filed_layering_curve=signed(helix),
            projected_crossing_count=len(conflicts),depth_separated_count=len(nonzero),
            strongest_false_crossing=false_example,all_crossings=conflicts,
            workshop_elbows={k:elbow[k]["centerline"] for k in ("ordinary","up_over")},
            workshop_section_at_48={k:elbow[k]["rings"][48] for k in ("ordinary","up_over")},
            workshop_native_curves_unbound_to_common_frame=True,
            proposed_face_offices={"outward":6,"inward":2,"individual_mapping":None},
            diagonal_controls=diagonals,
            Half_references=road["Groundward"],
            workshop_mesh_census={"sections":97,"vertices_per_section":12,"quad_faces":1152},
            diagnostic=dict(foot=signed([foot]),U=signed([U]),foot_to_U_A=raw_vector,
                            foot_to_U_B=vec_b(raw_vector),inverse_vec_B=vec_b(sub(foot,U)),raw_radius=raw_r,
                            standing_FOUR=4.,interpolation_arithmetic_04_count=2.5,remainder=raw_r-4-.1)),
  sections=dict(ground_first=[signed(p) for p in ground_paths],bellows_first=[signed(p) for p in bellows_paths],
                native_both_pad_points=signed([p["point"] for p in pad]),
                pointing_A=[p["pointing"] for p in pad],pointing_B=[vec_b(p["pointing"]) for p in pad],
                same_direction_dot=dot(*[p["pointing"] for p in pad]),physical_common_mount=None,
                bellows=bellows_results),
  cloth_and_bar=dict(J06=cloth,bar=w["bar"],OAG_prospective_controls=oag,
                     PREPARED_FILED_CARRIED=mark["archived"],physical_carry=None,
                     native_Valve=valve_data["valve"],native_Valve_plane_miss=valve_data["valve_plane_miss"],
                     native_Pan=valve_data["pan_occupied"]),
  flaps=dict(hips=hip,two_trials=flaps,civic_four_toes=u["civic_U"]["outer_and_inner_toes"],
             housed_zeroes=u["placeholders"],U13=signed([U]),civic_equal_projection=signed(eq_depth),
             civic_gap=u["civic_U"]["inner_distance"],
             COB_TIP=w["tunnel"]["cob_table_mark"],mounted_eye_pair=None,loaded_joint=None,
             candidate_Eye_origins=eye_data["trial_two_eye_origins"],
             separate_filed_Eye_origins=eye_data["separate_card_eyes"],
             retained_optical_depth_control=eye_data["equal_image_depth_control"]),
  sources=SOURCES)

s=Sheet("51","The preceding loop","Three ordered states · distinct material offices")
s.view("1 · Prior Stitch furnishes the loop",
       [trace(local_loop,"teal")],lambda p:(p[0],p[1]),height=146)
s.view("2 · Retained loop through common Stitch",
       [trace(local_loop,"teal"),trace([[0,0,0]],"red")],
       lambda p:(p[0],p[1]),[("trial section center",[0,0,0],7,15)],height=146)
s.view("3 · Succeeding Stitch takes Purchase",
       [trace(local_loop,"teal"),trace(center_line,"violet"),
        trace(depth_line,"red",True),trace([loop_controls["centered_zero_gauge"]["forward"]["point"]],"ink")],
       lambda p:(p[0]+.22*p[2],p[1]+.27*p[2]),height=157)
s.note("The same outline survives Return",[
    "Workshop guide · 25 retained samples.",
    "Centered zero-gauge line crosses the plane.",
    "Equal-flat line stops short in depth.",
    ".20 offset misses the closed boundary.",
    "Open outline gives no finite aperture.",
    "Actual successor opening remains unbound.",
])
s.save("xxv-51-loop-states.svg")

s=Sheet("52","Roundabout plan in B","Filed curves and exact projection crossings")
a_plan=out["plan"]
bloop=lambda p,color:loop(list(map(chart,p)),color)
plot=lambda p:(p[0],p[1])
s.view("Common chart · distinct source courses",
       [trace(a_plan["civic_tunnel"]["B"],"teal"),
        trace(a_plan["filed_layering_curve"]["B"],"violet"),
        bloop(squares["squares"]["A"]["here"],"quiet"),
        bloop(squares["squares"]["A"]["there"],"quiet"),
        *[trace(q["B"],"quiet",True) for q in diagonals],
        trace(list(map(chart,ring_refs+ring_refs[:1])),"ink",True),
        trace([false_example["pair"]["B"][0]],"red"),
        trace([chart(W)],"ink")],plot,
       [("W",chart(W),6,-7),("depth test",false_example["pair"]["B"][0],6,12)],height=247)
s.view("Separate workshop · Ordinary and UP-OVER",
       [trace(elbow[k]["centerline"],color,dash)
        for k,color,dash in (("ordinary","teal",False),("up_over","violet",True))],
       lambda p:(p[0],p[2]),height=146)
s.note("Plan crossings retain signed depth",[
    f"{len(conflicts)} interior crossings; {len(nonzero)} separated in depth.",
    f"Marked height gap {false_example['signed_A_height_gap']:+.6f}.",
    "Workshop curves retain their own plane.",
    "No mounted common spirograph recovered.",
    "Two HERE diagonals retain length 4√2.",
    "SIX outward and TWO inward offices open.",
])
s.note("FOUR and .04 retain their sources",[
    "Raw U-to-W radius 4.102338989384047.",
    "Arithmetic remainder after FOUR is .102339.",
    ".10 = 2.5 × .04; residual .002338989.",
    "No common scale or mechanical gap.",
])
s.save("xxv-52-plan.svg")

s=Sheet("53","Two Lily Pad sections","Ground-first and Bellows-first, each in source")
g=signed(ground_paths[0])
b0,b1=[signed(path) for path in bellows_paths]
s.view("VIEW B · Ground-first and the two rays",
       [trace(g["B"],"teal"),trace(b0["B"],"red"),trace(b1["B"],"violet",True),
        trace(list(map(chart,[p["point"] for p in pad])),"quiet",True)],
       lambda p:(p[1],-p[2]),[("trial Post",g["B"][-1],7,4),("Eye",b0["B"][0],-25,14)],height=185)
s.view("Ordered Bellows sections · finite openings",
       [bloop(item["section"]["A"],"quiet") for item in bellows_results]
       +[bloop(item["opening"]["A"],"teal" if item["forward"]["finite_face"] else "red")
         for item in bellows_results],
       lambda p:(p[0],p[1]),height=168)
s.note("Held frames and misses",[
    "Both Pad pointing vectors give unit dot +1.",
    "Pointing, face normal and tangent differ.",
    "0° and 12° windows hit on the long ray.",
    "24° and 36° windows miss.",
    "Native short Eye → W reaches only 0°.",
    "THERE and stock keep their adverse fits.",
])
s.save("xxv-53-sections.svg")

s=Sheet("54","Cloth, Bar and inverse PULL","B keeps the originating held endpoint")
folded=cloth["detached_Cloth"]
for label,color in (("lower held","violet"),("upper held","red")):
    f=folded[label]
    s.view(label.capitalize()+" · .96 × .22 source Cloth",
           [loop(f["source"]["B"],"quiet",True),loop(f["trial"]["B"],color)],
           lambda p:(p[0]+p[1],-p[2]),height=128)
s.view("Prepared PULL and the PUSH comparator",
       [trace(w["bar"]["start"]["B"],"quiet",True),
        trace(w["bar"]["push_compared"]["B"],"teal"),
        trace(w["bar"]["pull_compared"]["B"],"red")],
       lambda p:(p[1],-p[2]),height=150)
s.note("Inverse keeps its own hinge and phase",[
    "Cloth comparison −9.735610317°.",
    "Each free edge moves .037337105.",
    "Separate B J06 depth shortfall .053949487.",
    "PULL differs from reversed PUSH by .570893.",
    "Prior .20 prepared and filed; zero carried.",
    "Actual Collar, Gauge pair and Tone open.",
])
s.save("xxv-54-cloth-pull.svg")

s=Sheet("55","Withhold or elect one flap","Fixed W, independent stock and civic controls")
for t,color in zip(flaps,("red","violet")):
    fixed=squares["squares"]["A"][t["stationary"]]
    s.view(t["side"].upper()+" only · first stock stop",
           [loop(t["at_first_contact"]["B"],color),bloop(fixed,"teal"),
            trace([chart(W)],"ink")],lambda p:(p[1],-p[2]),height=150)
s.note("Same start and exact restoration",[
    "HERE: Seat-back −15.154068°.",
    "Monitor: cabinet bar 01 +35.059427°.",
    "Withholding keeps both ordered sheets.",
    "Common Stitch stands invariant by appointment.",
    "Outer Toes, EYES, hips and TIP retain source.",
    "Actual loaded Toe and hinge paths open.",
])
s.save("xxv-55-flaps.svg")
(HERE/"evidence.json").write_text(json.dumps(out,indent=2)+"\n")
