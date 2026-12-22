"""Reproduce the reciprocal Two Squares, Bellows and Table SVG comparisons."""
from hashlib import sha256
from html import escape
from math import cos, dist, pi, sin, sqrt
from pathlib import Path
import json
import subprocess

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[5]
BASE = "eb4b14de280eb654e1339104d19d59349353adf9"
NATIVE = "03e356429609ce12a2f623da522b338eae709c64"
OLD = "161fc1ba5b164e5d2e5464a97fbd65eea2c830d5"
AUTHORITY = "1452b9f010cd175faf336234cada3ddd0be6d7f9"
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


def rotate(p, pivot, axis, degrees):
    angle = degrees*pi/180
    diff = sub(p, pivot)
    return plus(plus(plus(pivot, diff, cos(angle)), cross(axis, diff), sin(angle)),
                axis, dot(axis, diff)*(1-cos(angle)))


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


authority_path = "docs/engineering/hardening-appliance-hallway/addenda/conjoint-cr168-two-squares-bellows-table-six-reference-oag-2026-12-21.md"
assert b"BIG24/LITTLE36, BIG36/LITTLE24" in read(AUTHORITY, authority_path)
house = archive("house-xxvi.json")
initial = archive("cr168-xxv/evidence.json")
cage = archive("cage-ray-cr161-xxv.json")
gauge_return = archive("cr168-xxv/calibrationing/evidence.json")
source = json.loads(read(OLD, "priv/grounding/twentieth/twentieth-c-relationings.json"))
responsive = json.loads(read(NATIVE, "priv/grounding/eighteenth/responsive-registration.json"))
read(NATIVE, "lib/public_situation_machine_turn_zero/architecture/responsive_approach.ex")
read(NATIVE, "lib/public_situation_machine_turn_zero/architecture/upstanding_regarding.ex")
read("c95077cff36dd7f2788ef89ba1037f25008d011e",
     "docs/machine-instructionings/paired-aperture-geometry-source.txt")
read("c95077cff36dd7f2788ef89ba1037f25008d011e",
     "docs/architecture/geometry/cubical-commission-2026-11-15.txt")
cubical = json.loads(read(BASE, "docs/architecture/geometry/diagrams/cubical-witness.json"))
gauges = cubical["reference_comparisons"]

squares = house["squares"]
here, there, glass, ground = [squares[k] for k in ("reliableHere", "prepared", "monitor", "groundedHere")]
square_paths = [loop(here, "teal"), loop(there, "violet", True),
                loop(glass, "quiet"), loop(ground, "quiet", True)]
origin = initial["whole"]["point_datum"]
local_filed = initial["seated"]["independent_local_filed"]
square_paths.extend([trace([origin["groundward"], origin["seat"], origin["eye"]], "red"),
                     trace([origin["zero"], origin["sacral"]], "quiet")])
rooms = house["feet"]
square_lengths = {key:[dist(a,b) for a,b in zip(p,p[1:]+p[:1])]
                  for key,p in dict(HERE=here,THERE=there,monitor=glass,ground=ground).items()}
assert max(abs(value-4) for sizes in square_lengths.values() for value in sizes)<1e-12
there_inverse = max(dist(inverse(b), a) for a,b in zip(there,squares["preparedB"]))
assert there_inverse<1e-12
sheet = Sheet("08", "TWO Squares at NINTH", "Registered stock and prospective Regard")
sheet.view("A plan · +X right / −Z up", square_paths, plan,
           [("HERE",here[2],6,6),("THERE",there[2],7,7)])
sheet.view("A section · +Z right / +Y up", square_paths, side,
           [("Glass",glass[0],5,-5),("Seat",origin["seat"],6,6),("Ground",origin["groundward"],6,6)])
sheet.view("B reverse front · −XB / −ZB", [(list(map(chart,path)),c,d) for path,c,d in square_paths],
           projected_b, [("THERE",chart(there[2]),4,9)])
