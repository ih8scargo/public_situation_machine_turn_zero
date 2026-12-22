"""Generate CR-171 reciprocal PRETEND plates."""
from hashlib import sha256
from html import escape
from math import atan2, degrees, dist, pi, sqrt
from pathlib import Path
from itertools import permutations
import json
import subprocess

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[4]
BASE = "785469d62bd4efc2952dccab9e9bf3c5c0fa055e"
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
        self.text(17, 28, f"CR-171  /  XXV-{number}  ·  ROUND ONE", 14, "teal", 700)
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
    x, y, z = v
    return [x, z, -y]


def measure_angle(u, v):
    return degrees(atan2(length(cross(u, v)), dot(u, v)))


def framed(point, seat, heading, up):
    x = unit(cross(up, heading))
    axes = [x, cross(heading, x), heading]
    values = [dot(sub(point, seat), axis) for axis in axes]
    replay = [seat[i]+sum(q*axis[i] for q, axis in zip(values, axes)) for i in range(3)]
    assert dist(replay, point)<1e-12
    return {"local": values, "origin": seat, "axes": axes, "inverse": replay}


atlas = "docs/architecture/inspectioning/"
round_one = atlas+"one-working-machine/round-one/"
history = atlas+"machine-atlas/"
rodding = read_json(BASE, round_one+"cr170.json")["rodding"]
survey = archive("cr169-xxv/evidence.json")
closed = archive("cr169-xxv/footing-term/evidence.json")
cr170 = archive("cr170-xxv/evidence.json")
world = read_json(BASE, history+"source-world.json")
joint = read_json(BASE, history+"third/joints-witness.json")
gauge = archive("airiness-gauge-cr165-xxv.json")
gauge_office = read_json(BASE, atlas+"one-working-machine/fourteenth-gauge-office.json")
print_ref = "1b4fd3028b701cdc1dc6734d262c3f6e5cfd41b6"
read(print_ref, "docs/correspondencing/conjoint-cr171-pretending-from-here-seventh-detents-purchasing-2026-12-22.md")
read("7dd8d79546d58c41d14ae0b39cec1be9da4a43d1",
     "docs/engineering/hardening-appliance-hallway/gobbs-doll-groundward-regarding-source-report.md")
for source in ("inaugural-approach-source.txt", "round-four-source.txt"):
    read("c95077cff36dd7f2788ef89ba1037f25008d011e", "docs/machine-instructionings/"+source)
read("c95077cff36dd7f2788ef89ba1037f25008d011e",
     "docs/architecture/geometry/segmentation-wedging-inspection-2026-11-15.md")
for source in ("clasped_sections", "diorama", "inaugural", "at_rest_table_gauge"):
    read(BASE, "lib/public_situation_machine_turn_zero/architecture/"+source+".ex")

five = survey["common_fifth_A"]
tail = rodding["tail"]
G, W = [3,0,-3], [3,2.4,-1]
WG = [W[0],0,W[2]]
terminal_unit_ray = [tail[1],plus(tail[1],unit(sub(tail[1],tail[0])))]
rows = []
for row in survey["rows"]:
    door, post = row["door"], row["post"]
    q = cut(tail, door)
    qr = cut(tail[::-1], door)
    qb = cut(list(map(chart, tail)), list(map(chart, door)))
    if q:
        assert dist(inverse(qb["point"]), q["point"]) < 1e-11
        assert abs(qr["t"]+q["t"]-1)<1e-11
    prepared_a = row["joined_A"]
    prepared_b = [chart(p) for p in prepared_a[::-1]]
    assert all(dist(p, q)<1e-11 for p, q in zip(prepared_b,row["joined_B_return"]))
    at_height = [post[0][0], five[1], post[0][2]]
    rows.append(dict(id=row["id"], bearing_A=row["bearing"], bearing_B=vec_b(row["bearing"]),
                     post_A=post, post_B_return=list(map(chart,post[::-1])),
                     door_A=door, door_B=list(map(chart,door)), floor_A=row["floor"],
                     finite_tail_cut_A=q, finite_tail_cut_B=qb, reversed_tail_cut_A=qr,
                     terminal_unit_cut_A=cut(terminal_unit_ray,door),
                     forward_extrapolated_face=bool(q and q["t"]>1 and q["finite_face"]),
                     line_A=prepared_a, line_B_return=prepared_b,
                     FIVE_to_same_height_Post_B=[chart(five),chart(at_height)],
                     FIVE_to_Post_gap=dist(five,at_height), nearest_ring=row["nearest_ring_index"],
                     post_to_ring_gap=row["post_to_ring_gap"], ring_gaps=row["all_ring_gaps"],
                     reverse_finite_Wedge=row["reverse_fifth_to_wedge"],
                     mounted_receiver=row["mounted_receiver"]))
