"""Reproduce the B-first CR-151 source comparison from pinned Git objects."""
import argparse
import json
from math import dist, sqrt
from pathlib import Path
import re
import subprocess

BUILD = "2b04a1142824c9583ad2324a80963d391bcd0feb"
CARD = "priv/grounding/twentieth/lawful-relationings.json"
ARCH = "lib/public_situation_machine_turn_zero/architecture/"
STORY = ARCH + "seventh_reference.ex"
COIL = "docs/architecture/inspectioning/one-working-machine/operating-witness.json"
HISTORICAL = "lib/public_situation_machine_turn_zero/workshop/inspection.ex"
EPSILON = 1e-12


def source(path):
    return subprocess.check_output(["git", "show", BUILD + ":" + path], text=True)


def add(a, b):
    return tuple(x + y for x, y in zip(a, b, strict=True))


def subtract(a, b):
    return tuple(x - y for x, y in zip(a, b, strict=True))


def scale(a, factor):
    return tuple(x * factor for x in a)


def dot(a, b):
    return sum(x * y for x, y in zip(a, b, strict=True))


def cross(a, b):
    x, y, z = a
    i, j, k = b
    return (y * k - z * j, z * i - x * k, x * j - y * i)


def local(vector, basis):
    return tuple(dot(vector, axis) for axis in basis)


def resolve(coords, basis):
    return tuple(dot(coords, component) for component in zip(*basis, strict=True))


def unit(vector):
    return scale(vector, 1 / sqrt(dot(vector, vector)))


def frame(corners):
    u = unit(subtract(corners[1], corners[0]))
    v = unit(subtract(corners[3], corners[0]))
    assert abs(dot(u, v)) < EPSILON
    return (u, v, cross(u, v))


