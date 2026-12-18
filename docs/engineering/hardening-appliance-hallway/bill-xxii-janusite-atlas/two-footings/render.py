"""Render the source-bound support, paired Footings and whole-framing views."""

import json
import runpy
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle
import numpy as np

ROOT=Path(__file__).resolve().parent
# Preserve the existing Atlas typography, panel grammar and signed coordinate projections.
atlas=runpy.run_path(str(ROOT.parent/"fitted/render.py"))
figure, axes, line, point, legend, note, close=[atlas[x] for x in ("figure","axes","line","point","legend","note","close")]
plane3,line3,annotation3,box_vertices,ring=[atlas[x] for x in ("plane3","line3","annotation3","box_vertices","ring")]
INK,PAPER,TEAL,BLUE,RED,GOLD,GREY=[atlas[x] for x in ("INK","PAPER","TEAL","BLUE","RED","GOLD","GREY")]


def save(fig,name,caption):
    fig.text(.05,.045,caption,fontsize=8.9,color="#536775")
    fig.savefig(ROOT/name,dpi=165,facecolor=PAPER)
    plt.close(fig)


def support(w):
    fig=figure("12","The Machine Piece as mounted support",
               "Prepared AT REST · retained seated Eye and Camera · signed native stock and actual same-occurrence support kept distinct")
    fig.set_size_inches(16,12,forward=True)
    vol=fig.add_axes([.052,.343,.62,.478],projection="3d",facecolor=PAPER)
    section=fig.add_axes([.700,.555,.257,.255])
    authority=fig.add_axes([.700,.343,.265,.143])
    cupping=fig.add_axes([.075,.113,.405,.151])
    returning=fig.add_axes([.570,.100,.387,.164])
    record=w["Machine_Piece_support"]
    stock=record["prepared"]
    open_read=w["older_retained_02_adverse"]
    prepared=stock["prior_seat_support_trials"]
    for block in stock["axle"]["floor"]:
        for face in box_vertices(block):
            plane3(vol,face,GREY,.13)
    for face in box_vertices(stock["axle"]["stock"]["bounds"]):
        plane3(vol,face,BLUE,.30)
    for body in stock["native_piece"]["lower"]+stock["native_piece"]["upper"]:
        line3(vol,body,TEAL,width=1.3)
    line3(vol,ring(stock["groundward"]["center"],stock["groundward"]["radius"]),TEAL,"Prepared Groundward Landinging","--")
    line3(vol,close(stock["fixed_Square_A"]["corners"]),TEAL,"Fixed HERE Square",":")
    annotation3(vol,stock["fixed_seat"],"Seat",TEAL,(.18,.14,-.18))
    annotation3(vol,stock["sacral"],"Sacral / hips",TEAL,(-.78,-.10,.03))
    for h in stock["hips"].values():
        vol.scatter(h[0],h[2],h[1],color=TEAL,s=15,depthshade=False)
    annotation3(vol,stock["eye"],"Eye",BLUE,(.09,.05,.12))
    annotation3(vol,stock["NINTH_survey_origin"],"NINTH",BLUE)
    annotation3(vol,stock["light"],"Light",GOLD)
    for k,coords in stock["optical_paths_comparison"].items():
        line3(vol,coords,GOLD if k=="light" else BLUE,style=":")
    for row,col in zip(prepared["sleeves"],[GOLD,RED]):
        line3(vol,row["stock"]["ends"],col,style="--")
    line3(vol,prepared["sleeves"][0]["collar"]["path"],GOLD,"Earlier Sleeve/Collar",":")
    line3(vol,open_read["stock_and_line_comparisons"]["nominal_needle_against_same_receiver"]["placed_A"],
          RED,".35 u nominal Needle")
    five=stock["structural_five"]
    plane3(vol,five["boundary"],GOLD,.15)
    line3(vol,close(five["boundary"]),GOLD,"Prepared structural FIVE",":")
    plane3(vol,open_read["corners_A"],BLUE,.12)
    line3(vol,close(open_read["corners_A"]),BLUE,"Earlier retained /02")
    line3(vol,open_read["stock_and_line_comparisons"]["yt_toward_yt"]["placed_A"],GOLD,
          "Centered SIX")
    vol.set(xlabel="A X (u)",ylabel="A Z (u)",zlabel="A Y (u)",
            xlim=(.9,7.7),ylim=(-5.12,1.7),zlim=(-.5,8.02),box_aspect=(6.8,6.82,8.52))
    vol.view_init(elev=24,azim=-62)
    vol.legend(fontsize=7,loc="upper left",facecolor="white",edgecolor="none")
    vol.tick_params(labelsize=7)

    axes(section,"Finite attachment comparisons","A Z (u)","A Y (u)")
    lo,hi=prepared["needle_cushion"]["bounds"]
    section.add_patch(Rectangle((lo[2],lo[1]),hi[2]-lo[2],hi[1]-lo[1],
                                facecolor="#dceee5",edgecolor=TEAL))
    for row,col,name in zip(prepared["sleeves"],[BLUE,GOLD],["Posterior sleeve","Sacral sleeve"]):
        line(section,row["stock"]["ends"],(2,1),col,name,arrow=True)
    trial=prepared["sleeves"][0]
    point(section,trial["stock"]["ends"][1],(2,1),BLUE,"Valve",(5,-11))
    line(section,trial["collar"]["path"],(2,1),TEAL,"Filed Collar")
    line(section,open_read["stock_and_line_comparisons"]["nominal_needle_against_same_receiver"]["placed_A"],
         (2,1),RED,"Nominal Needle")
    section.set(xlim=(-3.63,-1.20),ylim=(.98,2.06))
    legend(section,"upper right")

    axes(authority,"The appointed support")
    note(authority,.94,"Constitutioning Human Machine Piece",
         "Fixed seated body, sacral and hips carry the support office. Bind the same File’s support face, Needle, Collar and borne Ribbon edges to FIVE in the selected paired Framing.",52)

    horn=w["resounding_pending_return"]
    received=horn["replayed_prepared"]["cloth"]["receiving"]
    axes(cupping,"FROM BEHIND standing TOWARD · Cup and Sail Cloth","Native A Z (u)","Native A Y (u)")
    line(cupping,close(received["purchases"]),(2,1),TEAL,"Filed Sail Cloth purchases")
    line(cupping,close(received["transported"]),(2,1),BLUE,"Transported comparison")
    line(cupping,[received["cup"],received["collar"]],(2,1),GOLD,"Cup → Collar relation",style="--",arrow=True)
    point(cupping,received["cup"],(2,1),TEAL,"Cup",(4,-12))
    point(cupping,received["collar"],(2,1),BLUE,"Collar",(3,-12))
    cupping.set(xlim=(-3.91,-.83),ylim=(1.13,2.16))
    legend(cupping,"upper right")

    axes(returning,"Return through the elected Pocketing")
    note(returning,.96,"Existing Horn · Human request",
         "PENDING UN-BUTTONING binds the same File, TERM, TURN, Pocketing and phase.",70)
    note(returning,.61,"Guarded release · qualified Return",
         "Same-source Lanterning OUT-Reading-Menting follows qualification. Recipient assent, actual receipt and a lawful whole RE-STEP each have their own guard.",70)
    note(returning,.19,"Signed comparison",
         "Cup → Collar +101.421186°. Native Needle line A +Y / B −Z. Loaded hand and applied turn held.",70)
    save(fig,"12-machine-piece-support.png",
         "Prepared signed comparison. Mounted attachment, loaded FIVE, original Screen, guarded release and actual Return remain held.")


