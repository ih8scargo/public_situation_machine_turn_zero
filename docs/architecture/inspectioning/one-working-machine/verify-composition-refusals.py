"""Run the same visible browser gate on the intact and three defective copies."""

import argparse
from concurrent.futures import ThreadPoolExecutor
import hashlib
import json
import os
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory
from urllib.request import urlopen

ATLAS = Path(__file__).resolve().parent
ROOT = ATLAS.parents[3]
PREFIX = ATLAS.relative_to(ROOT)
VIEW = "composition-view.mjs"
TEST = PREFIX / "browser-composition.mjs"
ENTRY = f"/{PREFIX}/composition.html"

TRIALS = [
    ("missing-inscription", "const selectedLabel = record.id===state.selection;",
     'if (record.id==="cup") continue;\n      const selectedLabel = record.id===state.selection;',
     "VWR-19 · missing attached Sounding Cup Inscriptioning"),
    ("disabled-direct-selection", "if (id) selectAt(id,event.clientX,event.clientY);",
     "if (id && id!==\"cup\") selectAt(id,event.clientX,event.clientY);",
     "VWR-20 · direct geometry did not select the Cup"),
    ("incorrect-readback", "const item = selected();",
     'const item = state.selection==="cup" ? current("seat") : selected();',
     "VWR-24 · OUT-Reading-Menting does not correspond to the Cup"),
]


def digest(content):
    return hashlib.sha256(content).hexdigest()


def test(url):
    return subprocess.run(
        ["node", str(TEST), "--focused-gate"], cwd=ROOT,
        env=dict(os.environ, COMPOSITION_ATLAS=url), capture_output=True,
        text=True, timeout=45, check=False,
    )


def disposable(spec, original):
    name, find, replacement, diagnostic = spec
    with TemporaryDirectory(prefix="atlas-composition-" + name + "-") as path:
        folder = Path(path)
        with subprocess.Popen(
            ["git", "archive", "HEAD", "docs/architecture/inspectioning",
             "assets/js/workshop/coming_aboard_composition.js", "assets/js/panel_assembly.js"],
            cwd=ROOT, stdout=subprocess.PIPE,
        ) as archive:
            subprocess.run(["tar", "-x", "-C", path], stdin=archive.stdout, check=True)
            assert archive.wait() == 0
        target = folder / PREFIX
        for file in ("serve.py", "composition.html", "composition.json", "composition.css", "composition-page.mjs", "model.mjs", "composition-ledger-view.mjs", "roundabout.mjs"):
            (target / file).write_bytes((ATLAS / file).read_bytes())
        assert original.decode().count(find) == 1, name
        defect = original.decode().replace(find, replacement).encode()
        (target / VIEW).write_bytes(defect)
        with subprocess.Popen(
            ["python3", str(target / "serve.py"), "--port", "0"],
            cwd=folder, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True,
        ) as server:
            try:
                announced = server.stdout.readline().strip()
                url = announced.rsplit("/", 1)[0] + "/composition.html"
                assert url.endswith(ENTRY)
                served = urlopen(url.rsplit("/", 1)[0] + "/" + VIEW, timeout=8).read()
                assert served == defect
                result = test(url)
                assert result.returncode == 1 and diagnostic in result.stderr, (name, result.stdout, result.stderr)
                print(name + " · expected refusal · " + diagnostic, flush=True)
                return {"id": name, "diagnostic": diagnostic, "exitCode": result.returncode,
                        "originalSHA256": digest(original), "defectSHA256": digest(defect)}
            finally:
                server.terminate()
                server.wait(timeout=8)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--atlas", default="http://127.0.0.1:4212" + ENTRY)
    parser.add_argument("--record", type=Path, help="Write fresh refusal evidence to this requested file")
    args = parser.parse_args()
    original = (ATLAS / VIEW).read_bytes()
    before = test(args.atlas)
    assert before.returncode == 0, before.stderr
    with ThreadPoolExecutor(max_workers=3) as pool:
        results = list(pool.map(lambda case: disposable(case, original), TRIALS))
    after = test(args.atlas)
    assert after.returncode == 0, after.stderr
    assert before.stdout == after.stdout
    assert (ATLAS / VIEW).read_bytes() == original
    if args.record:
        args.record.write_text(json.dumps({"intactPre": before.stdout.strip(), "intactPost": after.stdout.strip(),
                                           "trials": results}, indent=2, ensure_ascii=False) + "\n")
    print("Intact visible browser gate passed before and after; all three disposable cases refused.")


if __name__ == "__main__":
    main()
