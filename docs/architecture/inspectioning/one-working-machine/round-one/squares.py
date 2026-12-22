"""Replay CR-168 supplement operands and generate the Round ONE SVG plates."""
import argparse
import json
from math import atan, degrees, dist, pi, radians, sqrt
from pathlib import Path
import sys

sys.dont_write_bytecode = True
from calibration import rodrigues, unit
from plate import BILL, ISO, SNAIL, STAGE_SEAL, X, Y, Z, Plate, add, cross, dot, fmt, from_git, link, mul, sub

FOLDER = Path(__file__).parent
GOV = "c95077cff36dd7f2788ef89ba1037f25008d011e"
ISSUE = "1452b9f010cd175faf336234cada3ddd0be6d7f9"
CHARGE = ("docs/engineering/hardening-appliance-hallway/addenda/"
          "conjoint-cr168-two-squares-bellows-table-six-reference-oag-2026-12-21.md")
ORIGINAL_BELLOWS = "161fc1ba5b164e5d2e5464a97fbd65eea2c830d5"
BELLOWS = "priv/grounding/twentieth/twentieth-c-relationings.json"
A04_REF = "fc2cb5102f920c93000372a57e8c88ddad3a0466"
A04 = BILL + "reciprocal-workshop/sixth-inscriptionings-witness.json"
WALL_REF = "f0587f5782a447219d4fb4ab63599a92ad1d9c69"
WALL = BILL + "cr161-cage-wall/evidence.json"
TUPLE = "lib/public_situation_machine_turn_zero_web/live/canonical_tuple_live.ex"
CUBICAL = "docs/architecture/geometry/cubical-commission-2026-11-15.txt"
GROUNDWARD = ("docs/correspondencing/bill-seventeenth-pittoning-groundward-"
              "attachment-addendum-2026-12-12.md")
ARC_FRAME = ([1, 0, 0], [0, 0, -1], [0, 1, 0])
XY, ZY, XZ = (X, Y), (Z, Y), (X, Z)
EPS = 1e-10


def closed(corners):
    return [*corners, corners[0]] if corners[0] != corners[-1] else corners


def turn(point, origin, axis, angle):
    return add(origin, rodrigues(sub(point, origin), axis, radians(angle)))


def chart(points, marks):
    origin, *tips = marks
    basis = [sub(tip, origin) for tip in tips]
    signed = [add(origin, [dot(row, p) for row in zip(*basis)]) for p in points]
    inverse = [[dot(axis, sub(p, origin)) for axis in basis] for p in signed]
    return {"B": signed, "inverse_A": inverse,
            "max_residual": max(dist(p, q) for p, q in zip(points, inverse))}


def plane_cut(origin, target, point, normal):
    chord = sub(target, origin)
    den = dot(chord, normal)
    if abs(den) < EPS:
        return None
    t = dot(sub(point, origin), normal) / den
    return {"t": t, "point": add(origin, mul(chord, t)), "within_segment": -EPS <= t <= 1+EPS}


def window_cut(origin, target, corners):
    a, b, _, d = corners[:4]
    u, v = unit(sub(b, a)), unit(sub(d, a))
    normal = unit(cross(u, v))
    hit = plane_cut(origin, target, a, normal)
    if hit is None:
        return None
    x, y = (dot(sub(hit["point"], a), axis) for axis in (u, v))
    w, h = dist(a, b), dist(a, d)
    margins = [x, w-x, y, h-y]
    return dict(hit, uv=[x, y], normalized_uv=[x/w, y/h], size=[w, h],
                margins=margins, inside=min(margins) >= -EPS, margin=min(margins),
                delta_from_center=[x-w/2, y-h/2], basis=[u, v, normal])


def reciprocal_window(origin, target, corners):
    forward = window_cut(origin, target, corners)
    reverse = window_cut(target, origin, corners)
    assert dist(forward["point"], reverse["point"]) < EPS
    assert abs(forward["t"] + reverse["t"] - 1) < EPS
    assert forward["inside"] == reverse["inside"]
    return dict(forward, reverse_t=reverse["t"], reverse_margin=reverse["margin"])