def pair(w):
    fig=figure("13","TWO Footings · both lawful Pocketing courses",
               "Historical authored extents, paired finite boundaries and present native guarded preparations retain separate source addresses.")
    a,b,shared,within,along,margin=fig.subplots(2,3).flat
    fig.subplots_adjust(left=.061,right=.95,top=.783,bottom=.111,wspace=.40,hspace=.53)
    data=w["paired_historical_courses"]
    for ax,name in [(a,"within"),(b,"adjacent")]:
        course=data[name]
        axes(ax,course["constitutional_course"],"Native A X (u)","Native A Z (u)",True)
        colors=(BLUE,TEAL)
        for f,c in zip(course["authored_footings"],colors):
            points=f["extent"]
            line(ax,[points["head"]["point"],points["interimTail"]["point"]],(0,2),c,
                 f["pocket"].split("pocketing/")[-1],arrow=True)
            point(ax,points["head"]["point"],(0,2),c)
        if name=="within":
            ax.set(xlim=(4.07,4.49),ylim=(-2.13,-1.78))
            ax.text(.05,.87,"Same Head / same material\nTwo authored TERMs",transform=ax.transAxes,fontsize=8.0,
                    color=INK,bbox={"fc":"white","ec":"none","alpha":.9})
        else:
            ax.set(xlim=(4.02,5.94),ylim=(-2.18,-.58))
            ax.text(.06,.15,"Neighbor /02\nSeparate material",transform=ax.transAxes,fontsize=8.0,color=INK)
        legend(ax,"lower right")
    axes(shared,"Ordered finite bands meet","Source interval (u)","Archive band")
    u,v=data["within"]["authored_footings"]
    a1,a2=u["sourceInterval"]
    b1,b2=v["sourceInterval"]
    shared.plot([a1,a2],[0,0],color=BLUE,lw=6,label="First interval")
    shared.plot([b1,b2],[0,0],color=TEAL,lw=6,label="Second interval")
    shared.axvline(a2,color=GOLD,ls=":",lw=1.6)
    shared.text(a2+.25,.19,"5.721096079 u\nFour corners match",fontsize=8,color=INK)
    shared.set(xlim=(-.3,13.1),ylim=(-.53,.57),yticks=[])
    legend(shared,"lower right")

    axes(within,"WITHIN · prepared neighbor fit")
    note(within,.94,"Native contact is retained","Both carrier orders show straight-translation contact into the shared aperture. The other lawful pose and installed support still need signed registration.")
    note(within,.58,"Two selected references","/12 and /24 remain distinct. /12–/24 and /36–/48 are separate native signed intervals.")
    note(within,.24,"Prepared standing","Both entries refused. No installed clearance or receipt is filed.")

    axes(along,"ALONGSIDE · prepared neighbor fit")
    note(along,.94,"Native comparison clears","Both carrier orders clear that straight-translation comparison. This establishes a bounded test before the actual mounted pose.")
    note(along,.58,"Same lawful minimum","Each relation has two separately addressed Pocketings and two Footings.")
    note(along,.24,"Prepared standing","Both entries refused. No installed clearance or receipt is filed.")

    axes(margin,"Prepared bore margins","Incoming carrier station","Smallest bore margin (u)")
    records=w["prepared_footing_replay"]["combinations"]
    for i,s in enumerate([12,24]):
        matched=[x for x in records if x["incoming"]["address"].endswith(str(s))]
        for dx,row,c in zip([-.11,.11],matched,[RED,TEAL]):
            margin.bar(i+dx,min(row["sweep"]["bore_margins"]),width=.19,color=c,
                       label=row["relation"].upper() if i==0 else None)
    margin.set(xticks=[0,1],xticklabels=["/12","/24"],ylim=(0,.023))
    legend(margin,"upper right")
    save(fig,"13-two-footings.png",
         "Each Footing has framing extent THREE, the pair SIX. Historical material-developed lengths and native station address intervals retain their own measures.")


