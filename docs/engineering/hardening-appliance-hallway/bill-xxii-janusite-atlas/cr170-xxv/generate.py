"""Generate CR-170 signed TWO ZEROES plates."""
from hashlib import sha256
from html import escape
from math import cos, dist, pi, sin, sqrt
from pathlib import Path
import json
import subprocess

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[4]
BASE = "6756ac92572909c7a108414c244a596a6614e961"
NATIVE = "03e356429609ce12a2f623da522b338eae709c64"
AUTHORITY = "8fd2bad802738b3b99d524530403bafee2b32706"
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
        self.text(17, 28, f"CR-170  /  XXV-{number}  ·  ROUND ONE", 14, "teal", 700)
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


from math import atan2, degrees


def read_json(commit,path):
    return json.loads(read(commit,path))


def hit_box(line, box, padding=0):
    low,high=box
    a,b=line
    direction=sub(b,a)
    lo,hi=0.,1.
    for x,v,l,h in zip(a,direction,low,high):
        l-=padding
        h+=padding
        if abs(v)<1e-12:
            if not l<=x<=h:
                return None
            continue
        t,u=sorted([(l-x)/v,(h-x)/v])
        lo,hi=max(lo,t),min(hi,u)
        if lo>hi:
            return None
    return dict(interval=[lo,hi],entry=plus(a,direction,lo),exit=plus(a,direction,hi),
                occupied=(hi-lo)*dist(a,b))


import sys
from fractions import Fraction as F


def vec_b(v):
    return sub(chart(v),chart([0,0,0]))


def reframe(p,origin,axes):
    return [dot(sub(p,origin),axis) for axis in axes]


def place(coords,origin,axes):
    point=origin[:]
    for component,axis in zip(coords,axes):
        point=plus(point,axis,component)
    return point


def midpoint(a,b):
    return plus(a,sub(b,a),.5)


def rotate_x(p,center,degrees):
    x,y,z=sub(p,center)
    a=degrees*pi/180
    return plus(center,[x,y*cos(a)-z*sin(a),y*sin(a)+z*cos(a)])


def civic_cage(letter):
    previous=None
    samples=letter["samples"]
    result=[]
    for index,sample in enumerate(samples):
        point=sample["point"]
        before=samples[max(0,index-1)]["point"]
        after=samples[min(index+1,len(samples)-1)]["point"]
        tangent=unit(sub(after,before))
        preferred=previous or sub(sample["edges"][-1],sample["edges"][0])
        across=unit(plus(preferred,tangent,-dot(preferred,tangent)))
        normal=unit(cross(tangent,across))
        result.append(dict(address=sample["purchase"]/25,origin=point,basis=[tangent,across,normal],
                           toe=plus(point,normal,.5)))
        previous=across
    return dict(id=letter["id"],word=letter["word"],letter=letter["letter"],frames=result)


command="docs/correspondencing/conjoint-cr170-two-zeroes-u-tail-rodding-fold-2026-12-22.md"
read(AUTHORITY,command)
candidate="277d9cbadd44247c5246e97564394be628b4db94"
arch="lib/public_situation_machine_turn_zero/architecture/"
for path in (arch+"inscription_resolution.ex","priv/grounding/eighteenth/civic-registration.json"):
    assert read(candidate,path)==read(NATIVE,path)
assert b"ordered_signed_measure: nil" in read(NATIVE,arch+"projectioning_law.ex")
read(NATIVE,"lib/public_situation_machine_turn_zero/workshop/one_cubical_doorway.ex")
read("7c10250011bb79784f18f52d5438ae78712b8282",
     "docs/correspondencing/bill-seventeenth-reciprocal-re-stepping-addendum-2026-12-13.md")
raw=read_json(NATIVE,"priv/grounding/eighteenth/civic-registration.json")["registration"]["inscription"]["letters"]
civic=[civic_cage(letter) for letter in raw]
assert "".join(row["letter"] for row in civic)=="THEPUBLICSITUATIONMACHINE"
if len(sys.argv)>1:
    actual=json.loads(Path(sys.argv[1]).read_text())
    for row,exact in zip(civic,actual,strict=True):
        expected=exact["native"]
        assert row["id"]==exact["id"]
        assert dist(row["frames"][0]["toe"],expected["leadingToe"])<1e-12
        assert dist(row["frames"][-1]["toe"],expected["trailingToe"])<1e-12
        assert max(dist(a,b) for a,b in zip([k["origin"] for k in row["frames"]],expected["centerline"]))<1e-12

