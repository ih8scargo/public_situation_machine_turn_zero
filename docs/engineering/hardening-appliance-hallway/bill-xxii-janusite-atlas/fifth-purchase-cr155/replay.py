"""CR-155 bounded source comparison. Inputs are public native records and synthetic frames."""

import argparse
import json
import math
from pathlib import Path
from textwrap import fill

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle

EX = "09eae29bd99b3e261cbacc5e82bdd23ef48ef1dd"
SEAL = "3eec4e1f85d902caabc6a39ebc10be44b2111d19"
NAVY, TEAL, GOLD, RED, BG = "#1a3048", "#187789", "#a56b23", "#ae4942", "#f7fafb"
EPS = 1e-11
matplotlib.rcParams.update({"svg.hashsalt": "cr155-xxvi", "svg.fonttype": "none",
    "font.family": "DejaVu Sans", "text.color": NAVY, "axes.labelcolor": NAVY,
    "axes.spines.top": False, "axes.spines.right": False})


def add(a,b): return tuple(x+y for x,y in zip(a,b,strict=True))
def sub(a,b): return tuple(x-y for x,y in zip(a,b,strict=True))
def scale(a,k): return tuple(k*x for x in a)
def dot(a,b): return math.fsum(x*y for x,y in zip(a,b,strict=True))
def cross(a,b): return (a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0])
def unit(a): return scale(a,1/math.hypot(*a))
def q(a): return (a[0],a[2],-a[1])
def p(a): return add(q(a),(3,5.02,.4))
def inverse(b): return (b[0]-3,.4-b[2],b[1]-5.02)
def mid(*points): return tuple(math.fsum(column)/len(points) for column in zip(*points))
def fmt(values): return "(" + ", ".join(f"{0 if abs(v)<EPS else v:.8g}" for v in values) + ")"


def close(a,b):
    assert math.dist(a,b)<EPS,(a,b)


def signed_ray(path, point, normal, bounds=None):
    origin,toward=path
    direction=sub(toward,origin)
    det=dot(normal,direction)
    if abs(det)<EPS:
        return {"parameter":None,"incidence":None,"plane_point_A":None,"finite_forward_point":None,
                "reason":"parallel to reference plane"}
    t=dot(normal,sub(point,origin))/det
    hit=add(origin,scale(direction,t))
    edge=min(min(hit[i]-lo,hi-hit[i]) for i,(lo,hi) in enumerate(bounds[:2])) if bounds else None
    rev=dot(normal,sub(point,toward)) / dot(normal,scale(direction,-1))
    assert math.isclose(rev,1-t,abs_tol=EPS)
    close(hit,add(toward,scale(direction,-rev)))
    return {"parameter":t,"reverse_parameter":rev,"plane_point_A":hit,"plane_point_B":p(hit),
            "unit_incidence":dot(unit(direction),normal),"reverse_unit_incidence":-dot(unit(direction),normal),
            "rectangular_edge_margin":edge,
            "finite_forward_point":hit if t>=0 and edge is not None and edge>=0 else None,
            "inside_source_segment":0<=t<=1}