def annulus_cut(origin, target, center, normal, radius, bore):
    line = plane_cut(origin, target, center, normal)
    if line is None:
        return {"parallel_or_coplanar": True}
    r = dist(line["point"], center)
    return dict(line, radius_at_cut=r, rim_margin=radius-r, bore_margin=r-bore,
                in_stock=bore-EPS <= r <= radius+EPS)


def squares(native, house):
    flats = native["flats"]
    there = native["there"]
    old = house["squares"]
    marks = native["chart_marks"]
    hinge = flats["common_edge"][0]
    source_summary = {}
    for name, square in (("here_flat", flats["from"]), ("monitor_comparison", flats["toward"]),
                         ("there_originating", there["originatingThere"]),
                         ("there_prepared", there["preparedThere"]), ("stage", there["stage"])):
        corners = square["corners"]
        source_summary[name] = {**square, **chart(corners, marks)}
        assert source_summary[name]["max_residual"] < EPS

    here_back = [turn(p, hinge, X, 90) for p in flats["toward"]["corners"]]
    here_error = max(dist(p, q) for p, q in zip(here_back, flats["from"]["corners"]))
    there_back = [sub(p, there["translation"]) for p in there["preparedThere"]["corners"]]
    there_error = max(dist(p, q) for p, q in zip(there_back, there["originatingThere"]["corners"]))
    assert max(here_error, there_error) < EPS
    assert there["preparedThere"]["corners"] == old["prepared"]
    assert flats["from"]["corners"] == old["reliableHere"]
    owners = {name: {key: witness[key] for key in ("G", "basis", "chair", "corners",
                                                    "displayOffset", "physicalPairing")}
              for name, witness in house["apertures"].items()}
    return dict(source_summary, grounded=old["groundedHere"], common_edge=flats["common_edge"],
                here_rotation_inverse=here_error, there_translation_inverse=there_error,
                prospective_here_corner_samples=flats["points"], there_shift=there["translation"],
                there_depths=there["stageSignedDepths"], owners=owners,
                here_charts=native["here_charts"], grounded_margin=old["groundedCylinderMargins"],
                rear_mount=old["rearMount"])


def optics(native, atlas, corrective):
    source = from_git(ORIGINAL_BELLOWS, BELLOWS)
    filed = source["bellows"]
    assert filed == native["bellows"]
    eye = native["gaze"]["A"]["eye"]
    light = native["gaze"]["A"]["light"]
    start, aim = filed[0]["sight"][0], [3, 2.4, -1]
    assert start == eye["origin"]
    rows = []
    for row in filed:
        section = reciprocal_window(start, aim, row["section"])
        opening = reciprocal_window(start, aim, row["opening"])
        rows.append(dict(angle=row["angle"], section=section, opening=opening,
                         source_section=row["section"], source_opening=row["opening"],
                         source_basis=row["basis"], native_ray=row["sight"],
                         native_occlusion=row["nativeOcclusion"]))
    assert [row["opening"]["inside"] for row in rows] == [True, True, False, False]
    assert all(row["section"]["inside"] for row in rows)
    glass = native["glass"]["native_boundary"]
    aimed_glass = reciprocal_window(start, aim, glass)
    eye_glass = window_cut(eye["origin"], add(eye["origin"], eye["direction"]), glass)
    light_glass = window_cut(light["origin"], add(light["origin"], light["direction"]), glass)
    assert aimed_glass["inside"] and not eye_glass["inside"] and light_glass["t"] < 0
    cage = atlas["native"]["things"]["letter-cage"]["shapes"][0]["points"]
    apex = aimed_glass["point"]
    fan = [{"line": [apex, point], "forward_projection": dot(unit(sub(aim, start)), sub(point, apex)),
            "reverse_t_on_glass": 1.0}
           for point in cage[:4]]
    assert all(receiver["forward_projection"] < 0 for receiver in fan)

    # B rotates the same full frame. It preserves incidence even when t is outside [0,1].
    for row in rows:
        for name in ("opening", "section"):
            signed = chart([start, aim, *row["source_" + name]], native["chart_marks"])
            b_cut = reciprocal_window(*signed["B"][:2], signed["B"][2:])
            assert abs(b_cut["t"] - row[name]["t"]) < EPS
            assert abs(b_cut["margin"] - row[name]["margin"]) < EPS
            row[name]["B"] = b_cut
    assignments = [{"BIG": 24, "LITTLE": 36}, {"BIG": 36, "LITTLE": 24}]
    return dict(common_ray=[start, aim], shell=rows, glass=glass, cage=cage, aimed_glass=aimed_glass,
                fixed_eye=dict(eye, cut=eye_glass), projectioning_light=dict(light, cut=light_glass),
                fan=fan, assignments=assignments, elected_assignment=None,
                separate_up_receivers=corrective["regards"], bodily_two=source["paths"]["c-two"][0], physical_reciprocal_passage=None)


