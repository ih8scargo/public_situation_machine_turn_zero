"""Generate the reciprocal CR-168 HALF and COB Tip Platings."""
from hashlib import sha256
from html import escape
from math import cos, dist, pi, sin, sqrt
from pathlib import Path
import json
import subprocess

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[5]
BASE = "aa3fca9bc9cfa22233f2d1248a25fbf45284c5bb"
NATIVE = "03e356429609ce12a2f623da522b338eae709c64"
AUTHORITY = "9d67708ad02a816c10ed52fd36e6b1e8ec986dac"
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
        self.text(17, 28, f"CR-168  /  XXV-{number}  ·  ROUND ONE", 14, "teal", 700)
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


def tilt(point, center, degrees):
    """Rotate about +X through center, retaining the fixed source chart."""
    x,y,z = sub(point,center)
    angle = degrees*pi/180
    return plus(center,[x, cos(angle)*y-sin(angle)*z, sin(angle)*y+cos(angle)*z])


from fractions import Fraction as F


def vector_b(v):
    return sub(chart(v),chart([0,0,0]))


def midpoint(a,b):
    return plus(a,sub(b,a),.5)


def orthogonal_coordinates(v,basis):
    return [dot(v,direction) for direction in basis]


def rigid_round_trip(v,basis):
    recovered=[0,0,0]
    for value,direction in zip(orthogonal_coordinates(v,basis),basis):
        recovered=plus(recovered,direction,value)
    return recovered


command="docs/correspondencing/conjoint-cr168-round-one-half-for-here-half-over-across-cob-tip-2026-12-22.md"
assert b"0.09+0.01+1.30+0.01+0.09=1.50" in read(AUTHORITY,command)
hist="873a47466af181dec3a227fa82e625f6e6305053"
register=read(hist,"docs/engineering/hardening-appliance-hallway/conjoined-regarding.md")
assert b".90" in register and b"CR-074" in register
helical="88b6349646e0bb8febb20ba8ad1998407ecfe857"
arch="lib/public_situation_machine_turn_zero/architecture/"
assert b"mounted_wheel: nil" in read(helical,arch+"helical_next.ex")
assert b"fold: nil" in read(NATIVE,arch+"first_xt_lineage.ex")
assert b"bound_intervals: nil" in read(NATIVE,arch+"at_rest_receiving_course.ex")
operating=json.loads(read(helical,"docs/architecture/inspectioning/one-working-machine/operating-witness.json"))
body_source="a7606b92d1715c720ce7d2bb33d630ee0df04de1"
native_body=json.loads(read(body_source,"docs/engineering/hardening-appliance-hallway/gobbs-groundward-upstanding/plate.json"))
prior=archive("cr168-xxv/head-tail/evidence.json")
view=archive("cr168-xxv/view-b/evidence.json")
stage=archive("stage-lily-cr167-xxv.json")
cal=archive("cr168-xxv/calibrationing/evidence.json")
scissors=archive("reciprocal-workshop/scissors-gauge-bar-witness.json")
four=json.loads(read(BASE,"docs/architecture/inspectioning/one-working-machine/round-one/head-tail-evidence.json"))["circle"]["registered_four"]
g=prior["centers"]["G"]
k=prior["centers"]["K"]
geometry=prior["one"]["fixed_datum"]
zero,seat,p=[geometry[name] for name in ("zero","seat","sacral")]
w=prior["apertures"]["W"]
r_g=prior["centers"]["r_ground"]
plus_z=[0,0,1]
front_rim=plus(g,plus_z,r_g)
bar_plane=plus(g,plus_z,2)
front_nodes=[g,zero,front_rim,bar_plane]
front_halfs=[front_nodes[1:3],front_nodes[2:4]]
assert [dist(*section) for section in front_halfs]==[.5,.5]
assert all(abs(dist(*map(chart,section))-.5)<1e-12 for section in front_halfs)
far_rim=plus(g,plus_z,-r_g)
down=prior["centers"]["courses"]["down"]
assert down["forward"]["t"]>1
ground_hit=down["forward"]["point"]
ground_shift=F(1,65)
p_shift=F(1,120)
remaining=F(2,100)-ground_shift
assert F(24,13)*p_shift==ground_shift
alternative=plus(p,plus_z,float(p_shift))
alternative_hit=plus(w,sub(alternative,w),float(F(24,13)))
assert abs(dist(alternative_hit,far_rim)-.5)<1e-12
assert abs(dist(ground_hit,far_rim)-float(F(1,2)+ground_shift))<1e-12
assert dist(inverse(chart(ground_hit)),ground_hit)<1e-12
# Registered FOUR crosses the Monitor at its W height.
four_uv = four["face"]
leg = sub(four_uv[3],four_uv[0])
four_t = (k[2]-four_uv[0][2])/leg[2]
intercept = plus(four_uv[0],leg,four_t)
assert 0<four_t<1 and abs(intercept[1]-w[1])<1e-12
four_chord = 2*sqrt(prior["centers"]["r_bar"]**2-(intercept[1]-k[1])**2)
assert abs(four_chord-four["chord_length"])<1e-12
assert abs(min(q[1] for q in four_uv)-four["ground_gap"])<1e-12

