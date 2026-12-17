"""Render the two Forward Engineering plates from the signed register."""
from pathlib import Path
import json
import textwrap

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, Polygon, Rectangle
import numpy as np

HERE = Path(__file__).resolve().parent
INK, MUTED, PAPER = "#172936", "#516477", "#f5f3ed"
TEAL, BLUE, WARM, RED = "#16766b", "#385d95", "#925c24", "#a5433a"


def start(number, title, sub, size):
    fig = plt.figure(figsize=size, facecolor=PAPER)
    fig.text(.041,.944,f"BILL GREEN XXII   /   EMBODIED FIRST TURN   /   {number}",
             color=TEAL, weight="bold", fontsize=10)
    fig.text(.041,.887,title,color=INK,weight="bold",fontsize=27)
    fig.text(.043,.843,sub,color=MUTED,fontsize=11)
    return fig


def finish(fig, name):
    fig.savefig(HERE/name,dpi=165,facecolor=PAPER)
    plt.close(fig)


def card(ax, title, subtitle, lines, color):
    ax.set(xlim=(0,1),ylim=(0,1))
    ax.axis("off")
    ax.add_patch(FancyBboxPatch((.012,.018),.976,.965,boxstyle="round,pad=0,rounding_size=.052",
                 facecolor="white",edgecolor="#d4ded9",linewidth=1.3))
    ax.text(.076,.920,title,fontsize=13.5,color=INK,weight="bold",va="top")
    ax.text(.077,.844,subtitle,fontsize=8.7,color=color,weight="bold",va="top")
    ax.plot([.075,.925],[.805,.805],color=color,lw=1)
    y=.273
    for line in lines:
        for text in textwrap.wrap(line, 31):
            ax.text(.077,y,text,fontsize=9.2,color=INK,va="top")
            y-=.038
        y-=.019


def line(ax, points, xy, color, label=None, style="-", width=1.75):
    p=np.array(points)
    ax.plot(p[:,xy[0]],p[:,xy[1]],style,color=color,label=label,lw=width)


def mark(ax, point, xy, color, label=None, offset=(6,5), hollow=False):
    xy=point[xy[0]],point[xy[1]]
    ax.scatter(*xy,s=28,edgecolors=color,c="white" if hollow else color,zorder=5)
    if label:
        ax.annotate(label,xy,xytext=offset,textcoords="offset points",color=color,fontsize=8,zorder=6)


def display_pose(ax, w, phase):
    """A viewer schematic of the same source points, with selective disclosure."""
    p=w["eyeline_and_needle"]
    def view(points):
        x,y,z=(np.asarray(points)-[3,1,-3]).T
        return np.stack([.38+.245*(x+.30*z),.44+.095*(y-.12*z)],axis=-1)
    dims=(0,1)
    ax.add_patch(Rectangle((.092,.345),.812,.427,facecolor="#edf4ef",edgecolor="none"))
    hips=w["signed_sacral_and_hips"]["teacher"]
    line(ax,view([hips["left_hip"],hips["sacral"],hips["right_hip"]]),dims,RED)
    mark(ax,view(p["chair_A"]),dims,INK,"Seat",(1,-11))
    cup=p["cup_collar_A"]
    line(ax,view([cup["cup"],cup["collar"]]),dims,BLUE,style=":")
    mark(ax,view(cup["collar"]),dims,BLUE,"Collar",(-28,-10))
    mark(ax,view(p["from_ninth"][0]),dims,BLUE,"NINTH",(4,-5))
    mark(ax,view(p["ordinary_COB_seam_issuance_A"]),dims,TEAL,"COB seam datum",(8,5))
    if phase=="prepared":
        ax.text(.65,.383,".5 + .5 u",color=BLUE,fontsize=8)
    if phase!="prepared":
        line(ax,view(p["needle_A"]),dims,TEAL)
        mark(ax,view(p["needle_A"][-1]),dims,TEAL,"Needle",(4,7))
    if phase in {"pocket","lock","sweep"}:
        f=w["finite_candidate"]["footprint"]
        line(ax,view(f+[f[0]]),dims,WARM)
        mark(ax,view(w["finite_candidate"]["center"]),dims,WARM,"ONE/ONE",(3,6))
    if phase=="lock":
        cx,cy=view(w["finite_candidate"]["center"])
        ax.plot([cx-.035,cx+.035],[cy,cy],color=INK,lw=1)
        ax.plot([cx,cx],[cy-.035,cy+.035],color=INK,lw=1)
    if phase=="sweep":
        ax.annotate("",(.232,.444),(.232,.717),arrowprops={"arrowstyle":"-|>","color":RED,"lw":2})
        ax.text(.244,.574,"DOWN",fontsize=9,color=RED,weight="bold")


