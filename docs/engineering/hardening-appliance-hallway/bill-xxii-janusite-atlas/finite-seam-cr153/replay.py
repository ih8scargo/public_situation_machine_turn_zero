"""Replay signed CR-153 source geometry and generate sixteen standalone SVG plates."""

import argparse
import json
import math
from pathlib import Path
import subprocess
from textwrap import fill

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle
from mpl_toolkits.mplot3d.art3d import Poly3DCollection

EX = "9b7170b6cc41c8ed5ad9fc806d3352399142d725"
SEAL = "793100bcba26f962598dd8b1a8278322201918d9"
FILING = "priv/grounding/eighteenth/configurationings.json"
WORLD = "docs/architecture/inspectioning/machine-atlas/source-world.json"
GREEN, TEAL, GOLD, RED, NAVY, PALE = "#307158", "#157989", "#a76913", "#af403b", "#172e48", "#e8eef2"
EPSILON = 1e-11


def read_git(path):
    return json.loads(subprocess.check_output(["git", "show", f"{EX}:{path}"]))


def chart_b(point):
    x, y, z = point
    return (x + 3, z + 5.02, .40 - y)


def return_a(point):
    x, y, z = point
    return (x - 3, .40 - z, y - 5.02)


def vector_b(vector):
    x, y, z = vector
    return (x, z, -y)


def sub(a, b):
    return tuple(x - y for x, y in zip(a, b, strict=True))


def dot(a, b):
    return math.fsum(x * y for x, y in zip(a, b, strict=True))


def cross(a, b):
    x, y, z = a
    u, v, w = b
    return (y*w - z*v, z*u - x*w, x*v - y*u)


def bounds(vertices):
    return [(min(axis), max(axis)) for axis in zip(*vertices)]


def close(a, b):
    assert math.dist(a, b) < EPSILON, (a, b)


def fmt(values):
    return "(" + ", ".join(f"{0 if abs(x) < 1e-10 else x:.8g}" for x in values) + ")"


def folder_square(ground, rp, width):
    center = (rp[0], ground[1], rp[2])
    d = sub(center, ground)
    u, v, n = (1, 0, 0), (0, 0, -1), (0, 1, 0)
    h = width / 2
    local = [(-h, -h), (h, -h), (h, h), (-h, h)]
    corners = [(center[0] + a, center[1], center[2] - b) for a, b in local]
    assert cross(u, v) == n
    bx = [chart_b(x) for x in corners]
    residual = max(math.dist(x, return_a(y)) for x, y in zip(corners, bx, strict=True))
    return {
        "status": "PRETEND comparison, dimensional and binding election pending",
        "center_A": center, "center_B": chart_b(center), "offset_A": d,
        "offset_B": vector_b(d), "reverse_offset_A": sub(ground, center),
        "reverse_offset_B": vector_b(sub(ground, center)),
        "basis_A": [u, v, n], "basis_B": [vector_b(axis) for axis in (u, v, n)],
        "edge": width, "corners_A": corners, "corners_B": bx, "residual": residual,
        "nearest_ground_edge": 2 - h - max(abs(dot(d, axis)) for axis in (u, v)),
        "folder_binding": None, "physical_pin": None,
    }


def cube(center, edge):
    h = edge / 2
    offsets = [(-h,-h,-h), (h,-h,-h), (h,h,-h), (-h,h,-h),
               (-h,-h,h), (h,-h,h), (h,h,h), (-h,h,h)]
    vertices = [tuple(x+y for x,y in zip(center, d, strict=True)) for d in offsets]
    orders = [(0,3,2,1), (4,5,6,7), (0,4,7,3), (1,2,6,5), (0,1,5,4), (3,7,6,2)]
    names = ("entry −Z", "exit +Z", "lateral −X", "lateral +X", "lateral −Y", "lateral +Y")
    normals = [(0,0,-1), (0,0,1), (-1,0,0), (1,0,0), (0,-1,0), (0,1,0)]
    edges = set()
    for indices, normal in zip(orders, normals, strict=True):
        a,b,c,d = (offsets[i] for i in indices)
        close(cross(sub(b,a), sub(c,b)), [n*edge**2 for n in normal])
        edges.update(tuple(sorted((i,j))) for i,j in zip(indices, indices[1:]+indices[:1]))
    assert len(edges) == 12 and all(math.isclose(math.dist(offsets[i], offsets[j]), edge) for i,j in edges)
    return {"edge": edge, "half": h, "area": edge**2, "volume": edge**3, "vertices_A": vertices,
            "vertices_B": [chart_b(p) for p in vertices], "offset_vertices": offsets,
            "faces": [{"name": name, "indices": ids, "normal_A": n, "normal_B": vector_b(n)}
                      for name,ids,n in zip(names,orders,normals,strict=True)], "edge_indices": sorted(edges),
            "positive_bearing_incidence": [dot(n, (0,0,1)) for n in normals]}