def synthetic_registration():
    # A purely synthetic survey frame: two metres per EX-TENT and independent owner anchors.
    angle=math.radians(30)
    frame=((math.cos(angle),math.sin(angle),0),(0,0,1),(math.sin(angle),-math.cos(angle),0))
    close(cross(frame[0],frame[1]), frame[2])
    anchors={"Owner A":(120,45,7),"Owner B":(140,32,8)}
    local=(1.2,-.35,.8)
    scale_factor=2
    oriented=tuple(dot(local,col) for col in zip(*frame))
    records={}
    for owner,origin in anchors.items():
        survey=add(origin,scale(oriented,scale_factor))
        restored=tuple(dot(scale(sub(survey,origin),1/scale_factor),axis) for axis in frame)
        close(restored,local)
        records[owner]={"anchor":origin,"preview_m":survey,"local_ex_tents":local,
                        "inverse_residual":math.dist(local,restored)}
    wrong=tuple(dot(scale(sub(records["Owner A"]["preview_m"],anchors["Owner B"]),1/scale_factor),u) for u in frame)
    assert math.dist(wrong,local)>1
    direction=(.6,0,-.8)
    heading=math.degrees(math.atan2(direction[0],-direction[2]))%360
    transported=q(direction)
    assert math.isclose(heading,math.degrees(math.atan2(dot(transported,q((1,0,0))),
                                                        dot(transported,q((0,0,-1)))))%360)
    survey_direction=tuple(dot(direction,col) for col in zip(*frame))
    survey_heading=math.degrees(math.atan2(survey_direction[0],survey_direction[1]))%360
    return {"synthetic_only":True,"records":records,"frame_columns":frame,"m_per_ex_tent":scale_factor,
            "synthetic_tick":12,"valid_for_synthetic_ticks":5,"illustrative_accuracy_m":.5,
            "sample_direction":direction,"preview_local_heading":heading,"preview_survey_heading":survey_heading,"vertical_or_zero_heading":None,
            "foreign_anchor_inverse_error":math.dist(wrong,local),"confirmed_registration":None,
            "authorized_disclosure":None,
            "prospective_fixture_controls":[
                ["Coordinate alone","Heading and owner consent remain unset"],
                ["Valid scoped outgoing preview","Human reviews recipient, precision, duration and exact payload"],
                ["Wrong, missing or forwarded recipient","Refuse rather than fall back to another account"],
                ["Stale, withdrawn or replayed scope","Refuse future retrieval. Retained copies are outside revocation"],
                ["No independently authorized B→A disclosure","Keep B’s private state and original A Standing"],
            ]}


def curvature(path, i, step):
    a,b,c=(path[j] for j in (i-step,i,i+step))
    u,v,w=sub(b,a),sub(c,b),sub(c,a)
    signed=cross(u,v)
    k=2*math.hypot(*signed)/(math.hypot(*u)*math.hypot(*v)*math.hypot(*w))
    tangent=unit(w)
    binormal=unit(signed)
    normal=unit(cross(binormal,tangent))
    close(cross(tangent,normal),binormal)
    close(q(cross(tangent,normal)),cross(q(tangent),q(normal)))
    return {"addresses":[i-step,i,i+step],"points_A":[a,b,c],"points_B":[p(j) for j in (a,b,c)],
            "menger_curvature_per_ex_tent":k,"radius_ex_tents":1/k,"tangent_A":tangent,
            "normal_A":normal,"binormal_A":binormal,"tangent_B":q(tangent),"normal_B":q(normal),
            "binormal_B":q(binormal),"physical_FIFTH_binding":None}


