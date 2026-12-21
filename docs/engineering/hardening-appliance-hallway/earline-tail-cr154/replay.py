"""Recompute Tail B CR-154 angles and eight vector plates from exact hosted/native witnesses."""
import argparse
import json
from math import atan2, degrees, dist, hypot, pi, sqrt
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
matplotlib.rcParams.update({"font.family":"DejaVu Sans","svg.fonttype":"none","svg.hashsalt":"Earline CR-154"})
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle

BUILD = "d2e4bf4334f8ccfe37e24fb7ff2422c680fa65b4"
SEAL = "d2648068f3155675586c791e994a4cff24d8177a"
EPS = 1e-12
X, Y, Z = (1,0,0), (0,1,0), (0,0,1)
NORTH = (0,0,-1)
BLUE, TEAL, RED, PURPLE, INK = "#236392","#007b68","#ac4437","#785398","#18374b"

def add(a, b):
    return tuple(x+y for x,y in zip(a,b,strict=True))

def sub(a, b):
    return tuple(x-y for x,y in zip(a,b,strict=True))

def negative(a):
    return tuple(-x for x in a)

def dot(a, b):
    return sum(x*y for x,y in zip(a,b,strict=True))

def cross(a, b):
    return (a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0])

def q(v):
    x,y,z=v
    return x,z,-y

def qi(v):
    x,y,z=v
    return x,-z,y

def pb(point):
    return add(q(point),(3,5.02,.40))

def pa(point):
    return qi(sub(point,(3,5.02,.40)))

def mod(angle):
    a=angle%360
    return 0 if abs(a-360)<EPS or abs(a)<EPS else a

def measure(v, x, up, z):
    east,height,south=dot(v,x),dot(v,up),dot(v,z)
    radius=hypot(east,south)
    return {
        "local_components":(east,height,south),
        "horizontal_extent":radius,
        "azimuth":mod(degrees(atan2(south,east))) if radius>EPS else None,
        "compass":mod(degrees(atan2(east,-south))) if radius>EPS else None,
        "elevation":degrees(atan2(height,radius)) if radius>EPS or abs(height)>EPS else None,
    }

def signed(from_v, to_v, axis):
    return degrees(atan2(dot(cross(from_v,to_v),axis),dot(from_v,to_v)))

def examine(name, direction, source, endpoints=None):
    va=measure(direction,X,Y,Z)
    vb=measure(q(direction),q(X),q(Y),q(Z))
    ra=measure(negative(direction),X,Y,Z)
    rb=measure(q(negative(direction)),q(X),q(Y),q(Z))
    assert va==vb and ra==rb
    assert dist(qi(q(direction)),direction)<EPS
    if endpoints:
        assert all(dist(pa(pb(pt)),pt)<EPS for pt in endpoints)
        assert dist(sub(pb(endpoints[1]),pb(endpoints[0])),q(direction))<EPS
    if va["azimuth"] is not None:
        assert abs(mod(va["azimuth"]+90)-va["compass"])<EPS
        assert abs(mod(va["azimuth"]+180)-ra["azimuth"])<EPS
    else:
        assert ra["azimuth"] is None and va["compass"] is None
    if va["elevation"] is not None:
        assert abs(va["elevation"]+ra["elevation"])<EPS
    normal_axis=q(Y)
    handed= signed(X,direction,Y) if va["azimuth"] is not None else None
    if handed is not None:
        assert abs(handed-signed(q(X),q(direction),normal_axis))<EPS
    return {"name":name,"source":source,"A":direction,"B":q(direction),
        "forward_A":va,"forward_B":vb,"reverse_A":ra,"reverse_B":rb,
        "signed_from_positive_bar_about_up":handed,
        "endpoints_A":endpoints,"endpoints_B":list(map(pb,endpoints)) if endpoints else None,
        "mounted_alignment":None}

def from_pair(name, endpoints, source):
    return examine(name,sub(endpoints[1],endpoints[0]),source,endpoints)