u=civic[12]["frames"][4]
center=u["origin"]
basis=u["basis"]
frame_b=[vec_b(vector) for vector in basis]
u_toe_face=u["toe"]
first,second=civic[10],civic[15]
toes=[first["frames"][0],first["frames"][-1],second["frames"][0],second["frames"][-1]]
inside=[toe["toe"] for toe in toes[1:3]]
vector=sub(inside[1],inside[0])
local=[reframe(p,center,basis) for p in inside]
local_b=[reframe(chart(p),chart(center),frame_b) for p in inside]
assert max(dist(a,b) for a,b in zip(local,local_b))<1e-12
assert max(dist(place(c,center,basis),p) for c,p in zip(local,inside))<1e-12
mid=midpoint(*inside)
centerings={"interval_starts":(F(".40")+F(".60"))/2,
            "letter_centers":(F(".42")+F(".62"))/2,
            "proxy_inner_toe_addresses":(F(".44")+F(".60"))/2}
assert centerings["interval_starts"]==F(".50") and centerings["letter_centers"]==F(".52")
assert centerings["proxy_inner_toe_addresses"]==F(".52")
assert length(vector)>0 and dist(mid,u_toe_face)>0
boundary=civic[12]["frames"][-1]
boundary_distance=dist(center,boundary["origin"])
# Diagnostic only: equal screen coordinates under a face-normal depth change.
# It uses .04 from the held framing as a probe, with no mounted Toe inference.
probe=plus(u_toe_face,basis[2],.04)
local_u=reframe(u_toe_face,center,basis)
local_p=reframe(probe,center,basis)
assert dist(local_u[:2],local_p[:2])<1e-12 and abs(dist(probe,u_toe_face)-.04)<1e-12
swapped=sub(*inside)
assert length(plus(swapped,vector))<1e-12

witness=archive("reciprocal-workshop/scissors-gauge-bar-witness.json")
records=witness["authored_turns"]
turn1,turn2=records
marks=turn2["marks"]
end_marks=marks[-4:]
assert [row["address"] for row in end_marks]==[24,25,26,27]
assert [row["mark"] for row in end_marks]==["e"," ","I","I"]
assert len(turn1["marks"])==24
pairs=turn2["caging"]["A"]["adjacency"]
assert len(pairs)==26
assert "Verified equal to A" in turn2["caging"]["B"]["identity_order"]
assert pairs[-1]==dict(trailing=marks[25]["identity"],leading=marks[26]["identity"])
assert pairs[-3]==dict(trailing=marks[23]["identity"],leading=marks[24]["identity"])
assert pairs[-2]==dict(trailing=marks[24]["identity"],leading=marks[25]["identity"])
assert turn2["caging"]["A"]["mounted_stitches"] is None

s=Sheet("34","TWO ZEROES · AT REST","Distinct Toe registrations before authorship")
# Address-only schematic; these are stations in the drawing, never coordinates of the placeholders.
stations=[[0,0,0],[1,0,0],[1,0,0],[2,0,0]]
s.view("Proposed stitch order · schematic",
       [trace(stations[:2],"teal"),trace(stations[2:],"violet"),trace([stations[1]],"red")],
       front,[("outer L",stations[0],0,18),("U13 candidate",stations[1],-30,-7),
              ("outer T",stations[-1],-30,18)],height=115,
       fixed_bounds=[[0,-.7,0],[2,.7,0]])
s.note("Two placeholders · four identities",[
    "0₁ through I11 · proposed near EYE I26.",
    "0₂ through I16 · proposed far EYE I27.",
    "Interior Trailing 0₁ → Leading 0₂.",
    "Keep both outer Toes.",
    "EYES, handedness and mounts open.",
])
s.note("Authored order · separate TURN 2",[
    "24 e → 25 SPACE → 26 I → 27 I.",
    "Trail 26 → Lead 27 already addressed.",
    "B-first return recovers 27 → 26.",
    "Mounted stitches still NIL.",
    "26 adjacencies · separate from civic 25.",
])
s.save("xxv-34-zeroes.svg")

s=Sheet("35","U13 · signed Toe controls","Civic geometry and VIEW B return")
paths=[trace([frame["origin"] for frame in row["frames"]],"quiet") for row in civic]
s.view("Full original civic catalogue · Y/Z",
       paths+[trace([center],"teal"),trace(inside,"red",True)],side,
       [("U13",center,-18,-7)])
s.view("U-frame T/U coordinates · both Toes",
       [trace([reframe(t["toe"],center,basis) for t in toes],"violet"),
        trace([[0,0,0]],"teal")],
       lambda q:(q[0],q[1]), [("U13",[0,0,0],5,-5),
          ("I11 T",local[0],-11,14),("I16 L",local[1],5,-5)])
