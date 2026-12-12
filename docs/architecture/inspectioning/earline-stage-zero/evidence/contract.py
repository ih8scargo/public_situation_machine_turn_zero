#!/usr/bin/env python3
"""Check the Stage ZERO catalogue, borrowed lineage, and observed family sources."""
import csv
import hashlib
import io
import json
from pathlib import Path
import subprocess

EXE = "e3d22bf97811f74f8a0b211cb84d28022f126050"
EARLINE = "91b3c0ff0ce6dbfa244d9fde92e8cad45878658c"
AUDIT = "docs/architecture/inspectioning/earline-encompassing-appliance"
HERE = Path(__file__).resolve().parent


def git(*args):
    return subprocess.check_output(["git", *args])


def table(data):
    return list(csv.DictReader(io.StringIO(data.decode()), delimiter="\t"))


def link(ref):
    return f"{ref['revision']}:{ref['path']}"


def references(item):
    if isinstance(item, dict):
        if {"revision", "path", "blob"} <= item.keys():
            yield (link(item), item["blob"])
        for field in item.values():
            yield from references(field)
    if isinstance(item, list):
        for row in item:
            yield from references(row)


def main():
    catalog = json.loads(git("show", f"{EXE}:priv/grounding/one-appliance/primitive-sources.json"))
    refs = set(references(catalog))
    for source, blob in refs:
        assert git("rev-parse", source).decode().strip() == blob, source
    expected = set()
    for name, row in catalog["closures"].items():
        source = git("show", f"{row['commit']}:{row['path']}")
        assert hashlib.sha256(source).hexdigest() == row["sha256"]
        assert len(table(source)) == row["count"]
        if not name.startswith("closure-"):
            continue
        original = {"closure-requirements":"original id", "closure-earline":"finding"}.get(name,"id")
        expected.update((name, line[original]) for line in table(source))
    crosswalk = table(git("show", link(catalog["audit_crosswalk"])))
    assert catalog["audit_rows"] == len(expected) == len(crosswalk) == 306
    assert {(row["family"],row["inherited ID"]) for row in crosswalk} == expected
    lineage = table(git("show", link(catalog["lineage"])))
    assert len(lineage) == 1081
    from_closure = [row for row in lineage if row["record family"].startswith("closure-")]
    assert {(row["record family"],row["original id"]) for row in from_closure} == expected
    assert len(from_closure) == 306
    cross_by_pair = {(item["family"],item["inherited ID"]):item for item in crosswalk}
    for row in from_closure:
        key = (row["record family"],row["original id"])
        old = cross_by_pair[key]
        assert row["authority commit"] == old["source commit"]
        assert row["authority path"] == old["source path"]
        assert row["authority locator"] == old["line"]
        assert row["originating register commit"] == EARLINE
        assert row["originating register path"] == catalog["audit_crosswalk"]["path"]
    audit_ids = set()
    for line in git("show", f"{EARLINE}:{AUDIT}/ledger.md").decode().splitlines():
        if line.startswith("| E"):
            audit_ids.add(line.split()[1])
    assert audit_ids == {f"E{i:02}" for i in range(1,17)}

    observed = json.loads((HERE / "reader.json").read_text())["profiles"][-1]
    found = {row["id"]: row for row in observed["pairs"]}
    assert len(found) == 95
    assert observed["build"] == EXE
    families = catalog["families"]
    assert len(families) == 29
    writer = csv.writer(__import__("sys").stdout, delimiter="\t", lineterminator="\n")
    writer.writerow(["family", "office", "native producer", "authority", "observed frame",
                     "observed digest", "named inherited consumer", "retained qualification"])
    for name, row in sorted(families.items()):
        reply = found[name]
        assert reply["sourceBlob"] == row["authority"]["blob"]
        writer.writerow([name,row["purpose"],row["native_producer"],link(row["authority"]),
                         reply["frame"],reply["digest"],row["consumer"],row["qualification_limit"]])
    print(f"{len(refs)} exact catalogue references, 1081 lineage rows, 306 closure links and 16 findings verified",
          file=__import__("sys").stderr)


if __name__ == "__main__":
    main()