def evidence(d):
    a,b=(d["charts"][s] for s in "AB")
    assert len(a["course"]["interfaces"])==len(b["course"]["interfaces"])==7
    assert a["ordinary_plates"]==b["ordinary_plates"]==16
    assert all(row["fitted_joint"] is None for c in (a,b) for row in c["course"]["interfaces"])
    assert d["prospective_fifth"] is None
    assert d["pointing"]["tenthSeamMount"] is None
    refs=[(a["four"],b["four"]), (a["pointing_out"],b["pointing_out"]),
          (a["pointing_reciprocal"],b["pointing_reciprocal"]),
          (a["sailcloth"]["purchases"],b["sailcloth"]["purchases"])]
    residual=[]
    for src,dst in refs:
        for x,y in zip(src,dst,strict=True):
            close(p(x),y);close(inverse(y),x)
            residual.append(math.dist(x,inverse(y)))
    paths={s["id"]:s["points"] for s in a["footing_trace"]}
    rays={"NINTH Eye":paths["eye"],"Independent Light":paths["light"],"Voicing first leg":d["voice"][0][:2],
          "Bellows 0 sight":d["bellows"][0]["sight"]}
    hits={}
    for label,ray in rays.items():
        hits[label]={}
        for key in ("cb:glass","cb:monitor"):
            stock=d["stock"][key]
            rows=[signed_ray(ray,(0,0,z),(0,0,1),stock) for z in stock[2]]
            for row,z in zip(rows,stock[2],strict=True):
                ib=signed_ray([p(x) for x in ray],p((0,0,z)),q((0,0,1)))
                assert math.isclose(ib["parameter"],row["parameter"],abs_tol=EPS)
                close(ib["plane_point_A"],row["plane_point_B"])
            hits[label][key]=rows
    assert hits["NINTH Eye"]["cb:glass"][0]["rectangular_edge_margin"]<0
    assert hits["Voicing first leg"]["cb:glass"][0]["parameter"]<0
    assert hits["Bellows 0 sight"]["cb:glass"][0]["finite_forward_point"] is not None
    assert not hits["Bellows 0 sight"]["cb:glass"][0]["inside_source_segment"]
    assert hits["Independent Light"]["cb:glass"][0]["parameter"]<0
    displacement=sub(hits["Voicing first leg"]["cb:glass"][0]["plane_point_A"],
                     hits["NINTH Eye"]["cb:glass"][0]["plane_point_A"])
    stock_faces={key:d["stock"][key][2] for key in ("cb:glass","cb:monitor")}
    clearance=stock_faces["cb:monitor"][0]-stock_faces["cb:glass"][1]
    assert math.isclose(clearance,.015,abs_tol=EPS)

    versions=[]
    for entry in d["bellows"]:
        square=entry["section"][:4]
        center=mid(*square)
        u,v=sub(square[1],square[0]),sub(square[3],square[0])
        normal=unit(cross(u,v))
        assert abs(dot(u,v))<EPS
        versions.append({"index":entry["index"],"angle":entry["angle"],"center_A":center,"center_B":p(center),
            "ordered_corners_A":square,"ordered_corners_B":[p(x) for x in square],"normal_A":normal,
            "normal_B":q(normal),"edges":[math.hypot(*u),math.hypot(*v)],
            "filed_fit":entry["rayFits"],"native_occlusion":entry["nativeOcclusion"],"mounted_FIFTH":None})
    four=a["four"]
    four_center=mid(*four)
    four_normal=unit(cross(sub(four[1],four[0]),sub(four[3],four[0])))
    out=a["pointing_out"]
    point_to_plane=signed_ray(out,four_center,four_normal)
    bellows_0=versions[0]
    bellows_out=signed_ray(out,bellows_0["center_A"],bellows_0["normal_A"])
    span_u,span_v=sub(four[1],four[0]),sub(four[3],four[0])
    from_first=sub(point_to_plane["plane_point_A"],four[0])
    uv=[dot(from_first,v)/dot(v,v) for v in (span_u,span_v)]
    point_to_plane["ordered_FOUR_uv"]=uv
    point_to_plane["inside_ordered_FOUR"]=all(0<=x<=1 for x in uv)
    assert not point_to_plane["inside_source_segment"]
    assert bellows_out["parameter"]<0
    studies={}
    for chart, data in (("A",a),("B",b)):
        packet=data["oag"]
        assert len(packet["studies"])==8
        polar=packet["studies"][1]["evidence"]
        native=[row["bearing"]["native_azimuth"] for row in polar["controls"]]
        preview=[row["bearing"]["preview_azimuth"] for row in polar["controls"]]
        assert native==[0,270,90,180,None] and preview==[90,0,180,270,None]
        studies[chart]={"count":8,"native":native,"preview":preview,"basis":polar["basis"]}

    layer={part["id"]:part for part in d["layer"]["pieces"]}
    coil=layer["snail:coil"]["paths"][0]
    assert len(coil)==145
    form=curvature(coil,96,1)
    coarse=curvature(coil,96,2)
    return {"executable":EX,"seal":SEAL,"registration":synthetic_registration(),"native_A_B_max_inverse":max(residual),
            "oag_controls":studies,"rays":rays,"planes":hits,"stock_spans":stock_faces,"open_axial_interval":clearance,
            "ribbon_nominal_excess":.04-clearance,"eye_to_voicing_signed_plane_difference_A":displacement,
            "difference_is_a_comparison_only":True,
            "bellows":versions,"default_pocket_FOUR":{"center_A":four_center,"normal_A":four_normal,
                "corners_A":four,"corners_B":b["four"],"receiver":d["default_receiver"]},
            "OUT_comparison":{"A":out,"B":b["pointing_out"],"reciprocal_A":a["pointing_reciprocal"],
                "from_bellows_center_A":sub(out[-1],bellows_0["center_A"]),
                "from_bellows_center_B":q(sub(out[-1],bellows_0["center_A"])),
                "hit_default_FOUR_plane":point_to_plane,"hit_bellows_plane":bellows_out,"actual_FIFTH":None},
            "curvature":form,"curvature_stride2":coarse,"matched_footing_face_count":len(layer["footing:first"]["faces"]),
            "finiteness":{"physical_Wedging":None,"loaded_Footing_clearance":None,"actual_resounding":None,
                "registration_to_disclosure_contract":None,"actual_FIFTH_contact":None,"actual_finite_line":None}}


