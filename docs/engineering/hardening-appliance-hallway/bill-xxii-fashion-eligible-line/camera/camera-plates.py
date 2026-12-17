"""Render the native plan and elevation from the published Camera witness."""
import argparse
import json
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from matplotlib.patches import FancyArrowPatch, Rectangle

parser = argparse.ArgumentParser()
parser.add_argument("evidence", type=Path)
parser.add_argument("plate", type=Path)
args = parser.parse_args()
record = json.loads(args.evidence.read_text())
data = record["native"]
ordinary = record["connected"]

INK = "#172b36"
MUTED = "#51666f"
BLUE = "#246996"
TEAL = "#127b75"
BRICK = "#a44735"
GOLD = "#ad7316"
SLATE = "#697d85"
PAPER = "#f6f4ee"

plt.rcParams.update({
    "font.family": "DejaVu Sans",
    "font.size": 10,
    "text.color": INK,
    "axes.labelcolor": INK,
    "axes.edgecolor": "#b8c3bf",
    "axes.titlecolor": INK,
    "xtick.color": MUTED,
    "ytick.color": MUTED,
})

fig, axes = plt.subplots(2, 2, figsize=(15, 13), gridspec_kw={"height_ratios": [1.05, 1]})
fig.patch.set_facecolor(PAPER)
fig.subplots_adjust(left=.075, right=.96, top=.852, bottom=.082, wspace=.27, hspace=.4)
fig.text(.075, .952, "Camera Standing through EIGHT", fontsize=27, weight="semibold")
fig.text(.075, .921, "Bill XXII  /  Native chart A  /  TURN ZERO  /  AT REST YELLOW", fontsize=12, color=MUTED)
fig.text(.075, .897, "The Bearing ONE comparison is aligned. The owner, installed Eye–Camera relation and same-occurrence pose remain unregistered.", fontsize=10.5, color=MUTED)

eye = np.array(data["eye_A"]["position"])
one = np.array(data["bearings"][0]["chart_A"]["basis"][2])
stations = data["neutral"]["stations"]
wall = np.array(data["neutral"]["wall"])
receiver = np.array(data["neutral"]["TWO"]["corners"])
road = np.array(data["material"]["authored_road"])
names = ["ONE", "TWO", "THREE", "FOUR", "FIVE", "SIX", "SEVEN", "EIGHT"]
palette = {0: BLUE, 1: TEAL, 7: GOLD}


def prepare(ax, title, xlabel, ylabel):
    ax.set_facecolor("#fcfbf7")
    ax.set_title(title, loc="left", fontsize=14, fontweight="semibold", pad=12)
    ax.set_xlabel(xlabel)
    ax.set_ylabel(ylabel)
    ax.set_axisbelow(True)
    ax.grid(color="#d9ded8", linewidth=.65)


def plan(values):
    path = np.atleast_2d(values)
    return path[:, 0], path[:, 2]


def reach(points):
    return (np.asarray(points) - eye) @ one


def note(ax, label, xy, offset, color=INK, size=9):
    ax.annotate(
        label, xy, xytext=offset, textcoords="offset points", color=color, fontsize=size,
        ha="left" if offset[0] >= 0 else "right",
        arrowprops={"arrowstyle": "-", "color": color, "lw": .7, "shrinkB": 4},
        bbox={"boxstyle": "round,pad=.21", "facecolor": "#fcfbf7", "edgecolor": "none", "alpha": .93},
    )


ax = axes[0, 0]
prepare(ax, "A   EIGHT Gallery Bearings", "Native X", "Native Z")
perimeter = data["sweep"]["native_perimeter"]
ax.plot(*plan(perimeter), color=SLATE, lw=1.0, alpha=.55)
label_offsets = [(6,9), (5,13), (-8,10), (-8,12), (-8,-14), (1,-17), (8,-14), (7,4)]
for i, (label, row) in enumerate(zip(names, data["bearings"])):
    read = row["chart_A"]
    color = palette.get(i, SLATE)
    opening = read["opening"]["point"]
    ax.plot(*plan([eye, opening]), color=color, lw=1.8 if i in palette else .9, alpha=.85)
    ax.plot(*plan(np.asarray(read["face"])[[0, 1]]), color=color, lw=3.2 if i in palette else 1.6)
    note(ax, f"{label}  {read['yaw']:+.2f}°", (opening[0], opening[2]), label_offsets[i], color, 8.6)
for start, finish, color in [(7, 0, GOLD), (0, 1, BLUE)]:
    aa, bb = (data["bearings"][index]["chart_A"]["yaw"] for index in (start, finish))
    angle = np.deg2rad(np.linspace(aa, bb, 20))
    x, z = eye[0] + 2.05 * np.sin(angle), eye[2] + 2.05 * np.cos(angle)
    ax.plot(x, z, color=color, lw=2)
    ax.add_patch(FancyArrowPatch((x[-5], z[-5]), (x[-1], z[-1]), arrowstyle="-|>",
                                color=color, mutation_scale=13, lw=1.5))
ax.scatter(*plan(eye), color=INK, s=34, zorder=6)
note(ax, "E  /  comparison Eye", (eye[0], eye[2]), (-25,-3))
ax.set(xlim=(-3.3, 9.15), ylim=(-8.2, 3.2), aspect="equal")