def audit(native, browser):
    assert cross(q(X),q(Y))==q(Z)
    assert dist(native["native_rotation_control"]["rotated_x"],NORTH)<EPS
    assert native["native_rotation_control"]["right_hand_angle"]==90
    vectors={key:examine(key,v,"Transported plan compass control") for key,v in
        {"E":X,"N":NORTH,"S":Z,"W":negative(X),"UP":Y,"DOWN":negative(Y),"ZERO":(0,0,0)}.items()}
    for key, angles in {"E":(0,90),"N":(270,0),"S":(90,180),"W":(180,270),"UP":(None,None)}.items():
        assert (vectors[key]["forward_A"]["azimuth"],vectors[key]["forward_A"]["compass"])==angles
    rows=[from_pair(r["office"],r["points"],r["source"]) for r in native["joins"]]
    bar=native["bar"]["bar"]
    rows += [from_pair("Positive transverse Bar",bar["endpoints"],bar["source"]),
        from_pair("OAG FOUR return section",native["gauge"]["section"],native["gauge"]["source"]),
        from_pair("Prepared /01 Road chord",[native["road"]["path"][0],native["road"]["path"][-1]],native["road"]["source"]),
        examine("Historical U13 fixed Bearing",Z,"ProjectioningLawU13 native historical chart"),
        examine("N18 toward U13 (signed source ray)",(-3,3,0),"Steeling.model/1 · CR-151 U13 locking comparison")]
    assert abs(dist(*bar["endpoints"])-2.4)<EPS
    assert native["bar"]["limit"]==5 and bar["what_for"]["mounting"] is None
    assert rows[0]["forward_A"]["azimuth"]==270
    wrong_globals=measure(q(Y),X,Y,Z)
    assert wrong_globals["azimuth"]==270 and vectors["UP"]["forward_B"]["azimuth"] is None
    point_as_vector_error=dist(pb(X),q(X))
    assert point_as_vector_error>5
    assert all(rows[i]["forward_A"]["azimuth"] is None for i in [1,2,3])
    assert rows[-1]["signed_from_positive_bar_about_up"]==180
    assert rows[-1]["forward_A"]["elevation"]==45
    locking_comparison = signed(X, rows[-1]["A"], Z)
    assert locking_comparison==135
    transverse=native["bar_transverse"]
    expected=transverse["0"]["inverse"]
    max_inverse=max(dist(v,w) for row in transverse.values() for v,w in zip(row["inverse"],expected,strict=True))
    assert max_inverse<EPS and transverse["1"]["fold"]==9 and transverse["-1"]["fold"]==-9
    native_road=native["road"]
    assert native_road["addresses"][12:14]==["inscription-letter-13","inscription-letter-14"]
    assert native["road_relation"]["continuity"]["sameFrame"] is True
    letters=[row["text"].replace(" ","") for row in native["inscriptions"]]
    assert [len(x) for x in letters]==[25,25,26]
    assert letters[0][12]== "U" and letters[1][12]=="N" and letters[2][12:14]=="NE"
    assert letters[2][16]=="U" and native["inscriptions"][2]["text"][19]=="U"
    assert all(row["geometry"] is None for row in native["inscriptions"])
    assert len(browser)==2
    for session in browser:
        assert session["turn"]==0 and session["exact_conjoint_return"] and session["exact_folder_return"]
        assert session["post_reload_ordinary_state"] and not session["page_errors"]
        for capture in session["conjoint"]:
            packet=capture["seam"]
            assert len(packet["plates"])==16 and packet["mounted"] is None
            assert packet["plates"][2]["evidence"]["square"]["actual_support"] is None
            assert packet["plates"][9]["evidence"]["mounted_passage"] is None
        assert all(item["reading"]["inscription_binding"] is None for item in session["oag"]["reads"])
    ab=next(c["seam"] for session in browser for c in session["conjoint"] if c["chart"]=="A")
    ba=next(c["seam"] for session in browser for c in session["conjoint"] if c["chart"]=="B")
    fa=ab["plates"][2]["evidence"]
    fb=ba["plates"][2]["evidence"]
    assert dist(q(fa["square"]["forward"]),fb["square"]["forward"])<EPS
    assert all(dist(pb(a),b)<EPS for a,b in zip(fa["square"]["corners"],fb["square"]["corners"],strict=True))
    narrow,wide=ab["plates"][6]["evidence"]["cubes"]
    assert narrow["edge"]==.04 and wide["edge"]==.08
    monitor=(-.01,.01); glass=tuple(narrow["depth"]["glass"])
    gap=monitor[0]-glass[1]
    midpoint=(monitor[0]+glass[1])/2
    centered_overlap=max(0,min(midpoint+.02,monitor[1])-max(midpoint-.02,monitor[0]))
    # The Glass center substitution is separately tested; it is not the midpoint of the open slit.
    glass_center=sum(glass)/2
    wrong_overlap=max(0,min(glass_center+.02,monitor[1])-max(glass_center-.02,monitor[0]))
    assert abs(gap-.015)<EPS and abs(wrong_overlap-.0005)<EPS
    baseline=fa["grounded_here"]["origin"]
    alternatives=[]
    for name,edge,offset in [
        ("Bill XXVI",.80,(0,0,-.052)),
        ("Gobbs native",3/sqrt(2),(0,0,1)),
        ("Tail B earlier",.50,(.25,1,-.25)),
        ("XXV zero-margin",3/sqrt(2),(0,0,2-1.5/sqrt(2))),
    ]:
        c=add(baseline,offset)
        pts=[add(c,(i*edge/2,0,-j*edge/2)) for i,j in [(-1,-1),(1,-1),(1,1),(-1,1)]]
        margin=min(2-max(abs(x-baseline[0]),abs(z-baseline[2])) for x,_,z in pts)
        circle_margin=1.5-max(hypot(x-baseline[0],z-baseline[2]) for x,_,z in pts)
        alternatives.append({"name":name,"edge":edge,"offset_A":offset,"offset_B":q(offset),
                             "fixed_landinging_circle_plan_margin":circle_margin,
                             "reverse_B":negative(q(offset)),"center_A":c,"corners_A":pts,
                             "parent_grounded_here_plan_margin":margin,"elected":None})
    assert abs(alternatives[0]["parent_grounded_here_plan_margin"]-1.548)<EPS
    assert abs(alternatives[1]["parent_grounded_here_plan_margin"]+.0606601717798212)<EPS
    assert abs(alternatives[1]["fixed_landinging_circle_plan_margin"]+.8176109129472855)<1e-9
    assert abs(alternatives[-1]["parent_grounded_here_plan_margin"])<EPS
    return {
       "executable":BUILD,"warrant":SEAL,"proper_basis_B":(q(X),q(Y),q(Z)),
       "cardinal_controls":vectors,
       "wrong_frame_controls":{"raw_B_XZ_reports_UP_as_270":wrong_globals,
                               "point_map_used_on_direction_error_extent":point_as_vector_error},
       "directions":rows,
       "bar_inverse_residual":max_inverse,
       "N18_U13_separate_XY_locking_comparison":locking_comparison,
       "road_segments":[from_pair("Prepared Road leg "+str(i+1),[x,y],native_road["source"])
           for i,(x,y) in enumerate(zip(native_road["path"],native_road["path"][1:]))],
       "seam":{"monitor":monitor,"glass":glass,"open_depth":gap,"deficit_for_full_04":.04-gap,
               "deficit_for_08":.08-gap,"wrong_glass_center_monitor_overlap":wrong_overlap,
               "mid_slit_monitor_overlap":centered_overlap,
               "full_cube":narrow["depth"],"sensitivity_cube":wide["depth"],"mounted_clearance":None,
               "first_installed_contact":None},
       "folder_comparators":alternatives,
       "native_folder_A":fa,"native_folder_B":fb,
       "road_e14_binding":None,"mounted_bar_alignment":None,
       "native":native,
       "ordinary":[{"owner":o["synthetic_owner"],"input":o["input"],"viewport":o["viewport"],
                    "source_paths":[o["folder_path"],o["comparison_path"]],
                    "preview_sources":o["preview_sources"],"turn":o["turn"],
                    "exact_intermediate_chart_view":o["exact_intermediate_chart_view"],
                    "exact_conjoint_return":o["exact_conjoint_return"],
                    "exact_folder_return":o["exact_folder_return"],
                    "reload_state":o["post_reload_ordinary_state"],
                    "oag":o["oag"],
                    "conjoint":[{"chart":c["chart"],"view":c["view"],"titles":[p["title"] for p in c["seam"]["plates"]],
                                  "frame_inverse":c["seam"]["plates"][2]["evidence"]["square"]["inverse_residual"]}
                                for c in o["conjoint"]]} for o in browser]
    }

