"""Generate CR-169 reciprocal Door, Seat and Harbor plates."""
from hashlib import sha256
from html import escape
from math import cos, dist, pi, sin, sqrt
from pathlib import Path
import json
import subprocess

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[4]
BASE = "9f1918cd24e1e6f2d1f1d781bc15292c66b1b0cf"
NATIVE = "03e356429609ce12a2f623da522b338eae709c64"
AUTHORITY = "cfb7da216f0abc11dd1d13d75ca4d5a1024f0c90"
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
        self.text(17, 28, f"CR-169  /  XXV-{number}  ·  ROUND ONE", 14, "teal", 700)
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


def rotate_y(point,pivot,angle):
    x,y,z=sub(point,pivot)
    return plus(pivot,[cos(angle)*x+sin(angle)*z,y,-sin(angle)*x+cos(angle)*z])


def height(line,h):
    a,b=line
    delta=sub(b,a)
    t=(h-a[1])/delta[1]
    return plus(a,delta,t),t


def vec_b(v):
    return sub(chart(v),chart([0,0,0]))


def ray_pair(line,corners):
    a,b=cut(line,corners),cut(line[::-1],corners)
    c=cut(list(map(chart,line)),list(map(chart,corners)))
    assert (a is None)==(b is None)==(c is None)
    if a is not None:
        assert abs(a["t"]+b["t"]-1)<1e-11
        assert dist(a["point"],inverse(c["point"]))<1e-11
    return dict(forward=a,return_A=b,forward_B=c)


command="docs/correspondencing/conjoint-cr169-eight-roddings-one-fifth-fore-oblique-harbor-2026-12-22.md"
read(AUTHORITY,command)
arch="lib/public_situation_machine_turn_zero/architecture/"
read(NATIVE,arch+"at_rest_groundward_gallery.ex")
read(NATIVE,arch+"furnishing_surface.ex")
gpath="docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/groundward-gallery-cr164-a-b.json"
gallery=read_json(NATIVE,gpath)["native_comparisons_A_B"]
stitch_ref="b34245247ae1a41409dac46bd29b63837d3a3283"
stitch_dir="docs/engineering/hardening-appliance-hallway/one-appliance/workshop-stitching/"
stitch=read_json(stitch_ref,stitch_dir+"stitch.json")
stock=read_json(stitch_ref,stitch_dir+"native.json")["stock"]
mix=read_json("a4129c06ffa88f11c0bcadd5685fe3c2fb42ac10",
              "docs/engineering/hardening-appliance-hallway/one-appliance/needle-mixing-conjoint/registrations.json")
harbor=read_json("27ef012bb66181ec1409034faaea7bb6c62fe06a",
                "docs/architecture/inspectioning/earline-inherited-offices/native.json")["latest"]["harbor"]
inlet=read_json("8c9c31b6feedec42094ec0d18a1829efcd23bf4c",
                "docs/architecture/inspectioning/machine-atlas/third/measurements.json")["reinspection"]["localities"][15]
stage=archive("stage-lily-cr167-xxv.json")
tip=archive("cr168-xxv/cob-tip/evidence.json")
headtail=archive("cr168-xxv/head-tail/evidence.json")
cage=archive("cage-ray-cr161-xxv.json")
g=gallery["A"]["origin"]
datum=headtail["one"]["fixed_datum"]
eye=datum["eye"]
w=headtail["apertures"]["W"]
k=headtail["centers"]["K"]
p=datum["sacral"]
seat=datum["seat"]
g_a=gallery["A"]
fifth=g_a["projection"]["fifth"]
assert dist(chart(fifth),gallery["B"]["projection"]["fifth"])<1e-12
table=g_a["projection"]["from"]
known_fifth=[fifth,table]
assert abs(dist(*known_fifth)-sqrt(8))<1e-12
outline=g_a["ring"]["rises"]
assert all(dist(a,b)<1e-12 for a,b in zip(outline[0],outline[-1]))
rises=outline[:-1]
assert len(rises)==8 and all(abs(dist(*r)-5)<1e-12 for r in rises)
assert len({tuple(round(v,8) for v in r[0]) for r in rises})==8
monitor_rise=min(rises,key=lambda r:dist(r[0],[3,3,-1.5]))
assert dist(monitor_rise[0],[3,3,-1.5])<1e-12

