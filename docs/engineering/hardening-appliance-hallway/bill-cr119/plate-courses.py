"""Plate courses, with each local drawing addressed to the registered source."""
from build import (
    AMBER, HERE, INK, MUTED, OUT, REVISION, ROOT, ROSE, TEAL, YELLOW,
    add, box, label, load, mul, native, norm, panel, poly, ring, sub,
)

ARCH = "lib/public_situation_machine_turn_zero/architecture/"
WEB = "lib/public_situation_machine_turn_zero_web/"
WORK = "lib/public_situation_machine_turn_zero/workshop/"
HALL = "docs/engineering/hardening-appliance-hallway/"
ATLAS = "docs/architecture/inspectioning/machine-atlas/"
WORKING = "docs/architecture/inspectioning/one-working-machine/"
OPERATING = WORKING + "operating-witness.json"
OLD = "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/e8a74e8e9149d04d3e90a0b3ab2ef94102abcf1a/"
CR112 = "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/ca305784a9588e8f3eb0ff8e27d6be15eed1eb8d/" + HALL + "bill-cr112/README.md"
CR114 = "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/f562b1d190dbc86cafe4567996fbe5ae9c601bf1/" + HALL + "bill-cr114/README.md"
CR085 = "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/fef822e52e9b10e55cb9c60b9d77de2b6273b151/" + HALL + "conjoined-regarding.md#L2549-L2569"
CR117 = "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/4bf64ea8a03051bf8a9c307b58ad902791bad353/" + HALL + "addenda/cr117-common-scaling-percussioning.md"
CR118 = "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/d10911c3f9126bae32eaaf2791f6ba37cfb0a6c2/docs/architecture/inspectioning/earline-cr118/"
FAMILIES = dict(zip("ABCDEFG", [
    "Whole Machine", "Motor Cards", "Snail House", "CUBICAL Letter Cage",
    "OAG, SOUNDING and Time", "Body and Bearing", "Correspondencing and seams",
]))

data = load(HERE / "native.json")
scene = {row["id"]: row for row in data["scene"]["things"]}
world = {row["id"]: row for row in data["world"]}
operating = native(OPERATING)
assembly = operating["assembly"]
coil = assembly["coil"]
native_arc = [row["point"] for row in data["native_arc"]["samples"]]
gauge_witness = native("docs/architecture/constitutional-invariants/ninth-geometry-witness.json")
harbor_path = HALL + "gobbs-cr109/verification.json"
harbor = native(harbor_path)
body = native(ATLAS + "third/human/body-witness.json")
coil_ledger = native(ATLAS + "third/continuing-plates/measurements.json")


def shape_paths(ident, color=TEAL, width=1.6):
    paths = []
    for shape in scene[ident]["shapes"]:
        kind = shape["kind"]
        if kind == "box":
            paths += [poly(path, color, width) for path in box(*shape["points"])]
        elif kind == "globe":
            paths += [poly(ring(shape["center"], shape["radius"], axes), color, width) for axes in ((0, 1), (0, 2), (1, 2))]
        elif kind in ("line", "face"):
            points = shape["points"]
            paths.append(poly(points, color, width, fill=kind == "face" and len(points) > 2))
    return paths


def scene_paths(ids, color=TEAL, width=1.6):
    return [line for ident in ids for line in shape_paths(ident, color, width)]


def world_paths(ids, color=TEAL, width=1.6):
    return [poly(path, color, width) for ident in ids for path in world[ident]["paths"]]


def landmark(ident, value=None, color=INK):
    return label(scene[ident]["origin"], value or scene[ident]["label"], color)


def signed_b(point):
    chart = data["shell"]["chart"]
    delta = sub(point, chart["native"])
    return [chart["table"][axis] + sum(value * basis[axis] for value, basis in zip(delta, chart["basis"])) for axis in range(3)]


def signed_paths(paths):
    return [{**row, "points": [signed_b(p) for p in row["points"]]} for row in paths]


def named_paths(paths, *, display=False):
    all_paths = []
    highlight = {"cob", "working-seam", "card-direction", "apron", "cross", "pointingable", "table"}
    for source, strands in paths.items():
        color = TEAL if source in highlight else "#74a6a0"
        for points in strands:
            if points and isinstance(points[0], list) and len(points[0]) == (2 if display else 3):
                all_paths.append(poly(points, color, 1.7 if source in highlight else 1))
    return all_paths


def plate(ident, title, pose, panels, finding, office, source, yellow=True, revision=None):
    if isinstance(source, str):
        source = [source]
    row = dict(id=ident, family=FAMILIES[ident[0]], title=title, pose=pose, panels=panels,
               finding=finding, office=office, source=source, yellow=yellow)
    if revision:
        row["revision"] = revision
    return row


def scene_plate(ident, title, pose, ids, labels, finding, office, sources, view="axon", other=None):
    paths = scene_paths(ids)
    panels = [panel("Registered source", paths, view, labels)]
    if other:
        panels.append(other)
    return plate(ident, title, pose, panels, finding, office, sources)


def letter_faces(row, field="native", count=1):
    section = row[field]
    faces = section["faces"]
    if faces and isinstance(faces[0], dict):
        return [poly(face["corners"], TEAL, 1.35, fill=True) for face in faces[::count] if "corners" in face]
    return [poly(face, TEAL, 1.35, fill=True) for face in faces[::count] if face and isinstance(face[0],list)]


def face_normal(points):
    ref = points[0]
    offsets = [sub(p,ref) for p in points[1:]]
    for a,b in zip(offsets, offsets[1:]):
        cross = [a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0]]
        size = norm(cross)
        if size > 1.0e-9:
            normal = mul(cross,1/size)
            error = max(abs(dot(normal,point)) for point in offsets)
            assert error < 1.0e-9
            return normal,error
    raise ValueError("source face has no defined normal")


def card_plates():
    result = []
    for ordinal, pair in enumerate(data["cards"]):
        a, b = pair["A"], pair["B"]
        native_panels = []
        display_panels = []
        for tag, reading in pair.items():
            card = reading["card"]
            card_paths = [poly(path, TEAL, 2.2) for path in card["paths"] if path]
            card_paths += [poly(card["face"], TEAL, 1.4, fill=True)] if card.get("face") else []
            card_paths += [poly(reading["cob"], AMBER, 3.1)]
            source_face = card["face"]
            unit, residual = face_normal(source_face)
            center = [sum(vertex[i] for vertex in source_face)/len(source_face) for i in range(3)]
            card_paths.append(normal_mark(center, unit, .22, TEAL))
            native_panels.append(panel(
                f"{tag} / {card['id'].split('/')[-1]} · exact source",
                card_paths, "axon", [label(reading["cob"][0], "path FROM"), label(reading["cob"][1], "HALF")],
                scale=f"card-{ordinal}",
            ))
            display_panels.append(panel(
                f"{tag} / ordinary CardMotor.project frame", named_paths(reading["ordinary"], display=True),
                "display", scale=f"display-{ordinal}",
            ))
        card = a["card"]
        ops = " · ".join(a["operations"])
        facing_titles = " / ".join(item["card"]["id"] for item in (a,b))
        seat_gap = norm(sub(a["cob"][0],a["from"]["seat"]))
        normal,residual = face_normal(card["face"])
        result.append(plate(
            f"B{ordinal+1:02}", card["title"], f"Native ordinal {ordinal} · {card['office']} · A/B · ordinary geometry layer",
            native_panels+display_panels,
            f"HALF from each first distinct path direction. Signed source span {card['span']} · boundary {card['boundary']}. "
            f"Return {card['returnTo']}. Seat to source {seat_gap:.3f} extents. Source face normal (0,+.6707,−.7417); drawn leader .22 extent.",
            f"CardMotor.view → CardMotorView.geometry. Native A operation identifiers: {ops}. Exact A/B identities: {facing_titles}.",
            [ARCH+"card_motor.ex#L159-L215", WEB+"components/card_motor_view.ex#L36-L93", card["source"]], False,
        ))
        result[-1]["card_evidence"] = {
            "exact_pair": [a["card"]["id"],b["card"]["id"]], "source_ordinal":ordinal,
            "source_face_normal_a":normal, "source_plane_residual_a":residual, "seat_gap_a":seat_gap,
            "regarding_source_normal_b":face_normal(b["card"]["face"])[0],
            "extent_a":norm(sub(*a["cob"])), "extent_b":norm(sub(*b["cob"])),
            "affordments":card["affordments"],"returnTo":card["returnTo"],
        }
    return result


