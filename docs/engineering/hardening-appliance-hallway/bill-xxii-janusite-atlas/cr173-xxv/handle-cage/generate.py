"""Generate the XXV Round ONE plates from a native.exs packet and pinned archives."""
import argparse
from hashlib import sha256
from html import escape
import json
from math import cos, dist, radians, sin, sqrt
from pathlib import Path
import subprocess

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[5]
BASE = "181098b4f762f32d4c17982653cae22c556311ae"
NATIVE = "93b55e5f68ff60c9950417eb110e2a65b72e90a0"
PRINT = "028ff4f313e3470aaa0edf4a5bf55c164195ae95"
EARLIER_CAGE = "03e356429609ce12a2f623da522b338eae709c64"
REPO = "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/"
ROLE = HERE.parent.parent.relative_to(ROOT).as_posix()
ARCH = "lib/public_situation_machine_turn_zero/architecture/"
SOURCES = {}


def source(revision, path):
    data = subprocess.check_output(["git", "show", f"{revision}:{path}"], cwd=ROOT)
    SOURCES[f"{revision}:{path}"] = {"url": f"{REPO}{revision}/{path}", "sha256": sha256(data).hexdigest()}
    return data


def archive(path):
    return json.loads(source(BASE, f"{ROLE}/{path}"))


def add(a, b, scale=1):
    return [x + scale * y for x, y in zip(a, b)]


def sub(a, b):
    return add(a, b, -1)


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def cross(a, b):
    x, y, z = a
    u, v, w = b
    return [y*w-z*v, z*u-x*w, x*v-y*u]


def norm(a):
    return sqrt(dot(a, a))


def unit(a):
    return [x / norm(a) for x in a]


def chart(p):
    x, y, z = p
    return [x+3, z+5.02, .4-y]


def unchart(p):
    x, y, z = p
    return [x-3, .4-z, y-5.02]


def vector(p):
    x, y, z = p
    return [x, z, -y]


def rotate(p, axis, degrees):
    angle = radians(degrees)
    return add(add([x*cos(angle) for x in p], cross(axis, p), sin(angle)),
               axis, dot(axis, p)*(1-cos(angle)))


def turn(points, held, axis, degrees):
    return [add(held, rotate(sub(p, held), axis, degrees)) for p in points]


def error(a, b):
    return max(dist(x, y) for x, y in zip(a, b, strict=True))


def mapped(points):
    return [chart(p) for p in points]


def working_table(tab, handle):
    pivot = tab["pivot_A"]
    x = [1, 0, 0]
    second = [0, -1, 0]
    carried = rotate(second, x, 45)
    rims = tab["rims_A"]
    points = [point for rim in rims for point in rim]
    up = turn(points, pivot, x, 45)
    about = turn(up, pivot, carried, 90)
    back = turn(turn(about, pivot, carried, -90), pivot, x, -45)
    wrong_reverse = turn(turn(about, pivot, x, -45), pivot, carried, -90)
    stale = turn(up, pivot, second, 90)
    assert error(points, back) < 1e-12
    assert error(about, stale) > 1 and error(points, wrong_reverse) > 1
    incidence = {}
    for name, (start, end) in tab["aims"].items():
        t = (pivot[1] - start[1]) / (end[1] - start[1])
        hit = add(start, sub(end, start), t)
        radial = dist(hit, pivot)
        incidence[name] = dict(A=hit, B=chart(hit), t=t, direction_B=vector(sub(end, start)),
                               radial=radial, bore_side=radial-.32, outer_side=1.50-radial)
    a, b = handle["handle"]["a"]
    origin = handle["table"]["a"]["origin"]
    t = (origin[1]-a[1])/(b[1]-a[1])
    cut = add(a, sub(b, a), t)
    radial = dist(cut, origin)-1.50
    assert t < 0 and radial > 0
    return dict(pivot_A=pivot, pivot_B=chart(pivot), axis_B=vector(x), carried_A=carried,
                carried_B=vector(carried), original=mapped(points), after_45=mapped(up),
                after_90=mapped(about), restored=mapped(back), stale_axis=mapped(stale),
                wrong_reverse=mapped(wrong_reverse), restore_error=error(points, back),
                wrong_reverse_error=error(points, wrong_reverse), stale_error=error(about, stale),
                rims_A=rims, rims_B=[mapped(rim) for rim in rims], incidence=incidence,
                prepared_cut=dict(t=t, point_B=chart(cut), inverse_t=1-t, outside=radial))


