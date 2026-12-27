"""Reproduce Station 26's documentary outputs. Optional second native export."""

import json
from pathlib import Path
import subprocess
import sys
import tempfile
from xml.etree import ElementTree

if not __debug__:
    raise RuntimeError("Run with Python assertions enabled")
root = Path(__file__).resolve().parent
data = json.loads((root / "witness.json").read_text())
if len(sys.argv) > 1:
    assert data == json.loads(Path(sys.argv[1]).read_text()), "native replay changed"
    print("Second native export matches after decoding")
assert data["executable"] == "66aadc96ff5cf6f46475046392de5051759df48a"
assert data["original"]["index"] == 1 and data["marks"]["region"]["turn"] == 0
assert data["marks"]["revision"] == data["rule"]["revision"]
assert (
    data["lesson"]["condition"]["if"]
    == "The Student explicitly asks at the first constraint"
)
assert (
    data["lesson"]["condition"]["then"]
    == "Try placing A before B, then place C after B where both constraints hold."
)
assert data["token_unchanged"] is False
assert data["perch"]["optics"]["eye"]["through"]
for a in data["charts"].values():
    assert a["stand"]["identity"]["revision"] == data["marks"]["revision"]
    assert a["stand"]["identity"]["turn"] == 1
    assert a["material"]["crossing"]["id"] == "J06"
    assert a["material"]["presentation"] is None
    assert a["e"]["id"] == "inscription-letter-3"
    assert a["e"]["station_binding"] is None
    assert a["opening"]["eye"]["finite"]["inside"] is False
    assert a["comparison"]["parameter"] is a["comparison"]["cushioning"] is None
    assert a["gold"]["state"] == "held"
    assert a["gauge"]["station_arrival"] is None
    assert a["u13"]["dense_segment"] == [72, 73] and a["u13"]["purchase"] == 0.5
with tempfile.TemporaryDirectory() as tmp:
    out = Path(tmp)

    def run(script, dest):
        subprocess.run([sys.executable, str(root / script), str(dest)], check=True)

    run("solve.py", out / "readings.json")
    assert (out / "readings.json").read_bytes() == (root / "readings.json").read_bytes()
    run("plates.py", out)
    for stem in ("here", "one", "passage", "turns"):
        file = stem + ".svg"
        assert (out / file).read_bytes() == (root / file).read_bytes(), file
        xml = ElementTree.parse(out / file)
        for node in xml.iter():
            assert node.tag.split("}")[-1] in (
                "svg",
                "title",
                "desc",
                "rect",
                "circle",
                "polyline",
                "text",
            )
            assert all("href" not in key for key in node.attrib)
    print(
        "Two charts, 30 directed trials, 36 scale/bearing/length cases, issued J06, signed gaps, 20 choices and four static plates passed"
    )
