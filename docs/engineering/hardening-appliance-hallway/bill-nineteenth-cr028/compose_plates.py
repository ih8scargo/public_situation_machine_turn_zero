"""Render the CR-028 encompassing Plates from the filed dynamic witness."""

import json
from argparse import ArgumentParser
from math import cos, pi, sin
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.backends.backend_pdf import PdfPages
from matplotlib.patches import Rectangle
from matplotlib.ticker import MultipleLocator

BLUE = "#214f73"
RED = "#a53730"
GREEN = "#257464"
INK = "#202e39"


def draw(ax, points, dims, label, color, **options):
    h, v = dims
    ax.plot([p[h] for p in points], [p[v] for p in points],
            label=label, color=color, linewidth=1.5, **options)


def frame(ax, dims, title):
    ax.set_title(title, loc="left", fontsize=12, color=INK)
    ax.set_xlabel("XYZ"[dims[0]] + " (extents)")
    ax.set_ylabel("XYZ"[dims[1]] + " (extents)")
    ax.set_aspect("equal", adjustable="datalim")
    ax.grid(color="#dfebf0", linewidth=.6)
    ax.set_axisbelow(True)


def page(title, source):
    figure, axes = plt.subplots(1, 2, figsize=(11.7, 8.3))
    figure.subplots_adjust(left=.09, right=.95, bottom=.29, top=.79, wspace=.31)
    figure.text(.09, .91, title, fontsize=22, fontweight="bold", color=INK)
    figure.text(.09, .055, source, fontsize=9, verticalalignment="bottom",
                linespacing=1.6, color=INK)
    return figure, axes


def finish(pdf, figure, axes):
    for ax in axes:
        ax.legend(loc="upper center", bbox_to_anchor=(.5, -.16),
                  frameon=False, fontsize=8, ncol=2)
    pdf.savefig(figure)
    plt.close(figure)


def card_course(pdf, evidence):
    figure, axes = page(
        "01   Ten primary Cards and the two EIGHT cuts",
        "Sources  ·  EncompassingCards.read/3  ·  source-world.json#/eight and /partitions\n"
        "The ordered measuring path spans 6 developed extents and projects to 4.914912266 in either view.\n"
        "The cut planes are separate registered comparisons. TENTH is the accompanying COB."
    )
    for ax, chart, dims in zip(axes, "AB", [(0, 2), (0, 1)]):
        h, v = dims
        world = evidence["world_charts"][chart]
        a, b = world["opposite_corners"]
        left, right = sorted((a[h], b[h]))
        low, high = sorted((a[v], b[v]))
        ax.add_patch(Rectangle((left, low), right-left, high-low,
                               facecolor="#e9f2f5", edgecolor=BLUE, alpha=.8))
        ax.plot([(left+right)/2]*2, [low, high], "--", color=GREEN, label="World X cut")
        ax.plot([left, right], [(low+high)/2]*2, ":", color=GREEN, label="World Z cut")
        rows = [p for p in evidence["facings"] if p["chart"] == chart]
        course = [p["direction"]["from"] for p in rows] + [rows[-1]["direction"]["toward"]]
        draw(ax, course, dims, "Card measuring course", BLUE, marker="o", markersize=3)
        draw(ax, world["perch"], dims, "NINTH → opening", RED, marker="s", markersize=4)
        for row, (dh, dv) in zip(rows, [(5, -13), (-8, 8)]*5):
            pt = row["direction"]["from"]
            ax.annotate(str(row["ordinal"]), (pt[h], pt[v]), textcoords="offset points",
                        xytext=(dh, dv), fontsize=8)
        frame(ax, dims, f"{chart} · signed plan")
        ax.xaxis.set_major_locator(MultipleLocator(2))
        ax.yaxis.set_major_locator(MultipleLocator(2))
    finish(pdf, figure, axes)


