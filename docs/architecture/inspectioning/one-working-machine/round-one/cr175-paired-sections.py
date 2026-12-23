"""Reproduce the detached CR-175 geometry and refresh the standalone plate."""
import argparse
from dataclasses import dataclass, replace
import json
from math import atan2, degrees
from pathlib import Path
import re
import sys

import numpy as np

sys.dont_write_bytecode = True
from plate import BILL, from_git
from squares import window_cut

FOLDER = Path(__file__).parent
ATLAS = "docs/architecture/inspectioning/one-working-machine/round-one/"
BASE = "d60d9837853814a23cc80f8eb4f15310d29a840c"
A29 = "12d3678249dbca46c084e4e367c5eaba2fde0c53"
A30 = "5f6e8c1a9294ccef4ade385c0334f0f2c50c5951"
BELLOWS = "161fc1ba5b164e5d2e5464a97fbd65eea2c830d5"
FILES = {
    "bars": (A29, ATLAS + "cr173-eight-bars.json"),
    "rightAngle": (A30, ATLAS + "cr174-yt.json"),
    "bellows": (BELLOWS, "priv/grounding/twentieth/twentieth-c-relationings.json"),
    "world": (BASE, "docs/architecture/inspectioning/machine-atlas/source-world.json"),
    "survey": (BASE, "priv/grounding/eighteenth/responsive-registration.json"),
    "squares": (BASE, ATLAS + "squares-evidence.json"),
    "pads": (BASE, BILL + "cr173-xxv/replatings/evidence.json"),
}
EPS = 1e-9
UP = np.array([0, 1, 0])
A_TO_B = np.array([[1, 0, 0], [0, 0, 1], [0, -1, 0]])
B_ORIGIN = np.array([3, 5.02, .4])


@dataclass(frozen=True)
class Section:
    origin: np.ndarray
    axes: np.ndarray
    corners: np.ndarray
    owner: str
    occurrence: str

    def local(self, point):
        return self.axes @ (point - self.origin)

    def world(self, coordinates):
        return self.origin + self.axes.T @ coordinates

    def reciprocal(self):
        return replace(self, origin=A_TO_B @ self.origin + B_ORIGIN,
                       axes=self.axes @ A_TO_B.T,
                       corners=self.corners @ A_TO_B.T + B_ORIGIN)


def max_error(left, right):
    return float(np.max(np.linalg.norm(np.asarray(left) - np.asarray(right), axis=-1)))


def read_angle(before, after, axis, pivot):
    if before.owner != after.owner:
        raise ValueError("foreign owner")
    if before.occurrence != after.occurrence:
        raise ValueError("different occurrence")
    for section in (before, after):
        if not np.allclose(section.axes @ section.axes.T, np.eye(3), atol=EPS, rtol=0):
            raise ValueError("non-orthogonal frame")
        if np.linalg.det(section.axes) < 1 - EPS:
            raise ValueError("reflected frame")
        edges = section.corners[[1, 3]] - section.corners[0]
        if not np.allclose(edges / np.linalg.norm(edges, axis=1)[:, None],
                           section.axes[:2], atol=EPS, rtol=0):
            raise ValueError("reversed ordered frame")
    first, second = before.axes[0], after.axes[0]
    if (abs(np.linalg.norm(axis) - 1) > EPS
            or max(abs(axis @ first), abs(axis @ second)) > EPS):
        raise ValueError("nonperpendicular direction or invalid axis")
    rotation = after.axes.T @ before.axes
    predicted = pivot + rotation @ (before.origin - pivot)
    if max_error(rotation @ axis, axis) > EPS or max_error(predicted, after.origin) > EPS:
        raise ValueError("mismatched pivot or translated phase")
    angle = degrees(atan2(axis @ np.cross(first, second), first @ second))
    return angle


