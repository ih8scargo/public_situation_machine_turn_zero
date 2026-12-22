"""Generate CR-168 reciprocal Head and Tail SVG Platings."""
from hashlib import sha256
from html import escape
from math import cos, dist, pi, sin, sqrt
from pathlib import Path
import json
import subprocess

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[5]
BASE = "bfff8e48eff6fd87295779dd9d373c59d86c5d18"
NATIVE = "03e356429609ce12a2f623da522b338eae709c64"
AUTHORITY = "efc0c6efc6356fe022c51a1d57a4e7d1711030b6"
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


def circle(center, radius, vertical):
    return [plus(center,[radius*cos(i*pi/32),
                         radius*sin(i*pi/32) if vertical else 0,
                         0 if vertical else radius*sin(i*pi/32)]) for i in range(65)]


command = "docs/correspondencing/conjoint-cr168-round-one-head-tail-two-centers-common-crossing-upstanding-one-2026-12-22.md"
assert b"ONE MOVEMENT AT A TIME" in read(AUTHORITY,command)
arch="lib/public_situation_machine_turn_zero/architecture/"
native = read(NATIVE,arch+"at_rest_recursive.ex")
assert b"down = {seating.issuing, seating.ground_course" in native
assert b"across = {seating.eye, seating.issuing}" in native
assert b"fold: nil" in read(NATIVE,arch+"first_xt_lineage.ex")
assert b"bound_intervals: nil" in read(NATIVE,arch+"at_rest_receiving_course.ex")
read(NATIVE,arch+"at_rest_restep.ex")
historical="c95077cff36dd7f2788ef89ba1037f25008d011e"
for file in ("lawful-acquisition","footings-accretion-folding"):
    read(historical,f"docs/architecture/geometry/{file}.md")
read(historical,"docs/elementary-round-four.md")

base = archive("cr168-xxv/evidence.json")
view = archive("cr168-xxv/view-b/evidence.json")
two = archive("cr168-xxv/two-squares/evidence.json")
stage = archive("stage-lily-cr167-xxv.json")
cal = archive("cr168-xxv/calibrationing/evidence.json")
cage = archive("cage-ray-cr161-xxv.json")
source = json.loads(read(NATIVE,"priv/grounding/twentieth/lawful-relationings.json"))
near_path = (HERE.parents[1]/"near-xxvi.json").relative_to(ROOT).as_posix()
near = json.loads(read("3303d50aab0f3bd8636a28562ddf6b92edf4d912",near_path))
datum=base["whole"]["point_datum"]
g, seat, zero, sacral, eye=[datum[key] for key in ("groundward","seat","zero","sacral","eye")]
w=cal["measurements"]["distinct_seam_throat"]
seam=cal["measurements"]["seam"]
squares=two["squares"]["A"]
ground, reliable, monitor = [squares[key] for key in ("ground","here","monitor")]
mc=[sum(pt[i] for pt in monitor)/4 for i in range(3)]
hc=[sum(pt[i] for pt in reliable)/4 for i in range(3)]
monitor_normal=[0,0,1]
k=plus(sacral,monitor_normal,dot(sub(seam[0],sacral),monitor_normal))
r_k=dist(*seam)/2
source_ground=source["frozen"]["groundward-foundations"]["paths"]
filed_g=source_ground["groundward-zero"][0][0]
g_rims=source_ground["landinging"]
r_g=dist(filed_g,g_rims[0][0])
assert g==filed_g and abs(r_g-1.5)<1e-12 and abs(r_k-2)<1e-12
assert dist(k,view["view"]["circle_center"])<1e-12
assert all(abs(dist(g,p)-r_g)<1e-12 for row in g_rims for p in row)
k_rim=circle(k,r_k,True)

