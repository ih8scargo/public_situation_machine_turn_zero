#!/usr/bin/env python3
"""Build the evidence and plates from the executable native export on stdin."""
import hashlib
import json
import math
from pathlib import Path
import sys
from xml.sax.saxutils import escape

ROOT = Path(__file__).parent
native = json.load(sys.stdin)
world = native["world"]
room = native["room"]
prior = json.loads((ROOT.parent / "mixing-chamber-witness.json").read_text())
layers = {}

def layer(key, name, color, paths=(), faces=(), marks=(), trial=False):
    layers[key] = dict(name=name, color=color, paths=paths, faces=faces, marks=marks, trial=trial)

def stock(key, name, color, ids):
    entries = [native["stock"][key] for key in ids.split()]
    layer(key, name, color, [p for e in entries for p in e["lines"]],
          [face for e in entries for face in e["faces"]])

def outline(points):
    return [*points, points[0]]

foot, post_top = world["fixed"]["post"]
zero, _, one = world["fixed"]["zero_one"]
eye = world["cab"]["eye"]
up = world["cab"]["approach_eye"]
wall = world["fixed"]["wall"]["points"]
table = [6, 3, -2]
seam_z = -2.62
seat_height = 1.63
east = [6, seat_height, seam_z - .02]
west = [3, seat_height, seam_z - .02]
bows = [11.48528137423857, 0, -3]
bow_rise = [12.48528137423857, 1, -3]
wall_center = [sum(axis)/4 for axis in zip(*wall)]
ribbon = room["ribbon"]
head, tail = ribbon["points"][0], ribbon["points"][-1]
def radial(p): return math.hypot(p[0] - foot[0], p[2] - foot[2])
cells = {p["cell"]: p for p in room["assessments"]}
assert len(cells) == 33 and all(cells[i]["toward"] == cells[i+1]["from"] for i in range(55,87))
assert abs(math.dist(zero, foot) - 1) < 1e-12
assert abs(math.dist(west, east) - 3) < 1e-12 and west[2] < seam_z < up[2]
assert radial(head) > 0 and radial(tail) > 0
stock("seat", "Seat, Seat-back and axle", "#8ba6b4", "cb:seat cb:seat-back cb:square-axle")
stock("square", "THIS HERE APPROACHING LANDINGING", "#7eaa9a", "cb:HERE")
stock("u", "Native main U, inner U and transverse stock", "#d3a982", "room:outer-u room:inner-u room:within-u")
stock("wheel", "Steering Wheel comparison", "#aeabd0", "rfh:steering-wheel")
stock("glass", "Reciprocal Glass and Stage Door stock", "#789bc8", "cb:glass cb:stage-door")
stock("tools", "Inkwell, Needle and THIS ONE CO-SITUATIONING DOLL", "#d1a8a1", "cb:inkwell cb:quilling-needle cb:doll-source")
stock("wedging", "Inherited WEDGING", "#b6a9df", "cb:wedge-A cb:wedge-B")
stock("table", "Standing Up Table THREE", "#8fbfaa", "cb:table")
layer("axis","Groundward Post and rear axle chart","#7ac9ca",[[foot,post_top],outline(wall)],marks=[["Groundward foot",foot],["Seat ONE",one],["TWO",eye]])
layer("point","Centerward bearing and Bowstring comparison","#fac47a",[[one,foot],[foot,bows,bow_rise]],marks=[["Bowstring OUT origin",foot],["Inherited OUT trial",bows]])
layer("axial","PRETEND Head/Tail axial offices","#ce9deb",[[foot,one,[3,2.0,-3]],[foot,[3,-.33,-3]]],marks=[["Head toward YT",[3,2.0,-3]],["Tail DOWN FROM HERE",[3,-.33,-3]]],trial=True)
layer("sail","Sail Cloth and four purchases","#f0c67d",world["sail"]["mesh"]["paths"], world["sail"]["mesh"]["faces"],[[f"Cloth /{i}",p] for i,p in enumerate(world["sail"]["purchases"]["four_points"],1)])
layer("xt","XT TO XT · ZERO → 1","#74d3b9",[[zero,foot]],marks=[["ZERO",zero],["1 · foot",foot]])
rail = world["rail"]
layer("rail","Independent COB NAV RAIL","#6cbfff",[[p["point"] for p in rail]],marks=[[rail[i]["id"],rail[i]["point"]] for i in (0,13)])
rgeom = ribbon["geometry"]
for key,name,color,span in [
    ("incoming","R58 incoming /55–/61","#5ac9bf",range(55,62)),
    ("shared","Shared R58 /62","#f2be7e",range(62,63)),
    ("road","R58 onward /63–/87","#9f9dd9",range(63,88))
]:
    faces = [face for i in span for face in rgeom["cells"][i]["faces"]]
    if faces and isinstance(faces[0][0], int):
        faces = [[rgeom["vertices"][index] for index in face] for face in faces]
    points = [ribbon["points"][i] for i in range(span.start, span.stop+1)]
    layer(key,name,color,[points],faces,[[f"Shared /62",cells[62]["from"]]] if key=="shared" else [])
