"""Generate CR-173W reciprocal PRETEND plates."""
from hashlib import sha256
from html import escape
from math import atan, atan2, cos, degrees, dist, pi, sin, sqrt
from pathlib import Path
import json
import subprocess

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[5]
BASE = "3a480cff26a2526cb6deb32b5799b750dbb29b98"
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
        self.text(17, 28, f"CR-173W  /  XXV-{number}  ·  ROUND ONE", 14, "teal", 700)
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
    x,y,z = v
    return [x,z,-y]


def signed(points):
    assert all(dist(inverse(chart(p)),p)<1e-11 for p in points)
    return dict(A=points,B=list(map(chart,points)),inverse_B=list(map(chart,points[::-1])))


def turn_x(p, center, angle):
    x,y,z=sub(p,center)
    t=angle*pi/180
    return plus(center,[x,y*cos(t)-z*sin(t),y*sin(t)+z*cos(t)])


def norm_angle(u,v):
    return degrees(atan2(length(cross(u,v)),dot(u,v)))


def world_path_length(path):
    return sum(dist(a,b) for a,b in zip(path,path[1:]))


def box_run(base, end, lower, upper):
    """Closed line against finite box, in its own directed 0..1 phase."""
    lo,hi=0.,1.
    for p,q,a,b in zip(base,end,lower,upper):
        if abs(q-p)<1e-12:
            if not a-1e-12<=p<=b+1e-12:
                return None
        else:
            x,y=sorted(((a-p)/(q-p),(b-p)/(q-p)))
            lo,hi=max(lo,x),min(hi,y)
            if lo>hi+1e-12:
                return None
    return [lo,hi]


def stock_contacts(radial, x_span, boxes):
    result=[]
    for name,(lower,upper) in boxes.items():
        x=max(x_span[0],lower[0])
        if x>min(x_span[1],upper[0]):
            continue
        p=[x,*radial[0][1:]]
        q=[x,*radial[1][1:]]
        interval=box_run(p,q,lower,upper)
        if interval is not None:
            result.append(dict(stock=name,interval=interval,point=plus(p,sub(q,p),interval[0])))
    return result


def first_fold_contact(start, center, angle, boxes):
    xs=(start[0][0],start[1][0])
    radial=[start[0],start[3]]
    def at(t):
        return stock_contacts([turn_x(p,center,angle*t) for p in radial],xs,boxes)
    if at(0):
        return 0,at(0)
    for i in range(1,361):
        if at(i/360):
            left,right=(i-1)/360,i/360
            for _ in range(48):
                middle=(left+right)/2
                if at(middle): right=middle
                else: left=middle
            return right,at(right)
    return None,[]


h="docs/engineering/hardening-appliance-hallway/"
atlas="docs/architecture/inspectioning/one-working-machine/"
authority="1a2196c6f5df78912d73bd29bc91e37e1e331c97"
gov="32a7b49d90c0bbf77a81cb3467c00f652721f5dd"
historical="c95077cff36dd7f2788ef89ba1037f25008d011e"
native="f7d7c5c5f5f10435bc5cc5517b46c80d0cd1f261"
read(authority,"docs/correspondencing/cr173-w-seam-hip-points-push-pull-catching-the-cob-2026-12-22.md")
read(gov,h+"current-standing.md")
read("0d47e7a87701d1f4ec0db76c7c6dfca090d19de4",h+"bill-xxii-janusite-atlas/hip-xxv.md")
read("55ed61eaed5a498f46351ba46b5a404933cd6823",h+"wedging-needle/README.md")
read("5eb7a295e3cd9a6aa8d7c8528abeb5ec5c6c0575",
     "docs/correspondencing/conjoint-recommissioning-xxv-em-bodying-menting-table-sweep-macaroni-netting-rodding-2026-12-20.md")
for p in ("docs/machine-instructionings/inaugural-approach-source.txt",
          "docs/workshop-wedging-geometry-round-two.md",
          "lib/public_situation_machine_turn_zero/workshop/wedging_geometry.ex"):
    read(historical,p)