def canvas(k,title,summary,source,n=1,chart="A with transported B"):
    f,axes=plt.subplots(1,n,figsize=(11.6,6.2),squeeze=False,facecolor=BG)
    f.subplots_adjust(left=.10,right=.94,bottom=.19,top=.73,wspace=.38)
    f.text(.055,.94,f"CR-155  /  {k:02}    REGARDING GAGING",color=TEAL,fontsize=10,weight="bold")
    f.text(.055,.877,title,fontsize=17,weight="bold")
    f.text(.055,.785,fill(summary,130),fontsize=10)
    f.text(.055,.10,f"{chart}   ·   executable {EX}   ·   seal {SEAL[:12]}",fontsize=8)
    f.text(.055,.052,fill(source,152),fontsize=8)
    return f,list(axes[0])


def save(fig,n,folder):
    path=folder/f"plate-{n:02}.svg"
    fig.savefig(path,metadata={"Date":None,"Description":"CR-155 public-source and synthetic comparator only."})
    plt.close(fig)
    path.write_text("\n".join(x.rstrip() for x in path.read_text().splitlines())+"\n")


def table(ax,heads,rows,widths=None):
    ax.set_axis_off()
    t=ax.table(cellText=rows,colLabels=heads,cellLoc="left",loc="center",colWidths=widths)
    t.auto_set_font_size(False);t.set_fontsize(9);t.scale(1,1.9)
    for cell in t.get_celld().values(): cell.set_edgecolor("#a6b8c5")


def line(ax,points,dims,**style):
    a,b=dims
    ax.plot([p[a] for p in points],[p[b] for p in points],**style)


def grid(ax,dims,aspect="auto"):
    i,j=dims
    ax.set(xlabel=f"{'XYZ'[i]} (EX-TENTS)",ylabel=f"{'XYZ'[j]} (EX-TENTS)",aspect=aspect)
    ax.grid(alpha=.22)