def initial_plates():
    main_ids = ["eight","six","gallery-floor","here","table","working-seam","rail","seat","seated-human","ninth-perch","reciprocal-five","cob","ROOMING/01"]
    main = scene_paths(main_ids)
    main += [poly(coil, "#4b9b92", 1.7)]
    shell_ids = ["seat","seat-back","seat-underside","seat-cushion","seat-axle","left-xt-hip","right-yt-hip","table","projectioning-crossing","regarding-eye","projectioning-light","ninth-perch"]
    cull = scene_paths(shell_ids)
    cage = data["cage"]
    bounds_box = cage["bounds"]
    cage_points = [poly([row["center"]], "#90afaa", .1) for row in data["cage_cells"]]
    three = gauge_witness["gauge"]["matchedMeasures"]
    gauge_lines = shape_paths("gauge", TEAL, 3)
    stock = [poly(path, "#82a19b") for path in box(*data["gauge"]["stock"]["bounds"])]
    first_rim = assembly["ribbon"][0]["vertices"]
    last_rim = assembly["ribbon"][-1]["vertices"]
    leading = data["leading"]["native"]
    leading_ring = leading["from"]
    return [
        plate("A01","The conjoint Machine at AT REST","Native chart A · ordinary shell stock and retained coil witness · no occupied route",
              [panel("Common orthographic frame",main,"axon",[
                  landmark("ninth-perch","NINTH"),landmark("table","Table"),landmark("seat","Seat"),
                  landmark("here","HERE"),landmark("cob","COB"),label(coil[0],"coil start"),
              ])],
              "Registered stock sits within SIX and EIGHT. The retained Snail trace is plotted without bridging it to the receiving cage. "
              "The Seat and open rail joins retain their actual separate positions.",
              "AtRestScene and ApplianceShell → ordinary AT REST Theatre; operating-witness gives the separately identified native coil.",
              [ARCH+"at_rest_scene.ex", ARCH+"appliance_shell.ex", OPERATING]),
        plate("C01","Snail Shell · native coiling profile","Original local SnailBody in the left panel · registered World placement in the right",
              [panel("SnailBody local profile",[poly(native_arc,TEAL,2.8)],"axon",
                     [label(native_arc[0],"index 0"),label(native_arc[-1],"index 144")]),
               panel("Placed source · no added turn",[poly(coil,TEAL,2.8),poly([coil[0],coil[-1]],ROSE,1)],"axon",
                     [label(coil[0],"placed 0"),label(coil[-1],"placed 144",YELLOW)])],
              "145 ordered samples over 540° (1½ windings). Local profile and placed World path have different scales. "
              "The registered placement and full terminal are distinct from a mounted continuation.",
              "SnailBody.reference_arc → HelicalNext.reference → signed ordinary helical Regarding; terminal mounting held.",
              [WORK+"snail_body.ex#L208-L246", ARCH+"helical_next.ex#L29-L69",OPERATING]),
        plate("D01","CUBICAL Letter Cage · signed adjacency","Chart A · indexed EIGHT lattice and one native cell-face pair",
              [panel("512 addresses in EIGHT",cage_points+[poly(p,TEAL,2.0) for p in box(*bounds_box)],"axon",
                     [label(bounds_box[0],"EIGHT origin"),label(bounds_box[1],"EIGHT limit")]),
               panel("EIGHT/0/0/0 → EIGHT/1/0/0",[
                   poly(f["corners"],TEAL,1.7,fill=True) for f in data["cage_interface"][0]["faces"]+data["cage_interface"][1]["faces"]
               ],"axon",[label(data["cage_interface"][0]["center"],"cell 0"),label(data["cage_interface"][1]["center"],"cell 1")])],
              f"{cage['localFaces']} local faces; {cage['interiorInterfaces']} paired interior interfaces; {cage['boundaryFaces']} boundary faces. "
              "The geometric index names candidate neighbours. Signed face office and material seam/stitch appointment are absent.",
              "CageCensus → ApplianceShell and finite native cage picking. Curved inscription stock is addressed separately on D02.",
              [ARCH+"cage_census.ex", ARCH+"appliance_shell.ex"]),
        plate("E01","The Oscillationing Airiness Gauge","Native source registered at the Seat-back · separate fixed THREE/SIX reference",
              [panel("Seat-back registration / local enlargement",stock+gauge_lines,"side",
                     [label(data["gauge"]["section"][0],"FROM THERE"),label(data["gauge"]["section"][1],"toward seated TWO")]),
               panel("Gauge and fixed Table / conjoint locality",cull+gauge_lines,"axon",
                     [landmark("gauge","Gauge line"),landmark("table","THREE / Table"),landmark("seat","Seat")])],
              "The native office exposes a finite signed section against actual Seat-back stock. The apparent line is a reference, "
              "with the mounted sensor, actuation, feedback and loaded coupling open.",
              "AtRestTableGauge.gauge and signed source office → native Gauge read and the related FOUR comparison.",
              [ARCH+"at_rest_table_gauge.ex#L218-L255",WORKING+"fourteenth-gauge-office.json",WORKING+"fourteenth-gauge.md"]),
    ]


def plates():
    items = initial_plates() + card_plates()
    return sorted(items, key=lambda p: p["id"])

def dot(a, b):
    return sum(x*y for x, y in zip(a,b))


def normal_mark(center, vector, length=.35, color=AMBER):
    return poly([center, add(center, mul(vector,length))],color,2)


def part_section(stock, axis, coordinate):
    """Intersect registered box stock with a constant native coordinate."""
    result = []
    for name, record in stock.items():
        lo, hi = record["bounds"]
        if lo[axis] <= coordinate <= hi[axis]:
            other = [i for i in range(3) if i != axis]
            corners = []
            for a, b in ((0,0),(1,0),(1,1),(0,1)):
                p = [coordinate]*3
                p[other[0]] = (lo,hi)[a][other[0]]
                p[other[1]] = (lo,hi)[b][other[1]]
                corners.append(p)
            result.append((name, corners))
    return result


def body_paths(color=TEAL):
    points = body["landmarks"]
    return [poly([points[a],points[b]],color,3) for _,a,b,_ in body["segments"]]


def source_points(keys, container=scene):
    return [container[name]["origin"] for name in keys]


def remaining_whole(quarter):
    ids = ["eight","six","gallery-floor","table","here","working-seam","seat","seat-axle","rail",
           "groundward-cylinder","ninth-perch","ROOMING/01","ROOMING/02"]
    plan = scene_paths(ids) + [poly(coil,TEAL,1.6)]
    plan += [poly(data["room"]["floor"],AMBER,2)]
    trimmed = part_section(operating["route"]["stock"],0,3)
    cuts = [poly(corners,TEAL,1.9,fill=True) for _,corners in trimmed]
    table_cut = part_section(operating["route"]["stock"],0,6)
    shadow = scene_paths(["working-seam","table","seat","seat-back","rail","here","ninth-perch"])
    cutaway = body_paths(AMBER) + scene_paths(["seat","seat-back","seat-axle","here","rail"])
    cutaway += [poly(operating["route"]["nativeRoute"],TEAL,2)]
    frame = data["measures"]
    half = data["half"]
    gauge = gauge_witness["measures"]
    refs = list(data["shell"]["line"]["rail"])
    rail = [x["point"] for x in refs]
    basic = scene_paths(["table","projectioning-crossing","working-seam","seat","here"])
    basic += [poly(rail,TEAL,1.9)]
    a = data["cards"][0]["A"]; b = data["cards"][0]["B"]
    faces = harbor["native"]["issuing"]
    return [
        plate("A02","Groundward plan","Native +Y overhead · archive extent and surveyed Gallery",
              [panel("GROUNDWARD · plan of fixed and surveyed stock",plan,"plan",[
                  landmark("seat","Seat"),landmark("table","Table"),landmark("ROOMING/01","ROOMING/01"),
                  label(data["room"]["threshold"],"threshold"),landmark("ninth-perch","NINTH")])],
              "The survey supplies ROOMING, threshold and floor. The exact finite Pocketing on the later F06 plate has its own boundary. "
              "Door, passage, Cage and Table remain distinct on this plan.",
              "AtRestScene with ResponsiveApproach.rooming/1; ordinary Gallery and Groundward appliance.",
              [ARCH+"at_rest_scene.ex",ARCH+"responsive_approach.ex#L272-L309",OPERATING]),
        plate("A03","Elevation and central stock cut","World +Y up · parallel cut planes named independently",
              [panel("World elevation · through visible stock",shadow,"front",[
                  landmark("table","Table"),landmark("here","HERE"),landmark("seat","Seat"),landmark("ninth-perch","NINTH")
              ],scale="side"),
               panel("X=3 cut · X=6 Table comparison",cuts+[poly(c,AMBER,1.7,fill=True) for _,c in table_cut],"side",
                     [label([3,1.1,-3],"Seat Pan"),label([6,3.02,-2],"X=6 Table")],scale="side")],
              "Cut planes use actual stock bounds. The X=6 comparison is displaced from the X=3 seat/axle cut. "
              "Apparent overlaid passage does not establish physical support.",
              "AtRestScene and stock bounds in operating-witness → source shell and Table support.",
              [OPERATING,ARCH+"at_rest_scene.ex"]),
        plate("A04","Appliance Shell and Human Approaching","Native shell cutaway and separately inherited synthetic body",
              [panel("Human Approaching · fitted status held",cutaway,"axon",[
                 label(body["landmarks"]["head"],"synthetic head"),landmark("seat","Seat"),landmark("here","HERE")]),
               panel("Actual Shell · Eye and Monitor locality",
                 scene_paths(["seated-human","seat","table","projectioning-crossing","regarding-eye","projectioning-light","ninth-perch","working-seam"]),
                 "side",[landmark("regarding-eye","Eye"),landmark("projectioning-crossing","Crossing")])],
              "The left body is the archived signed synthetic comparator. The ordinary Shell uses native Seat, axes and Eye; "
              "current connected approach and confirmation are independently qualified at TURN 0, with occupied Landinging held.",
              "ApplianceShell → ordinary AT REST rendering; Earline CR-118 entrance and all four layout witnesses.",
              [ARCH+"appliance_shell.ex",ATLAS+"third/human/body-witness.json",CR118+"inspection.md"]),
        plate("A05","Reliable scale and XT","World/Local A · three independent scale offices",
              [panel("THREE / FOUR / SIX · common A chart",basic,"axon",[
                   landmark("table","THREE"),landmark("here","HERE"),label(rail[-1],"signed rail")
               ]),
               panel("Finished Table HALF and test section",[
                   poly(half["a"],TEAL,3),
                   poly(gauge["crossing"]["corners"],"#8caaa1",1,fill=True),
                   poly(gauge["cross"]["corners"],"#8caaa1",1,fill=True)
               ],"side",[label(half["a"][0],"Table"),label(half["a"][1],"−HALF")])],
              f"CUBICAL unit {frame['cubical']}; working card {frame['working_card']}; native opening {frame['opening']}. "
              "The 3/6/9 offices, −.50 Table-to-EIGHT and .01 terminal reservation have separate source roles.",
              "Computatorium.measures, AtRestTableGauge.signed_half and AtRestFitment.reservations; ordinary source scale.",
              [ARCH+"computatorium.ex",ARCH+"at_rest_table_gauge.ex#L244-L256",ARCH+"at_rest_fitment.ex"]),
        plate("A06","The same section in View A and View B","CR-109 issuing authored TURN 1 · exact chart change",
              [panel("A · native source section",[poly(faces["section"],TEAL,2,fill=True),poly(faces["screen"],TEAL,1.4,fill=True),
                     poly(faces["purchase"],AMBER,2),poly(a["cob"],AMBER,2)],"axon",
                     [label(faces["here"],"A HERE")],scale="pair"),
               panel("B · proper re-expression",[
                   poly([signed_b(p) for p in faces["section"]],TEAL,2,fill=True),
                   poly([signed_b(p) for p in faces["screen"]],TEAL,1.4,fill=True),
                   poly([signed_b(p) for p in faces["purchase"]],AMBER,2),
                   poly([signed_b(p) for p in a["cob"]],AMBER,2),
               ],"axon",[label(signed_b(faces["here"]),"B HERE")],scale="pair")],
              "The paired plate transforms one issuing section and fixed geometry. B's independently prepared receiving Screen and independent "
              "ray belong to G05. The reciprocal view does not produce a second acquired TURN.",
              "CardRelationings proper B chart; CardMotor frame and CR-109 signed source, with B return already bounded.",
              [ARCH+"card_relationings.ex#L63-L94",harbor_path,CR112]),
    ]