layer("ends","Native ROOM R / M endpoint witnesses","#d1a7d7",marks=[["ROOM R · Head witness",head],["ROOM M · Tail witness",tail]])
layer("floor","Gallery Floor and Door gauge","#71b899",native["floor"]["paths"] + [outline(prior["floor"]["inlet_trial"]["door_chart_corners"])],native["floor"]["faces"])
layer("gauge","Gauge reciprocal face obstruction","#ed978f",[[prior["gauge"][k] for k in ("from_there","entry_from_there","entry_from_two","toward_two")]],marks=[["First FROM THERE",prior["gauge"]["entry_from_there"]]])
receiver=[3.55,2.4,-1.015]
overlay=[[receiver[0]+x,receiver[1]+y,receiver[2]] for x,y in ((-.12,-.12),(.12,-.12),(.12,.12),(-.12,.12))]
layer("target","PRETEND yellow address box","#f8d361",[[eye,receiver],outline(overlay)],marks=[["Stage Door · address cue",receiver],["Indexed /63",ribbon["points"][63]]],trial=True)
layer("seam","Former SEAM and its line extension","#d3a4e5",[[[2.85,1.63,seam_z],[3.15,1.63,seam_z]]],marks=[["Former SEAM", [3,1.63,seam_z]]])
layer("opposed","PRETEND two 1.50 halves · chart only","#f1c487",[[[3.82,1.43,-2.5],[3.82,1.43,-1],[3.82,1.43,.5]]],marks=[["HERE chart witness",[3.82,1.43,-2.5]],["Reciprocal chart witness",[3.82,1.43,.5]]],trial=True)
layer("slack","PRETEND bilateral slack · schematic","#f0aa79",[[[3,1.5,-3.1],[2.86,1.37,-2.96],[3,1.45,seam_z]],
    [[3,1.45,seam_z],[3.19,1.32,-2.39],[3.1,1.55,-2.2]]],trial=True)
layer("along","PRETEND alongside · THREE apart","#e8b47b",[[west,east],[[3,1.63,seam_z],[6,1.63,seam_z]],[eye,up]],marks=[["Human · THIS side",west],["COB · THIS side",east],["Earlier approach-eye",up]],trial=True)
cross=[[[6,3,-2],p] for p in ([6,3.67,-2],[5.33,3,-2],[6.67,3,-2])]
assert all(abs(math.dist(*line)-.67)<1e-12 for line in cross)
layer("fttf","PRETEND FT–TF office correspondence","#c4a2da",[[one,table]],
      marks=[["FT · Seat ONE reference",one],["TF · Table THREE candidate",table]],trial=True)
layer("lantern","PRETEND three equal cross rays","#f8ca7e",cross,marks=[["Table THREE · common point",table]],trial=True)
s7,s8=[r["points"] for r in world["seventh"]["regions"][:2]]
assert s7[-1] == s8[0]
gate = prior["seventh_sixth"]
def gate_outline(g):
    return outline([[c + a*x + b*y for c,a,b in zip(g["center"],gate["transverse"],gate["up"])]
                    for x,y in ((-.07,-.07),(.07,-.07),(.07,.07),(-.07,.07))])
layer("six","SIXTH · invariant frame","#a5aec9",world["six"]["edges"],marks=[["SIXTH",[4.5,6,-2.5]]])
layer("seven","SEVENTH · particular variance","#be9be0",[s7],marks=[["SEVENTH /24",s7[0]]])
layer("eight","EIGHTH · native signed ring","#649dd8",[s8],[f["face"] for f in world["facets"]], [["EIGHTH /32",s8[-1]]])
layer("gates","PRETEND /28 twin gates","#e7bc75",[gate_outline(g) for g in gate["gates"]],marks=[["Shared /28",s7[-1]]],trial=True)

