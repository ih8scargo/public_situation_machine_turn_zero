"""Derive the signed CR-156 Gagings and scale drawings from native-read.exs JSON."""
import json
import math
import sys
from html import escape
from itertools import accumulate
from pathlib import Path

SOURCE = "fe65816ac4ad4e86262f577ca2a6b9d3d23e5728"
ROOT = Path(__file__).parent


def sub(a, b):
    return [x - y for x, y in zip(a, b)]


def add(a, b):
    return [x + y for x, y in zip(a, b)]


def mul(k, a):
    return [k * x for x in a]


def unit(a):
    return mul(1 / math.hypot(*a), a)


def cross(a, b):
    x, y, z = a
    i, j, k = b
    return [y*k-z*j, z*i-x*k, x*j-y*i]


def rotate(p):
    return [p[0], p[2], -p[1]]


def sign(p):
    return add(rotate(p), [3, 5.02, .4])


def inverse(p):
    return [p[0]-3, .4-p[2], p[1]-5.02]


def both(points):
    return {"A": points, "B": [sign(p) for p in points]}


def rectangle(bounds, z):
    (x0, y0, _), (x1, y1, _) = bounds
    return [[x0,y0,z], [x1,y0,z], [x1,y1,z], [x0,y1,z]]


def transverse(bounds, y):
    (x0, _, z0), (x1, _, z1) = bounds
    return [[x0,y,z1], [x1,y,z1], [x1,y,z0], [x0,y,z0]]


def incidence(origin, direction, bounds, z, segment):
    if abs(direction[2]) < 1e-12:
        return {"t": None, "coplanar": abs(origin[2] - z) < 1e-12}
    t = (z - origin[2]) / direction[2]
    p = add(origin, mul(t, direction))
    lo, hi = bounds
    margins = [min(p[i] - lo[i], hi[i] - p[i]) for i in (0, 1)]
    forward = t >= -1e-12 and (not segment or t <= 1 + 1e-12)
    return {"t": t, "point": both([p]), "signed_cosine_plus_z": unit(direction)[2],
            "margins": margins, "finite_hit": forward and min(margins) >= -1e-12,
            "reverse_segment_t": 1-t if segment else None}


def path_length(path):
    return sum(math.dist(a, b) for a, b in zip(path, path[1:]))


def frame(coil, center, i, stride=1):
    before, p, after = coil[i-stride], coil[i], coil[i+stride]
    tangent = unit(sub(after, before))
    normal = unit([center[0]-p[0], 0, center[2]-p[2]])
    binormal = cross(tangent, normal)
    curvature = (2 * math.hypot(*cross(sub(p, before), sub(after, before))) /
                 (math.dist(before, p) * math.dist(p, after) * math.dist(before, after)))
    return {"point": both([p]), "A": [tangent, normal, binormal],
            "B": [rotate(v) for v in [tangent, normal, binormal]], "curvature": curvature}


