"""Reproduce the static NINTH inspectioning. Reads source files and writes local artifacts."""
import hashlib
import json
import runpy
from math import atan2, degrees, dist, hypot
from pathlib import Path

HERE = Path(__file__).resolve().parent
THIRD = HERE.parent
REF = runpy.run_path(str(THIRD / "reference-plates/build.py"))
Plate, WORLD, JOINTS = (REF[key] for key in ("Plate", "WORLD", "JOINTS"))
NATIVE, HELD, TRIAL, STOP, MUTED = (REF[key] for key in ("NATIVE", "HELD", "TRIAL", "STOP", "MUTED"))
bearing, at_z, hits, frame = (REF[key] for key in ("bearing", "at_z", "hits", "frame"))


class StaticPlate(Plate):
    def save(self, name):
        output = HERE / f"{self.letter.lower()}-{name}.svg"
        output.write_text("\n".join(self.parts + ["</g></svg>", ""]))

    def notes(self, x, y, groups, spacing=82):
        for i, (label, lines, color) in enumerate(groups):
            baseline = y + i * spacing
            self.text(x, baseline, label, color, 15, bold=True)
            for j, line in enumerate(lines, 1):
                self.text(x, baseline + j * 19, line, size=13)


def section(a, b):
    delta = [q - p for p, q in zip(a, b)]
    dx, dy, dz = delta
    return {
        "from": a, "toward": b, "delta": delta, "length": dist(a, b),
        "elevation": degrees(atan2(dy, hypot(dx, dz))),
        "azimuthFromPositiveZ": degrees(atan2(dx, dz)) if dx or dz else None,
        "reciprocalDelta": [-v for v in delta],
    }


