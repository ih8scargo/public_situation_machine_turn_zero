#!/usr/bin/env python3
"""Gather public, pinned Gallery evidence and restore the Eighth file allowlist."""

from collections import defaultdict
from hashlib import sha256
import json
from pathlib import Path
import re
import subprocess

BASELINE = "fcbdeb70a81486c3ab4114d2e4eb767c571323a4"
EIGHTH = "4d0738317bdd3875db2c9468a7b8a1238442677a"
WORKING = "docs/architecture/inspectioning/one-working-machine/"
STEERING = WORKING + "engineering-storybooking/follow-the-material/steering/"
LEDGER = WORKING + "architectural-accounting/architectural-inheritance-ledger.json"
POSITIONS = WORKING + "composition.json"
GALLERY = Path("priv/gallery")
HISTORY = [
    ("Bill Eleven · inherited Atlas", "9def657"),
    ("Bill Eleven · inaugural COMPOSEMENTING", "45ec3ee"),
    ("Bill Eleven · Second COMPOSEMENTING", "0c7ea82"),
    ("Bill Eleven · continuing Storybooking", "c49f778"),
    ("Bill Eleven · Human Using", "ac2baae"),
    ("Bill Eleven · continuing registered Machine", "044cf6a"),
    ("Bill Eleven · Situationing Dollhouse Theatre", "1ad1c98"),
    ("First Constitutional COMPOSEMENTING", "d56e75a"),
    ("Second Constitutional COMPOSEMENTING", "f337c85"),
    ("Third Constitutional COMPOSEMENTING", "885e34e"),
    ("Fourth Constitutional COMPOSEMENTING", "71027f1"),
    ("Fifth Constitutional COMPOSEMENTING", "e235b00"),
    ("Sixth Constitutional COMPOSEMENTING", "565fa88"),
    ("Seventh Constitutional COMPOSEMENTING", "f4913fa"),
    ("Eighth Constitutional COMPOSEMENTING", EIGHTH),
    ("Ninth Constitutional COMPOSEMENTING", "b60ecd0"),
    ("Tenth Constitutional COMPOSEMENTING", BASELINE),
]
NEW_PUBLIC = [
    "docs/architecture/",
    "docs/visual-witnesses/",
    "docs/workshop-",
    "docs/machine-instructionings/",
    "lib/public_situation_machine_turn_zero/architecture/",
    "lib/public_situation_machine_turn_zero/floatationing/",
    "lib/public_situation_machine_turn_zero/workshop/",
    "lib/public_situation_machine_turn_zero_web/live/",
    "lib/public_situation_machine_turn_zero_web/components/",
    "assets/js/workshop/",
    "priv/floatationing/",
    "test/browser/",
    "test/js/",
    "test/public_situation_machine_turn_zero/architecture/",
    "test/public_situation_machine_turn_zero_web/live/",
]
WORKSHOPS = [
    ("diorama", "Diorama AT REST", "/workshop/diorama-at-rest",
     "Regard the native Phoenix pose and the independently registered aperture.",
     "lib/public_situation_machine_turn_zero_web/live/diorama_at_rest_live.ex",
     ["world", "landinging", "cob", "seam", "seated-one"]),
    ("quarry", "Engineering Quarry · Diorama", "/workshop/engineering-quarry/diorama-at-rest",
     "Inspect the retained columns, finite profiles and actual readbacks.",
     "lib/public_situation_machine_turn_zero_web/live/diorama_at_rest_live.ex",
     ["world", "pan", "tube", "table"]),
    ("wedging", "SECTIONAL WEDGING", "/workshop/wedging-geometry",
     "Inspect the scope of the signed local section through occupied geometry.",
     "lib/public_situation_machine_turn_zero_web/live/wedging_geometry_live.ex",
     ["regarding-volume", "illuminating-wedging", "human-bearing"]),
    ("rail", "Rail Recovery", "/workshop/rail-recovery",
     "Regard native signed stations and the separate occupied clearance witness.",
     "lib/public_situation_machine_turn_zero_web/live/rail_recovery_live.ex",
     ["stringing-line", "tube", "pan", "cage"]),
    ("string", "String Ribbon", "/workshop/string-ribbon",
     "Compare the retained Source, Head, Tail and signed authored placement.",
     "lib/public_situation_machine_turn_zero_web/live/string_ribbon_live.ex",
     ["stringing-line", "cob", "tube", "pan"]),
    ("approach", "Coming Aboard", "/workshop/coming-aboard",
     "Rehearse the appointed approach and distinguish it from qualified Standing.",
     "lib/public_situation_machine_turn_zero_web/live/coming_aboard_reconstruction_live.ex",
     ["landinging", "here-approaching", "world", "seat"]),
    ("eighth-ordinary", "Eighth Observationary Netting and Fieldside", None,
     "Regard the chaired Eighth ordinary Python witness alongside the current Phoenix Diorama.",
     STEERING + "index.html", ["world", "chair", "cob", "projectioning-cross", "here-square"]),
    ("ninth-ft", "Ninth FT · reciprocal readback", "/workshop/conjoint/ft",
     "Read the inherited signed standing from the FT presentation.",
     "lib/public_situation_machine_turn_zero_web/live/machine_composition_live.ex",
     ["world", "cob", "seam", "table"]),
    ("ninth-tf", "Ninth TF · reciprocal readback", "/workshop/conjoint/tf",
     "Regard the paired read-only source from the reciprocal Bearing.",
     "lib/public_situation_machine_turn_zero_web/live/machine_composition_live.ex",
     ["world", "cob", "seam", "table"]),
]