s=Sheet("22","TWO Groundward HALFs","Equal lengths · opposite-side control")
s.view("A plan · −Z left, +Z right",
       [trace([g,zero],"quiet"),trace(front_halfs[0],"teal"),trace(front_halfs[1],"violet"),
        trace([ground_hit,far_rim],"red",True)],
       lambda q:(q[2],q[0]),[("G",g,4,-6),("ZERO",zero,-15,18),
                           ("rim",front_rim,-9,-8),("Bar",bar_plane,-11,18),("far MISS",ground_hit,-5,-8)])
s.view("B reciprocal · −YB right", [trace(list(map(chart,step[::-1])),color,dash)
       for step,color,dash in [(front_halfs[0],"teal",False),(front_halfs[1],"violet",False),
                                ([far_rim,ground_hit],"red",True),([g,zero],"quiet",False)]],
       lambda q:(-q[1],q[0]),[("ZERO",chart(zero),-15,18),("rim",chart(front_rim),-10,-8)])
s.note("Signed axial intervals · EX-TENTS",[
    "WORLD ZERO → monitorward rim · +.50 Z.",
    "Monitorward rim → Bar plane · +.50 Z.",
    "Exact reverse · −.50 Z each, reversed order.",
    "The far-rim MISS is on the opposite side.",
    "The two HALF offices need one tracked mark.",
])
s.save("xxv-22-halfs.svg")

tails=operating["route"]["ribbon"]
tail=tails[-1]
tip=operating["route"]["cobAtTable"]
table=operating["route"]["table"]["center"]
frame=[tail["width"],tail["up"],tail["normal"]]
point=tail["point"]
assert abs(dot(cross(*frame[:2]),frame[2])-1)<1e-12
sides=[plus(point,tail["up"],side*.01) for side in (-1,1)]
r58=[]
for endpoint in sides:
    delta=sub(endpoint,point)
    bd=vector_b(delta)
    coordinates=orthogonal_coordinates(delta,frame)
    assert abs(dot(delta,[1,0,0]))<1e-12
    assert abs(dot(bd,[1,0,0]))<1e-12
    assert dist(rigid_round_trip(delta,frame),delta)<1e-12
    assert dist(inverse(chart(endpoint)),endpoint)<1e-12
    r58.append(dict(A=endpoint,B=chart(endpoint),delta_A=delta,delta_B=bd,local=coordinates))
assert abs(point[0]-table[0]-.90)<1e-12 and abs(dist(tip,point)-1)<1e-12

purchases=scissors["authored_turns"][1]["purchases"]
purchase_checks={}
for name in ("here","over_across"):
    def points(entry):
        return entry if isinstance(entry,list) else [entry["from"],entry["toward"]]
    a=points(purchases["A"][name])
    b=points(purchases["B"][name])
    delta=sub(a[1],a[0])
    assert abs(length(delta)-.01)<1e-12
    assert max(dist(chart(a0),b0) for a0,b0 in zip(a,b))<1e-12
    purchase_checks[name]=dict(A=a,B=b,A_return=a[::-1],B_return=b[::-1],
                               direction_A=delta,direction_B=vector_b(delta),
                               R58_probe_coordinates=orthogonal_coordinates(delta,frame))
