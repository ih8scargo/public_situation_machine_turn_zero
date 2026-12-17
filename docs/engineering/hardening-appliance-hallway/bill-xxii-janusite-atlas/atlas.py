"""Render the commissioned JANUSITE Atlas plates from the signed evidence."""
from pathlib import Path
import json
from textwrap import fill

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, Rectangle
import numpy as np

ROOT = Path(__file__).resolve().parent
PAPER, INK, SOFT = "#f7f5ef", "#172c39", "#506777"
TEAL, BLUE, GOLD, RED = "#09766d", "#355b96", "#92601f", "#a04339"


def figure(plate, title, subtitle):
    fig, ax = plt.subplots(2, 3, figsize=(16.3, 10.2), facecolor=PAPER)
    fig.subplots_adjust(left=.061, right=.954, top=.774, bottom=.118, hspace=.44, wspace=.31)
    fig.text(.044,.945,f"BILL GREEN XXII  /  MACHINE ATLAS  /  {plate}",fontsize=10,color=TEAL,weight="bold")
    fig.text(.044,.883,title,fontsize=26,color=INK,weight="bold")
    fig.text(.046,.831,subtitle,fontsize=11,color=SOFT)
    return fig, ax.flat


def save(fig, name, footer):
    fig.text(.046,.046,footer,fontsize=9.4,color=SOFT)
    fig.savefig(ROOT / name,dpi=165,facecolor=PAPER)
    plt.close(fig)


def axes(ax, title, x, y):
    ax.set_title(title, loc="left", color=INK, weight="bold", fontsize=12, pad=9)
    ax.set(xlabel=x, ylabel=y, facecolor="white")
    ax.spines[["right","top"]].set_visible(False)
    ax.grid(True, color="#e0e8e3", lw=.65)
    ax.set_axisbelow(True)
    ax.tick_params(labelsize=8)


def path(ax, coordinates, dims, color, label=None, line="-", width=1.85):
    p=np.asarray(coordinates)
    ax.plot(p[:,dims[0]],p[:,dims[1]],line,color=color,label=label,lw=width)


def point(ax, coords, dims, label, color, offset=(5,6)):
    coords=tuple(coords[d] for d in dims)
    ax.scatter(*coords,s=25,color=color,zorder=8)
    if label:
        ax.annotate(label,coords,xytext=offset,textcoords="offset points",color=color,fontsize=8)


def legend(ax, location="best"):
    ax.legend(loc=location,fontsize=7.8,frameon=True,facecolor="white",edgecolor="none")


def flow(ax, title, cards):
    ax.set(xlim=(0,1),ylim=(0,1))
    ax.axis("off")
    ax.set_title(title,loc="left",color=INK,weight="bold",fontsize=12,pad=8)
    count=len(cards)
    stride=.96/count
    for index,(heading,text,color) in enumerate(cards):
        top=.98-index*stride
        foot=top-stride+.018
        ax.add_patch(FancyBboxPatch((.015,foot),.97,stride-.03,boxstyle="round,pad=0,rounding_size=.025",
                                    facecolor="white",edgecolor="#d9e2df",lw=1.15))
        ax.text(.055,top-.040,heading,color=color,weight="bold",fontsize=9,va="top")
        ax.text(.055,top-.103,fill(text,53),color=INK,fontsize=9,linespacing=1.22,va="top")


def enclosure(ax):
    ax.set(xlim=(0,1),ylim=(0,1))
    ax.axis("off")
    ax.set_title("ONE SNAILHOUSE · separate stewards",loc="left",color=INK,weight="bold",fontsize=12,pad=8)
    ax.add_patch(FancyBboxPatch((.02,.26),.96,.64,boxstyle="round,pad=0,rounding_size=.065",
                                facecolor="#edf4ef",edgecolor="#9cb6a9",lw=1.45))
    ax.text(.5,.83,"SHARED ENCLOSURING-MENTING",ha="center",color=TEAL,weight="bold",fontsize=8.9)
    for left,side,color in [(.087,"A · own Standing",TEAL),(.566,"B · own Standing",BLUE)]:
        ax.add_patch(FancyBboxPatch((left,.438),.347,.280,boxstyle="round,pad=0,rounding_size=.032",
                                    facecolor="white",edgecolor=color,lw=1.35))
        ax.text(left+.026,.660,side,color=color,weight="bold",fontsize=8.5)
        ax.text(left+.026,.584,"Groundward · Aperture\nCOB · Seat · File",fontsize=7.9,color=INK,va="top")
    ax.annotate("",(.564,.574),(.436,.574),arrowprops={"arrowstyle":"<->","color":SOFT,"ls":":","lw":1.25})
    ax.text(.5,.349,"Prepared reciprocal Regarding",ha="center",color=SOFT,fontsize=8.7)
    ax.text(.03,.183,"Reading diagram · signed common mount held",color=GOLD,fontsize=8.6)
    ax.text(.03,.096,"Sleeving, Cupping and PINNING retain local sources.",color=SOFT,fontsize=8.5)