def geometry():
    table = json.loads((THIRD / "measurements.json").read_text())["table"]
    camera = [table[0], table[1] + 3, table[2]]
    perch = [4.5, 8, 0]
    opening = [4.5, 6.5, 1.5]
    monitor = WORLD["stock"]["cb:monitor"]["bounds"]
    glass = WORLD["stock"]["cb:glass"]["bounds"]
    slate = JOINTS["exchange"]["door"]["origin"]
    slate_back_at_y8 = [3, 8, slate[2] - (8 - slate[1])]
    rear_hit = [3, slate[1] + slate[2] + 6.5, -6.5]
    assert slate_back_at_y8[2] < -6.5
    assert 0 <= rear_hit[1] < 8
    assert camera == [6, 6, -2]
    assert section(perch, opening)["elevation"] == -45
    assert dist(at_z(perch, opening, 1.5), opening) < 1e-12
    assert not hits(perch, opening, monitor)

    target = [6.75, 3.02, -2]
    eyes = [[target[0] - 1.5, 4.02, -2], [target[0] + 1.5, 4.02, -2]]
    receiver_uv = frame([6, 3.02, -2], [[1, 0, 0], [0, 0, -1], [0, 1, 0]], target)
    local_u = receiver_uv["local"][0]
    half = .125
    margin = 1.5 - hypot(local_u + half, half)
    bore_margin = local_u - half - .32
    assert margin > 0 and bore_margin > 0
    assert abs(dist(eyes[0], eyes[1]) - 3) < 1e-12
    assert all(abs(dist(eye, target) - 3.25**.5) < 1e-12 for eye in eyes)
    assert receiver_uv["inverseError"] < 1e-12
    assert all(not hits(eye, target, b) for eye in eyes for b in (monitor, glass))

    holly = json.loads((THIRD / "reference-plates/measurements.json").read_text())["holly"]
    crown, alternate = holly["crown"], holly["alternateMobile"]["origin"]
    assert all(hits(WORLD["eye"], crown, bounds) for bounds in (monitor, glass))
    assert all(not hits(alternate, crown, bounds) for bounds in (monitor, glass))
    material_bridge = section([3, .65, -2.5], [3, 1.65, -1.5])
    axle_pan = JOINTS["axle"]["panOverlap"]
    return {
        "world": WORLD["world"], "nativeSourceCommit": WORLD["world_native_commit"],
        "frozenPose": WORLD["frozen"], "eight": WORLD["eight"], "six": WORLD["six"],
        "table": {"center": table, "top": 3.02, "radius": 1.5, "boreRadius": .32,
                  "tableXHalfMeasures": [1.5, 1.5]},
        "invariantCamera": {"tableRelative": [0, 3, 0], "provisionalWorldMapping": camera,
                            "opticalAxis": None, "mountedSurvey": None},
        "retainedCenters": {"monitor": [3, 2.4, -1], "slate": slate, "eightVolume": [4.5, 4, -2.5],
                            "eyeTWO": WORLD["eye"], "seamZ": -1, "shellDivisionZ": -2.5},
        "perchTrial": {"origin": perch, "opening": opening, "supportedPeepHole": None,
                       "ray": section(perch, opening), "forcedSlateBackAtY8": slate_back_at_y8,
                       "forcedSlateRearIntersection": rear_hit},
        "bearings": {
            "seatToZero": section([3, 1, -3], [3, 0, -2]),
            "lowerUpOut": section([3, 1, -3], [3, 2, -2]),
            "bowString": section([3 + 6 * 2**.5, 0, -3], [4 + 6 * 2**.5, 1, -3]),
            "groundPlanReciprocal": section([1.5, 0, -5.5], [7.5, 0, .5]),
            "priorBridge": material_bridge,
        },
        "materialWitnesses": {
            "longhouseTrialFrame": JOINTS["exchange"]["longhouse"],
            "floorFrame": JOINTS["exchange"]["floor"], "slateFrame": JOINTS["exchange"]["door"],
            "panOverlapThickness": axle_pan[1][1] - axle_pan[0][1],
            "portalSideMargin": JOINTS["axle"]["clearance"],
            "floorGaugeMargins": [JOINTS["exchange"]["gauge"][k]
                                  for k in ("centered_margin", "offset_plus_width_025_margin")],
            "r58BasinContacts": len(JOINTS["mix"]["basinHits"]),
            "inheritedRouteSource": JOINTS["mix"]["course"],
            "inheritedRouteLength": JOINTS["mix"]["trialLength"],
            "inheritedBendMeasuresUnsigned": JOINTS["mix"]["bends"],
            "receiverTrial": {"frame": receiver_uv, "cubicalEdge": .25,
                              "outerRadialMargin": margin, "innerBoreMargin": bore_margin,
                              "separateReciprocalEyes": [bearing(eye, target, target) for eye in eyes],
                              "bothRaysClearMonitorAndGlass": True,
                              "authorizedMount": None},
        },
        "holly": {"id": holly["id"], "revision": holly["revision"], "root": holly["root"], "crown": crown,
                  "seatedProbeHitsGlassAndMonitor": True, "alternateProbeClearsGlassAndMonitor": True,
                  "mobileStandFurnished": None},
    }


CONDITIONS = [
    ("A", "Appointed empty Pocketing", "COB POOFING, qualified RE-STEP", "Pocketing address · empty"),
    ("B", "Appointmenting FROM Groundward", "Select the exact revision from Floor", "Folder File FROM retained"),
    ("C", "LONGHOUSE fashioning", "Hold Time · fashion and stage the selection", "Prospective File File TOWARD"),
    ("D", "Prospective Regarding", "Read 2.716761 developed extents", "Preview · nil receipt"),
    ("E", "Relinquishment and qualified RE-STEP", "Check authority, finite receiver and securing", "REFUSED when receiver absent"),
    ("F", "Acquired OVER ACROSS", "Conditional: accepted receipt and secured move", "Active Gallery released · custody kept"),
    ("G", "Subsequent RE-REGARDING", "Recover same FROM and TOWARD by identity", "Replay accepted record or retained refusal"),
]