def intervals(a, b):
    return max(0, max(a[0], b[0]) - min(a[1], b[1])), max(0, min(a[1], b[1]) - max(a[0], b[0]))


def stock_intersections(segment, stock):
    origin, toward = segment
    direction = sub(toward, origin)
    readings = {}
    for source in ("cb:glass", "cb:monitor"):
        bound = stock[source]
        entries = []
        for z in bound[2]:
            t = (z - origin[2]) / direction[2]
            p = tuple(a + t*d for a, d in zip(origin, direction, strict=True))
            in_face = all(lo - EPSILON <= value <= hi + EPSILON for value, (lo, hi) in zip(p[:2], bound[:2]))
            margin = min(min(value-lo, hi-value) for value, (lo, hi) in zip(p[:2], bound[:2]))
            entries.append({"parameter": t, "point_A": p, "point_B": chart_b(p), "inside_face": in_face,
                            "signed_edge_margin": margin, "return_parameter": 1-t})
        readings[source] = entries
    return readings


def verify(payload, filed):
    a,b = (payload["charts"][side] for side in "AB")
    faces = a["faces"]
    assert len(faces) == len(b["faces"]) == 4
    assert len(a["motor_course"]["interfaces"]) == len(b["motor_course"]["interfaces"]) == 7
    for item in (a,b):
        assert all(r["fitted_joint"] is None for r in item["motor_course"]["interfaces"])
        assert all(f["mounted_receiver"] is None and len(f["candidates"]) == 4 and
                   all(c["resolutioning"] is None for c in f["candidates"]) for f in item["faces"])
        assert item["atlas"]["computers"]["real_real"]["point"] is None
        assert item["u13"]["mounting"]["actual_return"]["finite_line"] is None
    residuals = []
    def check(points_a, points_b):
        for x,y in zip(points_a, points_b, strict=True):
            close(chart_b(x), y)
            close(return_a(y), x)
            residuals.append(math.dist(return_a(y), x))

    for f,g in zip(faces,b["faces"],strict=True):
        assert f["id"] == g["id"]
        check(f["boundary"], g["boundary"])
        assert [c["boundary_index"] for c in f["candidates"]] == [1,2,3,4]
        for u,v in zip(f["basis"],g["basis"],strict=True):
            close(vector_b(u),v)
    paths_a = {p["id"]:p for p in a["atlas"]["paths"]}
    paths_b = {p["id"]:p for p in b["atlas"]["paths"]}
    for k,p in paths_a.items():
        check(p["points"], paths_b[k]["points"])
    stock = {k:bounds(v["geometry"]["vertices"]) for k,v in payload["stock"].items() if v}
    mon, glass = stock["cb:monitor"], stock["cb:glass"]
    center = tuple(sum(i)/2 for i in mon)
    close(center, (3,2.4,-1))
    assert math.isclose(mon[2][1]-mon[2][0], .02) and math.isclose(glass[2][1]-glass[2][0], .009)
    assert math.isclose(stock["cb:table"][1][1]-stock["cb:table"][1][0], .04)
    close(a["cushion_support"]["support_edge_margins"], (.113201312927,-.023194739539,-.027539882582))
    rp,pp = (filed[k]["point"] for k in ("rp-computer","pp-computer"))
    for k,f in zip(("real_pretend","pretend_pretend"), (rp,pp), strict=True):
        close(a["atlas"]["computers"][k]["point"]["signed"], f)
        check([f],[b["atlas"]["computers"][k]["point"]["signed"]])
    rp_bounds, pp_bounds = (bounds([p for line in filed[k]["paths"] for p in line])
                            for k in ("rp-computer","pp-computer"))
    width = min(rp_bounds[j][1]-rp_bounds[j][0] for j in (0,2))
    assert math.isclose(width,.8) and all(math.isclose(pp_bounds[j][1]-pp_bounds[j][0],3) for j in (0,2))
    assert faces[0]["id"] == "grounded-HERE"
    square = folder_square(faces[0]["origin"], rp, width)
    assert math.isclose(square["nearest_ground_edge"], 1.548)
    check(square["corners_A"], square["corners_B"])
    pocket = a["atlas"]["receiving"]["corners"]
    pocket_size = (math.dist(pocket[0],pocket[1]), math.dist(pocket[0],pocket[3]))
    close(pocket_size, (.30,.20))
    cubes = [cube(center,e) for e in (.04,.08)]
    for c in cubes:
        check(c["vertices_A"], c["vertices_B"])
        depth = (center[2]-c["half"],center[2]+c["half"])
        c["z_interval_A"] = depth
        c["glass_gap_and_overlap"] = intervals(depth, glass[2])
        c["monitor_gap_and_overlap"] = intervals(depth, mon[2])
    close(cubes[0]["glass_gap_and_overlap"],(.005,0))
    close(cubes[1]["glass_gap_and_overlap"],(0,.009))
    for c in cubes:
        close(c["monitor_gap_and_overlap"],(0,.020))
    seam_gaps = [a["u13"]["center"][0]-max(p[0] for p in f["boundary"]) for f in faces]
    assert seam_gaps == [10,10,10,7]
    optical = {k:stock_intersections(paths_a[k]["points"], stock) for k in ("eye","light")}
    central = stock_intersections([(3,2.4,-1.075),(3,2.4,-.96)], stock)
    assert all(not hit["inside_face"] for source in optical.values() for hits in source.values() for hit in hits)
    assert central["cb:glass"][0]["parameter"] < central["cb:monitor"][0]["parameter"]
    ring_model = payload["stock"]["cb:yt-pipe"]
    ring_center = (3,3.6,-3)
    assert all(math.isclose(math.dist(p,ring_center),1.3) for p in ring_model["points"])
    assert math.isclose(ring_model["geometry"]["outer_radius"],.055)
    assert math.isclose(ring_model["geometry"]["inner_radius"],.035)
    return {
        "native_optical_stock_planes": optical, "detached_center_probe": central,
        "native_YT_distinct_ring": {"center_A":ring_center,"offset_from_Monitor_A":sub(ring_center,center),
                                    "centerline_radius":1.30,"outer_radius":.055,"inner_radius":.035},
        "build": EX, "seal": SEAL, "center_A": center, "center_B": chart_b(center), "stock_bounds_A": stock,
        "rp_point_A": rp, "pp_point_A": pp, "computer_bounds_A": [rp_bounds,pp_bounds],
        "rp_to_pp_A": sub(pp,rp), "rp_to_pp_B": vector_b(sub(pp,rp)),
        "folder_square": square, "pocket_comparator_size": pocket_size, "cubes": cubes,
        "cab_historical_interval_A": [-1.075,-1.035], "cab_to_glass_gap": intervals((-1.075,-1.035),glass[2])[0],
        "same_axis_004_section_in_004_opening_margin": 0, "actual_ring_section": None,
        "actual_ribbon_passage": None, "actual_finite_line": None, "same_occurrence_binding": None,
        "native_reverse_residual_upper_bound": max(residuals), "historical_U13_X_minimum_gaps": seam_gaps,
        "cushion_support_margins": a["cushion_support"]["support_edge_margins"],
        "source_ids": {"filing": FILING, "world": WORLD, "ground": "AtRestOutreading.face_references/2#/grounded-HERE",
                       "stock": "Workshop.CoBuilding.model/1", "receiving": "GroundwardUpstanding.plate/1#/receiving",
                       "Motor": "AtRestConjoint.read/6#/motor_course/interfaces"},
        "native_motor_interfaces": [{k:r[k] for k in ("from","toward","source","relation","required","fitted_joint")}
                                    for r in a["motor_course"]["interfaces"]]
    }