def intersect_sections(before, after):
    """Clip the common line against both finite ordered rectangles."""
    normals = np.stack([before.axes[2], after.axes[2]])
    line = np.cross(*normals)
    size = np.linalg.norm(line)
    if size < EPS:
        return None
    line /= size
    offset = [section.axes[2] @ section.origin for section in (before, after)]
    point = np.linalg.solve(np.vstack([normals, line]), [*offset, line @ before.origin])
    lo, hi = -np.inf, np.inf
    for section in (before, after):
        signed = (section.corners - point) @ section.axes[:2].T
        for values, axis in zip(signed.T, section.axes[:2]):
            component = line @ axis
            lower, upper = values.min(), values.max()
            if abs(component) < EPS:
                if not lower - EPS <= 0 <= upper + EPS:
                    return None
            else:
                a, b = sorted((lower / component, upper / component))
                lo, hi = max(lo, a), min(hi, b)
    return [point + t * line for t in (lo, hi)] if lo <= hi else None


def cylinder_chord(section, center_xz, radius, height_range):
    """Horizontal finite cylinder chord and clip to the inner Bellows stock."""
    origin = section.origin[[0, 2]]
    direction = section.axes[0, [0, 2]]
    offset = origin - center_xz
    closest = -float(offset @ direction)
    half_squared = radius**2 - float((offset + closest * direction) @ (offset + closest * direction))
    if half_squared < 0 or not height_range[0] <= section.origin[1] <= height_range[1]:
        return None
    half = half_squared**.5
    span = [closest - half, closest + half]
    local = [section.local(point)[0] for point in section.corners]
    overlap = [max(span[0], min(local)), min(span[1], max(local))]
    return dict(span=span, endpoints=[section.world([x, 0, 0]) for x in span],
                finiteOverlap=overlap if overlap[0] <= overlap[1] else None)


def cut_pair(ray, corners):
    corners = np.asarray(corners)
    ab = np.asarray(ray) @ A_TO_B.T + B_ORIGIN
    boundary_b = corners @ A_TO_B.T + B_ORIGIN
    a = window_cut(*ray, corners)
    reverse = window_cut(*ray[::-1], corners)
    b = window_cut(*ab, boundary_b)
    for result in (reverse, b):
        assert a["inside"] == result["inside"]
        assert a["within_segment"] == result["within_segment"]
        assert abs(a["margin"] - result["margin"]) < EPS
    assert abs(a["t"] + reverse["t"] - 1) < EPS
    assert abs(a["t"] - b["t"]) < EPS
    return dict(A=a, reverseA=reverse, B=b)


