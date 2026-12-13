"""Generate signed common-frame fitting calculations and the compact inspection plates."""
import html
import json
import math
import subprocess
from pathlib import Path

HERE = Path(__file__).resolve().parent
BUILD = "46ba59f27e7cbfa360e59f9bb7956e0459abe55d"
ATLAS = "docs/architecture/inspectioning/machine-atlas/"
WORKING = "docs/architecture/inspectioning/one-working-machine/"
HALLWAY = "docs/engineering/hardening-appliance-hallway/"
STITCH = "b34245247ae1a41409dac46bd29b63837d3a3283"
THIRTEEN = "f412118ba652d663351b32a4e671c5a446824dba"
VIEW_B = "11643b9aa1a506ec9bdd71df797140e2bce7ad56"


def source(path, commit=BUILD):
    return json.loads(subprocess.check_output(["git", "show", f"{commit}:{path}"]))


def add(a, b):
    return [p + q for p, q in zip(a, b)]


def sub(a, b):
    return [p - q for p, q in zip(a, b)]


def mul(a, b):
    return [p * b for p in a]


def dot(a, b):
    return sum(p * q for p, q in zip(a, b))


def norm(a):
    return math.sqrt(dot(a, a))


def chart_b(p):
    x, y, z = p
    return [x + 3, z + 5.02, .4 - y]


def chart_a(p):
    x, y, z = p
    return [x - 3, .4 - z, y - 5.02]


def near(a, b, epsilon=1e-9):
    assert norm(sub(a, b)) < epsilon, (a, b)


def delta_b(p):
    x, y, z = p
    return [x, z, -y]


def segment_pair(first, second):
    """Closest finite points, with both source parameters and the signed displacement."""
    a, b = first
    c, d = second
    u, v, w = sub(b, a), sub(d, c), sub(a, c)
    uu, uv, vv = dot(u, u), dot(u, v), dot(v, v)
    wu, wv = dot(w, u), dot(w, v)
    clip = lambda x: min(1, max(0, x))
    candidates = [(s, clip((wv + s * uv) / vv)) for s in (0, 1)] if vv else [(0, 0), (1, 0)]
    candidates += [(clip((t * uv - wu) / uu), t) for t in (0, 1)] if uu else [(0, 1)]
    determinant = uu * vv - uv * uv
    if determinant > 1e-20:
        s, t = (uv * wv - vv * wu) / determinant, (uu * wv - uv * wu) / determinant
        if 0 <= s <= 1 and 0 <= t <= 1:
            candidates.append((s, t))

    def row(terms):
        s, t = terms
        p, q = add(a, mul(u, s)), add(c, mul(v, t))
        displacement = sub(q, p)
        return {"distance": norm(displacement), "from_a": p, "toward_a": q,
                "from_parameter": s, "toward_parameter": t,
                "delta_a": displacement, "delta_b": delta_b(displacement)}

    return min(map(row, candidates), key=lambda x: x["distance"])


def polyline_pair(line, reference):
    return min((dict(segment_pair(pair, reference), source_segment=i)
                for i, pair in enumerate(zip(line, line[1:]))), key=lambda x: x["distance"])


native = json.loads((HERE / "native.json").read_text())
assert native["build"] == BUILD
arch = source(ATLAS + "third/joints-witness.json")
rail = source(ATLAS + "third/rail-source.json")["samples"]
op = source(WORKING + "operating-witness.json")
first = source("docs/engineering/bill-thirteen/twenty-eighth/full-pittoning/witness.json", THIRTEEN)
seventh = source(HALLWAY + "view-b-remainders/staging.json", VIEW_B)
cameras = {
    "Situated Table Camera": native["frames"]["camera"],
    "Bellows aperture": arch["seam"]["ray"][-1],
    "Seated Regarding Eye": native["bar_and_optics"]["eye"]["origin"],
    "Independent Projectioning Light": native["bar_and_optics"]["light"]["origin"],
    "Snail SEAM midpoint": [3, 2.4, -1],
}
arch_string = arch["seam"]["string"]
piton = [3, 1.49, -2.81]
vanishing = arch_string[5]
table_ray = [cameras["Situated Table Camera"], arch_string[4]]
bellows_tail_query = [vanishing, cameras["Bellows aperture"]]
assert "string/4" in native["chart_comparisons"]["A"]["situated"]["material"]
table_sight = native["chart_comparisons"]["A"]["situated"]
assert not table_sight["available"] and table_sight["inside_tamping"] and not table_sight["inside_aperture"]
assert table_sight["aperture_parameter"] > 1 > table_sight["tamping_parameter"]
bars = {key: native["frames"][key] for key in ["native_bar", "bar", "seam"]}
bar_results = {}
for name, bar in bars.items():
    bar_results[name] = {
        "registered_string": polyline_pair(arch_string, bar),
        "table_sight_to_string_4": segment_pair(table_ray, bar),
        "vanishing_toward_bellows": segment_pair(bellows_tail_query, bar),
        "detached_piton_center": segment_pair([piton, piton], bar)
    }
    for row in bar_results[name].values():
        near(chart_a(chart_b(row["from_a"])), row["from_a"])