# y=0 and z=-1 meet on an infinite line parallel to +X.
# The Monitor disk intersects that line in a finite chord. The Ground disk misses it.
common_axis_point=[g[0],g[1],k[2]]
half=sqrt(r_k*r_k-(k[1]-g[1])**2)
chord=[plus(common_axis_point,[1,0,0],sign*half) for sign in (-1,1)]
gap=dist(g,common_axis_point)-r_g
assert abs(gap-.5)<1e-12
assert all(abs(dist(k,p)-r_k)<1e-12 for p in chord)
assert all(dist(g,p)>r_g for p in chord)
assert all(abs(dist(chart(k),chart(p))-r_k)<1e-12 for p in chord)

courses={}
for name,ray,face,center,radius in [
    ("down",[w,sacral],ground,g,r_g),("across",[eye,w],monitor,k,r_k)]:
    a,rev=cut(ray,face),cut(ray[::-1],face)
    b=cut(list(map(chart,ray)),list(map(chart,face)))
    assert dist(a["point"],inverse(b["point"]))<1e-12
    assert abs(a["t"]+rev["t"]-1)<1e-12
    courses[name]=dict(ray_A=ray,forward=a,reverse=rev,B=b,rim_margin=radius-dist(center,a["point"]))
assert not courses["down"]["forward"]["finite_segment"] and courses["down"]["rim_margin"]<0
assert courses["across"]["forward"]["finite_segment"] and courses["across"]["rim_margin"]>0

paths=[trace(rim,"teal") for rim in g_rims]+[trace(k_rim,"violet"),trace(chord,"red",True)]
s=Sheet("15","TWO Circle CENTERs","Groundward Landinging and Bar Circle")
s.view("A plan · Ground circle vs plane crossing",paths,plan,
       [("G",g,6,-4),("Plane line / K chord",common_axis_point,-14,15)])
s.view("Monitor front · K and finite chord",
       [trace(k_rim,"violet"),trace(chord,"red",True),trace([k],"teal")],front,
       [("K",k,6,2)])
s.note("Finite extents · EX-TENTS",[
    f"Ground radius {r_g:.2f} · Bar radius {r_k:.2f}.",
    f"K chord {dist(*chord):.6f} along +X.",
    f"Ground rim misses plane line by {gap:.2f}.",
    f"Across at W · +{courses['across']['rim_margin']:.2f} to rim.",
    f"Down at Ground · t={courses['down']['forward']['t']:.3f} · MISS.",
    "HEAD / TAIL mounts remain open.",
])
s.save("xxv-15-circles.svg")

face_near=near["faces"]["c-pane-near"]
face_far=near["faces"]["c-pane-far"]
if isinstance(face_near,dict):
    face_near=face_near["corners"]
    face_far=face_far["corners"]
near_controls=stage["near"]["cuts"]
glass_near=[3,2.4,-1.034]
glass_far=[3,2.4,-1.025]
owner_pair={}
for key in ("alpha","beta"):
    item=near["rooms"][key]
    owner_pair[key]={name:item[name] for name in ("phase","receiver","sameOccurrence","commonOnGlass","probe")}
    assert not item["sameOccurrence"]
s=Sheet("16","Monitor and Near Glass","W and C · separate owner-local apertures")
fixtures=[loop(monitor,"violet"),loop(reliable,"teal"),loop(face_near,"red"),loop(face_far,"quiet",True),
          trace([eye,near_controls["A"]["ninth_near"]["point"]],"quiet")]
s.view("A section · reliable HERE and Monitor",fixtures,side,
       [("W",w,6,-4),("C",mc,6,-4),("Eye",eye,-25,-4)])
s.view("Reciprocal front B · −XB / −ZB",
       [trace(list(map(chart,l)),c,d) for l,c,d in fixtures],projected_b,
       [("W",chart(w),5,-5),("C",chart(mc),5,-5)])
s.note("Fixed landmarks · EX-TENTS",[
    "W · (3, 2.40, −1) · S-E-A-M.",
    "C · (3, .40, −1) · Monitor FOUR.",
    "HERE center · (3, 2.40, −3).",
    "Slate −1.035 · Glass −1.034 to −1.025.",
    "Neutral Eye: literal −.120 · NINTH −1.910.",
    "Both trial owner glasses MISS /02 probe.",
])
s.save("xxv-16-apertures.svg")

