"""Regenerate signed registers and sectional plates from exact published source bytes."""

from hashlib import sha256
import json
from math import dist, isclose
from pathlib import Path
from subprocess import check_output
import sys

HERE = Path(__file__).resolve().parent
ROOT = "docs/engineering/hardening-appliance-hallway/one-appliance"
FIRST = "ce5e719b0712a180efb1b5b84746a8e114675276"
REPLAY = "d078c217ee99fa07b6297bebb619a0ffc851bf74"
ANTECEDENT = "b49ca547a5741a67f084b68fe8ea03a7d0e87a34"
PROVENANCE = {}

sys.dont_write_bytecode = True
sys.path.insert(0, str(HERE.parent / "historical-fitmenting"))
from measure import BLUE, COPPER, GREEN, INK, MUTED, RED, Plate, plane_plot  # noqa: E402


def source(name, revision, path):
    ref = f"{revision}:{path}"
    raw = check_output(["git", "show", ref], cwd=HERE)
    blob = check_output(["git", "rev-parse", ref], cwd=HERE, text=True).strip()
    PROVENANCE[name] = dict(commit=revision, path=path, blob=blob, sha256=sha256(raw).hexdigest())
    return raw


def pair(point):
    x, y, z = point
    return {"A": point, "B": [x + 3, z + 5.02, 0.4 - y]}


def inverse(point):
    x, y, z = point
    return [x - 3, 0.4 - z, y - 5.02]


def publish(plate, name):
    (HERE / name).write_text("\n".join(plate.svg + ["</svg>", ""]), encoding="utf-8")


def pinning_plate(native, register):
    pin = register["XT"]
    p = Plate(
        "XT TO XT · two appointed PINNING occasions",
        "Exact 4402 source sections · separate Groundward, Door and Needle measures",
        height=680,
    )
    p.panel(38, 104, 478, 378, "Seating · Groundward sagittal section")
    p.panel(532, 104, 510, 378, "Confirmed Door · horizontal locality")
    side = plane_plot((163, 391), (2, 1), 90, (-3, 0))
    foot = pin["first"]["axis_foot"]["A"]
    seat = pin["first"]["seat"]["A"]
    lower = pin["first"]["surveyed_lower_opening"]["A"]
    seam = native["sections"]["seam"][0]["A"]
    p.line([side(foot), side(seat)], BLUE, 3)
    p.dot(side(foot), BLUE)
    p.dot(side(seat), BLUE)
    p.dot(side(lower), COPPER, radius=6, hollow=True)
    p.dot(side(seam), GREEN, radius=5, hollow=True)
    p.label(179, 305, "Seat ONE", color=BLUE)
    p.label(178, 413, "Axis foot · Y0", color=BLUE)
    p.label(223, 343, "Surveyed lower-door opening", color=COPPER)
    p.label(356, 177, "S-E-A-M", color=GREEN)
    p.notes(61, 443, ["Seating supplies the occasion for first XT.", "Installed Computer-to-PINNING connection open."])

    plan = plane_plot((633, 367), (0, 2), 97, (3, -3))
    eye = register["tail"]["eye"]["A"]
    point = pin["second"]["confirmed_receiver"]["A"]
    door = pin["second"]["door_threshold"]["A"]
    p.line(map(plan, [eye, point, door]), GREEN, 2.5, dash="5 5", arrow=True)
    for item in [eye, point, door]:
        p.dot(plan(item), GREEN)
    p.label(557, 389, "Seated Eye", color=GREEN)
    p.label(762, 288, "Pocketing [0,0]", color=GREEN)
    p.label(803, 166, "ROOMING/01 Door", color=GREEN)
    p.notes(557, 430, ["Threshold and confirmed Pocketing have distinct addresses.",
                       "Confirmationing holds material TURN 0."])

    p.panel(38, 499, 1004, 141, "Inaugural HALF · signed succession appointed by the Human")
    p.notes(61, 556, ["HALF extent FOR Fashioning TOWARD the S-E-A-M.",
                       "Relative register  0 → −0.125 → −0.250 → −0.375  at qualified TURNs 0–3.",
                       "The −0.125 increment is appointed. Its mounted Needle axis and zero await verification."])
    publish(p, "01-xt-to-xt.svg")