s.note("Normalized addresses stay separate",[
    "I-start mean .50 · same address as U center.",
    "I-center mean .52 · +.02 in register.",
    f"U center to .52 boundary {boundary_distance:.6f}.",
    f"Civic inner-Toe gap {length(vector):.6f}.",
    "B-first returns to the same U frame.",
    "Actual 26/27 physical points unavailable.",
])
s.note("Displaced and swapped controls",[
    "Swapping flips the entire Toe vector.",
    "Zero separation away from U still fails.",
    "Equal projected coordinates can differ",
    "by .04 in the independent normal probe.",
    "E3 · I8 · U13 · N18 · I23 stay filed.",
    "Signed Bar 26→25 material map stays open.",
])
s.save("xxv-35-u-toes.svg")

past=archive("cr168-xxv/head-tail/evidence.json")
w=archive("cr169-xxv/evidence.json")
body=archive("cage-ray-cr161-xxv.json")["a"]["body"]
wall=archive("fold-xxv.json")
hinge=past["centers"]["K"]
wn=past["apertures"]["W"]
models=[
    ("first-only","upper1",45),
    ("opposite-only","lower-1",-45),
]
stock_ref="241d61a88a580ba00dc1bfe206568cb56e92a969"
stock=read_json(stock_ref,"docs/architecture/inspectioning/machine-atlas/source-world.json")["stock"]
boxes={key:stock[key]["bounds"] for key in ("cb:monitor","cb:glass","cb:seat","cb:seat-back","cb:square-axle")}
flaps=[]
for label,key,angle in models:
    rest=wall["flaps"][key]["home"]
    tip=[rotate_x(p,hinge,angle) for p in rest]
    native=wall["flaps"][key]["points"]
    assert max(dist(a,b) for a,b in zip(tip,native))<1e-12
    returned=[rotate_x(p,hinge,-angle) for p in tip]
    assert max(dist(a,b) for a,b in zip(rest,returned))<1e-12
    opposite=max(dist(a,rotate_x(b,hinge,-angle)) for a,b in zip(tip,rest))
    displaced=max(dist(a,rotate_x(b,wn,angle)) for a,b in zip(tip,rest))
    first={}
    # Cross section of each zero-thickness rectangular flap, swept in 1° samples.
    # Within the stock's X overlap the YZ line is identical across the full width.
    for step in range(46):
        theta=step if angle>0 else -step
        positions=[rotate_x(p,hinge,theta) for p in rest]
        for name,(lo,hi) in boxes.items():
            x=(max(lo[0],1)+min(hi[0],5))/2
            if max(lo[0],1)>min(hi[0],5):
                continue
            a,b=([x,*positions[i][1:]] for i in (0,3))
            hit=hit_box([a,b],[lo,hi])
            if hit and name not in first:
                first[name]=dict(angle=theta,**hit)
    flaps.append(dict(label=label,source=key,angle=angle,rest=rest,carried=tip,returned=returned,
                      B_return=list(map(chart,returned[::-1])),swapped_sign_max_error=opposite,
                      W_hinge_substitution=displaced,sampled_first_stock_hit=first))
assert all(f["swapped_sign_max_error"]>0 and f["W_hinge_substitution"]>0 for f in flaps)
neutral=[loop(f["rest"],"quiet") for f in flaps]
s=Sheet("36","WEDGING · single flap","Filed K-hinged stock · detached comparison")
s.view("AT REST · withholding · no side elected",neutral,side,
       [("K",hinge,7,-4)],height=148)
for i,flap in enumerate(flaps):
    fixed=flaps[1-i]["rest"]
    s.view(f"{flap['label']} · {flap['angle']:+d}° about +X",
           [loop(fixed,"quiet"),loop(flap["rest"],"quiet",True),loop(flap["carried"],"teal")],
           side,[("K",hinge,7,-4)],height=162)
s.note("Reverse and wrong-axis controls",[
    "Undo the elected side before the other.",
    f"Swapped sign · {flaps[0]['swapped_sign_max_error']:.6f} max.",
    f"W in place of K · {flaps[0]['W_hinge_substitution']:.6f} max.",
    "Sweep records any original stock overlap.",
    "Neutral upper overlaps native Monitor.",
    "CENTER-hinge and side-to-HEAD map open.",
])
s.save("xxv-36-fold.svg")

head_tail=turn2["carried_geometry"]["headTail"]
tail_a=head_tail["tail"]["charts"]["A"]
tail_b=head_tail["tail"]["charts"]["B"]
for key in ("from","point"):
    assert dist(chart(tail_a[key]),tail_b[key])<1e-12
