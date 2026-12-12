"""Inventory geometry nulls, comparison defaults and receipt omissions in pinned trees."""
import re
import subprocess

BASE = "241d61a88a580ba00dc1bfe206568cb56e92a969"
CANDIDATE = "ed022d8fb2aca38362112f00965df7c17d71f17c"
ROOT = "lib/public_situation_machine_turn_zero"
PATHS = (
    f"{ROOT}/architecture", f"{ROOT}/workshop", f"{ROOT}/grounding",
    "lib/public_situation_machine_turn_zero_web/live/at_rest_live.ex",
    "lib/public_situation_machine_turn_zero_web/live/at_rest_live_ordinary.html.heex",
    "assets/js", "priv/at_rest", "priv/grounding", "priv/floatationing",
    "docs/architecture/inspectioning/machine-atlas/third/human/body-witness.json",
    "test/public_situation_machine_turn_zero/architecture", "test/js",
)
GEOMETRY = re.compile(
    r"origin|basis|transform|datum|aperture|receiver|phase|camera|pinning|mount|"
    r"landing|transfer|ray|direction|coord|frame|position|fit|receipt|support|"
    r"assembly|anchor|pin\b|plane|standing|bearing|section|seam|material|"
    r"light|\beye\b|point|cent(?:er|re)|bore|signed|xt\b|yt\b", re.I
)
EMPTY = re.compile(
    r'(?:[:=]|=>)\s*(?:nil|null|undefined)\b|\b(?:else|return)\s*:?\s*'
    r'(?:nil|null|undefined)\b|\?[^?;]*:\s*(?:nil|null|undefined)\b'
)
DEFAULT = re.compile(
    r'(?:\?\?|\|\|)\s*(?:0(?:\.0)?\b|1(?:\.0)?\b|\[\s*(?:0|1)\s*,|'
    r'new (?:THREE\.)?Vector[23]|[\w.]*identity\b)|\b(?:default|identity|fallback)\b', re.I
)


def rows(revision):
    paths = subprocess.check_output(
        ["git", "ls-tree", "-r", "--name-only", revision, "--", *PATHS], text=True
    ).splitlines()
    for path in paths:
        if not path.endswith((".ex", ".exs", ".heex", ".js", ".mjs", ".json")):
            continue
        if path.startswith("assets/js/") and not path.startswith(
            ("assets/js/at-rest", "assets/js/appliance", "assets/js/workshop/")
        ):
            continue
        for number, raw in enumerate(subprocess.check_output(
            ["git", "show", f"{revision}:{path}"], text=True
        ).splitlines(), 1):
            line = raw.strip()
            if not GEOMETRY.search(line):
                continue
            if EMPTY.search(line):
                kind = "explicit-empty"
            elif DEFAULT.search(line):
                kind = "possible-default"
            else:
                continue
            yield (path, kind, " ".join(line.split())), number


base = {key: number for key, number in rows(BASE)}
new = list(rows(CANDIDATE))
surviving = {key for key, _ in new}
print("revision\tpath\tline\tprior_line\tmatch\tstatus\tsource")
for (path, kind, line), number in new:
    prior = base.get((path, kind, line))
    print(f"4401\t{path}\t{number}\t{prior or ''}\t{kind}\t{'inherited' if prior else 'candidate-only'}\t{line}")
for path, kind, line in sorted(base.keys() - surviving):
    print(f"4400\t{path}\t{base[path, kind, line]}\t\t{kind}\tprior-only\t{line}")
