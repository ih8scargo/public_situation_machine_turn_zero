"""Generate CR-168 View B documentary Geometry comparisons."""
from hashlib import sha256
from html import escape
from math import cos, dist, pi, sin, sqrt
from pathlib import Path
import json
import subprocess

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[5]
BASE = "7fb45e5a37816caf4ea63ffb1b81994f625ca848"
NATIVE = "03e356429609ce12a2f623da522b338eae709c64"
OLD = "161fc1ba5b164e5d2e5464a97fbd65eea2c830d5"
AUTHORITY = "91607e8476c12367365746d4b97d9bad39caa6d9"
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


command = "docs/correspondencing/cr168-round-one-view-b-reciprocal-bearing-two-contacts-detent-2026-12-22.md"
read(AUTHORITY, command)
historical = "11643b9aa1a506ec9bdd71df797140e2bce7ad56"
history_path = "docs/engineering/hardening-appliance-hallway/view-b-remainders/README.md"
assert b"tenthCorner = nil" in read(historical, history_path)
historic = "c95077cff36dd7f2788ef89ba1037f25008d011e"
assert b"progress 1" in read(historic,"docs/elementary-round-four.md")
read(historic,"docs/architecture/geometry/segmentation-wedging-inspection-2026-11-15.md")
read("7c10250011bb79784f18f52d5438ae78712b8282",
     "docs/correspondencing/bill-seventeenth-reciprocal-re-stepping-addendum-2026-12-13.md")
arch = "lib/public_situation_machine_turn_zero/architecture/"
assert b"bound_intervals: nil" in read(NATIVE, arch+"at_rest_receiving_course.ex")
read(NATIVE, arch+"at_rest_restep.ex")
base_geometry = archive("cr168-xxv/evidence.json")
cal = archive("cr168-xxv/calibrationing/evidence.json")
two = archive("cr168-xxv/two-squares/evidence.json")
stage = archive("stage-lily-cr167-xxv.json")
slide = archive("slide-xxvi.json")
cage = archive("cage-ray-cr161-xxv.json")
axle = archive("square-axle-cr156/evidence.json")
datum = base_geometry["whole"]["point_datum"]
g, seat, s = [datum[k] for k in ("groundward","seat","eye")]
w = cal["measurements"]["distinct_seam_throat"]
monitor = two["squares"]["A"]["monitor"]
ground = two["squares"]["A"]["ground"]
centre = [sum(point[i] for point in monitor)/4 for i in range(3)]
collar = cal["collar"]
bearing = collar["A"]["ytToXt"]
b_bearing = collar["B"]["ytToXt"]
assert all(dist(chart(a),b)<1e-12 for a,b in zip(bearing,b_bearing))
axis = unit(sub(seat,g))
d = unit(sub(bearing[1],bearing[0]))
vertical_plane = cut(bearing, monitor)
assert vertical_plane is None and length(cross(d,axis))<1e-12
ground_cut = cut(bearing,ground)
from_b = cut(b_bearing,list(map(chart,ground)))
assert dist(g,ground_cut["point"])<1e-12 and dist(g,inverse(from_b["point"]))<1e-12
assert not ground_cut["finite_segment"]
assert abs(ground_cut["t"]+cut(bearing[::-1],ground)["t"]-1)<1e-12
plane_normal = [0,0,1]
offset = dot(sub(g,centre),plane_normal)
foot = plus(centre,plane_normal,offset)
assert abs(offset + 2)<1e-12 and abs(dot(sub(foot,g),axis)-.4)<1e-12

# Keeping only the direction permits a translation transverse to the axle.
offset_control = [plus(p,[.12,0,0]) for p in bearing]
off_ground = cut(offset_control,ground)["point"]
assert abs(dist(off_ground,g)-.12)<1e-12
paths = [loop(monitor,"quiet"),loop(ground,"teal",True),
         trace([g,seat,s],"teal"),trace([centre,foot],"red",True),
         trace(bearing,"violet"),trace([bearing[-1],g],"violet",True)]
p = Sheet("11","Bearing to Groundward","YT TOWARD XT · CENTER Axle test")
p.view("A plan · +X right, −Z up",paths,plan,
       [("Ground / Axle",g,6,3),("Monitor",centre,6,-6)])
p.view("A section · +Z right, +Y up",paths,side,
       [("PIN",bearing[-1],5,-3),("S",s,5,5),("Ground",g,5,15),("Monitor",centre,6,-6)])
p.view("B reverse section · −YB / −ZB",
       [trace(list(map(chart,l[::-1])),c,dash) for l,c,dash in paths],
       lambda q:(-q[1],-q[2]), [("Ground",chart(g),5,15)])
