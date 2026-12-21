"""Replay the CR-151 comparator matrix and render its orthographic plate."""

import argparse
import csv
import json
import math
from pathlib import Path
import subprocess

EXECUTABLE = "2b04a1142824c9583ad2324a80963d391bcd0feb"
SOURCE = "priv/grounding/twentieth/lawful-relationings.json"
CENTER = (15, 3, 0)
BEARING = (0, 0, 1)
TOLERANCE = 1e-12
FACE_NAMES = ("Grounded HERE", "Constitutional HERE", "Monitor FOUR", "Placed Field Side")
CORNER_LOCAL = ((-2, -2, 0), (2, -2, 0), (2, 2, 0), (-2, 2, 0))


def plus(a, b):
    return tuple(x + y for x, y in zip(a, b, strict=True))


def minus(a, b):
    return tuple(x - y for x, y in zip(a, b, strict=True))


def dot(a, b):
    return math.fsum(x * y for x, y in zip(a, b, strict=True))


def cross(a, b):
    x, y, z = a
    u, v, w = b
    return (y*w - z*v, z*u - x*w, x*v - y*u)


def unit(a):
    return tuple(x / math.hypot(*a) for x in a)


def local(delta, frame):
    return tuple(dot(axis, delta) for axis in frame)


def world(coordinates, frame):
    return tuple(dot(coordinates, column) for column in zip(*frame))


def triplet(values):
    return " ".join(f"{0 if abs(x) < 1e-14 else x:.15g}" for x in values)


def read_source():
    return json.loads(subprocess.check_output(["git", "show", f"{EXECUTABLE}:{SOURCE}"]))


def require_close(left, right):
    assert math.dist(left, right) < TOLERANCE, (left, right)


def matrix(filed, native):
    chart = filed["chart"]
    basis_b = chart["basis"]
    assert dot(cross(*basis_b[:2]), basis_b[2]) == 1
    center_b = plus(chart["table"], world(minus(CENTER, chart["native"]), basis_b))
    def to_b(point):
        return plus(center_b, world(minus(point, CENTER), basis_b))

    def to_a(point):
        return plus(CENTER, local(minus(point, center_b), basis_b))
    require_close(native["center"], CENTER)
    require_close(native["bearing"]["direction"], BEARING)
    assert native["appointment"] == "inscription-letter-13" and native["fraction"] == 0.5
    assert native["contrary"]["id"] == "inscription-letter-5"
    assert [row["signed"] for row in native["boundaries"]] == list(range(-8, 9))

    for mounted in native["mount"].values():
        hit = mounted["placement_bearing"]["hit"]
        assert hit["parameter"] < 0 and not hit["inside"]
        assert mounted["placement"]["mounted"] is None
        assert mounted["actual_return"]["finite_line"] is None
        assert mounted["locking"]["operative"] is None
        for tine in mounted["placement"]["tines"]:
            assert tine["segment"]["reciprocal"] == list(reversed(tine["segment"]["endpoints"]))
            assert tine["inverse_residual"] < TOLERANCE

    rows = []
    for i, face in enumerate(filed["squares"]):
        origin = face["center"]
        first, second, _, fourth, closed = face["boundary"]
        assert first == closed
        u = unit(minus(second, first))
        v = unit(minus(fourth, first))
        n = cross(u, v)
        assert abs(dot(u, v)) < TOLERANCE and abs(dot(n, n) - 1) < TOLERANCE
        frame_a = u, v, n
        frame_b = tuple(world(axis, basis_b) for axis in frame_a)
        origin_b = to_b(origin)
        for side, expected_origin, expected_frame in (("A", origin, frame_a), ("B", origin_b, frame_b)):
            source = native["charts"][side][i]
            assert source["id"] == face["id"] and source["mounted_receiver"] is None
            require_close(source["origin"], expected_origin)
            for native_axis, expected_axis in zip(source["basis"], expected_frame, strict=True):
                require_close(native_axis, expected_axis)

        for j, (p, expected_local) in enumerate(zip(face["boundary"][:4], CORNER_LOCAL, strict=True)):
            pb = to_b(p)
            delta_a = minus(p, CENTER)
            delta_b = minus(pb, center_b)
            face_local_a = local(minus(p, origin), frame_a)
            face_local_b = local(minus(pb, origin_b), frame_b)
            p_from_face = plus(origin, world(face_local_a, frame_a))
            pb_from_face = plus(origin_b, world(face_local_b, frame_b))
            residual_a = max(math.dist(p_from_face, p), math.dist(to_a(pb_from_face), p))
            residual_b = max(math.dist(pb_from_face, pb), math.dist(to_b(p_from_face), pb))
            assert max(residual_a, residual_b) < TOLERANCE
            require_close(face_local_a, expected_local)
            require_close(face_local_b, expected_local)
            for side, coordinate in (("A", p), ("B", pb)):
                slot = native["charts"][side][i]["candidates"][j]
                assert slot["boundary_index"] == j + 1 and slot["resolutioning"] is None
                require_close(slot["point"], coordinate)
                require_close(slot["local"], expected_local)
                require_close(slot["inverse"], p)
                assert slot["residual"] < TOLERANCE

            rows.append({
                "executable": EXECUTABLE,
                "face": face["id"],
                "source": f"{SOURCE}#/squares/{i}/boundary/{j}",
                "card_corner": f"C{j+1}",
                "corner_A": triplet(p), "corner_B": triplet(pb),
                "center_to_corner_A": triplet(delta_a), "center_to_corner_B": triplet(delta_b),
                "center_to_origin_A": triplet(minus(origin, CENTER)),
                "center_to_origin_B": triplet(minus(origin_b, center_b)),
                "face_local_A": triplet(face_local_a), "face_local_B": triplet(face_local_b),
                "A_U": triplet(u), "A_V": triplet(v), "A_N": triplet(n),
                "B_U": triplet(frame_b[0]), "B_V": triplet(frame_b[1]), "B_N": triplet(frame_b[2]),
                "A_reverse_residual": f"{residual_a:.3g}", "B_reverse_residual": f"{residual_b:.3g}",
                **dict.fromkeys(("owner", "Holding", "File", "Slate", "TERM", "preceding_TURN",
                    "Road_address", "owner_local_source_revision", "receiver_revision", "phase",
                    "mounted_CENTER", "independent_Bearing", "transverse_axis", "left_contact",
                    "right_contact", "operative_face_to_CENTER", "finite_receiver", "clearance",
                    "operative_traversal", "operative_Resolutioning"), "NIL"),
                "native_consumption": "AtRestOutreading braining_stemming.charts comparator, matched in A and B",
                "disposition": "YELLOW: filed native comparator only. Supported same-occurrence joint absent.",
            })

    field = filed["squares"][-1]
    substitutions = [math.dist(a, b) for a, b in zip(field["boundary"][:4], field["sourceBoundary"][:4])]
    assert [round(distance, 9) for distance in substitutions] == [
        3.905037400, 3.905037400, 4.973440248, 4.973440248
    ]
    for face in filed["squares"]:
        _, c2, _, c4 = face["boundary"][:4]
        assert math.isclose(math.dist(c2, c4), math.sqrt(32), abs_tol=TOLERANCE)
    shifted = plus(CENTER, (0, 1, 0))
    assert math.isclose(math.dist(plus(shifted, minus(first, CENTER)), first), 1)
    x_extents = [CENTER[0] - max(p[0] for p in face["boundary"]) for face in filed["squares"]]
    assert BEARING[0] == 0 and x_extents == [10, 10, 10, 7]
    print("Historical +Z line lower bounds on face distance (X only):", x_extents, "EX-TENTS.")
    return rows


