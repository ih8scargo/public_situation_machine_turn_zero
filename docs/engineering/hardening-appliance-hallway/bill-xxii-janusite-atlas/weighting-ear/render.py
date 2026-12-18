"""Render Plates 15–17 from the signed Atlas and exact executable readback."""

import json
from pathlib import Path
import textwrap

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from PIL import Image
from matplotlib.ticker import MaxNLocator

ROOT = Path(__file__).resolve().parent
witness = json.loads((ROOT / "witness.json").read_text())
native = witness["native_probe"]
stock = witness["prior_signed_section"]
colors = {
    "paper": "#f6f5f0",
    "ink": "#172a34",
    "teal": "#146455",
    "blue": "#26669a",
    "red": "#9f483b",
    "gold": "#865d13",
    "grey": "#52656d",
}


def plate(number, title, summary):
    fig, grid = plt.subplots(2, 2, figsize=(13, 8.7), facecolor=colors["paper"])
    fig.subplots_adjust(left=.085, right=.953, top=.817, bottom=.115, wspace=.28, hspace=.46)
    fig.text(.085, .946, f"JANUSITE MACHINE ATLAS  /  PLATE {number}", fontsize=11,
             color=colors["teal"], weight="bold")
    fig.text(.085, .891, title, fontsize=24, color=colors["ink"], weight="bold")
    fig.text(.085, .851, summary, fontsize=9.8, color=colors["grey"])
    return fig, grid.ravel()


def coordinate(ax, title, x, y):
    ax.set(title=title, xlabel=x, ylabel=y, facecolor="white")
    ax.title.set_fontsize(11)
    ax.title.set_color(colors["ink"])
    ax.xaxis.set_major_locator(MaxNLocator(nbins=6))
    ax.yaxis.set_major_locator(MaxNLocator(nbins=5))
    ax.tick_params(labelsize=8, colors=colors["grey"])
    ax.grid(alpha=.20)


def trace(ax, points, x, y, style, color, **kwargs):
    ax.plot([p[x] for p in points], [p[y] for p in points], style,
            color=colors[color], linewidth=1.8, **kwargs)


def mark(ax, p, x, y, label, shift=(4, 5), color="teal"):
    ax.scatter(p[x], p[y], color=colors[color], s=26, zorder=3)
    ax.annotate(label, (p[x], p[y]), xytext=shift, textcoords="offset points",
                fontsize=8.5, color=colors[color])


def panel(ax, title, rows):
    ax.axis("off")
    ax.text(0, 1.03, title, transform=ax.transAxes, fontsize=11,
            color=colors["ink"], weight="bold", va="top")
    height = .86
    for label, copy in rows:
        wrapped = textwrap.fill(copy, width=56)
        ax.text(0, height, label, transform=ax.transAxes, fontsize=9.7,
                color=colors["teal"], weight="bold", va="top")
        ax.text(0, height - .085, wrapped, transform=ax.transAxes, fontsize=9.25,
                color=colors["ink"], va="top", linespacing=1.42)
        height -= .12 + .073 * (wrapped.count("\n") + 1)


def save(fig, filename, note):
    fig.text(.085, .035, note, fontsize=8.4, color=colors["grey"])
    fig.savefig(ROOT / filename, dpi=120, facecolor=colors["paper"],
                pil_kwargs={"optimize": True})
    plt.close(fig)
    path = ROOT / filename
    with Image.open(path) as source:
        indexed = source.convert("RGB").quantize(colors=128)
    indexed.save(path, optimize=True)