def hamburger_plate(reg):
    p = Plate(
        "Hamburger RE-STEPPING · receiving and Regarding",
        "Separate surveyed sections and appointed course · the same supported Landing remains open",
        height=750,
    )
    p.panel(38, 104, 484, 344, "FOUR Wall → FIFTH Surfacing → NINTH")
    p.panel(538, 104, 504, 344, "V9 · circular reference encounters")
    half_x, half_y, _ = reg["hamburger"]["wall"]["stock"]["half"]
    wall = lambda x, y: (128 + x * 39, 252 - y * 39)
    p.line([wall(x, y) for x, y in [(-half_x, -half_y), (half_x, -half_y),
                                    (half_x, half_y), (-half_x, half_y), (-half_x, -half_y)]],
           BLUE, fill="#e8eff9")
    p.dot((274, 251), GREEN, radius=39, hollow=True)
    p.dot((274, 251), GREEN)
    p.line([(395, 229), (465, 229), (465, 273), (395, 273), (395, 229)],
           COPPER, fill="#f4e5d8")
    p.label(73, 314, "Wall stock", color=BLUE)
    p.label(216, 314, "Native Table", color=GREEN)
    p.label(383, 314, "NINTH Flat", color=COPPER)
    p.notes(59, 365, ["Signed local sections with independent scales.",
                      "Bind Wall, receiver and exact COB Landing first.",
                      "The Human subsequently Regards the acquired record."])

    events = reg["hamburger"]["encounters"]
    plan = plane_plot((793, 265), (0, 2), 66, (3, -3))
    p.line(map(plan, reg["hamburger"]["reference_arc"]), BLUE, 2.5)
    for event, label, location, color in [
        (events[0], "90° · FOUR", (895, 290), GREEN),
        (events[1], "270° · THREE", (562, 299), COPPER),
    ]:
        p.dot(plan(event["point"]), color, radius=5)
        p.label(*location, label, color=color, weight=700)
    p.label(753, 164, "0° · +Z", color=BLUE)
    p.notes(559, 377, ["Recurring FOUR and the signed material join remain open.",
                       "V10 retains 4 / 0 / 4 incident points at one Door."])

    p.panel(38, 465, 1004, 224, "Tail and aperture · keep each source address")
    p.label(61, 523, "INTERIM INTERIM TAIL · invariant YT far Wall reservation", color=BLUE, weight=700)
    p.label(61, 551, "INTERIM TAIL FOUR · the appointed passage THROUGH BY that reservation",
            color=GREEN, weight=700)
    p.notes(61, 586, ["INTERIM FOR STANDING carries the addressed Standing through Regarding TOWARD.",
                      "INTERIM FOR FUTURE FASHIONING supplies the next authored prospect through VOICING BOXING.",
                      "PENDING UN-BUTTONING restores Regard. Closed Pan margin −.15 and held bodily passage persist."])
    publish(p, "02-hamburger-and-tail.svg")


def operation_plate(native):
    p = Plate(
        "Human Operationing · all eight surveyed ROOMINGS",
        "A chart threshold plan · detached regarding and currently confirmed ordinary scope",
        height=710,
    )
    p.panel(38, 106, 534, 526, "ROUNDABOUT Gallery · XZ")
    p.panel(588, 106, 454, 526, "Order of elections and confirmations")
    plan = plane_plot((302, 341), (0, 2), 60, (3, -3))
    for room in native["regarded_rooms"]:
        pos = plan(room["threshold"])
        number = room["id"][-2:]
        color = GREEN if room["pocketings"] else BLUE
        p.dot(pos, color, radius=5, hollow=not room["pocketings"])
        p.label(pos[0] + 9, pos[1] + 5, number, color=color, weight=700)
    center = plan([3, 0, -3])
    p.dot(center, COPPER, radius=6)
    p.label(322, 342, "Central Gallery", color=COPPER)
    p.notes(60, 553, ["01 has two native signed Pocketings.",
                      "02–08 retain their surveyed Door and regardable source.",
                      "Back out into ROUNDABOUT before another entry."])
    labels = [
        ("01", "Presentationing and free PIVOTING", "The entered Regard and authorized source stay addressable."),
        ("02", "Door Selectioning", "Elect a surveyed Door with its signed Bearing."),
        ("03", "Pocketing Selectioning · prospect and LOCK", "Elect the current receiver and a finite local address."),
        ("04", "Confirmationing", "Retain the locative identity at material TURN 0."),
        ("05", "Active Staging EM-PLACEMENTING", "Hold issuing reference. Author and trace through one office."),
        ("06", "Qualified RE-STEP or lawful return", "A qualified issue advances material TURN. Regarding can return."),
    ]
    for i, (idx, title, details) in enumerate(labels):
        y = 183 + i * 68
        p.label(611, y, idx, color=GREEN, weight=700)
        p.label(642, y, title, size=14, weight=700)
        p.label(642, y + 23, details, size=11.5, color=MUTED)
    p.notes(45, 664, ["Ordinary shell admits inaugural directed entry for ROOMING/01 in the current evidenced scope."])
    publish(p, "03-human-operationing.svg")