read(native,"lib/public_situation_machine_turn_zero/architecture/transverse_regarding.ex")
read(native,"lib/public_situation_machine_turn_zero/architecture/received_hailing.ex")
read(gov,"docs/correspondencing/conjoint-cob-furnishing-traversaling-reciprocal-standing-addendum-2026-12-16.md")
old=archive("cr170-xxv/evidence.json")
other=archive("cr173-xxv/evidence.json")
oag=archive("cr173-xxv/two-marks/evidence.json")
hip=archive("cr169-xxv/evidence.json")["seat"]["hip_native_and_situated"]
tip=read_json(BASE,atlas+"round-one/half-tip-evidence.json")["tip"]
record=read_json(BASE,atlas+"round-one/cr170.json")
wedging=record["fold"]["reliable"]
unmoved=wedging["native"]
boxes=record["fold"]["stock"]
civic=read_json(native,"priv/grounding/eighteenth/civic-registration.json")
old_civic=read_json("340ffc0285c8befd67a6ce23804b4ed8f599d04b",
                   "priv/grounding/eighteenth/civic-registration.json")
tail_old=read_json("382d981f923f7497448910d6b6b2bc39f69568c1",
                   atlas+"cr171-tail-b/evidence.json")["seventh"]

W=[3,2.4,-1]
K=[3,1.10,-1]
P=civic["registration"]["sacral"]
seat=civic["registration"]["seat"]
eye=civic["registration"]["eye"]
XT,YT=[hip["native"][k] for k in ("XT","YT")]
assert XT[1]==YT[1] and abs(dist(XT,YT)-.35)<1e-12
hips={}
for name in ("native","prepared","centered"):
    A,B=[hip[name][k] for k in ("XT","YT")]
    delta=sub(B,A)
    hips[name]=dict(chart=signed([A,P,B]),adopted_names=["XT","sacral","YT"],
                    YT_minus_XT_A=delta,YT_minus_XT_B=vec_b(delta),
                    midpoint=plus(A,delta,.5),span=length(delta),elevation=degrees(atan2(delta[1],sqrt(delta[0]**2+delta[2]**2))),
                    seat_relative_A=[sub(p,seat) for p in [A,P,B]])
assert abs(hips["prepared"]["YT_minus_XT_A"][1]-.05)<1e-12
assert dist(hips["native"]["midpoint"],hips["centered"]["midpoint"])<1e-12

U=old["civic_U"]["center"]
toes=[t["toe"] for t in old["civic_U"]["outer_and_inner_toes"]]
roles=["I11 Leading outer","I11 Trailing inner","I16 Leading inner","I16 Trailing outer"]
assert len(toes)==len(roles)==4
inner_gap=dist(toes[1],toes[2])
assert abs(inner_gap-old["civic_U"]["inner_distance"])<1e-12
# All landmarks retain their source addresses. A deliberately unsupported
# carried-point projection exposes the error of identifying the W and U axes.
fixed=[U,*toes,XT,YT,tip["cob"],eye]
flaps=[]
for t in wedging["trials"]:
    name=t["moving"]
    angle=t["angle"]
    start=t["start"]
    before=t["contacts"][0]
    fraction, contacts=first_fold_contact(start,W,angle,boxes)
    solved=angle*fraction
    assert abs(solved-before["degrees"])<1e-7
    assert contacts[0]["stock"]==before["stock"]
    end=[turn_x(p,W,angle) for p in start]
    inverse_result=[turn_x(p,W,-angle) for p in end]
    assert max(dist(a,b) for a,b in zip(start,inverse_result))<1e-12
    posts=[r for r in boxes if r.startswith("ROOMING")]
    assert not any(c["stock"] in posts for c in contacts)
    interrupted=[turn_x(p,W,solved) for p in start]
    snapshots=[]
    for frac in (0,fraction,.5,1,.5,fraction,0):
        moved=[turn_x(p,W,angle*frac) for p in start]
        wrong=[turn_x(p,W,angle*frac) for p in fixed[:5]]
        snapshots.append(dict(signed_angle=angle*frac,face=signed(moved),
                              fixed_registered_references=signed(fixed),
                              unsupported_W_carried_mark_trial=signed(wrong)))
    flaps.append(dict(side=name,stationary=t["fixed"],axis=signed(unmoved["seam"]),
                      start=signed(start),end_outside_authorized_sweep=signed(end),
                      at_first_contact=signed(interrupted),inverse=signed(inverse_result),
                      angle=angle,first_contact=contacts[0],first_degrees=solved,
                      prior_reverse_first=t["reverse_contacts"][0],ordered_reads=snapshots,
                      forced_U_displacement_at_first=dist(U,turn_x(U,W,solved)),
                      forced_U_displacement_at_end=dist(U,turn_x(U,W,angle))))
assert flaps[0]["stationary"]=="monitor" and flaps[1]["stationary"]=="here"