def weighting():
    fig, (plan, elevation, section, terms) = plate(
        15, "Weighting and mounted support",
        "Appointed 3 / 1 reference · native placed datums · same-occurrence fitted load transfer held")
    points = native["reference"]["reciprocal_points"]
    hips = native["reference"]["hips"]
    corners = stock["corners_A"]
    comparisons = stock["stock_and_line_comparisons"]

    coordinate(plan, "Plan · owner-local Chart A", "A X (u)", "A Z (u)")
    trace(plan, corners + corners[:1], 0, 2, "-", "blue", label="Retained /02 receiver")
    mark(plan, points["seat"]["a"], 0, 2, "Seat", (6, 7))
    mark(plan, points["sacral"]["a"], 0, 2, "Sacral", (12, -8))
    for side, point in hips.items():
        mark(plan, point, 0, 2, side.capitalize() + " hip", (-48, -7 if side == "right" else 15))
    mark(plan, points["soundCup"]["a"], 0, 2, "Prepared Cup", (10, -16))
    plan.set(xlim=(1.8, 7.5), ylim=(-4.25, 1.4))
    plan.legend(fontsize=8, loc="upper left")

    coordinate(elevation, "Elevation · fixed stock and /02", "A X (u)", "A Y (u)")
    trace(elevation, corners + corners[:1], 0, 1, "-", "blue", label="Signed receiver")
    trace(elevation, comparisons["xt_toward_yt"]["placed_A"], 0, 1, "--", "gold",
          label="Prepared XT comparison")
    trace(elevation, comparisons["nominal_needle_against_same_receiver"]["placed_A"],
          0, 1, "-", "red", label=".35 u nominal Needle")
    mark(elevation, points["seat"]["a"], 0, 1, "Traversaling Seat")
    elevation.set(xlim=(1.8, 7.8), ylim=(-.7, 8.7))
    elevation.legend(fontsize=8, loc="upper right")

    coordinate(section, "Signed receiver section · normal/height", "N (u)", "A Y (u)")
    ys = [point[1] for point in corners]
    depth = witness["closeout_checks"]["physicalFixture"]["retainedXTParallel"]
    section.plot([0, 0], [min(ys), max(ys)], color=colors["blue"], linewidth=3,
                 label="Finite /02 rim at N=0")
    endpoints = comparisons["xt_toward_yt"]["placed_A"]
    section.plot([depth, depth], [p[1] for p in endpoints], "--", color=colors["gold"],
                 linewidth=2, label=f"Parallel XT · N={depth:.3f} u")
    section.set(xlim=(-2.65, .65), ylim=(-.7, 8.7))
    section.legend(fontsize=8, loc="upper right")

    panel(terms, "The three Weighting layers", [
        ("ONE   Reference", "Machine Piece THREE and COB ONE give conjoint FOUR in each representation."),
        ("TWO   Deterministic Regarding", "Fix the Seat and Machine Piece. Read the signed Ribbon, Needle, Collar and elected receiver through the same source."),
        ("THREE   Operative", "Bind loaded Sleeve/FIVE, direction, application and axis. The signed moment is absent."),
    ])
    save(fig, "15-weighting-placement.png", "Native stock, previous /02 section and the appointment retain their exact source scopes.")


def cupping():
    fig, (cup, framing, courses, horn) = plate(
        16, "Successive Ear/Cupping and OAG",
        "Prepared AT REST · exact Footing comparisons · Horn request reached the original confirmation guard")
    filed = witness["prior_prepared_cupping"]
    coordinate(cup, "Section · FROM BEHIND standing TOWARD", "A Z (u)", "A Y (u)")
    for key, color, label in [("purchases", "teal", "Sail Cloth"), ("transported", "blue", "Transported comparison")]:
        ring = filed[key]
        trace(cup, ring + ring[:1], 2, 1, "-", color, label=label)
    trace(cup, [filed["cup"], filed["collar"]], 2, 1, "--", "gold", label="Cup → Collar")
    mark(cup, filed["cup"], 2, 1, "Cup", (5, -12))
    mark(cup, filed["collar"], 2, 1, "Collar", (5, 7))
    cup.legend(fontsize=8, loc="best")

    coordinate(framing, "Elevation · signed Floor and Ceiling offices", "A X (u)", "A Y (u)")
    for level, name, color in [(0, "Ordinary floor (held)", "grey"),
                               (6, "Closure −Y / approaching Floor +Y", "teal"),
                               (12, "Next Ceiling after synthetic TURN 3", "blue")]:
        framing.hlines(level, 0, 6, color=colors[color], linewidth=2)
        framing.text(.12, level + .38, name, fontsize=8.5, color=colors[color])
    framing.annotate("", xy=(3, 7.9), xytext=(3, 6.05),
                     arrowprops={"arrowstyle": "->", "color": colors["teal"]})
    framing.annotate("", xy=(3, 4.0), xytext=(3, 5.95),
                     arrowprops={"arrowstyle": "->", "color": colors["red"]})
    framing.set(xlim=(-.3, 6.3), ylim=(-1, 13.2))

    panel(courses, "Two lawful prepared courses", [
        ("FROM WITHIN", "Both /12 ↔ /24 carrier orders retain the elected parent and signed contact."),
        ("ALONGSIDE WITH", "Both carrier orders clear the bounded translation and keep the separately signed neighbour."),
        ("Succession", "The selected synthetic path preserves centered SIX. Actual acquired Footings and cumulative OAG remain held."),
    ])
    panel(horn, "Horn and owner-local Return", [
        ("One selected occurrence", "Current owner, View A Cross LOCK, File/TERM/TURN and Pocketing bind the prepared Return."),
        ("Existing ordinary_unbutton", "Two same-occurrence Lanterning Bugs reached the original confirmation guard."),
        ("Observed refusal", "Release withheld. OUT-Reading and actual receipt are nil."),
    ])
    save(fig, "16-cupping-and-oag.png", "The filed Cup/Sail Cloth projection and synthetic framing keep distinct signed sources.")