def coil_controls():
    mouth, middle, exit = operating["route"]["gates"][1:4]
    terminal = coil[-1]
    last_chord = sub(terminal, coil[-2])
    relative = sub(terminal,mouth["origin"])
    signed = dot(relative,mouth["axis"])
    t = -signed/dot(last_chord,mouth["axis"])
    hit = add(relative,mul(last_chord,t))
    uv = [dot(hit,mouth["width"]),dot(hit,mouth["up"])]
    closest = min((norm(sub(p,mouth["origin"])),i) for i,p in enumerate(coil))
    matches = []
    segment_nearest = []
    # Test each bounded source segment at the independently registered candidate aperture.
    for i,(a,b) in enumerate(zip(coil,coil[1:])):
        p, direction = sub(a,mouth["origin"]), sub(b,a)
        along = min(1, max(0, -dot(p,direction)/dot(direction,direction)))
        segment_nearest.append((norm(add(p,mul(direction,along))), i, along))
        denom = dot(direction,mouth["axis"])
        if abs(denom) < 1.0e-12:
            continue
        q = -dot(p,mouth["axis"])/denom
        if 0 <= q <= 1:
            on_face = add(p,mul(direction,q))
            u,v = dot(on_face,mouth["width"]),dot(on_face,mouth["up"])
            matches.append({"segment": i, "parameter": q, "uv_extent": [u,v],
                            "inside": all(abs(x) <= span/2+1.0e-12 for x,span in zip((u,v),mouth["dimensions"]))})
    nearest_terminal = min(
        (norm(sub(relative,add(mul(mouth["width"],u),mul(mouth["up"],v)))),[u,v])
        for u,v in [
            (max(-mouth["dimensions"][0]/2,min(dot(relative,mouth["width"]),mouth["dimensions"][0]/2)),
             max(-mouth["dimensions"][1]/2,min(dot(relative,mouth["up"]),mouth["dimensions"][1]/2)))
        ]
    )
    nearest_segment_distance, nearest_segment, nearest_segment_t = min(segment_nearest)
    return {
        "chart": "registered World A comparison only; preview gate versus physically unmounted coil",
        "terminal": terminal, "terminalB": signed_b(terminal), "terminalCandidateMouthCenterDistance": norm(relative),
        "fittedCarrierTransform": None, "previewMouth": mouth, "previewExit": exit, "previewMid": middle,
        "signedMouthNormalSeparation": signed, "lastChordLineParameter": t, "lastChordPlaneCoordinates": uv,
        "closestOrderedSample": {"index":closest[1],"distance":closest[0]},
        "nearestContinuousPointToMouthCenter": {"segment": nearest_segment, "parameter": nearest_segment_t, "distance": nearest_segment_distance},
        "nearestFiniteMouthPointDistance": nearest_terminal[0], "finiteMouthUV":nearest_terminal[1],
        "intersectionsOfFullSourceWithPreviewPlane": matches,
        "separateBentTrialTerminal": assembly["ribbon"][-1],
        "localLetterEntrance": data["leading"]["native"]["from"],
    }


def remaining_coil(control):
    assembly_route = assembly["ribbon"]
    steps = [row["point"] for row in data["coil"]["stations"]]
    first = assembly_route[0]
    foot = assembly["footings"][0]
    goal = operating["route"]["gates"][1]
    hard = [poly(coil,TEAL,2.1),poly(goal["aperture"],AMBER,2,fill=True)]
    delta = gauge_witness["optics"]["outbearing"]["lowerUpOut"]
    sample_indices = [0,12,24,48,96,144]
    return [
        plate("C02","Coil plan, pitch and handedness","Native placement · recorded World coordinates and point order",
              [panel("Plan · World +Y overhead",[poly(coil,TEAL,2.3)],"plan",
                     [label(coil[i],f"/{i}") for i in (0,24,48,72)]),
               panel("Elevation · 1½ turns",[poly(coil,TEAL,2.3)],"front",
                     [label(coil[i],f"/{i}") for i in (0,48,96,144)])],
              "World projection drops 1.50 extents over the full registered descending trace, 1.00 per revolution. "
              "Signed direction is sample order; viewed from +Y, +X starts toward +Z. Prepared ascent reverses the native address direction.",
              "SnailBody.reference_arc / operating-witness placement and HelicalNext station reading.",
              [OPERATING,ARCH+"helical_next.ex#L29-L69",ATLAS+"third/continuing-plates/measurements.json"]),
        plate("C03","Native ordered sections and samples","Placed centerline and a separate finite bent-ribbon PRETEND trial",
              [panel("145-sample native placement",[poly(coil,TEAL,2)]+[poly([coil[i]],TEAL,2) for i in sample_indices],"axon",
                     [label(coil[i],f"/{i}") for i in (0,48,96,144)]),
               panel("Prepared finite stock · independent course",[
                   poly([r["point"] for r in assembly_route],AMBER,2),
                   *[poly(r["vertices"],AMBER,1.5,fill=True) for r in assembly_route[::6]]],"axon",
                     [label(assembly_route[0]["point"],"trial /0"),label(assembly_route[-1]["point"],"trial /48")])],
              "The complete native trace ends at sample 144. The finite 0–48 transformed trial uses ordered rectangular sections and "
              "retains its own transform and endpoint. Neither endpoint can substitute for the other.",
              "Operating witness → AtRestFitment comparison. HelicalNext keeps separate spatial and prepared course indexes.",
              [OPERATING,ARCH+"at_rest_fitment.ex#L135-L158",ARCH+"helical_next.ex#L146-L166"]),
        plate("C04","Little ROUNDING and RE-STEPPING","Prepared Footing and Framing trial · inherited ⅛ and ¼ offices",
              [panel("World sample addresses /0, /12 and /24",[poly(coil[:25],TEAL,2.4)],"plan",
                     [label(coil[i],f"/{i}") for i in (0,12,24)]),
               panel("Footing inserted by finite trial WEDGING",[
                  poly(foot["platform"],AMBER,1.8,fill=True),poly(assembly_route[12]["vertices"],TEAL,2,fill=True),
                  poly([r["point"] for r in assembly_route[:25]],AMBER,1.8),
                  *[poly(r["vertices"],AMBER,1.4,fill=True) for r in (first,assembly_route[24])]
               ],"axon",[label(foot["contact"],"/12 minimum vertex"),label(assembly_route[24]["point"],"/24 framing")])],
              f"The inherited ⅛ Footing and ¼ Framing are separate offices. This registration uses −45° and −90°; "
              f"trial Footing margin {foot['footprintMargin']:.6f}. The lower vertex supplies a prepared plane, with the installed support missing.",
              "Operating witness trial and inherited R12 WEDGING; ordinary prepared helical station ≠ acquired Framing.",
              [OPERATING,ATLAS+"third/coiling-inheritance.md"]),
        plate("C05","Equal-unit UP/OUT and ROUNDABOUT","Signed inherited local comparison beside current prepared stations",
              [panel("Unit UP / unit OUT · Seat reference",[poly([delta["from"],delta["toward"]],AMBER,3),
                   poly([[3,1,-3],[3,2,-3],[3,2,-2]],TEAL,1.3)],"side",
                     [label(delta["from"],"Seat ONE"),label(delta["toward"],"(0,+1,+1)")]),
               panel("HelicalNext stations /0–16",[poly(steps,AMBER,2),poly(coil,TEAL,1.3)],"axon",
                     [label(steps[0],"prepared station 0"),label(steps[-1],"prepared station 16")])],
              "The equal-unit direction has length √2 and 45° elevation in its own chart. Seventeen prepared stations begin at native /96. "
              "The station step is 45°, with .125 lift in the placed Y reference. Continuing ROUNDABOUT has its own Return.",
              "HelicalNext.reference → installed wheel nil; the lawful next station remains an elected course.",
              [ARCH+"helical_next.ex#L45-L69","docs/architecture/constitutional-invariants/ninth-geometry-witness.json"]),
        plate("C06","Full coil beside the Cage entrance","World A and proper reciprocal B · prepared portal retained as comparison",
              [panel("A · visible separation, no bridging member",hard,"axon",[
                  label(control["terminal"],"full coil /144",YELLOW),label(goal["origin"],"prepared mouth",YELLOW)],scale="gap"),
               panel("B · the same trial localities",signed_paths(hard),"axon",[
                  label(signed_b(control["terminal"]),"same /144",YELLOW),label(signed_b(goal["origin"]),"prepared mouth",YELLOW)],scale="gap")],
              f"The World-chart center separation is {control['terminalCandidateMouthCenterDistance']:.6f} extents. "
              "The plotted mouth is the detached portal comparison. The cage's native letter-local entrance remains unmounted in this World.",
              "HelicalNext onward retains exact terminal and finite entry refusal; operating-witness supplies candidate mouth only.",
              [OPERATING,ARCH+"helical_next.ex#L117-L128",ARCH+"inscription_resolution.ex#L23-L50"]),
    ]


