"""Generate signed CR-169 two origins, Footing and TERM comparisons."""
from hashlib import sha256
from html import escape
from math import cos, dist, pi, sin, sqrt
from pathlib import Path
import json
import subprocess

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[5]
BASE = "cfbb496e181f8bf62b9312d22fb169e5585002e3"
NATIVE = "03e356429609ce12a2f623da522b338eae709c64"
AUTHORITY = "f11fe60bbc8deb1f50802e8929afe9732e0467c2"
URL = "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/"
SOURCES = {}


def read(commit, path):
    data = subprocess.check_output(["git", "show", f"{commit}:{path}"], cwd=ROOT)
    SOURCES[path] = dict(url=f"{URL}{commit}/{path}", sha256=sha256(data).hexdigest())
    return data


def archive(name):
    return json.loads(read(BASE, (HERE.parents[1] / name).relative_to(ROOT).as_posix()))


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


from fractions import Fraction as F
import sys


def developed(points):
    return sum(dist(a,b) for a,b in zip(points,points[1:]))


def compare_hits(line,stock,padding):
    hits = [(key,result) for key,box in stock.items() if (result:=hit_box(line,box,padding))]
    return dict(sorted(hits,key=lambda entry:entry[1]["interval"][0]))


def yaw(from_vector,toward):
    return atan2(dot(cross(from_vector,toward),[0,1,0]),dot(from_vector,toward))


command="docs/correspondencing/conjoint-cr169-947-little-rounding-footing-term-harbor-2026-12-22.md"
assert b"7.97" in read(AUTHORITY,command)
main=read_json(BASE,"docs/architecture/inspectioning/one-working-machine/round-one/cr169-evidence.json")
past=archive("cr169-xxv/evidence.json")
tip=archive("cr168-xxv/cob-tip/evidence.json")
headtail=archive("cr168-xxv/head-tail/evidence.json")
terms=archive("reciprocal-workshop/scissors-gauge-bar-witness.json")["authored_turns"]
native_source="277d9cbadd44247c5246e97564394be628b4db94"
fold_path="lib/public_situation_machine_turn_zero/workshop/geometry_exploration.ex"
assert read(NATIVE,fold_path)==read(native_source,fold_path)
assert b"0.5" in read(NATIVE,fold_path)
read(NATIVE,"docs/architecture/geometry/footings-accretion-folding.md")
read(NATIVE,"docs/architecture/geometry/lawful-acquisition.md")
read(NATIVE,"docs/architecture/inspectioning/mixing-chamber.md")
read(NATIVE,"lib/public_situation_machine_turn_zero/architecture/card_motor.ex")
g=headtail["centers"]["G"]
k=headtail["centers"]["K"]
w=headtail["apertures"]["W"]
p=headtail["one"]["fixed_datum"]["sacral"]
eye=headtail["one"]["fixed_datum"]["eye"]
a=main["gallery"]
a_rows=a["rows"]
stock=a["stock"]
r59=main["harbor"]["native"]["r59"]
u3=a["u3"]
assert abs(degrees(atan2(.78,.72))-47.29061004263853)<1e-12
slope=degrees(atan2(.78,.72))
u3_direction=sub(u3[1],u3[0])
zero_vec=[0,0,0]
def x_rotation(v,a):
    x,y,z=v
    return [x,y*cos(a)-z*sin(a),y*sin(a)+z*cos(a)]