def finite_sections(source):
    ray = np.array(source["squares"]["optics"]["common_ray"])
    rows = source["bellows"]["bellows"]
    low, high = np.array(source["world"]["six"])
    center_xz = ((low + high) / 2)[[0, 2]]
    radius = (high[0] - low[0]) / 2
    sections = [
        Section(np.array(row["reference"]), np.array(row["basis"]), np.array(row["section"][:4]),
                "public Bellows source, owner unbound", "filed Bellows four-section comparison")
        for row in rows
    ]
    before, after = sections[:2]
    rotation = after.axes.T @ before.axes
    translation = after.origin - rotation @ before.origin
    # Fit the catalogue's fixed line in the horizontal plane. Test it on the later sections.
    pivot = np.empty(3)
    pivot[1] = before.origin[1]
    horizontal = np.ix_([0, 2], [0, 2])
    pivot[[0, 2]] = np.linalg.solve((np.eye(3) - rotation)[horizontal], translation[[0, 2]])
    reverse_pivot = A_TO_B @ pivot + B_ORIGIN
    profiles = []
    for section, row in zip(sections, rows):
        inner = cut_pair(ray, section.corners)
        outer = cut_pair(ray, row["opening"])
        native_outer = cut_pair(np.array(row["sight"]), row["opening"])
        occlusion = row["nativeOcclusion"]
        obstacle_residual = None if occlusion is None else max_error(native_outer["A"]["point"], occlusion)
        if row["angle"] == 12:
            assert obstacle_residual is not None and obstacle_residual < EPS
            assert native_outer["A"]["inside"] and native_outer["A"]["within_segment"]
        chord = cylinder_chord(section, center_xz, radius, [low[1], high[1]])
        reciprocal = section.reciprocal()
        residual = max_error([section.world(section.local(point)) for point in section.corners],
                             section.corners)
        assert max_error((reciprocal.corners - B_ORIGIN) @ A_TO_B, section.corners) < EPS
        label = row["angle"]
        signed = read_angle(before, section, UP, pivot)
        reverse = read_angle(reciprocal, before.reciprocal(), A_TO_B @ UP, reverse_pivot)
        assert abs(signed - label) < EPS and abs(signed + reverse) < EPS and residual < EPS
        profiles.append(dict(angle=signed, sourceAngle=label, reverseB=reverse, origin=section.origin,
                             originB=reciprocal.origin, axes=section.axes, axesB=reciprocal.axes,
                             corners=section.corners, openingCorners=row["opening"],
                             nativeSight=row["sight"], nativeOuter=native_outer, archivedOcclusion=occlusion,
                             occlusionResidual=obstacle_residual, inner=inner, outer=outer,
                             cylinderChord=chord, maxRoundTrip=residual))
    assert [x["inner"]["A"]["within_segment"] for x in profiles] == [True, False, False, False]
    assert [x["outer"]["A"]["inside"] for x in profiles] == [True, True, False, False]
    transported = [after.world(before.local(point)) for point in before.corners]
    restored = [before.world(after.local(point)) for point in transported]
    assert max_error(restored, before.corners) < EPS
    shared = intersect_sections(before, after)
    assert shared is None
    crossing_control = replace(after, origin=before.origin, corners=np.array(transported)
                               + before.origin - after.origin)
    positive = intersect_sections(before, crossing_control)
    assert positive is not None and abs(max_error(*positive) - .62) < EPS
    remote = intersect_sections(before, replace(crossing_control,
        corners=crossing_control.corners - 10 * UP, origin=crossing_control.origin - 10 * UP))
    assert remote is None
    pairs = []
    for first, second in zip(sections, sections[1:]):
        angle = read_angle(first, second, UP, pivot)
        reverse = read_angle(second.reciprocal(), first.reciprocal(),
                             A_TO_B @ UP, reverse_pivot)
        assert abs(angle - 12) < EPS and abs(angle + reverse) < EPS
        pairs.append(dict(signedDegrees=angle, reverseB=reverse,
                          finiteCommonLine=intersect_sections(first, second)))
    assert all(pair["finiteCommonLine"] is None for pair in pairs)

    controls = {}
    flip = np.diag([-1, 1, 1])
    cases = [
        ("different occurrence", replace(after, occurrence="other"), UP, pivot),
        ("foreign owner", replace(after, owner="foreign"), UP, pivot),
        ("reflected frame", replace(after, axes=flip @ after.axes), UP, pivot),
        ("reversed ordered frame", replace(after, axes=np.diag([-1, 1, -1]) @ after.axes), UP, pivot),
        ("wrong axis", after, np.array([1, 0, 0]), pivot),
        ("mismatched pivot", after, UP, pivot + np.array([.25, 0, 0])),
        ("axial translation", replace(after, origin=after.origin + .25 * UP), UP, pivot),
    ]
    for expected, candidate, axis, point in cases:
        try:
            read_angle(before, candidate, axis, point)
        except ValueError as refusal:
            message = {"wrong axis": "nonperpendicular direction or invalid axis",
                       "axial translation": "mismatched pivot or translated phase",
                       "mismatched pivot": "mismatched pivot or translated phase"}.get(expected, expected)
            assert str(refusal) == message
            controls[expected] = str(refusal)
        else:
            raise AssertionError(f"accepted {expected}")
    a30_xt = np.array([p["A"] for p in source["rightAngle"]["seam"]])
    a30_axis = a30_xt[1] - a30_xt[0]
    a30_axis /= np.linalg.norm(a30_axis)
    assert abs(a30_axis @ UP) < EPS
    a30_phases = source["rightAngle"]["illustrative_phases"]
    yt = []
    for phase in (a30_phases[0], a30_phases[2]):
        assert phase[0] == "Head" and max_error(np.array(phase[3]), a30_xt) < EPS
        stock = np.array(phase[4])
        direction = stock[3] - stock[0]
        assert abs(direction @ a30_axis) < EPS and abs(np.linalg.norm(direction) - 4) < EPS
        yt.append(direction / np.linalg.norm(direction))
    a30_change = degrees(atan2(a30_axis @ np.cross(*yt), yt[0] @ yt[1]))
    assert abs(a30_change + 45) < EPS
    seam_pivot = a30_xt.mean(axis=0)
    substituted = seam_pivot + rotation @ (before.origin - seam_pivot)
    substitution_error = max_error(substituted, after.origin)
    assert substitution_error > .18
    c0, c1 = before.corners, after.corners
    normal_a, normal_b = before.axes[2], after.axes[2]
    k = np.cross(normal_a, normal_b)
    k /= np.linalg.norm(k)
    support = np.linalg.solve([normal_a, normal_b, k],
                              [normal_a @ c0[0], normal_b @ c1[0], k @ before.origin])
    lower_door = source["survey"]["cylinder"]
    threshold, bearing = map(np.array, (lower_door["threshold"], lower_door["bearing"]))
    trial = np.array([threshold - .15 * bearing, threshold + .15 * bearing])
    direct = cut_pair(trial, lower_door["points"])
    borrowed = [cut_pair(trial, section.corners) for section in sections[:2]]
    assert direct["A"]["inside"] and abs(direct["A"]["t"] - .5) < EPS
    assert all(not cut["A"]["within_segment"] and not cut["A"]["inside"] for cut in borrowed)
    pad_source = source["pads"]["sections"]
    pads = {}
    for name in ("ground_first", "bellows_first"):
        tests = []
        for row in pad_source[name]:
            chain = np.array(row["A"])
            signed = chain @ A_TO_B.T + B_ORIGIN
            assert max_error(signed, row["B"]) < EPS and max_error(signed[::-1], row["B_return"]) < EPS
            tests.append(dict(points=row, length=float(np.linalg.norm(np.diff(chain, axis=0), axis=1).sum())))
        pads[name] = tests
    pads.update({name: pad_source[name] for name in (
        "pointing_A", "pointing_B", "native_both_pad_points", "physical_common_mount")})
    return dict(profiles=profiles, pairs=pairs, owner=before.owner, occurrence=before.occurrence, ray=ray,
                pivot=pivot, pivotB=reverse_pivot, axis=UP, axisB=A_TO_B @ UP,
                originDisplacement=after.origin - before.origin, affineTranslation=translation,
                rotation=rotation, roundTrip=max_error(restored, before.corners),
                commonSupportingLine=dict(point=support, direction=k),
                finiteCommonLine=shared, coLocatedControl=positive, remoteControl=remote,
                a30XT=a30_xt, a30Axis=a30_axis, a30YT=yt, a30IllustrativeChange=a30_change,
                a30SubstitutionError=substitution_error, controls=controls,
                cylinder=dict(centerXZ=center_xz, radius=radius, height=[low[1], high[1]],
                              scope="archived SIX cylinder envelope"),
                lowerDoor=dict(source=lower_door, segment=trial, ownCut=direct, bellowsCuts=borrowed),
                pads=pads)