def harbor_section(record, extensions=False):
    paths = [poly(record["section"],TEAL,2.2,fill=True)]
    if record["traces"]:
        paths.extend([poly([r["from"],r["toward"]],TEAL,1.6) for r in record["traces"]])
        paths.extend([poly([r["from"] for r in record["traces"]],TEAL,2,fill=True),
                      poly([r["toward"] for r in record["traces"]],TEAL,2,fill=True)])
        if extensions:
            for t in record["traces"]:
                paths.append(poly([t["from"],t["hit"]["point"]],ROSE,2))
    return paths


def remaining_cage(control):
    records = harbor["native"]
    issuing = records["issuing"]
    reciprocal = {**issuing, "section":[signed_b(p) for p in issuing["section"]], "traces":records["reexpressed"]}
    preceding = control["previewMouth"]; exit = control["previewExit"]
    origin = data["leading"]["native"]["from"]["origin"]
    local_normal = data["leading"]["native"]["from"]["basis"][0]
    letter = data["leading"]
    cage_left = [poly([coil[-2],coil[-1]],TEAL,2.5)]
    rim_paths = [poly(gate["aperture"],AMBER,2,fill=True) for gate in (preceding,exit)]
    bore_top, bore_bottom, *_ = data["stringing_sections"]["table-bore"]
    rims = [poly(bore_top,TEAL,2.1),poly(bore_bottom,TEAL,1.5)]
    smallest = operating["route"]["securing"]
    toe_paths = [poly(smallest[key]["vertices"],AMBER,2,fill=True) for key in ("leadingToe","trailingToe")]
    overview_letters = [poly(row["native"]["centerline"],TEAL,2) for row in data["letters"]]
    return [
        plate("D02","Native CUBICAL letter stock","Civic inscription order · one selected local CUBICAL enclosure",
              [panel("25 positioned letter sources",overview_letters,"plan",[
                     label(data["letters"][0]["native"]["from"]["origin"],"letter 01"),
                     label(data["letters"][-1]["native"]["toward"]["origin"],"letter 25")
               ]),
               panel("Letter T / first enclosing stock",letter_faces(letter)+[
                   poly([letter["native"]["glyph"]["point"]],AMBER,3)
               ],"axon",[label(letter["native"]["glyph"]["point"],"glyph address")])],
              "The 25 ordered civic addresses retain their original marks and orientation. The first CUBICAL allocation is ±.50 on each local axis. "
              "A registered letter allocation cannot fix its mount to the helix.",
              "InscriptionResolution.curved_cages → native Cage picking and visual inscription Head relationing.",
              [ARCH+"inscription_resolution.ex#L23-L76","priv/grounding/eighteenth/civic-registration.json"]),
        plate("D03","Terminal Rail address and letter-facing entrance","Two independent signed frames · A World terminal and first letter-local origin",
              [panel("World terminal /144 · last actual chord",cage_left+[
                   normal_mark(control["terminal"],mul(sub(coil[-1],coil[-2]),1/norm(sub(coil[-1],coil[-2]))),.4)
               ],"axon",[label(control["terminal"],"native /144",YELLOW)]),
               panel("Native first letter entrance · local",letter_faces(letter)+[normal_mark(origin,local_normal,.6)],
                     "axon",[label(origin,"address 0"),label(add(origin,mul(local_normal,.6)),"normal",YELLOW)])],
              "The full Snail terminal and local first-letter receiving face each resolve. The letter entrance sits at its local (0,0,0), "
              "with a signed normal. A common physical receiving frame is absent.",
              "SnailBody / HelicalNext terminal; InscriptionResolution.leading_cage; no invented World transform.",
              [ARCH+"helical_next.ex#L117-L128",ARCH+"inscription_resolution.ex#L41-L76",OPERATING]),
        plate("D04","Coil-to-Cage transfer · finite aperture tests","Same World A comparison for the portal trial; native Table rims in their own panel",
              [panel("Detached face pair / terminal approach",rim_paths+[poly(coil[-22:],TEAL,2.4),
                  poly([preceding["origin"],exit["origin"]],AMBER,1.8)],"axon",
                  [label(preceding["origin"],"preview inlet",YELLOW),label(exit["origin"],"preview outlet"),
                   label(control["terminal"],"/144",YELLOW)]),
               panel("Separate Table aperture / two finite rims",rims+toe_paths,"axon",[
                  label([6,3.02,-2],"upper rim center"),label(smallest["trailingToe"]["point"],"tail at Table")])],
              f"Portal rims .30×.30. Terminal plane extension is {control['lastChordLineParameter']:.3f} last-chord lengths; "
              f"face coordinates ({control['lastChordPlaneCoordinates'][0]:.3f}, {control['lastChordPlaneCoordinates'][1]:.3f}) lie outside ±.15. "
              "No direct transfer follows. The two circular Table rims are separately registered stock.",
              "Operating-witness portal trial and Computatorium.stringing_sections → axial OUT-Reading. No shared Cage-to-Table rim asserted.",
              [OPERATING,ARCH+"stringing_standing.ex#L20-L63",ARCH+"helical_next.ex#L117-L128"]),
        plate("D05","Acquired J06 through both signed charts","Isolated acquired TURN 1 · named source depth [2,10] · ordered faces",
              [panel("A · acquired SEVENTH and J06 endpoints",harbor_section(issuing,True),"axon",
                     [label(issuing["traces"][0]["from"],"near face"),label(issuing["traces"][0]["toward"],"far face")],scale="j06"),
               panel("B · same-source inverse comparison",harbor_section(reciprocal,True),"axon",
                     [label(reciprocal["traces"][0]["from"],"same near"),label(reciprocal["traces"][0]["toward"],"same far")],scale="j06")],
              "The ordered four A traces remain beyond after proper B re-expression. This retained material view is separate from the receiving "
              "B preparation on G05. The exact signed inverse preserves source order and carried SEVENTH.",
              "SameMaterialCourse.selected_faces → ReceivedHailing native read; exact isolated acquisition and ordered Road.",
              [harbor_path,ARCH+"same_material_course.ex#L89-L110",ARCH+"received_hailing.ex"]),
        plate("D06","The .01 terminal, sleeve and supported passage","Responsive zero signed sample · independent Table support trial",
              [panel("Finite HALF ray and its last .01",[
                  poly(data["sweeps"][1]["a"],TEAL,2.8),
                  poly([add(data["sweeps"][1]["a"][1],mul(sub(*data["sweeps"][1]["a"]),.02)),data["sweeps"][1]["a"][1]],AMBER,4)
              ],"plan",[label(data["sweeps"][1]["a"][0],"native purchase"),label(data["sweeps"][1]["a"][1],".01 tip",YELLOW)]),
              panel("Table stock rims and prepared material toes",rims+toe_paths,"side",[
                  label(smallest["leadingToe"]["point"],"prepared toe"),label(smallest["trailingToe"]["point"],"terminal",YELLOW)])],
              "The .01 segment follows the existing HALF ray. The folded sleeve and reciprocal PINNING require the same mounted source and "
              "support. An endpoint, a two-dimensional overlap or a finite Table specimen supplies no material receipt.",
              "SameMaterialCourse.pointer and AtRestFitment; CR-109 paired sleeve adverse Fashioning reads.",
              [ARCH+"same_material_course.ex#L233-L261",OPERATING,harbor_path,CR112]),
    ]