def comparison():
    stock = json.loads(source(CARD))
    chart = stock["chart"]
    q = chart["basis"]
    assert dist(cross(q[0], q[1]), q[2]) < EPSILON
    assert all(abs(dot(axis, axis) - 1) < EPSILON for axis in q)
    assert all(abs(dot(q[i], q[j])) < EPSILON for i, j in [(0, 1), (0, 2), (1, 2)])

    def to_b(point):
        return add(chart["table"], resolve(subtract(point, chart["native"]), q))

    def to_a(point):
        return add(chart["native"], local(subtract(point, chart["table"]), q))

    historical = re.search(
        r'"inherited_u_reference"\s*=>\s*%\{\s*"origin"\s*=>\s*(\[[^\]]+\]),\s*'
        r'"normal"\s*=>\s*(\[[^\]]+\])', source(HISTORICAL)
    )
    assert historical is not None
    center_a, bearing_a = (json.loads(item) for item in historical.groups())
    center_b = to_b(center_a)
    bearing_b = resolve(bearing_a, q)
    evidence = {
        "build": BUILD,
        "comparison_chart": "B first",
        "card_file": CARD,
        "point_chart_A_to_B": chart,
        "historical_reference": {
            "path": HISTORICAL, "center_A": center_a, "center_B": center_b,
            "bearing_A": bearing_a, "bearing_B": bearing_b,
            "measured_mounted_center": None,
        },
        "binding": {
            "owner": None, "holding": None, "file": None, "slate": None, "term": None,
            "preceding_turn": None, "road_address": None, "receiver_revision": None,
            "phase": None, "bearing": None, "transverse_axis": None,
            "supported_contacts": None, "finite_line": None,
        },
        "faces": [],
    }
    for index, face in enumerate(stock["squares"]):
        assert face["boundary"][0] == face["boundary"][-1]
        corners = list(map(to_b, face["boundary"][:4]))
        origin = to_b(face["center"])
        basis = frame(corners)
        origin_from_center = subtract(origin, center_b)
        comparison_matrix = tuple(local(axis, basis) for axis in q)
        inverse_matrix = tuple(local(axis, q) for axis in basis)
        affine_offset = local(scale(origin_from_center, -1), basis)
        rows = []
        for ordinal, point in enumerate(corners, 1):
            delta = subtract(point, center_b)
            centered = local(delta, q)
            coords = add(affine_offset, resolve(centered, comparison_matrix))
            point_again = add(origin, resolve(coords, basis))
            centered_again = resolve(subtract(coords, affine_offset), inverse_matrix)
            crossing_direction = scale(delta, -1)
            residual = max(
                dist(point_again, point),
                dist(add(center_b, resolve(centered_again, q)), point),
                dist(to_a(point_again), face["boundary"][ordinal - 1]),
                dist(add(point, crossing_direction), center_b),
            )
            assert residual < EPSILON
            assert dist(coords, [(-2, -2, 0), (2, -2, 0), (2, 2, 0), (-2, 2, 0)][ordinal - 1]) < EPSILON
            rows.append({
                "corner": f"C{ordinal}", "boundary_pointer": f"/squares/{index}/boundary/{ordinal - 1}",
                "point_B": point, "point_A": face["boundary"][ordinal - 1],
                "face_local": coords, "center_local": centered,
                "center_to_corner_B": delta, "corner_to_center_B": crossing_direction,
                "residual": residual, "resolutioning": None, "receiver": None,
                "signed_incidence": None, "finite_clearance": None, "phase": None,
            })
        incidence = dot(bearing_b, basis[2])
        historical_ray = {"signed_incidence": incidence, "parameter": None, "uv": None, "inside": None}
        if abs(incidence) > EPSILON:
            parameter = -affine_offset[2] / incidence
            cut = add(center_b, scale(bearing_b, parameter))
            edge_u = subtract(corners[1], corners[0])
            edge_v = subtract(corners[3], corners[0])
            from_c1 = subtract(cut, corners[0])
            uv = [dot(from_c1, edge) / dot(edge, edge) for edge in (edge_u, edge_v)]
            historical_ray.update(parameter=parameter, uv=uv, inside=all(0 < k < 1 for k in uv))
        assert historical_ray["inside"] is not True

        evidence["faces"].append({
            "id": face["id"], "source_revision": BUILD, "boundary_key": "boundary",
            "origin_A": face["center"], "origin_B": origin, "basis_B": basis,
            "center_to_origin_B": origin_from_center, "center_plane_offset": affine_offset[2],
            "center_to_face": {"columns": comparison_matrix, "offset": affine_offset},
            "face_to_center": {"columns": inverse_matrix, "offset": local(origin_from_center, q)},
            "historical_bearing_diagnostic": historical_ray,
            "rows": rows,
        })

    placed = evidence["faces"][-1]
    alternate = list(map(to_b, stock["squares"][-1]["sourceBoundary"][:4]))
    gaps = [dist(point, row["point_B"]) for point, row in zip(alternate, placed["rows"], strict=True)]
    tangent_dot = dot(frame(alternate)[1], placed["basis_B"][1])
    assert all(abs(gap - want) < 1e-8 for gap, want in zip(gaps, [3.905037400] * 2 + [4.973440248] * 2))
    assert abs(tangent_dot) < EPSILON

    crossing = [0, 3, 2, 1, 0]
    route = [placed["rows"][i]["point_B"] for i in crossing]
    legs = [subtract(b, a) for a, b in zip(route, route[1:])]
    reverse = list(reversed(route))
    reverse_legs = [subtract(b, a) for a, b in zip(reverse, reverse[1:])]
    assert all(dist(a, scale(b, -1)) < EPSILON for a, b in zip(reverse_legs, reversed(legs), strict=True))
    assert all(abs(dot(placed["basis_B"][2], leg)) < EPSILON for leg in legs)
    evidence["adverse_controls"] = {
        "field_side_sourceBoundary_B": alternate, "matched_ordinal_gap": gaps, "v_dot": tangent_dot,
        "placed_C2_C4_swap_gap": dist(route[1], route[3]),
        "dihedral_reflection_determinant": dot(cross(placed["basis_B"][1], placed["basis_B"][0]), placed["basis_B"][2]),
        "card_order": ["C1", "C2", "C3", "C4", "C1"],
        "crossing_visit": ["C1", "C4", "C3", "C2", "C1"],
        "reverse_visit": ["C1", "C2", "C3", "C4", "C1"],
        "placed_comparison_forward_legs_B": legs,
        "placed_comparison_reverse_legs_B": reverse_legs,
    }
    inscriptions = re.findall(r'"((?:THIS ONE MACHINE|THE PUBLIC SITUATION MACHINE)[A-Z ]*)"', source(STORY))
    assert len(inscriptions) == 3
    texts = []
    for text in inscriptions:
        letters = text.replace(" ", "")
        k = len(letters) // 2
        center = [letters[:k], letters[k], letters[k + 1:]] if len(letters) % 2 else [letters[:k], "", letters[k:]]
        texts.append({
            "text": text, "word_lengths": [len(word) for word in text.split()],
            "spaces": [i for i, letter in enumerate(text, 1) if letter == " "], "centering": center,
            "physical_binding": None,
        })
    by_text = {record["text"]: record for record in texts}
    plain, altered = inscriptions[:2]
    assert altered[19] == "U" and altered[:19] + altered[20:] == plain
    assert len(altered[:20].replace(" ", "")) == 17
    assert by_text[plain]["centering"][1] == "N"
    assert by_text[altered]["centering"][0][-1] + by_text[altered]["centering"][2][0] == "NE"
    assert by_text[inscriptions[2]]["centering"][1] == "U"
    evidence["lexical"] = {"source": STORY, "records": texts, "added_u": {"letter": 17, "grapheme": 20}}
    coil = json.loads(source(COIL))["assembly"]["coil"]
    pitch = subtract(coil[0], coil[96])
    positions = []
    for index in range(17):
        winding, angular_index = divmod(index, 8)
        sample = 96 - 12 * angular_index
        point = add(coil[sample], scale(pitch, winding))
        signed = index - 8
        assert signed + 8 == index
        positions.append({
            "index": index, "signed": signed, "angular_index": angular_index,
            "sample": sample, "degrees": 45 * index, "point_A": point, "point_B": to_b(point),
        })
    repeated_angular = [positions[index] for index in (0, 8, 16)]
    assert [position["angular_index"] for position in repeated_angular] == [0, 0, 0]
    assert all(dist(subtract(b["point_A"], a["point_A"]), pitch) < EPSILON
               for a, b in zip(repeated_angular, repeated_angular[1:]))
    evidence["separate_centered_course"] = {
        "source": COIL, "intervals": 16, "positions": positions,
        "pitch_A": pitch, "pitch_B": resolve(pitch, q), "face_slot_mapping": None,
    }
    return evidence


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    args.output.write_text(json.dumps(comparison(), indent=2) + "\n")


if __name__ == "__main__":
    main()
