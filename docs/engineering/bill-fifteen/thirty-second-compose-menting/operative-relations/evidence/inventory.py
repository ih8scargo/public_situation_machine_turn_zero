"""Replay each published old/new blob inventory in a clone containing both branches."""

import subprocess
from pathlib import Path


def git(*args):
    return subprocess.check_output(["git", *args])


base = "69428a7a5a583a8496b612149f1fe320f5b3c6bb"
diorama = "3326811446db32abba4403efb8b4a45ee23d3c23"
candidate = "6f4f58e541c0603d24b8876c6a07c5875802837a"
report = "77dae937212ed0f42a6ac4ac589fd05e7ca69668"
path = "docs/architecture/inspectioning/gobbs-recursive-framing"

for child, parent in ((diorama, base), (candidate, diorama)):
    assert git("show", "-s", "--format=%P", child).decode().strip() == parent

for start, end, filename in (
    (base, diorama, "diorama-footings-sources.tsv"),
    (diorama, candidate, "ceiling-stringing-sources.tsv"),
    (base, candidate, "successor-sources.tsv"),
):
    delta = git("diff", "--raw", "--no-abbrev", "--no-renames", start, end)
    assert delta == git("show", f"{report}:{path}/{filename}"), filename
    print(f"{filename} · {len(delta.splitlines())} paths")

assert Path(".github/workflows/constitutional-gate.yml").is_file()