matplotlib.rcParams.update({"svg.hashsalt":"bill-xxvi-cr153", "svg.fonttype":"none", "font.family":"DejaVu Sans",
                           "axes.spines.top":False,"axes.spines.right":False,"axes.labelcolor":NAVY,
                           "axes.titlesize":11, "axes.titleweight":"bold", "text.color":NAVY})


def figure(number, title, caption, source, columns=1, projection=None, chart="A"):
    fig = plt.figure(figsize=(11.8, 6.1), facecolor="#f9fbfc")
    axes = fig.subplots(1,columns,squeeze=False,subplot_kw={"projection":projection} if projection else {})
    fig.subplots_adjust(left=.09,right=.95,bottom=.20,top=.725,wspace=.37)
    fig.text(.055,.945,f"CR-153  /  {number:02}    REGARDING PLATE",fontsize=10,color=TEAL,weight="bold")
    fig.text(.055,.882,title,fontsize=18,weight="bold")
    fig.text(.055,.795,fill(caption,125),fontsize=10)
    fig.text(.055,.103,f"Chart {chart}   ·   EX-TENTS   ·   exact executable {EX}",fontsize=8)
    fig.text(.055,.057,fill(source,155),fontsize=8,color="#405970")
    return fig,list(axes[0])


def curve(ax,points,axes=(0,2),**kwargs):
    i,j=axes
    ax.plot([p[i] for p in points],[p[j] for p in points],**kwargs)


