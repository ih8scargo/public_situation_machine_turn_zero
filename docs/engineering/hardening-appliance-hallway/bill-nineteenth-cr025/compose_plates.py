"""Draw the CR-025 native attachment Plates from the two-build common witness."""

import json
from argparse import ArgumentParser
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.backends.backend_pdf import PdfPages
from matplotlib.patches import Rectangle

BLUE = "#214f73"
RED = "#a53730"
GREEN = "#257464"
INK = "#202e39"


def draw(ax, points, dims, label, color, **options):
    h, v = dims
    ax.plot([p[h] for p in points], [p[v] for p in points],
            label=label, color=color, linewidth=1.6, **options)


def frame(ax, dims, title):
    ax.set_title(title, loc="left", fontsize=12, color=INK)
    ax.set_xlabel("XYZ"[dims[0]] + " (extents)")
    ax.set_ylabel("XYZ"[dims[1]] + " (extents)")
    ax.set_aspect("equal", adjustable="datalim")
    ax.grid(color="#dfebf0", linewidth=0.6, zorder=0)
    ax.set_axisbelow(True)


def page(title, source):
    figure, axes = plt.subplots(1, 2, figsize=(11.7, 8.3))
    figure.subplots_adjust(left=.09, right=.95, bottom=.29, top=.79, wspace=.32)
    figure.text(.09, .91, title, fontsize=22, fontweight="bold", color=INK)
    figure.text(.09, .055, source, fontsize=9, color=INK, linespacing=1.6,
                verticalalignment="bottom")
    return figure, axes


def finish(pdf, figure, axes):
    for ax in axes:
        ax.legend(loc="upper center", bbox_to_anchor=(.5, -.15),
                  frameon=False, fontsize=8, ncol=2)
    pdf.savefig(figure)
    plt.close(figure)


def rail_plate(pdf, evidence):
    figure, axes = page(
        "01   EIGHT and the finite Rail chord",
        "Sources  ·  source-world.json#/eight  ·  third/rail-source.json#/samples/40 and /168\n"
        "EIGHT edge = 8. Spatial Rail chord = 7.190777282. Face exit at t = .555732484.\n"
        "The +X overrun is 3.1 in both charts. The signed endpoints and vectors are in the witness."
    )
    for ax, chart, dims in zip(axes, "AB", [(0, 2), (0, 1)]):
        values = evidence["charts"][chart]
        h, v = dims
        a, b = values["eight_opposite_corners"]
        ax.add_patch(Rectangle((min(a[h], b[h]), min(a[v], b[v])),
                               abs(b[h]-a[h]), abs(b[v]-a[v]),
                               facecolor="#e9f2f5", edgecolor=BLUE, linewidth=1))
        draw(ax, values["eight_x_edge"], dims, "World +X edge", BLUE)
        draw(ax, values["rail_endpoints"], dims, "Rail chord", RED, marker="o", markersize=4)
        cross = values["rail_positive_x_face_crossing"]
        draw(ax, [cross], dims, "Finite face exit", GREEN, marker="s", markersize=6)
        for point, label, offset in zip(values["rail_endpoints"], ["/040", "/168"],
                                         [(-12, 10), (-10, 10)]):
            ax.annotate(label, (point[h], point[v]), xytext=offset, textcoords="offset points")
        frame(ax, dims, f"{chart} · registered World plane")
    finish(pdf, figure, axes)


