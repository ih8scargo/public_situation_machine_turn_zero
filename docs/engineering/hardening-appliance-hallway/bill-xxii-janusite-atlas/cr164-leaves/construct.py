"""Build the read-only CR-164 PRETEND leaf packet from exact native and archived data."""
import argparse
from html import escape
import json
from math import dist, hypot
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument("native", type=Path)
parser.add_argument("archive", type=Path)
args = parser.parse_args()
native = json.loads(args.native.read_text())
archive = json.loads(args.archive.read_text())
assert native["executable"] == archive["build"] == "2460c05df4794653f2e67b163b5bcc60ed436119"

UP = [0, 1, 0]
EPS = 1e-9
STEPS = 64


def add(a, b):
    return [x + y for x, y in zip(a, b, strict=True)]


def sub(a, b):
    return add(a, mul(b, -1))


def mul(a, value):
    return [x * value for x in a]


def dot(a, b):
    return sum(x * y for x, y in zip(a, b, strict=True))


def cross(a, b):
    x, y, z = a
    u, v, w = b
    return [y*w-z*v, z*u-x*w, x*v-y*u]


def unit(a):
    return mul(a, 1 / hypot(*a))


def interpolate(a, b, t):
    return add(a, mul(sub(b, a), t))


def point_b(p):
    x, y, z = p
    return [x + 3, z + 5.02, .4 - y]


def point_a(p):
    x, y, z = p
    return [x - 3, .4 - z, y - 5.02]


def vector_b(v):
    x, y, z = v
    return [x, z, -y]


def cubic(control, t):
    a, b, c, d = control
    s = 1-t
    point = add(add(mul(a, s**3), mul(b, 3*s*s*t)), add(mul(c, 3*s*t*t), mul(d, t**3)))
    tangent = add(add(mul(sub(b,a), 3*s*s), mul(sub(c,b), 6*s*t)), mul(sub(d,c), 3*t*t))
    return point, unit(tangent)


def mirrored(p):
    return [6-p[0], p[1], p[2]]


def section(control, width, t):
    center, tangent = cubic(control, t)
    across = unit(cross(UP, tangent))
    up = cross(tangent, across)
    radius = (width[0] + t*(width[1]-width[0]))/2
    corners = [add(center, add(mul(across, side*radius), mul(up, vertical*.05)))
               for side, vertical in [(-1,-1),(1,-1),(1,1),(-1,1)]]
    return {"parameter": t, "center": center, "basis":[across, up, tangent],
            "width": 2*radius, "trial_height": .10, "corners": corners}


def signed_read(station):
    return {**station, "center": point_b(station["center"]), "basis": list(map(vector_b, station["basis"])),
            "corners": list(map(point_b, station["corners"]))}


def leaf(control, widths):
    rows = [section(control, widths, i/STEPS) for i in range(STEPS+1)]
    signed = list(map(signed_read, rows))
    error = max(dist(a, point_a(b)) for aa, bb in zip(rows, signed) for a,b in zip(aa["corners"],bb["corners"]))
    assert error < EPS
    assert all(dot(cross(*row["basis"][:2]),row["basis"][2]) > 1-EPS for row in rows)
    hand = dot(UP, cross(rows[0]["basis"][2],rows[-1]["basis"][2]))
    reverse = [{"parameter":1-row["parameter"], "center":row["center"], "corners":row["corners"],
                "travel":mul(row["basis"][2],-1),"width":row["width"]} for row in reversed(rows)]
    return {"controls": control, "widths": widths, "hand_indicator": hand,
            "chord":dist(rows[0]["center"],rows[-1]["center"]),
            "sampled_length":sum(dist(a["center"],b["center"]) for a,b in zip(rows,rows[1:])),
            "chart_inverse_residual": error, "A":rows, "B":signed, "inverse_read_A":reverse}


def surface(corners):
    a,b,c,d = corners
    edge_u,edge_v = sub(b,a),sub(d,a)
    normal = unit(cross(edge_u, edge_v))
    determinant = dot(edge_u,cross(edge_v,normal))
    assert dist(add(b,edge_v),c) < EPS and abs(determinant)>EPS
    return a,edge_u,edge_v,normal,determinant


def local(frame, point):
    origin,u,v,normal,determinant = frame
    relative = sub(point,origin)
    return [dot(relative,cross(v,normal))/determinant,
            dot(relative,cross(normal,u))/determinant,dot(relative,normal)]


