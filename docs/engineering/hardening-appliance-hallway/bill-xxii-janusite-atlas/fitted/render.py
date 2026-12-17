"""Render the native-registered Atlas plates without changing source geometry."""

import json
from pathlib import Path
from textwrap import fill

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Circle, Polygon, Rectangle
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
import numpy as np

HERE = Path(__file__).resolve().parent
PAPER, INK, MUTED = "#f7f5ee", "#162d3b", "#536775"
TEAL, BLUE, RED, GOLD = "#087569", "#315a93", "#ad4b3d", "#955f21"
GREY, LIGHT_GRID = "#656f70", "#dce6df"


def figure(number, title, subtitle):
    fig = plt.figure(figsize=(16, 10), facecolor=PAPER)
    fig.text(.049, .952, f"BILL GREEN XXII  /  JANUSITE MACHINE ATLAS  /  PLATE {number}",
             fontsize=10, weight="bold", color=TEAL)
    fig.text(.048, .890, title, fontsize=25, weight="bold", color=INK)
    fig.text(.049, .839, subtitle, fontsize=10.8, color=MUTED)
    return fig


def axes(ax, title, x=None, y=None, equal=False):
    ax.set_title(title, loc="left", color=INK, fontsize=10.8, weight="bold")
    if x is None:
        ax.set_axis_off()
        return
    ax.set(xlabel=x, ylabel=y, facecolor="white")
    ax.spines[["right", "top"]].set_visible(False)
    ax.grid(True, color=LIGHT_GRID, lw=.7)
    ax.set_axisbelow(True)
    ax.tick_params(labelsize=7.5)
    if equal:
        ax.set_aspect("equal", adjustable="box")


def line(ax, points, dims, color, name=None, style="-", arrow=False):
    p = np.asarray(points)[:, list(dims)]
    ax.plot(*p.T, ls=style, lw=1.55, color=color, label=name)
    if arrow:
        a, b = p[-2:]
        ax.annotate("", b, a + .65 * (b-a), arrowprops={"arrowstyle":"->","color":color,"lw":1.3})


def point(ax, p, dims, color, name=None, offset=(6,5)):
    p = np.asarray(p)[list(dims)]
    ax.scatter(*p, color=color, s=24, zorder=8)
    if name:
        ax.annotate(name, p, xytext=offset, textcoords="offset points", color=color, fontsize=8.2)


def legend(ax, where="best"):
    ax.legend(loc=where, fontsize=7.5, facecolor="white", edgecolor="none", framealpha=.93)


def note(ax, y, title, body, width=43):
    ax.text(.01,y,title,transform=ax.transAxes,weight="bold",va="top",fontsize=9.6,color=BLUE)
    ax.text(.01,y-.092,fill(body,width),transform=ax.transAxes,va="top",fontsize=8.7,
            color=INK,linespacing=1.21)


def close(points):
    return list(points) + [points[0]]


def box_vertices(bounds):
    lo, hi = bounds
    points = [(x,y,z) for x in (lo[0],hi[0]) for y in (lo[1],hi[1]) for z in (lo[2],hi[2])]
    faces = [(0,1,3,2),(4,5,7,6),(0,1,5,4),(2,3,7,6),(0,2,6,4),(1,3,7,5)]
    return [[points[i] for i in f] for f in faces]


def w3(points):
    q=np.asarray(points)
    return q[:,[0,2,1]]


def line3(ax, points, color, label=None, style="-", width=1.65):
    ax.plot(*w3(points).T, color=color, lw=width, ls=style, label=label)


def plane3(ax, points, color, opacity):
    ax.add_collection3d(Poly3DCollection([w3(points)], facecolor=color, edgecolor=color,
                                        alpha=opacity, linewidth=.7))


def annotation3(ax, point, title, color, offset=(.07,.04,.08)):
    p = w3([point])[0]
    ax.scatter(*p, s=20, color=color, depthshade=False)
    ax.text(p[0]+offset[0],p[1]+offset[1],p[2]+offset[2],title, color=color, fontsize=8)


