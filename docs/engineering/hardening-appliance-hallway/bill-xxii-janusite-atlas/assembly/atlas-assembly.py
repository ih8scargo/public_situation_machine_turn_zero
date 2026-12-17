"""Render the three assembly extensions from the signed operand register."""
import json
from pathlib import Path
from textwrap import fill

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Circle, FancyBboxPatch, Rectangle
import numpy as np

ROOT = Path(__file__).resolve().parent
INK, SOFT, PAPER = "#172d3b", "#526678", "#f7f5ee"
TEAL, BLUE, GOLD, RED = "#087569", "#345c96", "#945e22", "#a34539"


def figure(n, title, sub, size=(16, 10)):
    f=plt.figure(figsize=size,facecolor=PAPER)
    f.text(.045,.947,f"BILL GREEN XXII   /   JANUSITE MACHINE ATLAS   /   PLATE {n}",color=TEAL,
           weight="bold",fontsize=10)
    f.text(.043,.889,title,color=INK,weight="bold",fontsize=26)
    f.text(.046,.836,sub,color=SOFT,fontsize=11)
    return f


def axis(ax, title, xlabel, ylabel):
    ax.set_title(title,loc="left",weight="bold",color=INK,fontsize=11.6)
    ax.set(xlabel=xlabel,ylabel=ylabel,facecolor="white")
    ax.spines[["right","top"]].set_visible(False)
    ax.grid(True,color="#e1e9e3",lw=.7)
    ax.set_axisbelow(True)
    ax.tick_params(labelsize=8)


def line(ax, points, axes, col, label=None, style="-"):
    q=np.array(points)
    ax.plot(q[:,axes[0]],q[:,axes[1]],style,color=col,lw=1.7,label=label)


def mark(ax,p,axes,c,name=None,offset=(5,5)):
    xy=[p[a] for a in axes]
    ax.scatter(*xy,s=23,color=c,zorder=8)
    if name: ax.annotate(name,xy,xytext=offset,textcoords="offset points",fontsize=8,color=c)


def arrow(ax,coords,dims,c,label=None,offset=(5,5)):
    a,b=np.array(coords)[[0,-1]][:,list(dims)]
    ax.annotate("",b,a,arrowprops={"arrowstyle":"->","color":c,"lw":1.7})
    if label: mark(ax,coords[-1],dims,c,label,offset)


def card(ax,title,body,color, width=37):
    ax.set(xlim=(0,1),ylim=(0,1))
    ax.axis("off")
    ax.add_patch(FancyBboxPatch((.012,.038),.974,.925,boxstyle="round,pad=0,rounding_size=.05",
                                facecolor="white",edgecolor="#d6e1dc",lw=1))
    ax.text(.075,.833,title,color=color,weight="bold",fontsize=11,va="top")
    ax.text(.075,.595,fill(body,width),color=INK,fontsize=8.8,va="top",linespacing=1.24)


def legend(ax,place="best"):
    ax.legend(loc=place,frameon=True,facecolor="white",edgecolor="none",fontsize=7.5)


def save(fig,name,foot):
    fig.text(.046,.045,foot,fontsize=9.4,color=SOFT)
    fig.savefig(ROOT/name,dpi=162,facecolor=PAPER)
    plt.close(fig)


