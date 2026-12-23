"""Replay CR-176 measurements and verify the detached readout packet."""
import argparse
import json
import math
from pathlib import Path
import re
import sys

import numpy as np

sys.dont_write_bytecode = True
from calibration import rodrigues
from plate import from_git
from squares import window_cut

ROOT = Path(__file__).parent
ATLAS = "docs/architecture/inspectioning/one-working-machine/round-one/"
SOURCE = "ed7687086aa3a02ca5edbce42a83fad18980f74b"
BASE = "d955736c30fcefe5866790aa8444bf6517dfe44a"
EPS = 1e-9
X = np.array([1, 0, 0])
AB = np.array([[1, 0, 0], [0, 0, 1], [0, -1, 0]])
SHIFT = np.array([3, 5.02, .4])
FILES = {
    "bellows": (SOURCE, "priv/grounding/twentieth/twentieth-c-relationings.json"),
    "continuing": (SOURCE, "priv/grounding/twentieth/continuing-relationings.json"),
    "gallery": (BASE, ATLAS + "cr175-paired-sections.json"),
    "gauge": (BASE, ATLAS + "squares-evidence.json"),
    "bar": (BASE, ATLAS + "cr173-one-handle.json"),
}


def close(a, b):
    return np.allclose(a, b, atol=EPS, rtol=0)


def sights(source, light):
    results = []
    for row in source["bellows"]:
        eye, mark = np.asarray(row["sight"])
        corners = np.asarray(row["section"][:4])
        opening = np.asarray(row["opening"][:4])
        hit = window_cut(eye, mark, corners)
        cut = window_cut(eye, mark, opening)
        back = window_cut(mark, eye, corners)
        converted = window_cut(AB @ eye + SHIFT, AB @ mark + SHIFT, corners @ AB.T + SHIFT)
        assert close([hit["t"], *hit["normalized_uv"], back["t"]], [1, .5, .5, 0])
        assert close(converted["normalized_uv"], hit["normalized_uv"])
        obstruction = row["nativeOcclusion"]
        if obstruction is not None:
            assert cut["within_segment"] and cut["inside"] and cut["t"] < hit["t"]
            assert close(obstruction, cut["point"])
        else:
            assert cut["t"] > 1
        # Ten-unit Light diagnostic travels along the separate filed source axis.
        emitter = np.asarray(light["origin"])
        light_cut = window_cut(emitter, emitter + 10 * np.asarray(light["direction"]), corners)
        results.append(dict(angle=row["angle"], eye=eye, mark=mark, section=corners, opening=opening,
                            sectionT=hit["t"], uv=hit["normalized_uv"], openingT=cut["t"],
                            monitorHit=obstruction, lightDiagnostic=light_cut))
    assert close([row["openingT"] for row in results],
                 [1.0127226463104324, .92466940392111, .853687789, .797912844])
    return results


def gauge_marks(rows, source):
    axes = source["gauge"]["axes"]
    basis = np.column_stack([axes[key] for key in ("across", "up", "out")])
    reference = rows[0]["eye"]
    records = []
    for row in rows:
        mark = row["mark"]
        delta = mark - reference
        reading = np.linalg.solve(basis, delta)
        inverse = np.linalg.solve(AB @ basis, AB @ -delta)
        assert close(basis @ reading, delta) and close(inverse, -reading)
        pivot = reference + np.asarray(rodrigues(delta, X, math.pi / 4))
        restored = reference + np.asarray(rodrigues(pivot - reference, X, -math.pi / 4))
        assert close(restored, mark)
        records.append(dict(reference=reference, mark=mark, signed=reading, reverse=inverse,
                            pivotedCopy=pivot, restored=restored))
    # The displaced Reference exposes the cost of an unannounced +.25Z substitution.
    control = np.array([0, 0, .25])
    offset = np.linalg.solve(basis, -control)
    assert close(offset, [0, .25, -.25 * math.sqrt(2)])
    return dict(axes=axes, records=records, displacedReference=control,
                displacedChange=offset, depthUnavailable=None)