def ring(center, radius):
    x,y,z=center
    return [[x+radius*np.cos(t),y,z+radius*np.sin(t)] for t in np.linspace(0,2*np.pi,97)]


def footer(fig, file, content):
    fig.text(.05,.048,content,fontsize=8.9,color=MUTED)
    fig.savefig(HERE/file,dpi=164,facecolor=PAPER)
    plt.close(fig)


def volume(w):
    fig=figure("09","The assembled read · Seat to the retained /02 opening",
               "Owner A native registration · filed TURN 1 → current TURN 2 · Needle occasion 12 · common loaded joint held")
    main=fig.add_axes([.055,.11,.63,.70],projection="3d",facecolor=PAPER)
    small=fig.add_axes([.710,.482,.246,.299])
    proof=fig.add_axes([.710,.115,.252,.298])
    m=w["measured_opening"]
    stock=w["seated_and_prepared_stock"]
    cont=w["continuing"]
    # Use one native frame for registered parts. No separation is cartographic offset.
    for floor in stock["axle"]["floor"]:
        for face in box_vertices(floor):
            plane3(main,face,GREY,.13)
    for face in box_vertices(stock["axle"]["stock"]["bounds"]):
        plane3(main,face,BLUE,.27)
    plane3(main,stock["fixed_Square_A"]["corners"],TEAL,.10)
    line3(main,close(stock["fixed_Square_A"]["corners"]),TEAL,"Fixed HERE Square",":")
    line3(main,ring(stock["groundward"]["center"],stock["groundward"]["radius"]),TEAL,"Groundward Landinging","--")
    coil=[s["point"] for s in stock["coil"]["stations"]]
    line3(main,coil,TEAL,"Prepared NEXT Coiling")
    for unit in stock["native_piece"]["lower"]+stock["native_piece"]["upper"]:
        line3(main,unit,GREY,width=.7)
    annotation3(main,stock["fixed_seat"],"Seat",INK,(.26,.01,-.07))
    annotation3(main,stock["sacral"],"Sacral",RED,(-.66,-.05,.05))
    for hip in stock["hips"].values():
        main.scatter(*w3([hip])[0],s=11,color=RED,depthshade=False)
    annotation3(main,stock["eye"],"Eye",BLUE)
    annotation3(main,stock["light"],"Light",GOLD)
    annotation3(main,stock["NINTH_survey_origin"],"NINTH",BLUE)
    for key, path in stock["optical_paths_comparison"].items():
        line3(main,path,GOLD if key=="light" else MUTED,style=":")
    for s,col in zip(stock["prior_seat_support_trials"]["sleeves"],[RED,GOLD]):
        line3(main,s["stock"]["ends"],col,style="--")
    line3(main,stock["prior_seat_support_trials"]["sleeves"][0]["collar"]["path"],RED,
          "Earlier Collar and Sleeve",":")
    line3(main,[stock["archived_head"]["point"],stock["archived_head"]["toward"]],GREY,
          "Earlier Head reference",":")
    annotation3(main,stock["archived_v14_Back_Wall"]["point_A"],"V14 Back Wall",GREY,(-1.13,.06,.09))
    plane3(main,m["corners_A"],BLUE,.13)
    line3(main,close(m["corners_A"]),BLUE,"Elected 4 × 4 /02")
    plane3(main,m["nearby_cage_interface"]["face_corners_A"],GOLD,.23)
    line3(main,m["nearby_cage_interface"]["intersection_A"],GOLD,"Adjacent interface comparison","--")
    q=m["stock_and_line_comparisons"]
    line3(main,q["xt_toward_yt"]["placed_A"],TEAL,"Signed XT TOWARD YT")
    line3(main,q["yt_toward_yt"]["placed_A"],GOLD,"Centered six-unit YT")
    line3(main,q["nominal_needle_against_same_receiver"]["placed_A"],RED,"Nominal Needle")
    annotation3(main,m["center_A"],"Road endpoint",BLUE)
    five=stock["structural_five"]
    plane3(main,five["boundary"],GOLD,.12)
    line3(main,close(five["boundary"]),GOLD,"Prepared structural FIVE",":")
    main.set(xlabel="A X (u)",ylabel="A Z (u)",zlabel="A Y (u)",
             xlim=(.95,7.65),ylim=(-5.1,1.65),zlim=(-1.05,8.6),
             box_aspect=(6.7,6.75,9.65))
    main.view_init(elev=23,azim=-63)
    main.tick_params(labelsize=7)
    main.legend(fontsize=7,loc="upper left",facecolor="white",edgecolor="none")

    axes(small,"B signed read of A's receiver","Native B Y (u)","Native B Z (u)")
    line(small,close(m["corners_B"]),(1,2),BLUE,"A's signed /02 receiver")
    line(small,q["yt_toward_yt"]["placed_B"],(1,2),GOLD,"A's straight SIX in B",arrow=True)
    point(small,cont["retained_WEDGE"]["A_projected_here_comparison_in_B"],(1,2),GOLD,"A WEDGE",(5,6))
    point(small,cont["retained_WEDGE"]["B_real_here_in_B"]["center"],(1,2),TEAL,"B own HERE",(-2,-14))
    small.set(xlim=(1.62,6.46),ylim=(-7.55,1.02))
    legend(small,"lower right")

    axes(proof,"Source and physical standing")
    note(proof,.94,"FILE · Needle · Pocketing","Garden Notes source revision is retained, authored TERMs differ. Rooming/01 → Pocketing /02 at [0,0].")
    note(proof,.64,"Prepared · elected · acquired record","Stock and separate support comparisons are prepared. The elected receiver and filed TURN record retain exact source custody.")
    note(proof,.34,"Actual fitted assembly","Mounted ordered opening and signed axle hand need the same supported material occasion.")
    footer(fig,"09-volumetric-assembly.png",
           "The world coordinates are native. Earlier Head, body, structural FIVE, and optical controls are retained comparison layers.")

