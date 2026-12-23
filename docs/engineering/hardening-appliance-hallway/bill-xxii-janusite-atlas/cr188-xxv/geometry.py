"""Recompute the historical receivers and scoped Letter comparisons from pinned sources."""
import json
import math
import re
import subprocess
import sys
from pathlib import Path

import numpy as np

SURVEY = "97fddfb194ac6c0db73d50376210d1b08372980b"
ATLAS = "41bf43fc3f0b6fa96a3f478a50a3fb0d7c233a7f"
LETTERS = "a8e686ffa25127c14e617450c1ea3461ab933718"
ROTATION = np.array([[1, 0, 0], [0, 0, 1], [0, -1, 0]])
OFFSET = np.array([3, 5.02, 0.4])


def source(revision, path):
    return subprocess.check_output(["git", "show", f"{revision}:{path}"], text=True)


def unit(vector):
    return vector / np.linalg.norm(vector)


def cross_receiver(corners, start, direction):
    origin, right, _, upper = corners
    return np.linalg.solve(
        np.column_stack((right - origin, upper - origin, -direction)), start - origin
    )


def survey():
    history = json.loads(source(SURVEY, "docs/engineering/hardening-appliance-hallway/bill-cr139/native.json"))
    atlas = json.loads(source(ATLAS, "docs/architecture/inspectioning/machine-atlas/third/measurements.json"))
    eye = np.array(history["eye"])
    eye_b = ROTATION @ eye + OFFSET
    rows = []
    for prior, anchor in zip(history["rooms"], atlas["reinspection"]["roomings"], strict=True):
        assert prior["id"] == anchor["id"]
        direction = unit(np.array(anchor["edge"]) - eye)
        degrees = math.degrees(math.atan2(direction[0], direction[2]))
        corners = np.array(prior["face"])
        near = cross_receiver(corners, eye, direction)
        corners_b = corners @ ROTATION.T + OFFSET
        direction_b = ROTATION @ direction
        recross = cross_receiver(corners_b, eye_b, direction_b)
        reverse = cross_receiver(corners_b, eye_b + 5 * direction_b, -direction_b)
        displaced = cross_receiver(corners_b, eye_b + (corners_b[1] - corners_b[0]), direction_b)
        assert np.allclose(near, recross) and np.allclose(near[:2], reverse[:2])
        assert math.isclose(near[2] + reverse[2], 5)
        assert np.allclose((corners_b - OFFSET) @ ROTATION, corners)
        assert np.allclose(ROTATION.T @ direction_b, prior["aligned"]["basis"]["reading"])
        assert math.isclose(degrees, prior["return"]["yaw"])
        assert displaced[0] > 1
        rows.append(dict(id=prior["id"], degrees=degrees, direction_b=direction_b.tolist(),
                         cross=near.tolist(), reverse=reverse.tolist(), displaced=displaced.tolist()))
    return rows