assert bar_results["bar"]["registered_string"]["distance"] > 1
assert bar_results["native_bar"]["registered_string"]["distance"] > .05

coil = op["assembly"]["coil"]
rail_points = [s["point"] for s in rail]
first_face = first["registration"]["cage_face_events"][0]
assert len(coil) == 145 and len(rail) == 169 and len(first["registration"]["cage_face_events"]) == 13
for data in rail:
    x, y, z = data["source"]
    near(data["point"], [z + .4, y + 1.31, -x - 2.62])
terminal = coil[-1]
near(native["chart_comparisons"]["A"]["junction"]["signed_offset"], sub(rail_points[-1], terminal))
near(native["chart_comparisons"]["B"]["junction"]["signed_offset"], delta_b(sub(rail_points[-1], terminal)))
rail_nearest = polyline_pair(rail_points, [terminal, terminal])
rail_nearest["start_id"] = rail[rail_nearest["source_segment"]]["id"]
rail_nearest["end_id"] = rail[rail_nearest["source_segment"] + 1]["id"]
whole_nearest = min((dict(polyline_pair(rail_points, pair), coil_segment=index)
                     for index, pair in enumerate(zip(coil, coil[1:]))), key=lambda x: x["distance"])
assert whole_nearest["distance"] > 0
for hand, degrees in [("-1", [0, -90, -180]), ("1", [0, 90, 180])]:
    near([s["degrees"] for s in native["horn"][hand]], degrees)
assert dot(native["horn"]["1"][1]["normal"], native["horn"]["-1"][1]["normal"]) < -.999999999
assert native["phase"]["closed_light"]["a"]["hit"]["inside"] is False
assert abs(native["valve"]["native_margin"] + .15) < 1e-9

out = {
    "build": BUILD, "world": native["geometry"],
    "pittoning": {
        "camera_and_separate_references_A": cameras, "camera_and_separate_references_B": {k: chart_b(v) for k, v in cameras.items()},
        "registered_bar_A": bars, "registered_bar_B": {k: list(map(chart_b, v)) for k, v in bars.items()},
        "archival_string_A": arch_string, "situated": native["chart_comparisons"]["A"]["situated"],
        "tail_to_prepared_bellows": bellows_tail_query, "tail_delta_to_bellows": sub(*bellows_tail_query[::-1]),
        "closest_finite_centerlines": bar_results,
        "mount_and_physical_clearance": None
    },
    "cob": {"junction": native["chart_comparisons"]["A"]["junction"], "nearest_retained_rail_to_placed_terminal": rail_nearest,
            "nearest_among_both_placed_polylines": whole_nearest, "historical_first_positive_cage_face": first_face,
            "historical_cage_face_count": 13, "historical_embedding": first["registration"]["opening_embedding"],
            "historical_vertical_gap": first["registration"]["opening_trial_rail_y_gap_lower_bound"]},
    "seventh": {"station": seventh["station"], "chord": seventh["chord"], "developed": seventh["developed"],
                "remainder_and_return": seventh["seven"]},
    "archive_sources": {"stitch": STITCH, "thirteen": THIRTEEN, "view_b": VIEW_B},
}
(HERE / "fittings.json").write_text(json.dumps(out, indent=2, ensure_ascii=False) + "\n")