def annotate_point(ax,p,name,axes=(0,2),offset=(6,5),color=NAVY):
    i,j=axes
    ax.scatter(p[i],p[j],color=color,s=25,zorder=4)
    ax.annotate(name,(p[i],p[j]),xytext=offset,textcoords="offset points",fontsize=8,color=color)


def box_axes(ax,b,ax_pair=(0,2),color=TEAL,label=None,style="-",alpha=.14):
    i,j=ax_pair
    x,y=b[i][0],b[j][0]
    ax.add_patch(Rectangle((x,y),b[i][1]-x,b[j][1]-y,edgecolor=color,facecolor=color if alpha else "none",
                           alpha=alpha or 1,linewidth=1.7,linestyle=style,label=label))
    ax.autoscale_view()


def xy(ax,axes,title=None):
    ax.set(xlabel="XYZ"[axes[0]]+" (EX-TENTS)",ylabel="XYZ"[axes[1]]+" (EX-TENTS)",aspect="equal")
    if title:
        ax.set_title(title)
    ax.grid(alpha=.18)
    ax.margins(.12)


def save(fig,folder,n):
    p=folder/f"plate-{n:02}.svg"
    fig.savefig(p,metadata={"Date":None,"Description":"CR-153 source or PRETEND comparison. See plate legend and evidence.json."})
    plt.close(fig)
    p.write_text("\n".join(line.rstrip() for line in p.read_text().splitlines())+"\n")