# Same prepared Bar sequence used to compare distinct held ends and signs.
bar=tail_old["bar"]
original=bar["approaching"]
push=[turn_x(p,original[0],27) for p in original]
pull=[turn_x(p,original[-1],-27) for p in original[::-1]]
push_return=[turn_x(p,original[0],-27) for p in push[::-1]]
pull_return=[turn_x(p,original[-1],27) for p in pull[::-1]]
assert max(dist(p,q) for p,q in zip(original[::-1],push_return))<1e-12
assert max(dist(p,q) for p,q in zip(original,pull_return))<1e-12
branch_diffs=[dist(p,q) for p,q in zip(push[::-1],pull)]
phase_gap=max(branch_diffs)
assert phase_gap>.1

# The filed civic Card is an ordinary Regard source. The floor crossing is
# a disqualifying control if that track is substituted for the actual COB route.
card=old_civic["card"]
curve=card["paths"][0]
assert card["signedBasis"] is None and card["signedTravel"] is None
assert len(curve)==35
segments=list(zip(curve,curve[1:]))
floor_crossings=[]
for i,(a,b) in enumerate(segments):
    for y,label in ((0,"Ground plane"),(.06*sqrt(2),"detached conservative radius")):
        if (a[1]-y)*(b[1]-y)<0:
            t=(y-a[1])/(b[1]-a[1])
            p=plus(a,sub(b,a),t)
            assert dist(plus(b,sub(a,b),1-t),p)<1e-12
            floor_crossings.append(dict(section=label,segment=i,t=t,reverse_t=1-t,
                                        point=signed([p]),descending=b[1]<a[1]))
assert len(floor_crossings)==4
turns=[norm_angle(sub(b,a),sub(c,b)) for a,b,c in zip(curve,curve[1:],curve[2:])]
largest=max(turns)
largest_index=turns.index(largest)+1
lower_mon=old_civic["registration"]["monitor"]["origin"][2]
monitor_sides=[lower_mon,-.99]
monitor_roots=[]
for i,(a,b) in enumerate(segments):
    for z in monitor_sides:
        if (a[2]-z)*(b[2]-z)<0:
            t=(z-a[2])/(b[2]-a[2])
            p=plus(a,sub(b,a),t)
            margin=min(p[0]-1.8,4.2-p[0],p[1]-1.5,3.3-p[1])
            monitor_roots.append(dict(segment=i,t=t,inverse_t=1-t,point=signed([p]),face_margin=margin))
assert not any(root["face_margin"]>=0 for root in monitor_roots)

# Source for the .01 scope and paired experiment retain different units/offices.
out=dict(
  seat=dict(fixed_seat=signed([seat]),sacral=signed([P]),eye=signed([eye]),
            W_axis=signed(unmoved["seam"]),Waist_axis=signed(unmoved["waist_seam"]),
            W_to_K=dist(W,K),W_to_sacral=dist(W,P),hips=hips,
            purchased_body_to_bar=None,lip_discrepancy=unmoved["lip_discrepancy"]),
  bar=dict(start=signed(original),push_compared=signed(push),pull_compared=signed(pull),
           push_exact_inverse=signed(push_return),pull_exact_inverse=signed(pull_return),
           push_fixed=original[0],pull_fixed=original[-1],angles=[27,-27],
           distinct_phase_max=phase_gap,matched_phase_residuals=branch_diffs,
           phase_scope="detached ordered source, independent of the A and B material occasions",
           owner_Tails=other["tails"]["filed_independent_fixture"],Hailing=other["tails"]["Hailing_scope"]),
  flaps=dict(withheld=signed(fixed),trials=flaps,
             another_registered_control=record["fold"]["axle"],
             K_alternatives=[dict(label=v["label"],angle=v["angle"],stock=v["sampled_first_stock_hit"])
                              for v in old["folds"]["alternatives"]],
             proposed_U_axis_mount=None),
  stitch=dict(invariant_by_appointment=True,point_proxy=signed([U]),outer_inner_labels=roles,
              proxy_toes=signed(toes),inner_separation=inner_gap,center_address=.50,outgoing_address=.52,
              authored=["Trailing 26","Leading 27"],eye_registration=None,
              four_material_contacts=None,proposed_material_localities=["first ZERO","U13 Common Stitch","second ZERO"]),
  tunnel=dict(card=card["id"],authority=card["authority"],curve=signed(curve),developed=world_path_length(curve),
              chord=dist(curve[0],curve[-1]),peak_turn=largest,peak_sample=largest_index,
              monitor_plane_controls=monitor_roots,floor_controls=floor_crossings,
              clearance_assumption="detached .12 square bound via radius .06 sqrt(2); no fitted TIP envelope",
              historical_net_length=tip["historical_net"],curved_elbow_trial=dict(
                  same=.01099252223283681,next=.0735950625464571,previous=-.004080398560046106,
                  reduced_radius_previous=.025919601439953893,minimum=.002),
              cob_table_mark=signed([tip["cob"]]),source_01=tip["earlier_source_01"],
              native_loaded_capture=None,ground_contact_allowed=False),
  OAG=dict(authored_order=[26,27],reciprocal_authored_order=[27,26],pretend_Bar_order=[27,26,25,24],cases=oag["common_reference_controls"],
           archived=oag["archived"],mounted_same_occurrence=None),sources=SOURCES,
)

