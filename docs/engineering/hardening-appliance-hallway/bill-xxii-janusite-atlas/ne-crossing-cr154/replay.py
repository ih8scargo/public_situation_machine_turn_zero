"""Replay the signed native comparisons and generate eight CR-154 SVG Gagings."""

import argparse
import json
import math
from pathlib import Path
from textwrap import fill

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle

EX = "d2e4bf4334f8ccfe37e24fb7ff2422c680fa65b4"
SEAL = "d2648068f3155675586c791e994a4cff24d8177a"
X, Y, Z = (1,0,0), (0,1,0), (0,0,1)
EPS = 1e-11
NAVY, TEAL, OCHRE, BRICK, PALE = "#172e48", "#157989", "#a76913", "#af403b", "#e8eef2"
matplotlib.rcParams.update({"svg.hashsalt":"cr154-xxvi", "svg.fonttype":"none",
    "font.family":"DejaVu Sans", "text.color":NAVY, "axes.labelcolor":NAVY,
    "axes.spines.right":False, "axes.spines.top":False})


def add(a,b): return tuple(x+y for x,y in zip(a,b,strict=True))
def sub(a,b): return tuple(x-y for x,y in zip(a,b,strict=True))
def scale(a,s): return tuple(x*s for x in a)
def dot(a,b): return math.fsum(x*y for x,y in zip(a,b,strict=True))
def q(a): return (a[0],a[2],-a[1])
def p(a): return add(q(a),(3,5.02,.4))
def inverse(b): return (b[0]-3,.4-b[2],b[1]-5.02)


def close(a,b):
    assert math.dist(a,b) < EPS, (a,b)


def wrap(a):
    x=a%360
    return 0 if min(x,360-x)<EPS else x


def angles(v, axes):
    x,y,z=(dot(v,u) for u in axes)
    h=math.hypot(x,z)
    if math.hypot(h,y)<EPS:
        return {"plan":None,"preview":None,"elevation":None,"physical_upper_from_bar":None,"transverse":(y,z)}
    return {"plan":None if h<EPS else wrap(math.degrees(math.atan2(z,x))),
            "preview":None if h<EPS else wrap(math.degrees(math.atan2(x,-z))),
            "elevation":math.degrees(math.atan2(y,h)),
            "physical_upper_from_bar":None if h<EPS else math.degrees(math.atan2(-z,x)),
            "transverse":(y,z)}


def bounded_closest(a,b,c,d):
    """Closest points on two finite segments via the interior solution and four boundaries."""
    u,v,w=sub(b,a),sub(d,c),sub(a,c)
    uu,vv,uv=dot(u,u),dot(v,v),dot(u,v)
    uw,vw=dot(u,w),dot(v,w)
    clamp=lambda t:max(0,min(1,t))
    candidates=[(0,clamp(vw/vv)),(1,clamp((vw+uv)/vv)),(clamp(-uw/uu),0),(clamp((uv-uw)/uu),1)]
    det=uu*vv-uv**2
    if det>EPS:
        s=(uv*vw-vv*uw)/det
        t=(uu*vw-uv*uw)/det
        if 0<=s<=1 and 0<=t<=1:
            candidates.append((s,t))
    result=[]
    for s,t in candidates:
        left,right=add(a,scale(u,s)),add(c,scale(v,t))
        result.append((math.dist(left,right),s,t,left,right))
    return min(result)


def road_check(path, bar):
    closest, index=min((bounded_closest(a,b,*bar),i) for i,(a,b) in enumerate(zip(path,path[1:])))
    d,s,t,road,bar_point=closest
    max_z=max(x[2] for x in path)
    assert max_z < -1.034 and d>0
    return {"road_segment_zero_based":index,"road_fraction":s,"bar_fraction":t,
            "reference_gap":d,"road_point_A":road,"bar_point_A":bar_point,"road_point_B":p(road),
            "bar_point_B":p(bar_point),"max_Z":max_z,"nearest_axial_distance_to_Glass":-1.034-max_z,
            "finite_plane_hit":None,"physical_sweep":None}