def sections(w):
    fig=figure("10","Exploded inspection · opening, support and interface",
               "Each view retains its native coordinates. Open joins appear as gaps or absent endpoints.")
    axs=fig.subplots(2,3).flat
    fig.subplots_adjust(left=.067,right=.950,top=.788,bottom=.115,wspace=.40,hspace=.52)
    plan,elev,sec,axle,body,face=axs
    m=w["measured_opening"]
    stock=w["seated_and_prepared_stock"]
    q=m["stock_and_line_comparisons"]

    axes(plan,"Plan · same source locations","A X (u)","A Z (u)",True)
    line(plan,close(stock["fixed_Square_A"]["corners"]),(0,2),TEAL,"Fixed HERE Square",":")
    line(plan,ring(stock["groundward"]["center"],stock["groundward"]["radius"]),(0,2),TEAL,"Groundward Landinging","--")
    line(plan,close(m["corners_A"]),(0,2),BLUE,"Retained /02")
    line(plan,m["nearby_cage_interface"]["intersection_A"],(0,2),GOLD,"Geometric face cut")
    point(plan,q["xt_toward_yt"]["placed_A"][0],(0,2),TEAL,"XT origin",(-37,6))
    point(plan,q["nominal_needle_against_same_receiver"]["placed_A"][0],(0,2),RED,"Needle",(4,-12))
    point(plan,m["center_A"],(0,2),BLUE,"Road endpoint",(4,-9))
    plan.set(xlim=(.78,6.26),ylim=(-5.25,1.35))
    legend(plan,"upper left")

    axes(elev,"Elevation · finite receiver and lines","A Z (u)","A Y (u)")
    line(elev,close(m["corners_A"]),(2,1),BLUE,"4 × 4 receiver")
    for key,col,label in [("xt_toward_yt",TEAL,"XT TOWARD YT"),("yt_toward_yt",GOLD,"Centered YT"),
                          ("nominal_needle_against_same_receiver",RED,".35 u nominal Needle")]:
        line(elev,q[key]["placed_A"],(2,1),col,label,arrow=True)
    point(elev,m["center_A"],(2,1),BLUE,"Road ends",(6,5))
    elev.set(xlim=(-3.55,1.23),ylim=(-.66,8.88))
    legend(elev,"upper right")

    axes(sec,"Section · receiver-normal distances","Local V (u)","Local N (u)")
    sec.axvspan(-2,2,facecolor="#dceee4",alpha=.9)
    sec.axhline(0,color=BLUE,lw=1,label="Receiver N=0")
    for key,col,label in [("xt_toward_yt",TEAL,"−2.032048 u"),("yt_toward_yt",GOLD,"YT coplanar"),
                          ("nominal_needle_against_same_receiver",RED,"−3.041898 u")]:
        line(sec,q[key]["local_UVN"],(1,2),col,label,arrow=True)
    sec.set(xlim=(-2.25,7.02),ylim=(-3.45,.75))
    legend(sec,"upper right")

    axes(axle,"Stock section · A Y=.12–.16","A X (u)","A Z (u)",True)
    for lo,hi in stock["axle"]["floor"]:
        axle.add_patch(Rectangle((lo[0],lo[2]),hi[0]-lo[0],hi[2]-lo[2],fc="#dce8de",ec="#a2b7a6"))
    turn=stock["axle"]["axle"]
    lo,hi=turn
    axle.add_patch(Rectangle((lo[0],lo[2]),hi[0]-lo[0],hi[2]-lo[2],fc=BLUE))
    axle.add_patch(Rectangle((2.9,-3.1),.2,.2,fill=False,ec=INK,lw=1.1))
    axle.text(2.65,-3.31,".12 stock / .20 bore",fontsize=8,color=INK)
    axle.set(xlim=(2.61,3.39),ylim=(-3.4,-2.57))

    axes(body,"Earlier support couplings","A Z (u)","A Y (u)")
    prior=stock["prior_seat_support_trials"]
    lo,hi=prior["needle_cushion"]["bounds"]
    body.add_patch(Rectangle((lo[2],lo[1]),hi[2]-lo[2],hi[1]-lo[1],fc="#dce8de",ec=TEAL))
    for trial,co,name in zip(prior["sleeves"],(BLUE,GOLD),("Posterior sleeve","Sacral sleeve")):
        line(body,trial["stock"]["ends"],(2,1),co,name,arrow=True)
    fitting=prior["sleeves"][0]
    line(body,fitting["collar"]["path"],(2,1),TEAL,"Filed Collar")
    point(body,fitting["stock"]["ends"][1],(2,1),BLUE,"Valve",(6,-11))
    line(body,q["nominal_needle_against_same_receiver"]["placed_A"],(2,1),RED,"Nominal Needle")
    body.set(xlim=(-3.63,-1.22),ylim=(.98,2.06))
    legend(body,"upper right")

    axes(face,"Neighbor face cut · retained frame","A X (u)","A Z (u)",True)
    control=m["nearby_cage_interface"]
    line(face,close(control["face_corners_A"]),(0,2),GOLD,"X=5.5 candidate")
    line(face,close(m["corners_A"]),(0,2),BLUE,"Retained /02 Wall")
    point(face,m["center_A"],(0,2),TEAL,"center",(7,-12))
    face.text(.03,.05,"Angle 11.697353°\nCut at Z=−.947971 u",transform=face.transAxes,fontsize=8,color=INK,
              bbox={"fc":"white","ec":"none","alpha":.86})
    face.set(xlim=(5.24,5.75),ylim=(-1.57,-.43))
    legend(face,"upper left")
    footer(fig,"10-exploded-inspection.png",
           "Receiver clips show a plane-only comparison. Finite section thickness, loaded opening and commissioned interface remain held.")