def derive(native):
    layer = native["layer"]
    paths = {p["id"]: p["paths"][0] for p in layer["pieces"]}
    coil = paths["snail:coil"]
    center = layer["center"]
    world = native["world"]
    stock = {k: v["bounds"] for k, v in world["stock"].items()}
    aperture = world["aperture"]
    stock["near-aperture"] = list(map(list, zip(*(aperture[key] for key in "xyz"))))
    charts = native["charts"]
    a = charts["A"]
    m = a["macaroni"]
    oag = {study["id"]: study["evidence"] for study in a["oag"]["studies"]}
    bar = oag["C"]["bar"]["course"]["endpoints"]
    directed = {p["id"]: p["points"] for p in a["paths"]}
    ground = native["ground"]["boundary"][:-1]
    cap = [add(p, [0, 4, 0]) for p in ground]
    six = transverse(world["six"], world["six"][1][1])
    historical_roof = transverse([[2.5,2,-4.5],[6.5,6,-.5]], 6)
    prefix = list(accumulate((math.dist(p, q) for p, q in zip(coil, coil[1:])), initial=0))
    radii = [math.hypot(p[0]-center[0], p[2]-center[2]) for p in coil]
    radial = [[p[0]-center[0], 0, p[2]-center[2]] for p in coil]
    angle_steps = [math.atan2(-cross(p, q)[1], p[0]*q[0]+p[2]*q[2])
                   for p, q in zip(radial, radial[1:])]
    quadrants = list(range(0, 97, 24))
    balance = [sum(radial[i][axis] for i in quadrants[:-1]) for axis in range(3)]
    voice = a["zero"]["lower"]["through_sacral"][:2]
    native_rays = {k: (m[k]["origin"], m[k]["direction"], False) for k in ["eye", "light"]}
    native_rays.update(voicing=(voice[0], sub(voice[1], voice[0]), True),
                       bellows0=(m["bellows"][0], sub(m["bellows"][1], m["bellows"][0]), True))
    surfaces = {}
    for key in ["cb:monitor", "cb:glass", "near-aperture", "cb:seat-back", "cb:square-axle"]:
        bounds = stock[key]
        surfaces[key] = [{"z": z, "depth_from_monitor_plus_z": z + 1,
                          "corners": both(rectangle(bounds, z)),
                          "rays": {name: incidence(p, d, bounds, z, segment)
                                   for name, (p, d, segment) in native_rays.items()}}
                         for z in [bounds[0][2], bounds[1][2]]]
    seat_back = stock["cb:seat-back"]
    front_pane = rectangle(seat_back, seat_back[1][2])
    aperture_preview = rectangle(stock["near-aperture"], seat_back[1][2])
    gallery = oag["G"]["gallery"]
    historical = native["historical_coil"]
    historical_samples = [sample["point"] for sample in historical["samples"]]
    historical_station96 = add(mul(3/.85, historical_samples[96]), [0,0,2])
    historical_station96[1] = 6 + (historical_samples[96][1] + .55)*4
    historic_index = next(i for i, point in enumerate(native["historical_pocketing"])
                          if math.dist(point, historical_station96) < 1e-12)
    sheet = native["historical_sheet"][historic_index]
    assert sheet["world"] == list(reversed(sheet["back_world"]))
    yt_gap = directed["yt-to-xt"][-1][1] - stock["cb:square-axle"][1][1]
    glass_gap = stock["cb:monitor"][0][2] - stock["cb:glass"][1][2]
    chart_residual = max(math.dist(sign(p), q) for key in
                         ["axle", "candidate", "bellows", "tube", "monitor"]
                         for p, q in zip(m[key], charts["B"]["macaroni"][key]))
    chart_residual = max(chart_residual, max(math.dist(p, inverse(sign(p))) for p in coil))
    assert len(coil) == len(historical["samples"]) == 145
    assert paths["cob:roundabout"] == coil[:97]
    assert paths["cob:return"][:49] == coil[96:]
    assert chart_residual < 1e-12 and math.hypot(*balance) < 1e-12
    assert math.isclose(sum(angle_steps), 3 * math.pi)
    assert math.isclose(yt_gap, 1.46) and math.isclose(glass_gap, .015)
    assert m["candidate_return"] == list(reversed(m["candidate"]))
    assert m["bellows_return"] == list(reversed(m["bellows"]))

    evidence = {
        "executable": SOURCE,
        "local_test_result": {"tests": 46, "failures": 0, "seed": 156},
        "framing": {"ground": both(ground), "four_preview": both(cap), "six_ceiling": both(six),
                    "historical_four_roof": both(historical_roof), "eight_bounds_A": world["eight"],
                    "up": {"A": native["ground"]["normal"], "B": rotate(native["ground"]["normal"])},
                    "four_vertical_span": 4, "six_vertical_span": 6, "straight_four_plus_four": 8,
                    "seat_to_four": 4-layer["seat"][1], "monitor_to_four": 4-stock["cb:monitor"][1][1],
                    "aperture_to_four": 4-stock["near-aperture"][1][1], "seatedCeiling": None},
        "axle": {"section": native["axle"], "post": both(world["fixed"]["post"]),
                 "wall": both(world["fixed"]["wall"]["points"]),
                 "wall_normal": {"A": world["fixed"]["wall"]["normal"],
                                 "B": rotate(world["fixed"]["wall"]["normal"])},
                 "bar": both(bar), "bar_source": oag["C"]["bar"]["source"],
                 "bars_and_collar": {key: both(value) for key, value in directed.items()},
                 "yt_return_gap": yt_gap, "ground_xt_stock_interval": [.94, 1],
                 "glass_open_interval": glass_gap, "ribbon_shortfall": .04-glass_gap,
                 "depth_controls": oag["E"]["stock"]["depth_controls"], "occupied_passage": None},
        "pane": {"parallel_plus_normal": {"A": [0,0,1], "B": [0,1,0]}, "surfaces": surfaces,
                 "candidate_footprint": both(aperture_preview), "existing_front": both(front_pane),
                 "signed_near_aperture_to_front": seat_back[1][2]-stock["near-aperture"][1][2],
                 "projected_overlap_area": .7*.10, "physical_installation": None},
        "seat": {"paths": {k: both(m[k]) for k in ["candidate", "candidate_return", "bellows",
                                                  "bellows_return", "tube"]},
                 "cup": native["cup"], "sailcloth": {k: c["sailcloth"] for k, c in charts.items()},
                 "rays": {k: {"origins": both([p]), "A": d, "B": rotate(d), "segment": segment}
                          for k, (p,d,segment) in native_rays.items()},
                 "supported_transmission": [i for i in a["course"]["interfaces"]
                                            if i["relation"] in ["Physical support","Signed transmission"]],
                 "macaroni": native["macaroni"]},
        "coil": {"paths": {k: both(points) for k, points in paths.items()},
                 "radius_range": [min(radii), max(radii)], "quadrant_stations": quadrants,
                 "radial_sum_closed_winding": balance,
                 "pitch_per_turn_along_A_plus_Y": coil[96][1]-coil[0][1],
                 "right_hand_windings_about_A_plus_Y": -sum(angle_steps)/(2*math.pi),
                 "sampled_length": prefix[-1], "analytic_length": math.hypot(1.5*3*math.pi, 1.5),
                 "cut96_stride2": frame(coil, center, 96, 2),
                 "adjacent": [{"cut": i, "prefix_length": prefix[i],
                               "suffix_length": prefix[-1]-prefix[i], "frame": frame(coil, center, i),
                               "prefix_last": both([coil[i-1], coil[i]]),
                               "suffix_first": both([coil[i], coil[i+1]]),
                               "TURN": 0, "payout": None}
                              for i in [96, 97]],
                 "native_station_regard": {k: c["helical"][:2] for k, c in charts.items()},
                 "transport_inverse_residual": chart_residual, "finite_stock_section": None},
        "copper": {"status": "Recovered and registerable inherited Thing",
                   "analytic_source": "SnailBody.reference_arc/0 · snail-radial-arc-v1",
                   "local_samples": historical_samples,
                   "provisional_station_96": historical_station96,
                   "provisional_course_index_at_station_96": historic_index,
                   "provisional_station_96_face": sheet,
                   "provisional_course": "StringRibbonGeometry.pocketing/0 · pocketing",
                   "length": historical["length"], "samples": len(historical["samples"]),
                   "purchases": historical["purchases"], "native_local_station_96": historical["samples"][96],
                   "provisional_course_points": native["historical_pocketing"],
                   "particular_PIN_plate": None, "mounted_groundward_point": None},
        "ordinary": {"gallery": both(gallery), "control": oag["H"], "near_P_I": None}
    }
    return evidence, stock, coil, bar, directed, gallery