def verify(d):
    a,b=(d["charts"][k] for k in "AB")
    axes_a=(X,Y,Z)
    axes_b=tuple(q(u) for u in axes_a)
    residuals=[]
    def compare(pa,pb):
        for u,v in zip(pa,pb,strict=True):
            close(p(u),v);close(inverse(v),u)
            residuals.append(math.dist(inverse(v),u))
    for key in ("bar","working_seam"):
        compare(a[key],b[key])
    compare(a["road"]["path"],b["road"]["path"])
    close((a["road"]["chord"],a["road"]["developed"]),(b["road"]["chord"],b["road"]["developed"]))
    assert a["road"]["calibratedPhysicalFit"] is None
    assert d["quarter_angles"]=={"A":90.0,"B":90.0}
    assert len(a["plates"])==len(b["plates"])==16
    assert d["station_limit"]==5
    assert [r["centering"] for r in d["centerings"]]==[
        ["THEPUBLICSIT","U","ATIONMACHINE"],["THISONEMACHI","N","EFOREVERYONE"],
        ["THISONEMACHIN","","EFOUREVERYONE"]]
    assert all(r["geometry"] is None for r in d["centerings"])
    assert d["centerings"][2]["text"].replace("FOUR","FOR")==d["centerings"][1]["text"]
    assert d["centerings"][2]["text"][19]=="U"
    assert d["civic_addresses"][13]["word"]=="SITUATION"
    checks={}
    for label,v in [("+X",X),("−Z",scale(Z,-1)),("+Z",Z),("−X",scale(X,-1)),("UP",Y)]:
        checks[label]=angles(v,axes_a)
        close(checks[label]["transverse"],angles(q(v),axes_b)["transverse"])
        for k in ("plan","preview","elevation","physical_upper_from_bar"):
            assert checks[label][k]==angles(q(v),axes_b)[k]
    assert [(v["plan"],v["preview"]) for v in checks.values()]==[(0,90),(270,0),(90,180),(180,270),(None,None)]
    records=[]
    srcs=[("Bar","Computatorium.reference/0#/bar",a["bar"],b["bar"]),
          ("ZEROETH Guide","Bearingings.zeroeth/1",[a["guide"]["from"],a["guide"]["toward"]],
           [b["guide"]["from"],b["guide"]["toward"]])]
    srcs += [(u["office"],u["source"],u["points"],v["points"])
             for u,v in zip(a["paths"],b["paths"],strict=True)]
    srcs.append(("Default Road chord","FurnishingSurface.road_registration/1",
                 [a["road"]["path"][0],a["road"]["path"][-1]],[b["road"]["path"][0],b["road"]["path"][-1]]))
    for name,source,pa,pb in srcs:
        compare(pa,pb)
        va,vb=sub(pa[-1],pa[0]),sub(pb[-1],pb[0])
        close(q(va),vb)
        read_a,read_b=angles(va,axes_a),angles(vb,axes_b)
        reverse=angles(scale(va,-1),axes_a)
        for key in ("plan","preview","elevation","physical_upper_from_bar"):
            if read_a[key] is None: assert read_b[key] is None
            else: assert math.isclose(read_a[key],read_b[key],abs_tol=EPS)
        if read_a["plan"] is not None:
            assert math.isclose(reverse["plan"],wrap(read_a["plan"]+180),abs_tol=EPS)
        assert math.isclose(reverse["elevation"],-read_a["elevation"],abs_tol=EPS)
        records.append({"id":name,"source":source,"A":pa,"B":pb,"d_A":va,"d_B":vb,"extent":math.hypot(*va),
                        "forward":read_a,"reverse":reverse,"same_occurrence_mount":None})
    collar_offset = sub(records[4]["A"][0], records[3]["A"][0])
    assert math.isclose(math.hypot(collar_offset[0], collar_offset[2]), 1.50, abs_tol=EPS)
    bar_stations=[]
    for i in range(-5,6):
        f,g=(c["folded_sections"][str(i)] for c in (a,b))
        compare([f["grip"],*f["points"],*f["inverse"]],[g["grip"],*g["points"],*g["inverse"]])
        close(f["inverse"][0],a["road"]["path"][0])
        assert math.isclose(f["fold"],9*i)
        x=f["grip"][0]
        m=min(x-a["bar"][0][0],a["bar"][1][0]-x)
        bar_stations.append({"station":i,"fold":f["fold"],"grip_A":f["grip"],"grip_B":g["grip"],
                             "finite_Bar_margin":m,"returned_source_A":f["inverse"][0]})
    assert [v["station"] for v in bar_stations if v["finite_Bar_margin"]>=-EPS]==list(range(-3,4))
    comparisons={"neutral":road_check(a["road"]["path"],a["bar"])}
    for key in ("from","toward"):
        u,v=a["locked_road"][key],b["locked_road"][key]
        compare(u["approaching"],v["approaching"])
        assert u["returning"] == list(reversed(u["approaching"]))
        assert v["returning"] == list(reversed(v["approaching"]))
        assert math.isclose(u["road"]["source_length"],a["road"]["developed"],abs_tol=EPS)
        comparisons[f"{key} +5"]=road_check(u["approaching"],a["bar"])
    for u,v in zip(a["roundabout"]["phases"],b["roundabout"]["phases"],strict=True):
        assert u["source"]==v["source"]
        compare([u["from"],u["toward"],*u["inside"],*u["outside"]],
                [v["from"],v["toward"],*v["inside"],*v["outside"]])
    assert a["roundabout"]["material_receipt"] is None
    controls=a["plates"][5]["evidence"]["depth_controls"]
    close([v["depth"]["axial_overlap"] for v in controls],(0,.009))
    close([v["depth"]["signed_gap"] for v in controls],(.005,-.015))
    assert all(v["depth"]["mounted_clearance"] is None for v in controls)
    assert a["plates"][8]["evidence"]["opening"] is None
    assert a["plates"][9]["evidence"]["mounted_passage"] is None
    assert a["plates"][15]["evidence"]["entering_turn"]==0
    assert a["folder_preview"]["actual_descriptor_point"] is None
    compare(a["folder_preview"]["corners"],b["folder_preview"]["corners"])
    trial=d["trial"]["trials"]
    assert not any(t["trial_combined_aperture"] for t in trial)
    assert all(t["workshop_aperture"]=="outside_radius" for t in trial)
    assert sum(h["overlap"] for h in trial[2]["hinge"])==8
    assert not any(h["both_fit_six"] for t in trial for h in t["hinge"])
    return {"executable":EX,"seal":SEAL,"centerings":d["centerings"],"civic_E14_substitution_refused":True,
            "basis":{"A":axes_a,"B":axes_b},"basis_checks":checks,"directed":records,"bar_stations":bar_stations,
            "road_identity":d["road_identity"],"receiver":d["road_address"],"road_gaps":comparisons,
            "chart_inverse_max":max(residuals),"historical_trial_overlap_poses":8,
            "prospective_Collar_origins_plan_separation":math.hypot(collar_offset[0],collar_offset[2]),
            "finite_trial":trial,"actual_E_address_to_Road":None,"actual_hinge":None,"actual_finite_line":None,
            "current_CR153_native_plates":16,"native_folder_comparator_A":a["folder_preview"],
            "native_folder_comparator_B":b["folder_preview"],"mounted_clearance":None}


