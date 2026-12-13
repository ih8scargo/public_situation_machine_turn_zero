"""Reproduce the signed Needle–Mixing comparisons from immutable public sources."""

from hashlib import sha256
from html import escape
import json
from math import atan2, cos, degrees, dist, isclose, radians, sin, sqrt
from pathlib import Path
from subprocess import check_output

OUT = Path(__file__).resolve().parent
EXECUTABLE = "7da5cc0fc079b9426536b7c28b0c4153db8a8e10"
GROUNDWARD = "b28a795b77b0c7df6f57478b6804eb451603c780"
BODY = "be3cb1038315d5f27bd6cfc4151cbeedcae4213f"
AUDIT = "506dadf55b653c17d82dfe93fe8b87a168e56e0f"
TERMINAL = "6ccba7d0b14b3a35830acf408de7c81d756447d4"
AUTHORITY = "5013a90ca54080107b76cf9b37d5638dff2cb0c9"
HALL = "docs/engineering/hardening-appliance-hallway/one-appliance"
ARCH = "lib/public_situation_machine_turn_zero/architecture"
INSCRIPTION = "THIS ONE GIMBALIZINGINGINGABLE PITTONINGING PIVOTING ON-ON THING"
SOURCES = {}


def source(name, path, rev=EXECUTABLE, decode=json.loads):
    address = f"{rev}:{path}"
    body = check_output(["git", "show", address], cwd=OUT)
    SOURCES[name] = {"commit": rev, "path": path, "sha256": sha256(body).hexdigest(),
                     "blob": check_output(["git", "rev-parse", address], cwd=OUT, text=True).strip()}
    return decode(body)


def subtract(a, b):
    return [x - y for x, y in zip(a, b)]


def add(a, b):
    return [x + y for x, y in zip(a, b)]


def scale(vec, factor):
    return [factor * x for x in vec]


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def cross(a, b):
    return [a[1]*b[2] - a[2]*b[1], a[2]*b[0] - a[0]*b[2], a[0]*b[1] - a[1]*b[0]]


def unit(v):
    return scale(v, 1 / sqrt(dot(v, v)))


def vector_b(v):
    x, y, z = v
    return [x, z, -y]


def point_b(p):
    return add(vector_b(p), [3, 5.02, .4])


def point_a(p):
    x, y, z = p
    return [x - 3, .4 - z, y - 5.02]


def turn(point, center, axis, theta):
    v = subtract(point, center)
    angle = radians(theta)
    return add(center, add(add(scale(v, cos(angle)), scale(cross(axis, v), sin(angle))),
                           scale(axis, dot(v, axis) * (1 - cos(angle)))))


def signed_fit(shaft, receivers, center, axis, theta):
    mapped = [turn(p, center, axis, theta) for p in shaft]
    recovered = [turn(p, center, axis, -theta) for p in mapped]
    b = [turn(point_b(p), point_b(center), vector_b(axis), theta) for p in shaft]
    inverse = max(dist(a, r) for a, r in zip(shaft, recovered))
    assert inverse < 1e-12
    assert max(dist(point_b(a), p) for a, p in zip(mapped, b)) < 1e-12
    assert isclose(dist(*mapped), dist(*shaft), abs_tol=1e-12)
    residuals = [subtract(p, q) for p, q in zip(mapped, receivers)]
    return {"center_A": center, "center_B": point_b(center), "axis_A": axis,
            "axis_B": vector_b(axis), "degrees": theta, "mapped_A": mapped, "mapped_B": b,
            "residuals_A": residuals, "residuals_B": [vector_b(v) for v in residuals],
            "misses": [dist(p, q) for p, q in zip(mapped, receivers)], "inverse_error": inverse}


def station(p):
    return {"A": p, "B": point_b(p)}