# Keep only the public registered sections present in this readback.
boxes={key:value["bounds"] if isinstance(value,dict) else value for key,value in stock.items()}
section=stitch["bearing_and_passage"]
u3=section["u3"]["a"]
vertical=section["vertical"]["a"]
assert all(hit_box(u3,box,.015) is None for box in boxes.values())
assert hit_box(vertical,boxes["cb:seat"],.015) is not None
seat_eye=hit_box([eye,g],boxes["cb:seat"])
assert seat_eye is not None and seat_eye["occupied"]>0
initial=stage["gallery"]["roomings"][0]["bearing"]
def source_heading(v):
    return atan2(v[0],v[2])

rows=[]
for i,(room,stock_row) in enumerate(zip(stage["gallery"]["roomings"],g_a["wedgings"])):
    assert room["rooming"]==stock_row["id"]
    face=stock_row["face"]
    assert max(dist(a,b) for a,b in zip(face,room["jamb"]))<1e-12
    authored_mark=room["first_pocketing"]
    ray=[eye,plus(eye,room["bearing"],6)]
    surveyed=ray_pair(ray,face)
    contact=surveyed["forward"]
    assert contact["finite_face"] and contact["finite_segment"]
    assert dist(contact["point"],room["jamb_hit"]["point"])<1e-12
    wrong={}
    for j,other in enumerate(g_a["wedgings"]):
        if j==i:
            continue
        wrong[other["id"]]=ray_pair(ray,other["face"])["forward"]
    assert all(x is None or not (x["finite_face"] and x["finite_segment"]) for x in wrong.values())
    hand_cut=cut(ray[::-1],face)
    assert hand_cut["incidence"]*contact["incidence"]<0
    post=stock_row["points"][2:5]
    post_at_jamb,_=height([post[0],post[-1]],contact["point"][1])
    join_error=dist(post_at_jamb,contact["point"])
    assert join_error<1e-12
    assert abs(dot(unit(sub(post[-1],post[0])),stock_row["normal"]))<1e-12
    # The lower Post and separately recorded THREE→EIGHT interval meet.
    # Their common TABLE node may concatenate a centerline, without creating a load-bearing interface.
    joined=[authored_mark,contact["point"],post[1],post[2]]
    returned=[inverse(q) for q in list(map(chart,joined[::-1]))[::-1]]
    inverse_error=max(dist(q,x) for q,x in zip(joined,returned))
    np=min(range(8),key=lambda j:dist(post[1],rises[j][0]))
    own_at_five,tp=height([post[1],post[2]],fifth[1])
    ring_at_five,tr=height(rises[np],fifth[1])
    assert 0<tp<1 and 0<tr<1
    residual=sub(fifth,own_at_five)
    ring_gap=dist(post[1],rises[np][0])
    assert ring_gap>0 and length(residual)>0
    tested_patch=ray_pair(known_fifth,stock_row["plane"])
    bearing=source_heading(room["bearing"])-source_heading(initial)
    rotated=[rotate_y(q,g,bearing) for q in u3]
    hits={k:res for k,box in boxes.items() if (res:=hit_box(rotated,box,.015)) is not None}
    direct_from_eye=hit_box([eye,rotated[-1]],boxes["cb:seat"],.015)
    rows.append(dict(id=room["rooming"],source=stock_row["source"],door=face,bearing=room["bearing"],
                     floor=room["floor"],mark=authored_mark,door_cut=surveyed,wrong_doors_A=wrong,reverse_hand_incidence=hand_cut["incidence"],
                     post=post,post_join_residual=join_error,joined_A=joined,
                     joined_B_return=list(map(chart,joined[::-1])),inverse_residual=inverse_error,
                     joined_extent=sum(dist(a,b) for a,b in zip(joined,joined[1:])),
                     nearest_ring_index=np+1,nearest_ring=rises[np],post_to_ring_A=sub(rises[np][0],post[1]),
                     post_to_ring_gap=ring_gap,all_ring_gaps=[dist(post[1],r[0]) for r in rises],post_at_fifth_y=own_at_five,ring_at_fifth_y=ring_at_five,
                     signed_fifth_residual_A=residual,signed_fifth_residual_B=vec_b(residual),
                     fifth_residual=length(residual),ring_to_fifth=dist(fifth,ring_at_five),
                     reverse_fifth_to_wedge=tested_patch,rotated_U3=rotated,U3_hits=hits,eye_to_rotated=direct_from_eye,
                     mounted_receiver=None))