def closure(w):
    fig=figure("14","Ceiling closure and approaching Landinging",
              "Scoped synthetic whole-PRETEND succession · TURN 1 → TURN 2 → elected whole TURN 3 · no physical receipt")
    vol=fig.add_axes([.047,.115,.57,.686],projection="3d",facecolor=PAPER)
    side=fig.add_axes([.650,.470,.305,.292])
    exact=fig.add_axes([.650,.119,.316,.265])
    data=w["signed_closure_approaching_landinging"]
    office=data["boundary_offices"]
    floor=office["floor"]["a"]
    ceiling=office["acquiredCeiling"]["a"]
    entry=office["approachingFloor"]["a"]
    above=office["nextApproachingCeiling"]["a"]

    for row,color,label in [(floor,GREY,"Original Grounding Floor"),
                            (ceiling,BLUE,"Closed Ceiling · −Y"),
                            (above,TEAL,"Next Ceiling prepared")]:
        plane3(vol,row["corners"],color,.12)
        line3(vol,close(row["corners"]),color,label)
    for a,b,c in zip(floor["corners"],entry["corners"],above["corners"][::-1]):
        line3(vol,[a,b],GREY,style=":",width=.95)
        line3(vol,[b,c],TEAL,style="--",width=1.25)
    inner=data["COB_own_preceding_SEVENTH"]["signed_corners_A"]
    plane3(vol,inner,GOLD,.13)
    line3(vol,close(inner),GOLD,"Prior COB's signed SEVENTH",":")
    for y,normal,color in [(6,-1,BLUE),(6,1,TEAL)]:
        vol.quiver(3,-2,y,0,0,normal,color=color,length=1.35,arrow_length_ratio=.23,linewidth=1.8)
    annotation3(vol,[3,6,-2],"Shared boundary",INK,(.22,.17,.12))
    vol.text(3.32,-2,8.65,"Whole Tuple Ship\nFROM UP UPON new Floor",fontsize=9,color=TEAL)
    vol.text(3.45,-2,10.70,"Toward next\nprepared Footing",fontsize=8,color=TEAL)
    vol.text(.22,-4.7,1.0,"Ordinary sibling\nkeeps this Floor",fontsize=8,color=GREY)
    vol.set(xlabel="A X (u)",ylabel="A Z (u)",zlabel="A Y (u)",xlim=(-.2,7.85),ylim=(-5.32,1.56),zlim=(-.25,12.8),
            box_aspect=(8.05,6.88,13.05),zticks=[0,6,12])
    vol.view_init(elev=18,azim=-54)
    vol.tick_params(labelsize=7)
    vol.legend(loc="upper left",fontsize=7.3,facecolor="white",edgecolor="none")

    axes(side,"Signed succession in both charts","Framing state","Signed axial coordinate (u)")
    side.plot([0,1,2],[0,6,12],"o-",color=TEAL,label="A axial Y")
    side.plot([0,1,2],[.4,-5.6,-11.6],"o-",color=BLUE,label="B axial Z")
    side.set(xticks=[0,1,2],xticklabels=["Origin Floor","Shared boundary","Next Ceiling"],ylim=(-12.6,13.3))
    legend(side,"upper left")
    axes(exact,"Native whole-election guard")
    note(exact,.96,"Two distinct original materials","/8 and /10 supply /12 and /24 in the same retained tunnel for this fixture.",44)
    note(exact,.62,"Inspect 11 → exit 12 → RE-SEAT 13","Existing signed whole election at 15 advances only the computational frame. The borrowed record and ordinary sibling stay at the old Floor.",44)
    note(exact,.22,"Next Footing remains prospective","The next Ceiling is filed. The elected next support and actual Footing receipt remain held.",44)
    save(fig,"14-ceiling-and-landinging.png",
         "The whole frame stands up upon the shared boundary in the archived computational election. Seated Regarding carries no material movement.")


if __name__=="__main__":
    w=json.loads((ROOT/"witness.json").read_text())
    support(w)
    pair(w)
    closure(w)