def section_incidence(origin, direction, span, polygon):
    a, b, _, d = polygon
    edges = subtract(b, a), subtract(d, a)
    normal = unit(cross(*edges))
    incidence = dot(direction, normal)
    assert abs(incidence) > 1e-12
    t = dot(subtract(a, origin), normal) / incidence
    p = add(origin, scale(direction, t))
    uv = [dot(subtract(p, a), e) / dot(e, e) for e in edges]
    inside = all(0 <= x <= 1 for x in uv)
    return {"normal_A": normal, "normal_B": vector_b(normal), "signed_incidence": incidence,
            "parameter": t, "intersection": station(p), "section_uv": uv, "inside_polygon": inside,
            "forward_finite_contact": 0 <= t <= span and inside}


def recovery():
    charge = source("Human commission",
        "docs/correspondencing/bill-seventeenth-needle-mixing-conjoint-recommissioning-2026-12-12.md",
        AUTHORITY, bytes.decode)
    quarry = source("Original Quarry label", "giraffe/GIRAFFE-QUARRY.md", decode=bytes.decode)
    canon = source("Appointed morphology", "docs/architecture/constitutional-operationings/round-five-appointmenting.txt",
                   decode=bytes.decode)
    assert INSCRIPTION in quarry and INSCRIPTION in canon and "1.55 and 1.20" in charge
    medium = source("Medium constitutional settlement",
        "docs/architecture/constitutional-operationings/twenty-sixth-fitmenting-commissioning.md", decode=bytes.decode)
    assert all(label in medium for label in ("MEDIUM CASE", "MEDIUM SHOE", "STEADY PLUS STEADY"))
    inherited = source("Original signed bodily pivot", "priv/grounding/twentieth/lawful-relationings.json")
    continued = source("Two inherited bearing offices", "priv/grounding/twentieth/continuing-relationings.json")
    c = source("Native Needle and SEAM half-sections", "priv/grounding/twentieth/twentieth-c-relationings.json")
    operating = source("Addressed Mixing and Pan sections",
        "docs/architecture/inspectioning/one-working-machine/operating-witness.json")["route"]
    ground = source("Bill's Groundward conjunction", f"{HALL}/groundward-fitmenting/registrations.json", GROUNDWARD)
    anatomy = source("Signed medium anatomical landmarks and Pan", f"{HALL}/embodied-wedge-tail/measurements.json", BODY)
    seat_reader = source("Signed Seat bearing producer", f"{ARCH}/transverse_circuit.ex", decode=bytes.decode)
    angular_reader = source("Differentiated ON-ON appellations", f"{ARCH}/bounded_stage_one.ex", decode=bytes.decode)
    source("SEVENTH signed inverse, limits and section consumer", f"{ARCH}/transverse_regarding.ex", decode=bytes.decode)
    source("Separate licensed 180 degree material law", f"{ARCH}/projectioning_law.ex", decode=bytes.decode)
    source("Finite Valve producer", f"{ARCH}/clasped_sections.ex", decode=bytes.decode)
    source("Prepared SEVENTH and native finite Valve control",
        "docs/architecture/constitutional-invariants/twenty-fifth-closing.md", decode=bytes.decode)
    source("One versus second distinct SEAM contact",
        "docs/architecture/constitutional-invariants/twenty-fifth-three-joints.md", decode=bytes.decode)
    terminal = source("Signed 135 degree OVER ACROSS and separately resolved 180 degree roll",
        "docs/engineering/hardening-appliance-hallway/final-readiness/elevation-half/elevation.json", TERMINAL)
    earline = source("Earline's independent interaction and custody record",
        "docs/architecture/inspectioning/earline-fitmenting-audit/independent.json", AUDIT)
    assert "degrees: 135" in seat_reader and "a: unit([-1, 1, 0])" in seat_reader
    assert "degrees: 180" in seat_reader and "a: unit([1, 1, 1])" in seat_reader
    assert "regarding_degrees: 180" in angular_reader and "projection_degrees: 135" in angular_reader

    shaft, datum = c["tongue"]["needle"]["shaft"], inherited["pivot"]
    assert shaft == ground["needle_and_XT"]["native_shaft_A"]
    assert c["tongue"]["needle"]["installedFlip"] is None
    stations = operating["ribbon"][15:18]
    floor, valve, upper = [row["point"] for row in stations]
    assert [row["id"] for row in stations] == [
        "Mixing · ONWARD", "Groundward Selectioning Valve", "Mixing · UPSTANDING"]
    assert all(isclose(x, y) for x, y in zip([shaft[0][1], shaft[1][1], floor[1], valve[1], upper[1]],
                                            [1.20, 1.55, .92, 1.19, 1.47]))
    assert max(dist(p, point_a(point_b(p))) for p in shaft + [floor, valve, upper]) < 1e-12

    pivot = continued["pivot"]
    seated_bar = [c["seam"]["throat"][0], pivot["sacral"][1], c["seam"]["throat"][2]]
    a_y = [0, 1, 0]
    a_x = pivot["upper"]["axis"]
    ordered_needle = shaft[::-1]
    receivers = [floor, valve]
    controls = {
        "invented_X_axis_through_Valve_half_turn": signed_fit(ordered_needle, receivers, valve, a_x, 180),
        "invented_Z_axis_through_Valve_half_turn": signed_fit(ordered_needle, receivers, valve, [0, 0, 1], 180),
        "seated_bar_upper_limit": signed_fit(ordered_needle, receivers, seated_bar, a_x, pivot["upper"]["step"]),
        "seated_bar_out_of_range_half_turn": signed_fit(ordered_needle, receivers, seated_bar, a_x, 180),
        "upper_seam_out_of_range_half_turn": signed_fit(ordered_needle, receivers, c["seam"]["throat"], a_x, 180),
        "bodily_upper_out_of_range_half_turn": signed_fit(ordered_needle, receivers, datum, a_x, 180),
        "lower_90_yaw": signed_fit(ordered_needle, receivers, datum, pivot["lower"]["axis"], pivot["lower"]["step"]),
    }
    assert all(min(control["misses"]) > 0 for control in controls.values())
    assert all(isclose(p[1], q[1]) for p, q in zip(controls["lower_90_yaw"]["mapped_A"], ordered_needle))

    # These are deliberately one-dimensional. A comparison of equal ordinates cannot mount finite material.
    n_upper, n_lower, m_lower, m_valve, m_upper = 1.55, 1.20, .92, 1.19, 1.47
    images = [2 * m_valve - y for y in (n_upper, n_lower)]
    residual = [p - q for p, q in zip(images, (m_lower, m_valve))]
    pair_centers = [(p + q) / 2 for p, q in ((n_upper, m_lower), (n_lower, m_valve))]
    best_center = sum(pair_centers) / 2
    best_residuals = [2 * best_center - p - q for p, q in ((n_upper, m_lower), (n_lower, m_valve))]
    assert all(isclose(a, b) for a, b in zip(residual, [-.09, -.01]))
    assert all(isclose(a, b) for a, b in zip(best_residuals, [-.04, .04]))

    pan = operating["stock"]["cb:seat"]["bounds"]
    seat_to_sacral = subtract(datum, pivot["seat"])
    hips = [anatomy["landmarks"][key]["A"] for key in ("Lhip", "Rhip")]
    assert isclose(seat_to_sacral[1], sum(abs(x) for x in residual))
    assert isclose(hips[0][1] - pan[1][1], abs(residual[0]) - abs(residual[1]))
    assert isclose(dist(*shaft) - dist(floor, valve), abs(residual[0]) - abs(residual[1]))
    valve_polygon = stations[1]["vertices"]
    native_hit = section_incidence(shaft[0], a_y, dist(*shaft), valve_polygon)
    assert isclose(native_hit["parameter"], -.01) and not native_hit["inside_polygon"]
    trial = controls["invented_X_axis_through_Valve_half_turn"]["mapped_A"]
    trial_hit = section_incidence(trial[1], unit(subtract(trial[0], trial[1])), dist(*trial), valve_polygon)
    assert not trial_hit["forward_finite_contact"]
    margin = operating["native"]["minimumSeparatingMargin"]
    assert isclose(margin, -.15)
    assert ground["mixing_collar_cloth"]["mounted_valve_to_collar"] is None

    segments = c["seam"]["halfSections"]
    assert [row["extent"] for row in segments] == [.5, 1, 1.5, 2, 2.5]
    assert all(a["path"][-1] == b["path"][0] for a, b in zip(segments, segments[1:]))
    half_sections = [{"counter": i, "address": row["extent"], "from": station(row["path"][0]),
                      "toward": station(row["path"][-1]), "native_spans": len(row["path"])-1, "path_A": row["path"],
                      "developed_length": sum(dist(a, b) for a, b in zip(row["path"], row["path"][1:]))}
                     for i, row in enumerate(segments, 1)]
    assert sum(row["native_spans"] for row in half_sections) == 33
    furnished_length = sum(row["developed_length"] for row in half_sections)
    assert isclose(furnished_length, 2.5)
    source("Exact full trace and half-section slicing",
        "docs/architecture/inspectioning/one-working-machine/twentieth-c-sources.mjs", decode=bytes.decode)
    bearing = unit([-1, 1, 0])
    assert isclose(degrees(atan2(bearing[1], bearing[0])), 135)
    cube = unit([1, 1, 1])
    ordered = [bearing, cross(cube, bearing), cube]
    assert abs(dot(cube, bearing)) < 1e-12
    assert isclose(dot(cross(ordered[0], ordered[1]), cube), 1)
    rolled = [turn(p, [0, 0, 0], cube, 180) for p in ordered]
    assert all(dist(a, b) < 1e-12 for a,b in zip(rolled, [scale(bearing,-1), scale(ordered[1],-1), cube]))
    historical = terminal["slice"]
    assert all(dist(a,b) < 1e-12 for a,b in zip(rolled, historical["signed_section_end_a"]+[cube]))
    assert all(dist(vector_b(a),b) < 1e-12 for a,b in
               zip(rolled,historical["signed_section_end_b"]+[vector_b(cube)]))
    return {
        "source_inventory": SOURCES,
        "signed_terminal_opening_slice": {
            "ordered_start_A": ordered, "ordered_roll_180_A": rolled,
            "ordered_start_B": [vector_b(v) for v in ordered],
            "ordered_roll_180_B": [vector_b(v) for v in rolled],
            "transverse_dot_resolved_tangent": dot(cube,bearing),
            "body_elevation_degrees": terminal["body_elevation"]["a"]["elevation"],
            "matched_45_pitch_delta": terminal["body_elevation"]["pitch_change_degrees"],
            "SEVENTH_Road": terminal["seventh_order"],
            "preserved_throat_controls": terminal["throat_controls"],
        },
        "build": EXECUTABLE, "geometry": ground["geometry"],
        "pivot": {"inscription": INSCRIPTION, "bodily_origin": station(datum),
                  "upper_SEAM_center": station(c["seam"]["throat"]),
                  "seated_ON_ON_center": station(seated_bar), "seated_Bar_axis": {"A": a_x, "B": vector_b(a_x)},
                  "lower": {**pivot["lower"], "axis_B": vector_b(pivot["lower"]["axis"])},
                  "upper": {**pivot["upper"], "axis_B": vector_b(a_x)},
                  "prepared_Seat_135_direction": {"A": bearing, "B": vector_b(bearing)},
                  "prepared_180_reference": {"A": cube, "B": vector_b(cube)},
                  "native_Needle_reciprocal_vector_mapping": c["tongue"]["needle"],
                  "installed_Needle_Mixing_pivot": None},
        "stations": {name: station(p) for name,p in zip(("needle_1.55", "needle_1.20", "mixing_1.47",
                        "valve_1.19", "mixing_.92"), ordered_needle + [upper, valve, floor])},
        "coverage": {"needle": dist(*shaft), "upper_Mixing": dist(valve, upper),
                     "lower_Mixing": dist(floor, valve), "full_Mixing": dist(floor, upper),
                     "Pan_enclosure": pan[1][1] - pan[0][1],
                     "Seat_to_Pan_closure": pan[0][1] - pivot["seat"][1],
                     "Seat_to_sacral_A": seat_to_sacral, "Seat_to_sacral_B": vector_b(seat_to_sacral),
                     "Seat_to_sacral_chord": dist(datum, pivot["seat"]),
                     "Seat_to_Axle_gap": pivot["seat"][1] - c["tongue"]["axle"][0][1],
                     "hip_span": dist(*hips), "hip_to_Pan_vertical": hips[0][1] - pan[1][1],
                     "axle_to_Pan_candidate_stock": dist(*c["tongue"]["axle"]),
                     "native_Pan_margin": margin, "native_Pan": pan,
                     "detached_relief_margin": operating["installed"]["minimumSeparatingMargin"]},
        "scalar_trial": {"signed_residual_definition": "trial image minus receiver",
                         "center": m_valve, "images": images, "signed_residuals_A_Y": residual,
                         "signed_residuals_B_Z": [-r for r in residual],
                         "sum_magnitudes": sum(abs(x) for x in residual),
                         "difference_magnitudes": abs(residual[0])-abs(residual[1]),
                         "unturned_tops_A_Y": n_upper-m_upper, "centers_for_one_mate_each": pair_centers,
                         "unappointed_balanced_center": best_center, "balanced_residuals_A_Y": best_residuals,
                         "minimum_maximum_scalar_miss": max(abs(x) for x in best_residuals)},
        "rigid_controls": controls, "valve_crossings": {"outline_A":valve_polygon,
             "outline_B":[point_b(p) for p in valve_polygon], "native_needle":native_hit, "trial_X":trial_hit},
        "five_inherited_half_sections": half_sections,
        "SEAM_coverage": {"five_half_sections_developed": furnished_length,
                          "complete_source_trace_developed": c["seam"]["totalSampleLength"],
                          "untaken_after_five": c["seam"]["totalSampleLength"] - furnished_length},
        "distinct_half_section_boundary_count": len(half_sections)+1,
        "independent_audit_scope": {"bill_checkpoint": earline["proposal"], "separate_audit": AUDIT,
            "ordinary_comparison": earline["results"]},
        "held": {"installed_common_axis": None, "occupied_clearance": None, "authenticated_new_receipt": None,
                 "issued_Registrationing": None},
    }