assert purchases["A"]["pinning"] is None
allowance=[F(9,100),F(1,100),F(13,10),F(1,100),F(9,100)]
assert sum(allowance)==F(3,2)
assert F(9,10)-2*F(1,100)==F(88,100)
s=Sheet("23","COB Tip · two .01s","Source frames alongside proposed allowance")
s.view("R58 terminal section · width and UP",
       [loop(tail["vertices"],"violet"),trace(sides,"red"),trace([point],"teal")],
       lambda q:(dot(sub(q,point),frame[0]),dot(sub(q,point),frame[1])),
       [("−.01",sides[0],9,-5),("+.01",sides[1],9,10)],height=150)
s.view("R58 Tail → COB, beside Table datum",
       [trace([table,point],"quiet"),trace([point,tip],"teal")],front,
       [("Table",table,-35,-5),("Tail",point,4,-5),("COB",tip,5,5)])
s.note("True local frames and return",[
    "R58 width −Z · UP +Y · normal +X.",
    "Opposing .01 UP sides · 0 along ACROSS.",
    "Independent .01 HERE ends at Road Tail.",
    "Independent .01 OVER ACROSS ends at Glass.",
    "Chart inverse keeps both source endpoints.",
    "No registered common loaded Tip patch.",
])
s.note("Two distinct arithmetic comparisons",[
    ".90 − .01 − .01 = .88 · CR-074.",
    ".09 + .01 + 1.30 + .01 + .09 = 1.50.",
    ".01 WITHIN each .10 allowance.",
    "Bar height Y and Ground XZ differ.",
    "No supported transport binds those totals.",
])
s.save("xxv-23-tip.svg")

hips_record=next(x for x in native_body[0]["paths"] if x["id"]=="hips")
left,p_in,right=hips_record["native"]
assert dist(p_in,p)<1e-12
assert all(dist(a,b)<1e-12 for a,b in zip([left,right],geometry["hips"].values()))
hip_mid=midpoint(left,right)
hip_axis=unit(sub(right,left))
sacral_to_chord=plus(left,hip_axis,dot(sub(p,left),hip_axis))
footing=dist(p,sacral_to_chord)
assert footing>0
body_paths=[trace([left,p,right,left],"teal"),trace([p,sacral_to_chord],"quiet",True)]
s=Sheet("24","Sacral THREE · signed return","Hips and sacral P stay at filed points")
s.view("A transverse · original L → P → R",body_paths,front,
       [("L",left,4,-5),("P",p,5,3),("R",right,-16,-5)])
s.view("A side · W→P and Ground extension",
       [trace([w,p],"teal"),trace([p,ground_hit],"red",True),trace([ground_hit,far_rim],"red"),
        trace([k,p],"violet"),trace([p,g],"quiet",True)],
       side,[("W",w,5,4),("P",p,5,-3),("far cut",ground_hit,5,6),("G",g,5,6)])
s.note("Original and detached comparison",[
    f"Actual P · Z={p[2]:.3f}.",
    "W→P extension · t=24/13.",
    "Reverse parameter · −11/13.",
    "Actual far gap .515385 · alternative .50.",
    "Detached P shift +1/120 in Z.",
    "Ground shift +1/65 · .02 leaves .004615.",
])
s.note("Separate localities",[
    "K to P is normal to Bar plane.",
    "W to P and P to G have separate directions.",
    "Sacral THREE does not furnish FOUR.",
    "Hips and P need actual loaded support.",
])
s.save("xxv-24-sacral.svg")

receivers=cal["receivers"]["A"]
a,b=[ray[-1] for ray in receivers]
receiver_delta=sub(b,a)
sep=length(receiver_delta)
reference=3.5
assert abs(sep-3.506434717063191)<1e-12
assert abs((k[1]+w[1])/2-1.75)<1e-12
assert abs((1+2.5)/2-1.75)<1e-12
room=sub(stage["gallery"]["pocketing"]["point"],geometry["eye"])
assert abs(room[1])<1e-12
s=Sheet("25","ROOMING and 3.50","Vertical arithmetic and 3D receiver separation")
s.view("A elevation · two retained UP courses",
       [trace(receivers[0],"teal"),trace(receivers[1],"violet"),trace([a,b],"red",True)],
       side,[("NINTH",a,6,2),("Wall",b,6,2)])
