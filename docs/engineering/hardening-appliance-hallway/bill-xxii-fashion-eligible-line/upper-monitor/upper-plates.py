"""Certify signed family bounds and render the exact prepared upper/Harbor comparison."""
import argparse
import json
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from matplotlib.patches import Polygon

parser = argparse.ArgumentParser()
parser.add_argument("evidence", type=Path)
parser.add_argument("plate", type=Path)
parser.add_argument("--bounds", type=Path)
args = parser.parse_args()
data = json.loads(args.evidence.read_text())
source = data["address_domain"]["source_stations_and_corners"]
length = source["native_chord_length"]
departure = np.array(source["road_departure"])
stops = np.asarray(source["normalized_trace_coefficients"])
alpha, beta = stops[:, 2] / length, stops[:, 1] / length
assert np.max(np.abs(stops[:, 0])) < 1e-9 and np.min(beta) >= 0
assert np.min(alpha) >= 0 and np.max(alpha) <= 1 + 1e-9


def products(low, high, a, b):
    candidates = (low*a, low*b, high*a, high*b)
    return min(candidates), max(candidates)


def enclosure(corners):
    low = corners.min(axis=0) - departure
    high = corners.max(axis=0) - departure
    xl, yl, zl = low
    xh, yh, zh = high
    assert xl > 0 and yh < 0 and zl > 0
    rho_low = np.hypot(1, xl / np.hypot(yl, zh))
    rho_high = np.hypot(1, xh / np.hypot(yh, zl))
    minus_low, minus_high = products(zl-yh, zh-yl, rho_low, rho_high)
    _, plus_high = products(-zh-yh, -zl-yl, rho_low, rho_high)
    return {
        "x_high": 3 + alpha*xh,
        "y_high": 2.4 + alpha*yh + beta*rho_high*zh,
        "z_high": -3 + alpha*zh - beta*rho_high*yl,
        "minus_low": -.7 + alpha*(yl+zl) + beta*minus_low,
        "minus_high": -.7 + alpha*(yh+zh) + beta*minus_high,
        "plus_high": -3.3 + alpha*(zh-yl) + beta*plus_high,
        "z_rate_floor": zl + min(0, np.min(np.diff(beta)/np.diff(alpha)))*rho_high*(-yl),
        "neutral_x5_cap": 2/xl,
        "z_upper_linear": zh,
        "z_upper_bow": rho_high*(-yl),
    }


one, two = [np.array(p["corners"]) for p in source["pockets"]]
whole_one, whole_two = enclosure(one), enclosure(two)
assert whole_one["z_high"].max() < -1
assert max(whole_one["plus_high"].max(), whole_two["plus_high"].max()) < 0

# The pocket address map is affine. Split the rectangle into 64 closed boxes
# before enclosing its station coordinates to avoid losing U's X/Z correlation.
def point_on_one(u, v):
    return one[0] + u*(one[2]-one[0]) + v*(one[1]-one[0])


one_minus_cap = max(
    enclosure(np.array([point_on_one(u, v)
                        for u in (i/8, (i+1)/8) for v in (j/8, (j+1)/8)]))["minus_high"].max()
    for i in range(8) for j in range(8)
)
assert one_minus_cap < 0
assert whole_two["minus_low"][2:].min() > 0
assert whole_two["x_high"][2] < 5 and whole_two["y_high"].max() < 1.1 + np.sqrt(8)
cap = whole_two["neutral_x5_cap"]
peak_z = -3 + whole_two["z_upper_linear"]*cap + whole_two["z_upper_bow"]*np.interp(cap, alpha, beta)
assert whole_two["z_rate_floor"] > 0
assert whole_two["z_upper_linear"] + np.min(np.diff(beta)/np.diff(alpha))*whole_two["z_upper_bow"] > 0
assert peak_z < -1

if args.bounds:
    args.bounds.write_text(json.dumps({
        "method": "Conservative interval bounds over affine address boxes and exact piecewise-linear native similarity stations",
        "pocket_01_minus45_max_plane_support_y_plus_z_minus_point1": one_minus_cap,
        "pocket_01_neutral_max_z": whole_one["z_high"].max(),
        "pocket_02_minus45_min_support_from_station_2_onward": whole_two["minus_low"][2:].min(),
        "pocket_02_minus45_max_x_before_station_2": whole_two["x_high"][2],
        "pocket_02_y_upper_bound": whole_two["y_high"].max(),
        "pocket_02_neutral_max_z_while_x_at_most_5": peak_z,
        "pocket_02_neutral_min_z_derivative_wrt_normalized_depth": whole_two["z_rate_floor"],
        "both_pockets_plus45_max_plane_support_z_minus_y_plus_2point1": max(
            whole_one["plus_high"].max(), whole_two["plus_high"].max()),
        "strict_lower_wall_fail_for_full_domain": True,
    }, indent=2) + "\n")