tail_run=[tail_a["from"],tail_a["point"]]
head_projected=head_tail["head"]["projected"]
assert dist(head_projected["toward"],tail_a["point"])<1e-12
head_span=[head_projected["point"],head_projected["toward"]]
meeting_angle=degrees(atan2(length(cross(unit(sub(*head_span[::-1])),tail_a["direction"])),
                            dot(unit(sub(*head_span[::-1])),tail_a["direction"])))
tail_height=tail_a["point"][1]
six=wall["six"]["points"]
assert abs(dist(*six)-6)<1e-12
post_at_tail=[six[0][0],tail_height,six[0][2]]
tail_post_gap=dist(tail_a["point"],post_at_tail)
lower_mouth=[3,1.568,-2.957]
eye=body["eye"]["origin"]
s=Sheet("37","TAIL RODDING · Return","One fixed straight SIX and separate Tail")
s.view("A section · Tail and UPSTANDING Post",
       [trace(six,"teal"),trace(tail_run,"violet"),trace([tail_a["point"],post_at_tail],"red",True),
        trace([lower_mouth,eye],"quiet")],
       side,[("Tail",tail_a["point"],6,6),("Post",post_at_tail,-29,-12)])
s.view("Receiver first · signed B",
       [trace(list(map(chart,line[::-1])),color,dash) for line,color,dash in
        [(six,"teal",False),(tail_run,"violet",False),([tail_a["point"],post_at_tail],"red",True)]],
       lambda q:(q[1],-q[2]),[("Tail",chart(tail_a["point"]),6,6)])
s.note("Registered next inputs and breaks",[
    "Tail end equals the Caging recipient.",
    "Projected HEAD at that receiver matches.",
    "Read its exact segment back FROM B.",
    f"Tail to same-height Post · {tail_post_gap:.6f}.",
    "Folder File, Post and actual PIN differ.",
    "Fixed CENTER SIX stays on its own axis.",
    "No transfer of the ONE Sounding Rod.",
])
s.save("xxv-37-rodding.svg")

result=dict(
    sources=SOURCES,civic=civic,bar_to_letter=dict(bar=26,letter=25,ordered_signed_measure=None),civic_U=dict(center=center,native_axes_A=basis,axes_B=frame_b,
                                            chart_B=chart(center),glyph_face=u_toe_face,
                                            outer_and_inner_toes=toes,inner_A=inside,
                                            inner_B=list(map(chart,inside[::-1])),inner_toe_vector=vector,
                                            inner_local_A=local,inner_local_B=local_b,
                                            inner_distance=length(vector),midpoint=mid,
                                            residuals_to_center=[dist(p,center) for p in inside],
                                            residuals_to_face=[dist(p,u_toe_face) for p in inside],
                                            midpoint_residual_to_face=dist(mid,u_toe_face),
                                            address_centerings={k:str(v) for k,v in centerings.items()},
                                            boundary_distance=boundary_distance,
                                            projected_equal_normal_probe=[u_toe_face,probe]),
    authored=dict(TURN1_end=turn1["marks"][-1],TURN2_end=end_marks,SPACE_neighbors=pairs[-3:-1],
                  ordered_26_27=pairs[-1],reverse_27_26=dict(leading=pairs[-1]["leading"],trailing=pairs[-1]["trailing"]),
                  source_caging_tail_endpoint=turn2["caging"]["A"]["tail_of_string"],
                  File=turn2["binding"]["file"],TERM=turn2["binding"]["term"],
                  receiving_Pocketing=turn2["binding"]["pocket"],native_mounted=None),
    placeholders=dict(first={"office":"HEAD","through":"I11","regard_candidate":"I26"},
                      second={"office":"TAIL","through":"I16","regard_candidate":"I27"},
                      material_toe_coordinates=None,eye_pair=None,common_ray=None),
    folds=dict(withholding=neutral,alternatives=flaps,proposed_U_center_hinge=None,actual_turn=None),
    rodding=dict(straight_SIX_A=six,straight_SIX_B_return=list(map(chart,six[::-1])),
                 registered_tail_A=tail_a,registered_tail_B=tail_b,post_at_tail_height=post_at_tail,
                 post_gap=tail_post_gap,head_span_A=head_span,head_meets_tail_angle=meeting_angle,folder=turn2["binding"]["folder"],mounted_pinning=None,
                 lower_mouth=lower_mouth,upper_eye=eye,independent_light=body["light"],
                 separate_G_fold=past["one"],retained_Roomings=[w["rows"][i]["id"] for i in (5,6)]),
)
assert dist(tail_a["point"],result["authored"]["source_caging_tail_endpoint"])<1e-12
(HERE/"evidence.json").write_text(json.dumps(result,indent=2,ensure_ascii=False)+"\n")