sheet.note("Read each on its own support", [
    "Teal · reliable HERE 4.00 × 4.00.",
    "Violet · prepared THERE 4.00 × 4.00.",
    "Grey · Monitor and Groundward stock.",
    "Ground, Seat, Eye and ZERO stay distinct.",
    "A chart / B chart · same ordered corners.",
    "Owner-local HEREs keep separate custody.",
])
sheet.note("Open · Square-to-Hamburger binding", [
    "HERE HERE and THERE · ordered offices.",
    "NEXT APPROACHING LANDINGING",
    "carries prospective Regard.",
    "Recover actual per-owner presentation",
    "bounds and mounted Groundward support.",
])
sheet.save("xxv-08-squares.svg")

eye = cage["a"]["body"]["eye"]["origin"]
light = cage["a"]["body"]["light"]
crossing = source["seam"]["throat"]
ray = [eye, crossing]
window_rows = []
for frame in source["bellows"]:
    row = {"angle":frame["angle"], "section":frame["section"][:4], "opening":frame["opening"][:4],
           "basis":frame["basis"], "reference":frame["reference"], "cuts":{}}
    for key in ("section","opening"):
        corners = row[key]
        f, reverse = cut(ray, corners), cut(ray[::-1], corners)
        b_ray = list(map(chart, ray))
        b_corners = list(map(chart, corners))
        b, br = cut(b_ray,b_corners), cut(b_ray[::-1],b_corners)
        assert abs(f["t"]+reverse["t"]-1)<1e-12
        assert abs(f["incidence"]+reverse["incidence"])<1e-12
        assert dist(f["point"],reverse["point"])<1e-12
        assert dist(f["point"],inverse(b["point"]))<1e-12 and abs(f["edge_margin"]-b["edge_margin"])<1e-12
        assert f["finite_face"]==reverse["finite_face"]==b["finite_face"]==br["finite_face"]
        row["cuts"][key] = dict(A_forward=f,A_reverse=reverse,B_forward=b,B_reverse=br)
    window_rows.append(row)

assert [x["cuts"]["opening"]["A_forward"]["finite_face"] for x in window_rows]==[True,True,False,False]
assert all(x["cuts"]["section"]["A_forward"]["finite_face"] for x in window_rows)
outer = window_rows[0]["cuts"]["opening"]["A_forward"]["point"]
cage_face = cage["cage_opening"]["a"]
if isinstance(cage_face, dict):
    cage_face = cage_face["corners"]
fan = [[outer,p] for p in cage_face]
fan_forward = [dot(sub(p,outer),unit(sub(crossing,eye))) for p in cage_face]
# A negative projection means that the named cap corner is behind the
# candidate port along S→W. This is a sign test, not an optical fitting.
assert max(fan_forward)<0
light_ray = [light["origin"], plus(light["origin"], light["direction"])]
sheet = Sheet("09", "Bellows · four windows", "Same held S→W · reciprocal A and B")
window_bounds = [p for row in window_rows for p in row["opening"]] + [outer]
for frame in window_rows:
    angle = frame["angle"]
    test = frame["cuts"]["opening"]["A_forward"]
    section_test = frame["cuts"]["section"]["A_forward"]
    size = "HIT" if test["finite_face"] else "MISS"
    sheet.view(f"{angle}° · {size} · margin {test['edge_margin']:+.5f}",
               [loop(frame["opening"],"teal"),trace([test["point"]],"red")],
               front,[("S→W",test["point"],6,-3)],height=126,fixed_bounds=window_bounds)
    sheet.note(f"Inherited section t={section_test['t']:.6f}",[
        f"Reverse 1−t = {1-section_test['t']:+.6f}.",
        "Same finite window in B.",
    ])
late = window_rows[-1]
late_b = late["cuts"]["opening"]["B_reverse"]["point"]
sheet.view("36° reverse B · same finite MISS",
           [loop(list(map(chart,late["opening"])),"teal"),trace([late_b],"red")],
           projected_b,[("W→S",late_b,6,-3)],height=126,
           fixed_bounds=list(map(chart,window_bounds)))