def draw(data):
    navy, blue, green, gold, red = "#152b43", "#1464a3", "#21674b", "#956018", "#a73d4d"
    ink, paper, ruled = "#182d44", "#f6f4ef", "#d2dbe4"
    out = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1160 870" width="1160" height="870" role="img" aria-labelledby="title">']
    def tag(name, value="", **attrs):
        args = " ".join(f'{k.replace("_","-")}="{escape(str(v), quote=True)}"' for k,v in attrs.items())
        out.append(f"<{name} {args}>{escape(value)}</{name}>")

    def label(x, y, value, size=15, color=ink, weight=400):
        tag("text", value, x=x, y=y, fill=color, font_size=size, font_weight=weight,
            font_family="DejaVu Sans, sans-serif")

    def line(points, color, dash="none", width=2):
        tag("polyline", points=" ".join(f"{x:.3f},{y:.3f}" for x,y in points),
            fill="none", stroke=color, stroke_width=width, stroke_dasharray=dash)

    def mark(x, y, color, radius=4):
        tag("circle", cx=x, cy=y, r=radius, fill=color)

    def panel(x, y, title):
        tag("rect", x=x, y=y, width=530, height=336, rx=12, fill="#fffefa", stroke=ruled)
        label(x+19,y+30,title,18,navy,700)

    tag("title","Needle–Mixing Region · Groundward signed sections",id="title")
    tag("rect", width="100%", height="100%", fill=paper)
    label(38,49,"Needle–Mixing Region · Groundward signed sections",29,navy,700)
    label(39,78,"A and B carry the same finite stock. The scalar reflection has no assigned physical pivot.",15)

    panel(38,104,"A elevation · finite stations and trial ordinates")
    py = lambda height: 357 - 245*(height-.83)
    for x, heads, color in ((118, "Needle", blue), (290,"Mixing Region",green),(460,"Trial image",red)):
        label(x-38,165,heads,14,color,700)
    families = [(118,[1.55,1.20],blue), (290,[1.47,1.19,.92],green), (460,[1.18,.83],red)]
    for x, heights, color in families:
        line([(x,py(h)) for h in heights],color,width=3)
        for h in heights:
            mark(x,py(h),color,4.5)
            label(x+10,py(h)+4,f"{h:.2f}",14,color)
    line([(300,py(.92)),(451,py(.83))],red,"3 5")
    line([(328,py(1.19)),(449,py(1.18))],red,"3 5")
    label(56,395,"A +Y height ↔ B −Z · .35 Needle and .55 Mixing",14)
    label(56,416,"Upper .28 · lower .27 · Pan enclosure .06",14)

    panel(592,104,"A plan · finite Valve footprint and shaft miss")
    plan = lambda p: (827+104*(p[0]-3),295-72*(p[2]+2.4))
    footprint = data["valve_crossings"]["outline_A"]
    line([plan(p) for p in footprint+[footprint[0]]],green,width=3)
    valve_x,valve_y = plan(data["stations"]["valve_1.19"]["A"])
    mark(valve_x,valve_y,green)
    shaft_x,shaft_y = plan(data["stations"]["needle_1.20"]["A"])
    mark(shaft_x,shaft_y,blue,6)
    line([(shaft_x,shaft_y),(valve_x,valve_y)],gold,"4 6")
    label(shaft_x+12,shaft_y+4,"Needle XZ",15,blue)
    label(valve_x+14,valve_y+4,"Valve XZ · .12 × .02",15,green)
    label(612,388,"A: Needle plane intercept at t = −.01, exterior.",14,red)
    label(612,413,"Valve remains closed for the native stock passage.",14)

    panel(38,460,"B signed section · source and trial direction")
    p_b = lambda p: (280+90*(p[1]-3.4), 738+100*(p[2]+.8))
    names = [("mixing_.92","ONWARD",green),("valve_1.19","Valve",green),("mixing_1.47","UPSTANDING",green)]
    line([p_b(data["stations"][key]["B"]) for key,_,_ in names],green,width=3)
    for key,name,color in names:
        x,y = p_b(data["stations"][key]["B"])
        mark(x,y,color)
        label(x+12,y+4,name,14,color)
    points = [data["stations"][key]["B"] for key in ("needle_1.20","needle_1.55")]
    line([p_b(p) for p in points],blue,width=3)
    x,y=p_b(points[1])
    label(x+9,y+5,"Needle −Z",14,blue)
    label(55,529,"+Y in A becomes −Z in B for the native course.",14)
    label(55,552,"The returned signs +.09 and +.01 belong to the",14,red)
    label(55,573,"scalar residual re-expressed in B.",14,red)

    panel(592,460,"SEAM · five inherited half-sections")
    sections=data["five_inherited_half_sections"]
    trace=[sections[0]["from"]["A"]]+[row["toward"]["A"] for row in sections]
    side = lambda p: (1024+154*(p[2]+1),726-141*(p[1]-1.05))
    for section in sections:
        color = blue if section["counter"] % 2 else green
        line([side(p) for p in section["path_A"]],color,width=3)
    for i,p in enumerate(trace):
        x,y=side(p)
        mark(x,y,blue)
        label(x-13,y-9,"FROM" if i==0 else f"{i/2:.1f}",13,blue)
    label(611,756,"Six ordered boundaries · 33 native sampled spans",14)
    label(611,778,"The two separate curvature joins remain open.",14,red)
    label(39,830,"Finite passage, mounted ON-ON coupling and consequential Registrationing remain HELD.",15)
    out.append("</svg>")
    (OUT/"sections.svg").write_text("\n".join(out)+"\n",encoding="utf-8")


if __name__ == "__main__":
    result = recovery()
    (OUT/"registrations.json").write_text(json.dumps(result, indent=2, ensure_ascii=False, sort_keys=True)+"\n",
                                           encoding="utf-8")
    draw(result)
