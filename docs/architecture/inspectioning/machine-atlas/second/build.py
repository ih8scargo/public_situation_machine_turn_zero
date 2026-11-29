"""Build the second Atlas using frozen World, signed comparisons and custody fixtures."""
import json
import math
from hashlib import sha256
from html import escape
from pathlib import Path
import runpy

HERE = Path(__file__).resolve().parent
FIRST = HERE.parent
INSPECTION = FIRST.parent
BASELINE = "2986dda88f6e4d8f9dcc9813e731b5d9597e2a56"
IMPLEMENTATION = "b5e99618147c71a437fce2957f662bbf31bdd34d"
first = runpy.run_path(str(FIRST / "build.py"))
line, dot, label, box, frame = (first[key] for key in ("points_line", "dot", "label", "box", "frame"))
ROLES = [("H", "Human", "#1369a1"), ("T", "Terrestrial Computer", "#874176"),
         ("D", "Doll", "#337057"), ("C", "COB", "#a14831"), ("M", "Machine", "#364857")]


def read_json(path):
    return json.loads(path.read_text())


def entries(filename, prefix):
    selected = []
    for raw in (HERE / filename).read_text().splitlines():
        if raw.startswith("| " + prefix) and raw[3:5].isdigit():
            selected.append([cell.strip() for cell in raw.strip("|").split("|")])
    return selected


def add(a, b):
    return [x + y for x, y in zip(a, b)]


def scale(vector, factor):
    return [x * factor for x in vector]


def delta(a, b):
    return add(b, scale(a, -1))


def outlined(bounds, project, office="native"):
    low, high = bounds
    points = [[x, y, z] for x in (low[0], high[0]) for y in (low[1], high[1]) for z in (low[2], high[2])]
    return "".join(line([project(a), project(b)], office) for i, a in enumerate(points)
                   for b in points[i + 1:] if sum(x != y for x, y in zip(a, b)) == 1)


def anchors(points, project, work="native"):
    return "".join(dot(project(point), text, work, dx, dy) for point, text, dx, dy in points)