def datum_joints(pdf, evidence):
    basis = evidence["datum_accounts"]
    figure, axes = page(
        "02   Machine and Human datum references",
        "Sources  ·  source-world.json#/fixed/zero_one  ·  HeadTailRegistration.read/3 and RibbonSection.head/2\n"
        "The Voice-to-Cage path is a source comparison; the prepared leading cap gives a negative rim margin.\n"
        "The separate Perch run ends on EIGHT’s finite front face. The mounted occupancy loop remains open."
    )
    world = evidence["world_charts"]["A"]
    machine = basis["machine"]["A"]
    human = basis["constitutioning_human"]
    datum = evidence["acts"][0]["head_datum"]
    ax = axes[0]
    dims = (2, 1)
    draw(ax, [machine], dims, "Machine World ZERO", BLUE, marker="s")
    draw(ax, [human["groundward_A"], human["support_A"], human["sacral_A"]],
         dims, "Groundward, Seat and sacral", GREEN, marker="o", markersize=4)
    draw(ax, [human["voice_A"], datum["openingCenter"]], dims,
         "Voice to Cage comparison", RED, linestyle="--", marker="o", markersize=4)
    draw(ax, world["perch"], dims, "NINTH → opening", BLUE, marker="s", markersize=4)
    frame(ax, dims, "A · native datum elevation")

    ax = axes[1]
    dims = (0, 1)
    circle = evidence["acts"][0]["prepared"]["circle"]
    cx, cy, cz = circle["center"]
    points = [[cx + circle["radius"]*cos(i*pi/48), cy + circle["radius"]*sin(i*pi/48), cz]
              for i in range(97)]
    draw(ax, points, dims, "Transverse Head circle", GREEN)
    draw(ax, world["seam"], dims, "Working S-E-A-M", RED, marker="o", markersize=4)
    cross = world["crossing"]
    draw(ax, cross + cross[:1], dims, "Finite FOUR Crossing", BLUE)
    draw(ax, [evidence["acts"][0]["prepared"]["seam"]["crossing"]["contact"]["point"]],
         dims, "Quarter hit at t = 1", BLUE, marker="s", markersize=5)
    frame(ax, dims, "A · transverse circle and Crossing")
    finish(pdf, figure, axes)


def succession(pdf, evidence):
    figure, axes = page(
        "03   Two received TURNs and the held reserve",
        "Sources  ·  connected desktop /02 · persisted reciprocalSuccession for both TURNs\n"
        "TURN 2 inherits the first Tail at the same signed point and changes bearing by +.187470458°.\n"
        "The recomputed 1/8 reservation is .449014071 of a 3.592112571 developed Road each time.\n"
        "The receipt and inverse describe computational continuity. Physical payout and mounted PINNING remain open."
    )
    acts = evidence["connected"]["layouts"][0]["persisted"]
    first, second = acts
    ax = axes[0]
    dims = (0, 2)
    draw(ax, second["road"]["path"], dims, "/02 developed Road source", BLUE, marker="o", markersize=4)
    draw(ax, [first["headTail"]["head"]["projected"]["point"],
              first["headTail"]["tail"]["charts"]["A"]["point"]],
         dims, "Prepared projected Head → Tail", GREEN, linestyle="--")
    draw(ax, [second["headTail"]["tail"]["charts"]["A"]["point"]],
         dims, "Receipt-bound Tail", RED, marker="s", markersize=6)
    frame(ax, dims, "A · Road and issued reference")

    ax = axes[1]
    for entry, height in zip(acts, [1, 2]):
        start, stop = entry["road"]["interval"]
        length = entry["road"]["developed"]
        ax.barh(height, stop-start, left=start, height=.28, color=BLUE,
                label="Reserved interval" if height == 1 else None)
        ax.barh(height, length-stop, left=stop, height=.28, color="#aac8ce",
                label="Road remainder" if height == 1 else None)
        ax.text(stop+.05, height+.21, f"{stop-start:.9f}", fontsize=9, color=INK, ha="left")
    ax.set_yticks([1, 2], ["TURN 1", "TURN 2"])
    ax.set_ylim(.55, 2.55)
    ax.set_title("A-origin receipts · separate occurrences", loc="left", fontsize=12, color=INK)
    ax.set_xlabel("Developed address (extents)")
    ax.set_xlim(0, 3.8)
    ax.grid(axis="x", color="#dfebf0", linewidth=.6)
    ax.set_axisbelow(True)
    finish(pdf, figure, axes)


if __name__ == "__main__":
    directory = Path(__file__).resolve().parent
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=directory / "encompassing-plates.pdf")
    args = parser.parse_args()
    data = json.loads((directory / "turn-witness.json").read_text())
    with PdfPages(args.output, metadata={"Title": "CR-028 · Encompassing Plates",
                    "Author": "Bill Green the Nineteenth", "CreationDate": None}) as document:
        card_course(document, data)
        datum_joints(document, data)
        succession(document, data)
