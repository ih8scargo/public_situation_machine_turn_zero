"""Generate CR-173R reciprocal PRETEND plates."""
from hashlib import sha256
from html import escape
from math import atan, atan2, cos, degrees, dist, pi, sin, sqrt
from pathlib import Path
import json
import subprocess

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[5]
BASE = "6ab90d56ccaa349f50c8587080ceb157131c8663"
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
        self.text(17, 28, f"CR-173R  /  XXV-{number}  ·  ROUND ONE", 14, "teal", 700)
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
    x,y,z=v
    return [x,z,-y]


def prefix_end(points, used):
    for a,b in zip(points,points[1:]):
        span=dist(a,b)
        if span>0 and used<=span:
            return plus(a,sub(b,a),used/span)
        used-=span
    assert abs(used)<1e-12
    return points[-1]


def ratio(c,d,q):
    limit=max(0,d-c)
    if c<=0 or d-c < -1e-9 or q<0 or q>limit+1e-9:
        return None
    bounded=min(q,limit)
    r=c/(c+bounded)
    return dict(c=c,d=d,q=bounded,r=r,eligible=bounded>1e-9,magnitude_inverse=c*(1/r-1))


gobbs="f7d7c5c5f5f10435bc5cc5517b46c80d0cd1f261"
tail="ea936d2e4a1cf64d4d0d261506b7db72f412687c"
architecture="lib/public_situation_machine_turn_zero/architecture/"
atlas="docs/architecture/inspectioning/one-working-machine/"
read("3fcb8b283564586db49637732711116d5675f41d","docs/correspondencing/cr173-immediate-recovery-two-oag-marks-2026-12-22.md")
for source in ("sensory_regarding","anchored_projectioning","upstanding_regarding",
               "transverse_regarding","seventh_staging","at_rest_storybooking","at_rest_table_gauge"):
    read(gobbs,architecture+source+".ex")
read(gobbs,"lib/public_situation_machine_turn_zero_web/components/sounding_view.ex")
native=read_json(gobbs,"priv/grounding/twentieth/twentieth-c-relationings.json")
limit=len(native["seam"]["halfSections"])
assert limit==5
civic=read_json(gobbs,"priv/grounding/eighteenth/civic-registration.json")
native_bar=read_json("382d981f923f7497448910d6b6b2bc39f69568c1",atlas+"cr171-tail-b/evidence.json")["seventh"]["bar"]
actual_phases=read_json(tail,atlas+"cr172-tail-b/evidence.json")["bar"]
read("22b037d0ed37951186ab997cb217f4a813624b50",
     "docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr172-first-touch-bar.md")
prior=archive("cr172-xxv/evidence.json")
path=native_bar["approaching"]
c=dist(path[0],path[-1])
d=sum(dist(a,b) for a,b in zip(path,path[1:]))
assert abs(c-native_bar["road"]["chord"])<1e-12
assert abs(d-native_bar["road"]["developed"])<1e-12

bar_cases=[]
for k in (0,-1,1,-3,3,-5,5):
    answer=ratio(c,d,(d-c)*abs(k)/limit)
    bar_cases.append(dict(station=k,degrees=9*k,source_lock=native_bar["lock"],
        numbers=answer,case="filed neutral reading" if k==0 else
        "isolated magnitude replay on frozen ordered operands"))
assert bar_cases[3]["numbers"]==bar_cases[4]["numbers"]

# Illustrative common-source controls. A spatial placement here is a choice of
# independent path prefix for each scalar. There is no claimed mounted map.
def common(name,q_H,q_C):
    h,g=ratio(c,d,q_H),ratio(c,d,q_C)
    hp=prefix_end(path,c+q_H)
    gp=prefix_end(path,c+q_C)
    delta=sub(gp,hp)
    return dict(name=name,Human=h,COB=g,ratio_delta=g["r"]-h["r"],
                ratio_delta_swapped=h["r"]-g["r"],
                Human_A=hp,Human_B=chart(hp),COB_A=gp,COB_B=chart(gp),
                delta_A=delta,delta_B=vec_b(delta),swap_delta_B=vec_b(sub(hp,gp)),
                chord_separation=length(delta))
common_rows=[
    common("initial-zero control",0,0),
    common("distinct marks, prospective control",(d-c)*.6,.04),
    common("distinct marks, changed readback control",(d-c)*.2,.09),
]
assert abs(common_rows[1]["ratio_delta"]+common_rows[1]["ratio_delta_swapped"])<1e-12
assert dist(common_rows[1]["delta_B"],sub(common_rows[1]["COB_B"],common_rows[1]["Human_B"]))<1e-12
equal_ratio_unequal_amounts=[
    ratio(2,2.5,.5),ratio(4,5,1),
]
assert equal_ratio_unequal_amounts[0]["r"]==equal_ratio_unequal_amounts[1]["r"]
arc_tolerance=dict(exact=ratio(c,d,d-c),near=ratio(c,d,d-c+5e-10),
                   outside=ratio(c,d,d-c+2e-9),below_zero=ratio(c,d,-.001))
