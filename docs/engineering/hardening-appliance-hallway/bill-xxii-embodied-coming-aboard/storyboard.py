"""Render the Bill XXII Forward Engineering plates and the source crosswalk."""
from pathlib import Path
from textwrap import fill
import csv
import json

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, Polygon
import numpy as np

ROOT = Path(__file__).resolve().parent
INK, MUTE, PAPER = "#162839", "#4b6072", "#f6f4ee"
TEAL, BLUE, GOLD, RED = "#09736f", "#3b5796", "#9a5a18", "#a14234"


def figure(number, title, subtitle, size):
    fig = plt.figure(figsize=size, facecolor=PAPER)
    fig.text(.045, .947, f"BILL GREEN XXII   /   FORWARD ENGINEERING   /   PLATE {number}",
             fontsize=10, weight="bold", color=TEAL)
    fig.text(.045, .891, title, fontsize=27, weight="bold", color=INK)
    fig.text(.046, .843, subtitle, fontsize=11, color=MUTE)
    return fig


def save(fig, name):
    fig.savefig(ROOT / name, dpi=165, facecolor=PAPER)
    plt.close(fig)


def card(ax, status, title, lines, color, width=28):
    ax.set(xlim=(0, 1), ylim=(0, 1))
    ax.axis("off")
    ax.add_patch(FancyBboxPatch((.006, .014), .988, .97, boxstyle="round,pad=0,rounding_size=.045",
                                facecolor="white", edgecolor="#d8e0dd", linewidth=1.25))
    ax.plot([.064, .935], [.64, .64], color=color, linewidth=1)
    ax.text(.064, .88, status, va="top", fontsize=9, weight="bold", color=color)
    ax.text(.064, .80, title, va="top", fontsize=14.5, weight="bold", color=INK)
    text = "\n\n".join(fill(line, width) for line in lines)
    ax.text(.064, .57, text, va="top", fontsize=10.5, linespacing=1.28, color=INK)


def occasions(data):
    fig = figure("01", "Embodied Coming Aboard",
                 "Ordinary qualification in reading order  ·  Intended presentation changes are gold", (15, 11.5))
    grid = fig.subplots(2, 4)
    fig.subplots_adjust(left=.045, right=.956, top=.785, bottom=.277, wspace=.14, hspace=.12)
    cards = [
        ("READY · ORDINARY / PROPOSED", "Before PUFFING", [
            "Pull reveals the same AI:cob and integral Stage Apron.", "Needle concealment is proposed. The Human already regards UP OVER."], GOLD),
        ("ORDINARY · POSSIBLE EXTENT", "Inaugural PUFFING", [
            "Particular Bearing TOWARD COB OVER ACROSS FROM HERE.", "One gesture and two HALF clicks are proposed. Opening Slice toward prepared ROOMING ONE / POCKETING ONE."], GOLD),
        ("ORDINARY · QUALIFIED", "FROM WITHIN", [
            "Elected passage through the same signed S-E-A-M.", "The ensuing local Standing has its own qualification."], BLUE),
        ("ORDINARY · ROOM APPROVAL", "SECOND PUFFING", [
            "FROM THERE OVER ACROSS TOWARD HERE. HERE TOWARD THERE. THERE OVER ACROSS FROM HERE.", "Keep the elected Gallery Door."], TEAL),
        ("ORDINARY · QUALIFIED", "Groundward", [
            "Elected RE-STEP uses the signed room approval.", "Seat, Eye, and support keep their own registered offices."], BLUE),
        ("ORDINARY · PARTICULAR", "POOFING THROUGH COB", [
            "COB UP BY ONE, then OUT BY ONE toward Table and IN-Stringing-Mentings.", "NINTH Perch and EIGHTH S-E-A-M have distinct offices."], TEAL),
        ("ORDINARY · QUALIFIED", "Pocketing and Table", [
            "Elected RE-STEP binds the exact room, Pocketing, revision and local TURN.", "Qualified Table precedes authored Needle take."], BLUE),
        ("ORDINARY / PROPOSED REGARD", "First edit · after-TURN", [
            "Eligible nonblank edit takes Needle and Time locally.", "A later Regard keeps the same TURN. Consequential receipt stays held."], GOLD),
    ]
    for ax, argument in zip(grid.flat, cards):
        card(ax, *argument)
    prepared_machine(fig, data)
    fig.text(.046, .037, "Constitutioning Human–Machine Piece and Traversaling Seat keep distinct sources. "
             "Three extents admit different Regardings. Material advancement requires the signed qualification.",
             fontsize=10, color=MUTE)
    save(fig, "01-coming-aboard.png")