angles=[0,-45,-90]
orbit=[tilt(zero,g,-i) for i in range(91)]
stages=[tilt(zero,g,angle) for angle in angles]
wrong=tilt(zero,g,90)
assert dist(stages[-1],seat)<1e-12 and dist(wrong,seat)==2
assert dist(tilt(stages[-1],g,90),zero)<1e-12
assert dist(tilt(hc,w,-90),mc)<1e-12
assert max(min(dist(tilt(p,w,-90),q) for q in monitor) for p in reliable)<1e-12
p=Sheet("17","ONE · World ZERO and Axle","Groundward ONE and vertical ONE")
p.view("G-axis · signed candidate −90°",
       [trace(orbit,"violet",True),trace([zero,g,seat],"teal"),trace([g,wrong],"red",True)],
       side,[("ZERO",zero,5,4),("G",g,5,0),("Seat ONE",seat,5,3),("+90°",wrong,6,1)])
p.view("Inherited hinge at W · different support",
       [loop(reliable,"teal"),loop(monitor,"violet"),trace([w],"red")],
       side,[("W",w,6,-5),("C",mc,6,4),("HERE",hc,-32,12)])
p.note("Return and adverse sign",[
    "G→ZERO +Z rotates into G→Seat +Y.",
    "Apply +90° to recover carried ZERO.",
    "Opposite sign · 2.00 from Seat ONE.",
    "W hinge carries HERE into Monitor FOUR.",
    "First XT native fold remains NIL.",
])
p.save("xxv-17-one.svg")

p=Sheet("18","ONE movement at a time","HEAD Holding · TAIL advancing")
p.view("Historical Detent · carriage positions", [trace(view["detent"]["historical_first_slot_rail"],"teal")],
       side, height=150)
p.note("Documentary election controls",[
    "Both registrations may persist.",
    "HEAD holds UP OVER FROM HERE.",
    "TAIL advances DOWN UNDER FROM HERE.",
    "Conflict · keep the current election.",
    "Repeat · no duplicate CLICK or TURN.",
    "Reverse Regard · recover held pose.",
])
p.note("Evidence before material advancement",[
    "Local release and Cross LOCK independent.",
    "Historic 90° intermediate; 180° held.",
    "First prospective opening keeps prior pose.",
    "Second same-Pocketing PINNING confirms.",
    "One qualified receipt, then returned Regard.",
    "Native compound mount still unqualified.",
])
p.save("xxv-18-holding.svg")

contact=view["contact"]
incoming=contact["A_straight_trial"]
cp=contact["projected_plane"]["point"]
bar=contact["bar"]
cb=[cp[0],bar[0][1],bar[0][2]]
circuit=[incoming,[incoming[-1],cp],[cp,cb],bar]
p=Sheet("19","C1 / C2 · one occurrence","STRAIGHT AHEAD · no ordered mounted pair")
p.view("A section · original finite refusal",
       [trace(l,c,d) for l,c,d in zip(circuit,["teal","quiet","red","red"],[False,True,True,False])],
       side,[("Projected",cp,6,-7),("Bar",cb,6,4)])
p.view("B reciprocal · same input and refusal",
       [trace(list(map(chart,l[::-1])),c,d) for l,c,d in
        zip(circuit,["teal","quiet","red","red"],[False,True,True,False])],
       lambda q:(q[1],-q[2]),[("Bar",chart(cb),6,4)])
assert abs(dist(chart(cp),chart(cb))-contact["bar_miss"])<1e-12
# A frame transform applied to both entities preserves their separation;
# it cannot bind contacts from different poses.
pose_checks=[]
for angle in angles:
    gap_pose=dist(tilt(cp,g,angle),tilt(cb,g,angle))
    assert abs(gap_pose-contact["bar_miss"])<1e-12
    pose_checks.append(dict(angle=angle,gap=gap_pose))