def computing():
    path = THIRD.parent / "continuity.json"
    before = path.read_bytes()
    data = json.loads(before)
    first, second = [turn["addresses"] for turn in data["turns"]]
    assert first[1] == second[0]
    value = sum(b - a for a, b in (first, second))
    assert abs(value - (second[-1] - first[0])) < 1e-12
    assert before == path.read_bytes()
    registration = {
        "sourceRevision": hashlib.sha256(before).hexdigest(),
        "referencePlane": "PRETEND/NINTH-reference",
        "wedging": "PRETEND/continuity-wedging",
        "pocketing": "PRETEND/continuity-pocketing",
    }
    return {
        "groundwardResource": str(path.relative_to(THIRD.parents[4])),
        "sha256": hashlib.sha256(before).hexdigest(),
        "retainedFrom": data["FROM"], "intervals": [first, second],
        "preview": {"developedExtents": value, "receipt": None, "acquiredChange": 0},
        "retainedRegistration": registration,
        "conditions": [
            {"condition": key, "title": title, "act": act, "readback": readback,
             "registration": registration, "conditional": key == "F", "receipt": None}
            for key, title, act, readback in CONDITIONS
        ],
        "cancellation": {"previewReleased": True, "acquiredChange": 0, "receipt": None},
        "refusalAfterPreview": {"receiverFurnished": False, "receipt": None, "acquiredChange": 0},
        "successDisposition": "CONDITIONAL, not performed",
    }


def plate_a(d):
    p = StaticPlate("A", "NINTH, the perch and the camera offices",
                    "World YZ section · distinct centers · section suppresses transverse X")
    p.panel(40, 130, 579, 485, "World section · +Z right and +Y up")
    p.panel(635, 130, 445, 485, "Reference offices and the negative control")
    def q(point):
        return (95 + 50 * (point[2] + 6.5), 575 - 50 * point[1])
    p.shape(q, [[0,0,-6.5],[0,0,1.5],[0,8,1.5],[0,8,-6.5]], MUTED)
    p.line([q([0, y, -1]) for y in (1.5, 3.3)], NATIVE, width=5)
    p.line([q([0, y, -2.5]) for y in (0, 8)], HELD, dash=True)
    p.line([q([0, y, -1]) for y in (0, 8)], MUTED, dash=True, width=1)
    perch = d["perchTrial"]
    p.line([q(perch[k]) for k in ("origin", "opening")], TRIAL, arrow=True, width=3)
    p.line([q(perch["forcedSlateRearIntersection"]), q(d["retainedCenters"]["slate"])], STOP, dash=True)
    camera, table = d["invariantCamera"]["provisionalWorldMapping"], d["table"]["center"]
    p.line([q(camera), q(table)], HELD, dash=True)
    for point, label, color, dx, dy in [
        (perch["origin"], "NINTH trial", TRIAL, -31, -11),
        (perch["opening"], "EIGHT opening trial", TRIAL, -129, 22),
        (camera, "Camera locality", HELD, -103, -8),
        (table, "Table", NATIVE, -42, 16),
        (d["retainedCenters"]["eightVolume"], "EIGHT volume center", NATIVE, -141, -7),
        (WORLD["eye"], "Eye TWO", NATIVE, -67, 16),
    ]:
        x, y = q(point)
        p.dot((x,y), color, 5)
        p.text(x+dx,y+dy,label,color,13)
    p.notes(655, 195, [
        ("Actual Computering and SEAM", ("HERE Square retains the embodied reference.", "Solid green = finite native monitor at z = −1."), NATIVE),
        ("NINTH → opening", ("(4.5, 8, 0) → (4.5, 6.5, 1.5) · trial −45°.", "Red contrast: forcing the ray to the old Slate", "crosses the rear wall below y = 8."), TRIAL),
        ("Invariant camera", ("Table-relative (0, +3, 0) is Human-appointed.", "Blue vertical relationship describes locality.", "Optical axis and Crossing registration stay open."), HELD),
        ("Mobile camera FOR ROUNDABOUT", ("Regard FROM a furnished, addressed Stand.", "Holly Tree stock hit/miss controls remain."), NATIVE),
    ], spacing=94)
    p.footer("The proposed upper opening and perch are distinct from the native Slate and the volumetric center.",
             "The Regarding ray follows the Eye. A change of Regarding leaves invariant camera locality and acquired material fixed.")
    p.save("perch-and-cameras")