def approach(d):
    fig=figure("04","Canonical Approach and the offered FIRST TURN",
               "Eight Human-appointed presentation moments. Prep, Regard, election and consequence retain separate native guards.")
    spec=fig.add_gridspec(3,4,height_ratios=[1.20,1.20,1.78])
    fig.subplots_adjust(left=.045,right=.957,top=.792,bottom=.108,wspace=.15,hspace=.19)
    rows=[
       ("1 · Initial TOUCH","AT REST + signed introductory Holding. Seat and the existing inaugural PUFFING; no new COB.",TEAL),
       ("2 · ROUNDABOUT","Same globular COB. Existing Regard and exact Return. Public approach and automatic reveal remain open.",TEAL),
       ("3 · SWIRLING","Seated signed Swirl qualifies FROM WITHIN. Dense samples keep the native cap and real short refusal.",BLUE),
       ("4 · Extent toward Door","Show direction and terminal reach. The Swirl packet itself carries direction; terminal Door binding is open.",GOLD),
       ("5 · Door press","Elected Door and addressed receiver. Reopening preserves phase. Only ROOMING/01 has prepared inaugural pockets.",BLUE),
       ("6 · TAP LOCK","Directed finite Pocketing address. Exact signed face A and current sequence. Confirmation consumes the LOCK.",BLUE),
       ("7 · Tractioning","Prepared reference and first eligible authored edit. The exact loaded traction and supported FIVE remain held.",GOLD),
       ("8 · SWIPING DOWN","Material Cross LOCK and signed DOWN from upper Monitor. Eligible release is a separate qualification.",RED)]
    for idx,args in enumerate(rows):
        card(fig.add_subplot(spec[idx//4,idx%4]),*args)
    plan=fig.add_subplot(spec[2,:2])
    axis(plan,"Eight surveyed Gallery doors · seated comparative plan","Native A X (u)","Native A Z (u)")
    eye=d["native_camera"]["eye_A"]["position"]
    mark(plan,eye,(0,2),BLUE,"Seated Eye",(5,-15))
    for item in d["doors"]:
        p=item["center_A"]
        rear=item["rear_relative_to_fixed_Eye_plus_Z"]
        c=TEAL if item["inaugural_directed_receivers"] else GOLD if rear else SOFT
        line(plan,[eye,p],(0,2),c,None,":")
        mark(plan,p,(0,2),c,item["id"][-2:])
    plan.text(.04,.96,"Gold: rear of the fixed +Z Eye · Teal: /01 prepared receiver",transform=plan.transAxes,fontsize=8,color=SOFT,va="top",
              bbox={"facecolor":"white","edgecolor":"none","alpha":.88})
    text=fig.add_subplot(spec[2,2:])
    text.axis("off")
    text.set(xlim=(0,1),ylim=(0,1))
    text.set_title("THREE appointed Relationings · inherited events retained",loc="left",fontsize=11.6,color=INK,weight="bold")
    pairs=[
        ("FIRST PUFFING","TOWARD STANDING FROM WITHIN."),
        ("SECOND PUFFING","TOWARD STANDING TOWARD FROM THERE."),
        ("THIRD PUFFING","TOWARD STANDING FROM WITHIN HERE OVER ACROSS FROM THERE, HERE WITHIN, HERE WITHIN.")]
    for i,(a,b) in enumerate(pairs):
        y=.87-i*.24
        text.text(.035,y,a,color=TEAL if i<2 else GOLD,weight="bold",fontsize=9)
        text.text(.035,y-.085,fill(b,74),color=INK,fontsize=9,va="top")
    text.text(.035,.115,"ONE/ONE is prepared. The Human can re-reference before an elected commit.",color=SOFT,fontsize=8.9)
    text.text(.035,.04,"The inherited POOFING and each intermediate RE-STEP keep their event.",color=SOFT,fontsize=8.9)
    save(fig,"04-canonical-approach.png","Public Regard and Understage Return remain separate. Signed material gate: starting y ≤108; DOWN Δy ≥32 and Δy > |Δx| (normalized /600).")


def ground(d):
    fig=figure("05","Groundward Folder and volumetric PINNING",
               "Groundward and Mixing above. Exact synthetic FIRST XT through the elected SECOND XT below.",
               size=(16,14))
    axes=fig.subplots(3,3).flat
    fig.subplots_adjust(left=.062,right=.954,top=.805,bottom=.095,wspace=.33,hspace=.46)
    plan,elev,bore,mixing,computers,folder,xt_plan,xt_elev,xt_read=axes
    g=d["sections"]["groundward"]["A"]
    paths={p["id"]:p["points"] for p in g["paths"]}
    axis(plan,"Groundward and sacral plan","Native A X (u)","Native A Z (u)")
    ring=g["circle"]; coords=(ring["center"][0],ring["center"][2])
    plan.add_patch(Circle(coords,ring["radius"],fill=False,ls="--",ec=BLUE,lw=1.6,label="Filed Groundward Landinging r=1.5"))
    for id,col,lab in [("hips",RED,"Hips and sacral"),("sacral-zero",TEAL,"Sacral→ZERO comparison")]:
        line(plan,paths[id],(0,2),col,lab)
    mark(plan,ring["center"],(0,2),BLUE,"ZERO")
    plan.set(xlim=(1.35,4.65),ylim=(-4.61,-1.39),aspect="equal")
    legend(plan,"upper left")
    axis(elev,"PINNING arrows and seated optics","Native A Z (u)","Native A Y (u)")
    arrow(elev,paths["foot-seat"],(2,1),BLUE,"Seat",(-26,6))
    arrow(elev,paths["sacral-zero"],(2,1),RED,"ZERO",(-34,7))
    mark(elev,paths["sacral-zero"][0],(2,1),RED,"Sacral",(-47,4))
    line(elev,paths["eye"],(2,1),TEAL,"Ray FOR Regarding")
    line(elev,paths["light"],(2,1),GOLD,"Independent Light",":")
    mark(elev,paths["eye"][0],(2,1),TEAL,"Eye")
    mark(elev,paths["light"][0],(2,1),GOLD,"Light")
    legend(elev,"upper left")
    axis(bore,"Axle section · A Y=.12–.16","A X (u)","A Z (u)")
    stock=d["sections"]["axle"]
    for lo,hi in stock["floor"]:
        bore.add_patch(Rectangle((lo[0],lo[2]),hi[0]-lo[0],hi[2]-lo[2],fc="#dbe9df",ec="#a4b9af"))
    lo,hi=stock["axle"]
    bore.add_patch(Rectangle((lo[0],lo[2]),hi[0]-lo[0],hi[2]-lo[2],fc=BLUE))
    bore.add_patch(Rectangle((2.9,-3.1),.2,.2,fill=False,ec=INK,lw=1.2))
    bore.set(xlim=(2.58,3.42),ylim=(-3.41,-2.54),aspect="equal")
    bore.text(2.64,-3.34,".12 stock / .20 bore · fit held",fontsize=8.1,color=INK)

    axis(mixing,"Mixing · under-Seat box and Floor inlet","Native A X (u)","Native A Y (u)")
    b=d["mixing"]["basin"]; f=d["mixing"]["floor"]
    lo,hi=b["envelope"]
    mixing.add_patch(Rectangle((lo[0],lo[1]),hi[0]-lo[0],hi[1]-lo[1],fc="#dbe9df",ec=TEAL,alpha=.85))
    mark(mixing,f["rim_center"],(0,1),GOLD,"Floor inlet",(-72,-3))
    mark(mixing,f["door_center"],(0,1),BLUE,"Door gauge",(5,5))
    line(mixing,[f["rim_center"],f["door_center"]],(0,1),BLUE,"Detached gauge",":")
    mixing.set(xlim=(2.43,5.06),ylim=(-.53,1.05))
    mixing.text(2.57,.935,"Bounded survey · no R58 contact",fontsize=8,color=SOFT)
    axis(computers,"Three terrestrial Standings","Native A X (u)","Native A Y (u)")
    c=g["computers"]
    for key,label,color,offset in [("real_pretend","REAL–PRETEND",TEAL,(6,6)),
                                   ("pretend_pretend","PRETEND–PRETEND",BLUE,(-109,5))]:
        mark(computers,c[key]["point"]["native"],(0,1),color,label,offset)
    computers.set(xlim=(2.44,6.63),ylim=(0,2.01))
    computers.text(.07,.97,"REAL–REAL: authorized Folder / File\nNo installed Cabinet point in this readback.",
                   transform=computers.transAxes,fontsize=8.7,color=INK,va="top")
    folder.set(xlim=(0,1),ylim=(0,1))
    folder.axis("off")
    folder.set_title("Annular Folder · symbolic reading",loc="left",color=INK,weight="bold",fontsize=11.6)
    for r in [.215,.147]:
        folder.add_patch(Circle((.43,.58),r,fill=False,ls="--",ec=GOLD,lw=1.45))
    folder.annotate("",(.72,.58),(.56,.58),arrowprops={"arrowstyle":"->","color":BLUE,"lw":1.5})
    folder.text(.74,.57,"File TOWARD",fontsize=8.1,color=BLUE,va="center")
    folder.text(.045,.28,"Folder FROM holds membership and provenance.",fontsize=8.6,color=INK)
    folder.text(.045,.19,"Current File supplies revision and intended address.",fontsize=8.6,color=INK)
    folder.text(.045,.095,"No mounted rim dimensions recovered.",fontsize=8.6,color=GOLD)
    xt = d["FIRST_XT_THROUGH_SECOND_XT"]["A"]
    lineage = xt["first_xt_lineage"]
    corners = lineage["receiver_corners"]
    axis(xt_plan, "FIRST XT and SECOND XT plan", "Native A X (u)", "Native A Z (u)")
    line(xt_plan, lineage["zero_to_one"], (0,2), RED, "ZERO TO ONE", ":")
    line(xt_plan, lineage["first_xt"], (0,2), TEAL, "FIRST XT · Cylinder to Computer")
    arrow(xt_plan, lineage["first_xt"], (0,2), TEAL)
    line(xt_plan, xt["second_xt"], (0,2), BLUE, "SECOND XT · directed 4 u")
    arrow(xt_plan, xt["second_xt"], (0,2), BLUE)
    xt_plan.set(xlim=(2.7,6.15),ylim=(-3.37,1.43),aspect="equal")
    legend(xt_plan, "upper left")

    axis(xt_elev, "Elected /02 receiver · elevation", "Native A Z (u)", "Native A Y (u)")
    line(xt_elev, corners + [corners[0]], (2,1), BLUE, "Finite 4 × 4 u receiver")
    arrow(xt_elev, xt["xt_toward_yt"], (2,1), TEAL, "XT → YT", (7,-1))
    arrow(xt_elev, xt["yt_toward_yt"], (2,1), BLUE, "YT → YT", (7,-1))
    mark(xt_elev, lineage["seat"], (2,1), TEAL, "Seat")
    mark(xt_elev, lineage["sacral"], (2,1), RED, "Sacral", (-29,-13))
    xt_elev.set(xlim=(-3.58,1.22),ylim=(-.68,8.85))
    legend(xt_elev, "upper right")

    xt_read.set_title("One File · two directed readings",loc="left",color=INK,weight="bold",fontsize=11.6)
    xt_read.set(xlim=(0,1),ylim=(0,1))
    xt_read.axis("off")
    for y,label,body in [
        (.93, "From WITHIN TOWARD", "First and second Little ROUNDING Footings"),
        (.73, "ALONGSIDE WITH TOWARD", "First and second Little ROUNDING Footings"),
        (.53, "Furnishing Traversaling / Traversaling Furnishing", "Same File and receiver. Signed axle +Y A / −Z B."),
        (.33, "BUTTONING → PENDING UN-BUTTONING", "Carry the authorized Lanterning result to the writer."),
    ]:
        xt_read.text(.025,y,label,color=BLUE,fontsize=8.9,weight="bold")
        xt_read.text(.025,y-.083,body,color=INK,fontsize=8.0)
    xt_read.text(.025,.056,"Physical fold and File-to-axle registration held.",color=GOLD,fontsize=8.0)
    save(fig,"05-groundward-and-pinning.png","The synthetic File keeps Seat 1, confirmation 4, opening 7, TURN 1 and predecessor 0. The annular Folder remains a symbolic reading.")


def volume(d):
    fig=figure("06","Fractional offices and 512 CUBICAL addresses",
               "Prepared angular and signed reference arithmetic. Whole CUBICAL volume is accounted for without physical transport.")
    axes=fig.subplots(2,3).flat
    fig.subplots_adjust(left=.058,right=.96,top=.792,bottom=.117,wspace=.33,hspace=.45)
    cube,slab,wedges,fractions,optics,halves=axes
    n=d["census"]
    for ax in [cube,slab]:
        title="8 × 8 native section · Z index 0" if ax==cube else "All eight layers · native Y/Z view"
        axis(ax,title,"Native A "+("X" if ax==cube else "Z")+" (u)","Native A Y (u)")
        low=n["finite_bounds_A"][0]
        x=low[0] if ax==cube else low[2]
        for i in range(8):
            for y in range(8):
                ax.add_patch(Rectangle((x+i,y),1,1,fc="#e2eee6" if (i+y)%2==0 else "#f9fbf8",
                                       ec="#adc6ba",lw=.6))
        ax.set(xlim=(x-.14,x+8.14),ylim=(-.14,8.14),aspect="equal")
        if ax==cube:
            mark(ax,n["examples"][0]["center"],(0,1),TEAL,"0/0/0")
        else:
            ax.text(x+.19,7.67,"64 cells per layer × 8",fontsize=8,color=INK)
    axis(wedges,"Reciprocal WEDGE and owner B’s HERE","Native signed B Y (u)","Native signed B Z (u)")
    w=d["wedge"]
    p=w["A_projected_here_comparison_in_B"]; q=w["B_real_here_in_B"]["center"]
    arrow(wedges,[q,p],(1,2),SOFT)
    mark(wedges,q,(1,2),BLUE,"B own HERE",(5,6))
    mark(wedges,p,(1,2),TEAL,"A WEDGE projected",(5,-14))
    wedges.set(xlim=(1.1,5.45),ylim=(-2.42,.63))
    wedges.text(1.22,.42,"ΔB = (0, +2, +2) u",fontsize=9,color=INK)

    axis(fractions,"Unequal Camera bearings and Coil steps","Ordered station or Bearing","Signed angular step (°)")
    bearings=d["native_camera"]["bearings"]
    yaws=np.array([b["chart_A"]["yaw"] for b in bearings])
    diffs=(np.roll(yaws,-1)-yaws+180)%360-180
    fractions.plot(np.arange(1,9),diffs,color=BLUE,marker="o",ms=4,label="Gallery step in native signed order")
    fractions.axhline(-45,ls=":",color=TEAL,label="Independent 45° station magnitude")
    legend(fractions,"lower left")
    axis(optics,"Finite Crossing · fixed witnesses","Signed local U (u)","Signed local V (u)")
    cross=d["paired_optical_and_five"]["independent_Crossing"]
    optics.add_patch(Rectangle((0,0),4,4,fill=False,edgecolor=INK,lw=1.6))
    for key,c,label in [("eye",TEAL,"Eye hits"),("light",RED,"Light: .869699 u outside")]:
        u,v=np.array(cross[key]["uv"])*4
        mark(optics,[u,v],(0,1),c,label,(5,-10) if key=="eye" else (-14,5))
    optics.set(xlim=(-.48,4.77),ylim=(-.33,5.22),aspect="equal")

    halves.set(xlim=(0,1),ylim=(0,1))
    halves.axis("off")
    halves.set_title("Fraction and HALF allocation",loc="left",color=INK,weight="bold",fontsize=11.6)
    for y,title,desc,color in [
        (.87,"HALF TURN BACK","180° comparison; moving axis and assent held.",TEAL),
        (.66,"QUARTER / ONE EIGHTH","0–24 section samples and separate −45° sign.",BLUE),
        (.45,"HALF HERE / HALF Projectioning","Prepared .5 u references; installed allocation held.",GOLD),
        (.24,"Cage file accounting","512 centers, 3,072 oriented local faces. Office and ownership bindings held.",GOLD),
    ]:
        halves.text(.03,y,title,color=color,weight="bold",fontsize=8.7)
        halves.text(.03,y-.069,fill(desc,55),color=INK,fontsize=8.35,va="top")
    save(fig,"06-fractional-and-cubical.png","A/B inverse preserves all native centers and directed face origins. The 1,344 paired interior interfaces and 384 boundary faces convey no acquired material.")


if __name__ == "__main__":
    data=json.loads((ROOT/"operands.json").read_text())
    approach(data)
    ground(data)
    volume(data)
