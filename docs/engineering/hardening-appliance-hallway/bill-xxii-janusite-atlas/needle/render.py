"""Render the two Needle plates from the signed Atlas witness."""
import json
from pathlib import Path
from textwrap import fill

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Circle, Rectangle
import numpy as np

FOLDER = Path(__file__).resolve().parent
INK, MUTED, PAPER = "#172d3b", "#526678", "#f7f5ee"
BLUE, TEAL, RED, GOLD = "#345c96", "#087569", "#a34539", "#945e22"


def axes(plate, title, subtitle):
    fig, subplots = plt.subplots(2, 3, figsize=(16, 10), facecolor=PAPER)
    fig.subplots_adjust(left=.064, right=.95, top=.788, bottom=.115, wspace=.39, hspace=.50)
    fig.text(.050, .947, f"BILL GREEN XXII  /  JANUSITE MACHINE ATLAS  /  PLATE {plate}",
             fontsize=10, weight="bold", color=TEAL)
    fig.text(.048, .894, title, fontsize=24, weight="bold", color=INK)
    fig.text(.050, .839, subtitle, fontsize=10.5, color=MUTED)
    return fig, subplots.flat


def panel(ax, title, x="", y="", equal=False):
    ax.set_title(title, loc="left", color=INK, fontsize=10.9, weight="bold")
    if not x:
        ax.set_axis_off()
        return
    ax.set(xlabel=x, ylabel=y, facecolor="white")
    ax.spines[["right", "top"]].set_visible(False)
    ax.grid(True, color="#dde8e0", linewidth=.7)
    ax.set_axisbelow(True)
    ax.tick_params(labelsize=8)
    if equal:
        ax.set_aspect("equal", adjustable="box")


def path(ax, points, dim, color, label=None, style="-", directed=False):
    p = np.asarray(points)[:, list(dim)]
    ax.plot(*p.T, linestyle=style, color=color, lw=1.6, label=label)
    if directed:
        a, b = p[-2:]
        ax.annotate("", b, a+(b-a)*.64, arrowprops={"arrowstyle":"->","color":color,"lw":1.25})


def dot(ax, point, dim, color, name, pos=(5, 6)):
    p = np.asarray(point)[list(dim)]
    ax.scatter(*p, color=color, s=24, zorder=5)
    ax.annotate(name, p, xytext=pos, textcoords="offset points", color=color, fontsize=8)


def note(ax, y, headline, body):
    ax.text(.0, y, headline, transform=ax.transAxes, va="top",
            fontsize=9.7, weight="bold", color=BLUE)
    ax.text(.0, y-.104, fill(body, 43), transform=ax.transAxes, va="top",
            fontsize=8.8, color=INK, linespacing=1.25)


def legend(ax, loc="best"):
    ax.legend(loc=loc, fontsize=7.1, facecolor="white", edgecolor="none", framealpha=.93)


def save(fig, file, footer):
    fig.text(.050,.047,footer,color=MUTED,fontsize=9)
    fig.savefig(FOLDER/file, dpi=165, facecolor=PAPER)
    plt.close(fig)