def draw(d,e,folder):
    a=d["charts"]["A"]
    fig,(ax,)=canvas(1,"ONE ordinary Coming-Aboard · distinct COB Standings",
        "Synthetic Storybooking. A’s source provenance and B’s independently authenticated ordinary appliance stay distinct.",
        "PrivateMachine /machine/at-rest · ComingAboardAppliance · SituationPathway scoped fixtures",chart="Owner A / Owner B")
    table(ax,["Standing","Existing office or proposal","Guarded boundary"],[
       ["Owner A","Select a particular read-only Regarding","Inspect the exact recipient, scope and duration"],
       ["Owner B","Enter own ordinary appliance and regard","Own profile, COB and Holding"],
       ["A’s offered source","Existing scoped Pathway or Hailing","Matching authorized receiver and source"],
       ["B’s response","Optional separate furnishing","Independent B confirmation and authorization"],
       ["A’s settled Return","Same entering source and Standing","No automatic material or TURN"]],[.20,.37,.43])
    save(fig,1,folder)

    fig,axes=canvas(2,"Registrationing · a reproducible synthetic frame",
        "A separate anchor and frame convert local EX-TENTS into synthetic metres. Direction, uncertainty, confirmation and disclosure are separate fields.",
        "Synthetic 30° survey-frame fixture · existing OAG axis conventions · zero and vertical azimuth NIL",2,chart="Synthetic local / survey")
    s=e["registration"]
    g=axes[0]
    for label,v,color in zip(("+X","#1 UP","+Z"),s["frame_columns"],(TEAL,RED,GOLD),strict=True):
        g.annotate("",v[:2],(0,0),arrowprops={"arrowstyle":"->","color":color})
        g.text(v[0]+.035,v[1]+.05,label,color=color,fontsize=9)
    g.set(xlim=(-1.1,1.1),ylim=(-1.03,1.13),xlabel="Synthetic E",ylabel="Synthetic N",aspect="equal")
    g.grid(alpha=.25)
    table(axes[1],["Preview field","Synthetic fixture"],[
        ["Local position",fmt(s["records"]["Owner A"]["local_ex_tents"])],
        ["Owner A anchor",fmt(s["records"]["Owner A"]["anchor"])],
        ["Owner B anchor",fmt(s["records"]["Owner B"]["anchor"])],
        ["Scale / sample","2 m/EX · tick 12 · valid 5 ticks"],
        ["Position precision",".5 m illustrative accuracy"],
        ["Local heading",f"{s['preview_local_heading']:.6f}° · provisional"],
        ["Confirm / disclose","NIL / NIL"]],[.42,.58])
    save(fig,2,folder)

    fig,(ax,)=canvas(3,"Pocketings and optional A–B–A Resounding",
        "Without Resounding, each owner's private Pocketings remain at that owner's Standing. Each outward furnishing requires its own authorization.",
        "ReceivedHailing · existing source/receiver checks · CR-155 bounded synthetic Storybooking",chart="Owner A / Owner B")
    table(ax,["Motion of evidence","Required source/authority","Return"],[
        ["No Resounding","Private owner-local Pocketings","Read-only owner-local Return"],
        ["A → B","A furnishing and specific eligible B receiver","B receives only the allowed source"],
        ["B → A","Separate B furnishing and eligible A receiver","A recovers the original source context"],
        ["No B authorization","No B provenance or location disclosed","A still has private Regarding"],
        ["Wrong or withdrawn receiver","Refuse future access","Previously observed copies remain external"]],[.28,.40,.32])
    save(fig,3,folder)

    fig,axes=canvas(4,"Seated CENTER and finite .04 incidence",
        "The NINTH Eye misses the finite Glass face; the Voicing reference points away. Bellows 0 reaches only a prospective extension at Glass.",
        "GroundwardUpstanding.plate/1 · CardThreshold c-voice/Bellows · CoBuilding Monitor and Glass",3)
    for ax,dim in zip(axes[:2],((2,1),(0,1)),strict=True):
        for key,path in e["rays"].items():
            col={"NINTH Eye":TEAL,"Independent Light":GOLD,"Voicing first leg":RED,"Bellows 0 sight":NAVY}[key]
            line(ax,path,dim,color=col,marker=".",label=key)
        for k,col in (("cb:glass",TEAL),("cb:monitor",NAVY)):
            box=d["stock"][k]
            i,j=dim
            ax.add_patch(Rectangle((box[i][0],box[j][0]),box[i][1]-box[i][0],box[j][1]-box[j][0],color=col,alpha=.17))
        grid(ax,dim);ax.legend(fontsize=7,loc="best")
    detail=axes[2]
    for i,(name,key,color) in enumerate((("Glass","cb:glass",TEAL),("Monitor","cb:monitor",NAVY))):
        lo,hi=d["stock"][key][2]
        detail.barh(i,hi-lo,left=lo,height=.28,color=color)
    detail.axvline(-1.035,color=GOLD,linestyle=":",label="Bellows end")
    detail.set(yticks=[0,1],yticklabels=["Glass","Monitor"],xlim=(-1.044,-.984),ylim=(-.42,1.54),
               xlabel="A Z (EX-TENTS)",title="Enlarged axial interval")
    detail.tick_params(axis="x",labelrotation=45,labelsize=7)
    detail.legend(fontsize=7,loc="upper right")
    save(fig,4,folder)

    fig,axes=canvas(5,"Sailcloth and Valve–Collar · ordered FOUR",
        "The four source Sailcloth purchases sign in both charts. Their ordered loop is a geometric reference. Mounted screen and actual Resounding stay NIL.",
        "CollarRegistration.sail_cloth/1 · ReceivedHailing.read/2 · inherited Workshop support and Valve scopes",2)
    for ax,chart,dims in zip(axes,"AB",((0,1),(0,2)),strict=True):
        pts=d["charts"][chart]["sailcloth"]["purchases"]
        line(ax,pts+pts[:1],dims,color=TEAL,marker="o")
        for k,pt in enumerate(pts,1):
            ax.annotate(f"P{k}",(pt[dims[0]],pt[dims[1]]),xytext=(4,5),textcoords="offset points",fontsize=9)
        grid(ax,dims,"equal");ax.set_title(f"Chart {chart} · authorized material source still required")
    save(fig,5,folder)

    fig,axes=canvas(6,"Bellows FOUR and the OUT comparison",
        "Bellows section 0, the default Pocketing FOUR, and the .50 OUT source comparison have distinct origins. Neither plane supplies the actual FIFTH.",
        "CardThreshold Bellows section 0 · FurnishingSurface ordinary proposal · OriginatingStanding OUT · RetainedFifth",2)
    for ax,dims in zip(axes,((0,1),(2,1)),strict=True):
        for points,label,col in ((e["bellows"][0]["ordered_corners_A"],"Bellows section 0",TEAL),
                (a["four"],"Default Pocketing FOUR",GOLD)):
            line(ax,points+points[:1],dims,color=col,marker=".",label=label)
        line(ax,a["pointing_out"],dims,color=RED,marker="o",label=".50 OUT source comparison")
        grid(ax,dims);ax.legend(fontsize=8)
    save(fig,6,folder)

    fig,axes=canvas(7,"JANUSITE profile · finite Footing and curvature",
        "Station 96 uses the shared ending/beginning coil address. The signed tangent, normal and binormal describe a measured source profile.",
        "LayeringZero.model/0 · snail:coil samples 0–144 · Footing: first and blocked · three-point curvature in EX-TENT⁻¹",2)
    layer={x["id"]:x for x in d["layer"]["pieces"]}
    coil=layer["snail:coil"]["paths"][0]
    g=axes[0]
    line(g,coil,(0,2),color=TEAL,label="145 native stations")
    c=e["curvature"]
    line(g,c["points_A"],(0,2),marker="o",color=RED,label="95/96/97")
    origin=coil[96]
    line(g,[origin,add(origin,scale(c["tangent_A"],.5))],(0,2),color=GOLD,label=".50 tangent sample")
    grid(g,(0,2),"equal");g.legend(fontsize=8)
    g=axes[1]
    for name,color in (("footing:first",TEAL),("footing:blocked",RED)):
        for face in layer[name]["faces"][::2]:
            line(g,face+face[:1],(0,1),color=color,alpha=.26,linewidth=.65)
    g.set_title("First (teal) and blocked (red)")
    grid(g,(0,1),"equal")
    save(fig,7,folder)

    fig,(ax,)=canvas(8,"ONE Diorama · Groundward through ordinary Return",
        "The seven existing ordered interfaces preserve physical, provenance and lawful-succession offices. Exact two-owner CR-154 Return remains read-only.",
        "AtRestConjoint motor_course · Gobbs exact-build two-owner Return · Tail B independent OAG follow-through")
    table(ax,["Relation","FROM","TOWARD","Fitted joint"],
          [[x["relation"],x["from"],x["toward"],"NIL"] for x in a["course"]["interfaces"]],
          [.21,.29,.38,.12])
    save(fig,8,folder)


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("native_json",type=Path)
    parser.add_argument("output",type=Path)
    args=parser.parse_args()
    d=json.loads(args.native_json.read_text())
    e=evidence(d)
    (args.output/"evidence.json").write_text(json.dumps(e,indent=2,ensure_ascii=False)+"\n")
    draw(d,e,args.output)
    print("8 Gagings. A/B reverse residual:", e["native_A_B_max_inverse"])
    print("Finite Glass near-plane parameters:",{k:v["cb:glass"][0]["parameter"] for k,v in e["planes"].items()})
    print("Source coil curvature around 96:",e["curvature"]["menger_curvature_per_ex_tent"],
          "and two-stride sensitivity:",e["curvature_stride2"]["menger_curvature_per_ex_tent"])


if __name__=="__main__":
    main()