def plate_b():
    p = StaticPlate("B", "Inherited UPSTANDING and OUTSTANDING",
                    "Same local equal-component measure · different origins, axes and constitutional offices")
    p.panel(40,130,493,482,"Signed side comparisons · relative +Z and +Y")
    p.panel(550,130,530,482,"Historical witnesses and measured offices")
    for x,y,title,sign,color in [(105,301,"Lower Traversaling",1,NATIVE),(105,443,"NINTH Regarding",-1,TRIAL)]:
        p.line([(x,y),(x+88,y),(x+88,y-sign*88)],MUTED,dash=True)
        p.line([(x,y),(x+88,y-sign*88)],color,width=3,arrow=True)
        p.dot((x,y),color,5)
        p.text(x+102,y-sign*43,"+45° UP / OUT" if sign > 0 else "−45° DOWN / toward opening",color,14)
        p.text(x,y+25 if sign > 0 else y-15,title,color,14,bold=True)
    p.text(98,572,"Illustrated components share a local chart, not a hinge.",TRIAL,13)
    p.notes(571,196,[
        ("Hamster Wheel",("Giraffe Movement 16: Craft within Wheel, post through.", "Furnished Wheel UP is distinct from the turning helix."),NATIVE),
        ("ROUNDABOUT",("Inherited return and repeatable Regarding keep custody.", "A traversable occupied passage has separate conditions."),NATIVE),
        ("ONE-AND-A-HALF + ONE-AND-A-HALF",("Table transverse and plane-depth witnesses use distinct axes.", "Retain signed reciprocal readback around a fixed subject."),HELD),
        ("Reciprocal controls",("SIX XZ diagonal: +45° azimuth, zero elevation.", "Bowstring XY +45° rise is transverse to the YZ trial."),STOP),
    ],spacing=94)
    p.footer("References: GIRAFFE Video One lines 7760–7892, R05 and R30, and Nine Tunneling and Spiraling.",
             "NINTH supplies already-furnished UPSTANDING for Regarding. Traversaling and Stringing accounts remain held during a view change.")
    p.save("inherited-bearingings")


def plate_c():
    p = StaticPlate("C", "Three Presentationing offices at one SEAM",
                    "Shared source and current disposition allow related readbacks on one or more surfaces")
    p.panel(40,130,1040,481,"Relationing between the Presentationings and the Diorama")
    p.notes(75,212,[
        ("Upper · Bug-Eyed Regarding aperture",
         ("Regard the addressed Pocketing within EIGHT.", "Distinguish prospective results from acquired material.", "Prior Slate chart center (3, 2.4, −1.035)."),HELD),
        ("Middle · LONGHOUSE Gallery Wall",
         ("Hold Time and fashion FROM the retained source.", "The Wall affords STAGING FOR STANDING.", "LONGHOUSE trial (3, 3.618, −.682)."),TRIAL),
        ("Lower · Groundward Flat Presentationing",
         ("Gallery Floor and Folder File retain the source FROM.", "Look THROUGH the Gallery Door for the authorized revision.", "Floor trial origin (3.85, −.32, −2.60)."),NATIVE),
    ],spacing=130)
    p.line([(632,494),(798,328)],TRIAL,arrow=True,width=4)
    p.text(648,523,"45° OUTWARD passage in the flat chart",TRIAL,15,bold=True)
    p.line([(590,247),(1035,247)],HELD,dash=True)
    p.text(650,216,"Upper aperture · Regarding follows the Eye",HELD,14)
    p.text(813,324,"TOWARD UPSTANDING",TRIAL,14)
    p.text(810,346,"FOR Upstaging",TRIAL,13)
    p.text(640,550,"Available even when no material is held.",size=13)
    p.footer("The diagonal arrow represents a passaging office. Its World trajectory requires a signed, supported route.",
             "Keep the Lower Door, Floor, folding bridge, Staging Door, Mixing Region and Wall separately addressed.")
    p.save("three-presentationings")