def harmonic():
    fig, (bar, ratio, lock, bell) = plate(
        17, "SEVENTH, qualified lock and the Bell",
        "Prepared WHAT-FOR Bar · source-bound inverse length · distinct Tone and owner-local Correspondencing")
    stock = native["prepared_bar"]
    coordinate(bar, "Plan · prepared WHAT-FOR Bar", "A X (u)", "A Z (u)")
    trace(bar, stock["endpoints"], 0, 2, "-", "teal")
    mark(bar, stock["center"], 0, 2, f"Catalogue middle · {stock['middle']['index']} {stock['middle']['glyph']}")
    bar.set(xlim=(1.45, 4.55), ylim=(-1.8, -.2))
    bar.text(.03, .13, "Separate R62 PITON · native mount nil", transform=bar.transAxes,
             color=colors["red"], fontsize=9.4)

    coordinate(ratio, "SEVENTH · inverse-length preview", "Entered extent q (u)", "Comparison (Hz)")
    h = native["harmonic"]["midpoint"]
    qs = [h["available"] * i / 100 for i in range(101)]
    frequencies = [h["hz"] * h["chord"] / (h["chord"] + q) for q in qs]
    ratio.plot(qs, frequencies, color=colors["blue"], linewidth=2)
    ratio.scatter([h["entered"]], [h["endpoint"]], color=colors["teal"], zorder=3)
    ratio.annotate(f"{h['endpoint']:.3f} Hz", (h["entered"], h["endpoint"]), xytext=(6, 7),
                   textcoords="offset points", fontsize=9)
    ratio.scatter([0], [h["hz"]], facecolor="white", edgecolor=colors["red"], zorder=3)
    ratio.annotate("Zero extent refuses", (0, h["hz"]), xytext=(10, -12),
                   textcoords="offset points", fontsize=8.5, color=colors["red"])
    ratio.set(xlim=(-.011, h["available"] + .009))

    panel(lock, "Qualified Tone follows the native lock", [
        ("Prepared comparison", "A positive chosen extent may furnish a bounded preview at the owner’s elected profile."),
        ("Actual lock", "Same occurrence, retained purchase/FIVE, native signed geometry and full RE-CLASPING are required."),
        ("Operative Tone", "Absent in this witness. The 3/1 reference supplies no frequency mapping."),
    ])
    panel(bell, "The recipient’s Bell keeps its own occasion", [
        ("Hailing", "The originating owner fashions and elects further Correspondencing from that furnishing."),
        ("Lanterning and Bell", "The qualified recipient occasion carries the owner-local Signal and elected Regard."),
        ("Recipient election", "Recipient scope, device permission and mute are retained. Audio carries no material receipt."),
    ])
    save(fig, "17-lock-tone-and-bell.png", "The elected 440 Hz reference applies to this retained comparison.")


weighting()
cupping()
harmonic()