def panel_presentation(data):
    w=data["operands"]
    fig=start("PLATE 01","Four moments from the seated NINTH",
              "Mobile-sized presentation studies · Same owner, selected address and COB identifiers · Positions are a viewer schematic", (15,9.8))
    spec=fig.add_gridspec(2,4,height_ratios=[4.2,1.45])
    fig.subplots_adjust(left=.043,right=.957,top=.799,bottom=.124,hspace=.30,wspace=.115)
    cards=[
        ("1 · Initial PUFFING","PREPARED · SAME SOURCE",["Concealed at ready; reveal toward the same COB.", "Two .5 u cues in one proposed affordment. No TURN on reveal."],TEAL,"prepared"),
        ("2 · Scan and elect","ONE/ONE · FINITE CANDIDATE",["Seat and signed Swirl, FROM WITHIN, SECOND PUFFING and separate Groundward qualification.", "Elect Door and exact Pocketing."],BLUE,"pocket"),
        ("3 · Touch the Crossing","SIGNED ADDRESS · LOCK",["Inspect finite crossing and own support. Elect signed [0,0] in Pocketing ONE.", "Consume the applicable LOCK once."],WARM,"lock"),
        ("4 · Signed DOWN","SAME COB · HELD PURCHASE",["Current face A Cross LOCK and eligible release precede material sweep.", "POOFING and first eligible edit keep their qualified offices."],RED,"sweep")
    ]
    for i,(title,status,body,color,phase) in enumerate(cards):
        ax=fig.add_subplot(spec[0,i])
        card(ax,title,status,body,color)
        display_pose(ax,w,phase)
    a=fig.add_subplot(spec[1,:2])
    a.axis("off")
    a.set(xlim=(0,1),ylim=(0,1))
    a.text(.01,.91,"Public Aperture / Understage Return",fontsize=13,weight="bold",color=INK)
    for y,t in [(0.68,"Local pointing → permission and elected frame → retain or cancel locally."),
                (0.48,"Existing private Understage restores saved view and focus."),
                (0.28,"The proposed upward exit uses local Return. Native DOWN material sweep keeps its own lock.")]:
        a.text(.01,y,t,fontsize=10,color=MUTED)
    b=fig.add_subplot(spec[1,2:])
    b.axis("off")
    b.set(xlim=(0,1),ylim=(0,1))
    b.text(.01,.91,"Normalized material gate",fontsize=13,weight="bold",color=INK)
    b.text(.01,.67,"y origin ≤108 / 600    ·    Δy DOWN ≥32 / 600    ·    Δy > |Δx|",fontsize=10,color=RED)
    b.text(.01,.47,"The Door's UP comparison uses a distinct elected finite receiver.",fontsize=10,color=MUTED)
    b.text(.01,.27,"Earthside lift, loaded contact and consequential receipt remain held.",fontsize=10,color=MUTED)
    fig.text(.046,.064,"The Human already regards UP OVER. The ordinary two PUFFINGs and one POOFING, separate qualifications, and first eligible edit retain their producers.",fontsize=10,color=MUTED)
    finish(fig,"presentation.png")


def axes(ax, title, xlabel, ylabel):
    ax.set_title(title,loc="left",fontsize=11.7,color=INK,weight="bold")
    ax.set(xlabel=xlabel,ylabel=ylabel,facecolor="white")
    ax.spines[["right","top"]].set_visible(False)
    ax.grid(True,color="#e2e8e3",lw=.72)
    ax.set_axisbelow(True)
    ax.tick_params(labelsize=8)


def legend(ax):
    ax.legend(loc="best",frameon=True,facecolor="white",edgecolor="none",fontsize=7.8)