def continuity(w):
    fig=figure("11","Continuing Standing from the retained File",
               "One recorded succession with reversible Regard. The two permitted Footing courses and the harmonic source retain their own scope.")
    axs=fig.subplots(2,3).flat
    fig.subplots_adjust(left=.066,right=.950,top=.788,bottom=.115,wspace=.36,hspace=.50)
    history,sixg,foot,disk,arc,sound=axs
    cont=w["continuing"]
    stock=w["seated_and_prepared_stock"]
    axes(history,"One history · four Regardings")
    note(history,.94,"One recorded order","Filed /02 TURN 1, occasion 11 → appointed Needle 12 → TURN 2, occasion 14.")
    note(history,.64,"One source, two authored TERMs","A forward / A reverse Regard and B forward / B reverse Regard retain the same material order.")
    note(history,.34,"PENDING UN-BUTTONING","Prepared framing retains the original source. Qualified Lanterning and new material consequence are held.")

    axes(sixg,"Centered straight SIX","Station on YT","Signed stock-axis extent (u)")
    sixa=np.asarray(cont["reversible_straight_six"]["A"])
    sixb=np.asarray(cont["reversible_straight_six"]["B"])
    a=[0.,sixa[1,1]-sixa[0,1]]
    b=[0.,sixb[1,2]-sixb[0,2]]
    line(sixg,[[0,a[0]],[1,a[1]]],(0,1),TEAL,"A along +Y",arrow=True)
    line(sixg,[[0,b[0]],[1,b[1]]],(0,1),BLUE,"B along −Z",arrow=True)
    sixg.set(xticks=[0,1],xticklabels=["Center","SIX"],ylim=(-6.55,6.55))
    legend(sixg,"upper left")

    axes(foot,"Two lawful Footing courses")
    note(foot,.94,cont["Footings"]["courses"][0],"Prepared finite source and opposed support can be regarded and Returned.")
    note(foot,.64,cont["Footings"]["courses"][1],"Independent elected direction carries its own prepared comparison.")
    note(foot,.34,"Continuing acquirement","Actual Tail PINNING, Footings, signed YT/OAG, Road→Gauge and reciprocal EIGHTH are held.")

    axes(disk,"Workshop disk · stationary HERE","Workshop X (u)","Workshop Z (u)",True)
    historic=stock["historical_disk"]
    line(disk,close(historic["here"]),(0,2),INK,"HERE square ±.7")
    disk.add_patch(Circle((0,0),historic["landinging"]["radius"],fill=False,ec=TEAL,label="Outer radius .48"))
    disk.add_patch(Circle((0,0),stock["historical_disk_opening_radius"],fill=False,ec=GOLD,ls="--",label="Open radius .24"))
    point(disk,[0,0,0],(0,2),BLUE,"ZERO")
    disk.set(xlim=(-.81,.81),ylim=(-.81,.81))
    legend(disk,"lower right")

    axes(arc,"M07 · Reference vs Traversaling","Native A Z (u)","Native A Y (u)")
    arcs=cont["glass_arcs"]
    line(arc,arcs["reference_A"],(2,1),BLUE,"Fixed Reference",arrow=True)
    line(arc,arcs["particular_A"],(2,1),TEAL,"Particular Traversaling",arrow=True)
    for p,st in zip(arcs["particular_A"],range(24,29)):
        point(arc,p,(2,1),TEAL,f"/{st}",(-6,6))
    arc.set(xlim=(-3.10,-2.0),ylim=(3.573,3.681))
    legend(arc,"lower center")

    axes(sound,"TWO–FIVE–SEVEN reference","Entered extent q (u)","Bounded frequency ratio")
    source=cont["harmonic_reference"]["half"]
    chord=source["chord"]
    extent=np.linspace(0,source["available"],65)
    ratio=chord/(chord+extent)
    sound.plot(extent,ratio,color=TEAL,label="Existing d/(d+q) reference")
    midpoint=[source["entered"],source["ratio"]]
    point(sound,midpoint,(0,1),BLUE,"Prepared midpoint",(6,5))
    sound.set(ylim=(.907,1.011))
    legend(sound,"lower left")

    footer(fig,"11-continuing-standing.png",
           "Reverse Regard preserves the TURN. The historic disk and M07 trial remain in their own frames; reference Sounding carries no operative Tone.")


if __name__ == "__main__":
    w=json.loads((HERE/"witness.json").read_text())
    volume(w)
    sections(w)
    continuity(w)