def table(native, house, beams):
    stock = native["table"]
    source_poses = native["table_poses"]
    ready = source_poses["0"]["section"]
    pivot, axis = ready["point"], ready["axis"]
    bore, radius = stock["bore"], stock["radius"]
    start, aim = beams["common_ray"]
    axial_clearance = abs(start[0] - pivot[0]) - radius
    assert axial_clearance > 0
    rim = add(pivot, mul(X, -radius))
    rays = {"12° common line": aim, "aim-at-center": pivot, "aim-at-near-rim": rim}
    contacts = {}
    for tilt, pose in source_poses.items():
        normal = rodrigues(Y, axis, radians(int(tilt)))
        contacts[tilt] = {}
        for name, point in rays.items():
            section = annulus_cut(start, point, pivot, normal, radius, bore)
            lower = turn(add(pivot, mul(Y, stock["underside"]-stock["top"])),
                         pivot, axis, int(tilt))
            contacts[tilt][name] = {"surface": section,
                                    "under_surface": annulus_cut(start, point, lower, normal, radius, bore),
                                    "line": [start, point],
                                    "window_12": window_cut(start, point, beams["shell"][1]["source_opening"])}
    assert not contacts["0"]["12° common line"]["surface"]["in_stock"]
    assert not contacts["0"]["aim-at-center"]["surface"]["in_stock"]
    assert contacts["0"]["aim-at-near-rim"]["surface"]["in_stock"]
    assert native["table_return"] == source_poses["0"]

    locus = native["locus"]
    upper, lower = (native["pivots"][key] for key in ("upper", "lower"))
    ux, la = (p["axis"] for p in (upper, lower))
    u_step, l_step = (p["step"] for p in (upper, lower))
    carried_lower = rodrigues(la, ux, radians(u_step))
    reverse_upper = rodrigues(ux, la, radians(l_step))

    # Finite source Table rim landmarks are transported at the filed comparison locus.
    # This conditional trial supplies an adverse control for the order, not a fitted mount.
    points = [pose[0] for pose in source_poses["0"]["bounds"]["upper"].values()] + [pivot]
    raised = [turn(p, locus, ux, u_step) for p in points]
    ordered = [turn(p, locus, carried_lower, l_step) for p in raised]
    stale = [turn(p, locus, la, l_step) for p in raised]
    transposed = [turn(turn(p, locus, la, l_step), locus, reverse_upper, u_step) for p in points]
    restored = [turn(turn(p, locus, carried_lower, -l_step), locus, ux, -u_step) for p in ordered]
    gap = lambda first, second: max(dist(p, q) for p, q in zip(first, second))
    fit = dict(locus=locus, upper_axis=ux, lower_axis=la, inherited_axis=carried_lower,
               upper_step=u_step, lower_step=l_step,
               points=points, raised=raised, ordered=ordered, wrong_order=transposed, stale_axis=stale,
               inverse=restored, inverse_error=gap(restored, points),
               wrong_order_separation=gap(ordered, transposed), stale_axis_separation=gap(ordered, stale),
               locus_to_bar=dist(cross(sub(locus, native["bar"][0]), ux), [0, 0, 0]),
               locus_to_table=dist(cross(sub(locus, pivot), axis), [0, 0, 0]), common_mount=None)
    assert fit["inverse_error"] < EPS and fit["wrong_order_separation"] > EPS
    return dict(stock=stock, source_poses=source_poses, native_pivot=pivot, native_axis=axis,
                native_bar=native["bar"], common_line_x_clearance=axial_clearance, source_return=native["table_return"], sight_tests=contacts,
                inherited_comparison=fit, historical_placements=[
                    {k: row[k] for k in ("center", "tilt", "bounds", "sample24")} for row in house["table"]])