def gauge_paths(quarter):
    references = gauge_witness["gauge"]["references"]
    arcs = [poly(row["points"],TEAL,2.2) for row in references]
    comparisons = [poly([row["points"][i] for row in references],AMBER,.8) for i in range(25)]
    chosen = [row["points"][12] for row in references]
    bellows = quarter["arcs"]["bellows"]
    slits = [poly([add(s["center"],mul(s["basis"][0],a)) for a in (-.31,.31)],AMBER,2) for s in bellows["sections"]]
    slits += [normal_mark(r["center"],r["basis"][2],.22) for r in bellows["sections"]]
    gauge_ray = data["gauge"]["section"]
    lo, hi = data["gauge"]["stock"]["bounds"]
    ray_delta = sub(gauge_ray[1], gauge_ray[0])
    hits = [add(gauge_ray[0],mul(ray_delta,(z-gauge_ray[0][2])/ray_delta[2])) for z in (lo[2],hi[2])]
    miss = [add(p,[0,.1,0]) for p in gauge_ray]
    bar = quarter["bars"]["native"]
    bar_points = [bar["from"],bar["toward"]]
    curves = [poly([[q/100,1/(1+q/100),0] for q in range(0,22)],TEAL,2.4)]
    examples = [(1/.9528794432-1,.9528794432),(1/.9238576519-1,.9238576519)]
    score = data["quiet_score"]
    frame_paths, words, tones = [],[],[]
    clock = []
    for event in score["events"]:
        t=event["tick"]*.320
        frame_paths.append(poly([[t,.60,0],[t+event["span"]*.320,.60,0]],TEAL,3))
        frame_paths.append(poly([[t,.55,0],[t,.67,0]],TEAL,1.6))
        words.append(poly([[t,.42,0],[t+event["words"]*.320,.42,0]],TEAL,3))
        if event["notes"]:
            tones.append(poly([[t,.25,0],[t+event["notes"]*.320,.25,0]],AMBER,3))
    for tick in range(score["ticks"]+1):
        clock.append(poly([[tick*.320,.07,0],[tick*.320, .13 if tick%4==0 else .10,0]],MUTED,1.3))
    return [
        plate("E02","FOUR relative to reliable THREE and SIX","A04 source comparison · 25 matched addresses from 0° to 90°",
              [panel("Matched source addresses · steeling-xy-v1",arcs+comparisons,"side",
                     [label(chosen[i],f"r={r}") for i,r in enumerate((1,1.5,2))]),
               panel("At the registered Table",[poly([
                    [6+p[2],3.02,-2-p[1]] for p in row["points"]
               ],TEAL,2) for row in references]+shape_paths("table",TEAL,.8),"plan",[
                   label([6,3.02,-2],"fixed THREE"),label([7.5,3.02,-2],"SIX radius 1.5")])],
              "FOUR/SIX/EIGHT radii 1, 1.5 and 2 give signed −.50 / 0 / +.50 radial differences at each matched A04 address. "
              "The Table is the fixed THREE reference. Geometry here measures variation rather than a variable pitch or sensor response.",
              "Ninth geometry matched samples → Fourteenth Gauge inspector and ordinary registered Gauge read.",
              ["docs/architecture/constitutional-invariants/ninth-geometry-witness.json",WORKING+"fourteenth-gauge.md"]),
        plate("E03","Gauge, Seat-back and Bellows sections","Separate finite native Seat-back and inherited 0°, 12°, 24°, 36° Bellows planes",
              [panel("Reciprocal finite face contacts",[poly(p,TEAL,1.1) for p in box(*data["gauge"]["stock"]["bounds"])]+[
                    poly(gauge_ray,TEAL,2),poly(miss,ROSE,2),*[poly([h],TEAL,3) for h in hits]
                ],"side",[label(hits[0],"front encounter"),label(hits[1],"reverse encounter"),label(miss[0],"+.10Y miss",ROSE)]),
               panel("Bellows section directions · source U/N",slits+[poly([s["center"] for s in bellows["sections"]],TEAL,1.4)],
                     "axon",[label(s["center"],f"{theta}°") for s,theta in zip(bellows["sections"],bellows["sectionAngles"])])],
              "The first and reverse points stand .038367 and .050612 below the Seat-back top. The +.10Y opposed control misses above stock. "
              "Bellows planes preserve their .62 width and .90 radius. Mechanical coupling is absent.",
              "Fourteenth Gauge finite return read; Seventeenth C signed Bellows planes and ordinary Gauge inspection.",
              [WORKING+"fourteenth-gauge.md",WORKING+"seventeenth-c-quarter.mjs"]),
        plate("E04","BAR BAR through SEVENTH","Local registered Bar and independent signed ON–ON read",
              [panel("Bar · source center and finite interval",[poly(bar_points,TEAL,3.1),poly(quarter["squares"]["here"]["corners"],TEAL,1,fill=True)],
                     "front",[label(bar["midpoint"],"center"),label(bar["from"],"FROM"),label(bar["toward"],"TOWARD")]),
               panel("Signed HALF inquiry · different purchases",[poly(row["a"],color,2.5) for row,color in zip(data["sweeps"],(AMBER,TEAL,ROSE))]+[
                  poly(data["triangle"],TEAL,.9)
               ],"plan",[label(data["sweeps"][0]["a"][0],"−24°"),label(data["sweeps"][2]["a"][0],"+24°")])],
              "Native finite Bar length 2.4. ON–ON retains signed fold and particular source. Opposite signs can share magnitude. "
              "Pointer reach stays HALF even when AROUND ABOUT moves Purchasing. Neither witness appoints SIDE-SIDE mounting.",
              "AtRestOnOn → native signed Bar; ResponsiveApproach → independent finite survey sweep.",
              [ARCH+"at_rest_on_on.ex",WORKING+"seventeenth-c-quarter.mjs",CR112]),
        plate("E05","Length ratio and elected Tone","Dimensionless comparison · absolute pitch follows Human election",
              [panel("Deterministic ratio c/(c+q)",curves,"front",[
                  label([0,1,0],"ZERO · reference only"),
                  *[label([x,y,0],f"r≈{y:.6f}") for x,y in examples]
               ],axes="q/c RIGHT · OUTPUT/REFERENCE UP",units="ratio"),
               panel("Native elected examples · source clock 320 ms",tones,"front",[
                   label([.45,.25,0],"420 Hz"),
                   label([1.78,.25,0],"rest"),
                   label([2.42,.25,0],"360 Hz"),
               ],axes="SECONDS RIGHT · EVENT ROW (NO SPATIAL SCALE)",units="s")],
              "For positive chord and admitted q, ratios at opposite signed stations may match while their station identities differ. "
              "±3 at 440 Hz gives about 419.267 Hz; −5 about 406.497 Hz. Secure, audible physical transition stays held.",
              "SensoryRegarding.ratio and signed AtRestOnOn; current AtRestScore.compile quiet event choice. Earline CR-113/118 independent.",
              [ARCH+"sensory_regarding.ex#L77-L96",ARCH+"at_rest_score.ex",CR117,CR118+"inspection.md"]),
        plate("E06","Operator Clock and the discrete RE-STEP","Quiet native score in seconds · separate material course",
              [panel("Authored frame / words / tones / elected pulses",frame_paths+words+tones+clock,"front",[
                   label([0,.6,0],"frame spans"), label([0,.42,0],"words"),label([0,.25,0],"notes"),label([0,.1,0],"320 ms pulses")
               ],axes="SECONDS RIGHT · LANE OFFSETS FOR LEGIBILITY",units="s"),
               panel("Discrete material Standing · separate single event",[
                   poly([harbor["native"]["issuing"]["here"]],TEAL,3),
                   poly(harbor["native"]["issuing"]["section"],TEAL,2,fill=True),
                   poly(quarter["squares"]["here"]["corners"],AMBER,1.2,fill=True)
               ],"axon",[label(harbor["native"]["issuing"]["here"],"retained TURN 1")])],
              "At the frozen read, Operator Clock and the score have separate browser origins. Earline verified pulses with ADVANCE held. "
              "Successor 78872eb shares elected pulse data, retains one occupied prior score and anchors words on Bar/Rail. Later 954cdd40 separates keyboard ADVANCE from clock controls.",
              "AtRestScore.compile and ordinary aperture/score scripts. No audible or secure RE-SOUNDING; no common material timebase inferred.",
              [ARCH+"at_rest_score.ex","assets/js/at-rest-score.js",CR118+"inspection.md",
               "https://github.com/ih8scargo/public_situation_machine_turn_zero/commit/78872eb21b07c4114e6a11096851f98609ef0d08",
               "https://github.com/ih8scargo/public_situation_machine_turn_zero/commit/954cdd40194ab3f6f008256215cfc93aab086151"]),
    ]