ax = axes[0, 1]
prepare(ax, "B   Finite Wall and saved TWO", "Native X", "Native Z")
ax.plot(*plan(wall[[0, 1]]), color=BRICK, lw=5, label="Finite lower Wall")
ax.plot([5, 6.3], [-1, -1], color=BRICK, lw=1.2, ls="--", alpha=.6)
ax.plot(*plan(receiver[[0, 1]]), color=TEAL, lw=3.3, label="Saved TWO, width FOUR")
ax.plot(*plan(road), color=INK, lw=1.7, marker=".", label="Authored Road, plan only")
ax.plot(*plan([eye, stations[-1]["point"]]), color=BLUE, lw=1.75, ls="--", label="Bearing ONE proxy ray")
for i, offset in [(0, (-7,-20)), (1, (2,-20)), (2, (-10,16)), (3, (15,-24)), (4, (20,17)), (5, (10,-10))]:
    s = stations[i]
    x, _, z = s["point"]
    color = BRICK if i == 3 else TEAL if i == 4 else BLUE
    ax.scatter(x, z, color=color, s=30, zorder=6, edgecolors="#fcfbf7", linewidth=.6)
    note(ax, s["name"], (x, z), offset, color)
ax.annotate("x=5 Wall edge", (5, -1), xytext=(-9, 27), textcoords="offset points",
            ha="right", fontsize=8.5, color=BRICK, arrowprops={"arrowstyle": "-", "color": BRICK, "lw": .7})
ax.set(xlim=(.7, 7.05), ylim=(-3.35, .95), aspect="equal")
ax.legend(loc="upper left", frameon=False, fontsize=8.5)

ax = axes[1, 0]
prepare(ax, "C   Longitudinal elevation along ONE", "Extent s from Eye along ONE", "Native height Y")
limits = (reach(wall).min(), reach(wall).max(), wall[:, 1].min(), wall[:, 1].max())
ax.add_patch(Rectangle((limits[0], limits[2]), limits[1] - limits[0], limits[3] - limits[2],
                       facecolor="#ead3c9", edgecolor=BRICK, lw=.9))
ax.text(.43, -.65, "Finite lower Wall\nprojected onto (s, Y)", color=BRICK, fontsize=10)
for polygon, color in [(receiver, TEAL), (np.array(data["bearings"][0]["chart_A"]["face"]), SLATE)]:
    ax.plot([reach(polygon).mean()] * 2, [polygon[:,1].min(), polygon[:,1].max()], color=color, lw=3.2)
ax.plot(reach(road), road[:, 1], color=INK, lw=1.65, marker=".", label="Authored Road projection")
ax.axhline(eye[1], color=BLUE, lw=1.1, ls="--")
offsets = [(2,-19), (-3,16), (-9,18), (-11,-25), (11,17), (-4,-26)]
for i, (s, offset) in enumerate(zip(stations, offsets)):
    color = BRICK if i == 3 else TEAL if i == 4 else BLUE
    xy = (s["extent"], eye[1])
    ax.scatter(*xy, color=color, s=25, zorder=7)
    note(ax, f"{s['name']}\n{s['extent']:.3f}", xy, offset, color, 8)
ax.text(.15, 2.99, "Authored Road projection", color=INK, fontsize=9)
ax.text(.23, .80, "Wall ceiling 1.10  /  filed elevation 1.63  /  clearance .53", color=BRICK, fontsize=8.25)
ax.set(xlim=(-.42, 5.12), ylim=(-3.13, 3.87))

ax = axes[1, 1]
prepare(ax, "D   Placed Gallery and rendered movement", "Placed Gallery native X", "Placed Gallery native Z")
course = data["gallery"]["stations_A"]
ax.plot(*plan([s["a"] for s in course]), color=TEAL, lw=2.1)
for i in (0, 24, 48, 72, 96, 120, 144):
    s = course[i]
    x, _, z = s["a"]
    ax.scatter(x, z, color=TEAL, s=24, zorder=4)
    if i not in (96, 120, 144):
        ax.annotate(f"/{i:03}", (x, z), xytext=(5, 5), textcoords="offset points", fontsize=8.5, color=TEAL)
ax.text(.02, .30, "Placed samples\nrepeat plan loci at\ndifferent native heights.", transform=ax.transAxes, color=MUTED, fontsize=8.5)
ax.set(xlim=(1.1, 6.2), ylim=(-4.95, -1.05), aspect="equal")

ins = ax.inset_axes([.52, .055, .45, .39])
ins.set_facecolor("#e8f0f1")
ins.set_title("Renderer orbit · separate view", fontsize=8, color=BLUE)
rendered = ordinary["owners"][0]["placed_view"]["stations"]
view_start, view_end = (rendered[i]["pose"] for i in (0, -1))
sweep = np.linspace(view_start["yaw"], view_end["yaw"], 100)
display_radius = view_start["range"] * np.cos(view_start["elevation"])
target = view_start["target"]
ins.plot(target[0] + display_radius * np.sin(sweep), target[2] + display_radius * np.cos(sweep),
         ls="--", color=BLUE, lw=1.35)
for item in rendered:
    pos = item["pose"]["camera"]
    ins.scatter(*plan(pos), color=BLUE, s=14)
    ins.annotate(f"/{item['station']['index']:03}", (pos[0], pos[2]), xytext=(3, 3), textcoords="offset points", fontsize=7)
ins.scatter(*plan(rendered[0]["pose"]["target"]), color=INK, marker="+", s=45)
ins.set(xlim=(-4, 23), ylim=(-23, 19), xticks=[], yticks=[])

fig.text(.075, .035, "The signed inverse preserves all coordinates and handedness. The prepared sightline and the renderer orbit supply no Eye–Camera mounting or material receipt.", fontsize=9.4, color=MUTED)
fig.savefig(args.plate, dpi=164, facecolor=fig.get_facecolor())