def body_plate(pdf, evidence):
    figure, axes = page(
        "02   Sacral pivot, Cushion and closed Pan",
        "Sources  ·  TraversalingPurchase.medium/0  ·  EmbodiedRegarding.read/4\n"
        "ConjointZero.cushion_probe/2 and seat_pan/1  ·  SeatEqualization.read/1\n"
        "The prepared contact ray enters the Cushion face. Two triangle margins are negative.\n"
        "Station /24 refuses the closed Pan with signed margin −.15."
    )
    body = evidence["body"]["A"]
    rest = body["opening"]
    left, right = evidence["seat_air"]["airCourse"]["cushionTrial"]
    ax = axes[0]
    ax.add_patch(Rectangle((left[0], left[2]), right[0]-left[0], right[2]-left[2],
                           facecolor="#e9f2f5", edgecolor=BLUE, label="Cushion upper face"))
    triangle = evidence["cushion"]["projected_support"]
    draw(ax, triangle + triangle[:1], (0, 2), "Projected hip/sacral triangle", GREEN,
         linestyle="--", marker="o", markersize=4)
    draw(ax, [body["cushion_intersection"]], (0, 2), "Cushion incidence", RED, marker="o")
    frame(ax, (0, 2), "A · plan through the Cushion")

    ax = axes[1]
    dims = (2, 1)
    draw(ax, [body["groundward"], rest["sacral"], body["cushion_intersection"]],
         dims, "Groundward / sacral ray", BLUE, marker="o", markersize=4)
    draw(ax, [rest["seat"]], dims, "Seat center", BLUE, marker="s", markersize=5)
    draw(ax, [rest["eye"]["origin"], rest["cross"]], dims, "Eye to prepared Cross",
         GREEN, marker="o", markersize=4)
    stock = body["seat_pan"]["closed_stock"]
    draw(ax, stock["face"] + stock["face"][:1], dims, "Closed Pan lower face", INK)
    draw(ax, [stock["refusal"]["point"]], dims, "/24 refusal", RED, marker="x")
    frame(ax, dims, "A · bodily elevation")
    finish(pdf, figure, axes)


def steering_plate(pdf, evidence):
    figure, axes = page(
        "03   Wheel, Bar and finite separation",
        "Sources  ·  CR-019 tenth-witness.json#/pathsA/historical_wheel_cap, transverse_bar and working_seam\n"
        "Nearest finite A offset from Horn to Bar is (0, −.4, +1.36) with norm 1.417603612.\n"
        "The extended source axes have .4 clearance. A coupled station requires its own signed receiver."
    )
    values = evidence["steering"]["A"]
    for ax, dims, title in zip(axes, [(0, 2), (2, 1)], ["A · plan", "A · elevation"]):
        for key, label, color, style in [
            ("working_seam", "Working S-E-A-M", BLUE, ":"),
            ("transverse_bar", "Transverse Bar", BLUE, "-"),
            ("wheel_cap", "Wheel toward Horn", GREEN, "-"),
            ("nearest_finite_pair", "Nearest finite pair", RED, "--"),
        ]:
            draw(ax, values[key], dims, label, color, linestyle=style, marker="o", markersize=4)
        frame(ax, dims, title)
    finish(pdf, figure, axes)


def footing_plate(pdf, workshop):
    figure, axes = page(
        "04   Little ROUNDING Footing candidates",
        "Sources  ·  CR-024 ready-witness.json#/workshop_footings/finite_sections\n"
        "Workshop needle-collar evidence.json  ·  Native Snail coil sections /12 and /24\n"
        "Both prepared squares measure .25 × .25. Finite margins are +.064501791 and +.071252600.\n"
        "Each plane has a distinct native elevation. Mounted support remains open."
    )
    for ax, chart, dims in zip(axes, "AB", [(0, 2), (0, 1)]):
        for item, color in zip(workshop["finite_sections"], [BLUE, GREEN]):
            corners = item[f"corners_{chart}"]
            office = item["source"].split("/")[-1]
            draw(ax, corners + corners[:1], dims, f"/{office} finite outline", color)
            draw(ax, [item[f"center_{chart}"]], dims, f"/{office} source center",
                 color, marker="o", markersize=4)
        frame(ax, dims, f"{chart} · projected footing outlines")
    finish(pdf, figure, axes)


if __name__ == "__main__":
    directory = Path(__file__).resolve().parent
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=directory / "attachment-plates.pdf")
    args = parser.parse_args()
    data = json.loads((directory / "attachment-witness.json").read_text())
    workshop_path = directory.parent / "bill-nineteenth-cr024" / "ready-witness.json"
    workshop = json.loads(workshop_path.read_text())["workshop_footings"]
    with PdfPages(args.output, metadata={
        "Title": "CR-025 · Human Body Model Attachment Plates",
        "Author": "Bill Green the Nineteenth",
        "CreationDate": None,
    }) as document:
        rail_plate(document, data)
        body_plate(document, data)
        steering_plate(document, data)
        footing_plate(document, workshop)
