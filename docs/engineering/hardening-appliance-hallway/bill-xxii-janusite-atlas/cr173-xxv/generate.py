"""Generate CR-173 reciprocal PRETEND plates."""
from hashlib import sha256
from html import escape
from math import atan, atan2, cos, degrees, dist, pi, sin, sqrt
from pathlib import Path
import json
import subprocess

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[4]
BASE = "c9c9aaf44af0367103dbbe109778af82d70c43f7"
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





from itertools import permutations
import re


def vec_b(v):
    x,y,z = v
    return [x,z,-y]


def pair(points):
    assert all(dist(inverse(chart(p)),p)<1e-11 for p in points)
    return {"A":points,"B":list(map(chart,points)),"inverse_B":list(map(chart,points[::-1]))}


def local(point, origin, axes):
    return [dot(sub(point,origin), axis) for axis in axes]


def world(coords, origin, axes):
    return [value+sum(delta*axis[i] for delta,axis in zip(coords,axes)) for i,value in enumerate(origin)]


def transport(point, source, receiver):
    origin_a, basis_a = source
    origin_b, basis_b = receiver
    return world(local(point,origin_a,basis_a),origin_b,basis_b)


def incidence_both(line, door):
    a=cut(line,door)
    b=cut(list(map(chart,line)),list(map(chart,door)))
    r=cut(line[::-1],door)
    if a:
        assert dist(inverse(b["point"]),a["point"])<1e-10
        assert abs(r["t"]+a["t"]-1)<1e-10
        assert dist(a["point"],r["point"])<1e-10
    return {"A":a,"B":b,"reversed_A":r}


def elevation(v):
    return degrees(atan2(v[1],sqrt(v[0]**2+v[2]**2)))


def angle(u,v):
    return degrees(atan2(length(cross(u,v)),dot(u,v)))


gobbs="f7d7c5c5f5f10435bc5cc5517b46c80d0cd1f261"
g_seal="22b037d0ed37951186ab997cb217f4a813624b50"
live="2c0e4ddd1a5aeb1df6fe88fca8ba4ebbe18a354f"
authority="c0a3e243ca7a1c7b2383e05c710f1228da63ed5d"
arch="docs/architecture/"
atlas=arch+"inspectioning/one-working-machine/"
h="docs/engineering/hardening-appliance-hallway/"
ci=arch+"constitutional-invariants/"
pinned_register="7607a9423076b813f19d2b61e69d20fd91ea6b4c"
reg_file=ci+"register.json"
assert read(BASE,reg_file)==read(pinned_register,reg_file)
read(pinned_register,ci+"gate.md")
read(authority,"docs/correspondencing/conjoint-cr173-green-standing-referencing-inverse-detents-two-tails-2026-12-22.md")
read(live,h+"current-standing.md")
read(live,"docs/correspondencing/conjoint-cob-furnishing-traversaling-reciprocal-standing-addendum-2026-12-16.md")
read("c4c5c3b24465b634fcf3c82c76f1278ccd20e3bf",
     "docs/correspondencing/bill-seventeenth-reciprocal-re-stepping-addendum-2026-12-13.md")
read("27ef012bb66181ec1409034faaea7bb6c62fe06a",arch+"inspectioning/earline-inherited-offices/README.md")
read(BASE,ci+"earline-retreading-2026-12-12/proposed-inheritance.json")
read("a095c093aec1b79e2355c843ceb9c5106fefff6c",arch+"inspectioning/earline-registry-catchup/README.md")
read("081e7d4bcb4ddfc293d211917895aa862eadc2cf",h+"one-appliance/threshold-computering/resources.md")
for name in ("acquired_tail","received_hailing","traversaling_purchase","at_rest_stage_plate","at_rest_storybooking",
             "ordinary_surfacing","seventh_staging"):
    read(gobbs,"lib/public_situation_machine_turn_zero/architecture/"+name+".ex")