def letters():
    display = source(LETTERS, "assets/js/workshop/inspection.js")
    material = source(LETTERS, "lib/public_situation_machine_turn_zero/workshop/co_building.ex")
    assert '"W" ->' not in material.split("defp glyph(letter, f)")[1]
    assert '"V" ->' not in material.split("defp glyph(letter, f)")[1]
    result = {"W": "unrecovered", "V": "unrecovered", "no_letter": "no geometry"}
    for letter in "CITM":
        bitmap = re.search(rf"\b{letter}:\[([^]]+)\]", display)[1].replace("'", '"')
        bits = json.loads(f"[{bitmap}]")
        occupied = [(x, y) for y, row in enumerate(bits) for x, bit in enumerate(row) if bit == "1"]
        cell = 0.5 / 7
        vertices = np.array([
            ((x - 2.5 + dx) * cell, (2.5 - y + dy) * cell, z)
            for x, y in occupied for dx in (0, 1) for dy in (0, 1) for z in (-0.04, 0.04)
        ])
        result[letter] = dict(bitmap=bits, cells=len(occupied), display_width=float(np.ptp(vertices[:, 0])),
                              edge_on_width=float(np.ptp(vertices[:, 2])))
    witness = json.loads(source(LETTERS, "docs/architecture/geometry/diagrams/same-letter-transformations-v14-witness.json"))
    mesh = witness["source_mesh"]
    vertices = np.array(mesh["vertices"])
    residuals = []
    for snapshot in witness["snapshots"]:
        pose = snapshot["material_pose"]
        linear = np.array(pose["linear"])
        actual = np.array(snapshot["material_mesh"]["vertices"])
        assert np.allclose(linear @ linear.T, np.eye(3))
        assert math.isclose(np.linalg.det(linear), 1.0)
        assert snapshot["source_hash"] == witness["source_hash"]
        assert snapshot["material_mesh"]["faces"] == mesh["faces"]
        error = float(np.max(np.abs((actual - pose["origin"]) @ linear.T - vertices)))
        assert error < 1e-8
        residuals.append(error)
    assert "M" in result and result["M"]["cells"] != result["C"]["cells"]
    result["R"] = dict(identity=witness["source_identity"], vertices=len(vertices),
                       poses=len(residuals), maximum_inverse_residual=max(residuals))
    # Illustrative half-turn of the published CoBuilding M centerline around its
    # depth axis, keeping the study in its original .5 × .7 bounds.
    glyph_start = material.split("defp glyph(letter, f)")[1]
    pattern = r'"([RM])" ->\s*(\[.+?\])(?=\s*(?:"[RM]" ->|end))'
    study = dict(re.findall(pattern, glyph_start, flags=re.S))
    result["material_strokes"] = {letter: json.loads(points) for letter, points in study.items()}
    m = np.array(result["material_strokes"]["M"][0])
    half_turn = np.array([.5, .7]) - m
    assert np.allclose(np.linalg.norm(np.diff(m, axis=0), axis=1),
                       np.linalg.norm(np.diff(half_turn, axis=0), axis=1))
    result["M_half_turn_PRETEND"] = half_turn.tolist()
    interior = next(s["curvature"] for s in witness["snapshots"] if s["curvature"]["index"] == 16)
    points = np.array(interior["source_course"])[14:19]
    tangents = [unit(points[2] - points[0]), unit(points[4] - points[2])]
    angle = math.acos(np.clip(tangents[0] @ tangents[1], -1, 1))
    span = np.linalg.norm(points[2] - points[1]) + np.linalg.norm(points[3] - points[2])
    curvature = angle / span
    assert math.isclose(curvature, interior["local_discrete_curvature"], abs_tol=1e-10)
    result["guide"] = dict(radius=.8, analytic_curvature=1 / .8,
                           discrete_chord_curvature=curvature)
    return result


def six(native):
    stages = {}
    for stage in native["retained_center_staging"]:
        cut = stage["six"]["cut"]
        start, stop = map(np.array, cut["directed_rail"])
        direction = stop - start
        normal = np.array(cut["ordered_receiver_normal"])
        contact = np.array(cut["hit"]["point"])
        t = (contact - start) @ normal / (direction @ normal)
        reverse = (contact - stop) @ normal / (-direction @ normal)
        assert 0 < t < 1 and cut["hit"]["inside"]
        assert math.isclose(t, cut["hit"]["parameter"])
        assert np.allclose(stop - reverse * direction, contact)
        assert math.isclose(t + reverse, 1)
        key = stage["side"], stage["chart"]
        stages[key] = dict(owner=key[0], chart=key[1], parameter=t, reverse=reverse,
                           signed=float(direction @ normal), contact=contact.tolist(),
                           uv=cut["hit"]["uv"])
    for owner in ("b", "a"):
        a, b = (stages[owner, chart] for chart in ("A", "B"))
        assert np.allclose((np.array(b["contact"]) - OFFSET) @ ROTATION, a["contact"])
        assert np.allclose(a["uv"], b["uv"])
        assert math.isclose(a["parameter"] + b["parameter"], 1)
    return list(stages.values())


if __name__ == "__main__":
    results = {"historical_receivers": survey(), "letter_comparisons": letters()}
    if len(sys.argv) == 2:
        results["executed_six"] = six(json.loads(Path(sys.argv[1]).read_text()))
    print(json.dumps(results, indent=2))