def plate_d():
    p = StaticPlate("D", "TOWARD the reciprocal Table Standing",
                    "Ordered architectural witnesses and a separately signed Table receiver trial")
    p.panel(40,130,490,481,"Source and passaging order under Inspectioning")
    p.panel(546,130,534,481,"Table plan · proposed transverse registration")
    p.notes(60,197,[
        ("HERE Square · Floor source · Exchange",
         ("Folder File FROM → appointed WEDGING → held fashioning.", "Gallery Door affords Regarding TOWARD the Floor."),NATIVE),
        ("Mixing Region · TWO TOWARD THREE",
         ("ONWARD and UPSTANDING bends need finite joins.", "R58 /62–/63, square axle, Cushion and pan stay distinct."),TRIAL),
        ("Staging Door · LONGHOUSE · folding bridge",
         ("UPSTANDING involves the 45° OUTWARD passage.", "The separate Collar and Cloth keep staging and acquisition."),TRIAL),
        ("REFUSED · retained solid pan",
         ("The .25 CUBICAL overlaps native pan by .025 in Y.", "The .30 isolated portal affords .025 per-side margin."),STOP),
    ],spacing=96)
    cx,cy,r=810,365,119
    for radius,color in [(r,NATIVE),(.32*r/1.5,MUTED)]:
        p.parts.append(f'<circle cx="{cx}" cy="{cy}" r="{radius}" fill="none" stroke="{color}" stroke-width="2"/>')
    p.line([(cx-r,cy),(cx+r,cy)],HELD,dash=True)
    tx = cx + .75*r/1.5
    h = .125*r/1.5
    p.line([(tx-h,cy-h),(tx+h,cy-h),(tx+h,cy+h),(tx-h,cy+h),(tx-h,cy-h)],TRIAL,fill="#f3c984")
    p.line([(cx-r-72,cy+53),(tx,cy+12)],HELD,arrow=True)
    p.line([(cx+r+67,cy+53),(tx,cy+12)],HELD,arrow=True)
    p.text(cx-r,cy-r-14,"FOR HERE trial",HELD,13)
    p.text(cx+r,cy-r-14,"OVER ACROSS trial",TRIAL,13,align="end")
    p.text(cx,534,"One retained receiver · two bearings",HELD,15,bold=True,align="middle")
    p.text(cx,562,".25 footprint · +.75 in trial Table U",TRIAL,13,align="middle")
    p.footer("Dashed line is the transverse Table chart. Sightlines are projected schematically below it so both remain legible.",
             "The Table test verifies a footprint only. Actual swept clearance, registration of the reciprocal side and a secured receipt remain YELLOW.")
    p.save("reciprocal-table")


def plate_e():
    p = StaticPlate("E", "ONE Computering Relationing through seven conditions",
                    "Static arithmetic witness · one source revision, one reference plane and separate custody")
    p.panel(40,130,1040,489,"GROUNDWARD SOURCE  ·  NINTH REFERENCE  ·  AUTHORED FILE FILE")
    for i,(key,title,act,readback) in enumerate(CONDITIONS):
        y=192+i*57
        color=STOP if key == "E" else HELD if key in "DFG" else NATIVE
        if i:
            p.line([(60,y-25),(1057,y-25)],MUTED,width=.65)
        p.text(64,y,key,color,16,bold=True)
        p.text(99,y,title,color,14,bold=True)
        p.text(485,y,act,size=14)
        p.text(485,y+20,readback,color,13)
    p.footer("Cancellation releases the held proposal, leaving source and prior acquired history in place. Changed path or camera is no acquired event.",
             "REFUSED branch: the prospective result reads correctly and the receiver is absent. Actual acquisition remains unperformed.")
    p.save("one-computering-relationing")


def main():
    data = geometry()
    data["computering"] = computing()
    plate_a(data)
    plate_b()
    plate_c()
    plate_d()
    plate_e()
    (HERE / "measurements.json").write_text(json.dumps(data, indent=2) + "\n")


if __name__ == "__main__":
    main()