def bands(captions):
    result = ""
    for i, (title, explanation) in enumerate(captions):
        x = 37 + 278 * (i % 3)
        y = 114 + 124 * (i // 3)
        result += box(x, y, title, explanation, "proposal" if y > 114 else "native", 259)
    return result


def diagram(w, stage, mix, turns):
    plates = []

    def put(file, title, sub, body, footer):
        legend = "".join(label(32 + x, 362, mark + " " + role, 11, color, 700)
                         for x, (mark, role, color) in zip([0, 98, 268, 346, 425], ROLES))
        svg = frame(len(plates) + 1, title, sub, body + legend, footer)
        (HERE / "plates" / (file + ".svg")).write_text(svg)
        plates.append((file, title))

    seat = stage["standing"]["seat"]
    table = stage["standing"]["table"]
    eye = w["eye"]
    zero, root, _ = w["fixed"]["zero_one"]
    r = w["rail"]
    post = w["fixed"]["post"]
    hinge = w["shared_edge"]
    ref = mix["seventh_sixth"]

    overview = lambda p: (116 + 36*p[0] + 15*p[2], 282 - 19*p[1] - 9*p[2])
    body = outlined(w["eight"], overview, "reference") + outlined(w["six"], overview)
    body += outlined(w["stock"]["cb:seat"]["bounds"], overview)
    body += outlined(w["stock"]["cb:monitor"]["bounds"], overview)
    body += line(list(map(overview, post)))
    body += anchors([(eye, "H · Eye at TWO", 9, -14), (zero, "M · ZERO", 10, 17), (table, "H · work UPON THREE", 10, -11),
                     (r[0]["point"], "C · /000", 9, 19)], overview)
    body += box(515, 113, "AT REST geometry", ["EIGHT 8 × 8 × 8 · SIX 6 × 6 × 6", "T · monitor readback. M · SEVEN registration.", "D · stitching support and mount pending."], width=330)
    body += box(515, 233, "Deformationing", ["Human authors. The Machine registers.", "View, pose and physical displacement", "have independent source witnesses."], "proposal", 330)
    put("a1-at-rest", "A · The Machine AT REST", "World orthographic overview and five roles. No NINE mounting is plotted.", body, "Exact frozen pose and original World digests remain in Atlas I · volume outlines show chart bounds")

    yz = lambda p: (62 + 62*(p[2]+5.5), 307 - 26*p[1])
    body = outlined(w["six"], yz) + outlined(w["stock"]["cb:seat"]["bounds"], yz)
    body += outlined(w["stock"]["cb:glass"]["bounds"], yz)
    body += line([yz(eye), yz(w["gallery"][1]["origin"])])
    body += line([yz(eye), yz(seat), yz(root)], "reference")
    body += anchors([(eye, "Eye at TWO", -80, -10), (seat, "Seat-level LOCK", 13, 12),
                     (root, "Ground", -51, 19), (w["gallery"][1]["origin"], "Slate", 10, -10)], yz)
    body += box(475, 116, "Reading from the +Z face INWARD", ["Signed viewing reference −Z.", "Native Eye ray toward Slate is independent.", "Seat ONE / eye TWO / Pan and Ground."], width=371)
    body += box(475, 237, "Separate receiver", ["Needle has a finitude and a signed profile.", "Body Eye and Mouth mounts remain YELLOW."], "proposal", 371)
    put("a2-six-inward", "A · FROM SIX INWARD", "Signed YZ section through fixed references and finite stock. +Z is drawn right.", body, "Compare native inward look with the −Y GROUNDWARD reference · eye ray is a separate line")

    side = lambda p: (60 + 49*(p[0]-.5), 327 - 29*p[1])
    body = outlined(w["eight"], side, "reference") + outlined(w["six"], side)
    body += line([side(p) for p in w["seventh"][0]["points"]])
    body += line([side(add(p, [0, dy, 0])) for p, dy in zip(w["seventh"][0]["points"], ref["end_fixed_lift"])], "proposal")
    body += line([side(p) for p in w["seventh"][1]["points"]])
    body += dot(side(ref["anchor"]), "Common /28",  dx=18, dy=-19)
    body += box(506, 115, "SEVEN between SIX and EIGHT", ["Native /24→28→32", "End-fixed Y lift ≤ .05 · /28 unchanged", "1.019378 → 1.025480 developed extent"], width=338)
    body += box(506, 236, "Signed boundary trial", [".070 detached passes, .040 refuses", "Reverse signed incidence refuses"], "proposal", 338)
    put("a3-six-outward", "A · FROM SIX OUTWARD", "World XY and actual end-fixed SEVENTH comparison. 3D lengths read separately.", body, "EIGHTH source normals are pipe-local · retain fixed SIX, inherited stock and YELLOW occupied gate")

    body = bands([("NINE · before FROM WITHIN", ["INNER FACE stands.", "OUTER FACE absent."]),
                  ("NINE · FROM WITHIN", ["Human regards through Ball.", "OUTER FACE now appointed by condition."]),
                  ("Eyes OVER ACROSS SEAM", ["Pair Eye rays to one source.", "Opposed read preserves material."]),
                  ("Observationing Annex", ["Perch and cast toward COB.", "Before Mouthing of Harbor."]),
                  ("YT TOWARD YT", ["Favored toward Snail House opening.", "Physical receiving relation YELLOW."]),
                  ("Tuple Table T0–T6", ["THERE may stand WITHIN HERE.", "Return into retained receiving locality."])])
    put("a4-nine", "A · NINE and WITHIN HERE", "Appointment diagram. Face geometry and field alignment are outstanding.", body, "Each division has an interface · INNER and conditional OUTER carry differentiated architectural offices")

    rp = lambda p: (87+230*(p[0]-3), 266 - 87*(p[2]+2.62))
    body = line([rp(k["point"]) for k in r[:14]])
    body += line([rp(k["point"]) for k in r[13:]], "proposal")
    body += anchors([(r[i]["point"], f"/{i:03d}", -14, -12 if i != 13 else 19) for i in (0, 10, 13, 40)], rp)
    body += box(41, 113, "Bearing and local receiver", ["P12 ALONG THROUGH · L05", "P20/P21 receiving TOWARD WITHIN", "P10 clearance at SEVEN/EIGHT · L06"], width=302)
    body += box(500, 223, "JANUSITE proposal", ["Native /28 ring and R58 cell 62", "need distinct fitted apertures.", "Keep reserved omissions visible."], "proposal", 341)
    put("b1-bearings", "B · Prepositionings, Segmentationings and JANUSITE", "World XZ RAIL readout. Proposed piping follows source bearings and held fits.", body, "Use coupled Prepositioning and Segmentationing tables for exact address, appointment and reciprocal")

    body = line([(58, 252), (456, 252)])
    body += dot((58, 252), "−½ extent", dx=1, dy=22) + dot((257, 252), "Differentiating moment", "proposal", -65, 23)
    body += dot((456, 252), "+½ extent", dx=-50, dy=22)
    body += line([(166, 170), (256, 113), (397, 177)], "proposal")
    body += line([(257, 252), (256, 113)], "proposal")
    body += label(89, 154, "Head UP", 12) + label(337, 161, "Trailing toe · held open", 12)
    body += line([(397, 177), (346, 228)], "proposal")
    body += label(364, 220, "45° DOWN candidate", 11)
    body += box(492, 116, "Two Human pieces", ["Hold → appoint Tail → relinquish", "Closure evidence still required.", "Bottom line relates through ZEROETH."], width=349)
    body += box(492, 232, "One recorded COB office", ["Lettering cages → XT TOWARD YT", "→ YT TOWARD YT → Pocketing."], "proposal", 349)
    put("c1-not-time", "C · NOT-TIME, Bowstring and Time", "Detached half-extent comparison, centered on a differentiating moment.", body, "One half-extent either side, not elapsed/time samples · central reference and moving Toe retain separate identities")

    body = bands([("Opening seam", ["s = 0.000000000", "Head, held source, retained FROM."]),
                  ("TURN 1 terminal", [f"s = {turns['reverse'][1]:.9f}", "First bounded Footing witness."]),
                  ("TURN 2 terminal", [f"s = {turns['reverse'][0]:.9f}", "Second bounded Footing witness."]),
                  ("Framing and closure", ["Negative receiver refuses.", "Keep earlier File File readable."]),
                  ("COB operation", ["OUT-Read BY WAY OF RE-ZIPPERING.", "Separate receipt and exact source."]),
                  ("Reciprocal Regarding", ["Same arc and material.", "Picture order is record order."])])
    put("c2-framing", "C · Successive COB Framing witnesses", "Read existing discrete spatial records. No elapsed computational measure is used.", body, "Bounded fixture lineage · the Figure or framing controls do not authorize new Human TURNs")

    body = bands([("Seat and Landinging", ["Keep Seat ONE, Pan and Ground.", "STANDING UP SEATED UPON."]),
                  ("Regarding → Pointing", ["Regarding Stick remains available.", "Separate Needle and Doll labor."]),
                  ("Chain and retained line", ["RAIL start→admitted COB /013.", "Globular letters and bilateral String."]),
                  ("Cushion at rest → TURNs", ["Keep supported extent fixed.", "Read material A then A plus B."]),
                  ("Rugging and Pocketing", ["Pocketing material → Sail Cloth.", "Keep distinct Rugging material."]),
                  ("Tour", ["Grand Opening and read-only NAV.", "Return toward and into WITHIN."])])
    put("d1-seat", "D · Traversaling Seat and Toy Box", "Relational section. Compare the complete 75-entry antecedent inventory in the register.", body, "Actual Pan fit differs from proposed Cushion/chain mount · A and B are symbolic, no quantitative material law")

    body = ""
    for i, (title, labels) in enumerate([
        ("AT REST", []),
        ("First TURN", ["String A"]),
        ("Second TURN", ["String A", "String B"]),
    ]):
        x = 47 + 277*i
        body += label(x, 145, title, 14, weight=700)
        body += line([(x,170),(x+240,170),(x+240,269),(x,269),(x,170)], "proposal")
        body += line([(x,270),(x+240,270)])
        body += label(x+7, 293, "Native Pan support reference", 11)
        for j, text in enumerate(labels):
            y = 197+28*j
            body += line([(x+17,y+13),(x+80,y),(x+164,y+18),(x+219,y)], "proposal")
            body += label(x+82,y-3,text,10)
    put("d2-cushion", "D · Cushion, chain and retained extent", "Same proposed Cushion bounds in all three views. Native Pan support supplies the survey reference.", body,
        "A/B are symbolic indexed Strings · scan actual chain and Tunnel through one common fitted section")

    gallery = lambda p: (205 + 73*(p[2]+1), 298 - 45*p[1])
    body = line([gallery(w["gallery"][0]["origin"]), gallery(w["gallery"][1]["origin"])], "proposal")
    body += line([gallery(x) for x in hinge["points"]])
    body += anchors([(w["gallery"][0]["origin"], "Gallery Floor", -35, 20),
                     (w["gallery"][1]["origin"], "Door / Slate", -45, 22),
                     (w["gallery"][3]["origin"], "Longhouse candidate", 20, -9)], gallery)
    body += box(499, 114, "Projectioning Staging", ["UP FROM UNDER Seat → CUBICAL cages", "→ PITTONING at +45° → LONGHOUSE.", "Course mount and ray-to-bar fit YELLOW."], "proposal", 348)
    body += box(499, 233, "Harbor and the Annex", ["YT TOWARD YT, Annex precedes inlet.", "Reciprocal Regarding preserves material."], "proposal", 348)
    put("e1-gallery", "E · Galleries, Fountaining and Harbor", "World YZ registered points. Connector from Floor to Door is a candidate, not a surveyed sweep.", body, "Same-R and 25-letter studies provide narrower source witnesses · the Net, Mouth and Porch faces await survey")

    letters = w["bunting"]["stations"]
    xy = lambda p: (63 + 41*p[0], 302 - 24*p[1])
    body = line([xy(k["point"]) for k in letters])
    body += "".join(label(*add(xy(k["point"]), [-3, -10 if k["index"] % 2 else 15]), k["letter"], 11)
                    for k in letters)
    body += dot(xy(letters[12]["point"]), "U13", dx=-30, dy=-23)
    body += dot(xy(letters[17]["point"]), "N18", dx=-17, dy=28)
    body += box(163, 120, "One retained source, several Regardings",
                ["THE 3 · PUBLIC 6 · SITUATION 9 · MACHINE 7",
                 "Station index and length have distinct offices."], width=372)
    put("e2-letters", "E · Procession and existing 25-letter reference", "Exact STEELING chart point positions. Transitional lines join ordered stations.", body, "Source lettering ancestry · Flat, mobile and prospectively globular views use the same point IDs")

    body = bands([("Flat · same source", ["Slate typing and opening chart.", "Lens and viewport are read stations."]),
                  ("Mobile · Pretendinging", ["Sweep UP OVER then DOWN TOWARD.", "Sample at the Seat-level LOCK."]),
                  ("Prospective globular", ["Same letters and origin mapping.", "Survey Eye and Mouth separately."]),
                  ("Stage reversal", ["Square below ↔ square above.", "Retain hinge and inverse witness."]),
                  ("ZERO · Wheel · Seal", ["ZERO fixed, Wheel comparison UP.", "Swing DOWN UNDER stays YELLOW."]),
                  ("Conjoint advancement", ["Example 1.5 toward Table.", "Same Seat/Table separation √14."])])
    put("f1-presentation", "F · RE-Surfacing and Presentationing", "The three readings share stock and addresses. Atlas controls are detached witnesses.", body, "No hardware, gesture threshold, new source or removed obstruction is assumed in these comparisons")

    before = lambda p: (88 + 160*p[0], 260-122*p[1]-83*p[2])
    after = lambda p: (553 + 160*p[0], 138+122*p[1]+83*p[2])
    source = stage["fold"][-1]
    points = [source["hinge"][0],source["tip"],source["hinge"][1],source["hinge"][0]]
    body = line(list(map(before, points))) + line(list(map(after, points)), "proposal")
    body += label(65, 117, "Current fold witness", 14, weight=700)
    body += label(539, 116, "Reciprocal posture comparison", 14, weight=700)
    body += line([(48,282),(331,282)], "reference") + line([(513,123),(820,123)], "reference")
    body += label(69, 307, "Square below · source retained", 12)
    body += label(548, 298, "Square above · reserve upper Flat", 12)
    body += label(330, 211, "Same draw-space hinge", 12)
    put("f2-stage", "F · Reversible Situationing Stage", "Existing signed fold plotted with a separate reciprocal Presentationing comparison.", body,
        "Right panel reverses the plotted vertical sign only · actual pivot, body sweep and upper Flat fit await survey")

    body = bands([("Fresh", ["Folder File WEDGING sets a new inlet.", "File File has its own source."]),
                  ("Antecedent", ["Sandwich Shoppe records retain IDs.", "New fashioning has a separate TURN."]),
                  ("Rigid pointer", ["Index points TO retained length.", "File File → Segmentationing / opening."]),
                  ("ABOVE and BELOW", ["Local reference offsets.", "Separate UP/DOWN operationings."]),
                  ("QUESTIONING-MENTING", ["Compare two eligible alternatives.", "Human appoints the intended office."]),
                  ("RE-READ and secure", ["RE-REGARD keeps prior Standing.", "New work has separate securing."])])
    put("g1-computering", "G · Ordinary Computering", "Ordinary Presentationing offers the road; detailed source/index remains available separately.", body, "Permissions → available operations → OUT-Reading-Menting → appointment → execution → material receipt")
    return plates


def calculations(w, stage, mix, turns):
    seat = stage["standing"]["seat"]
    table = stage["standing"]["table"]
    span = delta(seat, table)
    length = math.dist(seat, table)
    translation = scale(span, 1.5 / length)
    shifted = [add(p, translation) for p in (seat, table)]
    rail = w["rail"][:14]
    gate = mix["seventh_sixth"]
    native = w["seventh"][0]["points"]
    shifted_lane = [add(p, [0, dy, 0]) for p, dy in zip(native, gate["end_fixed_lift"])]
    assert native[0] == shifted_lane[0] and native[-1] == shifted_lane[-1]
    assert math.isclose(sum(math.dist(a, b) for a, b in zip(shifted_lane, shifted_lane[1:])), gate["selected_length"])
    assert all(min(g["margins"]) > 0 for g in gate["gates"])
    assert all(min(g["margins"]) < 0 for g in gate["narrow_gates"])
    assert all(value < 0 for value in gate["reversed_incidence"])
    assert math.isclose(math.dist(*shifted), length) and math.isclose(math.dist(seat, shifted[0]), 1.5)
    assert len(w["facets"]) == 32
    ancestor = INSPECTION / "convergence/witness.json"
    convergence = read_json(ancestor)["geometry"]
    root = w["fixed"]["zero_one"][1]
    assert convergence["post_foot"] == root
    half = [[root[0] + x, root[1], root[2]] for x in (-.5, 0, .5)]
    angle = math.pi/4
    closure = [0, -math.sin(angle), math.cos(angle)]
    assert math.isclose(math.dist(half[0], half[1]), .5)
    assert math.isclose(math.dist(half[1], half[2]), .5)
    assert math.isclose(math.hypot(*closure), 1) and closure[1] < 0
    return {
        "baseline": BASELINE, "implementation": IMPLEMENTATION, "world": w["world"],
        "six": w["rigid_six"], "pose": w["frozen"],
        "inputDigests": {path.name: sha256(path.read_bytes()).hexdigest() for path in [
            FIRST / "source-world.json", FIRST / "continuity.json",
            INSPECTION / "stage-apron-rooming-witness.json", INSPECTION / "mixing-chamber-witness.json", ancestor]},
        "seat": seat, "table": table, "eye": w["eye"], "zero": w["fixed"]["zero_one"][0],
        "plateEvidence": {"native": native, "selected": shifted_lane, "gate": gate},
        "illustrativeConjointAdvance": {"displacement": translation, "developedRigidTranslation": 1.5,
            "retainedSeparation": length, "projectedXZDisplacement": math.hypot(translation[0], translation[2]),
            "projectedYZDisplacement": math.hypot(translation[1], translation[2]), "newReferences": shifted},
        "notTimeComparison": {"extents": [-.5, 0, .5], "elapsedTime": None, "closureDegrees": 45,
            "registeredAncestry": {key: convergence[key] for key in
                ("post_foot", "bowstring_out", "bowstring_up_out", "head", "tail")},
            "candidateHalfExtentWorld": half,
            "unitTailComparison": {"before": [0, 0, 1], "axis": [1, 0, 0],
                "downward": closure, "opposed": [0, -closure[1], closure[2]]},
            "sourceRoute": "Placement and Tail pivot unregistered to ZEROETH and NINE. Detached comparisons."},
        "railSource": w["rail_source"], "rail": rail, "railTrace": w["rail"][:11],
        "letters": w["bunting"]["stations"], "letterSource": w["bunting"]["source"],
        "fold": stage["fold"], "framing": stage["framing"], "pointing": mix["collar"]["pointing_trial"],
        "gallery": w["gallery"], "continuity": {"FROM": turns["FROM"], "reverse": turns["reverse"],
            "turns": [turn["id"] for turn in turns["turns"]], "material": turns["turns"][0]["material"]},
    }


def main():
    w = read_json(FIRST / "source-world.json")
    stage = read_json(INSPECTION / "stage-apron-rooming-witness.json")
    mix = read_json(INSPECTION / "mixing-chamber-witness.json")
    turns = read_json(FIRST / "continuity.json")
    assert w["world"] == stage["worldDigest"] == mix["native_world_digest"]
    assert w["frozen"] == stage["frozenPoseDigest"] and w["rigid_six"] == mix["rigid_six"]
    assert turns["sameOpeningFrom"]
    (HERE / "plates").mkdir(exist_ok=True)
    measures = calculations(w, stage, mix, turns)
    (HERE / "measurements.json").write_text(json.dumps(measures, indent=2, ensure_ascii=False) + "\n")
    plates = diagram(w, stage, mix, turns)
    evidence = {**measures, "prepositions": entries("prepositionings.md", "P"),
                "segments": entries("segmentationings.md", "S"), "witnesses": entries("interactions.md", "W")}
    segment_ids = {int(row[0][1:]) for row in evidence["segments"]}
    assert len(segment_ids) == 9
    assert {int(n) for row in evidence["prepositions"] for n in row[2].split(",")} == segment_ids
    options = "".join(f'<option value="plates/{name}.svg">{escape(title)}</option>' for name, title in plates)
    template = (HERE / "viewer.in.html").read_text()
    data = json.dumps(evidence, ensure_ascii=False, separators=(",", ":")).replace("<", "\\u003c")
    (HERE / "viewer.html").write_text(template.replace("@@OPTIONS@@", options).replace("@@DATA@@", data))


if __name__ == "__main__":
    main()