def section(a, b, half):
    advance = b[2]-a[2]
    t = -a[2]/advance
    point = add(a, sub(b, a), t)
    margin = half-max(abs(point[0]), abs(point[1]))
    return dict(start=a, end=b, t=t, inverse_t=1-t, point=point, margin=margin,
                strict_pass=0<t<1 and margin>1e-10)


def cage_controls(packet):
    center = packet["ordinary"][1]
    native = center["native"]
    projected = center["projection"]
    origin = native["from"]["origin"]
    tangent, across, normal = native["from"]["basis"]
    rim = native["faces"][0]
    stations = [[dot(sub(p, origin), axis) for axis in (across, normal, tangent)] for p in rim]
    half = max(abs(p[0]) for p in stations)
    assert half > 0 and max(abs(p[2]) for p in stations) < 1e-9
    h = half
    cuts = {
        "center": section([0,0,-h], [0,0,h], h),
        "short": section([0,0,h/2], [0,0,2*h], h),
        "edge": section([h,0,-h], [h,0,h], h),
        "outside": section([1.5*h,0,-h], [1.5*h,0,h], h),
        "tangent": dict(start=[h,-h,0], end=[h,h,0], t=None, inverse_t=None,
                        margin=0, strict_pass=False),
    }
    assert cuts["center"]["strict_pass"] and not any(cuts[k]["strict_pass"] for k in ("short","edge","outside","tangent"))
    degenerate = [rim[0]] * 4
    assert norm(cross(sub(degenerate[1], degenerate[0]), sub(degenerate[2], degenerate[0]))) == 0
    p, q = chart(origin), chart(projected["from"]["origin"])
    trial = packet["detached_projection"]["cages"][1]["projection"]
    trial_origin = chart(trial["from"]["origin"])
    false = add(p, [0,0,1], h)
    wrong_rim = turn(rim, origin, tangent, 45)
    b_rim = mapped(rim)
    recovered = [unchart(p) for p in b_rim]
    assert error(rim, recovered) < 1e-12 and p[:2] == false[:2]
    return dict(letter=center["id"], local_half=h, cuts=cuts, degenerate_rim=degenerate,
                native_rim_A=rim, native_rim_B=b_rim, roundtrip_error=error(rim, recovered),
                rotated_frame_wrong_rim_B=mapped(wrong_rim), wrong_frame_error=error(rim, wrong_rim),
                native_origin_B=p, projected_origin_B=q, delta_projected_minus_native_B=sub(q,p),
                trial_projected_origin_B=trial_origin, trial_delta_B=sub(trial_origin,p),
                flat_control_B=false, flat_delta_depth_B=h, measured_mount=None)


def curve_controls(packet):
    curves = packet["curves"]
    neutral = curves["neutral"]["A"]
    original = neutral["approaching"]
    push = curves["push"]["A"]
    pull = curves["pull"]["A"]
    assert push["held"] == original[0] and pull["held"] == original[-1]
    records = {}
    for name, course in (("push", push), ("pull", pull)):
        recovered = turn(course["approaching"], course["held"], course["axis"], -course["degrees"])
        residual = error(original, recovered)
        assert residual < 1e-11
        assert error(mapped(course["approaching"]), curves[name]["B"]["approaching"]) < 1e-11
        records[name] = dict(restore_error=residual, restored_B=mapped(recovered),
                             free_delta_B=sub(chart(course["approaching"][-1 if name=="push" else 0]),
                                              chart(original[-1 if name=="push" else 0])))
    wrong = turn(push["approaching"], pull["held"], push["axis"], -push["degrees"])
    return dict(records=records, wrong_hold_inverse_error=error(original, wrong),
                same_index_push_pull_error=error(push["approaching"], pull["approaching"]))