read(gobbs,"assets/js/at-rest-aperture.js")
read(gobbs,"assets/js/at-rest-decoder.js")
gb=read_json(g_seal,h+"gobbs-groundward-standing/cr172-first-touch-bar-a-b.json")
civic=read_json(gobbs,"priv/grounding/eighteenth/civic-registration.json")
prior=archive("cr172-xxv/evidence.json")
cr171=archive("cr171-xxv/evidence.json")
old=archive("cr169-xxv/evidence.json")
footing=archive("cr169-xxv/footing-term/evidence.json")
owner_rows=archive("cr160-reseating/evidence.json")["ordinary"]
hail=archive("hailing-marble-cr166-xxv.json")
cr160=archive("reseating-cr160-xxv.json")
bump=read_json(BASE,atlas+"round-one/calibration-evidence.json")
printpoints=cr171["purchase"]["rows"]
rings=cr171["regarding"]["ring_ground_A"]
G=[3,0,-3]
W=[3,2.40,-1]
E=[3,1.63,-3]
FIVE=cr171["purchase"]["five_A"]
UP=[0,1,0]

# Begin at B's fixed HERE. The signed survey controls fix the Door and its
# lower-jamb midpoint. The ring assignment is an explicit detached election.
gaps=[[dist(r["post_A"][0],pin) for pin in rings] for r in printpoints]
assign=min(permutations(range(8)), key=lambda order:sum(gaps[i][j] for i,j in enumerate(order)))
assert assign==tuple(range(7,-1,-1))
routes=[]
for i,row in enumerate(printpoints):
    door=row["door_A"]
    foot=row["post_A"][0]
    normal=cross(unit(sub(door[1],door[0])),UP)
    mark=old["rows"][i]["mark"]
    mark_in_door=plus(foot,UP,mark[1])
    pin=rings[assign[i]]
    nearest=min(range(8),key=lambda j:gaps[i][j])
    here_pin=pair([G,pin])
    # The Door-section control is deliberately anchored to the signed finite
    # face. The two FIVE-related approach legs are independently tested.
    file_course=[mark_in_door,pin]
    upper=[mark_in_door,FIVE]
    lift=[FIVE,plus(FIVE,UP)]
    splice=incidence_both([FIVE,pin],door)
    here_to_upper=incidence_both([FIVE,G],door)
    signed_v=sub(pin,mark_in_door)
    ring_v=sub(pin,foot)
    own_face=incidence_both(file_course,door)
    assert own_face["A"]["finite_face"] and abs(own_face["A"]["t"])<1e-11
    assert abs(length(ring_v)-gaps[i][assign[i]])<1e-12
    routes.append(dict(id=row["id"],bearing_survey_A=row["bearing_A"],
        matched_Groundward_pin=assign[i]+1,nearest=nearest+1,gap=gaps[i][assign[i]],
        excess_over_nearest=gaps[i][assign[i]]-gaps[i][nearest],
        fixed_post=pair(row["post_A"]),door=pair(door),
        hinge_plane_normal_A=normal,ground_reference=here_pin,
        reverse_B_sequence=list(map(chart,[G,pin,mark_in_door,FIVE,row["post_A"][-1]])),
        stanchion_to_FIVE=pair([row["post_A"][-1],FIVE]),gate_height=mark[1],
        predicted_DOWN_FILE=pair(file_course),predicted_UP_to_FIVE=pair(upper),
        Head_UP_BY_ONE=pair(lift),down_run=sqrt(signed_v[0]**2+signed_v[2]**2),
        down_drop=-signed_v[1],down_elevation=elevation(signed_v),
        down_from_vertical=angle(signed_v,[0,-1,0]),upper_elevation=elevation(sub(FIVE,mark_in_door)),
        file_on_face_by_placement=own_face,FIVE_to_pin_cut=splice,FIVE_to_HERE_cut=here_to_upper,
        old_Tail_cut=row["finite_tail_cut_A"],
        fitted_turn=None, COB_contacts_Ground=False))
assert [r["nearest"] for r in routes[5:7]]==[2,2]