def contact(frame, point, tangent):
    _,u,v,normal,determinant = frame
    s,t,depth = local(frame,point)
    margin = min(min(s,1-s)*determinant/hypot(*v), min(t,1-t)*determinant/hypot(*u))
    return {"point":point,"uv":[s,t],"margin":margin,"incidence":dot(normal,tangent),"depth":depth}


def curve_cut(control, frame):
    low,high = 0.0,1.0
    start,end = (local(frame,cubic(control,t)[0])[2] for t in (0,1))
    if start * end > 0:
        return None
    for _ in range(55):
        mid = (low+high)/2
        if start * local(frame,cubic(control,mid)[0])[2] > 0:
            low = mid
        else:
            high = mid
    t = (low+high)/2
    point,tangent = cubic(control,t)
    return {"parameter":t,**contact(frame,point,tangent)}


def line_cut(a,b,frame):
    d0,d1 = local(frame,a)[2],local(frame,b)[2]
    if abs(d1-d0) < EPS:
        return {"result":"parallel or coplanar","signed_origin_depth":d0}
    t = -d0/(d1-d0)
    return {"parameter":t,"in_interval":-EPS<=t<=1+EPS,
            **contact(frame,interpolate(a,b,t),unit(sub(b,a)))}


def crosses_box(a,b,bounds):
    enter,exit = 0.0,1.0
    for x,y,low,high in zip(a,b,*bounds,strict=True):
        if abs(y-x)<EPS:
            if not low<=x<=high:
                return False
            continue
        t,u = sorted(((low-x)/(y-x),(high-x)/(y-x)))
        enter,exit = max(enter,t),min(exit,u)
    return enter<=exit


def rail_crossings(rows,bounds):
    result = []
    for key in ["center","edge_0","edge_1","edge_2","edge_3"]:
        coords = [r["center"] if key=="center" else r["corners"][int(key[-1])] for r in rows]
        result.append({"rail":key,"first_segment":next(
            (i for i,(a,b) in enumerate(zip(coords,coords[1:])) if crosses_box(a,b,bounds)),None)})
    return result


slit = [[2.84,0,-3],[3.16,0,-3],[3.16,1.30,-3],[2.84,1.30,-3]]
root = [3,.65,-3]
voicing = native["voicing"][0]
feeder = [voicing,[3,1.31,-2.84],[3,.65,-2.79],root]
issue = [root,[3,.65,-2.35],[3.57,1.81,-1.35],[4.27,2.52,-.30]]
returning = [root,[3,.65,-3.45],[2.48,.92,-3.93],[2.00,1.26,-4.48]]
leaves = {"issuing":leaf(issue,[.20,.80]),"returning":leaf(returning,[.20,.66])}
alternate = {name:leaf(list(map(mirrored,record["controls"])),record["widths"])
             for name,record in leaves.items()}
assert all(record["hand_indicator"]>0 for record in leaves.values())
assert all(record["hand_indicator"]<0 for record in alternate.values())
slit_frame = surface(slit)
root_fit = [contact(slit_frame,p,[0,0,1]) for p in leaves["issuing"]["A"][0]["corners"]]
assert min(p["margin"] for p in root_fit) > 0
cage = native["charts"]["A"]["cage"]
keyboard = cage["slate"]["corners"]
screen = cage["screen_reference"]["corners"]
keyframe = surface(keyboard)
head = native["selected_head"]["toe"]
tail = native["target"]
head_margin = min(min(pair) for pair in native["selected_head"]["capRimMargins"])
assert abs(head_margin - -.8401094013627968) < EPS
cut = curve_cut(issue,keyframe)
assert cut is not None
cut_section = section(issue,leaves["issuing"]["widths"],cut["parameter"])
# Root of the KEYBOARD plane along each swept corner rail, sampled and bounded.
rail_cuts = []
for corner in range(4):
    points = [row["corners"][corner] for row in leaves["issuing"]["A"]]
    rail_cuts.append(next((fit for a,b in zip(points,points[1:])
                          if (fit:=line_cut(a,b,keyframe)).get("in_interval")),None))
assert all(rail_cuts)
seat_tests = {name:{part:rail_crossings(record["A"],native["stock"][part]["bounds"])
                   for part in ["cb:seat","cb:seat-back","cb:table"]}
              for name,record in leaves.items()}
