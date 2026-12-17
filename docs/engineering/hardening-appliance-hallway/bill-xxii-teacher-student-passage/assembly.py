"""Validate and draw the public teacher–student engineering evidence."""

import argparse
import json
from pathlib import Path

import matplotlib
import numpy as np

matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.lines import Line2D
from matplotlib.patches import Polygon


TEAL = "#157a78"
INDIGO = "#435793"
AMBER = "#a56217"
RED = "#aa463c"
PLUM = "#834b83"
INK = "#223148"
MUTED = "#687782"


def rotated(p):
    return np.asarray(p)[..., [0, 2, 1]] * [1, 1, -1]


def signed(p):
    return rotated(p) + [3, 5.02, 0.4]


def native(q):
    return np.asarray(q)[..., [0, 2, 1]] * [1, -1, 1] + [-3, 0.4, -5.02]


def validate(lesson, prior, camera):
    teacher, student = lesson["teacher"], lesson["student"]
    assert teacher["frame"] != student["frame"]
    assert teacher["file"]["id"] != student["file"]["id"]
    for record in [teacher, student]:
        assert record["turn"] == 0 and record["material_receipt"] is None
        assert record["needle_loading"]["registered_extent"] is None
        a, b = [record["signed"][chart] for chart in ["A", "B"]]
        for point in ["here", "two"]:
            assert np.allclose(signed(a[point]["point"]), b[point]["point"], atol=1e-12, rtol=0)
        assert np.allclose(signed(a["receiver"]["corners"]), b["receiver"]["corners"], atol=1e-12, rtol=0)
        assert np.allclose(rotated(a["receiver"]["basis"]), b["receiver"]["basis"], atol=1e-12, rtol=0)
    frames_a = teacher["four_squares"]["source_planes"]
    frames_b = student["four_squares"]["source_planes"]
    residual = max(
        np.max(np.abs(native(frames_b[key]["corners"]) - frames_a[key]["corners"]))
        for key in frames_a
    )
    assert residual < 1e-12
    here = np.asarray(frames_a["real_here"]["corners"])
    projection = np.asarray(frames_a["seam_projection"]["corners"])
    seam = here[0]
    # Regard the known seam-quarter comparison about native +X at −90°.
    rotated_here = (here - seam)[..., [0, 2, 1]] * [1, 1, -1] + seam
    assert np.max(np.abs(rotated_here - projection)) < 1e-12
    assert np.array_equal(teacher["locally_prepared_road"]["path"], prior["native"]["road"]["path"])
    marks = "".join(mark["mark"] for mark in teacher["selected_marks"])
    assert marks == lesson["lesson_offer"]["metadata"]["particular"]
    matches = lesson["lesson_offer"]["metadata"]["extent"]
    assert matches == [1, len(teacher["selected_marks"])]
    assert lesson["lesson_offer"]["review"] is None and lesson["lesson_offer"]["receipt"] is None
    bearings = [row["chart_A"]["yaw"] for row in camera["native"]["bearings"]]
    assert len(bearings) == 8
    return float(residual), bearings


def draw_outline(ax, corners, dims, color, style="-", close=True, width=1.45):
    p = np.asarray(corners)
    if close:
        p = np.vstack([p, p[:1]])
    ax.plot(p[:, dims[0]], p[:, dims[1]], style, color=color, lw=width, solid_capstyle="round")


def views(ax, record, dims, labels, title, show_optics=False):
    owner = record["four_squares"]
    source = owner["source_planes"]
    road = np.asarray(record["locally_prepared_road"]["path"])
    if record["chart"] == "B":
        road = signed(road)
    for key, color, style in [
        ("real_here", TEAL, "-"), ("seam_projection", INDIGO, "--"), ("prospective_there", AMBER, ":")
    ]:
        draw_outline(ax, source[key]["corners"], dims, color, style)
    draw_outline(ax, owner["wall_frame"]["upper"], dims, MUTED, "-", width=.85)
    draw_outline(ax, owner["wall_frame"]["lower"], dims, MUTED, "--", width=.85)
    draw_outline(ax, owner["pointer_perimeter"], dims, AMBER, "-.", close=False, width=1.1)
    draw_outline(ax, road, dims, INK, "-", close=False, width=2.1)
    if show_optics:
        optical = owner["regarding"]
        upper = optical["upper"]
        draw_outline(ax, [upper["regard_origin"], upper["target"]], dims, PLUM, "--", close=False)
        draw_outline(ax, [upper["light_origin"], upper["projection"]["point"]], dims, RED, ":", close=False)
        for hit, color, marker in [
            (upper["regard"]["point"], PLUM, "o"),
            (upper["projection"]["point"], RED, "x"),
        ]:
            ax.scatter([hit[dims[0]]], [hit[dims[1]]], c=color, s=34, marker=marker, zorder=9)
        ax.legend(handles=[
            Line2D([], [], color=PLUM, ls="--", label="Eye · finite upper hit"),
            Line2D([], [], color=RED, ls=":", label="Light · outside the upper rim"),
        ], loc="lower right", fontsize=8, frameon=False)
    for obj, color, marker in [
        (owner["seat"], TEAL, "s"), (owner["groundward"], TEAL, "."),
        (owner["prospective_tail_pin"]["point"], RED, "D"), (road[-1], AMBER, "o")
    ]:
        ax.scatter([obj[dims[0]]], [obj[dims[1]]], c=color, s=31, marker=marker, zorder=8)
    ax.set(title=title, xlabel=labels[0] + " (u)", ylabel=labels[1] + " (u)")
    ax.set_aspect("equal", adjustable="datalim")
    ax.margins(.09)


