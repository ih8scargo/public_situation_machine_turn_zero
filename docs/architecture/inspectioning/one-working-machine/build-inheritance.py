"""Inventory the published architectural Atlas, its prior checkpoints, and I25."""

import json
import subprocess
from pathlib import Path

ATLAS = Path(__file__).resolve().parent
ROOT = ATLAS.parents[3]
BASELINE = "d6a3246847829635923ca05b5c81b0a37fdab11a"
I25 = "docs/architecture/inspectioning/machine-atlas/second/inscriptionings.md"
HALL = "docs/architecture/inspectioning"
GEOMETRY = "docs/architecture/geometry"
TOY = "giraffe/toykitassemblementing"
REVISIONS = [
    ["First Atlas", "2986dda88f6e4d8f9dcc9813e731b5d9597e2a56"],
    ["Second Atlas", "ce777e9e505901588d2b42b25424d58fc5859e38"],
    ["Third Atlas", "eab9ac18c565112252dd8808f3a69eb2a38b7908"],
    ["Third RE-Inspectioning", "c1c745c81953b912f3b8ec1e218be31b771bb17b"],
    ["Unsealed joints", "bd06ad443a9fdb0d691d961a196cf51c1a692094"],
    ["Standing joints", "9c15892d6a9cd0863ca1ab5e1c0dc5ce77d267ae"],
    ["Reciprocal offices", "f7f92af14503f040576e502c0723b0310730b49e"],
    ["One Machine Refurnishmenting", "d0afee3e7fa2fbb596ba38ed7cc7a81410a6d0bd"],
    ["Directional inheritance", BASELINE],
]
SCOPE = [HALL, GEOMETRY, TOY, "docs/visual-witnesses", "docs/architecture/constitutional-operationings",
         "docs/machine-instructionings", "docs/inscription-resolutioning.md",
         "docs/workshop-steeling-assignment-two.md", "docs/workshop-rail-recovery-half-twist.md",
         "giraffe/GIRAFFE-M01-M18-ADJUDICATIONS.md", "giraffe/video-one/GIRAFFE-VIDEO-ONE.md"]
KIND = {
    ".svg": "Plate", ".png": "Figure", ".jpg": "Figure", ".jpeg": "Figure", ".webp": "Figure", ".gif": "Figure",
    ".html": "Activity", ".mjs": "Executable", ".js": "Executable", ".py": "Executable",
    ".exs": "Executable", ".json": "Numerical witness", ".csv": "Numerical witness",
}

def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT).decode()

def tree(ref, scope):
    lines = git("ls-tree", "-r", "-z", ref, "--", *scope).split("\0")
    records = {}
    for line in filter(None, lines):
        header, name = line.split("\t", 1)
        mode, typ, oid = header.split()
        if typ == "blob" and mode in {"100644", "100755"}:
            records[name] = oid
    return records

def kind(path):
    if path.endswith(".in.html"):
        return "Executable"
    return KIND.get(Path(path).suffix, "Record")

def disposition(path):
    if "/one-working-machine/" in path:
        # Baseline files are compared to their pinned bytes. The renewed viewer has its own live entries.
        return "RE-INHERITED"
    if kind(path) in {"Plate", "Figure", "Activity", "Numerical witness"}:
        return "HISTORICAL"
    return "RE-INHERITED"

def inventory():
    standing = tree(BASELINE, SCOPE)
    history = {}
    for _, revision in REVISIONS[:-1]:
        # Earlier branches carry the Atlas and associated Inspectionings in unique commits.
        for path, oid in tree(revision, SCOPE).items():
            if standing.get(path) != oid:
                history.setdefault((path, oid), revision)
    entries = [[path, oid, kind(path), disposition(path)] for path, oid in sorted(standing.items())]
    variants = [[path, oid, revision, kind(path), "HISTORICAL"]
                for (path, oid), revision in sorted(history.items())]
    return {"baseline": BASELINE, "revisions": REVISIONS, "scope": SCOPE,
            "entries": entries, "historicalVariants": variants,
            "currentComposition": {"path": str((ATLAS / "composition.json").relative_to(ROOT)),
                                   "revision": COMPOSITION["revision"],
                                   "thingCount": len(COMPOSITION["things"])}}