def grouped_optics(record):
    paths = [poly(record["screen"],TEAL,1.8,fill=True),poly(record["purchase"],TEAL,2)]
    labels = []
    for name,r in record["rays"].items():
        if "origin" not in r:
            continue
        paths.append(poly([r["origin"],r["retained"]["point"]],ROSE,1.5))
        paths.append(poly([r["origin"],r["toward_purchase"]["point"]],AMBER,1.8))
        labels.append(label(r["origin"],name))
        labels.append(label(r["retained"]["point"],"miss",ROSE))
    return paths,labels


def human_plates(quarter):
    standing = native(ATLAS+"third/standing-witness.json")
    joints = native(ATLAS+"third/joints-witness.json")
    composition = {x["id"]:x for x in native(WORKING+"composition.json")["things"]}
    paths = lambda ids,color=TEAL: [poly(p,color,1.7) for ident in ids for p in composition[ident]["paths"]]
    rail = [s["point"] for s in data["shell"]["line"]["rail"]]
    land = data["shell"]["land"]
    ground = scene_paths(["gallery-floor","seat","ROOMING/01","rail","groundward-cylinder"])
    trial = data["shell"]["seat"]
    supports = [poly(p,TEAL,1.6) for p in box(*trial["seatPan"])]
    supports += [poly(p,AMBER,1.25) for p in box(*trial["cushionTrial"])]
    body_scaled = body_paths(AMBER)
    issued, receive = [harbor["native"][x] for x in ("issuing","receiving")]
    a_rays,a_labels = grouped_optics(issued)
    b_rays,b_labels = grouped_optics(receive)
    triangle = data["triangle"]
    poses = data["sweeps"]
    base = poses[1]["a"][0]
    directions = [sub(p["a"][1],p["a"][0]) for p in poses]
    preview = [poly([base,add(base,d)],AMBER,2.4) for d in directions]
    refs = [poly([p],TEAL,2) for p in [data["pin"],*source_points(["seat-cushion","seat-back"])]]
    depart = paths(["cup","collar","needle","sail"])
    pieces = [standing[k] for k in ("mouth","wheel","horn","cup")]
    return [
        plate("F01","Approaching, standing and Landing from HERE","Registered Gallery/Rail and separate synthetic Body/Footings",
              [panel("Actual approach from own HERE",ground+[poly(rail,TEAL,2.2),poly(data["room"]["floor"],AMBER,1.6)],"plan",[
                  landmark("ROOMING/01","ROOMING/01"),landmark("seat","Seat ONE")
              ]),
               panel("Seated trial beside Standinging volume",body_scaled+scene_paths(["seat","seat-axle"])+[
                   poly(r,TEAL,1.15) for r in land["ringsA"]
               ]+[poly(shoe["pad"],AMBER,1,fill=True) for shoe in operating["datum"]["shoes"]],"front",[
                   label(land["top"],"registered reference top"),label(body["landmarks"]["hip"],"synthetic hip")])],
              "Seat, Groundward Rail and standing volume are actual native registrations. The 15 body segments and separate Footings "
              "are scoped comparators. Ordinary confirmation can leave TURN 0 exact; occupied bodily passage remains held.",
              "ApplianceShell and VolumetricStanding; local approach and Earline's independent ordinary signed entrance.",
              [ARCH+"appliance_shell.ex",ATLAS+"third/human/body-witness.json",CR118+"inspection.md"]),
        plate("F02","Seat, Cushion, sacral PITTONING and Needle","Native Pan and operative reference · signed candidate support enlarged",
              [panel("Seat cut · rigid Pan and bounded Cushion",supports+scene_paths(["seat-back","seat-axle","left-xt-hip","right-yt-hip"])+refs,
                     "side",[label(data["pin"],"sacral PITTONING"),landmark("seat-cushion","Cushion datum")]),
               panel("Ordered L/R body and Needle source",supports+paths(["needle"],AMBER)+[
                  poly([body["landmarks"][k]] ,TEAL,2.5) for k in ("Lseat","Rseat")
               ],"front",[label(body["landmarks"]["Lseat"],"L contact proxy"),
                          label(body["landmarks"]["Rseat"],"R contact proxy")])],
              "The Pan remains rigid stock. The two Body-based L/R contacts are provisional comparators. The Needle and sacral register "
              "still need loaded Cushion and both signed XT attachments to qualify conjoint seating.",
              "AtRestScene Seat; SeatEqualization bounding stock and the historical Needle witness.",
              [ARCH+"at_rest_scene.ex",ARCH+"seat_equalization.ex",WORKING+"composition.json"]),
        plate("F03","Independent Eye, Light and aimed purchase","CR-109 isolated issuing A and independent prepared receiving B",
              [panel("A · retained and independently aimed rays",a_rays,"axon",a_labels,scale="optics"),
               panel("B · own Eye and Light through finite Screen",b_rays,"axon",b_labels,scale="optics")],
              "The four retained Eye/Light rays miss the actual finite Screens. Separately aimed controls reach the common purchase. "
              "The Eye in A is at Y=1.63 and the separate Light at Y=3.63. Neither read establishes mounted alignment.",
              "EmbodiedRegarding and ReceivedHailing preserve independent origins, local signed direction and inside/outside controls.",
              [harbor_path,ARCH+"received_hailing.ex",ARCH+"embodied_regarding.ex"]),
        plate("F04","Steering Wheel, axle and monitor SEAM","Actual stock and old signed finite monitor/axle comparisons",
              [panel("Native signed section at X=3",[
                  poly(c,TEAL,1.7,fill=True) for _,c in part_section(operating["route"]["stock"],0,3)
               ]+scene_paths(["seat-axle","working-seam","seat","transverse-bar"]),"side",[
                  landmark("working-seam","S-E-A-M"),label(standing["wheel"],"Wheel axis station")]),
               panel("Projected Wheel stock and monitor path",[
                  poly(standing["outer"],TEAL,2.3),poly(joints["axle"]["route"],AMBER,2)
               ]+world_paths(["cb:monitor","cb:square-axle"]),"axon",[
                   label(standing["wheel"],"Wheel"),landmark("working-seam","monitor seam",YELLOW)])],
              "The square axle, Wheel and Monitor keep their named source stock and placements. Native solid Pan and finite monitor intersections "
              "remain the adverse controls. A trial portal clearance is not a supported path.",
              "Third joint witnesses, signed AtRestScene and exact stock in Layering ZERO.",
              [ATLAS+"third/joints-witness.json",ATLAS+"third/standing-witness.json",ARCH+"at_rest_scene.ex"]),
        plate("F05","Post, Mouth, Valve, Collar, Horn and Cloth","Ordered finite source offices across the registered stock",
              [panel("Central Post and preserved devices",[poly(standing["post"],TEAL,2.2),*[poly([p],TEAL,2) for p in pieces],
                     poly(operating["route"]["gates"][-1]["aperture"],AMBER,2,fill=True)]
                     +paths(["cup","collar"],TEAL),"side",[
                 *[label(p,k) for p,k in zip(pieces,("Mouth","Wheel","Horn","Cup"))],
                 label(operating["route"]["gates"][-1]["origin"],"Valve trial")]),
               panel("Finite Sail Cloth and receiving Collar",depart+scene_paths(["table"]),"axon",[
                  label(composition["sail"]["anchor"],"Sail Cloth"),label(composition["collar"]["anchor"],"Collar",YELLOW)])],
              "The finite Mouth, Horn, RE-SOUNDING Cup and Collar records each keep their source anchor. The valve is shown as its actual "
              "prepared aperture. Cloth and Collar do not furnish a sealed pressure path or occupied fitment.",
              "Standing witness and Composition inspection. Internal secure RE-SOUNDING is separately held.",
              [ATLAS+"third/standing-witness.json",WORKING+"composition.json",OPERATING]),
        plate("F06","Fixed purchase and the signed HALF","ROOMING/01 · actual native ±24° and a conditional same-origin comparison",
              [panel("Native sampled Purchases and finite tips",[poly(triangle,TEAL,1.4)]+[
                  poly(p["a"],c,2.6) for p,c in zip(poses,(ROSE,TEAL,ROSE))
               ],"plan",[label(p["a"][0],f"{p['yaw']:+.0f}°") for p in poses],scale="sweep"),
               panel("Conditional equal radius about one point",[poly(triangle,TEAL,1.4)]+preview,"plan",[
                   label(base,"zero sample only · O held for comparison",YELLOW)
               ],scale="sweep")],
              "Native ±24° reselects Purchasing by 1.864330 and 1.373417 extents. Triangle tip margins −.500000, −.500000, −.485172. "
              "The right panel translates the same directions to one trial point. Actual prescribed O, boundary and support remain absent.",
              "ResponsiveApproach.point/roundabout → ordinary native Pointing; CR-112 same-material and inverse witness.",
              [ARCH+"responsive_approach.ex#L87-L121",CR112]),
    ]