COLORS = dict(ink="#193347", teal="#12676a", red="#a43e27", quiet="#536477", violet="#564097")


class Plate:
    def __init__(self, title, number, subtitle):
        self.title, self.number = title, number
        self.y, self.parts = 104, []
        self.text(16, 27, f"CR-173  /  XXV-{number}  ·  ROUND ONE", 13, "teal", 700)
        self.text(16, 59, title, 23, "ink", 700)
        self.text(16, 83, subtitle)

    def text(self, x, y, value, size=14, color="ink", weight=400):
        self.parts.append(f'<text x="{x:.2f}" y="{y:.2f}" font-size="{size}" fill="{COLORS[color]}" '
                          f'font-weight="{weight}">{escape(value)}</text>')

    def panel(self, title, traces, projection, points=(), height=168):
        self.parts.append(f'<rect x="12" y="{self.y}" width="336" height="{height}" rx="9" fill="#e8f0ef"/>')
        self.text(22, self.y+23, title, 14, "teal", 700)
        projected = [projection(p) for path, _ in traces for p in path] + [projection(p) for p, _ in points]
        xs, ys = zip(*projected)
        cx, cy = (min(xs)+max(xs))/2, (min(ys)+max(ys))/2
        scale = min(262/max(max(xs)-min(xs), .001), (height-58)/max(max(ys)-min(ys), .001))

        def place(p):
            x, y = projection(p)
            return 180+(x-cx)*scale, self.y+(height+28)/2-(y-cy)*scale

        for path, color in traces:
            coords = " ".join(f"{x:.2f},{y:.2f}" for x,y in map(place, path))
            dash = ' stroke-dasharray="4 3"' if color == "quiet" else ""
            self.parts.append(f'<polyline points="{coords}" fill="none" stroke="{COLORS[color]}" '
                              f'stroke-width="1.8" stroke-linejoin="round"{dash}/>')
        for p, label in points:
            x,y = place(p)
            self.parts.append(f'<circle cx="{x:.2f}" cy="{y:.2f}" r="3" fill="{COLORS["red"]}"/>')
            if label:
                offset = -22 if label in {"YT", "T1"} else (6 if x < 250 else -53)
                self.text(x+offset, y-6, label, 12, "ink", 700)
        self.y += height+12

    def notes(self, title, lines):
        self.text(16, self.y+17, title, 16, "teal", 700)
        for index, line in enumerate(lines):
            self.text(16, self.y+39+19*index, line)
        self.y += 53+19*len(lines)

    def save(self, name):
        opening = (f'<svg xmlns="http://www.w3.org/2000/svg" width="360" height="{self.y}" '
                   f'viewBox="0 0 360 {self.y}" role="img" aria-labelledby="title">')
        parts = [opening, f'<title id="title">{escape(self.title)}</title>',
                 f'<rect width="360" height="{self.y}" fill="#fbfaf3"/>',
                 '<g font-family="system-ui, sans-serif">', *self.parts, '</g>', '</svg>']
        (HERE / f"xxv-{self.number}-{name}.svg").write_text("\n".join(parts)+"\n")


def closed(points):
    return points + points[:1]


def plan(p):
    return p[0], p[1]


def elevation(p):
    return p[1], -p[2]


def oblique(p):
    return p[0]+.4*p[1], -p[2]+.22*p[1]