archive_receipt = archive["fresh_synthetic_restep"]
row_data = next(phase["addressRows"] for phase in archive_receipt["phases"] if "addressRows" in phase)
assert len(row_data)==31 and [r["address"] for r in row_data]==list(range(1,32))
assert row_data[0]["predecessor"] is None and row_data[-1]["successor"] is None
assert len({row["identity"] for row in row_data})==31
assert [row["address"] for row in row_data if row["position"] is not None]==[1]
indices=[1,2,16,31]
addresses = {"file":archive_receipt["file"],"term":archive_receipt["term"],"rows":row_data,
             "selected_in_both_charts":[{
                 "address":i,"identity":row_data[i-1]["identity"],"A":row_data[i-1]["position"],
                 "B":point_b(row_data[i-1]["position"]) if row_data[i-1]["position"] else None}
                 for i in indices],"before_during_after":[
                     {"phase":phase["phase"],"turn":phase["turn"],"count":phase["markCount"],
                      "aggregate_budget":phase.get("budget")} for phase in archive_receipt["phases"]],
             "separate_17":next(p for p in archive["elected_regarding"]["retained"] if p["marks"]==17),
             "stringing":archive_receipt["stringing"],"chaining":archive_receipt["chaining"],
             "reciprocal_debit":archive_receipt["debit_on_reciprocal_read"],
             "physical_occupancy":{"selected":None,"other_thirty":None},
             "independent_prepared_N":archive["independent_fixture_for_prepared_cage"]}
def behind_cut(z):
    rows=leaves["returning"]["A"]
    def cross_at(points):
        for a,b in zip(points,points[1:]):
            if a[2] >= z >= b[2]:
                return interpolate(a,b,(z-a[2])/(b[2]-a[2]))
        raise ValueError(f"section falls outside the sampled return: {z}")
    return {"z":z,"center":cross_at([r["center"] for r in rows]),
            "corners":[cross_at([r["corners"][i] for r in rows]) for i in range(4)]}


rear_sections=[behind_cut(-3.37),behind_cut(-4.10)]
for cut_at in rear_sections:
    cut_at["B"]=[point_b(p) for p in cut_at["corners"]]
    cut_at["span_x"]=max(p[0] for p in cut_at["corners"])-min(p[0] for p in cut_at["corners"])
assert rear_sections[1]["span_x"] > rear_sections[0]["span_x"]
curved_b = curve_cut(list(map(point_b,issue)),surface(list(map(point_b,keyboard))))
assert dist(curved_b["point"],point_b(cut["point"])) < EPS
assert abs(curved_b["incidence"]-cut["incidence"]) < EPS
assert abs(curved_b["margin"]-cut["margin"]) < EPS

packet = {"executable":native["executable"],"native":native,
          "mode":"fixed reference, unoccupied PRETEND geometry",
          "slit":{"A":slit,"B":list(map(point_b,slit)),"center":root,"mount":None,
                  "minimum_root_margin":min(p["margin"] for p in root_fit)},
          "voicing_feeder":{"control":feeder,"A":[cubic(feeder,i/STEPS)[0] for i in range(STEPS+1)],
                            "mount":None,"start_landmark":voicing},
          "leaves":leaves,"alternate_mirror":alternate,"occupied_fixture_height":None,
          "comparison":{"behind_seat_transverse":rear_sections,"keyboard_center_curved_B":curved_b,"keyboard_center_curved":cut,"keyboard_section_at_crossing":cut_section,
                        "keyboard_corner_crossings_sampled":rail_cuts,
                        "keyboard_center_straight":line_cut(issue[0],issue[-1],keyframe),
                        "keyboard_center_mirrored":curve_cut(alternate["issuing"]["controls"],keyframe),
                        "screen_center_curved":curve_cut(issue,surface(screen)),
                        "retained_Head_to_Keyboard":line_cut(head,tail,keyframe),
                        "native_cap_projection_margin":head_margin,"fixed_stock_rail_intersections":seat_tests},
          "addresses":addresses}
out = Path(__file__).resolve().parent
(out/"evidence.json").write_text(json.dumps(packet,indent=2,sort_keys=True)+"\n")

# Export the trial surfaces and their sections as separate OBJ objects.
vertices = []
obj = ["# CR-164 · A chart · PRETEND sweep surfaces and registered references"]