sheet.view("A elevation · optical sources and cap", [trace(ray,"teal"),
           trace(light_ray,"violet"),loop(cage_face,"quiet"),
           *[trace(line,"red",True) for line in fan]],side,
           [("S",eye,-8,13),("Light",light["origin"],4,-6),("Port",outer,5,8)])
sheet.note("Two Bump readings stay open", [
    "BIG 24° / LITTLE 36°.",
    "BIG 36° / LITTLE 24°.",
    "0° and 12° · proposed ROOMING reads.",
    "Port–cap lines are behind the port in A.",
    "Independent Light and Eye keep origins.",
    "No optical fan or loaded reverse inferred.",
])
sheet.save("xxv-09-bellows.svg")

table = responsive["table"]
pivot = table["point"]
rims = table["paths"]
x_axis = [1,0,0]
table_normal = [0,1,0]
tip = lambda p:rotate(p,pivot,x_axis,90)
carried_normal = unit(sub(tip(plus(pivot,table_normal)),pivot))
second = lambda p:rotate(p,pivot,carried_normal,12)
first_inverse = lambda p:rotate(p,pivot,x_axis,-90)
second_inverse = lambda p:rotate(p,pivot,carried_normal,-12)
forward = lambda p:second(tip(p))
proper_return = max(dist(p,first_inverse(second_inverse(forward(p)))) for rim in rims for p in rim)
wrong_return = max(dist(p,second_inverse(first_inverse(forward(p)))) for rim in rims for p in rim)
assert proper_return<1e-12 and wrong_return>.01
radii = [dist(path[0],path[16])/2 for path in rims]
assert max(abs(a-b) for a,b in zip(radii,[1.5,.32,1.5,.32]))<1e-12

# The near rim comes from the horizontal plan bearing to the held Eye.
towards_eye = unit([eye[0]-pivot[0],0,eye[2]-pivot[2]])
rim_point = plus(pivot,towards_eye,radii[0])
aims = {"edge":[eye,rim_point],"center":[eye,pivot]}
window_12 = window_rows[1]["opening"]
aim_tests = {name:cut(line,window_12) for name,line in aims.items()}
assert all(not data["finite_segment"] for data in aim_tests.values())
assert all(not data["finite_face"] for data in aim_tests.values())

# Equal-and-opposite trial readings with the pivot fixed.
marker = tip(rims[0][8])
paired = {}
for angle in (12,-12):
    moved = rotate(marker,pivot,carried_normal,angle)
    delta = sub(moved,marker)
    assert dist(rotate(moved,pivot,carried_normal,-angle),marker)<1e-12
    paired[str(angle)] = dict(point=moved,delta_A=delta,
                             coefficients=dict(across=delta[0],up_by=delta[1]-delta[2],
                                               out_by=sqrt(2)*delta[2]))
assert paired["12"]["delta_A"][0]*paired["-12"]["delta_A"][0]<0
assert paired["12"]["delta_A"][1]*paired["-12"]["delta_A"][1]>0

arc = gauges[1]["reference"]["points"]
assert len(arc)==25 and all(abs(length(p[1:])-1.5)<1e-12 for p in arc)
arc_length = sum(dist(a,b) for a,b in zip(arc,arc[1:]))
matched = [[row["candidate"]["points"][i] for i in range(25)] for row in gauges]
sheet = Sheet("10", "ONE Table and fixed SIX", "Ordered pivot, finite Regard and OAG")
sheet.view("A plan · held Eye to rim or centre", [trace(path,"quiet") for path in rims[:2]]
           +[trace(aims["edge"],"violet"),trace(aims["center"],"teal")],plan,
           [("Eye",eye,-6,-6),("Edge",rim_point,3,12),("Center",pivot,4,-3)])
sheet.view("A elevation · native UP comparison", [trace(rims[0],"quiet"),
           trace([tip(p) for p in rims[0]],"violet"),trace([tip(p) for p in rims[1]],"violet"),
           trace([pivot],"teal")],side,[("Pivot",pivot,7,0)])