def main(native_path):
    packet = json.loads(native_path.read_text())
    assert packet["source_revision"] == NATIVE
    handle = archive("gallery-handle-cr161-xxv.json")
    prior = archive("cr173-xxv/replatings/evidence.json")
    w = archive("cr173-xxv/w-seam/evidence.json")
    tab = archive("cr168-xxv/two-squares/evidence.json")["table"]
    zero = archive("cr170-xxv/evidence.json")
    read = source(NATIVE, ARCH+"inscription_resolution.ex")
    assert read == source(EARLIER_CAGE, ARCH+"inscription_resolution.ex")
    for item in ("transverse_regarding.ex", "at_rest_akimbo.ex", "furnishing_surface.ex",
                 "standing_landinging.ex", "at_rest_opening.ex", "card_relationings.ex", "at_rest_stage_plate.ex", "anchored_projectioning.ex"):
        source(NATIVE, ARCH+item)
    source(PRINT, "docs/correspondencing/conjoint-cr173-one-handle-table-two-zeroes-pretend-affordmenting-2026-12-22.md")
    table = working_table(tab, handle)
    cage = cage_controls(packet)
    moves = curve_controls(packet)
    stitch, flaps = w["stitch"], w["flaps"]["trials"]

    p = Plate("ONE Handle and ONE Table", "56", "B HERE · supports retain their sources")
    rims = [(closed(r), "teal" if i < 2 else "quiet") for i,r in enumerate(table["rims_B"])]
    p.panel("B plan · native Table and prepared Handle",
            rims + [(closed(mapped(handle["table"]["a"]["outline"])), "quiet"),
                    (handle["handle"]["b"], "violet")], plan,
            [(table["pivot_B"], "Bore"), (handle["handle"]["b"][0], "Q")])
    p.panel("B elevation · SIX and issued continuation",
            [(handle["handle"]["b"], "violet"), (handle["handle"]["issue_b"], "quiet"),
             (handle["handle"]["native_b"], "teal")], elevation,
            [(handle["handle"]["b"][1],"P"), (handle["handle"]["issue_b"][1],"issued")])
    count = len(tab["rims_A"][0])
    p.panel("Table rim · neutral, +45° and carried +90°",
            [(closed(table[key][:count]), color) for key,color in
             (("original","quiet"),("after_45","teal"),("after_90","violet"))],
            oblique, [(table["pivot_B"], "pivot")])
    inner = .32
    outer = 1.50
    thickness = tab["stock_thickness"]
    a = tab["pivot_A"]
    sections = [mapped([add(a,[x,y,0]) for x,y in
                ((left,0),(right,0),(right,-thickness),(left,-thickness),(left,0))])
                for left,right in ((-outer,-inner),(inner,outer))]
    p.panel("Table section · finite stock and bore",
            [(s,"teal") for s in sections], lambda pt: (pt[0],-pt[2]),
            [(table["pivot_B"],"bore")], height=104)
    p.notes("Chronological Return", [
        "−90° on the carried axis, then −45° on +X.",
        f"Wrong reverse differs by {table['wrong_reverse_error']:.6f}.",
        f"Stale axis differs by {table['stale_error']:.6f}.",
        ".32 bore   ·   1.50 radius   ·   .04 stock",
        "Center aim enters the bore. Rim aim meets edge.",
        "Prepared Handle cut is behind Q, outside disc.",
        "The actual grip and 1.50 support remain open.",
    ])
    p.save("handle-table")

    p = Plate("TWO ZEROES and U13", "57", "Separate leaf elections at the same AT REST")
    for leaf, label, color in zip(flaps, ("HERE leaf · Seat-back","Monitor leaf · cabinet bar"), ("red","violet")):
        p.panel(label, [(closed(leaf["start"]["B"]),"quiet"),(closed(leaf["at_first_contact"]["B"]),color)],
                elevation, [(chart(leaf["first_contact"]["point"]), f"{leaf['first_degrees']:+.3f}°")])
    toes = stitch["proxy_toes"]["B"]
    u = stitch["point_proxy"]["B"][0]
    p.panel("Civic Toe proxies · independently fixed U13",
            [(toes[1:3],"quiet")], oblique, [(pnt, f"T{i+1}") for i,pnt in enumerate(toes)]+[(u,"U13")])
    loop = prior["loop"]
    loop_rim = [point[:2] + [0] for point in loop["local_chords"]]
    p.panel("Retained Workshop opening · separate basis", [(closed(loop_rim),"teal")],
            plan, [([0,0,0],"trial")], height=128)
    hips = w["seat"]["hips"]["prepared"]["chart"]["B"]
    p.panel("Seat comparison · XT, YT and fixed W",
            [(hips,"teal"),(w["seat"]["W_axis"]["B"],"quiet")],
            oblique, [(hips[0],"XT"),(hips[2],"YT")], height=124)
    p.notes("Retained loop and two EYES", [
        "Prior loop → retained THROUGH → succeeding.",
        "The 25-point Workshop opening is separate.",
        "FIRST trailing and SECOND leading keep order.",
        "Either leaf restores independently. Neither holds.",
        "Curved Key rims and mounted hinge stay open.",
    ])
    p.save("two-zeroes")

    p = Plate("Ordered Letter Caging", "58", "Same Letter IDs · independent frame sources")
    for field, label in (("native","Native Road frames"),("projection","Detached .50 Letter projection frames")):
        traces = []
        cases = packet["ordinary"] if field == "native" else packet["detached_projection"]["cages"]
        for item, color in zip(cases, ("quiet","teal","violet")):
            box = item[field]
            traces += [(closed(mapped(face)), color) for face in box["faces"]]
            traces += [(mapped(box["centerline"]), "red")]
        p.panel(label, traces, oblique)
    h = cage["local_half"]
    rim = [[-h,-h,0],[h,-h,0],[h,h,0],[-h,h,0]]
    p.panel("Detached finite section · signed depth", [(closed(rim),"teal")]+
            [([cut["start"],cut["end"]], color) for cut,color in
             zip(cage["cuts"].values(), ("violet","quiet","red","red","quiet"))],
            lambda pt: (pt[0]+.4*pt[1], pt[2]+.35*pt[1]))
    p.notes("Same source and four ordered corners", [
        "Center passes. Short, tangent and edge refuse.",
        "Equal plan still admits a wrong depth.",
        "A rotated rim differs from the source rim.",
        "Grip → Table → Cage linkage remains open.",
        "The Bar prefix has its own producer.",
    ])
    p.save("cage")

    p = Plate("PULL, PUSH and Return", "59", "B-first · separate held ends and separate receipts")
    curves = packet["curves"]
    b = {k: value["B"] for k,value in curves.items()}
    p.panel("Native PRETEND · +1 FROM and −1 TOWARD",
            [(b["neutral"]["approaching"],"quiet"),(b["push"]["approaching"],"violet"),(b["pull"]["approaching"],"teal")],
            elevation, [(b["push"]["held"],"FROM"),(b["pull"]["held"],"TOWARD")])
    world = prior["plan"]
    p.panel("Retained B plan · crossings at unequal depth",
            [(world["civic_tunnel"]["B"],"teal"),(world["filed_layering_curve"]["B"],"violet")]+
            [(closed(world["two_candidate_squares"][key]["B"]),"quiet") for key in ("here","there")], plan, [(pin,"") for pin in world["ground_pin_offers"]["B"]])
    mark = packet["neutral_marks"]["B"]["cob"]
    p.panel("B elevation · independent standing COB", [(world["civic_tunnel"]["B"],"teal"),
            (world["filed_layering_curve"]["B"],"violet"), ([mark["point"],mark["tip"]],"red")],
            elevation, [(mark["tip"],"TIP")])
    p.notes("The inverse keeps its own held end", [
        f"Wrong held end leaves {moves['wrong_hold_inverse_error']:.6f}.",
        f"Independent courses differ {moves['same_index_push_pull_error']:.6f}.",
        "Six projected crossings separate in depth.",
        "B chart does not furnish an owner receipt.",
        "COB Mark stands. Loaded passage stays open.",
    ])
    p.save("pull-plan")

    evidence = dict(sources=SOURCES, native_fixture=packet, table=table,
                    handle=dict(issued=handle["handle"], support=handle["table"]),
                    cage_controls=cage, bar_controls=moves, signed_leaves=flaps,
                    retained_zeroes=dict(stitch=stitch, seat=w["seat"], placeholders=zero["placeholders"],
                                         loop=prior["loop"]),
                    retained_plan=world, retained_lily_pads=prior["sections"])
    (HERE / "evidence.json").write_text(json.dumps(evidence, indent=2, sort_keys=True)+"\n")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("native_packet", type=Path)
    main(parser.parse_args().native_packet)
