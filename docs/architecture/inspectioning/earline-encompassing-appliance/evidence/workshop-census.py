#!/usr/bin/env python3
"""Enumerate source-backed workshop discovery units without contacting an appliance."""
import collections
import csv
import hashlib
import pathlib
import re
import subprocess
import sys

HERE = pathlib.Path(__file__).resolve().parent
PIN = {
    "accepted": "98d4c1040a9bc1f0f9d188003b0faec6ee75e169",
    "refused": "53fc04ae97d31b9e7d5eae0c8f17245815d47520",
    "ordinary": "310f4240c4fb4b4e8b41c22e0843ba175f4aeb08",
    "four-square": "e4689bf194f2a41eee4b5bca82de1af5f89198d4",
    "half": "b48bbc3acb1a2d02fbf57236c908b5d3b2e8e0cb",
}
ROUTER = "lib/public_situation_machine_turn_zero_web/router.ex"
HIST = "6ccba7d0b14b3a35830acf408de7c81d756447d4"
HALL = "docs/engineering/hardening-appliance-hallway/encompassing-closure/"
CLOSURE = {"closure-ac": 54, "closure-requirements": 69, "closure-witnesses": 16,
           "closure-earline": 22, "closure-invariants": 145, "verification-inventory": 160,
           "historical-test-catalog": 162}


def git(*args):
    return subprocess.check_output(["git", *args], text=True, stderr=subprocess.DEVNULL)


def kind(path):
    if re.match(r"docs/(workshop-[^/]+|[^/]*-workshop-[^/]+)\.md$", path):
        return "workshop-register"
    if re.match(r"lib/[^/]+/workshop(?:/.*)?\.ex$", path):
        return "workshop-producer"
    if re.match(r"assets/js/workshop/.+\.(m?js)$", path):
        return "workshop-browser"
    if re.match(r"test/.+(workshop|rail_recovery|wedging_geometry|string_ribbon|diorama_at_rest|coming_aboard|snail_).+\.(exs|mjs|js)$", path):
        return "workshop-test"
    if re.match(r"docs/architecture/inspectioning/one-working-machine/engineering-storybooking/(?:follow-the-material/[^/]+/)?README\.md$", path):
        return "storybooking-station"


def route_rows(revision):
    try:
        router = git("show", f"{revision}:{ROUTER}")
    except subprocess.CalledProcessError:
        return
    prefix = ""
    for n, line in enumerate(router.splitlines(), 1):
        scope = re.match(r'  +scope "([^"]+)"', line)
        if scope:
            prefix = scope[1].rstrip("/")
        match = re.match(r'  +live "([^"]+)", (\w+),', line)
        if match:
            path = (prefix + "/" + match[1].lstrip("/")).rstrip("/") or "/"
            if path.startswith(("/workshop", "/experiments")):
                yield (path, match[2], n)


def write(path, header, rows):
    with path.open("w") as stream:
        writer = csv.writer(stream, delimiter="\t", lineterminator="\n")
        writer.writerow(header)
        writer.writerows(rows)


def main():
    output = pathlib.Path(sys.argv[1]) if len(sys.argv) == 2 else HERE
    heads = {name.removeprefix("refs/heads/"): sha
             for sha, name in (line.split() for line in (HERE / "remote-heads.tsv").read_text().splitlines())}
    revisions = {**PIN, **heads}
    by_revision = collections.defaultdict(list)
    for name, revision in revisions.items():
        by_revision[revision].append(name)

    objects = collections.defaultdict(dict)
    routes = collections.defaultdict(dict)
    missing = []
    for revision, names in by_revision.items():
        try:
            files = git("ls-tree", "-r", "--name-only", revision, "--", "docs", "assets/js/workshop", "lib", "test")
        except subprocess.CalledProcessError:
            missing.extend((name, revision) for name in names)
            continue
        for path in files.splitlines():
            if category := kind(path):
                objects[category, path].update(dict.fromkeys(names, revision))
        for route, module, line in route_rows(revision):
            routes[route, module].update({name: f"{revision}:{ROUTER}:{line}" for name in names})

    # List current presences explicitly and give an exact historical exemplar for the remainder.
    rows = []
    for (category, path), found in sorted(objects.items()):
        anchor = next((name for name in PIN if name in found), None) or sorted(found)[0]
        title = ""
        if path.endswith(".md"):
            markdown = git("show", f"{found[anchor]}:{path}")
            title = next((line.lstrip("# ") for line in markdown.splitlines() if line.startswith("# ")), "")
        rows.append([category, path, title, found[anchor], anchor,
                     ",".join(name for name in PIN if name in found), len(found) - sum(name in found for name in PIN)])
    write(output / "workshop-artifacts.tsv",
          ["class", "path", "document title", "exact exemplar", "exemplar profile or branch", "pinned profiles with path", "public branches with path"],
          rows)
    write(output / "workshop-routes.tsv",
          ["route", "router consumer", "accepted", "refused", "ordinary", "four-square", "half", "other public branch count", "exact exemplar"],
          ([route, module, *(found.get(pin, "") for pin in PIN),
            len(found) - sum(name in found for name in PIN), next(iter(found.values()))]
           for (route, module), found in sorted(routes.items())))
    write(output / "unavailable-heads.tsv", ["branch", "commit"], missing)

    rows = []
    for name, expected in CLOSURE.items():
        path = f"{HALL}{name}.tsv"
        contents = subprocess.check_output(["git", "show", f"{HIST}:{path}"])
        count = len(contents.splitlines()) - 1
        assert expected == count, (name, count, expected)
        rows.append([name, count, HIST, path, hashlib.sha256(contents).hexdigest()])
    write(output / "closure-registers.tsv", ["register", "rows", "commit", "path", "SHA-256"], rows)
    print(f"{len(heads)} remote branch heads, {len(by_revision)} distinct examined/requested commits, {len(missing)} unavailable heads")
    print(collections.Counter(category for category, _ in objects))
    print(f"{len(routes)} route-to-module pairs, {len(set(route for route, _ in routes))} distinct route paths")


if __name__ == "__main__":
    main()