def prepared_machine(fig, data):
    """Use identical source coordinates in cutaways with different visibility."""
    g = data["geometry"]
    n = data["native"]["seats"]["A"]["native_comparison"]
    fittings = g["cup_collar_A"]
    fig.text(.047, .247, "Prepared Diorama cutaway · same owner-local source", fontsize=12,
             weight="bold", color=INK)
    for left, title, show in [(0.050, "READY · NEEDLE CONCEALED", False),
                              (0.360, "PUFFING · PROPOSED REVEAL", True),
                              (0.670, "NINTH · SEATED REGARD", True)]:
        ax = fig.add_axes([left, .079, .272, .138])
        ax.set(xlim=(-1.29, 1.16), ylim=(-1.00, .86))
        ax.axis("off")
        ax.text(.04, 1.04, title, transform=ax.transAxes, fontsize=9, weight="bold", color=TEAL)

        def view(points):
            p = np.asarray(points) - [3, 1, -3]
            x, y, z = p.T
            return np.stack([x + .56*z, y - .26*z], axis=-1)

        plot(ax, view([fittings["cup"], fittings["collar"]]), (0,1), BLUE, line=":")
        plot(ax, view(n["body"]), (0,1), RED, marker="o")
        plot(ax, view(n["axle"]), (0,1), MUTE)
        point(ax, view(fittings["cup"]), (0,1), BLUE, "Cup", (5,3))
        point(ax, view(g["seat_A"]), (0,1), MUTE, "Seat", (-21,-9))
        point(ax, view(fittings["collar"]), (0,1), BLUE, "Collar", (-32,-9))
        if show:
            plot(ax, view(n["needle"]), (0,1), TEAL)
            point(ax, view(n["needle"][1]), (0,1), TEAL, "Needle", (7,6))
        if left > .6:
            ax.text(.04, -.05, "NINTH Eye / Camera uses its own signed readout on plate 02.",
                    transform=ax.transAxes, fontsize=7.4, color=MUTE)


def axes_plot(ax, title, x, y):
    ax.set_title(title, loc="left", weight="bold", fontsize=12, color=INK)
    ax.set(xlabel=x, ylabel=y, facecolor="white")
    ax.grid(True, color="#dfe7e3", linewidth=.7, zorder=0)
    ax.set_axisbelow(True)
    ax.spines[["top", "right"]].set_visible(False)
    ax.tick_params(labelsize=8)


def plot(ax, points, dims, color, label=None, line="-", marker=None):
    data = np.asarray(points)
    ax.plot(data[:, dims[0]], data[:, dims[1]], line, color=color, lw=2, label=label, marker=marker)


def point(ax, coordinates, dims, color, title, offset=(5, 6)):
    x, y = (coordinates[d] for d in dims)
    ax.scatter([x], [y], s=22, color=color, zorder=10)
    ax.annotate(title, (x, y), xytext=offset, textcoords="offset points", fontsize=8, color=color)


def legend(ax):
    ax.legend(loc="best", frameon=True, facecolor="white", edgecolor="none", fontsize=8)