def opening(w):
    fig, (plan, section, local, sleeves, seam, filing) = axes(
        "07", "Follow the Needle through THIS ONE Pocketing",
        "ROOMING/01 · Pocketing /02 · Seat 1 → confirmation 4 → opening 7 · TURN 1 · predecessor 0 · new-aperture",
    )
    opening = w["opening"]["A"]
    curves = opening["chain"]
    wall = opening["ordered_signed_receiver_corners"]
    panel(plan, "Originating XT and /02 Wall", "Native A X (u)", "Native A Z (u)", True)
    for name, col, label in [
        ("FIRST_XT", TEAL, "Cylinder → Computer"),
        ("SECOND_XT", BLUE, "/02 SECOND XT edge"),
        ("Nominal_Needle_shaft", RED, "Nominal Needle"),
    ]:
        path(plan, curves[name]["endpoints"], (0,2), col, label, directed=True)
    dot(plan, curves["Nominal_Needle_shaft"]["endpoints"][0], (0,2), RED, "Needle", (5,5))
    dot(plan, opening["pin"], (0,2), TEAL, "Groundward / Pin", (5,-13))
    dot(plan, opening["center"], (0,2), BLUE, "/02 center", (6,-12))
    plan.set(xlim=(1.9,6.65),ylim=(-3.48,1.35))
    legend(plan,"upper left")

    panel(section,"Ordered lines against /02", "Native A Z (u)", "Native A Y (u)")
    path(section, wall+[wall[0]], (2,1), BLUE, "4 × 4 receiver")
    path(section, curves["XT_TOWARD_YT_FROM_HERE"]["endpoints"], (2,1), TEAL, "XT TOWARD YT", directed=True)
    path(section, curves["YT_TO_YT_native_reverse_comparison"]["endpoints"], (2,1), GOLD, "Native reverse YT", directed=True)
    dot(section, opening["head"], (2,1), RED, "Head", (7,2))
    dot(section, opening["tail"], (2,1), BLUE, "Tail", (7,-10))
    section.set(xlim=(-3.52,1.58),ylim=(-.63,8.99))
    legend(section,"upper right")

    panel(local, "Signed Wall-normal offsets", "Receiver V (u)", "Normal N (u)")
    local.axhline(0, color=BLUE, linewidth=1.3, label="Wall N=0")
    local.axvspan(-2,2,color="#e4eee7",alpha=.80)
    for name,col,label in [
        ("FIRST_XT",TEAL,"FIRST XT"),
        ("XT_TOWARD_YT_FROM_HERE",BLUE,"XT TOWARD YT"),
        ("YT_TO_YT_native_reverse_comparison",GOLD,"Reverse YT"),
        ("Nominal_Needle_shaft",RED,"Nominal Needle"),
    ]:
        path(local,curves[name]["ordered_local_UBasis_VBasis_normal"],(1,2),col,label,directed=True)
    local.set(xlim=(-2.25,7.04),ylim=(-3.55,.81))
    legend(local,"upper right")

    panel(sleeves, "Needle, Cushion and Collar", "Native A Z (u)", "Native A Y (u)")
    m=w["medium"]
    p,q=m["needle_and_cushion"]["A"]["bounds"]
    sleeves.add_patch(Rectangle((p[2],p[1]),q[2]-p[2],q[1]-p[1],facecolor="#dcece2",edgecolor=TEAL))
    path(sleeves,m["paths"]["needle"],(2,1),RED,".35 u nominal shaft")
    for fit,col in zip(m["valve_and_sleeve_candidates"],(BLUE,GOLD)):
        path(sleeves,fit["stock"]["ends"],(2,1),col,fit["name"].split("-aligned")[0]+" sleeve",directed=True)
    fit=m["valve_and_sleeve_candidates"][0]
    path(sleeves,fit["collar"]["path"],(2,1),TEAL,"Filed Collar")
    dot(sleeves,fit["stock"]["ends"][1],(2,1),BLUE,"Valve",(5,-10))
    sleeves.set(xlim=(-3.63,-1.20),ylim=(.98,2.04))
    legend(sleeves,"upper right")

    panel(seam,"Nearest census interface comparison","Native A X (u)","Native A Z (u)",True)
    boundary=w["cage_interface_control"]["first"]["corners"]
    path(seam,boundary+[boundary[0]],(0,2),GOLD,"Cage interface X=5.5")
    path(seam,wall+[wall[0]],(0,2),BLUE,"Elected /02 plane")
    dot(seam,opening["center"],(0,2),TEAL,"/02 center",(7,-11))
    seam.set(xlim=(5.21,5.80),ylim=(-1.57,-.43))
    legend(seam,"upper left")

    panel(filing, "Keep the selected File in custody")
    note(filing,.92,"FROM → TOWARD","Folder membership and authored source → exact File, TERM and the signed receiver.")
    note(filing,.62,"ONE TURN → both directions","FT and TF keep one source. Exact signed axle hand and same opening are held.")
    note(filing,.32,"PENDING UN-BUTTONING","The existing conditional Lanterning rule and release guard furnish the writer’s source.")

    save(fig,"07-needle-opening.png",
         "The native Eye reaches the signed center. Neither parallel material line establishes directed common-opening incidence.")