def decimal(x):
    return "undefined" if x is None else f"{x:.6f}".rstrip("0").rstrip(".")

def vector(v):
    return "(" + ", ".join(decimal(0 if abs(x)<EPS else x) for x in v) + ")"

def page(letter,title,description,columns=2):
    fig,axes=plt.subplots(1,columns,figsize=(12.4,6.1),squeeze=False)
    fig.subplots_adjust(left=.102,right=.966,top=.77,bottom=.20,wspace=.34)
    fig.text(.047,.913,f"VIEW {letter}   {title}",fontsize=19,weight="bold",color=INK)
    fig.text(.047,.857,description,fontsize=9.5,color="#547080")
    return fig,list(axes[0])

def finish(fig,out,letter,sources,standing):
    fig.text(.047,.085,sources,fontsize=8.2,color=INK)
    fig.text(.047,.054,f"{BUILD}  ·  Gobbs seal {SEAL[:12]}  ·  {standing}",fontsize=8,color="#547080")
    path=out/f"view-{letter.lower()}.svg"
    fig.savefig(path,metadata={"Date":None})
    plt.close(fig)
    path.write_text("\n".join(line.rstrip() for line in path.read_text().splitlines())+"\n")

def textual(ax,rows):
    ax.axis("off")
    for i,line in enumerate(rows):
        ax.text(.01,.95-i*.86/max(1,len(rows)),line,color=INK,fontsize=9.4,va="top",transform=ax.transAxes)

