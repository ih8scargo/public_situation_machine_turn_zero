"""Run the intact browser gate and one deliberate Viewer defect per isolated copy."""

import argparse
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
import json
import os
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory
from urllib.request import urlopen

ATLAS = Path(__file__).resolve().parent
ROOT = ATLAS.parents[3]
PREFIX = ATLAS.relative_to(ROOT)
TEST = ATLAS / "browser-architecture.mjs"
FILE = "composition-view.mjs"
SOURCE = (ATLAS / FILE).read_text()
CASES = (
    ("off-leaves-overlays", "inscriptions", 'visibility.mode === "off" ? [] : drawnThings.filter',
     'visibility.mode === "off" ? drawnThings : drawnThings.filter', "VWR-25 OFF clears"),
    ("off-deletes-geometry", "inscriptions", '    labels.replaceChildren(captions);',
     '    if (visibility.mode==="off") geometry.replaceChildren();\n    labels.replaceChildren(captions);',
     "VWR-25 OFF preserves"),
    ("dismissal-loses-Thing", "inscriptions", "        visibility.retained.delete(id);",
     '        visibility.retained.delete(id);\n        state.selection="seat"; show();', "VWR-27 dismiss keeps"),
    ("hidden-selection-disabled", "inscriptions", "if (id) selectAt(id,event.clientX,event.clientY);",
     'if (id && visibility.mode!=="off") selectAt(id,event.clientX,event.clientY);', "VWR-25 geometry selection works"),
    ("bearing-follows-external-Eye", "optics", "    const item = selected();",
     '    const item = selected();\n    if (item.id==="human-bearing") item.details={...item.details,origin:chart.dataset.eye.split(",").map(Number)};',
     "VWR-29 bearing origin independent"),
    ("Camera-follows-Human", "optics", "    const item = selected();",
     '    const item = selected();\n    if (item.id==="table-camera" && pose().id==="un-clasping") item.anchor=[6,5,-2];',
     "VWR-30 Camera invariant"),
    ("Light-duplicates-Eye", "optics", "    const item = selected();",
     '    const item = selected();\n    if (item.id==="illumination-ray") item.details=current("regarding-ray").details;',
     "VWR-31 independent illumination origin"),
    ("known-obstruction-marked-visible", "optics", '      sample.result+" · Eye "+(sample.eyeHit?.id??"clear")+',
     '      "Visible · Eye clear"+', "VWR-32 known obstruction"),
    ("redraw-alters-held-address", "optics", "    chart.dataset.material=material.id;",
     '    chart.dataset.material=chart.dataset.yaw==="-34"?material.id:"changed-on-redraw";',
     "VWR-18 redraw preserves"),
    ("Viewer-substituted-for-particular", "corners", "    const item = selected();",
     '    const item = selected();\n    if (item.id==="corner-particular") item.paths=[[[Number(chart.dataset.yaw),0,0]]];',
     "VWR-34 external Viewing cannot substitute"),
)


def run(url, focus):
    return subprocess.run(
        ["node", str(TEST), focus], cwd=ROOT, env=dict(os.environ, COMPOSITION_ATLAS=url),
        capture_output=True, text=True, timeout=40, check=False
    )


def test_case(spec):
    identity, focus, before, after, expected = spec
    assert SOURCE.count(before) == 1, identity
    modified = SOURCE.replace(before, after).encode()
    with TemporaryDirectory(prefix="psm-second-viewer-" + identity + "-") as tmp:
        folder = Path(tmp)
        with subprocess.Popen(
            ["git", "archive", "HEAD", "docs/architecture/inspectioning",
             "assets/js/workshop/coming_aboard_composition.js", "assets/js/panel_assembly.js"],
             cwd=ROOT, stdout=subprocess.PIPE
        ) as archive:
            subprocess.run(["tar", "-xf", "-", "-C", tmp], stdin=archive.stdout, check=True)
            assert archive.wait() == 0
        copied = folder / PREFIX
        for file in ("serve.py", "composition-page.mjs", "composition.html", "composition.json",
                     "composition-ledger-view.mjs", "composition.css", "roundabout.mjs"):
            (copied / file).write_bytes((ATLAS / file).read_bytes())
        (copied / FILE).write_bytes(modified)
        with subprocess.Popen(["python3", str(copied / "serve.py"), "--port", "0"], cwd=folder,
                              stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True) as server:
            try:
                origin = server.stdout.readline().strip().rsplit("/", 1)[0]
                assert urlopen(origin+"/"+FILE, timeout=8).read() == modified
                result = run(origin+"/composition.html",focus)
                assert result.returncode == 1 and expected in result.stderr, (identity,result.stderr)
                print(identity+" · expected refusal · "+expected, flush=True)
                return {"id":identity, "expected":expected, "exitCode":result.returncode,
                        "sha256":sha256(modified).hexdigest()}
            finally:
                server.terminate()
                server.wait(timeout=8)


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--atlas",default=f"http://127.0.0.1:4212/{PREFIX}/composition.html")
    parser.add_argument("--record",type=Path)
    args=parser.parse_args()
    focuses=("inscriptions","optics","corners")

    def intact():
        for focus in focuses:
            result=run(args.atlas,focus)
            assert result.returncode == 0, result.stderr

    intact()
    with ThreadPoolExecutor(max_workers=3) as pool:
        trials=list(pool.map(test_case,CASES))
    intact()
    assert (ATLAS / FILE).read_text() == SOURCE
    if args.record:
        args.record.write_text(json.dumps({"intactPre":"PASSED","intactPost":"PASSED",
          "originalSHA256":sha256(SOURCE.encode()).hexdigest(),"trials":trials},indent=2,ensure_ascii=False)+"\n")
    print("Intact second-composition browser gate passed before and after.")


if __name__=="__main__":
    main()