monitor=civic["registration"]["monitor"]
origin=monitor["origin"]
assert origin==[3,2.4,-1.01]
monitor_points=[plus(W,[.45*cos(i*pi/4),.45*sin(i*pi/4),0]) for i in range(8)]
regards=[]
for i,p in enumerate(monitor_points):
    finite=plus(p,[0,0,-.01])
    toward=sub(W,p)
    outward=sub(p,W)
    assert dist(plus(W,outward),p)<1e-12 and abs(length(toward)-.45)<1e-12
    assert abs(dot(toward,outward)+.45**2)<1e-12
    regards.append(dict(index=i+1,appointed_center_A=W,nearside_address=pair([finite]),
                        signed_W_frame=pair([p,W]),outward_A=outward,outward_B=vec_b(outward),
                        normalized_screen_local=[.5+(finite[j]-origin[j])/monitor["stock"][j] for j in range(2)]))
readbacks=[]
for lane in gb["firstTouch"]:
    text=lane["first"]
    row=dict(input=lane["input"],source_line=text,exact_view=lane["exactView"],
             material_retained=lane["materialRetained"],stale_refusal=lane["staleRefusal"],
             cancelled=lane["cancelled"])
    if lane["input"]!="keyboard":
        def three(label):
            return list(map(float,re.search(re.escape(label)+r" \(([^)]+)\)",text).group(1).split(",")))
        a=three("A point"); b=three("B point")
        presented_direction=three("along"); presented_from=three("Presentation ray FROM")
        calculated=plus(presented_from,presented_direction,(origin[2]-presented_from[2])/presented_direction[2])
        assert dist(calculated,a)<2e-5  # source presentation rounded six decimals
        assert dist(inverse(b),a)<2e-6
        uv=[.5+(a[j]-origin[j])/monitor["stock"][j] for j in range(2)]
        assert dist(uv,three("Monitor UV"))<2e-6
        row.update(A=a,B=b,UV=uv,presentation=presented_from,
                   local_offset=sub(a,origin),signed_eye_offset_A=sub(a,E),inverse_from_rounded=calculated)
    else:
        row.update(A=None,B=None,UV=None)
    readbacks.append(row)

local_tails=[]
for label,occurrence in zip(("first owner specimen","second owner specimen"),owner_rows.values()):
    f=occurrence["filed"]
    tail=f["head_tail"]["tail"]
    basis=f["receiving_basis"]
    assert length(sub(cross(*basis[:2]),basis[2]))<1e-12
    coords=[tail["from"],tail["point"]]
    assert all(dist(chart(p),tail["charts"]["B"][k])<1e-12 for p,k in zip(coords,("from","point")))
    local_tails.append(dict(label=label,term=f["term"],turn=f["turn"],pocket=f["pocket"],address=f["address"],
                            writing=f["writing"],predecessor=f["head_tail"]["predecessor"],
                            tail=pair(coords),axes_A=basis,axes_B=list(map(vec_b,basis)),
                            direction_A=tail["direction"],direction_B=vec_b(tail["direction"])))
a,b=local_tails
assert a["term"]!=b["term"] and a["predecessor"]!=b["predecessor"]
assert a["tail"]==b["tail"]  # Independent same geometry counterexample.
# The authorized Hailing case offers one A source and B's prepared saved TWO.
# These are two explicitly registered preparation frames, not a B Tail receipt.
here_B=hail["prepared_two"]["owner_here_B"]
basis_B=hail["prepared_two"]["B_basis"]
prepared_B=hail["prepared_two"]["B"]
assert dist(inverse(prepared_B),hail["prepared_two"]["A"])<1e-12
seat_A=cr160["acquired_A"]["center"]
axes_A=cr160["acquired_A"]["basis"]
A_in_Bchart=(chart(seat_A),list(map(vec_b,axes_A)))
B_owner=(here_B,basis_B)
source_pair=cr171["purchase"]["B_first_loci"][-2:]
# Compare the projected source in B's owner-local frame, preserving depth.
mapped=[transport(p,A_in_Bchart,B_owner) for p in source_pair]
returned=[transport(p,B_owner,A_in_Bchart) for p in mapped]
assert max(dist(p,q) for p,q in zip(source_pair,returned))<1e-12
assert all(dist(p,q)<1e-12 for p,q in zip(source_pair,mapped))
offset=local(prepared_B,here_B,basis_B)
assert length(offset)>1