def canvas(letter,title,summary,source,chart="A / B",columns=1):
    f,axes=plt.subplots(1,columns,figsize=(11.6,6.1),squeeze=False,facecolor="#f7fafb")
    f.subplots_adjust(left=.105,right=.948,bottom=.19,top=.73,wspace=.38)
    f.text(.055,.94,f"CR-154  /  {letter}     OAG REGARDING",fontsize=10,color=TEAL,weight="bold")
    f.text(.055,.875,title,fontsize=17,weight="bold")
    f.text(.055,.785,fill(summary,133),fontsize=10)
    f.text(.055,.099,f"Chart {chart}  ·  EX-TENTS / degrees  ·  executable {EX}  ·  seal {SEAL[:12]}",fontsize=8)
    f.text(.055,.055,fill(source,155),fontsize=8)
    return f,list(axes[0])


def finish(fig,folder,letter):
    file=folder/f"plate-{letter}.svg"
    fig.savefig(file,metadata={"Date":None,"Description":"Source-backed CR-154 Gaging. Actual passage and physical pivot held."})
    plt.close(fig)
    file.write_text("\n".join(x.rstrip() for x in file.read_text().splitlines())+"\n")


def plot(ax,path,dims=(0,2),**kwargs):
    i,j=dims
    ax.plot([p[i] for p in path],[p[j] for p in path],**kwargs)