def plot(faces, output):
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt

    colors = ("#265d97", "#7b3e91", "#017b71", "#99600c")
    plt.rcParams.update({"svg.hashsalt": "psm-cr151", "font.family": "DejaVu Sans"})
    fig, axes = plt.subplots(1, 3, figsize=(12.7, 4.5), layout="constrained")
    fig.suptitle("CR-151 · U13 ONE CENTER and four filed face origins", fontsize=16)
    for axis, (horizontal, vertical, title) in zip(
            axes, ((0, 2, "Plan"), (0, 1, "Elevation"), (2, 1, "Transverse")), strict=True
    ):
        for face, color, label in zip(faces, colors, FACE_NAMES, strict=True):
            points = face["boundary"]
            x, y = face["center"][horizontal], face["center"][vertical]
            axis.plot([p[horizontal] for p in points], [p[vertical] for p in points],
                      color=color, linewidth=1.7, alpha=0.82, label=label)
            axis.plot(x, y, "o", color=color, markersize=6)
        x, y = CENTER[horizontal], CENTER[vertical]
        axis.plot(x, y, marker="*", color="#171c27", markersize=12, label="Historical U13 CENTER")
        if horizontal == 2 or vertical == 2:
            tip = x + BEARING[horizontal], y + BEARING[vertical]
            axis.plot(*tip, marker=".", alpha=0)
            axis.annotate("", xy=tip, xytext=(x, y),
                          arrowprops={"arrowstyle": "->", "color": "#171c27", "linewidth": 1.4})
        else:
            axis.annotate("+Z out of plane", (x, y), xytext=(-4, 10),
                          textcoords="offset points", ha="right", fontsize=8)
        axis.set(title=title, xlabel=f"{'XYZ'[horizontal]} (EX-TENTS)", ylabel=f"{'XYZ'[vertical]} (EX-TENTS)",
                 aspect="equal")
        axis.grid(alpha=0.22)
        axis.margins(0.14)
    handles, labels = axes[0].get_legend_handles_labels()
    fig.legend(handles, labels, loc="outside lower center", ncols=5, frameon=False, fontsize=8)
    fig.text(0.5, 0.91, "Chart A · filed geometry · arrow shows one unit of historical +Z",
             ha="center", fontsize=9, color="#424956")
    fig.savefig(output, metadata={"Date": None, "Description": "Source comparison. Operative mounting and all resolutionings remain NIL."})
    plt.close(fig)
    if output.suffix == ".svg":
        output.write_text("\n".join(line.rstrip() for line in output.read_text().splitlines()) + "\n")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("native_json", type=Path)
    parser.add_argument("output", type=Path, help="Existing directory for the CSV matrix and SVG plate")
    args = parser.parse_args()
    source = read_source()
    rows = matrix(source, json.loads(args.native_json.read_text()))
    with (args.output / "one-center-cr151-xxvi.csv").open("w", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=rows[0], lineterminator="\n")
        writer.writeheader()
        writer.writerows(rows)
    plot(source["squares"], args.output / "one-center-cr151-xxvi.svg")
    for side in ("A", "B"):
        print(f"{side}-first max residual: {max(float(row[f'{side}_reverse_residual']) for row in rows):.3g}")
    print(f"{len(rows)} filed slots checked in both charts. All operative Resolutionings and receivers NIL.")


if __name__ == "__main__":
    main()
