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
        result.append(plate(
            f"B{ordinal+1:02}", card["title"], f"Native ordinal {ordinal} · {card['office']} · A/B · ordinary geometry layer",
            native_panels+display_panels,
            f"HALF from each first distinct path direction. Signed source span {card['span']} · boundary {card['boundary']}. "
            f"Return reference {card['returnTo']}. Source-panel framing and ordinary display framing are shown separately.",
            f"CardMotor.view → CardMotorView.geometry. Native A operation identifiers: {ops}. Exact A/B identities: {facing_titles}.",
            [ARCH+"card_motor.ex#L159-L215", WEB+"components/card_motor_view.ex#L36-L93", card["source"]], False,
        ))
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