def frozen_gallery(atlas):
    low, high = np.array(atlas["native"]["eight"])
    camera = atlas["native"]["a"]
    doors, nodes = [], []
    for key, bug in sorted(atlas["bugs"].items(), key=lambda item: item[1]["selection"]["regular"]):
        number = int(key.split("/")[-1])
        corners = np.array([point["A"] for point in bug["door"]])
        doors.append(dict(id=key, number=number, regularDegrees=bug["selection"]["regular"],
                          surveyYaw=bug["survey_yaw"], center=np.mean(corners, axis=0),
                          boundary=corners, post=bug["post"]["A"]))
        for ring in ("T", "W"):
            row = bug[ring]
            center, foot, head = (np.array(row[name]["A"])
                                  for name in ("structural_center", "foot", "head"))
            door = np.mean(corners, axis=0)
            assert abs(foot[1] - center[1]) < EPS
            assert abs(max_error(foot, center) - 3) < EPS and max_error(head - foot, [0, 3, 0]) < EPS
            margin = float(np.min(np.minimum(head - low, high - head)))
            nodes.append(dict(id=f"{ring}{number:02d}", door=key, center=center, foot=foot, head=head,
                              edges=[dict(line=[center, foot], offset=foot - center),
                                     dict(line=[foot, head], offset=head - foot)],
                              toSurveyDoor=door-head, margin=margin, eligible=margin >= -EPS,
                              mount=bug["mount"], ward=None, actualLight=None,
                              trialCuts={name: row[name]["cuts"]["/02"]
                                         for name in ("eye_to_bug", "light_to_bug", "toward_door")}))
    assert [node["id"] for node in nodes if not node["eligible"]] == ["W01", "W03", "T07"]
    assert [(node["id"], name) for node in nodes for name, cut in node["trialCuts"].items()
            if cut["result"] == "HIT"] == [("W01", "toward_door"), ("T07", "eye_to_bug")]
    return dict(doors=doors, nodes=nodes, seat=camera["seat"], tableCamera=camera["camera"],
                fixedStanchion=atlas["native"]["fixed"]["post"], eye=camera["eye"], light=camera["light"],
                frame="common A", owner="public A29 fixture, owner unbound", occurrence="A29 furnished geometry",
                envelope=[low, high])