def arc_and_oag(native, table_data):
    a04 = from_git(A04_REF, A04)["invariant_extents"]["a04"]
    center = table_data["native_pivot"]
    curves = {}
    for row in a04["curves"]:
        r = row["radius_u"]
        points = row["A"]
        assert len(points) == 25 and all(abs(dist(center, point)-r) < EPS for point in points)
        curves[row["id"]] = dict(radius=r, radial_delta=row["radial_delta_u"], points=points,
                                 samples=len(points), intervals=len(points)-1, start=points[0],
                                 end=points[-1], chord=dist(points[0], points[-1]),
                                 sampled_length=sum(dist(p, q) for p, q in zip(points, points[1:])),
                                 analytic_length=r*pi/2, **chart(points, native["chart_marks"]))
    axes = native["axes"]
    up, out = axes["up"], axes["out"]
    g = dot(up, out)

    def components(v):
        a, b = dot(v, up), dot(v, out)
        return [(a-g*b)/(1-g*g), (b-g*a)/(1-g*g)]

    reads = {}
    fixed = native["bar_source"]
    for name, reading in native["bars"].items():
        offsets = [sub(point, reading["grip"]) for point in reading["points"][1:]]
        residual = max(dist(a, b) for a, b in zip(fixed, reading["inverse"]))
        assert residual < EPS
        reads[name] = dict(reading, offsets=offsets, inverse_error=residual,
                           up_out_components=[components(v) for v in offsets[:2]])
    assert native["bar_return"] == native["bars"]["0"]
    body_pivot = fixed[0]
    lever = {}
    for name, theta in (("negative_trial", -45), ("positive_trial", 45)):
        after = rodrigues(up, X, radians(theta))
        local_motion = sub(after, up)
        opposite = mul(local_motion, -1)
        lever[name] = {"degrees": theta, "pivot": body_pivot, "at_input": components(local_motion),
                       "at_opposite_end": components(opposite),
                       "input": [add(body_pivot, up), add(body_pivot, after)],
                       "output": [sub(body_pivot, up), sub(body_pivot, after)]}
        assert all(abs(a+b) < EPS for a, b in zip(components(local_motion), components(opposite)))
    return dict(arc=dict(center=center, basis=ARC_FRAME, phase_degrees=[0, 90], curves=curves,
                         native_three_metric=None, native_three_transform=None),
                gauge=dict(axes=axes, gram_up_out=g, bar_reads=reads, source_bar_section=fixed,
                           native_locking=native["ordinary_bar"], turn=native["turn"],
                           same_held_pivot_trial=lever, gesture_to_operative_sign=None, loaded_return=None))


def seventh(atlas, native):
    wall = from_git(WALL_REF, WALL)["wall"]
    edge = wall["a"]["corners"][:2]
    origin = mul(add(*edge), .5)
    normal = wall["a"]["basis"][2]
    up = wall["a"]["basis"][1]
    elevated = atan(1/sqrt(2))
    # The elevated mark is a profile at the same plotting origin. Its world azimuth is unregistered.
    profile = [0, sqrt(1/3), sqrt(2/3)]
    crossing = atlas["native"]["things"]["projectioning-crossing"]["shapes"][0]["points"]
    return {"gallery": wall["a"], "gallery_wall_B": wall["b"], "windows": wall["plane_window"],
            "owners_wall_cuts": wall["road_wall_cuts"], "edge": edge, "origin": origin,
            "gallery_UP": up, "gallery_normal": normal, "gallery_UP_elevation": 45,
            "gallery_tangent_XY": 45, "seventh_profile": [origin, add(origin, profile)],
            "seventh_elevation": degrees(elevated), "seventh_tuple_positions": [3, 4],
            "crossing": crossing, "crossing_chart": chart(crossing, native["chart_marks"]),
            "seventh_finite_native_section": None, "seventh_to_wall_physical_transport": None}