seat, sacral = op["datum"]["seat"], op["datum"]["sacral"]
needle = [[2.30,1.20,-1.40],[2.30,1.55,-1.40]]
gauge = native["gauge"]["section"]
interval = [.18367346938775564,.30612244897959245]
gauge_block = [add(gauge[0], mul(sub(gauge[1], gauge[0]), t)) for t in interval]
pivot = native["tamping"]["frames"]["square"]["where"]
tamp = native["tamping"]["frames"]["tamp"]["where"]
floor = [4.50,-.32,-3]
door = [4.34,.62,-3]
issuing = [3,2.4,-1]
views = [
    ("01 · PITTONING / Camera / Bar", "RESOLUTIONING REQUIRED", (2, 1),
     [("registered String", arch_string), ("upper Bar", bars["native_bar"]), ("seated ON-ON Bar", bars["bar"]),
      ("Table Camera → String /4", table_ray), ("VANISHING → Bellows", bellows_tail_query), ("detached +X/+Y PITON", [piton])],
     ["FROM Camera · THROUGH registered Line · TOWARD terminus", "Situated ray reaches the aperture plane after its target", "Upper and seated Bar centerlines have different misses"]),
    ("02 · COB ONWARD / loaded course", "RESOLUTIONING REQUIRED", (0, 1),
     [("145 placed", coil), ("169 FLICK Rail", rail_points), ("current endpoint gap", [terminal, rail_points[-1]]),
      ("historical first finite EIGHT face", [first_face["point"]["a"]])],
     ["13 old Opening Slice faces · separate placed sources", "Finite entry, loaded four Feet, Line and exit held", "Actual authored receiver and custody determine next address"]),
    ("03 · Gauge / supported coupling", "RESOLUTIONING REQUIRED", (2, 1),
     [("Gauge section", gauge), ("required Seat-back block", gauge_block), ("Seat ONE", [seat]),
      ("finished Table", [[6,3.02,-2]])],
     ["FOUR/SIX/EIGHT radii 1/1.5/2 · 25 matched addresses", "Required block [.183673469388, .306122448980]", "Same-source station attachment and load require measurement"]),
    ("04 · Cushion / Wind Bag / Valve", "RESOLUTIONING REQUIRED", (2, 1),
     [("bag and inlet/outlet", [[2.25,1.275,-1.425],[2.36,.76,-3.23],[2.36,.82,-2.94]]),
      ("Pan section", [[3,1.04,-3.35],[3,1.10,-3.35],[3,1.10,-2.65],[3,1.04,-2.65],[3,1.04,-3.35]]),
      ("U3 fore-oblique", [[3.08,1.45,-2.10],[3.08,.67,-2.82]]), ("vertical Pan hit", [[3.08,1.45,-2.82],[3.08,1.115,-2.82]])],
     ["Positive detached approach · vertical t≈.42949 refuses", "Cushion .68/Pan .70 and .005 PINNING offset retained", "Preserve occupied load/transmission as separate operand"]),
    ("05 · Eyes THROUGH the flexible U", "RESOLUTIONING REQUIRED", (2, 1),
     [("fixed Eye ray", [native["phase"]["closed_eye"]["a"]["origin"],native["phase"]["closed_eye"]["a"]["hit"]["point"]]),
      ("independent Light ray", [native["phase"]["closed_light"]["a"]["origin"],native["phase"]["closed_light"]["a"]["hit"]["point"]]),
      ("SEAM datum", [issuing]), ("TAMP OUT control", [pivot,tamp])],
     ["Rays retain independent origins and source addresses", "135° middle U appointment · deflected faces/pivot required", "Finite pairs, entry and exit require a shared signed frame"]),
    ("06 · Open YT toward YT / Pan", "RESOLUTIONING REQUIRED", (2, 1),
     [("closed Pan stroke", [[3.18,.92,-3.02],[3.18,1.19,-3.02],[3.18,1.47,-3.02]]),
      ("first Pan hit −.15", [[3.18,1.04,-3.02]]),
      ("aimed Light to prepared receiver", [native["phase"]["aimed_light"]["origin"],native["phase"]["aimed_light"]["receiving"]["point"]])],
     ["Relieved comparison +.042367866 · ring +.021183933", "Closed Light V=1.217424691 · aimed aperture t=0", "Moving polygon, forward support and ASSENT held"]),
    ("07 · Voicing / Gallery Door and Floor", "RESOLUTIONING REQUIRED", (0, 1),
     [("Mouth · Neck · rear Cup", [[3,1.568,-2.957],[3,1.50,-3.055],[3,1.81,-3.69]]),
      ("Floor → Door gauge", [floor,door]), ("Quilling Needle", needle), ("Cage receiving face", [[4.275128257,.495552166,-2.947043475]])],
     ["−90° about +Z and (−.16,+.94,0) · source gauge", "R58 center +.24 / shifted −.01 · body linkage separate", "Authored source and registered input retain their own roles"]),
    ("08 · Hamburger receiving faces", "RESOLUTIONING REQUIRED", (2, 1),
     [("G04 HERE", [[3,2.4,-5],issuing]), ("G04 Monitor", [issuing,[3,-1.6,-1]]),
      ("G04 STAGING", [issuing,[3,5.2284271247,1.8284271247]]),
      ("Groundward and NINTH anchors", [[3,0,-3],[1.97,3.91,-1]])],
     ["3 source Squares · +X common edge · 90° / 135°", "Registered Computer/Floor sources usable in current shell", "2 particular faces and native Door incidence to recover"]),
    ("09 · Ribbon / Horn receiving", "RESOLUTIONING REQUIRED", (2, 1),
     [("surveyed steering column", [[3,1.50,-2.48],[3,1.50,-2.36]]),
      ("prepared signed receiver", native["phase"]["receiver_footprint"] + [native["phase"]["receiver_footprint"][0]])],
     ["Ribbon source normals at purchase 18 are +Z / −Z", "Physical 180° hand needs midpoint witness and mounted axis", "Own Tuple Ship and same-Letter ASSENT retain scope"]),
    ("10 · Bar 26→25 and N18/M19", "RESOLUTIONING REQUIRED", (0, 1),
     [("seated Bar", bars["bar"]), ("historical high Bar", bars["native_bar"]), ("historical signed STAGING Road", seventh["path"]["A"])],
     ["THE 3 · PUBLIC 6 · SITUATION 9 · MACHINE 7", "18/25=.72 · historical scalar THREE/FOUR equality", "Measure ordered sections, finite opening and clear passage"]),
    ("11 · Directional TAMPING read", "RECOVERED · REVERSIBLE", (2, 1),
     [("Square → AWAY → TAMP OUT", [pivot,tamp]), ("Human HERE", [native["tamping"]["here"]]), ("Eye and Light origins", [cameras["Seated Regarding Eye"],cameras["Independent Projectioning Light"]])],
     ["World A V=(0,.513044102,.858362248)", "B V=(0,.858362248,−.513044102) · +1 and exact inverse", "Fixed HERE and rays · overtravel refuses · custody holds"]),
]