def correspondence_plates(quarter):
    a = harbor["native"]["issuing"]
    b = harbor["native"]["receiving"]
    a_paths,a_labels = grouped_optics(a)
    b_paths,b_labels = grouped_optics(b)
    p1,p2 = data["aperture_pockets"]
    first,second = [p["pocketDefinition"] for p in (p1,p2)]
    b_footprints = [poly(p["footprint"],TEAL,2,fill=True) for p in (first,second)]
    path = [p1["point"],p2["point"]]
    paths = [poly(path,AMBER,2.5),*b_footprints]
    origin = data["table"]["finished_table"]
    one = add(origin,[0,1,0])
    retained_end = [6.90,4.03,-2]
    a_centers = [p["point"] for p in (p1,p2)]
    medium = quarter["arcs"]["towardHere"]
    little = quarter["arcs"]["overAcross"]
    up = quarter["arcs"]["groundwardOpening"]["samples"]
    court = quarter["squares"]
    all_refs = [poly(court[k]["corners"],TEAL,1.35,fill=True) for k in ("cross","here","toward")]
    cut = harbor["native"]["commonPurchase"]["boundary"]
    for label_name, office in [("A HERE",a),("B HERE",b)]:
        # BOTH offices retain their local ray and screen; workflow lives in the caption.
        assert office["screen"] and office["purchase"], label_name
    historic = native(ATLAS+"continuity.json")
    native_footings = [historic["turns"][0]["cubical"]["frame"]["point"]]+[row["point"] for row in historic["footings"]]
    screenshot = "docs/architecture/inspectioning/gobbs-appliance-shell/retreading/evidence/held-rail-1280.png"
    receiving = harbor["native"]["receiving"]
    return [
        plate("G01","RE-Surfacing Table and Crossing HALVES","Signed fixed Table and separately registered raised COB comparison",
              [panel("Table, Crossing and complementary HALVES",scene_paths(["table","here","projectioning-crossing"])+[
                   poly(data["half"]["a"],TEAL,2.8),
                   poly(operating["route"]["fashioning"]["points"],AMBER,2.2)
               ],"axon",[label(origin,"upper stock Y=3.02"),landmark("projectioning-crossing","Crossing")]),
               panel("COB UP BY ONE / historical readback",[
                   poly([origin,one],TEAL,2.7),poly([one,retained_end],ROSE,2.5),
                   *[poly(r,TEAL,1.25) for r in data["stringing_sections"]["table-bore"][:2]]
               ],"front",[label(origin,"stock"),label(one,"ONE"),label(retained_end,"1.01 comparison",ROSE)])],
              "The signed HALF offices [−.5,0] and [0,+.5] preserve their direction. The extent ONE from stock and the historical COB 1.01 "
              "above it are independent. The separate Table-to-EIGHT gauge reads −.50. Crossing projection gives no material acquisition.",
              "AtRestTableGauge / R06 and R21 → ordinary signed Table; CR-112 and Seventeenth D historical stock comparison.",
              [ARCH+"at_rest_table_gauge.ex#L218-L256","docs/architecture/geometry/table-crossing-staging.md",CR112]),
        plate("G02","ROOMING, Pocketing and the Head–Tail route","Two surveyed Rooms in A; actual FRAME ONE and TWO from the single signed /01 course",
              [panel("Survey ROOMING/01 and /02",scene_paths(["ROOMING/01","ROOMING/02","gallery-floor","seat","here"])+paths,
                     "plan",[landmark("ROOMING/01","ROOMING/01"),landmark("ROOMING/02","ROOMING/02"),
                             label(a_centers[0],"ONE"),label(a_centers[1],"TWO")]),
               panel("Reciprocal ordered pair · same native /01 record",signed_paths(paths),"axon",[
                   label(signed_b(a_centers[0]),"/01"),label(signed_b(a_centers[1]),"/02")])],
              "Two actual surveyed Rooms; the authored pair belongs to one ROOMING/01. Offset A=(1.337425367,0,1.094257119); "
              "B=(1.337425367,1.094257119,0), with zero measured inverse. Two owners with identical survey geometry still had different signed ROOMINGs.",
              "RoomingFashion exact first locative receipt, paired Pocketing and owner-scoped identity → ordinary Undertaking.",
              [ARCH+"rooming_fashion.ex#L25-L58",ARCH+"responsive_approach.ex",CR114]),
        plate("G03","Three THIRTEENs and the FOUR WEDGE","13 / 26 / 39 account; developed quarter curves in their retained chart",
              [panel("13 FOR THREE · Groundward preparation",[poly(up,AMBER,2.6),poly(court["here"]["corners"],TEAL,1.4,fill=True)],
                     "side",[label(up[0],"World ZERO"),label(up[-1],"Seat ONE")]),
               panel("Medium Hump and Little Hump · one signed scale",all_refs+[
                   poly(medium["points"],AMBER,2.6),poly(little["points"],AMBER,2.6),
                   poly([medium["chart"]["head"]],ROSE,3),poly([medium["chart"]["tail"]],ROSE,3)
               ],"side",[
                  label(medium["chart"]["tail"],"Medium TOWARD HERE",YELLOW),
                  label(little["chart"]["tail"],"Little OVER ACROSS",YELLOW)])],
              "Medium radius 1.791734495 / developed 2.814449963. Little radius .255104145 / developed .400716655. "
              "Centers differ by 1.549319407. These are independent quarter comparisons with native stock contacts, not counted material extents.",
              "Seventeenth C exact CI-139 quarter geometry, CR-085 and signed FOUR WEDGE sources; adverse monitor and Seat Pan preserved.",
              [WORKING+"seventeenth-c-quarter.mjs",CR085]),
        plate("G04","NINTH and the exchange rail","Native SIX, aperture, NINTH and reciprocal support · no forced Card-to-rail mapping",
              [panel("Perch / Aperture / Rail",scene_paths(["ninth-perch","rail","reciprocal-five","projectioning-crossing","working-seam","here","six","eight"]),
                     "axon",[landmark("ninth-perch","NINTH"),landmark("reciprocal-five","FIVE"),landmark("here","HERE")]),
               panel("Prepared leading Toe to Table",[
                   poly(g["aperture"],AMBER,1.1,fill=True) for g in operating["route"]["gates"]
               ]+[
                   poly(operating["route"]["securing"]["leadingToe"]["vertices"],AMBER,2.3,fill=True),
                   poly(data["half"]["a"],TEAL,2.3)
               ],"axon",[label(operating["route"]["securing"]["leadingToe"]["point"],"leading Toe",YELLOW),label(origin,"Table")])],
              "TWO → FIVE → SEVEN is regarded from NINTH. FOUR–SIX–EIGHT have their own measured rail and exchange offices. "
              "The leading Toe has prepared support and no recovered loaded passage or whole mounted carrier.",
              "NinthPerch/Computatorium and Seventeenth geometry → ordinary NINTH, leading Toe and finite comparison read.",
              [ARCH+"ninth_perch.ex",OPERATING,ATLAS+"third/ninth-through-the-exchange.md"]),
        plate("G05","Observationing Harbor and the finite common line","CR-109 issuing A and independent B · acquired/ prepared separation",
              [panel("A · issuing Screen and four adverse traces",harbor_section(a,True)+[poly(a["screen"],TEAL,1.5,fill=True),
                     poly(cut,TEAL,2.8)],"axon",[label(cut[0],"common line"),label(a["traces"][1]["hit"]["point"],"before",ROSE)],scale="exchange"),
               panel("B · independent receiving finite Screen",harbor_section(b,True)+[
                   poly(b["screen"],TEAL,1.5,fill=True),poly([signed_b(p) for p in cut],TEAL,2.8)
               ],"axon",[label(b["traces"][1]["hit"]["point"],"nearest / before",ROSE)],scale="exchange")],
              "Common line length 4 and area 0. Four native B parameters −.161032916 / −.006743686 / −.338967084 / −.493256314, "
              "all before the selected [2,10] interval. Closest shortfall .053949487 depth extent. The independent optical misses are on F03.",
              "ReceivedHailing and finite Glass → ordinary exact Receipt of Hailing, separately elected, with no material receipt.",
              [harbor_path,ARCH+"received_hailing.ex",HALL+"gobbs-cr109/README.md"]),
        plate("G06","Directed membrane and independent HEREs","Signed drafting and receiving localities · native CR-109 separate offices",
              [panel("A · issuing HERE and elected disclosure",[poly(a["screen"],TEAL,1.4,fill=True),poly(a["section"],TEAL,1.3,fill=True),
                  poly(a["purchase"],TEAL,2),poly([a["here"]],TEAL,3)],"axon",[
                     label(a["here"],"A HERE · TURN 1"),label(a["purchase"][0],"elected target")],scale="harbor"),
               panel("B · own HERE and separately appointed response",[poly(b["screen"],TEAL,1.4,fill=True),
                  poly(b["section"],AMBER,1.3,fill=True),poly(b["purchase"],TEAL,2),poly([b["here"]],TEAL,3)],"axon",[
                     label(b["here"],"B HERE · TURN 0"),label(b["purchase"][0],"receiving target")],scale="harbor")],
              "Looking-FOR-Findinging → exact Hailing → separate B yes → optional Return are differentiated offices. The native connected B "
              "kept its own File and zero material receipts. A signed screen or known old reference confers no permission.",
              "DirectedHarbor and ReceivedHailing → ordinary existing Harbor. CR-115 sender/recipient re-entry and CR-114 scope.",
              [ARCH+"directed_harbor.ex",harbor_path,HALL+"gobbs-cr115/README.md",CR114]),
        plate("G07","The continuity Line across discrete TURNs","Historical replay separately framed from current acquired geometry",
              [panel("Original Atlas · two addresses, one material",[poly(native_arc[:49],TEAL,2.1),poly(native_footings,AMBER,1.1),
                   *[poly([p],TEAL,2) for p in native_footings]],"axon",[
                       label(native_footings[0],"source address 0"),
                       label(native_footings[1],"earlier receipt"),
                       label(native_footings[2],"later receipt")]),
               panel("Current same-source finite reference",harbor_section(a)+[
                   poly([a["here"]],TEAL,3),poly([a_centers[0],a_centers[1]],AMBER,2)
               ],"axon",[
                   label(a_centers[0],"qualified predecessor reference"),label(a["traces"][0]["from"],"ordered near face")])],
              "The early Atlas reversible archive keeps the same authored item. CR-114 recovered TURN 1’s exact File/TERM and signed SECOND XT "
              "while TURN 2 stayed current; TURN 2’s pin matched the prior terminal. Historical Regard restores no former permission.",
              "TraversalingPurchase and Grounding.Continuity → scoped Cabinet and ordinary Referencing.",
              [ATLAS+"continuity.json",ARCH+"traversaling_purchase.ex",CR114]),
        plate("G08","Ordinary Storybooking on the whole Machine","Current source drawing and ordinary presentation; comparison separated from history",
              [panel("Ordinary Card aperture · native projection",
                     named_paths(data["cards"][9]["A"]["ordinary"],display=True),"display"),
               panel("Current bounded Work and prospective receiver",scene_paths(["seat","table","working-seam","rail","here","ninth-perch","ROOMING/01"])+[
                     poly(first["footprint"],TEAL,2,fill=True),poly(second["footprint"],AMBER,2,fill=True)
               ],"axon",[label(p1["point"],"ONE"),label(p2["point"],"TWO / staged",YELLOW)]),
               panel("Archived connected Rail Purchase screenshot",[],"display", screenshot=screenshot, axes="ACTUAL ORDINARY SCREEN · HISTORICAL BUILD"),
               panel("Exact current Last acquired / Next frame",harbor_section(receiving,True),"axon",[
                   label(receiving["here"],"own TURN 0"),label(receiving["traces"][1]["hit"]["point"],"finite refuse",ROSE)])],
              "Follow NINTH → Understage → exact File and chosen NEXT → Return. In the current example a prospective receive remains bounded "
              "separately from the last retained receipt. The screenshot is an earlier connected observation, not the current source drawing.",
              "CardMotorView and ordinary AT REST; Gobbs CR-115 and Earline CR-118 connected witnesses. See file sources for exact build.",
              [WEB+"live/at_rest_live_ordinary.html.heex",HALL+"gobbs-cr115/README.md",CR118+"inspection.md",screenshot]),
    ]