def gather(native, atlas):
    house = from_git(SNAIL, BILL + "house-xxvi.json")
    corrective = json.loads((FOLDER / "calibration-evidence.json").read_text())
    optic = optics(native, atlas, corrective)
    table_data = table(native, house, optic)
    return {"authority": link(ISSUE, CHARGE), "native_checkpoint": native["seal"],
            "chart_origin_and_tips": native["chart_marks"], "squares": squares(native, house),
            "seventh": seventh(atlas, native), "optics": optic, "table": table_data,
            **arc_and_oag(native, table_data)}


def draw(data, atlas):
    native = atlas["native"]["things"]
    sq, seam, op, table_data, arc, gauge = (data[key] for key in ("squares", "seventh", "optics", "table", "arc", "gauge"))
    here = closed(sq["here_flat"]["corners"])
    monitor = closed(sq["monitor_comparison"]["corners"])
    there = closed(sq["there_prepared"]["corners"])
    origin_there = closed(sq["there_originating"]["corners"])
    stage = closed(sq["stage"]["corners"])
    ground = closed(sq["grounded"])
    glass = closed(op["glass"])
    perch = closed(native["ninth-perch"]["shapes"][0]["points"])
    crossing = closed(seam["crossing"])
    wall = closed(seam["gallery"]["corners"])
    rays = [row["line"] for row in op["fan"]]
    start, aim = op["common_ray"]
    fitted = table_data["source_poses"]
    pivot = table_data["native_pivot"]
    fit = table_data["inherited_comparison"]
    references = arc["curves"]
    six = references["gauge-6-x"]
    poses = gauge["bar_reads"]
    cap = lambda tilt, rail="outer": fitted[tilt]["bounds"]["upper"][rail]
    detail = lambda p: p["point"]
    device = atlas["historical_parts"]["rp-computer"]["paths"]
    seats = [native["seated-human"]["origin"], start]
    ordinary = gauge["native_locking"]
    a04_holds = "Original THREE metric and registered phase remain open."

    p = Plate("A07-two-squares", "TWO Squares in the Hamburger", "FROM HERE · OVER ACROSS")
    p.drawing("A  /  signed plan", [
        ("Groundward origin", "reference", [ground]), ("Flat HERE HERE", "source", [here]),
        ("Monitor comparison", "comparison", [monitor]), ("Originating THERE", "reference", [origin_there]),
        ("Prepared THERE", "hold", [there]), ("Stage support", "focus", [stage])], XZ)
    p.drawing("A  /  front and vertical offsets", [
        ("Flat HERE HERE", "source", [here]), ("Monitor comparison", "comparison", [monitor]),
        ("Prepared THERE", "hold", [there]), ("Stage support", "reference", [stage]),
        ("Shared HERE edge", "focus", [sq["common_edge"]])], XY)
    p.drawing("B  /  reciprocal section", [
        ("Flat HERE in B", "source", [closed(sq["here_flat"]["B"])]),
        ("Prepared THERE in B", "hold", [closed(sq["there_prepared"]["B"])]),
        ("Stage in B", "reference", [closed(sq["stage"]["B"])])], ZY)
    p.note("HERE HERE  /  supported origin",
           "Grounding EN-Standing-Menting Folder and Groundward EN-STANDING-MENTING Folder File carry different offices. Groundward FOUR underlies the REAL PRETEND Computer.")
    p.note("THERE  /  prospective Landinging",
           f"Vertical FOUR. Prepared by signed translation {fmt(sq['there_shift'])}. Two filed cylinder corner margins are negative.")
    p.note("Reciprocal registration",
           "Alpha and Beta each retain an owner-local HERE. A and B here carry the same scene across charts. Owner-to-Square attachment awaits registration.", "status")
    p.finish(FOLDER, "AtRestTableGauge.flats · UpstandingRegarding.prepared · house-xxvi.json / squares and apertures")

    p = Plate("C02-seventh-seam", "SEVENTH S-E-A-M and Gallery Wall", "THREE–FOUR · signed comparisons")
    p.drawing("A  /  elevation through the shared edge", [
        ("LONGHOUSE Wall", "source", [wall]), ("Shared Civic TWO edge", "focus", [seam["edge"]]),
        ("35.264° profile", "hold", [seam["seventh_profile"]]),
        ("NINTH perch", "reference", [perch]), ("Crossing", "comparison", [crossing])], ZY)
    p.drawing("B  /  reciprocal plan", [
        ("LONGHOUSE Wall B", "source", [closed(seam["gallery_wall_B"])]),
        ("Crossing B", "comparison", [closed(seam["crossing_chart"]["B"])]),
        ("Civic TWO shared edge", "focus", [seam["gallery_wall_B"][:2]])], XZ)
    p.note("THREE to FOUR  /  furnishing SEAM",
           "The canonical RE-STEPPING ROOM crosses THREE to FOUR. This threshold differs from bodily TWO and the FOUR–FIVE Wall.")
    p.note("Wall angles and finite window",
           "The .90 wall uses 45° around +X. Native Gallery has its own 45° XY tangent. The appointed SEVENTH elevation is 35.264°. Native SEVENTH section and material transfer await a signed filing.", "status")
    p.finish(FOLDER, "Canonical Tuple 1092–1093 · CR-077 · LONGHOUSE UP OVER · CR-161 finite wall")

    p = Plate("E03-bellows", "FOUR Bellows sections", "0° / 12° HIT · 24° / 36° MISS")
    panels = op["shell"]
    p.drawing("A  /  .62 supports in signed plan", [
        ("Four source sections", "source", [row["source_section"] for row in panels]),
        ("Common S→W", "comparison", [[start, aim]]),
        ("Aimed-line extension", "hold", [[aim, detail(panels[-1]["section"])]]),
        ("All four section cuts", "focus", [[detail(row["section"])] for row in panels])], XZ)
    for row in panels:
        a = row["angle"]
        opening, section = (row[key] for key in ("opening", "section"))
        p.drawing(f"{a}°  /  window at z = −1.01", [
            ("Finite window", "source", [closed(row["source_opening"])]),
            ("S→W cut", "focus" if opening["inside"] else "hold", [[detail(opening)]]),
            ("Individual native aim", "reference", [[row["native_occlusion"]]] if row["native_occlusion"] else [])], XY, 185, metric=False)
        p.note("Finite margins  /  direction",
               f"Window {opening['margin']:+.6f}. Section t = {section['t']:.6f}; reciprocal t = {section['reverse_t']:+.6f}. "
               + ("Section inside S→W." if section["within_segment"] else "Section on the extended line."))
    p.note("BIG and LITTLE  /  both alternatives",
           "Read BIG24 / LITTLE36 and BIG36 / LITTLE24. Both keep the same two finite misses. Appointment awaits a signed Bump-to-opening joint.", "status")
    p.finish(FOLDER, "twentieth-c-relationings.json / bellows · common S→W and reciprocal window replay")

    p = Plate("E04-glass-cage", "Monitor Glass and Letter Cage", "Optical correspondence · finite refusals")
    eye, light = op["fixed_eye"], op["projectioning_light"]
    light_start = light["origin"]
    p.drawing("A  /  longitudinal section", [
        ("Monitor Glass", "source", [glass]), ("Filed Cage", "source", [op["cage"]]),
        ("Common aimed S→W", "comparison", [[start, aim]]),
        ("Fixed Eye", "focus", [[eye["origin"], detail(eye["cut"])]]),
        ("Light FOR Projectioning", "reference", [[light_start, add(light_start, light["direction"])]]),
        ("Glass to Cage trial", "hold", rays)], ZY)
    p.drawing("A  /  plan", [
        ("Glass and Cage", "source", [glass, op["cage"]]), ("Common aimed S→W", "comparison", [[start, aim]]),
        ("Glass to Cage trial", "hold", rays),
        ("Civic TWO aperture", "reference", [op["bodily_two"]])], XZ, 225)
    p.note("Finite Eye and independent Light",
           f"Fixed Eye margin {eye['cut']['margin']:+.3f}. Glass lies behind the Light origin at t = {light['cut']['t']:+.5f}. Common aimed S→W cuts finite Glass.")
    p.note("Reciprocal ray comparison",
           "The selected Cage lies on the incoming side of Glass. Candidate rays toward its corners point back. A finite supported further-side fan and closure at TWO await a matching receiver.", "status")
    p.note("Separate UP receivers",
           f"Eye→EIGHTH and NINTH→Wall target separation {op['separate_up_receivers']['target_distance']:.6f}. Both carried Doll misses remain. Ribbon goes straight ahead.")
    p.finish(FOLDER, "AtRestGlass.regarding_framing · EmbodiedRegarding · CardThreshold / paths / c-cage")

    p = Plate("F05-table-pivots", "ONE Table, two regardings", "Rim · bore · ordered pivot comparison")
    p.drawing("A  /  plan at 0°", [
        ("Upper rim", "source", [cap("0")]), ("Bore", "focus", [cap("0", "inner")]),
        ("Seated aim", "comparison", [[start, aim]]),
        ("Center and rim trials", "hold", [row["line"] for name, row in table_data["sight_tests"]["0"].items() if name != "12° common line"]),
        ("Native Bar", "reference", [table_data["native_bar"]])], XZ)
    p.drawing("A  /  section through native tilt", [
        ("Flat rim and bore", "source", [cap("0"), cap("0", "inner")]),
        ("45° rim and bore", "comparison", [cap("45"), cap("45", "inner")]),
        ("90° rim and bore", "focus", [cap("90"), cap("90", "inner")]),
        ("Fixed pivot", "reference", [[pivot]])], ZY)
    p.drawing("A  /  inherited-locus trial", [
        ("Initial material points", "source", [fit["points"]]), ("UP OVER", "comparison", [fit["raised"]]),
        ("Then UP AROUND ABOUT", "focus", [fit["ordered"]]), ("Transposed order", "hold", [fit["wrong_order"]]),
        ("Comparison locus", "reference", [[fit["locus"]]])], ISO, 240)
    p.note("Native Table pose",
           f"Pivot {fmt(pivot)}. Radius 1.50, bore .32, stock .04. Native 0°→90°→0° restored the same rim and bore.")
    p.note("Finite source limits",
           f"The 12° common ray misses Table stock. The center trial cuts the bore. Ordered trial and transposed trial differ by {fit['wrong_order_separation']:.3f}. Supported common Bar/Table mount awaits a filing.", "status")
    p.finish(FOLDER, "ResponsiveApproach.table_section · ClaspedSections.table · CardRelationings / pivot")

    p = Plate("F06-six-reference", "SIX reference at THREE", "A04 sample · FOUR variations shown")
    p.drawing("A  /  fixed phase plan", [
        ("A04 SIX sample", "source", [six["points"]]), ("FOUR / r 1.00", "comparison", [references["gauge-4-x"]["points"]]),
        ("EIGHT / r 2.00", "focus", [references["gauge-8-x"]["points"]]), ("Chord", "reference", [[six["start"], six["end"]]]),
        ("Common sample center", "reference", [[arc["center"]]])], XZ)
    p.drawing("B  /  same A04 phase", [
        ("A04 in B", "source", [six["B"]]), ("FOUR in B", "comparison", [references["gauge-4-x"]["B"]]),
        ("EIGHT in B", "focus", [references["gauge-8-x"]["B"]]), ("Chord in B", "reference", [[six["B"][0], six["B"][-1]]])], XY, 225)
    p.note("Exact quarter arc and sampled chain",
           f"Radius 1.50, 25 samples, phase 0°→90°. Exact length {six['analytic_length']:.6f}, sampled {six['sampled_length']:.6f}, chord {six['chord']:.6f}.")
    p.note("Fixed reference and COB Return",
           "THREE carries the appointed fixed reference, FOUR its inspectable variation, with COB returning TOWARD HERE. " + a04_holds, "status")
    p.finish(FOLDER, "November 15 Cubical Commissioning · XXIII A04 SIX sample · separate Collar SIX")

    p = Plate("F07-oag-pull-push", "OAG  /  PULL and PUSH", "PRETEND signed motion · held origin")
    def probe(read, index):
        return [read["grip"], read["points"][index]]
    p.drawing("A  /  registered station plan", [
        ("Filed transverse Bar", "source", [table_data["native_bar"]]),
        ("−5 / −45°", "hold", [probe(poses["-5"], 1)]), ("0 / held", "source", [probe(poses["0"], 1)]),
        ("+5 / +45°", "comparison", [probe(poses["5"], 1)]),
        ("Native seam", "reference", [ordinary["seam"]])], XZ)
    p.drawing("A  /  same pivot, opposite ends", [
        ("UP BY / OUT BY", "source", [[gauge["source_bar_section"][0], point] for point in gauge["source_bar_section"][1:3]]),
        ("−45° trial", "hold", [gauge["same_held_pivot_trial"]["negative_trial"]["input"],
                                 gauge["same_held_pivot_trial"]["negative_trial"]["output"]]),
        ("+45° trial", "comparison", [gauge["same_held_pivot_trial"]["positive_trial"]["input"],
                                       gauge["same_held_pivot_trial"]["positive_trial"]["output"]])], ZY)
    p.note("Held Relationing",
           "Native readback holds UP and OUT; ACROSS is free. Bar scan moves the grip ±2 ACROSS. Same-pivot trials hold the center for an opposite-end response.")
    p.note("PULL TOWARD HERE / PUSH OUT",
           "The Continuity Line affords pushing off from the RE-STEP Wall. Gesture-to-OAG sign, contact and loaded Return await their own source registration.", "status")
    p.finish(FOLDER, "Computatorium.axes · TransverseRegarding · Canonical Tuple 1149 · Threshold gesture witness")

    p = Plate("A08-conjoint-squares-oag", "From NINTH through the Crossing", "One Atlas · source plan and sections")
    p.drawing("A  /  NINTH and the Hamburger", [
        ("NINTH perch", "focus", [perch]), ("Flat HERE and Groundward", "source", [here, ground]),
        ("REAL PRETEND Computer", "reference", device), ("Prepared THERE", "hold", [there]),
        ("Projectioning Crossing", "comparison", [crossing]), ("SEVENTH profile", "hold", [seam["seventh_profile"]])], ISO)
    p.drawing("A  /  section through ROOMING", [
        ("Seated S→W aim", "comparison", [[start, aim]]), ("Seat and Eye", "reference", [seats]), ("Monitor and Cage", "source", [glass, op["cage"]]),
        ("Civic TWO aperture", "reference", [op["bodily_two"]]),
        ("Wall and SEVENTH", "focus", [wall, seam["seventh_profile"]]),
        ("0° / 12° HIT", "source", [row["source_opening"] for row in panels[:2]]),
        ("24° / 36° MISS", "hold", [row["source_opening"] for row in panels[2:]])], ZY)
    p.drawing("A  /  plan toward Table and FOUR", [
        ("Table rim and bore", "source", [cap("0"), cap("0", "inner")]),
        ("A04 fixed sample", "focus", [six["points"]]), ("OAG comparison arcs", "comparison", [row["points"] for row in references.values() if row is not six]),
        ("Center and rim trials", "hold", [row["line"] for name, row in table_data["sight_tests"]["0"].items() if name != "12° common line"]),
        ("Filed COB locality", "reference", [[native["bodily-cob"]["origin"]]]),
        ("Held Bar pivot", "comparison", [[gauge["source_bar_section"][0]]])], XZ)
    p.note("SEVENTH  /  0° and 12° ROOMING",
           "The 12° window hit is compatible with a near-edge reading within the window. Its common ray misses Table stock. The filed Table has distinct edge and center Regardings.")
    p.note("Both gestures and Bump alternatives",
           "PULL TOWARD HERE and PUSH OUT have opposite-end pivot comparisons. BIG24 / LITTLE36 and BIG36 / LITTLE24 retain the misses. COB Return TOWARD HERE remains the fixed-reference office.", "status")
    p.finish(FOLDER, "Common native A datum · source projections · pair with A07, C02, E03–04 and F05–07")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("native", type=Path, help="Export from squares-native.exs")
    args = parser.parse_args()
    native = json.loads(args.native.read_text())
    assert native["seal"] == STAGE_SEAL
    atlas = json.loads((FOLDER / "measurements.json").read_text())
    data = gather(native, atlas)
    (FOLDER / "squares-evidence.json").write_text(
        json.dumps(data, ensure_ascii=False, sort_keys=True, separators=(",", ":")) + "\n"
    )
    draw(data, atlas)


if __name__ == "__main__":
    main()