assert [r["id"] for r in rows if r["forward_extrapolated_face"]]==["ROOMING/01"]

selected = rows[0]
C = selected["finite_tail_cut_A"]["point"]
assert abs(selected["terminal_unit_cut_A"]["t"]-rodding["extrapolated_door"]["door_cut"]["t"])<1e-12
F = selected["post_A"][0]
slate = next(item for item in world["gallery"] if item["id"]=="Gallery Door / native Slate opening")
slate_cut = cut(tail,slate["points"])
slate_cut_b = cut(list(map(chart,tail)),list(map(chart,slate["points"])))
assert dist(inverse(slate_cut_b["point"]),slate_cut["point"])<1e-12
assert not slate_cut["finite_face"]
incoming = sub(tail[1],tail[0])
pointer = sub(F,C)
down, up = [0,-1,0], [0,1,0]
vertical = dot(pointer,down)
horiz_ray = plus(pointer,down,-vertical)
horizontal = length(horiz_ray)
door_u = unit(sub(selected["door_A"][1],selected["door_A"][0]))
normal = cross(door_u,up)
assert abs(dot(pointer,normal)) < 1e-12
control_rays = dict(filed_pointer=pointer, exact_45=plus(horiz_ray,down,horizontal),
                    opposite_departure=plus([x*vertical for x in unit(horiz_ray)],down,horizontal),
                    reversed_vertical=plus(horiz_ray,up,vertical))
controls = {}
for name, direction in control_rays.items():
    from_down = measure_angle(direction,down)
    endpoint = plus(C,direction)
    direction_b = vec_b(direction)
    assert abs(measure_angle(direction_b,vec_b(down))-from_down)<1e-12
    rev = measure_angle([-x for x in direction],up)
    assert abs(rev-from_down)<1e-12
    controls[name] = dict(direction_A=direction,direction_B=direction_b,end_A=endpoint,
                          end_B=chart(endpoint), angle_from_down=from_down,
                          reverse_angle_from_up=rev, departure=from_down-45,
                          turn_to_up=measure_angle(direction,up), miss_to_F=dist(endpoint,F))
ground_t = -tail[0][1]/incoming[1]
ground_point = plus(tail[0],incoming,ground_t)

costs = [r["ring_gaps"] for r in rows]
best = min(permutations(range(8)),key=lambda order:sum(costs[i][j] for i,j in enumerate(order)))
best_cost = sum(costs[i][j] for i,j in enumerate(best))
assert tuple(x+1 for x in best)==(8,7,6,5,4,3,2,1)
ring_ground = [[x,0,z] for (x,_,z), _ in survey["ring_rises"]]
ring_W = [dist(p,WG) for p in ring_ground]
assert [round(q,6) for q in ring_W] == [
    2.5,3.239235,3.5,3.239235,2.5,1.416813,.5,1.416813
]
assert all(abs(dist(r["post_A"][0],G)-4.6)<1e-12 for r in rows)
phases = []
seat = [3,1,-3]
eye = world["eye"]
W_seam = joint["seam"]["axle"][1]
for index in (5,6,5):
    row = rows[index]
    phase = {}
    for name, point in (("same_W_seam",W_seam),("selected_mark",survey["rows"][index]["mark"])):
        a = framed(point,eye,row["bearing_A"],up)
        b = framed(chart(point),chart(eye),row["bearing_B"],vec_b(up))
        assert dist(a["local"],b["local"])<1e-12
        phase[name] = {"A":a,"B":b}
    phases.append(dict(rooming=row["id"],eye_A=eye,eye_B=chart(eye),seat_A=seat,**phase))
assert phases[0]==phases[-1]
difference = sub(phases[1]["same_W_seam"]["B"]["local"],phases[0]["same_W_seam"]["B"]["local"])

region = world["seventh"][0]
assert region["id"]=="cb:EIGHT-region-7" and region["stations"]==[24,28]
nodes = region["points"][:4]
chords = [dist(a,b) for a,b in zip(nodes,nodes[1:])]
center = [3,3.6,-3]
radii = [dist(center,p) for p in nodes]
assert all(abs(r-1.3)<1e-12 for r in radii)
arc_steps = [1.3*measure_angle(sub(a,center),sub(b,center))*pi/180 for a,b in zip(nodes,nodes[1:])]
assert all(dist(inverse(chart(p)),p)<1e-12 for p in nodes)