# Nominal addresses, withdrawn in reverse order, never change the original
# surface normals of the proposed fittings. They do not qualify a detent.
proposed=[
    dict(name="LARGE",requested="ROOMING",interval=[0,.5]),
    dict(name="MEDIUM",requested="OVER ACROSS Table",interval=[.5,2]),
    dict(name="LITTLE",requested="OUT BY UPON Table",interval=[2,2.5]),
]
back=[dict(item,directed_interval=item["interval"][::-1],
           base_extent=item["interval"][1]-item["interval"][0]) for item in proposed[::-1]]
assert [r["base_extent"] for r in back]==[.5,1.5,.5]
assert bump["bound_intervals"] is None or not bump["bound_intervals"]
assert prior["Bar"]["return_order"]==[27,26,25,24]

out=dict(
    standards=dict(units={"length":"EX-TENT","angle":"degree"}, register_blob="fdd906f1a20ed1e527e398b93149864167841756",
                   governing_candidate_additions="Human review through existing gate"),
    Monitor=dict(center_A=W,center_B=chart(W),E_A=E,E_B=chart(E),G_A=G,G_B=chart(G),
                 W_ground_A=[3,0,-1],centerward_elevation=elevation(sub(W,E)),native_face=monitor,
                 documented_native_lanes=readbacks,appointed_radial_Regards=regards,
                 trial_radius=.45,live_wireup_verified=False,
                 addresses=[{"ordinal":i,"rise":i,"A":plus([6,3.02,-2],UP,i),
                             "B":chart(plus([6,3.02,-2],UP,i))}
                            for i in (1,2,3)],
                 OAG_half_references=prior["Gauge"]["A04"],native_detents_for_extent=None),
    Purchasing=dict(assignment=[j+1 for j in assign],assignment_total=sum(gaps[i][j] for i,j in enumerate(assign)),
                    paired_FIVE=pair([FIVE]),eight=routes,old_pointer=cr171["purchase"]["controls"],
                    fixed_SIX=prior["carried"]["fixed_SIX"],ground_contact_scope="Tail/Rod/RING PIN candidate only"),
    tails=dict(filed_independent_fixture=local_tails,filing_scope="two separately authored legacy ordinary owner fixtures; no joint Hailing receipt",
               frames={"furnishing_same_source_in_B":A_in_Bchart,"receiver_saved_HERE_B":B_owner,
                       "B_prepared_TWO":prepared_B,"B_prepared_TWO_from_own_HERE_local":offset},
               framed_reference_line_B=source_pair,mapped_B=mapped,inverse_B=returned,
               mapped_line_scope="detached co-framed comparison across source specimens, not owner receipt",
               Hailing_phases=hail["phases"], Hailing_scope=hail["wharf"],
               Hailing_independent_screens=hail["screens"], Hailing_source_guards=hail["guards"],
               acquired_B_Tail_alongside_A=None,
               multi_turn_prior_owner=[{key:x["binding"][key] for key in ("turn","predecessor","material","file","term","road")}
                                       for x in footing["terms"]["receipted"]],
               independent_owner_guard="retain same ship, authenticated exact predecessor and owning receipt"),
    Detents=dict(A_offers=proposed,B_offers=back,nominal_only=True,registered_intervals=bump["bound_intervals"],
                 normal_rule="retain basis and geometry; reverse directed traversal order",
                 negative_controls=["single","mismatched phase","opposite bearing","canceled",
                                    "stale","repeated","withheld","return"],
                 Selectioning_contacts=None,elected_navigation_pair=None,actual_Tone=None),
    geometry=dict(groundward=prior["Groundward"],bar=prior["Bar"],gauge=prior["Gauge"],J06=prior["J06"]),
    sources=SOURCES,
)