def table(ax,headers,rows,widths):
    ax.axis("off")
    t=ax.table(cellText=rows,colLabels=headers,colWidths=widths,cellLoc="left",loc="center")
    t.auto_set_font_size(False);t.set_fontsize(9);t.scale(1,1.74)
    for (r,_),cell in t.get_celld().items():
        cell.set_edgecolor("#d7e2e8");cell.set_facecolor("#dceaf2" if r==0 else "#f7f9fb" if r%2 else "white")
        cell.set_text_props(color=INK,weight="bold" if r==0 else "normal")

def draw(ax,points,i,j,**style):
    ax.plot([pt[i] for pt in points],[pt[j] for pt in points],**style)

def label(ax,x,y,value,color=INK,offset=(5,6)):
    ax.scatter(x,y,s=32,color=color,zorder=5)
    ax.annotate(value,(x,y),xytext=offset,textcoords="offset points",color=INK,fontsize=8)

def figures(out,d):
    n=d["native"]; directions=d["directions"]
    fig,ax=page("A","Three Centerings","Ordered letters, with the two final words EVERY ONE preserved in the authored source.",1)
    table(ax[0],["Authored text","Left","Center","Right","World binding"],
       [[row["text"],row["centering"][0],row["centering"][1] or "N│E boundary",
         row["centering"][2],"NIL"] for row in n["inscriptions"]],[.34,.17,.16,.17,.16])
    ax[0].text(.02,.10,"FOUR: E is letter 14. The added U is letter 17, full-text grapheme 20. The historical U13 and its fixed Bearing remain distinct.",transform=ax[0].transAxes,color=INK,fontsize=9)
    finish(fig,out,"A","Source · SeventhReference.inscription_ancestry/0 and inscription_references/0","authored lexical study")

    fig,ax=page("B","Transported OAG plan","Chart B · transported east axis +X and preview north −Y. The origin is the seated Eye.")
    plot=ax[0]
    circle=plt.Circle((0,0),1,fill=False,color="#b5c6d0");plot.add_patch(circle)
    labels=[("+X  E  0° / 90°",1,0,(3,4)),("−Y  N  270° / 0°",0,1,(-50,9)),
            ("+Y  S  90° / 180°",0,-1,(-45,-13)),("−X  W  180° / 270°",-1,0,(-101,4))]
    for name,x,y,off in labels:
        plot.annotate("",(x,y),(0,0),arrowprops={"color":BLUE,"arrowstyle":"->","lw":1.5})
        label(plot,x,y,name,BLUE,off)
    plot.set(xlim=(-1.48,1.50),ylim=(-1.27,1.29),aspect="equal");plot.axis("off")
    textual(ax[1],[f"Seated Eye B {vector(pb(n['gaze']['eye']['from']))}",
        "Each direction label gives native plan / preview bearing.",
        "Preview convention = (native + 90°) modulo 360°.",
        "Right-hand +90° about local up brings east toward preview north.",
        "UP has no azimuth. Raw global B X/Z falsely reports 270°.",
        "Applying the translated point map to a vector is refused.",
        "The preview N/E axes carry no geographic election."])
    finish(fig,out,"B","Sources · CardRelationings.chart / Bearingings / NinthPerch seated Eye","proper transported basis")

    fig,ax=page("C","XT and YT alongside the transverse Bar","B-first signed source returns. All angles use the transported plan basis.",1)
    indices=[0,1,2,3,6,7,9,10]
    table(ax[0],["Directed reference","B vector","Native azimuth","N/E preview","Elevation","Reverse preview"],
        [[directions[i]["name"].replace(" (signed source ray)",""),vector(directions[i]["B"]),
          decimal(directions[i]["forward_B"]["azimuth"]),decimal(directions[i]["forward_B"]["compass"]),
          decimal(directions[i]["forward_B"]["elevation"]),decimal(directions[i]["reverse_B"]["compass"])]
        for i in indices],[.29,.22,.13,.12,.10,.14])
    ax[0].text(.0,.035,"N18→U13: 135° in the separate signed XY Locking comparison. Actual Locking remains held.",transform=ax[0].transAxes,fontsize=9,color=INK)
    finish(fig,out,"C","Sources · Computatorium joins, ResoundingReadiness Bar, Gauge section, U13 and N18 comparison","degrees; all physical alignments held")

    fig,ax=page("D","Prepared Road and the unbound E address","Chart B plan of the exact /01 Road source. The E of the FOUR inscription retains its lexical address.")
    road_b=list(map(pb,n["road"]["path"]))
    draw(ax[0],road_b,0,1,color=BLUE,marker="o")
    draw(ax[0],[road_b[0],road_b[-1]],0,1,color=TEAL,linestyle="--")
    label(ax[0],road_b[0][0],road_b[0][1],"FROM source frame",BLUE)
    label(ax[0],road_b[-1][0],road_b[-1][1],"TOWARD /01 receiver",TEAL,(-110,8))
    ax[0].set(xlabel="Bx (EX-TENTS)",ylabel="By (EX-TENTS)",aspect="equal")
    ax[0].grid(alpha=.25)
    route=n["road"]
    textual(ax[1],[f"Developed {route['developed']:.6f}; chord {route['chord']:.6f} EX-TENTS.",
        f"Current prepared interval 0…{route['interval'][1]:.6f}.",
        "Native J05/J06 disclose a coincident shared frame.",
        "FOUR E14↔Road tangent/Archway/Vanishing Point: NIL.",
        "A retained Tunnel receipt is absent at TURN 0.",
        "The dotted chord is a source control with exact reverse."])
    finish(fig,out,"D","Sources · FurnishingSurface.road_registration / RoadRelationings J05→J06 / TunnelingReference","prepared /01, no acquired Tunnel")

    fig,ax=page("E","Opposed finite SEAM directions","Equal-scale local Z(A) / Y(B) offsets from Monitor CENTER. Bars are stock-depth controls.")
    bands=[("Glass",d["seam"]["glass"],TEAL),("Monitor",d["seam"]["monitor"],BLUE),
            ("full .04",(-.02,.02),PURPLE),("±.04",(-.04,.04),RED)]
    for i,(name,(lo,hi),color) in enumerate(bands):
        ax[0].barh(i,hi-lo,left=lo,height=.49,color=color,alpha=.72)
        ax[0].text(lo,i+.29,f"{lo:+.3f} … {hi:+.3f}",fontsize=8,color=INK)
    ax[0].set(yticks=range(4),yticklabels=[name for name,_,_ in bands],xlabel="Signed normal position (EX-TENTS)",ylim=(-.4,3.6),xlim=(-.05,.05))
    ax[0].axvline(0,color=INK,lw=1);ax[0].grid(axis="x",alpha=.25)
    textual(ax[1],["Glass and Monitor open axial separation: .015.",
        ".04 exceeds it by .025; .08 exceeds it by .065.",
        "Glass-center ±.02 substitution overlaps Monitor by .0005.",
        "Existing cube disclosure: .005 nearest gap for full .04.",
        "Sensitivity cube: .009 Glass overlap.",
        "Opposed directions invert normally. A mounted sweep is NIL."])
    finish(fig,out,"E","Sources · native CR-153 Plates 06–10, CoBuilding Monitor/Glass and MaterialRibbon","signed interval controls, not installed stock movement")

    fig,ax=page("F","EIGHT and three Folder representations","Chart A plan. Grounded-HERE remains fixed; shown outlines omit vertical displacement.")
    plot=ax[0]
    ground=d["native_folder_A"]["grounded_here"]["boundary"]
    draw(plot,ground+[ground[0]],0,2,color=BLUE,label="Grounded-HERE")
    for case,col in zip(d["folder_comparators"][:3],[PURPLE,RED,TEAL]):
        pts=case["corners_A"];draw(plot,pts+[pts[0]],0,2,color=col,label=case["name"])
    plot.set(xlabel="Ax (EX-TENTS)",ylabel="Az (EX-TENTS)",aspect="equal")
    plot.legend(loc="lower left",fontsize=8);plot.grid(alpha=.25)
    folder_lines=[]
    for item in d["folder_comparators"]:
        folder_lines += [f"{item['name']} · edge {decimal(item['edge'])} · margin {decimal(item['parent_grounded_here_plan_margin'])}",
                         f"Signed B offset {vector(item['offset_B'])}"]
    folder_lines += ["World point, mounted PIN and loaded support: NIL."]
    textual(ax[1],folder_lines)
    finish(fig,out,"F","Sources · CR-153 XXVI, XXV and Tail B comparators / ordinary native plate 03","all three preview alternatives unelected")

    fig,ax=page("G","Reverse to the originating Square","Chart B reciprocal source course. The points and vectors transport differently.")
    origin=tuple(d["native_folder_B"]["grounded_here"]["origin"])
    displacement=d["native_folder_B"]["square"]["forward"]
    opposite=add(origin,displacement)
    for from_pt,to_pt,col,rad in [(origin,opposite,TEAL,.17),(opposite,origin,BLUE,.17)]:
        ax[0].annotate("",(to_pt[0],to_pt[1]),(from_pt[0],from_pt[1]),
                       arrowprops={"arrowstyle":"->","color":col,"lw":2.3,"connectionstyle":f"arc3,rad={rad}"})
    label(ax[0],origin[0],origin[1],"Grounded-HERE",BLUE)
    label(ax[0],opposite[0],opposite[1],"Native PRETEND preview",TEAL)
    ax[0].set(xlim=(5.4,7.15),ylim=(1.75,3.4),xlabel="Bx (EX-TENTS)",ylabel="By (EX-TENTS)",aspect="equal")
    ax[0].grid(alpha=.25)
    textual(ax[1],[f"Native Folder displacement {vector(displacement)}.",
        f"Reciprocal {vector(negative(displacement))}.",
        f"Ground reference restored {vector(origin)}.",
        "Transport an endpoint with translation; transport a vector by Q only.",
        "UP changes from A +Y to B −Z.",
        "The ordinary camera and Eye/Light keep separate identities."])
    finish(fig,out,"G","Sources · native Folder preview / CardRelationings point and vector transport","exact preview inverse; no Folder acquisition")

    fig,ax=page("H","Ordinary NINTH Storybook","Two authenticated synthetic owners. Native CR-153 sixteen plates and the existing gauge marks on the exact build.",1)
    table(ax[0],["Input","Chart course","Native plates","Intermediate view","Closing Return","Reload"],
        [[o["input"]+" "+str(o["viewport"][0])+"×"+str(o["viewport"][1]),
          "→".join(c["chart"] for c in o["conjoint"]),
          str(len(o["conjoint"][0]["titles"])),
          "Exact" if o["exact_intermediate_chart_view"] else "Changed viewpoint",
          "Exact" if o["exact_conjoint_return"] else "Adverse",
          "TURN "+str(o["turn"])+" · same standing"] for o in d["ordinary"]],[.18,.13,.12,.21,.15,.21])
    ax[0].text(.02,.12,"Existing OAG reference: Finished Table center → Table support 1; the read retains its signed source and NIL inscription binding.",transform=ax[0].transAxes,color=INK,fontsize=9)
    finish(fig,out,"H","Sources · ordinary Groundward preview / conjoint native plate array / OAG Table-reference read","read-only scope; prior adverse B pivot remains separately recorded")