zr,shifted=[[k[0],0,k[2]-depth] for depth in (2,2.175)]
assert dist(zr,g)<1e-12 and abs(dist(zr,shifted)-.175)<1e-12
assert dist(plus(k,[0,0,-2.175]),p)<1e-12
assert dist(plus(k,[0,0,-2]),[3,k[1],-3])<1e-12
source_stock=hit_box(harbor["section"],harbor["seat_back_bounds"])
assert abs(source_stock["occupied"]-harbor["through_stock_extent"])<1e-12
assert all(abs(x-y)<1e-12 for x,y in zip(source_stock["interval"],harbor["interval"]))
assert dist(inlet["point"],harbor["inlet_a"])<1e-12
assert harbor["positive_four"]["inside"] and not harbor["exterior_four"]["inside"]

a,b=rows[:2]
def joined_draw(row,color):
    return [loop(row["floor"],"quiet",True),trace(row["joined_A"],color),trace([row["mark"]],color)]

s=Sheet("27","Eight ROOMINGs · one FIVE","Same /01 and /02 election marks on all views")
rings=[trace([path[0]],"red") for path in rises]
outlines=[loop(row["floor"],"quiet",True) for row in rows]
s.view("Groundward plan · /01 → /02",
       outlines+rings+joined_draw(a,"teal")+joined_draw(b,"violet")+[trace([fifth],"red")],
       plan,[("FIVE",fifth,6,1),("/01",a["mark"],7,-5),("/02",b["mark"],-29,6),("Ring",monitor_rise[0],6,-7)],
       height=275)
s.view("Same stations read back FROM FIVE",
       [trace(known_fifth,"red"),trace(a["joined_A"][::-1],"teal"),trace(b["joined_A"][::-1],"violet"),
        trace([a["post_at_fifth_y"],fifth],"red",True),trace([b["post_at_fifth_y"],fifth],"red",True)],
       side,[("FIVE",fifth,6,-7)])
s.note("Joined geometry · eight cases",[
    "Mark → own Door → same Post centerline.",
    "Continue through THREE up to EIGHT.",
    "Read back the same ordered points.",
    "Other seven Rises remain fixed.",
    "Door-to-Ring and FIVE patches open.",
    "All 56 wrong Door pairings refuse.",
])
s.save("xxv-27-groundward.svg")

def box_side(box,color):
    l,h=box
    return loop([[l[0],l[1],l[2]],[l[0],h[1],l[2]],[l[0],h[1],h[2]],[l[0],l[1],h[2]]],color)

s=Sheet("28","FORE-oblique · Seat section","Same /01 and /02 source marks")
s.view("A section · fixed Seat stock and U3",
       [box_side(boxes["cb:seat"],"red"),box_side(boxes["cb:seat-back"],"quiet"),
        trace(u3,"teal"),trace(vertical,"red",True),trace(b["rotated_U3"],"violet",True),
        trace([eye,g],"quiet",True),trace([a["mark"]],"teal"),trace([b["mark"]],"violet")],
       side,[("U3",u3[0],-19,13),("Pan",boxes["cb:seat"][1],6,-2),("/01",a["mark"],8,-6),("/02",b["mark"],5,11)])
s.view("Diameter · both inward candidates",
       [trace([[k[0],3.1,-1],[k[0],-.9,-1]],"violet"),
        trace([k,zr],"teal",True),trace([k,p,shifted],"quiet",True),
        trace([g,seat],"teal"),trace([zr,shifted],"red")],side,
       [("K",k,6,-4),("Seat",seat,-25,6),("G",g,5,14)])