native = json.loads(source("current native Motor replay", REPLAY, f"{ROOT}/constitutional-motor/native.json"))
prior = json.loads(source("NINTH / FOUR antecedent", ANTECEDENT, f"{ROOT}/historical-fitmenting/ninth-native.json"))
voice = json.loads(source("Human Voicing region correction", "f1e49934fd463447c69378e1d2ec27bd02956a46",
                          f"{ROOT}/central-ray/voicing-regarding.json"))
arc = json.loads(source("v9 reference course", "63f93dff0c37c7924fcc2b0d530af121a9094e75",
                         "docs/architecture/geometry/diagrams/three-four-v9-witness.json"))["three_four"]
charge = source("Human appointment", FIRST, "docs/correspondencing/bill-seventeenth-thirty-third-constitutional-motor.md").decode()
assert "−0.125 per TURN" in charge and "EM-PLACEMENTING" in charge and "INTERIM TAIL FOUR" in charge

inaugural, material, section = (native[key] for key in ("inaugural", "material", "sections"))
eye = voice["landmarks"]["eye"]
mouth = voice["landmarks"]["mouth"]
door, receiver = (inaugural[key] for key in ("door_threshold", "confirmed_receiving_point"))
midpoint = [(a + b) / 2 for a, b in zip(eye["A"], door["A"])]
assert dist(midpoint, receiver["A"]) < 1e-12
readbacks = [door, receiver, inaugural["groundward_axis_foot"], inaugural["cylinder_survey_anchor"]]
readbacks += section["seam"] + [row["thresholdAB"] for row in native["regarded_rooms"]]
inverse_max = max(dist(row["A"], inverse(row["B"])) for row in readbacks)
assert inverse_max < 1e-12
assert material["revision_turns"] == [0, 0, 1] and len(set(material["revision_digests"])) == 3
assert material["qualified_pretend_turns"] == [1, 2] and material["exact_regard_return"]
assert section["six_framing_extent"] == section["six"]["diameter"] == section["six"]["height"] == 6
assert isclose(dist(section["needle_shaft"][0]["A"], section["needle_shaft"][1]["A"]), 0.35)
assert section["pending"]["opened"] is False and section["v10_incident_counts"] == [4, 0, 4]

reg = {
    "sources": PROVENANCE,
    "XT": {
        "first": {"occasion": "Seating", "axis_foot": inaugural["groundward_axis_foot"],
                  "surveyed_lower_opening": inaugural["cylinder_survey_anchor"],
                  "seat": pair(inaugural["seat"]["seat"]),
                  "actual_computer_point": None, "mounted_pinning": None},
        "second": {"occasion": "Confirmed Gallery Door Selectioning",
                   "stage": inaugural["confirmed"], "door_threshold": door,
                   "confirmed_receiver": receiver, "material_turn": 0, "mounted_pinning": None,
                   "receiver_minus_eye_threshold_midpoint": dist(midpoint, receiver["A"])},
        "needle_appointment": {"inaugural_extent": 0.5, "relative_per_material_turn": -0.125,
                               "relative_station_examples": [[turn, turn * -0.125 or 0]
                                                             for turn in range(4)],
                               "mounted_axis": None, "physical_zero": None,
                               "scope": "Relative appointment. No update on TERM, edit, point selection or return."},
        "native_shaft": {"ends": section["needle_shaft"], "length": 0.35},
        "maximum_point_AB_inverse_residual": inverse_max,
    },
    "invariant_SIX": {"framing_extent": section["six_framing_extent"],
                      "cylinder": section["six"], "reliable_SIX_developed": section["reliable_six_developed"]},
    "tail": {"invariant_INTERIM_INTERIM_TAIL": {"office": "YT far Wall reservation", "terminal_pin": None},
             "INTERIM_TAIL_FOUR": {"authorized_directed_relation": "Passing THROUGH BY invariant INTERIM INTERIM TAIL",
                                   "mounted_registration": None},
             "native_file_edge": material["tail_reference"],
             "preceding_material_tail": material["preceding_tail_after_first_turn"],
             "eye": eye, "voicing_boxing_apex": mouth,
             "voicing_region_finite_same_occasion_join": voice["same_occasion_region_receiver"]},
    "hamburger": {"wall": prior["wall"], "table": prior["table"], "ninth": prior["ninth"],
                  "reference_arc": arc["reference_arc"], "encounters": section["v9_encounters"],
                  "v10_incident_counts": section["v10_incident_counts"],
                  "mounted_wall_to_surfacing": None, "acquired_bodily_landing": None,
                  "recurring_FOUR": None, "pending_unbuttoning_opened": section["pending"]["opened"]},
}
(HERE / "signed-registerings.json").write_text(
    json.dumps(reg, indent=2, sort_keys=True, ensure_ascii=False) + "\n", encoding="utf-8"
)
pinning_plate(native, reg)
hamburger_plate(reg)
operation_plate(native)