p.note("Fixed geometry · EX-TENTS",[
    "Monitor center to Axle · −2.00 along Z.",
    "Ground is −.40 Y from that Axle foot.",
    f"Ground on extended bearing · t={ground_cut['t']:.2f}.",
    "Bearing parallel to Monitor plane.",
    "Direction alone leaves lateral freedom.",
    "Mounted CENTER needs a named receiver.",
])
p.save("xxv-11-bearing.svg")

walls = cal["receivers"]
eye_line, wall_line = walls["A"]
gap = dist(eye_line[-1],wall_line[-1])
witness = walls["finite_controls"]
assert abs(gap-witness["longhouse_wall"]["distinct_from_opening"]) < 1e-12
margins = [witness["doll_forward"]["edge_margin"],witness["doll_inverse"]["edge_margin"],
           witness["longhouse_wall"]["from_perch"]["edge_margin"]]
assert all(x<0 for x in margins)
cc, radius = [slide["monitorCircle"][k] for k in ("center","radius")]
circle = [plus(cc,[cos(i*pi/32),sin(i*pi/32),0],radius) for i in range(65)]
up_wall = unit(sub(cage["a"]["cuts"]["longhouse"]["corners"][3],
                   cage["a"]["cuts"]["longhouse"]["corners"][0]))
ratio = dot([0,1,0],up_wall)
assert abs(ratio-sqrt(.5))<1e-12
# Orthographic comparison only. Keep the physical center and source circle unchanged.
wall_circle = [[dot(sub(q,cc),[1,0,0]),dot(sub(q,cc),up_wall),0] for q in circle]
center_slide = sub(cc,centre)
centered_square = [plus(q,center_slide) for q in monitor]
seam_drop = [0,cc[1]-w[1],0]
assert all(dist(plus(q,center_slide,-1),orig)<1e-12 for q,orig in zip(centered_square,monitor))
p = Sheet("12","VIEW B · two receivers","Same stock, independent optical offices")
rays = [trace(eye_line,"teal"),trace(wall_line,"violet"),
        trace([witness["doll_forward"]["point"]],"red"),
        trace([witness["longhouse_wall"]["from_perch"]["point"]],"red")]
p.view("A section · NINTH and LONGHOUSE",rays,side,
       [("Eye",eye_line[0],5,6),("NINTH",eye_line[-1],5,0),("Wall",wall_line[-1],7,4)])
p.view("B reverse · same two finite misses",
       [trace(list(map(chart,line[::-1])),c,dash) for line,c,dash in rays],
       lambda q:(q[1],-q[2]),[("NINTH",chart(eye_line[-1]),5,1),("Wall",chart(wall_line[-1]),6,5)])
p.note("Receiver separation and direct MISS",[
    f"Receiver separation · {gap:.6f}.",
    f"NINTH Doll · {margins[0]:.3f} / {margins[1]:.3f}.",
    f"Wall Doll · {margins[2]:.3f} both ways.",
    "VIEW A · FIVE–SIX–NINE.",
    "VIEW B · SIX–FIVE–NINE.",
    "TENTH fitted corner still open.",
])
p.view("Monitor · circle and signed Square slides",
       [trace(circle,"teal"),loop(monitor,"quiet",True),loop(centered_square,"violet",True)],
       front, [("C",cc,7,1)])
p.view("45° Wall-frame orthographic comparison",
       [trace(wall_circle,"violet")],front, height=165)
p.note("The original Circle stays fixed",[
    "Radius 2.00 · semiaxes 2.00 / 1.414.",
    "Square center trial +.70 Y; undo −.70.",
    "Seam drop −1.30 Y; undo +1.30.",
    "Actual View B optic and mounting open.",
])
p.save("xxv-12-receivers.svg")

m = cal["measurements"]
mouth = m["body_landmarks"]["mouth"]
slate = m["body_landmarks"]["slate"]
ray = [mouth,slate]
bar = m["bar"]
seam = m["seam"]
projected = m["monitor_plane_forward"]
port = projected["point"]
assert not projected["finite"]
assert abs(seam[0][2]-bar[0][2])<1e-12
assert abs(seam[0][1]-bar[0][1])<1e-12
gap_bar = dist(port,[port[0],bar[0][1],bar[0][2]])
gap_throat = dist(port,w)
assert abs(gap_bar-m["bar_gap"])<1e-12
p = Sheet("13","C1 and C2 · straight Ribbon","Candidate sections · finite order unresolved")
p.view("A longitudinal · FROM mouth TOWARD Bar",
       [trace(ray,"teal"),trace([slate,port],"teal",True),
        trace([w],"quiet"),trace([port,[port[0],bar[0][1],bar[0][2]]],"red",True),
        trace(bar,"red")],
       side,[("Mouth",mouth,-30,15),("Port",port,6,-8),("Bar",bar[0],6,1)])