sheet.view("B reverse section · −YB / −ZB",
           [trace(list(map(chart,rims[0])),"quiet"),
            trace([chart(tip(p)) for p in rims[0]],"violet"),
            trace([chart(tip(p)) for p in rims[1]],"violet"),
            trace([chart(pivot)],"teal")],lambda p:(-p[1],-p[2]),
           [("Pivot",chart(pivot),7,0)])
sheet.note("Order and opposite controls",[
    "Native +X tip through finished center.",
    "Detached second test · +12° carried axis.",
    "Undo second first, then undo the tip.",
    f"Wrong inverse order · {wrong_return:.3f} extent error.",
    "Edge and centre are separate Regardings.",
    "Both finite 12° Window substitutions MISS.",
])
sheet.view("Fixed A04 plane · Z / Y", [(line,color,dashed) for line,color,dashed in
           zip(matched,["quiet","teal","violet"],[True,False,True])],
           side,[("SIX",arc[13],6,-4)])
sheet.note("Gauge FOUR · supported comparison",[
    "A04 SIX radius 1.50 · 25 quarter samples.",
    f"Developed sample {arc_length:.3f} · chord {dist(arc[0],arc[-1]):.3f}.",
    "FOUR and EIGHT · same angular address.",
    "UP BY / OUT BY · distinct signed axes.",
    "PULL / PUSH · candidate held pivot.",
    "±12° reverses ACROSS; UP keeps sign.",
    "Held pivot transfer and loaded Return open.",
])
sheet.save("xxv-10-table-gauge.svg")

evidence = dict(
    sources=SOURCES,
    squares=dict(A=dict(here=here,there=there,monitor=glass,ground=ground),
                 B={k:list(map(chart,p)) for k,p in dict(here=here,there=there,monitor=glass,ground=ground).items()},
                 ordered_lengths=square_lengths,prepared_there_inverse=there_inverse,
                 datum=origin,independent_owner_locals=local_filed,holder_maps=None,groundward_attachment=None),
    bellows=dict(ray_A=ray,rows=window_rows,fan_candidate_A=fan,fan_signed_depth=fan_forward,
                 optical_fan_mounted=None,eye_and_light_origin_A=cage["a"]["body"],
                 source_ray_fits="Native rayFits applies to each row's own sight; comparison here uses fixed S→W.",
                 bump_assignments=[{"BIG":24,"LITTLE":36},{"BIG":36,"LITTLE":24}],appointed_assignment=None,
                 neutral_untwisted_ribbon=True,two_Bodily_seam=cage["a"]["cuts"]["two"],
                 native_furnishing_seventh_transform=None,up_receiver_controls=gauge_return["receivers"]["finite_controls"]),
    table=dict(pivot_A=pivot,pivot_B=chart(pivot),filing=table["filing"],rims_A=rims,
               tipped_rims_A=[[tip(p) for p in rim] for rim in rims],radii=radii,
               stock_thickness=.04, aims=aims,window_retest=aim_tests,
               detached_paired_angles=dict(held_pivot=pivot,marker=marker,readings=paired,binding=None),
               detached_order=dict(first_axis=x_axis,first_angle=90,second_axis=carried_normal,
                                   second_trial_angle=12,proper_return=proper_return,wrong_return=wrong_return),
               held_axis_mount=None,linked_Bar_drive=None),
    reference_arc=dict(office="THREE, fixed A04",source_id=gauges[1]["reference"]["id"],frame=gauges[1]["frame"],
                       local_arc=arc,reference_radius=1.5,polyline=arc_length,arc_length=1.5*pi/2,
                       chord=dist(arc[0],arc[-1]),phases=[i/24 for i in range(25)],variation=matched,
                       up_out_source_A=gauge_return["receivers"]["gauge_axes_A"],pull_push_binding=None),
)
(HERE/"evidence.json").write_text(json.dumps(evidence,indent=2,ensure_ascii=False)+"\n")