def encode(value):
    if isinstance(value, (np.ndarray, np.generic)):
        return value.tolist()
    raise TypeError(type(value))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--write", action="store_true", help="refresh the ledger and embedded plate readouts")
    args = parser.parse_args()
    source = {name: from_git(*ref) for name, ref in FILES.items()}
    sections = finite_sections(source)
    gallery = frozen_gallery(source["bars"])
    evidence = dict(sources=FILES, sections=sections, gallery=gallery)
    ledger = json.dumps(evidence, default=encode, indent=2, allow_nan=False) + "\n"
    plan = {key: gallery[key] for key in ("doors", "seat", "tableCamera", "eye", "light", "envelope")}
    plan["nodes"] = [{key: node[key] for key in ("id", "door", "edges", "head", "margin", "eligible")}
                     for node in gallery["nodes"]]
    views = [dict(sourceAngle=row["sourceAngle"], corners=row["corners"], reverseB=row["reverseB"],
                  cylinderChord=row["cylinderChord"], inner={"A": row["inner"]["A"]},
                  outer={"A": row["outer"]["A"]}) for row in sections["profiles"]]
    display = dict(gallery=plan, sections=dict(profiles=views, ray=sections["ray"],
                                               cylinder=sections["cylinder"]))
    html_path = FOLDER / "cr175-paired-sections.html"
    html = html_path.read_text()
    packet = json.dumps(display, default=encode, allow_nan=False, separators=(",", ":")).replace("<", "\\u003c")
    prepared, count = re.subn(r'(<script type="application/json" id="evidence">).*?(</script>)',
                              lambda m: m[1] + packet + m[2], html, flags=re.S)
    assert count == 1
    ledger_path = FOLDER / "cr175-paired-sections.json"
    if args.write:
        ledger_path.write_text(ledger)
        html_path.write_text(prepared)
    else:
        assert ledger_path.read_text() == ledger and html == prepared, "recorded outputs differ from replay"
    print("CR-175 finite sections, inverse and refusal controls; eight ordered doors; sixteen alternative nodes")


if __name__ == "__main__":
    main()