reference = gauge["addresses"][12]["views"]["0"]["A"][1]["reference"]
plane = [6,3.02,-2]
gsrc = gauge_office["returnSection"]
gauge_ray = [gsrc["fromThere"],gsrc["towardTwo"]]
g_dir = sub(gauge_ray[1],gauge_ray[0])
g_t = (plane[1]-gauge_ray[0][1])/g_dir[1]
g_cut = plus(gauge_ray[0],g_dir,g_t)
g_rev = plus(gauge_ray[1],g_dir,g_t-1)
assert dist(g_cut,g_rev)<1e-12 and g_t<0
g_radial = unit(sub(reference,plane))
a04 = []
for p in gauge["addresses"][12]["views"]["0"]["A"]:
    delta = dot(sub(p["point"],reference),g_radial)
    assert abs(delta-p["delta"])<1e-12
    a04.append(dict(name=p["bearing"], A=p["point"], B=chart(p["point"]), delta=delta,
                    inverse_delta=-delta))
gauge_phases = [
    framed(reference,eye,rows[index]["bearing_A"],up) for index in (5,6,5)
]
assert gauge_phases[0]==gauge_phases[-1]

detents = {
    "inaugural": {"owner":"inaugural_operation","phase":"across and appointed completed NAV endpoint","readback":"detent_witness: course, distance, completed NAV; no RE-STEP"},
    "drawer": {"owner":"diorama_operation","phase":"CH and COB slots nominated; progress=1; 180 degree completed course","release":"clears detent and retains progress"},
    "controls": [
        {"case":"one alone","result":"a single historical readback has no second named contact"},
        {"case":"mismatched timing","result":"NAV completion and drawer travel are separately registered; no common clock or phase"},
        {"case":"opposite bearing","result":"view transform retains source identities and cannot close a contact"},
        {"case":"withheld","result":"neither election; at rest accepted as a comparison outcome"},
        {"case":"exact Return","result":"same prepared reference coordinates; no token, receipt or event replay"},
    ],
    "mounted_pair":None, "audible_pair_recording":None,"tone":"YELLOW",
}
out = dict(
    units=dict(length="EX-TENT",angle="degree",t="normalized directed interval"),
    charts=dict(point_B="x+3,z+5.02,.4-y", vector_B="x,z,-y"),
    purchase=dict(five_A=five, five_B=chart(five), rows=rows,
                  B_first_loci=list(map(chart, [five,selected["post_A"][-1],F,C,tail[-1],tail[0]])),
                  receiver_chain="scope-separated, interrupted at unsupported joins",
                  C_A=C,C_B=chart(C),F_A=F,F_B=chart(F), vertical=vertical,horizontal=horizontal,
                  direction_turn=measure_angle(incoming,pointer),
                  incoming_from_down=measure_angle(incoming,down),
                  incoming_from_down_B=measure_angle(vec_b(incoming),vec_b(down)),
                  direction_turn_B=measure_angle(vec_b(incoming),vec_b(pointer)),
                  reverse_turn_B=measure_angle(vec_b([-x for x in pointer]),vec_b([-x for x in incoming])),
                  straight_ground_A=ground_point,straight_ground_B=chart(ground_point),
                  straight_ground_gap=dist(ground_point,F), controls=controls, mounted_File_File=None,
                  prior_folder=cr170["rodding"]["folder"], retained=closed["footing"],
                  retained_U3=survey["seat"]["unchanged_U3"],
                  retained_Pan_crossing=rodding["corridor"]["pan_occupied"],
                  slate_door=dict(A=slate, B=list(map(chart,slate["points"])),
                                  Tail_cut_A=slate_cut,Tail_cut_B=slate_cut_b),
                  appointed_gallery_size=[4,4],inter_Door_material_map=None),
    regarding=dict(G=G,W=W,W_ground=WG,ring_radius=1.5, bar_center=[3,1.1,-1],bar_radius=2,
                   ring_ground_A=ring_ground,ring_ground_B=list(map(chart,ring_ground)),
                   ring_W_distances=ring_W,bar_diameter_A=[survey["diameter"][k] for k in ("lower","upper")],
                   common_disk_intersection=False,ring_to_bar_planes_intersection_line_gap=2-1.5,
                   independent_assignment=[x+1 for x in best],assignment_sum=best_cost,
                   six_extra=costs[5][2]-costs[5][1], O2_O3_actual_link=None,
                   phases=phases, B_view_coordinate_difference=difference, fixed_seat=seat,
                   bearing_change=measure_angle(rows[5]["bearing_A"],rows[6]["bearing_A"])),
    stationing=dict(source=region["id"],endpoints_A=nodes,endpoints_B=list(map(chart,nodes)),
                    endpoint_order=[24,25,26,27], B_reverse=list(map(chart,nodes[::-1])),
                    B_reverse_order=[27,26,25,24],chords=chords,arc_steps=arc_steps,developed=sum(arc_steps),
                    A_center=center,B_center=chart(center),radius=1.3, native_pan_station24_A=[3.18,1.04,-3.02],
                    signed_depth_above_A04_plane=[p[1]-plane[1] for p in nodes],
                    native_pan_station24_margin=survey["seat"]["native_station_24_margin"], historical_compare_angle=degrees(atan2(1,sqrt(2))),
                    historical_compare_departure=degrees(atan2(1,sqrt(2)))-45),
    OAG=dict(plane_A=plane,plane_B=chart(plane),normal_A=up,normal_B=vec_b(up),
             reference_A=reference,reference_B=chart(reference),proxy_samples=a04,
             ray_A=gauge_ray,ray_B=list(map(chart,gauge_ray)),cut_A=g_cut,cut_B=chart(g_cut),
             t=g_t,reverse_t=1-g_t, inverse_cut_A=g_rev,reference_views=gauge_phases,
             seatback=gauge["seat_back"],same_occurrence_measured_COB=None),
    detents=detents, straight_SIX_A=rodding["straight_SIX"],
    straight_SIX_B_return=list(map(chart,rodding["straight_SIX"][::-1])),sources=SOURCES,
)