# Detached axis-order control. It does not appoint a supported axis.
yx=x_rotation(rotate_y(u3_direction,zero_vec,pi/4),pi/2)
xy=rotate_y(x_rotation(u3_direction,pi/2),zero_vec,pi/4)
assert dist(rotate_y(x_rotation(yx,-pi/2),zero_vec,-pi/4),u3_direction)<1e-12
assert dist(yx,xy)>0
rows=[]
for forward,own in zip(a_rows,past["rows"],strict=True):
    assert forward["id"]==own["id"]
    full=forward["joined"]
    assert len(full)==6
    mark,road,door,higher,three,eight=full
    assert dist(mark,own["mark"])<1e-12 and dist(door,own["joined_A"][1])<1e-12
    assert dist(road,forward["approach"][-1])<1e-12
    short=full[1:]
    assert abs(dist(mark,road)-1.5)<1e-12
    assert abs(dist(road,door)-1.6)<1e-12 and abs(dist(mark,door)-3.1)<1e-12
    assert abs(developed(full)-9.47)<1e-12 and abs(developed(short)-7.97)<1e-12
    assert abs(dist(door,higher)-.42)<1e-12 and abs(dist(higher,three)-.95)<1e-12
    assert abs(dist(three,eight)-5)<1e-12 and abs(dist(door,three)-1.37)<1e-12
    assert abs(developed(list(map(chart,full[::-1])))-9.47)<1e-12
    assert abs(developed(list(map(chart,short[::-1])))-7.97)<1e-12
    assert abs(forward["door_outgoing_incidence"])<1e-12
    # Native Curving Bar lists .50 reach without a signed mounted bearing.
    # An all-UP candidate at the jamb is a bounded adverse comparison.
    trial=plus(door,[0,1,0],.50)
    assert abs(trial[1]-higher[1]-.08)<1e-12
    relative_yaw=yaw(a_rows[0]["bearing"],forward["bearing"])
    absolute_yaw=yaw([0,0,1],forward["bearing"])
    variants={}
    for key,angle in (("relative",relative_yaw),("absolute",absolute_yaw)):
        carried=[rotate_y(q,g,angle) for q in u3]
        restored=[rotate_y(q,g,-angle) for q in carried]
        assert max(dist(a,b) for a,b in zip(restored,u3))<1e-12
        variants[key]={"line":carried,"yaw":degrees(angle),"hits":compare_hits(carried,stock,.015)}
    target=[road,u3[-1]]
    variants["fixed_mixing"]={"line":target,"hits":compare_hits(target,stock,.015)}
    assert dist(variants["relative"]["line"][0],forward["fore"]["line"][0])<1e-12
    assert dist(variants["absolute"]["line"][0],forward["fore"]["absolute"]["line"][0])<1e-12
    for key,prior_hits in (("relative",forward["fore"]["stock_hits"]),
                            ("absolute",forward["fore"]["absolute"]["hits"]),
                            ("fixed_mixing",forward["fore"]["to_fixed_mixing"]["hits"])):
        assert set(variants[key]["hits"])=={h["stock"] for h in prior_hits}
    rows.append(dict(id=own["id"],prepared_A=full,road_A=short,returned_A=full[::-1],
                     prepared_return_B=list(map(chart,full[::-1])),road_return_B=list(map(chart,short[::-1])),
                     lengths=[developed(full),developed(short)],door_face=own["door"],door_margin=.42,
                     outgoing_incidence=forward["door_outgoing_incidence"],upper_unsigned=.95,
                     curving_bar_all_up_trial=trial,curving_bar_mount=None,
                     nearest_ring_zero_based=forward["ring_nearest"],ring_gap=own["post_to_ring_gap"],
                     fore=variants,fifth_reverse=own["reverse_fifth_to_wedge"]))
six,seven=rows[5:7]
assert six["nearest_ring_zero_based"]==seven["nearest_ring_zero_based"]==1
assert not any(row["nearest_ring_zero_based"]==2 for row in rows)
separation=dist(six["prepared_A"][2],seven["prepared_A"][2])
assert abs(separation-2.715161588)<1e-9
fixed_rings=past["ring_rises"]
def election_paths(projected=False):
    house=[trace([r[0]],"quiet") for r in fixed_rings]
    choices=[trace(row["prepared_A"],color) for row,color in zip((six,seven),("teal","violet"))]
    if projected:
        return [trace(list(map(chart,path[::-1])),color,dash) for path,color,dash in house+choices]
    return house+choices

s=Sheet("30","9.47 and 7.97 · two origins","/06 → /07 → /06 · same stock")
s.view("FROM ABOVE · /06 and /07",
       election_paths(),plan,[("/06",six["prepared_A"][2],5,4),("/07",seven["prepared_A"][2],-26,-7),
          ("02",fixed_rings[1][0],5,-6),("03",fixed_rings[2][0],6,10),("mark",six["prepared_A"][0],5,-7)],height=210)