# Draw orthogonal projections of the exact signed faces and paths.
ink, blue, teal, brick, gold, gray = "#183039", "#246793", "#12776f", "#a34838", "#a36b16", "#5c7075"
paper = "#f6f4ee"
fig, axes = plt.subplots(2, 2, figsize=(15, 11.3))
fig.patch.set_facecolor(paper)
fig.subplots_adjust(left=.085, right=.977, bottom=.105, top=.837, wspace=.33, hspace=.45)
fig.text(.085, .944, "Upper FOUR, Harbor Mouthing and the NINTH", size=25, weight="semibold", color=ink)
fig.text(.087, .905, "Bill XXII  /  TURN ZERO  /  AT REST YELLOW", size=12, color=gray)
fig.text(.087, .871, "At −45° the authored Road and prepared chord hit the upper face at different stations. The named Harbor route and NINTH optics retain separate sources.", size=10, color=gray)

a = data["geometry"][0]["charts"]["A"]
b = data["geometry"][0]["charts"]["B"]
harbor = data["named_Harbor"]
ninth = data["ninth_and_seventh"]
ninth_origin = ninth["perch"]["origin"]
a_road, a_chord = a["rays"]["road"], a["rays"]["chord"]
a_eye = a["rays"]["comparison_eye"]["points"][0]
a_light = a["rays"]["separate_light"]["points"][0]
road_hit = next(hit["point"] for hit in a_road["upper"] if hit["forward_interior"])
chord_hit = a_chord["upper"][0]["point"]


def xy(path, dims):
    return np.asarray(path)[:, list(dims)]


def line(ax, path, dims, color, **options):
    ax.plot(*xy(path, dims).T, color=color, **options)


def fill(ax, path, dims, color, alpha=.13):
    ax.add_patch(Polygon(xy(path, dims), closed=True, facecolor=color, edgecolor=color, alpha=alpha))


def label(ax, p, dims, text, color, offset):
    i, j = dims
    ax.scatter(p[i], p[j], color=color, s=29, zorder=8)
    ax.annotate(text, (p[i], p[j]), xytext=offset, textcoords="offset points", fontsize=8.5,
                color=color, ha="left" if offset[0] >= 0 else "right",
                bbox={"boxstyle": "round,pad=.15", "facecolor": "#fcfbf7", "edgecolor": "none", "alpha": .94},
                arrowprops={"arrowstyle": "-", "color": color, "linewidth": .7}, zorder=9)


def prepare(ax, title, xlabel, ylabel):
    ax.set_facecolor("#fcfbf7")
    ax.set_title(title, loc="left", fontsize=13.5, fontweight="semibold", pad=12, color=ink)
    ax.set(xlabel=xlabel, ylabel=ylabel)
    ax.set_axisbelow(True)
    ax.grid(color="#d9ded8", lw=.65)
    for spine in ax.spines.values():
        spine.set_color("#adbdb9")


ax, dims = axes[0,0], (0,2)
prepare(ax, "A   Native chart A plan", "X", "Z")
for key, color in [("upper",teal), ("lower",brick), ("Harbor_FOUR",gold)]:
    fill(ax, a["faces"][key], dims, color)
line(ax, a["seam"], dims, gray, lw=1.7, label="Common seam")
line(ax, a_road["points"], dims, ink, lw=2.15, label="Authored Road")
line(ax, a_chord["points"], dims, blue, ls="--", lw=1.5, label="Prepared HERE→TWO")
line(ax, [harbor["path_start"], harbor["inlet_A"]], dims, gold, ls=":", lw=1.8)
line(ax, a["faces"]["saved_TWO"][:2], dims, teal, lw=2.1, alpha=.51)
for p,t,c,o in [(road_hit,"Road upper hit",ink,(-11,-17)),(chord_hit,"Chord upper hit",blue,(8,16)),
                (harbor["inlet_A"],"Named Harbor inlet",gold,(10,15)),
                (a_chord["points"][-1],"Saved TWO",teal,(8,12)),(ninth_origin,"Appointed NINTH locality",gray,(7,13))]:
    label(ax,p,dims,t,c,o)