def map_axes(ax,dims=(0,2)):
    a,b=dims
    ax.set(xlabel="XYZ"[a]+" (EX-TENTS)",ylabel="XYZ"[b]+" (EX-TENTS)",aspect="equal")
    ax.grid(alpha=.21)


def table(ax, headers, rows, widths=None, fontsize=9):
    ax.set_axis_off()
    t=ax.table(cellText=rows,colLabels=headers,cellLoc="left",loc="center",colWidths=widths)
    t.auto_set_font_size(False);t.set_fontsize(fontsize);t.scale(1,1.72)
    for (_, _),cell in t.get_celld().items():
        cell.set_edgecolor("#a7b8c4")


def draw(d,e,where):
    a,b=(d["charts"][s] for s in "AB")
    a_path=a["road"]["path"]
    fig,(ax,)=canvas("A","THREE Centerings · the N│E is a lexical boundary",
        "Exact authored spaces and Letter indices survive. The spatial U13 reference and historical N18 remain separately addressed.",
        "SeventhReference.inscription_ancestry/0 and inscription_references/0 · InscriptionResolution.letters/0")
    ax.set_axis_off()
    for i,r in enumerate(d["centerings"]):
        y=.81-i*.30
        ax.text(.013,y,r["text"],transform=ax.transAxes,weight="bold",fontsize=12)
        left,middle,right=r["centering"]
        ax.text(.013,y-.105,f"{left} │ {middle or '│'} │ {right}",transform=ax.transAxes,
                family="monospace",fontsize=12,color=TEAL)
        ax.text(.73,y-.105,f"{r['letters']} Letters · {r['spaces']} spaces",transform=ax.transAxes,fontsize=10)
    finish(fig,where,"A")

    fig,(ax,)=canvas("B","Signed OAG plan · FROM the seated Eye",
        "Full arrows follow the local signed plan. Dashed arrows reverse the same directions. Vertical entries have no horizontal azimuth.",
        "Bearingings.zeroeth/1 · Bearingings.signed_angle/3 · BearingRegistrationStudy.model/0 · transported chart")
    for name,v,colour in (("+X Bar",(1,0),TEAL),("−Z HERE / XT",(0,-1),NAVY),("Road chord",(1.16,.95),OCHRE)):
        size=math.hypot(*v)
        u=tuple(x/size for x in v)
        for sign,ls in ((1,"-"),(-1,":")):
            ax.annotate("",(sign*u[0],sign*u[1]),(0,0),arrowprops={"arrowstyle":"->","color":colour,"linestyle":ls,"lw":2})
        ax.text(u[0]+.06,u[1]+.03,name,color=colour,fontsize=9)
    ax.text(-1.15,-1.15,"Native +X→+Z · preview N=−Z / E=+X",fontsize=9)
    ax.text(-1.15,1.08,"UP only → azimuth NIL",fontsize=9,color=BRICK)
    ax.set(xlim=(-1.25,1.4),ylim=(-1.26,1.2),xlabel="Unit local +X",ylabel="Unit local +Z",aspect="equal")
    ax.grid(alpha=.16)
    finish(fig,where,"B")

    fig,axes=canvas("C","XT and YT beside the finite transverse Bar",
        "The vertical Collar references are displaced by 1.50 EX-TENTS in plan. Bar scan stations ±4 and ±5 exceed the filed 2.4 extent.",
        "Computatorium.registration/0#/inscriptions · CollarRegistration.prospective/3 · TransverseRegarding.move_section/3",columns=2)
    ax=axes[0]
    for item,col in zip(e["directed"][2:5],(TEAL,OCHRE,BRICK)):
        plot(ax,item["A"],(2,1),marker=".",color=col,label=item["id"].split(" · ")[0])
    map_axes(ax,(2,1));ax.set_aspect("auto");ax.legend(fontsize=8,loc="upper right")
    ax=axes[1]
    stations=e["bar_stations"]
    ax.plot([s["station"] for s in stations],[s["finite_Bar_margin"] for s in stations],marker="o",color=TEAL)
    ax.axhline(0,color=BRICK,linestyle=":")
    ax.set(xlabel="Native station (9° per step)",ylabel="Signed margin (EX-TENTS)",title="Both finite Bar ends")
    ax.grid(alpha=.21)
    finish(fig,where,"C")

    fig,axes=canvas("D","E-Merging-Menting · default Road and finite Archway",
        "The default Road can be folded FROM or TOWARD at the held endpoint and reversed. E14-to-Road and occupied Tunnel passage remain NIL.",
        "FurnishingSurface.road_registration/1 · TransverseRegarding.locked_curve/4 · native Gallery aperture",columns=2)
    ax=axes[0]
    for path,col,label in ((a_path,NAVY,"Default Road"),(a["locked_road"]["from"]["approaching"],TEAL,"+5 FROM"),
                           (a["locked_road"]["toward"]["approaching"],OCHRE,"+5 TOWARD"),(a["bar"],BRICK,"Bar")):
        plot(ax,path,marker=".",color=col,label=label)
    ax.axhline(-1.034,color="#6c8695",linestyle=":",label="Glass near Z")
    map_axes(ax);ax.legend(fontsize=8,loc="upper left");ax.set_title("A plan · exact existing endpoints")
    ax=axes[1]
    psg=a["tunnel_comparison"]
    plot(ax,psg["door"]["frame_points"],(0,1),color=NAVY)
    for k,col in (("inside_opening",TEAL),("outside_opening",BRICK)):
        pts=[pt for r in psg["incidence"] for pt in r[k]]
        ax.scatter([pt[0] for pt in pts],[pt[1] for pt in pts],color=col,label=k.replace("_"," "))
    map_axes(ax,(0,1));ax.legend(fontsize=8,loc="lower right");ax.set_title("Gallery Door at A Z=−1.035")
    finish(fig,where,"D")

    fig,axes=canvas("E","Finite SEAM in opposed Monitor Regardings",
        "Relative to the Monitor center. The .04-edge cube leaves .005 to Glass. The ±.04 cube overlaps the full .009 Glass thickness.",
        "AtRestSeamRegarding.read/1 · CoBuilding source stock · historical BearingRegistrationStudy clearance control",columns=2)
    for ax,sign in zip(axes,(1,-1),strict=True):
        for i,(label,iv,col) in enumerate((("Glass",(-.034,-.025),TEAL),("Monitor",(-.01,.01),NAVY),
                                          ("edge .04",(-.02,.02),OCHRE),("edge .08",(-.04,.04),BRICK))):
            lo,hi=sorted(sign*x for x in iv)
            ax.barh(i,hi-lo,left=lo,height=.45,color=col)
        ax.set(yticks=range(4),yticklabels=["Glass","Monitor","edge .04","edge .08"],xlim=(-.050,.050),
               xlabel=f"Relative {'+Z' if sign==1 else '−Z'} (EX-TENTS)",title="FROM HERE" if sign==1 else "FROM OVER ACROSS")
    finish(fig,where,"E")

    fig,axes=canvas("F","EIGHT · upper FOUR and Groundward FOUR",
        "Three Folder previews remain unelected. The native landing-square translation has negative parent margin. The actual descriptor point remains NIL.",
        "AtRestSeamRegarding native Folder and Monitor plates · CR-153 XXVI and Tail B comparators",columns=2)
    ground=a["plates"][2]["evidence"]["grounded_here"]["boundary"]
    g=axes[0]
    plot(g,ground,color=NAVY,label="grounded-HERE")
    for label,center,edge,color in (("XXVI .80",(3,-3.052),.8,TEAL),
                                  ("Gobbs 3/√2",(3,-2),3/math.sqrt(2),OCHRE),
                                  ("Tail B .50",(3.25,-3.25),.50,BRICK)):
        g.add_patch(Rectangle((center[0]-edge/2,center[1]-edge/2),edge,edge,fill=False,edgecolor=color,label=label,linewidth=2))
    map_axes(g);g.legend(fontsize=8);g.set_title("A plan · Tail B elevation +1")
    g=axes[1]
    mono=a["plates"][4]["evidence"]["projected_here"]["boundary"]
    plot(g,mono,(0,1),color=NAVY,label="Monitor projected FOUR")
    for name,record in a["plates"][3]["evidence"]["computers"].items():
        pt=record["point"]["signed"]
        g.plot(pt[0],pt[1],"o",color=TEAL)
        g.annotate(name.replace("_"," "),(pt[0],pt[1]),xytext=(6,4),textcoords="offset points")
    map_axes(g,(0,1));g.legend(fontsize=8,loc="upper left")
    finish(fig,where,"F")

    fig,axes=canvas("G","Navigationing · outward and reciprocal phases",
        "A/B transport of the same finite endpoints and measured Gallery stock. The measured comparison returns without an acquired material receipt.",
        "AtRestConjoint.roundabout_passage/1 · native signed phases and two ZERO optics",columns=2)
    for ax,chart,dims in zip(axes,"AB",((0,2),(0,1)),strict=True):
        c=d["charts"][chart]
        for phase,col in zip(c["roundabout"]["phases"],(TEAL,OCHRE,BRICK),strict=True):
            plot(ax,[phase["from"],phase["toward"]],dims,color=col,marker=".",label=phase["source"]+" endpoints")
        plot(ax,c["roundabout"]["door_boundary"],dims,color=NAVY,linestyle=":")
        map_axes(ax,dims);ax.set_title(f"Chart {chart} · transported plan");ax.legend(fontsize=7,loc="best")
    finish(fig,where,"G")

    fig,(ax,)=canvas("H","Ordinary NINTH Storybook · exact inherited witness",
        "CR-153 connected evidence is on this build. CR-154 XXVI replays the detached source. The interim B pivot remains an adverse control.",
        "Gobbs sealed CR-153 two-owner witness · Head A exact-candidate Sounding · source Plate 16")
    table(ax,["Independent start","Reference read","Settled Return / reload","Material"],
          [["A-first pointer","16 native Plates","Exact entering scope · TURN 0","Unchanged"],
           ["B-first touch","16 native Plates","Exact entering scope · TURN 0","Unchanged"],
           ["Intervening B pivot","Filed B replaces pivot","Adverse witness retained","Regard only"],
           ["CR-154 comparator","Eight signed source Gagings","Native A↔B source inverse","Held"]],
          [.24,.26,.34,.16])
    finish(fig,where,"H")


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("native_json",type=Path)
    parser.add_argument("output",type=Path)
    args=parser.parse_args()
    native=json.loads(args.native_json.read_text())
    evidence=verify(native)
    (args.output/"evidence.json").write_text(json.dumps(evidence,indent=2,ensure_ascii=False)+"\n")
    draw(native,evidence,args.output)
    print("Native inverse residual:",evidence["chart_inverse_max"])
    print("Road/Bar finite reference gaps:",{k:v["reference_gap"] for k,v in evidence["road_gaps"].items()})


if __name__=="__main__":
    main()