def draw(payload, filed, world, e, output):
    a,b=(payload["charts"][s] for s in "AB")
    paths={p["id"]:p["points"] for p in a["atlas"]["paths"]}
    ground=a["faces"][0]["boundary"]
    s=e["folder_square"]
    monitor=e["stock_bounds_A"]["cb:monitor"]
    glass=e["stock_bounds_A"]["cb:glass"]
    table=e["stock_bounds_A"]["cb:table"]
    F=e["cubes"][0]
    eye=paths["eye"][0]
    rp,pp=e["rp_point_A"],e["pp_point_A"]
    pocket=a["atlas"]["receiving"]
    basic="EighteenthFiling · GroundwardUpstanding.plate/1 · AtRestConjoint.read/6 · CoBuilding.model/1"

    fig,axes=figure(1,"ONE Diorama · seated origin and differentiated supports",
                    "Parent-world source overview. The PRETEND Folder candidate is the small teal footprint inside grounded HERE.",basic,2)
    for ax,dim in zip(axes,((0,2),(2,1))):
        curve(ax,ground,dim,color="#7893a5",label="grounded-HERE")
        curve(ax,s["corners_A"]+s["corners_A"][:1],dim,color=TEAL)
        for stock,color in ((monitor,GOLD),(table,GREEN),*zip(e["computer_bounds_A"],(NAVY,"#8d589a"))):
            box_axes(ax,stock,dim,color)
        curve(ax,paths["foot-seat"],dim,color=NAVY)
        for point,label,offset in [(eye,"Seated Eye",(7,8)),(rp,"RP",(-24,-12)),(pp,"PP",(5,-9)),(e["center_A"],"Monitor",(6,5))]:
            annotate_point(ax,point,label,dim,offset)
        xy(ax,dim,"Plan" if dim==(0,2) else "Transverse elevation")
    save(fig,output,1)

    fig,(ax,)=figure(2,"FROM UP UPON the Seat TOWARD Groundward",
                     "Filed optical courses are drawn from their own origins. The dotted Eye-to-foot line is a directional reference only.",basic)
    for k,color in (("eye",TEAL),("light",GOLD),("foot-seat",NAVY),("sacral-zero",GREEN)):
        curve(ax,paths[k],(2,1),color=color,label=k)
    foot=world["fixed"]["zero_one"][1]
    curve(ax,[eye,foot],(2,1),color=RED,linestyle=":",label="Eye toward foot")
    annotate_point(ax,a["zero"]["lower"]["native_mouth"],"Lower ZERO / mouth",(2,1),(12,-13))
    annotate_point(ax,eye,"Upper ZERO Eye",(2,1),(7,7))
    annotate_point(ax,world["fixed"]["zero_one"][0],"World ZERO",(2,1))
    xy(ax,(2,1)); ax.legend(loc="upper left",fontsize=8); save(fig,output,2)

    fig,axes=figure(3,"PRETEND Grounding Square · .80 from Filing stock",
                    "Use the REAL PRETEND footprint only as a dimension. Project its filed reference onto grounded HERE, then address the square about that point.",basic,2)
    for ax in axes:
        curve(ax,ground,color="#7893a5")
        curve(ax,s["corners_A"]+s["corners_A"][:1],color=TEAL,marker="o")
        head=a["faces"][0]["origin"]
        ax.annotate("",(s["center_A"][0],s["center_A"][2]),(head[0],head[2]),
                    arrowprops={"arrowstyle":"->","color":RED})
        xy(ax,(0,2))
    axes[0].set_title("Edge FOUR · parent reference")
    axes[1].set(xlim=(2.54,3.46),ylim=(-3.53,-2.57),title="Candidate detail · edge .80")
    for i,p in enumerate(s["corners_A"],1):
        annotate_point(axes[1],p,f"C{i}",offset=(3,4))
    axes[1].text(3,-2.78,"ΔZ = −.052",ha="center",color=RED,fontsize=9)
    save(fig,output,3)

    fig,axes=figure(4,"TWO Computer Standings · separate filed origins",
                    f"Projected PRETEND PRETEND minus REAL PRETEND = {fmt(e['rp_to_pp_A'])} in A and {fmt(e['rp_to_pp_B'])} in B. Owners are separate.",basic,2,chart="A / B")
    for ax,dim,title in zip(axes,((0,2),(0,1)),("A footprint (+X,+Z)","B footprint (+X,+Y)")):
        for k,col in (("rp-computer",NAVY),("pp-computer","#8d589a")):
            points=[p for line in filed[k]["paths"] for p in line]
            p=filed[k]["point"]
            if title.startswith("B"): points,p=list(map(chart_b,points)), chart_b(p)
            box_axes(ax,bounds(points),dim,col)
            annotate_point(ax,p,k,dim,color=col)
        xy(ax,dim,title)
    save(fig,output,4)

    fig,axes=figure(5,"Monitor frontal · native Glass and registered FOUR",
                    "Looking along +Z. The .04 candidate is shown at true scale in the left plot and enlarged in the adjacent plot.",basic,2)
    for ax in axes:
        box_axes(ax,monitor,(0,1),NAVY)
        box_axes(ax,glass,(0,1),TEAL)
        box_axes(ax,bounds(F["vertices_A"]),(0,1),RED,alpha=0)
        curve(ax,a["faces"][2]["boundary"],(0,1),color=GOLD,linestyle=":")
        annotate_point(ax,e["center_A"],"CENTER",(0,1))
        xy(ax,(0,1))
    axes[0].set_title("Filed FOUR · Monitor box 2.4 × 1.8 frontal")
    axes[1].set(xlim=(2.96,3.04),ylim=(2.36,2.44),title="Enlarged .04 comparison")
    save(fig,output,5)

    fig,(ax,)=figure(6,"Normal section · unchanged native depths",
                     "At X=3, Y=2.4. Positive Z goes from the near side toward the Monitor. Rows are drawings of different source offices.",
                     "CoBuilding.model/1 · cb:monitor, cb:glass · CAB round-one trial · full and half-extent diagnostics")
    fig.subplots_adjust(left=.20)
    depth=[("Trial CAB .040",e["cab_historical_interval_A"],GOLD),("Native Glass .009",glass[2],TEAL),
           ("Native Monitor .020",monitor[2],NAVY),("Full edge .040",e["cubes"][0]["z_interval_A"],GREEN),
           ("Half extent .040",e["cubes"][1]["z_interval_A"],RED)]
    for i,(label,interval,col) in enumerate(depth):
        ax.barh(i,interval[1]-interval[0],left=interval[0],height=.43,color=col)
        for z in interval:
            ax.text(z,i+.29,f"{z:.3f}",ha="center",fontsize=8)
    ax.set(yticks=range(len(depth)),yticklabels=[row[0] for row in depth],xlabel="Signed Z (EX-TENTS)",
           xlim=(-1.085,-.948),ylim=(-.5,4.7)); ax.grid(axis="x",alpha=.22)
    save(fig,output,6)

    fig,axes=figure(7,"Cubical Quadrangling · exploded finite faces",
                    "Full-edge and half-extent conventions. Each panel uses the same scale. Exploded offsets are diagrammatic.",basic,2,projection="3d")
    for ax,c in zip(axes,e["cubes"],strict=True):
        vs=c["offset_vertices"]
        for i,face in enumerate(c["faces"]):
            poly=[tuple(p+.010*n for p,n in zip(vs[j],face["normal_A"])) for j in face["indices"]]
            ax.add_collection3d(Poly3DCollection([poly],edgecolor=NAVY,facecolor=(TEAL if i<2 else GOLD),alpha=.58))
        ax.set(xlim=(-.057,.057),ylim=(-.057,.057),zlim=(-.057,.057),xlabel="X",ylabel="Y",zlabel="Z",
               title=f"edge {c['edge']:.2f}   ·   offsets ±{c['half']:.2f}")
        ax.set_box_aspect((1,1,1)); ax.view_init(23,-55)
    save(fig,output,7)

    fig,axes=figure(8,"Four lateral faces and two ends",
                    "For the comparison bearing +Z, entry and exit are opposed. The cube faces carry no operative Resolutionings or receivers.",basic,2,chart="A / B")
    for ax,side in zip(axes,"AB"):
        ax.set_axis_off()
        table_obj=ax.table(cellText=[[f["name"],fmt(f[f"normal_{side}"]),str(inc)] for f,inc in
                                      zip(F["faces"],F["positive_bearing_incidence"])],colLabels=["Ordered face","Outward normal","Bearing dot normal"],loc="center")
        table_obj.auto_set_font_size(False); table_obj.set_fontsize(9); table_obj.scale(1,1.75)
        ax.set_title(f"Chart {side}   ·   bearing {'+Z' if side=='A' else '+Y'}")
    save(fig,output,8)

    fig,axes=figure(9,"Weddinging Ring · source comparison and open interface",
                    "The filed YT ring is a separate upper source. The Monitor-local manifold opening, support, and usable ring clearance remain NIL.",
                    "CoBuilding.model/1 · cb:yt-pipe points and radii · CR-123 decoder Ring Return · local candidate bounds",2)
    ring=payload["stock"]["cb:yt-pipe"]["points"]
    curve(axes[0],ring,color=GOLD)
    annotate_point(axes[0],(3,3.6,-3),"Registered ring center")
    xy(axes[0],(0,2),"Native YT path · CL radius 1.30")
    axes[1].set_axis_off()
    axes[1].text(.03,.83,"Monitor-local measured witness",weight="bold",transform=axes[1].transAxes)
    for i,line in enumerate(("Opening and attachment       NIL","Signed ring section                 NIL",
                              "Occupied mixed-stock gap       NIL","Exact mounted Return            NIL")):
        axes[1].text(.03,.67-i*.15,line,fontsize=11,transform=axes[1].transAxes)
    save(fig,output,9)

    fig,axes=figure(10,"Ribbon Passaging Way · two directed comparisons",
                    "The center-axis probe enters registered Glass first in +Z. Finite stock overlap is a bound on this comparator. Loaded sweep is held.",
                    "Native finite boxes · material-ribbon trial normal thickness .04 · separate CAB panel",2)
    for ax,c in zip(axes,e["cubes"],strict=True):
        for interval,y,col,label in ((glass[2],2,TEAL,"Glass"),(monitor[2],1,NAVY,"Monitor"),
                                      (c["z_interval_A"],0,RED,"Candidate")):
            ax.barh(y,interval[1]-interval[0],left=interval[0],height=.36,color=col)
        ax.annotate("",(-.952,2.72),(-1.058,2.72),arrowprops={"arrowstyle":"->","color":GREEN})
        ax.annotate("",(-1.058,-.58),(-.952,-.58),arrowprops={"arrowstyle":"->","color":GOLD})
        ax.set(yticks=[0,1,2],yticklabels=["Candidate","Monitor","Glass"],xlabel="+Z (EX-TENTS)",
               ylim=(-.8,2.95),xlim=(-1.06,-.947),
               title=f"edge {c['edge']:.2f} · Glass gap / overlap {fmt(c['glass_gap_and_overlap'])}")
    save(fig,output,10)

    fig,(ax,)=figure(11,"U13 tip and four filed finite faces",
                     "Historical +Z keeps X=15. Ordered finite comparators end at X=5, 5, 5 and 8. Both ordered contact tines remain unbound.",
                     "ProjectioningLawU13 · AtRestOutreading.face_references/2 · exact CR-151 matrix retained")
    for f,col in zip(a["faces"],(NAVY,GREEN,GOLD,TEAL),strict=True):
        curve(ax,f["boundary"],color=col,label=f["id"])
        annotate_point(ax,f["origin"],f["id"],offset=(7,8),color=col)
    curve(ax,a["u13"]["zeroeth"]["line"],color=RED,marker="o")
    annotate_point(ax,a["u13"]["center"],"U13",color=RED)
    xy(ax,(0,2));save(fig,output,11)

    fig,(ax,)=figure(12,"Reciprocal Return to the originating Square",
                     "A source-level reciprocal control. B transports the ordered Grounding candidate and returns the same original A coordinates and orientation.",
                     "Filed proper chart · grounded-HERE basis · proposed Folder-square corners",chart="B → A")
    ax.set_axis_off()
    values=[[f"C{i}",fmt(p),fmt(q),fmt(return_a(q))] for i,(p,q) in
            enumerate(zip(s["corners_A"],s["corners_B"],strict=True),1)]
    t=ax.table(cellText=values,colLabels=["Card order","Entering A","Signed B","Recovered A"],loc="center")
    t.auto_set_font_size(False);t.set_fontsize(10);t.scale(1,1.9)
    ax.set_title(f"Maximum residual {s['residual']:.3g} EX-TENT   ·   reverse ΔA {fmt(s['reverse_offset_A'])}")
    save(fig,output,12)

    fig,axes=figure(13,"Table and lower apparatus · filed supports",
                    "Table annulus is .04 thick. Pivot, axle, World ZERO and the bodily foot carry distinct source references. XT/YT are ordered candidates.",
                    "CoBuilding.model/1 · source-world.json · GroundwardUpstanding prepared paths",2)
    for ax,dim in zip(axes,((0,1),(2,1))):
        for bbox,col in ((table,GREEN),(e["stock_bounds_A"]["cb:pivot-three"],GOLD),
                         (bounds([p for line in filed["axle"]["paths"] for p in line]),NAVY)):
            box_axes(ax,bbox,dim,col)
        for name,col in (("xt-to-xt",TEAL),("yt-toward-yt",RED)):
            if name in paths: curve(ax,paths[name],dim,color=col,label=name)
        annotate_point(ax,world["fixed"]["zero_one"][0],"World ZERO",dim,(8,10),RED)
        annotate_point(ax,world["fixed"]["zero_one"][1],"Foot",dim,(-24,-14))
        xy(ax,dim)
    save(fig,output,13)

    fig,(ax,)=figure(14,"Sacral PITTONING · two negative support edges",
                     "Plan view at the projected upper Cushion face. The trial point is outside the two red edges, although inside the prepared Cushion outline.",
                     "ConjointZero.cushion_probe/2 · WorkshopNeedleCollar.read/3 · CR-152 signed support replay")
    c=a["cushion_support"]
    tri=c["projected_support"]
    for i,(p,q) in enumerate(zip(tri,tri[1:]+tri[:1])):
        margin=c["support_edge_margins"][i]
        curve(ax,[p,q],color=GREEN if margin>0 else RED,linewidth=2)
        mid=tuple((x+y)/2 for x,y in zip(p,q))
        annotate_point(ax,mid,f"{margin:+.6f}",offset=(5,7),color=GREEN if margin>0 else RED)
    annotate_point(ax,c["point"],"Prepared probe",color=GOLD)
    xy(ax,(0,2));save(fig,output,14)

    fig,(ax,)=figure(15,"Existing ONE Motor · seven source interfaces",
                     "The native ordering and distinction between support, provenance and succession are retained. Every fitted_joint is NIL.",
                     "AtRestConjoint.read/6#/motor_course/interfaces · sealed CR-152 common candidate")
    ax.set_axis_off()
    r=e["native_motor_interfaces"]
    t=ax.table(cellText=[[i,row["relation"],row["from"],row["toward"],"NIL"] for i,row in enumerate(r,1)],
               colLabels=["#","Relation","FROM","TOWARD","Fit"],cellLoc="left",loc="center",
               colWidths=[.05,.21,.29,.36,.09])
    t.auto_set_font_size(False);t.set_fontsize(9);t.scale(1,1.65)
    save(fig,output,15)

    fig,(ax,)=figure(16,"Ordinary Regarding · scoped connected Storybook",
                     "Inherited connected witness on the same exact build. Settled Return was exact. The intervening B-start camera pivot was replaced.",
                     "Gobbs CR-152 #35 read-only pointer/touch · Earline Head #37 exact-build intermediate B pivot",chart="A / B")
    ax.set_axis_off()
    for j,(actor,steps) in enumerate((("Owner 1 · pointer",["A-first","Seven interfaces","Entering Return","Reload · TURN 0"]),
                                      ("Owner 2 · touch",["B-first","Seven interfaces","Entering Return","Reload · TURN 0"]))):
        y=.74-j*.38
        ax.text(.02,y+.12,actor,transform=ax.transAxes,weight="bold")
        for i,label in enumerate(steps):
            x=.02+i*.235
            ax.text(x,y,label,transform=ax.transAxes,bbox={"boxstyle":"round,pad=.40","facecolor":PALE,"edgecolor":"none"})
            if i<3: ax.text(x+.185,y,"→",transform=ax.transAxes,color=TEAL)
    ax.text(.02,.05,"Exact-build Head A: B→A→B restored filed B and replaced its intermediate pivot.",
            transform=ax.transAxes,color=RED,fontsize=9)
    save(fig,output,16)


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("native_json",type=Path)
    parser.add_argument("output",type=Path)
    args=parser.parse_args()
    payload=json.loads(args.native_json.read_text())
    filed=read_git(FILING)["things"]
    e=verify(payload,filed)
    (args.output/"evidence.json").write_text(json.dumps(e,indent=2,ensure_ascii=False)+"\n")
    draw(payload,filed,read_git(WORLD),e,args.output)
    print("16 plates. Exact native chart inverse residual:",e["native_reverse_residual_upper_bound"])
    print("Glass gap/overlap for edge .04 and .08:",[c["glass_gap_and_overlap"] for c in e["cubes"]])
    print("Folder Square edge, signed offset A, reverse residual:",e["folder_square"]["edge"],
          e["folder_square"]["offset_A"],e["folder_square"]["residual"])


if __name__=="__main__":
    main()