def infrastructure(d):
    fig, plots=figure("VIEWS 01–02","Prepared infrastructure and retained purchase",
                      "Each Tuple Ship retains its own local registration. Dimensions are native source units.")
    aa,bb,section,elevation,backwall,house=plots
    for ax,role,axis,label in [(aa,"teacher",2,"Plate 01 · A owner-local plan"),(bb,"student",1,"Plate 01 · B owner-local plan")]:
        axes(ax,label,"Native X (u)",("Native Z (u)" if axis==2 else "Native Y (u)"))
        p=d["independent_owner_refs"][role]["signed_landmarks"]
        path(ax,[p["left_hip"],p["sacral"],p["right_hip"]],(0,axis),RED,"Common sacral / hips")
        for name,label,offset in [("left_hip","L hip",(5,6)),("right_hip","R hip",(-24,7)),("sacral","Sacral",(5,-15)),("groundward","Groundward",(7,3))]:
            point(ax,p[name],(0,axis),label,RED if name!="groundward" else BLUE,offset)
        unit=3 if role=="teacher" else 6
        ax.set(xlim=(unit-.35,unit+.35),ylim=(-3.37,-2.83) if axis==2 else (1.69,2.11),aspect="equal")
        legend(ax,"lower left")
    axes(section,"Plate 01 · Floor bore section","A X (u)","A Z (u)")
    axle=d["axle"]
    for lo,hi in axle["floor"]:
        section.add_patch(Rectangle((lo[0],lo[2]),hi[0]-lo[0],hi[2]-lo[2],fc="#dfebe4",ec="#9db9a7"))
    lo,hi=axle["axle"]
    section.add_patch(Rectangle((lo[0],lo[2]),hi[0]-lo[0],hi[2]-lo[2],fc=BLUE))
    section.add_patch(Rectangle((2.9,-3.1),.2,.2,fill=False,ec=INK,lw=1.3))
    section.set(xlim=(2.59,3.41),ylim=(-3.41,-2.53),aspect="equal")
    section.text(2.63,-3.35,"0.12 axle / 0.20 bore · Y=.12 to .16 u",fontsize=8.2,color=INK)
    axes(elevation,"Plate 02 · Head and invariant Return","Native A X (u)","Native A Y (u)")
    head=d["head"]["projected"]
    path(elevation,[head["point"],head["toward"]],(0,1),TEAL,"Head reference → prepared receiver")
    point(elevation,head["point"],(0,1),"Head",TEAL,(-37,5))
    point(elevation,head["toward"],(0,1),"Pocketing ONE center",TEAL,(5,16))
    path(elevation,d["straight_A_return"],(0,1),BLUE,"Centered straight SIX")
    point(elevation,d["straight_A_return"][-1],(0,1),"Exact local TWO center",BLUE,(-72,-13))
    elevation.set(xlim=(3.70,6.17))
    legend(elevation,"upper left")
    axes(backwall,"Plate 02 · Retained course and Back Wall","Native A Z (u)","Native A Y (u)")
    path(backwall,d["janusite_workshop"]["source_line"]["points"],(2,1),GOLD,"Historical workshop JANUSITE Road")
    point(backwall,d["v14_back_wall_YT"]["native_A"],(2,1),"V14 Back Wall YT",BLUE,(6,5))
    point(backwall,head["point"],(2,1),"Current Head ref.",TEAL)
    # Positions are individually surveyed in their recorded comparison frames.
    legend(backwall,"upper left")
    enclosure(house)
    save(fig,"01-prepared-infrastructure.png","The A and B plans show separate owner-local evidence. The Back Wall and earlier Road are historical source comparisons. No common physical join is inferred.")