def compact_browser(browser):
    kept=[]
    for owner in browser:
        item={key: value for key,value in owner.items() if key!="conjoint"}
        item["conjoint"]=[]
        for row in owner["conjoint"]:
            seam=dict(row["seam"])
            seam["plates"]=[
                plate if plate["id"] in (3,7,10) else {"id":plate["id"],"title":plate["title"]}
                for plate in seam["plates"]
            ]
            item["conjoint"].append({"chart":row["chart"],"view":row["view"],"seam":seam})
        kept.append(item)
    return kept

def main():
    args=argparse.ArgumentParser(description=__doc__)
    args.add_argument("output",type=Path)
    args.add_argument("--native", type=Path)
    args.add_argument("--connected", type=Path)
    args.add_argument("--from-evidence",type=Path)
    p=args.parse_args()
    if p.from_evidence and not (p.native or p.connected):
        prior=json.loads(p.from_evidence.read_text())
        native, browser=prior["native"],prior["ordinary_replay_input"]
    elif p.native and p.connected and not p.from_evidence:
        native=json.loads(p.native.read_text())
        browser=compact_browser(json.loads(p.connected.read_text()))
    else:
        args.error("give --from-evidence, or both --native and --connected")
    p.output.mkdir(exist_ok=True,parents=True)
    data=audit(native,browser)
    data["ordinary_replay_input"]=browser
    (p.output/"evidence.json").write_text(json.dumps(data,indent=2)+"\n")
    figures(p.output,data)

if __name__=="__main__":
    main()
