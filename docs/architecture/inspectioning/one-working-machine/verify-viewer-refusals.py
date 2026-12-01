"""Show that the pinned Atlas browser verification detects three controlled defects."""

import argparse
from concurrent.futures import ThreadPoolExecutor
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
from tempfile import TemporaryDirectory
from urllib.request import urlopen

ATLAS = Path(__file__).resolve().parent
ROOT = ATLAS.parents[3]
REL = ATLAS.relative_to(ROOT)
BASELINE = "d09cdf125a4b31c9cee9ea741eef91fe06a0d491"
ENTRY = f"/{REL}/index.html"
TEST = REL / "browser-renewal.mjs"

TRIALS = (
    {
        "id": "limited-azimuth",
        "requirements": ["VWR-01", "VWR-03"],
        "source": "roundabout.mjs",
        "original": "state.yaw=wrap(state.yaw+dx*.48)",
        "replacement": "state.yaw=clamp(state.yaw+dx*.48,-70,70)",
        "expectedLine": 40,
        "diagnostic": "AssertionError",
        "expected": "The measured accumulated azimuth refuses below 360°.",
    },
    {
        "id": "magnification-instead-of-distance",
        "requirements": ["VWR-04", "VWR-05"],
        "source": "roundabout.mjs",
        "original": "state.distance=clamp(state.distance*factor,.48,70);",
        "replacement": "state.zoom=clamp(state.zoom/factor,.28,8);",
        "expectedLine": 58,
        "diagnostic": "TimeoutError",
        "expected": "The browser wait for camera distance to decrease times out after a wheel approach.",
    },
    {
        "id": "view-changes-paused-pose",
        "requirements": ["VWR-13", "VWR-14", "VWR-15", "VWR-18"],
        "source": "motor-view.mjs",
        "original": 'makeRoundabout(scene,center(data.world.eight),render,"motor")',
        "replacement": '''makeRoundabout(scene,center(data.world.eight),()=>{
    if (state.elected && state.stage==="passage" && !timer && state.phase>0 && state.phase<course.length-1) state.phase++;
    render();
  },"motor")''',
        "expectedLine": 113,
        "diagnostic": "ERR_ASSERTION",
        "expected": "After operating the paused camera, the actual frozen pose and material address differ from the captured values.",
    },
)


def digest(data):
    return hashlib.sha256(data).hexdigest()


def pin(path):
    return subprocess.check_output(["git", "show", f"{BASELINE}:{path}"], cwd=ROOT)


def browser(folder, url):
    env = dict(os.environ, ATLAS_URL=url)
    return subprocess.run(
        ["node", str(TEST)], cwd=folder, env=env, text=True,
        stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=105, check=False,
    )


def intact(url):
    for filename in ("roundabout.mjs", "motor-view.mjs"):
        actual = urlopen(url.rsplit("/", 1)[0]+"/"+filename, timeout=8).read()
        assert actual == pin(REL / filename), filename
    run = browser(ROOT, url)
    assert run.returncode == 0, run.stdout
    print("Intact browser PASSED", url, flush=True)
    return [line for line in run.stdout.splitlines() if line.startswith(("Chromium passed", "Motor holding"))]


def first_diagnostic(message, folder, url, line):
    message = message.replace(str(folder), "<DISPOSABLE_COPY>").replace(url, "<DISPOSABLE_URL>")
    lines = message.splitlines()
    return [
        row for row in lines if re.search(
            rf"AssertionError|TimeoutError|page.waitForFunction|\b104\b|passage/|renewal:authored|^\+ |^- |browser-renewal\.mjs:{line}\b",
            row,
        )
    ][:14]


def trial(spec):
    with TemporaryDirectory(prefix=f"psm-viewer-{spec['id']}-") as tmp:
        folder = Path(tmp)
        # A Git archive provides pristine public source plus the shared browser modules.
        # Every edit, HTTP process and served path below lives inside this disposable directory.
        parts = ["docs/architecture/inspectioning", "assets/js/workshop/coming_aboard_composition.js", "assets/js/panel_assembly.js"]
        with subprocess.Popen(["git", "archive", BASELINE, *parts], cwd=ROOT, stdout=subprocess.PIPE) as archive:
            subprocess.run(["tar", "-x", "-C", tmp], stdin=archive.stdout, check=True)
            assert archive.wait() == 0
        target = folder / REL / spec["source"]
        before = target.read_bytes()
        assert before == pin(REL / spec["source"])
        text = before.decode("utf-8")
        assert text.count(spec["original"]) == 1, spec["id"]
        target.write_text(text.replace(spec["original"], spec["replacement"]), encoding="utf-8")
        after = target.read_bytes()
        assert after != before
        assert (folder / TEST).read_bytes() == pin(TEST)

        with subprocess.Popen(
            ["python3", str(REL / "serve.py"), "--port", "0"], cwd=folder,
            stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True,
        ) as server:
            try:
                url = server.stdout.readline().strip()
                assert url.startswith("http://127.0.0.1:") and url.endswith(ENTRY), url
                served = urlopen(url.rsplit("/", 1)[0]+"/"+spec["source"], timeout=8).read()
                assert served == after
                result = browser(folder, url)
                marker = f"browser-renewal.mjs:{spec['expectedLine']}"
                assert result.returncode != 0 and marker in result.stdout and spec["diagnostic"] in result.stdout, result.stdout
                diagnostic = first_diagnostic(result.stdout, folder, url, spec["expectedLine"])
                print(f"{spec['id']}: EXPECTED REFUSAL ({spec['diagnostic']} at {marker})", flush=True)
                return {
                    **spec, "exitCode": result.returncode, "actual": "EXPECTED REFUSAL",
                    "excerpt": diagnostic, "originalSHA256": digest(before), "defectSHA256": digest(after),
                }
            finally:
                server.terminate()
                server.wait(timeout=8)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--intact-url", default="http://127.0.0.1:4209"+ENTRY)
    parser.add_argument("--record", action="store_true", help="Write the normalized evidence to viewer-refusals.json.")
    args = parser.parse_args()
    protected = [REL / name for name in ("index.html", "motor.mjs", "roundabout.mjs", "motor-view.mjs", "browser-renewal.mjs")]
    before = {str(path): digest((ROOT / path).read_bytes()) for path in protected}
    assert all(digest(pin(path)) == before[str(path)] for path in protected)
    pre = intact(args.intact_url)
    with ThreadPoolExecutor(max_workers=3) as pool:
        results = list(pool.map(trial, TRIALS))
    post = intact(args.intact_url)
    assert before == {str(path): digest((ROOT / path).read_bytes()) for path in protected}
    evidence = {
        "baseline": BASELINE, "command": f"ATLAS_URL=<URL_FROM_DISPOSABLE_SERVER> node {TEST}",
        "isolatedServerCommand": f"python3 {REL}/serve.py --port 0",
        "isolation": "Each case used its own Git archive, temporary directory and ephemeral loopback port. One source edit. The pinned browser test was unchanged.",
        "node": subprocess.check_output(["node", "--version"], text=True).strip(),
        "intactURL": args.intact_url, "intactPre": pre, "intactPost": post, "intactSourceSHA256": before,
        "trials": results,
    }
    if args.record:
        (ATLAS / "viewer-refusals.json").write_text(json.dumps(evidence, indent=2, ensure_ascii=False)+"\n")