s=Sheet("48","Hip Points and the W seam","Fixed Seat · B reads the signed elevation")
hip_trace=[trace(hips["native"]["chart"]["B"],"ink"),
           trace(hips["prepared"]["chart"]["B"],"violet",True)]
for p in hips["prepared"]["chart"]["B"]:
    hip_trace.append(trace([p],"red"))
s.view("Native pair and appointed YT-above-XT trial",hip_trace,
       lambda p:(p[0],-p[2]),[("YT",chart(hip["prepared"]["YT"]),-16,-8),
                               ("XT",chart(XT),4,-7),("P",chart(P),4,-7)],height=155)
s.view("A separate fixed Seat-to-W section",
       [trace(list(map(chart,[W,K,P,seat])),"teal"),trace([chart(P)],"red")],
       lambda p:(p[1],-p[2]),[("W",chart(W),-10,13),("K",chart(K),4,-7),("P",chart(P),4,-7)])
s.note("B keeps the bodily reference",[
    "Native hip heights match at 1.18.",
    "Prepared YT stands .05 EX-TENT above XT.",
    "In B, bodily UP is −Z′.",
    "W sits 1.30 above the working Waistband.",
    "Hip, sacral and Bar mount stay distinct.",
])
s.save("xxv-48-hips.svg")

s=Sheet("49","One flap at a time","Invariant COMMON STITCH")
for t,color in zip(flaps,("red","violet")):
    face=t["at_first_contact"]["B"]
    fixed_face=list(map(chart,unmoved[t["stationary"]]))
    s.view(f"{t['side'].upper()} alone · first stock boundary",
           [loop(face,color),loop(fixed_face,"teal"),trace([chart(W)],"ink")],
           lambda p:(p[1],-p[2]),[("W",chart(W),6,12)],height=176)
s.note("Same W axis, two different sweeps",[
    f"HERE first hits Seat-back at {abs(flaps[0]['first_degrees']):.6f}°.",
    f"Monitor first hits bar 01 at {flaps[1]['first_degrees']:.6f}°.",
    "Restore the first leaf before electing the other.",
    f"U proxy stands {wedging['U_to_axis']:.6f} from W axis.",
    "Actual Stitch, mounting and Toe paths open.",
])
s.save("xxv-49-flaps.svg")

s=Sheet("50","B’s PULL and the COB","Separate Bar and Tunnel comparisons")
s.view("Same Bar source · opposite held ends",
       [trace(list(map(chart,original)),"quiet",True),trace(list(map(chart,push)),"teal"),
        trace(list(map(chart,pull)),"red")],lambda p:(p[1],-p[2]),height=160)
s.note("Inverse belongs to the elected path",[
    f"Changing held end and sign differs by {phase_gap:.6f}.",
    "Restore the same held end and reverse its angle.",
    "B’s Hailing and Tail keep their own source.",
])
s.view("Civic tunnel line · the Ground control",
       [trace(list(map(chart,curve)),"teal"),
        trace([chart([3,0,-3.25]),chart([3,0,.10])],"quiet",True)]
       +[trace([f["point"]["B"][0]],"red") for f in floor_crossings if f["section"]=="Ground plane"],
       lambda p:(p[1],-p[2]),height=165)
s.note("A Regarding path is kept in scope",[
    "The civic line crosses Ground twice.",
    "It refuses substitution as the COB route.",
    "Elbow comparisons keep finite refusals.",
    "No fitted TIP clearance or automatic catch.",
    "The COB never touches Ground.",
])
s.save("xxv-50-cob.svg")
(HERE/"evidence.json").write_text(json.dumps(out,indent=2)+"\n")