def bar(source, step):
    states = source["motion"]["states"]
    points = np.asarray(states["neutral"]["native"]["A"]["approaching"])
    axis = np.asarray(states["neutral"]["native"]["A"]["axis"])
    developed = float(np.linalg.norm(np.diff(points, axis=0), axis=1).sum())
    chord = float(np.linalg.norm(points[-1] - points[0]))
    assert close(developed, states["neutral"]["native"]["A"]["road"]["source_length"])
    output = {}
    for lock, label, direction, held in (("from", "push", 1, points[0]),
                                         ("toward", "pull", -1, points[-1])):
        rows = []
        for magnitude in (0, 1, 3, 5, 0):
            station = direction * magnitude
            degrees = step * station / 5
            moved = np.asarray([held + rodrigues(p - held, axis, math.radians(degrees))
                                for p in points])
            inverse = [held + rodrigues(p - held, axis, -math.radians(degrees)) for p in moved]
            assert close(points, inverse)
            if magnitude == 1:
                assert close(moved, states[label]["native"]["A"]["approaching"])
            fraction = abs(station) / 5
            issued = developed * fraction
            q = max(0, developed - chord) * fraction
            rows.append(dict(station=station, degrees=degrees, held=held, path=moved,
                             previewFraction=fraction, previewPrefix=issued,
                             previewReRolled=developed-issued, inverseLengthRatio=chord/(chord+q),
                             actualCarriedFraction=None, pairedTone=None))
        assert close(rows[0]["path"], rows[-1]["path"])
        output[lock] = rows
    for first, last in zip(output["from"], output["toward"]):
        assert close(first["inverseLengthRatio"], last["inverseLengthRatio"])
    wrong = points[0]
    selected = output["toward"][1]
    bad = [wrong + rodrigues(p - wrong, axis, -math.radians(selected["degrees"]))
           for p in selected["path"]]
    residual = float(np.max(np.linalg.norm(points - np.asarray(bad), axis=1)))
    assert close(residual, source["motion"]["wrong_HELD_inverse_residual"])
    return dict(chord=chord, developed=developed, axis=axis, wrongHeldResidual=residual, locks=output)


def encode(value):
    if isinstance(value, (np.ndarray, np.generic)):
        return value.tolist()
    raise TypeError(type(value))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--write", action="store_true")
    args = parser.parse_args()
    data = {key: from_git(*source) for key, source in FILES.items()}
    gallery = data["gallery"]["gallery"]
    rows = sights(data["bellows"], gallery["light"])
    gauge = gauge_marks(rows, data["gauge"])
    pull = bar(data["bar"], data["continuing"]["pivot"]["upper"]["step"])
    crosswalk = dict(three=dict(ground=[3, 0, -3], seat=gallery["seat"], sacral=[3, 1.1, -3.175]),
                     six=data["gallery"]["sections"]["a30XT"], nine=[4.5, 8, 0],
                     outBy=data["gauge"]["gauge"]["axes"]["out"])
    ledger = dict(sources=FILES, sights=rows, gauge=gauge, bar=pull, threeSixNine=crosswalk,
                  plan=dict(doors=gallery["doors"], stanchion=gallery["fixedStanchion"],
                            seat=gallery["seat"], tableCamera=gallery["tableCamera"],
                            light=gallery["light"], eligibleFixture=next(node for node in gallery["nodes"]
                                 if node["id"] == "T01" and node["eligible"])),
                  finitePairMiss=.590)
    packet = json.dumps(ledger, default=encode, allow_nan=False, separators=(",", ":")).replace("<", "\\u003c")
    text = json.dumps(ledger, default=encode, allow_nan=False, indent=2) + "\n"
    html = ROOT / "cr176-see-through.html"
    body = html.read_text()
    rewritten, count = re.subn(r'(<script id="source-data" type="application/json">).*?(</script>)',
                                lambda match: match[1] + packet + match[2], body, flags=re.S)
    assert count == 1
    evidence = ROOT / "cr176-see-through.json"
    if args.write:
        html.write_text(rewritten)
        evidence.write_text(text)
    else:
        assert body == rewritten and evidence.read_text() == text
    print("Four finite sights, three archived Monitor hits, signed Gauge inverse, wrong-reference and Bar controls pass")


if __name__ == "__main__":
    main()