CURRENT = {
    "landing": ["THIS ONE STANDINGING LANDINGING", "contraption", "Inherited circular locality and mounted SIX frame"],
    "here": ["THIS HERE APPROACHING LANDINGING", "contraption", "Mounted predecessor of the trial Framing"],
    "next": ["THIS NEXT APPROACHING LANDINGING FROM HERE", "contraption", "Successor Framing with signed +UP and +OUT inheritance"],
    "seat": ["THIS ONE TRAVERSALING SEAT", "seat", "Groundward axle-to-Seat ONE, support patch and quarter-depth reference"],
    "needle": ["THIS ONE QUILLING STITCHING NEEDLE", None, "Human's furnishing office. Inkwell and fitted needle transfer remain YELLOW"],
    "cage": ["CUBICAL Letter Cage", "cage", "Signed lower-monitor Projectioning, ordered carrier and receiving mouth"],
    "slate": ["Slate", "slate", "Material Projectioning through lower monitor. The keyboard is an input affordment"],
    "cup": ["Rear Sounding Cup", "cup", "Retained four-sided purchase and bounded Cup displacement"],
    "sail": ["Sail Cloth", "sail", "Retained four-point readback and separate Cup deformation"],
    "pedal": ["RE-STEPPING Pedal", "seat", "Inheritable foot support and deliberate election. Physical hinge remains YELLOW"],
    "rest": ["THIS ONE FOOT-RESTINGING THING", "seat", "Opposed interchangeable supported foot office"],
    "ball": ["Bug-Eyed Regarding Ball", "ball", "Regard from the Crossing office. Mounted optical transfer remains YELLOW"],
    "reg-square": ["Square FOR Regarding", "reg-square", "Carried HERE HERE, swept WEDGING and retained aperture"],
    "longhouse": ["LONGHOUSE Gallery", "longhouse", "Retained receiver at its native height and signed operative level"],
    "floor": ["Gallery Floor", "floor", "Retained Floor, Cage and Pan route comparators"],
    "table": ["RE-Surfacing Table", "table", "Finite supported Ribbon, native bore and ONE-UP COB"],
    "cob": ["THIS STEWARDLY CAPTAIN COB", "cob", "FT/TF offices and preview receiving control"],
    "footings": ["Little ROUNDING Footings", "footings", "Eighth-TURN address and retained Framing mount"],
    "snail": ["Snail House", "snail", "Native coil and measured open trial mounted to three successive Framings"],
    "monitor": ["Real Flat Monitor Plane Presentationing", "monitor", "Fixed medium reference and lower directed Projectioning"],
    "glass": ["Glass CUBICALS", "glass", "Inspect the inherited Glass witness alongside the signed course"],
    "contraption": ["THIS ONE RE-STEPPING AND MAY BE RE-STOMPING CONTRAPTION", "contraption", "Directed trial takes up the inherited signed Framing"],
    "doll": ["THIS ONE CO-SITUATIONING DOLL", None, "Stitches through the Human's fashioning and Needle office. COB handles POOFING and securing"],
    "ring": ["PULL ring and Puffer bellows", None, "Through the NINTH arrival activity. Preserve PULL, PUFFING and POOFING as distinct"],
    "smallneedle": ["THIS ONE LITTLE POCKET POOFING NEEDLE", None, "Human operates THROUGH the COB. Keep the Doll's work distinct"],
    "toy": ["Toy Box of Affordmentings", None, "Established opening and current accessible catalog"]
}