def panel_fitted(data):
    w=data["operands"]; poc=w["finite_candidate"]; cross=w["independent_Crossing"]
    f=poc["footprint"]; c=cross["A_circuit"]
    fig=start("PLATE 02","The first fitted joint",
              "Pocketing ONE, independent Crossing, and structural purchase in native A · All linear dimensions in source units", (15.4,10))
    panels=fig.subplots(2,3)
    fig.subplots_adjust(left=.059,right=.956,top=.789,bottom=.116,wspace=.35,hspace=.40)
    plan, elevation, local, miss, screen, oag = panels.flat
    rays=w["nonnative_join_comparisons"]
    swift=w["seventh_and_actual_purchase"]
    for ax,dims,title,labs in [(plan,(0,2),"First opening · plan",("X (u)","Z (u)")),
                              (elevation,(0,1),"First opening · elevation",("X (u)","Y (u)"))]:
        axes(ax,title,*labs)
        line(ax,c+[c[0]],dims,BLUE,"Independent Crossing",":")
        line(ax,f+[f[0]],dims,WARM,"Pocketing ONE perimeter")
        for label,description,color in [("prepared_Pocketing_ray","Pocketing's own ray",TEAL),
                                       ("independent_fixed_Eye","Independent fixed Eye",BLUE),
                                       ("independent_fixed_Light","Independent fixed Light",RED)]:
            trial=rays[label]; hit=trial["A"]["point"]
            line(ax,[trial["origin_A"],hit],dims,color,description,"-" if trial["A"]["forward_inside"] else "--")
            mark(ax,hit,dims,color,hollow=not trial["A"]["forward_inside"])
        comp=w["sacral_to_structural_FIVE_comparison"]
        line(ax,[comp["A_from"],comp["A_toward"]],dims,MUTED,"Sacral→FIVE offset only",":")
        mark(ax,comp["A_from"],dims,MUTED,"sacral",(-31,-9))
        mark(ax,comp["A_toward"],dims,WARM,"structural FIVE",(-52,8))
        legend(ax)
    needle=w["surveyed_needle_to_prepared_pocket_plane"]["endpoints_A"]
    line(elevation,needle,(0,1),TEAL,width=2.5)
    mark(elevation,needle[-1],(0,1),TEAL,"surveyed Needle",(-73,6))
    axes(local,"Pocketing ONE · signed section","U (u)","V (u)")
    local.add_patch(Rectangle((-.15,-.10),.30,.20,fill=False,ec=INK,lw=1.8))
    mark(local,[0,0],(0,1),TEAL,"Own ray and [0,0]")
    local.set(xlim=(-.29,.30),ylim=(-.22,.22),aspect="equal")
    local.text(.5,.055,"0.30 × 0.20 u · root +1.500 u · nil receipt",transform=local.transAxes,ha="center",color=MUTED,fontsize=8)

    axes(miss,"Signed transverse root comparison","Candidate-local U (u)","Candidate-local V (u)")
    miss.add_patch(Rectangle((-.15,-.10),.30,.20,fill=False,ec=INK,lw=1.8))
    for label,color,desc in [("prepared_Pocketing_ray",TEAL,"center"),("independent_fixed_Eye",BLUE,"Eye: 1.683 u out"),("independent_fixed_Light",RED,"Light: 2.665 u out")]:
        pt=rays[label]["A"]["local_signed_uv"]
        mark(miss,pt,(0,1),color,desc,(-53,8) if label!="prepared_Pocketing_ray" else (5,5))
    miss.set(xlim=(-.38,2.65),ylim=(-.40,2.14),aspect="equal")

    axes(screen,"Independent Screen · filed comparison","Z (u)","Y (u)")
    sf=w["screen_filing"]
    for k,color in [("apron",TEAL),("down",BLUE)]:
        line(screen,sf[k]+[sf[k][0]],(2,1),color,k.upper())
    s=w["screen_comparator"]
    line(screen,[s["apron_center_A"],s["down_center_A"]],(2,1),WARM,"−59.133190549° about +X","--")
    legend(screen)

    axes(oag,"Straight SIX and prospective OAG","Angular station (°) / straight reference","Native A elevation Y (u)")
    coil=w["prospective_OAG"]["coiling_source"]["stations"]
    for station in coil:
        mark(oag,[station["degrees"],station["point"]["a"][1]],(0,1),TEAL,hollow=True)
    actual=w["straight_returns"]["A"]["line"]
    # Use a reserved flank of the horizontal plot for the separate vertical straight Return.
    line(oag,[[-72,actual[0][1]],[-72,actual[1][1]]],(0,1),BLUE,"Native straight SIX")
    oag.set(xlim=(-120,755))
    oag.text(.50,.32,"Open circles: prospective helical stations.\nNo acquired Little ROUNDING Footings here.",
             transform=oag.transAxes,ha="center",fontsize=8,color=TEAL)
    legend(oag)
    fig.text(.046,.058,"At the independent Crossing the fixed Light still misses by .869698764 u. ZEROETH guide width 0 · no installed Width, Screen operand or loaded sacral→FIVE.",
             fontsize=9.6,color=MUTED)
    finish(fig,"fitted-joint.png")


def main():
    data=json.loads((HERE/"operands.json").read_text())
    panel_presentation(data)
    panel_fitted(data)


if __name__ == "__main__":
    main()