def geometry(data):
    g = data["geometry"]
    a = data["native"]["seats"]["A"]
    fig = figure("02", "Signed prepared geometry",
                 "Native chart A shown  ·  Both owner charts and inverses in the register  ·  All linear dimensions in source units", (15, 10))
    axes = fig.subplots(2, 3)
    fig.subplots_adjust(left=.060, right=.963, top=.786, bottom=.105, hspace=.42, wspace=.33)
    plan, elevation, neck, arch, crossing, screen = axes.flat
    halves = a["half_offices"]
    axes_plot(plan, "Seat plane · two native HALF offices", "X (u)", "Z (u)")
    for half, color, label in zip(halves, [TEAL, BLUE], ["HALF FOR HERE · .5 u", "HALF from OVER ACROSS · .5 u"]):
        plot(plan, [half["from"]["signed"], half["toward"]["signed"]], (0, 2), color, label, marker="o")
    hips = a["native_comparison"]["body"]
    plot(plan, hips, (0, 2), RED, "Hips and sacral", marker=".")
    point(plan, g["cup_collar_A"]["cup"], (0, 2), GOLD, "Cup")
    plan.set(xlim=(2.72, 3.64), ylim=(-3.88, -2.75), aspect="equal")
    legend(plan)

    axes_plot(elevation, "NINTH, Bar, FIVE and centered SIX", "X (u)", "Y (u)")
    bar = g["seam_bar"]
    plot(elevation, bar["seam"], (0, 1), MUTE, "S-E-A-M · 4 u", ":")
    plot(elevation, bar["bar"], (0, 1), BLUE, "Bar · 2.4 u")
    plot(elevation, bar["from_ninth"], (0, 1), TEAL, "NINTH Regard", "--")
    plot(elevation, g["return_A"], (0, 1), BLUE, "Centered Return · 6 u")
    five = g["structural_five"]["prepared_through"]["toward"]
    plot(elevation, g["structural_five"]["prepared_route"], (0, 1), GOLD, "Structural FIVE · 1.5 u")
    point(elevation, five, (0, 1), GOLD, "FIVE")
    legend(elevation)

    axes_plot(neck, "Owner-local Needle and Seat · section", "Z (u)", "Y (u)")
    n = a["native_comparison"]
    plot(neck, n["axle"], (2, 1), MUTE, "UP one datum")
    plot(neck, n["body"], (2, 1), RED, "Hip / sacral", marker=".")
    plot(neck, n["needle"], (2, 1), TEAL, "Prepared Needle · .35 u")
    plot(neck, n["detached_half"], (2, 1), GOLD, "Detached HALF · .5 u", "--")
    for name, label in [("cup", "Cup"), ("collar", "Collar")]:
        point(neck, g["cup_collar_A"][name], (2, 1), BLUE, label)
    neck.set(xlim=(-3.85, -.92), ylim=(-.12, 2.52))
    legend(neck)

    axes_plot(arch, "Two BEARINGING ARCHWAYS", "Spanning coordinate (workshop u)", "UP (workshop u)")
    one, two = g["archways"]
    plot(arch, one["points"], (0, 1), TEAL, "THIS ONE · ACROSS · X/Y")
    plot(arch, two["points"], (2, 1), BLUE, "THIS ONE OTHER · OVER ACROSS · Z/Y")
    arch.text(.5, .04, "Two .960 u chords · common mounted Width held", transform=arch.transAxes,
              ha="center", fontsize=8, color=MUTE)
    arch.set(xlim=(-.62,.62), ylim=(-.33,.99), aspect="equal")
    arch.legend(loc="upper left", frameon=False, fontsize=8)

    axes_plot(crossing, "Finite Crossing · signed local section", "U (u)", "V (u)")
    crossing.add_patch(Polygon([[0,0],[4,0],[4,4],[0,4]], fill=False, edgecolor=INK, linewidth=1.7))
    plot(crossing, [[0,0],[4,4]], (0, 1), MUTE, line=":")
    plot(crossing, [[0,4],[4,0]], (0, 1), MUTE, line=":")
    point(crossing, [2,2], (0, 1), BLUE, "Crossing center", (7, 9))
    for item, color, label, offset in [
        ("closed_eye",TEAL,"Fixed Eye hits",(7,-10)), ("closed_light",RED,"Fixed Light misses",(6,6)),
    ]:
        uv = np.array(g["ray_light"][item]["a"]["hit"]["uv"]) * 4
        point(crossing, uv, (0, 1), color, label, offset)
    crossing.set(xlim=(-.40,4.80), ylim=(-.43,5.25), aspect="equal")
    crossing.text(.08,-.29,"4 × 4 u · sixteen owner-local entries",fontsize=8,color=MUTE)

    axes_plot(screen, "Screen · filed fold comparison", "Z (u)", "Y (u)")
    filed = g["screen_filing"]
    for k, color in [("apron", TEAL), ("down", BLUE)]:
        plot(screen, filed[k] + [filed[k][0]], (2, 1), color, k.upper())
    c = g["screen"]
    plot(screen, [c["apron_center_A"], c["down_center_A"]], (2, 1), GOLD,
         "Center displacement · −59.133190549°", "--", "o")
    legend(screen)

    fig.text(.047,.039,"The Screen fold, detached CAB, 0-width ZEROETH guide and independent Light miss are separate witnesses. "
             "Mounted Ray/Light, installed Screen offset and loaded sacral-to-FIVE remain unqualified.",fontsize=9.5,color=MUTE)
    save(fig, "02-registered-geometry.png")