def git(*args, binary=False):
    return subprocess.check_output(["git", *args], text=not binary)


def object_at(revision, path, binary=False):
    return git("show", f"{revision}:{path}", binary=binary)


def json_at(revision, path):
    return json.loads(object_at(revision, path))


def tree(revision):
    return {
        path: meta.split()[2]
        for entry in git("ls-tree", "-r", "-z", revision).split("\0") if entry
        for meta, path in [entry.split("\t", 1)]
        if meta.startswith("100644 blob ") or meta.startswith("100755 blob ")
    }


def label(path):
    return re.sub(r"[-_]", " ", Path(path).stem)


def inferred_kind(path):
    name = Path(path).name.casefold()
    if path.startswith("test/") or re.search(r"(^|[-_])(verify|browser|refusals?)([-_.]|$)", name):
        return "Verification"
    if path.endswith(".html"):
        return "Activity"
    if path.endswith((".png", ".webp", ".jpg", ".jpeg")):
        return "Figure"
    if path.endswith(".svg"):
        return "Plate"
    if path.endswith((".js", ".mjs", ".py", ".ex", ".exs", ".heex", ".css")):
        return "Executable"
    if path.endswith(".json"):
        return "Numerical witness"
    return "Record"


def chronology(old):
    names = {revision: name for name, revision in old["revisions"]}
    names[old["baseline"]] = "Directional inheritance"
    names.update({git("rev-parse", ref).strip(): name for name, ref in HISTORY})
    rows = [
        dict(name=name, revision=revision, date=git("show", "-s", "--format=%cs", revision).strip(),
             inscription=git("show", "-s", "--format=%s", revision).strip(),
             timestamp=int(git("show", "-s", "--format=%ct", revision).strip()))
        for revision, name in names.items()
    ]
    return sorted(rows, key=lambda row: row["timestamp"])


def record_sources(inherited, times):
    baseline_tree = tree(BASELINE)
    inherited_kinds = {row[0]: row[2] for row in [*inherited["entries"], *[
        [path, blob, kind, standing] for path, blob, _revision, kind, standing in inherited["historicalVariants"]
    ]]}
    standing = {(inherited["baseline"], path): status for path, _, _, status in inherited["entries"]}
    standing.update({(rev, path): status for path, _, rev, _, status in inherited["historicalVariants"]})
    paths = set(inherited_kinds) | {
        name for name in baseline_tree if any(name.startswith(prefix) for prefix in NEW_PUBLIC)
    }
    recordings = []
    latest = {}
    for index, event in enumerate(times):
        revision = event["revision"]
        files = tree(revision)
        for path in sorted(paths):
            blob = files.get(path)
            if blob is None:
                latest.pop(path, None)
                continue
            earlier = latest.get(path)
            # Inherited dispositions are snapshots at the named occasion; they never
            # become a blanket assertion about every occasion with the same file.
            disposition = standing.get((revision, path))
            if earlier and earlier["blob"] == blob and earlier["standing"] == disposition:
                earlier["through"] = index
                continue
            row = dict(path=path, label=label(path), blob=blob, kind=inherited_kinds.get(path, inferred_kind(path)),
                       revision=revision, start=index, through=index, standing=disposition)
            recordings.append(row)
            latest[path] = row
    return recordings, len(paths)