def cage_section(ax, prior):
    limits = prior["fitment"]["needle_and_cage"]
    cage = np.asarray(limits["Cage_opening_A"])
    center = cage.mean(axis=0)
    axes = (cage[1] - cage[0]) / .3, (cage[3] - cage[0]) / .3
    plane = np.cross(*axes)
    source = np.asarray(limits["centered_cage_axis_capacity"]["A_source_frame"]["basis"])
    along, width_axis, depth_axis = source
    project = lambda v: v - along * (plane @ v) / (plane @ along)
    local = lambda p: np.array([p @ axis for axis in axes])
    oblique = np.array([
        local(i*.06*project(width_axis) + j*.005*project(depth_axis))
        for i, j in [(-1, -1), (1, -1), (1, 1), (-1, 1)]
    ])
    half_width, half_depth = .18, .025
    wide = np.array([
        [(i*half_width - j*half_depth)/np.sqrt(2), (i*half_width + j*half_depth)/np.sqrt(2)]
        for i, j in [(-1, -1), (1, -1), (1, 1), (-1, 1)]
    ])
    ax.add_patch(Polygon([local(p - center) for p in cage], closed=True, fill=False, edgecolor=INK, lw=2))
    ax.add_patch(Polygon(wide, closed=True, facecolor=INDIGO, edgecolor=INDIGO, alpha=.20, lw=1.6))
    ax.add_patch(Polygon(oblique, closed=True, facecolor=TEAL, edgecolor=TEAL, alpha=.40, lw=1.6))
    ax.text(0, -.193, "Surveyed shaft misses the mouth by\n2.873398321 u at the plane intercept.",
            va="bottom", ha="center", color=RED, fontsize=9)
    ax.set(xlim=(-.19, .19), ylim=(-.20, .177), aspect="equal",
           title="CAGE mouth · 0.30 × 0.30 u", xlabel="Native U (u)", ylabel="Native V (u)")
    return float(.15 - np.max(np.abs(oblique))), float(.15 - np.max(np.abs(wide)))


def plate(lesson, prior, output):
    fig, axes = plt.subplots(2, 2, figsize=(12, 10.4), layout="constrained")
    fig.set_facecolor("#fcfcfa")
    for ax in axes.flat:
        ax.set_facecolor("#fcfcfa")
        ax.grid(True, color="#e1e6e6", linewidth=.55)
        ax.set_axisbelow(True)
        ax.spines[["right", "top"]].set_visible(False)
        ax.tick_params(labelsize=8)
    views(axes[0, 0], lesson["teacher"], (0, 2), ("X", "Z"), "A · teacher native plan")
    views(axes[0, 1], lesson["student"], (0, 1), ("X", "Y"), "B · student own native plan")
    views(axes[1, 0], lesson["teacher"], (0, 1), ("X", "Y"), "A · elevation and shared Wall / Frame", show_optics=True)
    clearances = cage_section(axes[1, 1], prior)
    legend = [
        Line2D([], [], color=TEAL, label="ONE · real HERE / Seat"),
        Line2D([], [], color=INDIGO, ls="--", label="TWO · owner-local seam projection"),
        Line2D([], [], color=AMBER, ls=":", label="THREE · prospective THERE"),
        Line2D([], [], color=AMBER, ls="-.", label="FOUR · filed pointer perimeter control"),
        Line2D([], [], color=INK, label="Prepared authored Road"),
        Line2D([], [], color=RED, marker="D", linestyle="", label="Prospective Tail PINNING"),
        Line2D([], [], color=TEAL, lw=4, alpha=.55, label=".12 × .01 oblique comparator"),
        Line2D([], [], color=INDIGO, lw=4, alpha=.35, label=".36 × .05 diagonal comparator"),
    ]
    for location in [(0, 0), (1, 1)]:
        handles = legend[:6] if location == (0, 0) else legend[6:]
        axes[location].legend(handles=handles, fontsize=8, loc="upper center",
                              bbox_to_anchor=(.5, -.15), frameon=False, ncols=2)
    fig.suptitle("Teacher–Student Fitted Passage · TURN ZERO\nDistinct owners, common chart law, unregistered loaded contact",
                 color=INK, fontsize=17)
    fig.savefig(output, dpi=180)
    plt.close(fig)
    return clearances


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("native", type=Path)
    parser.add_argument("ordinary", type=Path)
    parser.add_argument("prior", type=Path)
    parser.add_argument("camera", type=Path)
    parser.add_argument("evidence", type=Path)
    parser.add_argument("figure", type=Path)
    args = parser.parse_args()
    lesson, ordinary, prior, camera = [
        json.loads(path.read_text()) for path in [args.native, args.ordinary, args.prior, args.camera]
    ]
    residual, bearings = validate(lesson, prior, camera)
    for key in ["teacher", "student"]:
        assert ordinary[key]["frame"] == lesson[key]["frame"]
        assert ordinary[key]["file"] == lesson[key]["file"]
    oblique, diagonal = plate(lesson, prior, args.figure)
    assert oblique > 0 and diagonal > 0
    lesson["ordinary"] = ordinary
    lesson["fitment_replay"] = {
        "inherited_geometry_verified_same_prepared_road": True,
        "chart_point_inverse_max_abs_residual": residual,
        "native_eight_yaws": bearings,
        "oblique_12_by_01_minimum_edge_clearance": oblique,
        "diagonal_36_by_05_minimum_edge_clearance": diagonal,
        "whole_cubical_adverse_role": "comparison only",
        "actual_loaded_same_occurrence_dimensions": None,
        "actual_through_and_terminal_support": None,
    }
    output = json.dumps(lesson, indent=2, ensure_ascii=False) + "\n"
    assert "WITHHELD TEACHER KEY" not in output and "PRIVATE STUDENT NOTES" not in output
    args.evidence.write_text(output)


if __name__ == "__main__":
    main()