ax.text(6.58, -2.54, "R59 FOUR", color=gold, fontsize=8.5)
ax.set(xlim=(.95,7.5), ylim=(-4.08,2.03))
ax.legend(loc="upper left", frameon=False, fontsize=8.5)

ax, dims = axes[0,1], (2,1)
prepare(ax, "B   Native elevation at the −45° quarter", "Z", "Height Y")
for key,color in [("upper",teal),("lower",brick)]:
    line(ax, a["faces"][key][0:4:3], dims, color, lw=4, label=key.title()+" FOUR")
line(ax, a_road["points"], dims, ink, lw=2.0)
line(ax, a_chord["points"], dims, blue, ls="--", lw=1.5)
ax.axhspan(1.536,1.724,color=blue,alpha=.08)
ax.axhline(1.1, color=brick, alpha=.48, linestyle=":")
for p,t,c,o in [(road_hit,"Road interior",ink,(-13,12)),(chord_hit,"Chord interior",blue,(-12,-26)),
                (a["seam"][0],"Seam Y=1.10",brick,(15,20)),(a_chord["points"][-1],"Saved TWO",teal,(10,16))]:
    label(ax,p,dims,t,c,o)
ax.text(.1,1.96,"Y=1.536–1.724",color=blue,fontsize=9)
ax.text(.48,.47,".436 u above lower ceiling\nfor all admitted addresses",color=brick,fontsize=9)
ax.set(xlim=(-4.2,2.2),ylim=(-1.96,4.22))
ax.legend(loc="upper right",frameon=False,fontsize=8.5)

ax, dims = axes[1,0], (1,2)
prepare(ax, "C   Signed B presentation of the same geometry", "Signed chart B Y", "Signed chart B Z")
for key,color in [("upper",teal),("lower",brick),("saved_TWO",gray)]:
    line(ax, b["faces"][key][0:4:3], dims, color, lw=3.0, alpha=.72)
line(ax, b["rays"]["road"]["points"], dims, ink, lw=2)
line(ax, b["rays"]["chord"]["points"], dims, blue, lw=1.4, ls="--")
for p,t,c,o in [
    (next(h["point"] for h in b["rays"]["road"]["upper"] if h["forward_interior"]),"Road upper hit",ink,(-12,-20)),
    (b["rays"]["chord"]["upper"][0]["point"],"Chord upper hit",blue,(-12,-18)),
    (b["rays"]["chord"]["points"][-1],"Own saved TWO",teal,(10,-23)),
    (harbor["inlet_B"],"Named inlet",gold,(2,16)),
]:
    label(ax,p,dims,t,c,o)
ax.set(xlim=(.9,7.1),ylim=(-3.99,2.45))

ax, dims = axes[1,1], (0,2)
prepare(ax, "D   NINTH, native optics and appointed Standing", "Native X", "Native Z")
for boundary in ninth["perch"]["aperture"] + [ninth["perch"]["eighth"]]:
    line(ax,boundary[:2],dims,gray,lw=3,alpha=.62)
trial = ninth["trial_referral"]["chart_A"]
line(ax, trial["mathematical_NINTH_aim_at_Road"]["path"],dims,teal,lw=1.9,ls="--",label="NINTH candidate sightline")
line(ax, trial["separate_native_light"]["path"],dims,gold,lw=1.8,ls="-.",label="Independent Light")
line(ax,[a_eye,a_chord["points"][-1]],dims,blue,lw=1.1,ls=":",label="Proxy Bearing ONE")
line(ax,a_road["points"],dims,ink,lw=1.85,label="Authored Road")
fill(ax,a["faces"]["upper"],dims,teal,alpha=.08)
for p,t,c,o in [
    (ninth_origin,"NINTH Perch",teal,(7,12)),(a_eye,"Comparison Eye",blue,(9,-21)),
    (a_light,"Independent Light",gold,(6,20)),(road_hit,"Road upper hit",ink,(12,-13)),
    (harbor["inlet_A"],"Named inlet",gold,(10,9)),
]:
    label(ax,p,dims,t,c,o)
ax.set(xlim=(1.55,5.92),ylim=(-3.84,1.62))
ax.legend(loc="upper right",frameon=False,fontsize=8.25)
fig.text(.087,.035,"Sources carry separate owner, phase and finite section. Neither signed presentation supplies an installed Eye–Camera mount, an opened Mouthing or an actual issuing act.",size=9.4,color=gray)
fig.savefig(args.plate,dpi=166,facecolor=paper)