scenes = [
 ("A","The Center","The axle, center-directed reference and provisional Head/Tail.",["seat","axis","square","point","xt","axial","ends"],[3.6,1.8,-2.7],78),
 ("B","The Opening","Follow ZERO → 1, Sail Cloth and RAIL. Retain the inner U mounting question.",["xt","seat","sail","wheel","u","rail","incoming","shared"],[4.35,1.55,-2.7],127),
 ("C","PITTONING","Regard the actual Stage Door address. The yellow square is a reversible selection cue.",["axis","glass","rail","target","tools","shared"],[3.35,1.65,-2.3],164),
 ("D","The Two Strings","Inspect the indexed ribbon and trial bilateral slack. The material counter is separate.",["incoming","road","shared","seam","slack","ends"],[3.55,1.2,-2.42],161),
 ("E","Reciprocal Labouringings","The 1.50 halves belong to a distinct chart. Select the STAGING refusal readback.",["seat","table","glass","tools","road","opposed","target"],[4.1,1.81,-2.44],129),
 ("F","Alongside the Former SEAM","PRETEND THREE extent separation with both on THIS side. Supports remain open.",["seat","table","seam","along","floor","wedging","opposed"],[4.15,1.38,-2.9],135),
 ("G","FT–TF and Lanterning","The rays are a trial cross. ONE, TWO and THREE change the witness count.",["seat","table","rail","lantern","fttf","axis"],[4.86,2.47,-2.3],136),
 ("H","YELLOW Convergence","SIXTH retained, SEVENTH varied, EIGHTH directed. /28 gates do not fit a mounted receiver.",["six","seven","eight","gates","incoming","shared","road","floor","gauge"],[4.0,2.4,-2.9],106),
]
bounds = {
  "post_foot": foot, "zero":zero, "seat_one":one, "eye_two":eye,
  "prior_approach_eye":up, "rear_axle_face_center":wall_center,
  "axle_axis_offset_of_rear_face":radial(wall_center), "head_radial_offset":radial(head),
  "tail_radial_offset":radial(tail),"head":head,"tail":tail,
  "centerward_vector":[b-a for a,b in zip(one,foot)],"bowstring_out":bows,
  "bowstring_out_length":math.dist(bows,foot),"bowstring_up_out":bow_rise,
  "xt_to_xt_length":math.dist(zero,foot),"seam_z":seam_z,
  "alongside_pretend":{"points":[west,east],"separation":math.dist(west,east),"on_this_side":True,
    "finite_seam_max_x":3.15,"second_beyond_finite_seam":east[0]-3.15,"table_y":table[1]},
  "R58":{"incoming_developed":sum(cells[i]["length"] for i in range(55,63)),
    "onward_developed":sum(cells[i]["length"] for i in range(62,88)),"shared_62":cells[62],
    "groundward_63":cells[63],"source":ribbon["id"]},
  "gate":gate,"cloth":world["sail"]["purchases"],"gauge":prior["gauge"],
  "diorama":world["digest"],"rigid_six":world["six"]["digest"],"room_revision":room["digest"]
}
witness={"scope":native["scope"],"geometry":bounds,"records":native["observed"]}
stable=lambda obj:json.dumps(obj,ensure_ascii=False,sort_keys=True,separators=(",",":"))
payload={"scenes":scenes,"layers":layers,"witness":witness}
payload["digest"] = hashlib.sha256(stable(payload).encode()).hexdigest()
(ROOT/"witness.json").write_text(json.dumps(witness,ensure_ascii=False,sort_keys=True,indent=2)+"\n")
template=(ROOT/"viewer.in.html").read_text()
(ROOT/"viewer.html").write_text(template.replace("@@PAYLOAD@@",stable(payload).replace("</","<\\/")))
for letter,title,detail,selection,center,scale in scenes:
    az,el=.43,.48
    right=(math.cos(az),0,-math.sin(az))
    up_axis=(-math.sin(az)*math.sin(el),math.cos(el),-math.cos(az)*math.sin(el))
    def project(p):
        d=[a-b for a,b in zip(p,center)]
        return (500+sum(a*b for a,b in zip(d,right))*scale,
                345-sum(a*b for a,b in zip(d,up_axis))*scale)
    def points(xs): return " ".join(f"{x:.3f},{y:.3f}" for x,y in map(project,xs))
    svg=['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1000 670">',
         '<rect width="1000" height="670" fill="#14262f"/>',
         '<defs><clipPath id="plate"><rect x="20" y="111" width="960" height="469"/></clipPath></defs>',
         '<rect x="20" y="111" width="960" height="469" rx="12" fill="#0c1c24" stroke="#38505b"/>']
    def text(x,y,label,size,color="#edf3eb"):
        svg.append(f'<text x="{x}" y="{y}" fill="{color}" font-family="system-ui,sans-serif" font-size="{size}">{escape(label)}</text>')
    text(26,31,"PUBLIC-SITUATION-MACHINE- · ENGINEERING BILL TEN · CONVERGENCE",13,"#e7bc75")
    text(26,69,f"Plate {letter} · {title}",30)
    text(26,95,detail,14,"#b6cfce")
    svg.append('<g clip-path="url(#plate)">')
    for key in selection:
        l=layers[key]
        for f in l["faces"]:
            svg.append(f'<polygon points="{points(f)}" fill="{l["color"]}" fill-opacity=".14" stroke="{l["color"]}" stroke-opacity=".32" stroke-width=".65"/>')
        for p in l["paths"]:
            dash=' stroke-dasharray="5 3"' if l["trial"] else ""
            svg.append(f'<polyline points="{points(p)}" fill="none" stroke="{l["color"]}" stroke-width="1.7"{dash}/>')
        for label,p in l["marks"]:
            x,y=project(p)
            svg.append(f'<circle cx="{x:.3f}" cy="{y:.3f}" r="3" fill="{l["color"]}"/>')
            text(x+6,y-5,label,11,l["color"])
    svg.append("</g>")
    for i,key in enumerate(selection):
        l=layers[key]
        text(25+320*(i%3),605+17*(i//3),l["name"],12,l["color"])
    (ROOT/"plates"/f"{letter}.svg").write_text("".join(svg)+"</svg>\n")