s=Sheet("38","Purchasing Angle","The /01 comparison returned FROM B")
paths = [trace(list(map(chart,tail)),"ink"),trace(list(map(chart,[tail[1],C])),"quiet",True),
         trace(list(map(chart,[C,F])),"red"),trace(list(map(chart,selected["post_A"][:2])),"teal"),
         trace([chart(C),chart(plus(C,up,1.2))],"violet",True)]
s.view("Side projection · Tail, Pointer and Post",paths,lambda p:(p[0],-p[2]),
       [("C",chart(C),10,-5),("F",chart(F),-18,1),("Tail",chart(tail[0]),-10,-7)])
s.note("DOWN from C, then UP at F",[
    f"Pointer {controls['filed_pointer']['angle_from_down']:.6f}° from DOWN.",
    f"Departure {controls['filed_pointer']['departure']:+.6f}°; reverse from UP.",
    f"Turn into UP {controls['filed_pointer']['turn_to_up']:.6f}°.",
    f"Tail to Pointer {out['purchase']['direction_turn']:.6f}°.",
    f"Straight Tail to Ground misses F by {dist(ground_point,F):.6f}.",
])
s.note("Separate controls",["Equal run and drop give 45° and 135°.",
    "Swapped run and drop give 45.539177°.",
    "C lies on the extended Tail, past its end.",
    "The actual angled File File stays open."])
s.save("xxv-38-purchasing.svg")

s=Sheet("39","Same NINTH reference","Fixed Eye · /06 → /07 → /06")
local_a=phases[0]["same_W_seam"]["B"]["local"]
local_b=phases[1]["same_W_seam"]["B"]["local"]
origin=[0,0,0]
for title,p in [("/06 · first Regard",local_a),("/07 · second Regard",local_b),("/06 · exact Return",local_a)]:
    s.view(title,[trace([origin,p],"teal"),trace([origin],"ink"),trace([p],"red")],
           lambda q:(q[0],q[2]),height=106,fixed_bounds=[[-2,0,-2],[.1,0,.1]])
s.note("Matched world point, changed view",[
    f"B-local change, across {difference[0]:+.6f}.",
    f"Depth {difference[2]:+.6f}. UP stays fixed.",
    "W lies behind both named headings.",
    "Exact /06 Return restores the first view.",
    "O2/O3 identity remains to be furnished.",
])
s.save("xxv-39-regarding.svg")

s=Sheet("40","SEVENTH · Stations 24–27","Three finite intervals and two Detent offices")
station_paths=[trace(list(map(chart,nodes)),"teal")]
station_paths.extend(trace([chart(p)],"red") for p in nodes)
s.view("Signed B plan · read back 27 → 24",station_paths,lambda p:(p[0],p[1]),
       [(str(i),chart(p),-14,10) for i,p in zip(range(24,28),nodes)])
s.note("Independent physical references",[
    f"SEVENTH developed length {sum(arc_steps):.6f}.",
    "The native Pan Station 24 refuses at −.15.",
    "A04 mark at 45° has its own Table plane.",
    f"Filed Gauge ray plane root t={g_t:.2f}.",
    "Same-occurrence COB mark stays open.",
])
s.note("Clicks remain to be witnessed",[
    "Inaugural THUNK follows completed NAV.",
    "Drawer latch follows 180° return.",
    "One alone or staggered cannot pair.",
    "Withhold, reverse Bearing and Return.",
    "Mounted pair and audible Tone YELLOW.",
])
s.save("xxv-40-seam.svg")
(HERE/"evidence.json").write_text(json.dumps(out,indent=2)+"\n")