s.view("FROM DOWN UNDER · B inverse",election_paths(True),
       lambda q:(-q[0],-q[1]),[("02",chart(fixed_rings[1][0]),7,-6),("03",chart(fixed_rings[2][0]),7,12)],
       height=210)
s.note("Each route · EX-TENTS",[
    "Prepared mark → Road 1.50 → Door 1.60.",
    "Door → THREE 1.37 → EIGHT 5.00.",
    "Prepared total 9.47 · Road total 7.97.",
    f"Door separation /06–/07 · {separation:.6f}.",
    "Both nearest 02; 03 remains standing.",
    "Same inverse recovers each own origin.",
])
s.note("First physical break",[
    "At Door: tangent turn; .42 to upper edge.",
    "Above Door: .95 remains to THREE.",
    "Curving Bar .50 all-UP trial overruns .08.",
    "Loaded support and common FIVE open.",
])
s.save("xxv-30-courses.svg")

x=plus(w,sub(p,w),24/13)
assert abs(x[2]+5+1/65)<1e-12
x_b=chart(x)
assert dist(inverse(x_b),x)<1e-12
receivers={"Grounded HERE FOUR":F(-1,65),"Closure SIX":F(-1,65),"World SIX":F(63,130),
           "Landinging circle":F(-67,130)}
assert abs(receivers["World SIX"])+abs(receivers["Landinging circle"])==1
assert abs(receivers["World SIX"]-F(1,2))==F(1,65)
assert F(1,65)-F(15,1000)==F(1,2600)
assert F(1,65)/F(15,1000)==F(40,39)
p_trial=plus(p,[0,0,1],1/120)
p_wrong=plus(p,[0,0,1],-1/120)
trial=plus(w,sub(p_trial,w),24/13)
wrong=plus(w,sub(p_wrong,w),24/13)
assert abs(trial[2]+5)<1e-12 and abs(wrong[2]+5+2/65)<1e-12
assert dist(plus(p_trial,[0,0,1],-1/120),p)<1e-12
s=Sheet("31","X and four receivers","Original sacral P stays fixed")
rim=[3,0,-4.5]
edge=[3,0,-5]
world=[3,0,-5.5]
s.view("A section · signed far-rim cut",
       [trace([w,p],"teal"),trace([p,x],"teal",True),trace([world,rim],"quiet"),
        trace([world],"violet"),trace([edge],"red"),trace([rim],"teal")],
       side,[("W",w,5,2),("P",p,5,-5),("X",x,6,-6),("world",world,-12,12),("rim",rim,6,12)])
s.view("Return B · same four boundaries",
       [trace(list(map(chart,line[::-1])),color,d) for line,color,d in
        [([w,p],"teal",False),([p,x],"teal",True),([world,rim],"quiet",False),
         ([edge],"red",False),([world],"violet",False),([rim],"teal",False)]],
       lambda q:(-q[1],-q[2]),[("X",x_b,5,-6)])
s.note("Original X · t=24/13 · reverse −11/13",[
    "HERE FOUR / Closure SIX · −1/65.",
    "World SIX · +63/130.",
    "Landinging far rim · −67/130.",
    "63/130 + 67/130 = ONE, across X.",
    "Detached +1/120 puts X at edge Z=−5.",
    "Opposite sign doubles refusal to −2/65.",
])
s.save("xxv-31-receivers.svg")