s.view("B reciprocal · same receiver separation",
       [trace(list(map(chart,ray[::-1])),color) for ray,color in zip(receivers,["teal","violet"])],
       lambda q:(q[1],-q[2]),[("NINTH",chart(a),6,2),("Wall",chart(b),6,2)])
s.note("Different metrics · EX-TENTS",[
    "ROOMING /01 approach is horizontal.",
    "(1.10 + 2.40) / 2 = 1.75 height.",
    "Candidate 1.00–2.50 keeps midpoint.",
    "2 × 1.75 = 3.50 numerical comparison.",
    f"3D distance {sep:.6f} · residual {sep-reference:.6f}.",
    "Finite Doll misses survive both charts.",
])
s.save("xxv-25-rooming.svg")

s=Sheet("26","Same COB · held return","Projectioning TOWARD Groundward")
conjoint=[trace([w,p],"teal"),trace([p,k],"violet"),trace([p,g],"quiet",True),
          trace(front_halfs[0],"teal"),trace(front_halfs[1],"violet"),loop(four["face"],"red",True)]
s.view("A section · same source stations",conjoint,side,
       [("W",w,6,-5),("P",p,6,-5),("K",k,6,-2),("G",g,6,-4)])
s.view("B return · separate finite origins",
       [trace(list(map(chart,line[::-1])),c,d) for line,c,d in conjoint],
       lambda q:(-q[1],-q[2]),[("P",chart(p),6,-4),("G",chart(g),6,-4)])
s.note("ONE movement at a time",[
    "HEAD holds · HALF OVER ACROSS.",
    "Deliberate release; TAIL advances.",
    "Same mark would return through sacral P.",
    "No measured HALF office-transfer point.",
    "Mounted Crossing and C1/C2 unbound.",
    "Bar MISS 1.315151 · straight Ribbon.",
])
s.note("Acquisition remains guarded",[
    "Whole ONE OUT · PRETEND comparator.",
    "HALF OUT toward UP BY ONE.",
    "Ground PRETEND and real Ceiling differ.",
    "Asymptotic limit adds no acquired TURN.",
    "Keep Cross LOCK, Detent and release apart.",
])
s.save("xxv-26-conjoint.svg")

out=dict(sources=SOURCES,
         halves=dict(A=front_halfs,reciprocal_B=[list(map(chart,sec[::-1])) for sec in front_halfs[::-1]],
                    nodes_A=front_nodes,far_rim=far_rim,measured_half_office_transfer=None),
         tip=dict(R58_tail=tail,R58_basis_A=frame,R58_basis_B=list(map(vector_b,frame)),
                  R58_signed_sides=r58,R58_cob=tip,R58_table=table,prior_exact_purchases=purchase_checks,
                  proposed_allowance=list(map(str,allowance)),physical_transport=None),
         sacral=dict(hips_A=[left,p,right],hips_B=list(map(chart,[left,p,right])),hip_midpoint=hip_mid,
                     sacral_off_hip_chord=footing,K_to_P=[k,p],W_to_P=[w,p],P_to_G=[p,g],
                     ground_actual=ground_hit,ground_trial=alternative_hit,detached_P=alternative,
                     trial_shift="1/120",ground_shift="1/65",residual=str(remaining),attached_support=None),
         rooming=dict(direction_A=unit(room),receiver_delta_A=receiver_delta,receiver_delta_B=vector_b(receiver_delta),
                      receiver_distance=sep,reference_comparison=reference,residual=sep-reference,
                      prior_misses=view["view"]["finite_doll_margins"],mounted_relation=None),
         inherited=dict(four=four,recomputed_four_chord=four_chord,ground_and_bar=prior["centers"],one=prior["one"],
                        contacts=prior["contact"],holding=prior["guard"],native_new_turn=None))
(HERE/"evidence.json").write_text(json.dumps(out,indent=2,ensure_ascii=False)+"\n")