def regarding(d):
    fig,plots=figure("VIEWS 03–04","One succession, four Regarding courses",
                     "Historical TURN 2→3 remains one record. Prepared Coiling and Interpolationing each retain their own scope.")
    ordering, sections, endpoint, coiling, samples, capacity=plots
    axes(ordering,"Plate 03 · Four reads of TURN 2→3","Archived TURN","Display reading")
    ordering.set(xlim=(1.82,3.18),ylim=(-.64,3.56),xticks=[2,3],
                 yticks=[0,1,2,3],yticklabels=["B reverse","B order","A reverse","A order"])
    for loc,name,c in [(3,"A_forward",TEAL),(2,"A_reverse",TEAL),(1,"B_forward",BLUE),(0,"B_reverse",BLUE)]:
        turns=[x["turn"] for x in d["same_history"]["four_display_courses"][name]]
        ordering.annotate("",(turns[1],loc),(turns[0],loc),arrowprops={"arrowstyle":"-|>","color":c,"lw":1.75})
        ordering.scatter(turns,[loc,loc],color=c,s=17)
    ordering.text(2.5,-.43,"TURN and predecessor stay with each record",ha="center",fontsize=8,color=SOFT)
    axes(sections,"Plate 03 · Accomplished section geometry","Native A Z (u)","Native A X (u)")
    for r,c,ls in zip(d["same_history"]["records"],[TEAL,BLUE],["-","--"]):
        corners=r["recorded_section_A"]
        path(sections,corners+[corners[0]],(2,0),c,"TURN "+str(r["turn"]),ls,2.1)
    point(sections,d["same_history"]["records"][0]["terminal"],(2,0),"Retained terminal · 4 u common line",RED)
    legend(sections)
    axes(endpoint,"Plate 03 · Endpoint alternatives at station 2","Native A X (u)","Native A Z (u)")
    for k,c in [("from",TEAL),("toward",BLUE)]:
        pose=d["locks"][k]["A"]
        path(endpoint,pose["approaching"],(0,2),c,k.upper()+" endpoint retained")
        point(endpoint,pose["held"],(0,2),k.upper(),c,(5,-13))
    endpoint.set(xlim=(2.73,4.38),ylim=(-3.22,-1.81))
    legend(endpoint,"upper left")
    axes(coiling,"Plate 04 · Groundward-to-Ceiling comparison","Angular station (°)","Signed rise from origin (u)")
    for chart,component,c,label in [("A",1,TEAL,"A +Y"),("B",2,BLUE,"B −Z")]:
        stations=d["coil"][chart]["stations"]
        value=[s["point"]["regarded"][component] for s in stations]
        coiling.scatter([s["degrees"] for s in stations],np.array(value)-value[0],s=19,edgecolors=c,
                        facecolors="white",label=label)
    legend(coiling)
    axes(samples,"Plate 04 · Native Threshold samples","Fraction through prepared comparison","Reading lane")
    samples.set(yticks=[0,1],yticklabels=["HERE reference","B chart comparison"],xlim=(-.05,1.05),ylim=(-.42,1.48))
    xs=[x["fraction"] for x in d["thresholds"]["material"]]
    for j,c in enumerate([TEAL,BLUE]):
        samples.scatter(xs,[j]*len(xs),c=c,s=23)
    samples.axvline(.5,ls=":",color=GOLD,lw=1.5)
    samples.text(.52,.46,".5 in exact PINNING office",color=GOLD,fontsize=8)
    flow(capacity,"Human’s two-sided capacity",[
        ("HERE · Interpolationing","Keep HERE source and its own interpolation role addressable.",TEAL),
        ("OVER ACROSS FROM THERE · Interpolationing","The reciprocal office keeps its signed transformation and independent custody.",BLUE),
        ("FOUR-gerund composition open","THREE–SIX–NINE, TWELVE and FOUR–SIX–TWELVE await a native mathematical binding.",GOLD)
    ])
    save(fig,"02-signed-regard-and-coiling.png","Native Bar axes: OUT and UP held, ACROSS free. The curvature endpoint lock is separate. Open Coiling stations carry no acquired Footing or OAG receipt.")