chamber=[[2.60,.12,-3.40],[3.40,.85,-2.60]]
chamber_cut=hit_box([w,x],chamber)
pan=hit_box([w,x],stock["cb:seat"])
rear_t=(-3.40-w[2])/(p[2]-w[2])
rear=plus(w,sub(p,w),rear_t)
assert chamber_cut is None and pan["occupied"]>0
assert abs(rear[1]-.96551724137931)<1e-12
v=main["valve"]
valve_face=v["flap"]["outline"]
vp=ray_pair([w,x],valve_face)
assert not vp["forward"]["finite_face"]
run=v["run"]
up=ray_pair([run[0],run[1]],valve_face)
assert up["forward"]["finite_face"] and up["forward"]["finite_segment"]
through=[up["forward"]["point"],run[-1]]
assert dist(through[0],run[1])<1e-12
reverse=through[::-1]+[run[0]]
assert abs(developed(reverse)-.55)<1e-12
assert hit_box([run[0],run[-1]],stock["cb:seat"])["occupied"]>.059999
s=Sheet("32","Seat and Mixing · finite","/06 and /07 through fixed occupied stock")
s.view("Section · W→X passes above Chamber",
       [trace([w,p],"teal"),trace([p,x],"teal",True),
        loop([[3,.12,-3.4],[3,.85,-3.4],[3,.85,-2.6],[3,.12,-2.6]],"quiet"),
        trace([pan["entry"],pan["exit"]],"red"),trace(run,"violet"),trace(u3,"quiet",True)],
       side,[("W",w,5,4),("P",p,5,-3),("Valve",run[1],5,1)])
s.view("Same /06 and /07 marks · Seat overlay",
       [trace([row["prepared_A"][0],row["prepared_A"][2]],color)
        for row,color in zip((six,seven),("teal","violet"))]+[trace([eye,run[-1]],"quiet",True)],
       side,[("/06 mark",six["prepared_A"][0],4,-7),("/07 mark",seven["prepared_A"][0],-37,14)])
s.note("Carry the actual valve cut",[
    "ONWARD .92 → Valve 1.19 → 1.47.",
    "Exact Valve cut · margin +.010.",
    "Continue .28 from that same output.",
    "Reverse recovers all .55; Pan still blocks.",
    "W→X hits Pan and misses finite Valve.",
    "Chamber rear Y=.965517; roof .85.",
])
s.note("Fixed stock · three U3 comparisons",[
    "Relative /01, absolute +Z, fixed Mixing.",
    "/02 shows convention-dependent result.",
    "Padding .015 and Needle .015 differ.",
    "1/65 − .015 = 1/2600; ratio 40/39.",
    "Station 24 · −.15; Pan .06; closure .04.",
])
s.save("xxv-32-seat.svg")

coils=[]
for n in range(1,5):
    depth=3*(1-.5**n)
    points=[[3+.75*sin(2*pi*i/32),3-depth*(1-cos(2*pi*i/32))/2,
             .75*(1-cos(2*pi*i/32))] for i in range(33)]
    assert dist(points[0],points[-1])<1e-12
    coils.append(dict(index=n,radius=.75,depth=depth,minimum=3-depth,points=points))
collide={"reason":"occupied_common_aperture_contact",
         "material_a":"coil-candidate-1","material_b":"coil-candidate-2",
         "segment_a":"coil-candidate-1:segment-0","segment_b":"coil-candidate-2:segment-0"}
if len(sys.argv)>1:
    exact=json.loads(Path(sys.argv[1]).read_text())
    assert exact["interference"]==collide
    for a,b in zip(coils,exact["coils"],strict=True):
        assert abs(a["minimum"]-b["minimum_center_height"])<1e-12
        assert max(dist(i,j) for i,j in zip(a["points"],b["points"],strict=True))<1e-12

bindings=[]
for event in terms:
    binding=event["binding"]
    marks=event["marks"]
    bindings.append(dict(binding=binding,mark_first=marks[0],mark_last=marks[-1],
                         marked_count=len(marks),phase=event["phase"],ordered_faces=event["event"]["deformation"]))
one,two=bindings
assert one["binding"]["file"]==two["binding"]["file"]
assert one["binding"]["term"]!=two["binding"]["term"]
assert two["binding"]["predecessor"]==one["binding"]["turn"]
assert one["mark_first"]["identity"]!=two["mark_first"]["identity"]
assert all("mounted" not in record["phase"] for record in bindings)