ADDED = [
    ["voice", "THIS ONE VOICING BOXING THING", "Mouth, Neck, rear Cup and the Slate. Marks may issue through typed, voiced or Stage Apron input.", "Transmission, mounting and held authority remain YELLOW.", "voice"],
    ["tube", "Pocketing · the Tube", "The same finite authored passaging volume through Crossing, Cage, Valve, RAIL and Table.", "Native and full-size refusals retained. Installed continuous clearance and handoff remain YELLOW.", "tube"],
    ["closure", "Closure and the interim Tail", "XT TOWARD YT furnishes the reliable center line FROM which YT issues.", "Exact mechanism and final secure Tail remain YELLOW.", "closure"],
    ["line", "Appointed Stringing Line", "Issues FROM the inauguration bend in the Ray FOR Regarding, preserving Head and Tail.", "Loaded boundary tangents and authored curvature remain YELLOW.", "line"],
    ["valve", "Groundward Selectioning Valve", "Refusal, Human withholding and deliberate finite preview between Seat and Mixing Chamber.", "Loaded actuation and physical Pan opening remain YELLOW.", "valve"],
    ["hook", "Hook and RE-SOUNDING", "Retain the historical reserve, alongside hold and authorized release office.", "Cup/Hook drive and reliable sounding transfer remain YELLOW.", "hook"],
    ["peri", "Plump Croissant Glass Pair", "Read the invariant reference arc and particular COB excursion THROUGH the Square.", "Seed source and signed comparison are available. Installed optical and deformation law remain YELLOW.", "peri"],
    ["hamster", "Hamster Wheel", "Wheel Regarding goes UP. The independently fashioned helix turns through signed UP and OUT.", "Wheel-to-hardware coupling remains YELLOW.", None],
    ["airplane", "Little RE-ZIPPERING Airplane", "Historical provision for the situated COB and qualified securing at the terminal.", "Actual mounted structure remains YELLOW.", None],
    ["alcove", "THIS ONE SOME SUCH QUIET ALCOVE", "Inaugural FROM WITHIN and optional regarding of the COB at EIGHT, ZERO.", "Atlas keeps the aperture candidate and Human FROM NINTH distinct.", None],
    ["cartridge", "Situationing Cartridge", "SEVENTH furnishes particular DEFORMATIONING with invariant Looking THROUGHING THROUGHING Glass retained.", "Physical Cartridge and measured attachment remain YELLOW.", None]
]

COMPOSITION = json.loads((ATLAS / "composition.json").read_text())
COMPOSITION_IDS = {thing["id"] for thing in COMPOSITION["things"]}
COMPOSITION_IDENTITIES = {"reg-square": "square", "valve": "pan", "closure": "aperture",
                          "line": "stringing-line", "peri": "glass-reference",
                          "floor": "gallery-floor", "longhouse": "longhouse-wall",
                          "landing": "landinging", "here": "here-approaching", "next": "next-approaching"}


def toy_box():
    text = git("show", f"{BASELINE}:{I25}").splitlines()
    start = next(i for i, line in enumerate(text) if line.startswith("| Exact I25 ID"))
    entries = []
    for offset, line in enumerate(text[start+2:], start+3):
        if not line.startswith("|"):
            break
        identity, title, office, status = [part.strip() for part in line.strip("|").split("|")]
        current = CURRENT.get(identity, (title, None, office))
        entries.append({"id":identity, "name":current[0], "locality":current[1], "office":current[2],
                        "historical":office, "standing":status, "ancestry":I25+f"#L{offset}"})
    for identity,name,office,status,locality in ADDED:
        if any(item["id"]==identity for item in entries):
            continue
        source = f"{TOY}/mysterytoykit#L157" if identity in ("hamster","airplane") else "renewal.md"
        entries.append({"id":identity,"name":name,"office":office,"standing":status,"locality":locality,"ancestry":source})
    for entry in entries:
        identity = COMPOSITION_IDENTITIES.get(entry["id"], entry["id"])
        if identity in COMPOSITION_IDS:
            entry["compositionAddress"] = "atlas:thing/" + identity
    return entries

def write_or_check(name, data, check):
    target = ATLAS / name
    # One record per line preserves diffable addresses and source fingerprints.
    if name == "inheritance.json":
        fields = []
        for k, v in data.items():
            value = "[\n" + ",\n".join("    "+json.dumps(row,ensure_ascii=False) for row in v) + "\n  ]" if isinstance(v,list) else json.dumps(v)
            fields.append(f"  {json.dumps(k)}: {value}")
        text="{\n"+",\n".join(fields)+"\n}\n"
    else:
        text=json.dumps(data,ensure_ascii=False,indent=2)+"\n"
    if check:
        assert target.read_text()==text, f"Unaccounted or stale inventory: {name}"
    else:
        target.write_text(text)

if __name__ == "__main__":
    import sys
    check="--check" in sys.argv
    inv=inventory()
    toys=toy_box()
    write_or_check("inheritance.json",inv,check)
    write_or_check("toy-box.json",toys,check)
    print(f"{len(inv['entries'])} baseline paths, {len(inv['historicalVariants'])} earlier file witnesses, {len(toys)} Toy Box entries.")