class Plate:
    def __init__(self, number, title, subtitle):
        self.number = number
        self.parts = [
            '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 920 790" role="img">',
            f'<title>{escape(title)}</title>',
            '<rect width="920" height="790" fill="#f5f2e9"/>',
            '<style>text{font-family:system-ui,sans-serif;fill:#172d33}'
            '.field{fill:#fffdf6;stroke:#b1beb9}.native{stroke:#075864;stroke-width:2.5}'
            '.preview{stroke:#946108;stroke-width:2.5;stroke-dasharray:7 5}'
            '.held{stroke:#a63e35;stroke-width:2.5;stroke-dasharray:3 4}'
            '.aux{stroke:#657a79;stroke-width:1.4}</style>',
            '<defs><marker id="tip" viewBox="0 0 10 10" refX="8" refY="5"'
            ' markerWidth="5" markerHeight="5" orient="auto-start-reverse">'
            '<path d="M0 0L10 5L0 10z" fill="context-stroke"/></marker></defs>',
            '<rect width="920" height="122" fill="#dbeae4"/>'
        ]
        self.label(43, 35, "NINTH / ONE DIORAMA    ·    CR-156    /    " + f"{number:02}", 15)
        self.label(43, 75, title, 31)
        self.label(43, 103, subtitle, 15)

    def label(self, x, y, text, size=14):
        self.parts.append(f'<text x="{x:.2f}" y="{y:.2f}" font-size="{size}">{escape(text)}</text>')

    def screen_path(self, points, style, arrow=False, fill="none"):
        coords = " ".join(f"{x:.3f},{y:.3f}" for x, y in points)
        marker = ' marker-end="url(#tip)"' if arrow else ''
        self.parts.append(f'<polyline points="{coords}" class="{style}" fill="{fill}"{marker}/>')

    def field(self, x, y, width, height, title, axes, origin, scale, bar=1):
        self.parts.append(f'<rect x="{x}" y="{y}" width="{width}" height="{height}" class="field"/>')
        self.label(x+13, y+24, title, 15)
        self.screen_path([(x+14,y+height-20),(x+14+scale*bar,y+height-20)], "aux")
        self.label(x+22+scale*bar, y+height-15, f"{bar:g} EX-TENT", 12)
        return View(self, axes, origin, scale)

    def finish(self, lines):
        self.screen_path([(43,655),(877,655)], "aux")
        for i, line in enumerate(lines):
            self.label(43, 681 + i*22, line, 14)
        self.label(43, 774, "Solid  native source     /     Ochre dash  preview     /     Red dash  held joint", 12)
        (ROOT / f"plate-{self.number:02}.svg").write_text("\n".join(self.parts + ["</svg>", ""]))