def mesh(name, polygon_rows):
    obj.append(f"o {name}")
    start = len(vertices)+1
    for row in polygon_rows:
        for point in row:
            vertices.append(point)
            obj.append("v " + " ".join(f"{n:.9f}" for n in point))
    if len(polygon_rows)==1:
        obj.append("f " + " ".join(str(start+i) for i in range(4)))
        return
    for index in range(len(polygon_rows)-1):
        current=start+4*index
        for edge in range(4):
            e=(edge+1)%4
            obj.append(f"f {current+edge} {current+e} {current+4+e} {current+4+edge}")


for name, record in leaves.items():
    mesh(name+"_trial_A",[row["corners"] for row in record["A"]])
for name, face in [("slit_trial",slit),("keyboard_registered",keyboard),("screen_registered",screen),
                   ("cage_opening_registered",cage["aperture"]["corners"])]:
    mesh(name, [face])
(out/"leaves.obj").write_text("\n".join(obj)+"\n")

# Draw the two-leaf geometry, rear elevation and actual finite Keyboard edge cuts.
svg = [
    '<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="1300" viewBox="0 0 1200 1300" role="img" aria-labelledby="title desc">',
    '<title id="title">Two curved leaves through the seated locality</title>',
    '<desc id="desc">Signed A and B plans of the two curved leaves, a side section through the seated references, and the rail cuts at the finite Keyboard Slate. Trial geometry is identified in the legend.</desc>',
    '<rect width="1200" height="1300" fill="#f5f4ed"/>',
    '<style>text{font:14px sans-serif;fill:#192f32}.title{font-weight:700;font-size:30px}.panel{font-weight:700;font-size:18px}.label{font-weight:700;font-size:13px;paint-order:stroke;stroke:#fffdf8;stroke-width:4px}.note{font-size:13px}</style>'
]


def label(x,y,text,cls="label"):
    svg.append(f'<text x="{x:.2f}" y="{y:.2f}" class="{cls}">{escape(text)}</text>')


def stroke(points,colour,width=2,dash="",fill="none"):
    xy=" ".join(f"{x:.2f},{y:.2f}" for x,y in points)
    pattern=f' stroke-dasharray="{dash}"' if dash else ""
    svg.append(f'<polyline points="{xy}" stroke="{colour}" stroke-width="{width}" fill="{fill}"{pattern} stroke-linejoin="round"/>')


def mark(point,colour,size=4):
    x,y=point
    svg.append(f'<circle cx="{x:.2f}" cy="{y:.2f}" r="{size}" fill="{colour}"/>')


def panel(x,y,title,sub):
    svg.append(f'<rect x="{x}" y="{y}" width="560" height="354" rx="12" fill="#fffdf8" stroke="#c4d1c7"/>')
    label(x+17,y+30,title,"panel")
    label(x+17,y+52,sub,"note")


label(28,45,"Two curved leaves through the seated locality","title")
label(28,73,"PRETEND sections with fixed Seat, Voicing, Slit and separately registered Keyboard Slate.","note")
colours = {"issuing":("#096d69","#b7dcd1"),"returning":("#795294","#e0cbe9")}
for chart,x in [("A",28),("B",611)]:
    panel(x,98,f"Chart {chart} · plan","+X right, +Z up" if chart=="A" else "+X′ right, +Y′ up")
    world=lambda p:p if chart=="A" else point_b(p)
    ref=world(root)
    axis=2 if chart=="A" else 1
    project=lambda p:(x+265+(p[0]-ref[0])*92,330-(p[axis]-ref[axis])*52)
    for name, record in leaves.items():
        rows=record[chart]
        left=[project(r["corners"][0]) for r in rows]
        right=[project(r["corners"][1]) for r in rows]
        stroke(left+list(reversed(right))+left[:1],colours[name][0],1,"",colours[name][1])
        stroke([project(r["center"]) for r in rows],colours[name][0],2)
        for i in [0,16,32,48,64]:
            stroke([left[i],right[i]],colours[name][0],1)
        end=project(rows[-1]["center"])
        label(end[0]+(-88 if name=="returning" else 9),end[1]+7,
              "Wider BEHIND" if name=="returning" else "Wider OUT")
    js=project(world(root))
    stroke(list(map(project,map(world,slit[:2]))),"#bd7044",4)
    stroke(list(map(project,map(world,keyboard[:2]))),"#274d7d",3)
    label(x+306,230,"Keyboard Slate")
    key=project(world(cut["point"]))
    mark(key,"#274d7d")
    label(js[0]+18,js[1]+22,"Trial Slit / Seat plan")
    label(x+370,402,"sections at t = 0, ¼, ½, ¾, 1","note")