assert arc_tolerance["exact"]==arc_tolerance["near"]
assert arc_tolerance["outside"] is None and arc_tolerance["below_zero"] is None

standing=civic["registration"]["cob"]
reference=prior["Bar"]["A04_prospective_reference"]["A"][0]
standing_point=standing["point"]
standing_to_reference=sub(standing_point,reference)
samples=[
    dict(phase="AT REST",Human="neutral Bar source; q=0 on the archived ordered Road",
         COB="registered civic COB bearing and anchor retained; acquired Gauge requires its own source"),
    dict(phase="PRETENDING FOR PRETENDING",Human="signed prospective Bar station with the held endpoint and revision",
         COB="standing COB retains identity; separately address the candidate point and shown projection"),
    dict(phase="PRETENDING FOR REAL",Human="elected prospect with owner, source, Pocketing and receiving phase",
         COB="same standing identity; an eligible acquired Gauge requires its own matching Road and entered q"),
    dict(phase="withheld or exact Return",Human="discard prospective display change or restore its entering value",
         COB="the existing source, own Mark, material and last receipt persist"),
    dict(phase="nominated 27 TO 24",Human="prepared and filed election may be tracked separately",
         COB="archived .20 prepared and .20 filed example retains zero carried"),
    dict(phase="qualified carried",Human="bind the actual elected interval and its phase",
         COB="read current c,d,q on the same Road, then separately test the signed Mark and prior receipt; no mounted occurrence recovered"),
    dict(phase="successor RE-REFERENCING",Human="same exact prior prospect or a newly addressed one",
         COB="take the current owner-local receipt and preserve other owner's original"),
]
out=dict(native=dict(executable=gobbs,tolerance=1e-9,limit=limit,
                     human_Bar_path_A=path,human_Bar_path_B=list(map(chart,path)),
                     fixed_ref_A=reference,fixed_ref_B=chart(reference),
                     bar_cases=bar_cases,
                     acquired_Gauge_c=None,acquired_Gauge_d=None,acquired_Gauge_q=None,
                     acquired_Gauge_r=None,actual_common_mark_receipt=None,
                     comparators=dict(zero=ratio(c,d,0),tolerance=arc_tolerance,
                                      equal_ratio_unequal_amounts=equal_ratio_unequal_amounts)),
         standing_COB=dict(id=standing["id"],registration=standing["registeredAddress"],
                           source=standing["filing"],point_A=standing_point,point_B=chart(standing_point),
                           facing_A=standing["bearing"],facing_B=vec_b(standing["bearing"]),
                           visible_in_source=standing["visible"], actual_OAG_mount=None,
                           geometric_delta_from_A04_reference_A=standing_to_reference,
                           geometric_delta_from_A04_reference_B=vec_b(standing_to_reference),
                           frame_scope="world comparison, no common elected OAG measurement"),
         phases=samples,archived=dict(prepared=actual_phases["prepared"],filed=actual_phases["filed"],
                                      carried=actual_phases["carried"],
                                      actual_27_to_24=actual_phases["actual27to24"],
                                      actual_qualified_COB=actual_phases["actualQualifiedCOB"]),
         common_reference_controls=common_rows,
         refused_controls=dict(swapped_source="different source field for native acquired Gauge returns nil",
                              mismatched_owner_or_phase="require owning exact turn authority; ratio equality cannot check identity",
                              withheld="preserve existing Mark and source; no receipt or Sounding election",
                              ambiguous="retain both source IDs and no spatial correspondence"),
         sources=SOURCES)

s=Sheet("47","Two Marks through OAG","VIEW B · separate placements and ratios")
names=[
    ("Prepared Bar · signed −3",bar_cases[3]["numbers"]),
    ("COB fixture · separately entered .04",common_rows[1]["COB"]),
]
r=common_rows[1]
s.view("One detached course · two prefix marks",
       [trace(list(map(chart,path)),"teal"),trace([r["Human_B"]],"red"),trace([r["COB_B"]],"violet")],
       lambda p:(p[0],-p[2]),[("Human",r["Human_B"],10,-2),("COB trial",r["COB_B"],-87,-11)])
s.note("Dimensionless comparison",[
    f"Bar −3 magnitude gives r={names[0][1]['r']:.6f}.",
    f"Separate .04 fixture gives r={names[1][1]['r']:.6f}.",
    f"COB minus Human gives {r['ratio_delta']:+.6f}.",
    "Exchanging operands negates the difference.",
    "Native acquired Gauge needs its own Road.",
])
s.note("Present Mark and guarded carry",[
    "Standing civic COB retains its own address.",
    "Prepared .20 and filed .20; zero carried.",
    "Withholding keeps both references available.",
    "Actual paired spatial readback stays open.",
])
s.save("xxv-47-two-marks.svg")
(HERE/"evidence.json").write_text(json.dumps(out,indent=2)+"\n")