def mobile():
    fig = figure("03", "Mobile Aperture and Understage",
                 "Public presentation proposal alongside current private and ordinary affordances", (14, 8))
    grid = fig.add_gridspec(2, 3, height_ratios=[1.23, 1.0])
    fig.subplots_adjust(left=.045, right=.954, top=.784, bottom=.11, wspace=.14, hspace=.24)
    for i, (title, lines) in enumerate([
        ("Point locally", ["Start at the public Aperture and Regard surroundings.", "Device source only after permission. No account requirement for initial Regard."]),
        ("Elect a capture", ["One upward swipe and two tactile HALF cues are proposed.", "Deny or cancel preserves the local view. No publish, upload, or material receipt."]),
        ("Open Understage", ["Long press opens existing local tools on eligible private canvas.", "Proposed upward exit gives Regard toward Road and ROUNDABOUT Gallery."]),
    ]):
        card(fig.add_subplot(grid[0, i]), "PROPOSED PUBLIC PATH", title, lines, GOLD, width=34)
    ax = fig.add_subplot(grid[1, 0])
    axes_plot(ax, "Current signed sweep", "normalized X / 600", "normalized Y / 600")
    ax.axhspan(0, 108, color="#e8f1ec")
    ax.annotate("", (284, 54), xytext=(284, 0), arrowprops={"arrowstyle":"->","color":TEAL,"lw":2})
    ax.text(279, 19, "DOWN 54\naccepted shape", fontsize=8, color=TEAL, ha="right")
    ax.annotate("", (318, 34), xytext=(318, 88), arrowprops={"arrowstyle":"->","color":RED,"lw":2})
    ax.text(324, 79, "UP 54\nrefused here", fontsize=8, color=RED)
    ax.set(xlim=(230, 379), ylim=(129, -6))
    ax.text(235, 120, "Upper origin ≤108 · DOWN ≥32", fontsize=8, color=MUTE)
    card(fig.add_subplot(grid[1, 1]), "ELIGIBLE PRIVATE CANVAS", "Long press · 650 ms", [
        "Guarded upper start for the signed sweep variant. Motion beyond 8/600 cancels its hold.", "Return restores the prior view and focus."], TEAL, width=35)
    card(fig.add_subplot(grid[1, 2]), "CURRENT MATERIAL RE-STEP", "Exact lock and DOWN", [
        "Current signed face A lock, unchanged eligible source and authorized release are required.",
        "The proposed UP exit needs its own local Return relation."], BLUE, width=35)
    fig.text(.047,.036,"Toy Box pull stays within PRETENDING FOR PRETENDING.  Production mobile capture and netting were unverified.",
             fontsize=10,color=MUTE)
    save(fig, "03-mobile-aperture.png")


def main():
    data = json.loads((ROOT / "operands.json").read_text())
    occasions(data)
    geometry(data)
    mobile()
    with (ROOT / "gesture-crosswalk.csv").open("w", newline="") as file:
        writer = csv.writer(file, lineterminator="\n")
        writer.writerow(["office", "before", "after", "standing", "guard_or_source_operand",
                         "source_address", "held_or_refusal"])
        for name, before, after, status, guard, source, held in data["crosswalk"]:
            writer.writerow([name, before, after, status, guard, data["source_addresses"][source], held])


if __name__ == "__main__":
    main()