def draw_plates():
    width, height = 1100, 2030
    pieces = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" viewBox="0 0 {width} {height}" role="img" aria-labelledby="title desc">',
              '<title id="title">THE PUBLIC SITUATION MACHINE · Conjoint fitting plates</title>',
              '<desc id="desc">Eleven signed World A sections. Each view names its plotted axes and the fitting or evidence boundary. Numerical data and exact source links accompany the plates.</desc>',
              '<rect width="100%" height="100%" fill="#f0f4f7"/>',
              '<g font-family="system-ui, sans-serif" fill="#132938">',
              '<text x="24" y="36" font-size="25" font-weight="700">THE PUBLIC SITUATION MACHINE</text>',
              '<text x="24" y="63" font-size="15">Conjoint fittings · World A orthographic sections · B = (X+3, Z+5.02, .4−Y)</text>']
    colors = ['#0a6288','#a04024','#006f52','#914982','#3d4f85','#705016']
    for i,(title,status,axes,lines,notes) in enumerate(views):
        x,y=24+(i%2)*538,84+(i//2)*320
        a,b=axes
        all_points=[p for _,line in lines for p in line]
        lows=[min(p[j] for p in all_points) for j in axes]
        highs=[max(p[j] for p in all_points) for j in axes]
        spans=[max(hi-lo,.14) for lo,hi in zip(lows,highs)]
        scale=min(470/spans[0],104/spans[1])
        def project(p):
            return (266+(p[a]-(lows[0]+highs[0])/2)*scale,
                    114-(p[b]-(lows[1]+highs[1])/2)*scale)
        pieces.extend([f'<g id="plate-{i+1:02}" transform="translate({x} {y})">',
            '<rect width="514" height="300" rx="7" fill="#fff" stroke="#b7c7d3"/>',
            f'<text x="16" y="26" font-size="17" font-weight="700">{html.escape(title)}</text>',
            f'<text x="16" y="47" font-size="11" fill="#405663">{status} · {"XYZ"[a]} → / {"XYZ"[b]} ↑ · equal scale within panel</text>',
            '<rect x="14" y="54" width="486" height="122" fill="#edf3f6"/>'])
        for k,(name,line) in enumerate(lines):
            color=colors[k]
            points=[project(p) for p in line]
            if len(points)>1:
                pairs=" ".join(f"{xx:.3f},{yy:.3f}" for xx,yy in points)
                pieces.append(f'<polyline points="{pairs}" fill="none" stroke="{color}" stroke-width="2"/>')
            for xx,yy in [points[0],points[-1]]:
                pieces.append(f'<circle cx="{xx:.3f}" cy="{yy:.3f}" r="3" fill="{color}"/>')
            ox,oy=17+(k%2)*244,192+(k//2)*15
            pieces.append(f'<text x="{ox}" y="{oy}" font-size="11" fill="{color}">{html.escape(name)}</text>')
        for j,note in enumerate(notes):
            pieces.append(f'<text x="16" y="{245+j*15}" font-size="11">{html.escape(note)}</text>')
        pieces.append('</g>')
    pieces.append('</g></svg>')
    (HERE / "plates.svg").write_text("\n".join(pieces)+"\n")


draw_plates()