panel(28,474,"Longitudinal Seat section","Projected A Z–Y · behind is left. Stock outline is the registered Seat-back.")
side=lambda p:(280+(p[2]+3)*82,781-p[1]*77)
low,high=native["stock"]["cb:seat-back"]["bounds"]
box=[[3,low[1],low[2]],[3,low[1],high[2]],[3,high[1],high[2]],[3,high[1],low[2]],[3,low[1],low[2]]]
stroke(list(map(side,box)),"#45555f",1,fill="#e3e7e7")
stroke(list(map(side,[slit[0],slit[3]])),"#bd7044",4)
stroke(list(map(side,[keyboard[0],keyboard[3]])),"#274d7d",3)
stroke(list(map(side,packet["voicing_feeder"]["A"])),"#ad6a38",2,"5 4")
for name, record in leaves.items():
    rows=record["A"]
    lower=[side(r["corners"][0]) for r in rows]
    upper=[side(r["corners"][3]) for r in rows]
    stroke(lower+upper[::-1]+lower[:1],colours[name][0],1,fill=colours[name][1])
    stroke([side(r["center"]) for r in rows],colours[name][0],2)
for p,words,dx,dy in [(voicing,"Mouth",9,-8),(root,"Slit",6,17),
                       (native["body"]["A"]["sacral"],"Sacral",-60,-7),
                       (native["body"]["A"]["seat"],"Seat",14,-5)]:
    x,y=side(p)
    mark((x,y),"#192f32",3)
    label(x+dx,y+dy,words)
label(44,807,"The return trial passes below the Seat-back before opening wider behind it.","note")

panel(611,474,"Finite Keyboard · transverse cut","Normalized Slate U,V. The orange rails cross the supporting plane outside the face.")
keyplot=lambda uv:(700+uv[0]*340,783-uv[1]*225)
box=[(0,0),(1,0),(1,1),(0,1),(0,0)]
stroke(list(map(keyplot,box)),"#274d7d",3)
corners=[keyplot(r["uv"]) for r in rail_cuts]
stroke(corners+corners[:1],"#aa5d31",2)
for row in rail_cuts:
    mark(keyplot(row["uv"]),"#aa5d31" if row["margin"]<0 else "#096d69")
mark(keyplot(cut["uv"]),"#096d69",5)
label(720,804,"Curved centre +.100465   ·   worst swept rail −.310110","note")
panel(28,851,"Both hands from one fixed viewpoint","Chart A overlays the selected comparison and detached reflection.")
fixed=lambda p:(291+(p[0]-3)*75,1078-(p[2]+3)*46)
for name in leaves:
    original=leaves[name]["A"]
    mirror=alternate[name]["A"]
    stroke([fixed(row["center"]) for row in original],colours[name][0],3)
    stroke([fixed(row["center"]) for row in mirror],colours[name][0],2,"5 4")
mark(fixed(root),"#bd7044")
label(45,1179,"Solid · primary trial. Dashed · reflected comparison. The Seat stays fixed.","note")

panel(611,851,"Transverse cuts behind the Seat","Chart A X–Y at Z = −3.37 and −4.10. Sections are drawn at equal scale.")
rear_plot=lambda p:(1045+(p[0]-3)*232,1155-(p[1]-.45)*218)
for cut_at,colour in zip(rear_sections,["#496c92","#795294"]):
    polygon=[rear_plot(p) for p in cut_at["corners"]]
    stroke(polygon+polygon[:1],colour,3)
    point=rear_plot(cut_at["center"])
    mark(point,colour)
    label(point[0]+12,point[1]-12,f'Z={cut_at["z"]:.2f} · span {cut_at["span_x"]:.3f}')
label(629,1179,"REGISTERED Seat-back overlaps the near section in depth. The trial passes below it.","note")
label(28,1240,"Issuing and returning both open from a .20 trial throat. Issuing widens to .80 OUT. Returning widens to .66 BEHIND.","note")
label(28,1269,"The geometric Slit fit belongs to the PRETEND throat. The native selected Letter still has a negative Cage cap margin.","note")
svg.append("</svg>")
(out/"sections.svg").write_text("\n".join(svg)+"\n")