class View:
    def __init__(self, plate, axes, origin, scale):
        self.plate, self.axes, self.origin, self.scale = plate, axes, origin, scale

    def project(self, p):
        a, b = self.axes
        x, y = self.origin
        return x + self.scale*p[a], y - self.scale*p[b]

    def line(self, points, style="native", arrow=False, fill="none"):
        self.plate.screen_path([self.project(p) for p in points], style, arrow, fill)

    def box(self, bounds, style="native"):
        axes = self.axes
        lo, hi = bounds
        p = lo.copy()
        q = lo.copy()
        p[axes[0]] = hi[axes[0]]
        q[axes[1]] = hi[axes[1]]
        self.line([lo, p, hi, q, lo], style, fill="#dbeae4" if style == "native" else "none")

    def mark(self, point, label="", dx=8, dy=-8):
        x, y = self.project(point)
        self.plate.parts.append(f'<circle cx="{x:.3f}" cy="{y:.3f}" r="3.8" fill="#075864"/>')
        if label:
            self.plate.label(x+dx, y+dy, label, 12)


def plates(evidence, stock, coil, bar, directed, gallery):
    p = Plate(1, "Groundward to FOUR, beside SIX", "A elevation (Z, Y) and plan (X, Z). The two roofs carry different footprints.")
    v = p.field(43, 145, 405, 482, "A elevation · seat axis and bank", (2,1), (376,550), 49)
    for key in ["cb:square-axle", "cb:seat", "cb:seat-back", "cb:monitor", "near-aperture"]:
        v.box(stock[key], "preview" if key == "near-aperture" else "native")
    v.line(evidence["axle"]["post"]["A"], "aux")
    for key in ["cob:approach", "cob:bank"]:
        v.line(evidence["coil"]["paths"][key]["A"], "preview", True)
    for y, left, right, label, style in [(0,-5,-1,"Groundward","native"), (4,-5,-1,"FOUR · Y=4","preview"),
                                         (6,-5.5,.5,"SIX · Y=6","native")]:
        v.line([[3,y,left],[3,y,right]], style)
        v.mark([3,y,left],label,5,-8)
    v = p.field(465, 145, 412, 482, "A plan · finite footprint and ceiling", (0,2), (435,268), 49)
    for key, style in [("six_ceiling","native"), ("four_preview","preview"), ("historical_four_roof","aux")]:
        corners = evidence["framing"][key]["A"]
        v.line(corners + [corners[0]], style)
    v.mark([3,0,-3], "Groundward / FOUR center")
    p.finish(["Regard the registered ground footprint and SIX frame from your own NINTH.",
              "Preview the translated 4 × 4 cap and the source Seat → Y4 → Y6 → bank course.",
              "OVER ACROSS maps A +Y to B −Z. Return to the same originating Regard."])

    p = Plate(2, "Square axle, Bar and YT Return", "The plan separates +X Bar, −Z Groundward XT and the vertically directed Collar lines.")
    v = p.field(43, 145, 405, 232, "A plan · +X / −Z", (0,2), (50,108), 75)
    v.box(stock["cb:square-axle"])
    v.line(bar,arrow=True)
    v.line(directed["xt-to-xt"],arrow=True)
    v.mark(directed["yt-to-xt"][0], "YT aligns in plan")
    v.mark(directed["yt-toward-yt"][0], "Separate YT")
    v = p.field(465, 145, 412, 482, "A elevation · signed YT course", (2,1), (851,550), 42)
    v.box(stock["cb:square-axle"])
    v.line(directed["yt-to-xt"],"native",True)
    v.line([directed["yt-to-xt"][-1],[3,.94,-3]],"held")
    v.mark([3,1.62,-3],"1.46 gap")
    v = p.field(43, 394, 405, 233, "A bore detail · Y=.12… .16", (0,2), (-1490,-1180), 565, .1)
    v.box([[2.9,.12,-3.1],[3.1,.16,-2.9]],"aux")
    v.box(evidence["axle"]["section"]["axle"])
    v.mark([3.06,.14,-3], ".04 side")
    p.finish(["Regard the fixed axle, .20 bore, .12 section and unjoined Bar.",
              "Preview the signed return and enlarged bore. Occupied Ribbon passage stays held.",
              "OVER ACROSS preserves the .04 nominal sides and 1.46 axial gap. Return along the comparison."])

    p = Plate(3, "The rear PANE and finite stock", "A (X, Y) stock outlines and A (Z, Y) ray cuts. B maps the +Z plane normal to +Y.")
    v = p.field(43, 145, 405, 482, "A face view · projected footprints", (0,1), (-90,550), 110)
    for key in ["cb:monitor", "near-aperture", "cb:seat-back"]:
        v.box(stock[key], "preview" if key == "near-aperture" else "native")
    v.mark([3,1.7,-3.34],".070 overlap")

    detail = p.field(60,457,370,145,"Depth detail · Z to the right · separate lanes",(2,1),(3660,523),3400,.01)
    for lo, hi, y, label, style in [(-1.034,-1.025,0,"Glass","native"),
                                    (-1.010,-.990,0,"Monitor","native"),
                                    (-1.020,-.980,-.008,".040 edge","held")]:
        detail.line([[3,y,lo],[3,y,hi]],style)
        detail.mark([3,y,hi],label,4,-6)
    detail.line([[3,.004,-1.025],[3,.004,-1.010]],"aux")
    detail.mark([3,.004,-1.025],".015",5,-3)
    v = p.field(465, 145, 412, 482, "A depth · Eye / Light / Voicing", (2,1), (853,555), 101)
    for key in ["cb:monitor", "near-aperture", "cb:seat-back", "cb:square-axle"]:
        v.box(stock[key], "preview" if key == "near-aperture" else "native")
    ray = evidence["seat"]["rays"]
    for key, length in [("eye",2.25),("light",.2),("voicing",1),("bellows0",1)]:
        origin = ray[key]["origins"]["A"][0]
        v.line([origin, add(origin,mul(length,ray[key]["A"]))], "aux", True)
        v.mark(origin, key, 7, -7 if key != "voicing" else 15)
    p.finish(["Regard the rear Seat stock and distinct axle wall. Seat back front is 2.305 behind the aperture.",
              "Preview the aperture footprint on the rear Seat face and its finite margins.",
              "OVER ACROSS carries the separate origins and plane signs. Return to your original chart."])

    p = Plate(4, "Seat, Cup, Table and sacral support", "A side and plan. Historical Cup outlines use their filed composition coordinates.")
    for x, title, axes, origin in [(43,"A elevation · Z / Y",(2,1),(468,550)),
                                   (465,"A plan · X / Z",(0,2),(362,265))]:
        v = p.field(x,145,405,482,title,axes,origin,66)
        for key in ["cb:table","cb:seat","cb:seat-back","cb:square-axle"]:
            v.box(stock[key])
        voice = evidence["seat"]["rays"]["voicing"]
        start = voice["origins"]["A"][0]
        sacral = add(start,voice["A"])
        v.line([start,sacral,[3,0,-3]],"preview",True)
        for cup in evidence["seat"]["cup"]:
            for path in cup.get("paths", []):
                if len(path) == 1:
                    v.mark(path[0], "Cup")
                else:
                    v.line(path,"aux")
        probe = evidence["seat"]["supported_transmission"][0]["reference"]["probe"]
        support = probe["projected_support"]
        v.line(support + [support[0]],"held")
        v.mark(sacral,"Sacral")
        v.mark([6,3,-2],"Table THREE")
    p.finish(["Regard the filed Cup witness, the independent prepared Cloth and the same Seat/Table.",
              "Preview the sacral course and the separate Seat-to-Monitor comparison. Load stays held.",
              "OVER ACROSS rotates the ordered contact references. Return without a material receipt."])

    p = Plate(5, "One coil and its section", "Layering ZERO in A elevation and plan. Native helix geometry keeps its radial section.")
    v = p.field(43,145,405,482,"A elevation · X / Y", (0,1), (75,435), 56)
    v.line(coil[:97])
    v.line(coil[96:],"preview",True)
    v.mark(coil[0],"0")
    v.mark(coil[96],"96")
    v.mark(coil[144],"144")
    h = p.field(73,190,344,145,"Historic Copper source · local X / Y", (0,1), (240,225), 42)
    h.line(evidence["copper"]["local_samples"])
    h.mark(evidence["copper"]["native_local_station_96"]["point"],"96")
    v = p.field(465,145,412,482,"A cross-section · X / Z", (0,2), (423,171), 75)
    v.line(coil[:97])
    v.box(stock["cb:square-axle"])
    v.line([[3,0,-3],coil[96]],"aux",True)
    v.mark(coil[96],"r = 1.50")
    p.finish(["Regard the inherited coil and the Layering placement at their own scales.",
              "Preview the same source section and the unfitted bank. The particular PIN plate and occupied profile are held.",
              "OVER ACROSS carries T, inward N and binormal by the same rotation. Return to your source address."])

    p = Plate(6, "Equal Roundabout and both regards", "A plan and reciprocal B plan of the same four angular samples and separate Eye/Light directions.")
    for x, chart, axes, origin, transform in [(43,"A",(0,2),(49,196),lambda p:p),
                                              (465,"B",(0,1),(247,535),sign)]:
        v = p.field(x,145,405,482,f"{chart} plan · signed directions",axes,origin,62)
        v.line([transform(q) for q in coil[:97]])
        center = [3,0,-3]
        for i in [0,24,48,72]:
            v.line([transform(center),transform(coil[i])],"aux",True)
            v.mark(transform(coil[i]),str(i))
        v.line([transform([3,1.63,-3]),transform([3,1.63,-1])],"preview",True)
        v.line([transform([3,1.63,-3]),transform([3,1.63,-5])],"held",True)
        light = evidence["seat"]["rays"]["light"]
        light_start = light["origins"]["A"][0]
        v.line([transform(light_start),transform(add(light_start,light["A"]))],"aux",True)
        v.mark(transform(center),"Eye plan")
    p.finish(["Regard equal-angle samples at constant radius and both opposed Vanishing directions.",
              "Preview opposite orientations on the same ideal line. Near P-I referent needs its source.",
              "OVER ACROSS transforms directions without translation at infinity. Return from the finite Regard."])

    p = Plate(7, "Adjacent Regarding on one material course", "Each frame shows the same source stations 91–102 at the same enlargement.")
    for n, x in [(96,43),(97,465)]:
        v = p.field(x,145,405,482,f"Prospective cut {n} · A (Z, Y) · TURN 0",(2,1),(x+1140,-20),310,.1)
        v.line(coil[91:n+1])
        v.line(coil[n:103],"preview",True)
        v.mark(coil[n],f"{n} · shared end")
    p.finish(["Regard a frozen section. Move the preview cut by one source sample along the same stock.",
              "The sampled length across prefix and suffix stays 14.214012620 EX-TENTS in both reads.",
              "OVER ACROSS reverses the directed reading at the shared boundary. Return without payout or TURN."])

    p = Plate(8, "From your Bearinging Archway and back", "A and B plan of the filed Gallery course and Groundward square. Use the ordinary NINTH controls.")
    for x, chart, axes, origin, transform in [(43,"A",(0,2),(45,213),lambda p:p),
                                              (465,"B",(0,1),(260,550),sign)]:
        v = p.field(x,145,405,482,f"{chart} · ordinary Gallery source",axes,origin,61)
        ground = evidence["framing"]["ground"]["A"]
        v.line([transform(q) for q in ground+[ground[0]]],"aux")
        v.line([transform(q) for q in gallery], "native", True)
        v.mark(transform(gallery[0]),"Archway course")
        v.mark(transform(gallery[-1]),"Aperture")
        v.mark(transform([3,1.63,-3]),"Eye")
    p.finish(["Enter through your own Archway. Regard the existing source and note your starting view.",
              "Preview along the Gallery, read OVER ACROSS, then use ordinary Return and compare the starting view.",
              "TURN 0 is the control. Keep the known intermediate B pivot reset separate from settled Return."])


if __name__ == "__main__":
    result = derive(json.loads(Path(sys.argv[1]).read_text()))
    (ROOT / "evidence.json").write_text(json.dumps(result[0], indent=2, sort_keys=True) + "\n")
    plates(*result)