def workshop_rows(times, valid_ids):
    eighth = next(index for index, row in enumerate(times) if row["revision"] == EIGHTH)
    lookup = {r["revision"]: index for index, r in enumerate(times)}
    rows = []
    for identity, name, path, purpose, source, things in WORKSHOPS:
        if identity == "eighth-ordinary":
            revision, lower, upper = EIGHTH, eighth, eighth
        else:
            revision = BASELINE
            lower = next(index for index, event in enumerate(times) if source in tree(event["revision"]))
            upper = lookup[BASELINE]
        rows.append(dict(id=identity, label=name, purpose=purpose, path=path, revision=revision,
                         source=source, start=lower, through=upper,
                         things=[thing for thing in things if thing in valid_ids]))
    return rows


def write_gallery(path, properties, collections):
    # One independently inspectable source row per line keeps the generated index compact.
    with path.open("w") as output:
        output.write("{\n")
        for key, value in properties.items():
            output.write(f'  "{key}": {json.dumps(value, ensure_ascii=False)},\n')
        for index, (key, rows) in enumerate(collections.items()):
            output.write(f'  "{key}": [\n')
            output.write(",\n".join("    " + json.dumps(item, ensure_ascii=False, separators=(",", ": ")) for item in rows))
            output.write("\n  ]" + ("," if index < len(collections) - 1 else "") + "\n")
        output.write("}\n")


def main():
    inherited = json_at(BASELINE, WORKING + "inheritance.json")
    ledger = json_at(BASELINE, LEDGER)
    snapshot = json_at(BASELINE, POSITIONS)
    times = chronology(inherited)
    records, paths = record_sources(inherited, times)
    things = set(item["id"] for item in snapshot["things"])
    workshops = workshop_rows(times, things)
    write_gallery(GALLERY / "eleventh-roundabout.json",
                  dict(schema=1, baseline=BASELINE, inheritedBaseline=inherited["baseline"],
                       inheritedEntries=len(inherited["entries"]), inheritedVariants=len(inherited["historicalVariants"]),
                       publicPaths=paths, ledger=LEDGER, atlas=POSITIONS),
                  dict(occasions=times, artifacts=records, workshops=workshops))

    # These allowlisted public bytes are the registered Eighth handler's transport
    # dependencies. The import and Python entry themselves receive exact hashes.
    server = object_at(EIGHTH, STEERING + "serve.py")
    in_scope = re.search(r"FILES = (.+?)\n\n\nclass WitnessHandler", server, re.S).group(1)
    def compile_group(base, template):
        matched = re.search(template, in_scope, re.S).group(1)
        return [base + name for name in re.findall(r'"([^"]+)"', matched)]
    historical = [
        STEERING + "serve.py",
        STEERING + "sixth_custody.py",
        *compile_group(STEERING, r'ENTRY \+ "/" \+ name for name in \((.*?)\)'),
        *re.findall(r'ARCHITECTURE \+ "([^"]+)"', in_scope),
        *compile_group("assets/js/workshop/floatationing/", r'DIORAMA \+ name for name in \((.*?)\)'),
        "assets/js/elementary_opening.js",
        "priv/floatationing/lanterning.json",
    ]
    historical = ["docs/architecture/" + item if item.startswith(("constitutional-", "inspectioning/", "geometry/")) else item
                  for item in historical]
    historical_digests = {item: sha256(object_at(EIGHTH, item, binary=True)).hexdigest()
                          for item in sorted(set(historical))}
    (GALLERY / "eleventh-historical-workshop.json").write_text(
        json.dumps(dict(revision=EIGHTH, entry=STEERING, files=historical_digests), indent=2) + "\n"
    )
    print(f"Gallery: {paths} public paths, {len(records)} source epochs, {len(times)} occasions, "
          f"{len(ledger['thingRecords'])} Things, {len(ledger['directedRelationRecords'])} directed Relationings, "
          f"{len(snapshot['poses'])} poses and {len(historical_digests)} audited historical files.")


if __name__ == "__main__":
    main()