h=main["harbor"]
cut_r59=ray_pair(r59[:2],h["native"]["four"]["face"])
join_point=cut_r59["forward"]["point"]
assert cut_r59["forward"]["finite_face"] and dist(join_point,r59[1])<1e-12
joined=[r59[0],join_point,r59[2]]
assert abs(developed(joined)-1.5)<1e-12
assert dot(unit(sub(join_point,r59[0])),unit(sub(r59[2],join_point)))>1-1e-12
for a0,b0 in zip(joined,h["r59_joined"]):
    assert dist(a0,b0)<1e-12

s=Sheet("33","TERM and square Harbor","Same origin only when the source is the same")
uv=[[0,0,0],[1,0,0],[1,1,0],[0,1,0]]
ret=h["historical_same_read"]
hold=ret["positive_four"]["uv"]
ext=ret["exterior_four"]["uv"]
s.view("Recorded R59 FOUR · square UV",
       [loop(uv,"quiet"),trace([[*hold,0]],"teal"),trace([[*ext,0]],"red")],
       front,[("Regard",[*hold,0],6,2),("Outside FOUR",[*ext,0],-87,15)],height=232)
s.view("Engineering overlay · marks held in plan",
       [trace([row["prepared_A"][0],row["prepared_A"][2]],color)
        for row,color in zip((six,seven),("teal","violet"))]+[trace([g],"quiet")],
       plan,[("/06",six["prepared_A"][0],5,-5),("/07",seven["prepared_A"][0],5,-5)],
       height=150)
s.view("Footing comparison · same aperture",
       [trace(coil["points"],color,i>0) for i,(coil,color) in enumerate(zip(coils,["teal","red","quiet","violet"]))],
       lambda q:(q[0]+.45*q[2],q[1]+.23*q[2]),
       [("CENTER",coils[0]["points"][0],7,4)],height=165)
s.note("TERM and material identity",[
    "Same File and revision · TURN 1 → TURN 2.",
    "Separate TERM and material · 24 → 27 marks.",
    "Fixed TURN /06 → /07 → /06 keeps receipt.",
    "Prior coil frame · radius .75; depth varies.",
    "First two occupied coils conflict at CENTER.",
])
s.note("Harbor Return · recorded scope",[
    "R59 joins through actual FOUR cut · 1.50.",
    "Return reads the same R59 points backward.",
    "Seat-back obstruction · .066900188.",
    "Exact per-Door projection remains open.",
    "No new acquisition or optical recentering.",
])
s.save("xxv-33-term-harbor.svg")

out=dict(sources=SOURCES,rows=rows,sequence=[six["id"],seven["id"],six["id"]],
         fixed_rises=fixed_rings,door_separation=separation,
         common_fifth=past["common_fifth_A"],fifth_unmatched=True,scale_source=None,
         u3_angle={"below_horizontal":slope,"excess_over_45":slope-45,
                   "trial_45_about_Y_then_90_about_X":yx,"wrong_order":xy,
                   "wrong_order_residual":dist(yx,xy),"mounted_axes":None},
         numerical_identity={"9.47_minus_8":1.47,"3.10_minus_1.63":1.47,
                             "K_top_minus_eye":3.1-eye[1],"mixing_upper":run[-1][1]},
         receivers=dict(original_X=x,B_X=x_b,actual_P=p,comparison_P=p_trial,opposite_P=p_wrong,
                        trial_X=trial,opposite_X=wrong,margins={k:str(v) for k,v in receivers.items()}),
         seat=dict(chamber=chamber,rear_point=rear,pan=pan,chamber_cut=chamber_cut,
                   W_X_to_valve=vp,valve_entry=up,valve_output=through,valve_return=reverse,
                   valve_stock=v,prior_tip=tip["tip"]),
         footing=dict(coils=coils,first_pair_native_interference=collide,acquired=False),
         terms=dict(receipted=bindings,fixed_turn_election_does_not_author=True,footing_to_term_binding=None),
         harbor=dict(joined_R59=joined,R59_return=joined[::-1],R59_length=developed(joined),
                     R59_cut=cut_r59,seat_back_extent=h["blocked_length"],optical_matrix=None,
                     surveyed_inlet=h["surveyed_inlet"],regard=ret))
(HERE/"evidence.json").write_text(json.dumps(out,indent=2,ensure_ascii=False)+"\n")