s.note("Stock controls · EX-TENTS",[
    "Fixed U3 clears selected .015-padded stock.",
    "Vertical and Eye→Axle meet fixed Pan.",
    "Rotated candidates retain fixed stock.",
    "Station 24 occupied refusal −.15.",
    "Pan .06 · lower closure .04.",
    "Depth TWO and 2.175 keep distinct feet.",
])
s.save("xxv-28-seat.svg")

s=Sheet("29","Observationing Harbor","Recorded FOUR view and engineering overlay")
square=[[0,0,0],[1,0,0],[1,1,0],[0,1,0]]
u,v=harbor["positive_four"]["uv"]
outside=harbor["exterior_four"]["uv"]
s.view("Available FOUR · recorded screen UV",
       [loop(square,"quiet"),trace([[u,v,0]],"teal"),trace([[*outside,0]],"red")],
       front,[("Regard", [u,v,0],7,3),("Outside FOUR",[*outside,0],-89,14)],
       height=285, fixed_bounds=[[0,0,0],[1.0625,1,0]])
s.view("Engineering overlay · seat and Harbor",
       [box_side(harbor["seat_back_bounds"],"red"),trace(harbor["section"],"quiet"),
        trace(harbor["blocked_a"],"red"),trace(inlet["course"],"violet"),
        trace([a["mark"]],"teal"),trace([b["mark"]],"violet")],
       side,[("Inlet",inlet["point"],-25,13),("/01",a["mark"],6,-4),("/02",b["mark"],5,3)])
s.note("Observed Regard · held Standing",[
    f"Seat-back occupied extent {source_stock['occupied']:.6f}.",
    "Surveyed inlet has separate origin.",
    "Eye, Light, Perch, pupil and U3 differ.",
    "Door marks appear in overlay only.",
    "Per-Door Harbor transform still needed.",
    "Return preserves the original source.",
])
s.save("xxv-29-harbor.svg")

out=dict(sources=SOURCES,rows=rows,common_fifth_A=fifth,common_fifth_B=chart(fifth),
         prepared_fifth_from_table=known_fifth,ring_rises=rises,monitorward_rise=monitor_rise,
         change_election=dict(sequence=[a["id"],b["id"],a["id"]],fixed_origin=g,
                              fixed_fifth=fifth,other_rises_retained=True,
                              returned_mark=a["mark"],operation_scope="static reversible comparison",native_turn=None),
         seat=dict(stock=boxes,unchanged_U3=u3,vertical_control=vertical,
                   native_positive=section["u3_padded_hits"],native_vertical=section["vertical_padded_hits"],
                   eye_to_axle_pan=seat_eye,native_station_24_margin=-.15,
                   needle_radius=.015,padding=.015,hip_trial_patches=stitch["axle_and_seat"]["hips"],
                   hip_native_and_situated=gallery["A"]["hips"],mixing_stations=mix["stations"],
                   pan_thickness=.06,lower_closure=.04,
                   media=["OUTER","INT-STAGED","INT-DOWN-UNDER","RETURN-FASHIONED"]),
         diameter=dict(K=k,upper=[3,3.1,-1],lower=[3,-.9,-1],W=w,C=headtail["apertures"]["C"],
                       Groundward_camera_comparison=[zr,shifted],G=g,P=p,
                       bearing_selected=None,prior_marked_half=tip["halves"]),
         harbor=dict(original=harbor,stock_recomputed=source_stock,harbor_survey=inlet,
                     marks=[a["mark"],b["mark"]],fixed_eye=eye,independent_light=cage["a"]["body"]["light"],
                     perch=archive("cr168-xxv/calibrationing/evidence.json")["receivers"]["finite_controls"]["charts"]["A"]["perch"],
                     independent_camera_pupil_comparison=[6,6,-2],installed_pupil_to_Harbor=None,per_door_view_transform=None,native_turn=None))
(HERE/"evidence.json").write_text(json.dumps(out,indent=2,ensure_ascii=False)+"\n")