s=Sheet("44","Eight Purchasing courses","Prepared from B · fixed surveys and FIVE")
paths=[]
for r,color in zip(routes,["teal","quiet","quiet","quiet","quiet","violet","red","quiet"]):
    sequence=[p for p in r["reverse_B_sequence"][1:4]]
    paths.extend([trace(sequence,color,r["id"] not in ("ROOMING/01","ROOMING/06","ROOMING/07")),
                  trace([sequence[0]],color)])
s.view("Plan · appointed pin, surveyed Door, FIVE",paths,lambda p:(p[0],p[1]),
       [("FIVE",chart(FIVE),-30,-8)],height=223)
negative=sum(bool(r["FIVE_to_pin_cut"]["A"] and r["FIVE_to_pin_cut"]["A"]["finite_face"] and
                  r["FIVE_to_pin_cut"]["A"]["finite_segment"]) for r in routes)
s.note("Two angles keep their own receivers",[
    f"/01 trial File {routes[0]['down_from_vertical']:.4f}° FROM down.",
    f"/01 trial Door to FIVE {routes[0]['upper_elevation']:+.4f}°.",
    f"FIVE→pin yields {negative}/8 finite survey hits.",
    "Named Door point fixed at the filed height.",
    "Tail/Rod PINNING and Head UP stay distinct.",
    "The COB never touches Ground.",
])
s.note("Independent assignments",[
    "Both /06 and /07 nearest Ring 02.",
    "One-to-one sends /06 to 03, /07 to 02.",
    "Both survey Posts keep their exact place.",
    "Mounted FOUR×FOUR and support open.",
])
s.save("xxv-44-purchasing.svg")

s=Sheet("45","Appointed Monitor CENTER","W fixed · eight prospective Regardings")
near=plus(W,[0,0,-.01])
monitor_base=[plus(near,[x,y,0]) for x,y in ((-1.2,-.9),(1.2,-.9),(1.2,.9),(-1.2,.9))]
rays=[trace([chart(W),chart(p)],"teal") for p in monitor_points]
rays.extend(trace([chart(p)],"teal") for p in monitor_points)
native=next(row for row in readbacks if row["input"]=="touch")
s.view("VIEW B · near face and fixed center",
       [loop(list(map(chart,monitor_base)),"quiet")]+rays+
       [trace([native["B"]],"red"),trace([chart(W)],"ink")],
       lambda p:(p[0],-p[2]),[("W",chart(W),-6,-10),("native UV",native["B"],5,-8)],height=217)
s.note("Native point and appointed center",[
    "Civic face at A z=−1.01.",
    "W center remains at A z=−1.",
    "B inverse retains native touch depth.",
    "Keyboard has no measured screen point.",
    "Eight radial references need native wiring.",
])
s.note("Stations and retained HALF references",[
    "FROM 24 toward 27 in PRETEND.",
    "Optional 27 TO 24 by elected RE-STEP.",
    "Prior .20 prepared and filed; carried zero.",
    "Bar and A04 fulfill separate offices.",
])
s.save("xxv-45-monitor.svg")

s=Sheet("46","Two Tails · owner reference","Coincident geometry, independent filings")
s.view("VIEW B · qualified legacy local Tail traces",
       [trace(a["tail"]["B"],"teal"),trace(b["tail"]["B"],"violet",True),
        trace([b["tail"]["B"][-1]],"red")],
       lambda p:(p[0],-p[2]),[("same coordinate",b["tail"]["B"][-1],-145,5)])
s.note("Independent identity survives inverse",[
    "Separate TERMs and predecessors at TURN 2.",
    "B’s own saved HERE and offered TWO differ.",
    "No actual alongside Hailing Tail receipt.",
    "Hailing offers a readable source reference.",
])
s.note("Inverse Detents · offered order",[
    "A · LARGE → MEDIUM → LITTLE.",
    "B · LITTLE → MEDIUM → LARGE.",
    "Retain widths, normals and holders.",
    "Withdraw or select separately before RE-STEP.",
    "Actual fitted pair and audible Tone open.",
])
s.save("xxv-46-two-tails.svg")
(HERE/"evidence.json").write_text(json.dumps(out,indent=2)+"\n")