def plates():
    import json
    import subprocess
    script = (
        "import {composeSeventeenthCQuarter as read} from "
        "'./docs/architecture/inspectioning/one-working-machine/seventeenth-c-quarter.mjs';"
        "const q=read(); console.log(JSON.stringify({arcs:q.arcs,bars:q.bars,squares:q.squares}));"
    )
    quarter = json.loads(subprocess.check_output(
        ["node", "--disable-warning=MODULE_TYPELESS_PACKAGE_JSON", "--input-type=module", "-e", script],
        cwd=ROOT,
    ))
    control = coil_controls()
    ledger = {
        "frozen": REVISION,
        "coil_preview_only": control,
        "fixed_purchase_native": data["sweeps"],
        "half_gauge": data["half"],
        "physical_cage_relation": None,
        "opaque_issuing_and_receiving": harbor["directed"]["measured"],
        "signed_quarter_and_bellows": quarter["arcs"],
        "score_at_frozen_build": data["quiet_score"],
    }
    (HERE / "adverse.json").write_text(json.dumps(ledger,indent=2,ensure_ascii=False)+"\n")
    items = initial_plates()+card_plates()+remaining_whole(quarter)+remaining_coil(control)
    items += remaining_cage(control)+gauge_paths(quarter)+human_plates(quarter)+correspondence_plates(quarter)
    return sorted(items,key=lambda p:p["id"])


def antecedents():
    """Pin every earlier Atlas SVG to its original blob and current reading."""
    historic = "e8a74e8e9149d04d3e90a0b3ab2ef94102abcf1a"
    import subprocess

    entries = subprocess.check_output(["git","ls-tree","-r",historic,ATLAS],cwd=ROOT,text=True)
    # Each row preserves the earlier source title. A current plate is a cross-reference.
    group = {
        "plates": ("A01 G07", "historical source or replay; read in its original office"),
        "second/plates": ("A03 F02 G04", "historical signed section; current view uses new producer where available"),
        "third/continuing-plates": ("C03 C04 C05", "retained sampled geometry and the differentiated coiling appointments"),
        "third/exchange-plates": ("A06 D05 G05 G06", "prior signed comparison; current sourced receiving comparison has a separate finite span"),
        "third/inheritance": ("F03 F05 G07", "retained independent source; mechanical and authority joins stay open"),
        "third/ninth-plates": ("B10 G04 G08", "historical presentation; ordinary current read and controls are separately checked"),
        "third/opening-the-tuple": ("A03 A05 F01", "historical local comparison; signed conjunction remains source-specific"),
        "third/perch-plates": ("A06 G01 G04", "earlier signed display; current Table and optical loci supersede any conflated scope"),
        "third/plates": ("A04 F01 F04 F05", "historical geometry; open physical joints retain their contrary witnesses"),
        "third/reciprocal-offices": ("A06 G05", "one authored source in two charts; independent receiving frame is a later office"),
        "third/reference-plates": ("A01 A02 A05", "source-backed Groundward geometry retained at its original extent"),
        "third/registering-from-here/plates": ("A03 A06 G04 G07", "prior signed provisional joints; scope preserved beside current geometry"),
    }
    direct = {
        "01-here":"A01 A02", "02-continuity":"G07", "03-time":"E06", "04-weddinginging":"A03 F04",
        "05-opening":"A04 G08", "06-quadrangling":"A03 A05", "07-railway":"C01 C03 C05", "08-sail-basin":"F05",
        "09-sandwich":"A03 F04 F05", "10-records":"G06 G07 G08", "a1-at-rest":"A01 A04", "a2-six-inward":"A03 A05",
        "a3-six-outward":"A02 G04", "a4-nine":"B10 G04", "b1-bearings":"A06 F03", "c1-not-time":"E06 G07",
        "c2-framing":"B08 C04 G03", "d1-seat":"F01 F02", "d2-cushion":"F02", "e1-gallery":"A02 G05 G06",
        "e2-letters":"D01 D02", "f1-presentation":"A06 B01 B10", "f2-stage":"A04 G08", "g1-computering":"G07 G08",
        "a-approaching":"F01", "b-rooming":"G02", "c-bellows":"E03", "d-cab":"A04 F04", "d-staging":"G01 G02",
        "e-axes":"A03 A05", "e-post":"F05", "f-extents":"A05", "f-roomings":"A02 G02", "g-garage":"F04 F05",
        "h-flat":"A06 B10", "standing-f-ninth-regarding":"F03 G04", "standing-i-sail-cloth":"F05",
        "standing-m-re-sounding":"E05 F05", "b-continuing-coil":"C01 C03 C04 C05", "a-xt-here-and-four":"A05 G03",
    }
    rows = []
    for entry in entries.splitlines():
        header, path = entry.split("\t")
        if not path.endswith(".svg"):
            continue
        relative = path.removeprefix(ATLAS)
        folder, name = relative.rsplit("/",1)
        fallback, standing = group[folder]
        targets = direct.get(name.removesuffix(".svg"),fallback).split()
        rows.append({"file":path,"blob":header.split()[-1],"originalRevision":historic,
                     "currentPlateIDs":targets,"disposition":standing})
    assert len(rows) == 69
    return rows