def sound(d):
    fig,plots=figure("VIEWS 05–06","Hingings, preparatory Bearinging and Sounding",
                     "Filed geometry and source-bound Sounding share an Atlas plate with the Human’s ordered reading appointments.")
    hinge,dogleg,seat,five,ratio,references=plots
    axes(hinge,"Plate 05 · Filed Screen hinge","Native A Z (u)","Native A Y (u)")
    filed=d["screen_filing"]
    for name,c in [("apron",TEAL),("down",BLUE)]:
        face=filed[name]
        path(hinge,face+[face[0]],(2,1),c,name.upper())
    point(hinge,filed["hinge"][0],(2,1),"Hinge +X",GOLD,(-58,3))
    hinge.text(-4.04,-.89,"Filed APRON→DOWN  −59.133190549°",fontsize=8,color=INK)
    legend(hinge,"upper left")
    flow(dogleg,"Plate 05 · Dogleg reading offices",[
        ("ALONGSIDE WITH · entering placement","STANDING FROM HERE OVER ACROSS TOWARD NEXT · bearing for the subsequent Regarding.",TEAL),
        ("ALONG THROUGH · finite passage","Read the existing ordered hinge or clipping office. Preserve its phase and source.",BLUE),
        ("ALONGSIDE WITH · succeeding Standing","The joined dogleg and full RE-CLIPPING through SEVENTH remain unqualified.",GOLD)
    ])
    axes(seat,"Plate 05 · Cup, Collar and column section","Native A Z (u)","Native A Y (u)")
    p=d["prepared_resounding"]
    c=p["cloth"]["receiving"]
    path(seat,[c["cup"],c["collar"]],(2,1),TEAL,"Signed comparison",":")
    point(seat,c["cup"],(2,1),"Cup behind Seat",TEAL)
    point(seat,c["collar"],(2,1),"Collar",TEAL)
    path(seat,p["steering_column"]["endpoints"],(2,1),BLUE,"Column axis; bore r=.04 u")
    point(seat,d["body"]["seat"],(2,1),"Seat",RED)
    seat.set(ylim=(.87,2.1),xlim=(-3.90,-1.03))
    legend(seat,"upper right")

    axes(five,"Plate 06 · Structural FIVE and centered SIX","Native A X (u)","Native A Y (u)")
    structural=d["first_turn_operands"]["seventh_and_actual_purchase"]["structural_five"]["prepared_route"]
    path(five,structural,(0,1),GOLD,"Structural route · 1.5 u")
    point(five,structural[-1],(0,1),"FIVE",GOLD)
    path(five,d["straight_A_return"],(0,1),BLUE,"Prepared centered SIX")
    mark=d["body"]["sacral"]
    point(five,mark,(0,1),"Owner sacral",RED)
    legend(five,"upper left")
    axes(ratio,"Plate 06 · Native SEVEN length ratio","q (native u)","f / f₀")
    soundings=d["sounding_reference_comparison"]; neutral=soundings["neutral"]
    q=np.linspace(0,neutral["available"])
    ratio.plot(q,neutral["chord"]/(neutral["chord"]+q),lw=1.8,color=TEAL)
    for key,label,offset in [("neutral","Zero · ineligible",(5,5)),("half",".960422",(5,6)),("eligible_end",".923858",(-55,9))]:
        r=soundings[key]
        point(ratio,[r["entered"],r["ratio"]],(0,1),label,BLUE,offset)
    ratio.set(xlim=(-.012,.302),ylim=(.909,1.014))
    flow(references,"Plate 06 · Distinct Sounding offices",[
        ("Deterministic reference","Keep d/(d+q), exact source and bounded extent. Sounding of the existing comparison requires election.",TEAL),
        ("Human RE-REFERENCING","An elected profile changes the frequency/level basis and disarms prior playback. Refashioning retains its own authority.",BLUE),
        ("Operative joining held","TWO–FIVE–SEVEN, RE-CLIPPING, supported RE-SOUNDING and acquired Tone need their signed join.",GOLD)
    ])
    save(fig,"03-hinging-and-sounding.png","Prepared Sounding emits no acquired Tone here. Original installed Screen, mounted Ray/Light Width and loaded sacral through FIVE remain held.")


if __name__ == "__main__":
    data=json.loads((ROOT/"operands.json").read_text())
    infrastructure(data)
    regarding(data)
    sound(data)