p.view("B front · reciprocal plane comparison",
       [trace(list(map(chart,k)),c,dash) for k,c,dash in
        [(bar,"red",False),(seam,"quiet",True),([port],"teal",False),([w],"quiet",False)]],
       projected_b, [("Port",chart(port),7,-5),("Bar",chart(bar[-1]),4,-6)])
p.note("C1 exit → C2 entry",[
    "Return would read C2 before C1.",
    f"Extended Monitor cut · t={projected['t']:.6f}.",
    f"Gap to throat reference · {gap_throat:.5f}.",
    f"Finite Bar MISS · {gap_bar:.6f}.",
    "The drawn Bar and SEAM share a line.",
    "One support-plane cut gives no order.",
])
p.note("Both contacts require one occurrence",[
    "Record owner, revision, Holding and Line.",
    "Track signed normals and width edges.",
    "Require disjoint finite address intervals.",
    "C1/C2 mounts and Bump binding open.",
    "Native bound_intervals remains empty.",
])
p.save("xxv-13-contacts.svg")

# Historical Round FOUR example. Its recipe keeps two mounting purchases in the
# state; the visualization is the published first slot, not new native binding.
rail = [[3.8-.75*(1-cos(pi*i/64)),-3.25*cos(pi*i/64),5.2*sin(pi*i/64)] for i in range(65)]
p = Sheet("14","RE-CLASPING and Detent","Historical travel / present guarded scope")
p.view("Round FOUR · 0° → 90° → 180°", [trace(rail,"teal")],side,
       [("0°",rail[0],5,12),("90°",rail[32],-33,-4),("180°",rail[-1],5,-4)])
p.note("Historic engagement and release",[
    "Both lawful mounting purchases first.",
    "90° · intermediate travel, not held.",
    "180° · completed return derives detent.",
    "Deliberate local release at full extent.",
    "Free Regarding does not save travel.",
])
p.note("Current scope · separate conditions",[
    "PRETEND / Regard → qualified Cross LOCK.",
    "First prospective opening / Pocketing.",
    "Second same-Pocketing confirmation.",
    "Keep completed passage and CLICK distinct.",
    "C1/C2 and mounted CENTER unqualified.",
    "No automatic acquisition or new TURN.",
])
p.note("Prior Table and Bellows controls carry",[
    "Native tip / detached ordered inverse.",
    "Bellows 0° / 12° hit; 24° / 36° miss.",
    "BIG/LITTLE assignment stays open.",
    "Fixed SIX arc and Collar SIX differ.",
])
p.save("xxv-14-detent.svg")

result = dict(
    sources=SOURCES, chart={"offset":[3,5.02,.4],"matrix":[[1,0,0],[0,0,1],[0,-1,0]],"determinant":1},
    bearing=dict(A=bearing,B=b_bearing,ground_cut=ground_cut,B_ground_cut=from_b,
                 monitor_center=centre,monitor_normal_offset=offset,axle_normal_foot=foot,
                 monitor_does_not_intersect_line=vertical_plane is None,
                 shifted_parallel_ground_hit=off_ground,center_axle_stock=axle["axle"],
                 fixed_datum=datum,independent_filed=base_geometry["seated"]["independent_local_filed"],
                 acquired_center=None),
    view=dict(historic_A_order=[5,6,9],historic_B_order=[6,5,9],tenth_corner=None,
              two_receivers_A=walls["A"],two_receivers_B_reverse=walls["B_reverse"],
              separation=gap,finite_doll_margins=margins,
              circle_center=cc,circle_radius=radius,original_circle=circle,
              wall_orthographic_diagnostic=wall_circle,wall_minor_semiaxis=ratio*radius,
              square_center_trial=center_slide,square_seam_drop=seam_drop,mounted_optic=None),
    contact=dict(A_straight_trial=ray,projected_plane=projected,reverse_plane=m["monitor_plane_reverse"],
                 seam=seam,bar=bar,throat=w,throat_miss=gap_throat,bar_miss=gap_bar,
                 C1=None,C2=None,ordered_intervals=None,same_occurrence=None,bound_intervals=None),
    detent=dict(historical_first_slot_rail=rail,historical_held_progress=1,
                historical_intermediate_angle=90,current_contact_link=None,
                prior_guarded_synthetic=stage["guarded"],current_confirmed_turn=None),
    inherited=dict(table=two["table"]["detached_order"],arc=two["reference_arc"]["source_id"],
                   bellows=[{"angle":r["angle"],"margin":r["cuts"]["opening"]["A_forward"]["edge_margin"]}
                            for r in two["bellows"]["rows"]]),
)
(HERE/"evidence.json").write_text(json.dumps(result,indent=2,ensure_ascii=False)+"\n")