p.note("Two configured sections still due",[
    f"Bar MISS · {contact['bar_miss']:.6f} EX-TENTS.",
    "Rigid common-frame trial preserves gap.",
    "Mixing separate phases proves no order.",
    "C1→C2 · reverse C2→C1 only if bound.",
    "One owner, mark, Holding and revision.",
    "Native bound_intervals stays empty.",
])
p.save("xxv-19-contacts.svg")

p=Sheet("20","Ground and Ceiling","Recursive Standing UP BY ONE")
p.view("ONE and signed Gauge axes in A",
       [trace([zero,g,seat],"teal")]+[trace(l,"violet",True) for l in cal["receivers"]["gauge_axes_A"].values()],
       side,[("ZERO",zero,5,3),("Ground",g,-33,15),("Seat",seat,5,4)])
p.note("Prospective ONE · acquired ONE",[
    "Ground PRETEND keeps the held frame.",
    "Real Ceiling contact requires evidence.",
    "Little ROUNDING Footings retain IDs.",
    "Asymptotic limit is a geometry result.",
    "Finite width can refuse an earlier fold.",
    "A qualified confirmation alone adds TURN.",
])
p.note("Prior local and material offices",[
    "PRETENDING FOR PRETENDING.",
    "PRETENDING FOR REAL · same ONE.",
    "Frame, fastening and Ground connection.",
    "PITTONING, RE-STOMPING, securing.",
    "Confirmed Landinging / newly acquired Ground.",
    "OAG remains FOR PRETENDING.",
])
p.save("xxv-20-ground.svg")

p=Sheet("21","Common Crossing · section","Conjoint sources and remaining fit")
combined=paths+[loop(reliable,"teal"),loop(monitor,"quiet"),trace([zero,g,seat],"red"),
                trace(courses["down"]["ray_A"],"violet",True),trace(courses["across"]["ray_A"],"teal")]
p.view("A conjoint section · +Z / +Y",combined,side,
       [("G",g,6,-4),("K",k,6,3),("W",w,6,-4)])
p.view("B reciprocal section · −YB / −ZB",
       [trace(list(map(chart,l[::-1])),c,d) for l,c,d in combined],
       lambda q:(-q[1],-q[2]),[("G",chart(g),6,-4),("K",chart(k),6,4)])
p.note("Hold the original identities",[
    "Two circle planes share a line only.",
    "No common finite disk contact.",
    "0° / 12° Bellows HIT; 24° / 36° MISS.",
    "Both UP receivers and Doll MISS carry.",
    "Need signed common receiver/support.",
    "Need same-occurrence travel and return.",
])
p.save("xxv-21-conjoint.svg")

out=dict(sources=SOURCES,
         centers=dict(G=g,K=k,r_ground=r_g,r_bar=r_k,ground_rims=g_rims,bar_rim=k_rim,
                      original_planes_A=[[0,1,0],[0,0,1]],common_plane_line_sample=common_axis_point,
                      bar_chord_A=chord,bar_chord_B=list(map(chart,chord[::-1])),
                      ground_radial_shortage=gap,finite_shared_receiver=None,courses=courses),
         apertures=dict(W=w,C=mc,HERE=hc,literal_entry=glass_near,literal_far=glass_far,near=near_controls,
                        A_ground=ground,A_reliable=reliable,A_monitor=monitor,
                        B_reliable=list(map(chart,reliable)),B_monitor=list(map(chart,monitor)),
                        owner_candidates=owner_pair,independent_locals=base["seated"]["independent_local_filed"]),
         one=dict(fixed_datum=datum,groundward_directed=[zero,g],seated_vertical=[g,seat],
                  trial_A=stages,trial_B=list(map(chart,stages)),opposite_A=wrong,returned_A=tilt(stages[-1],g,90),
                  W_signed_hinge=-90,G_trial_hinge=-90,native_installed_fold=None),
         contact=dict(earlier=contact,rigid_common_frame_tests=pose_checks,ordered_interval=None),
         guard=dict(historical=view["detent"]["historical_held_progress"],inherited=stage["guarded"],
                    conjoint_election_proof=None,actual_new_turn=None))
(HERE/"evidence.json").write_text(json.dumps(out,indent=2,ensure_ascii=False)+"\n")