def zero_and_arcs(w):
    fig, (ring, coil, body, arcs, residual, context) = axes(
        "08", "Through ZERO and the two arcs FROM HERE",
        "Workshop trial and present native stock use distinct coordinate scales. M07 preserves the separate signed Reference and Traversaling curves.",
    )
    zero=w["through_ZERO"]
    fixed=zero["workshop_fixed"]
    panel(ring,"Stationary historical HERE", "Workshop X (u)", "Workshop Z (u)", True)
    square=fixed["here"]
    path(ring,square+[square[0]],(0,2),INK,"HERE square ±.7 u")
    ring.add_patch(Circle((0,0),fixed["landinging"]["radius"],fill=False,ec=TEAL,label="Outer radius .48"))
    ring.add_patch(Circle((0,0),zero["workshop_inner_opening_radius"],fill=False,ec=GOLD,ls="--",label="Opening radius .24"))
    dot(ring,[0,0,0],(0,2),BLUE,"Fixed ZERO")
    ring.set(xlim=(-.83,.83),ylim=(-.83,.83))
    legend(ring,"lower right")

    panel(coil,"Current Coil THROUGH Groundward", "Native A X (u)", "Native A Y (u)")
    stations=[s["point"] for s in zero["native_coil"]["stations"]]
    path(coil,stations,(0,1),TEAL,"45° / .125 u per step",directed=True)
    ground=zero["native_Groundward_center"]
    dot(coil,ground,(0,1),INK,"Fixed HERE / ZERO",(8,7))
    dot(coil,stations[0],(0,1),BLUE,"0",(-12,3))
    dot(coil,stations[-1],(0,1),GOLD,"16",(6,-11))
    coil.add_patch(Rectangle((2.9,.12),.2,.04,facecolor=BLUE,alpha=.36,label="Axle section at Y=.12–.16"))
    coil.set(xlim=(1.31,4.73),ylim=(-1.12,1.24))
    legend(coil,"upper left")

    panel(body,"MEDIUM Human Machine Piece", "Native A Z (u)", "Native A Y (u)")
    medium=w["medium"]
    for key,color in (("lower",TEAL),("upper",MUTED)):
        for p in medium["machine_piece"][key]:
            path(body,p,(2,1),color)
    for p,color,label,pos in (
        (medium["eye"],BLUE,"Eye",(8,1)),
        (medium["light"],GOLD,"Independent Light",(-56,6)),
        (medium["fitment"]["sacral"],RED,"Sacral",(-39,-7)),
        (medium["fitment"]["monitorReference"],TEAL,"Monitor",(-37,5)),
    ):
        dot(body,p,(2,1),color,label,pos)
    body.set(xlim=(-3.70,-.69),ylim=(-.13,3.87))

    m=w["glass_arcs"]
    panel(arcs,"M07 at ordered stations /24–/28", "Native A Z (u)", "Native A Y (u)")
    path(arcs,m["reference_A"],(2,1),BLUE,"Fixed Reference",directed=True)
    path(arcs,m["particular_A"],(2,1),TEAL,"Particular Traversaling",directed=True)
    for point, index in zip(m["particular_A"],range(24,29)):
        dot(arcs,point,(2,1),TEAL,f"/{index}",(-9,7))
    arcs.set(xlim=(-3.10,-1.98),ylim=(3.577,3.685))
    legend(arcs,"lower center")

    panel(residual,"Same stations, signed difference","Native station","Particular − Reference (u)")
    delta_a=np.asarray(m["particular_minus_reference_A_u"])[:,1]
    delta_b=np.asarray(m["particular_minus_reference_B_u"])[:,2]
    residual.plot(np.arange(24,29),delta_a,"o-",color=TEAL,label="World A +Y")
    residual.plot(np.arange(24,29),delta_b,"o-",color=BLUE,label="World B −Z")
    residual.set(xticks=range(24,29),ylim=(-.068,.068))
    legend(residual,"upper right")

    panel(context,"HERE HERE for RE-REFERENCING")
    note(context,.92,"Native medium references","Monitor chord 2.533895223 u. The separate Footing comparison differs by +.1 u.")
    note(context,.62,"Two contextual readings","A little too snug · A little too loose. Preserve the previous signed source and actual receiver.")
    note(context,.32,"Retain the owner and TURN","Human election returns to the existing source. Contextual words supply no fit tolerance or new action.")
    save(fig,"08-zero-arcs.png",
         "M07 developed difference +.006101269 u. The historical disk scale, native axle coupon and installed seat remain distinct.")


if __name__ == "__main__":
    witness = json.loads((FOLDER/"witness.json").read_text())
    opening(witness)
    zero_and_arcs(witness)
