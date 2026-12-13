"""Recompute the exact signed incidence and lettering Return, then render its plate."""
import html
import json
import math
from pathlib import Path

from semantic import BUILD, HERE, read_source, run

WORK = "docs/architecture/inspectioning/one-working-machine/"
WORLD = "docs/architecture/inspectioning/machine-atlas/source-world.json"
data = json.loads((HERE / "native.json").read_text())
world = read_source(WORLD)
older = read_source(WORK + "sixteenth-approach.json")
arch = read_source("docs/architecture/inspectioning/machine-atlas/third/joints-witness.json")


def add(p, q):
    return [a + b for a, b in zip(p, q)]


def sub(p, q):
    return [a - b for a, b in zip(p, q)]


def mul(p, value):
    return [x * value for x in p]


def dot(p, q):
    return sum(a * b for a, b in zip(p, q))


def cross(p, q):
    x, y, z = p
    a, b, c = q
    return [y*c-z*b, z*a-x*c, x*b-y*a]


def norm(p):
    return math.sqrt(dot(p, p))


def unit(p):
    return mul(p, 1 / norm(p))


def average(points):
    return [sum(values) / len(points) for values in zip(*points)]


def B(p):
    x, y, z = p
    return [x+3, z+5.02, .4-y]


def A(p):
    x, y, z = p
    return [x-3, .4-z, y-5.02]


def lift(point):
    return [0.0 if abs(x) < 1e-12 else x for x in point]


def path_length(points):
    return sum(norm(sub(b, a)) for a, b in zip(points, points[1:]))


def face_at_depth(xy_bounds, z):
    (x0, y0, _), (x1, y1, _) = xy_bounds
    return [[x0,y0,z],[x1,y0,z],[x1,y1,z],[x0,y1,z]]


def incidence(corners, origin, direction):
    a,b,c,d = corners
    u,v = sub(b,a),sub(d,a)
    direction = [float(x) for x in direction]
    center = average(corners)
    n = unit(cross(u,v))
    signed = dot(n,direction)
    result = {"center":center,"basis":[unit(u),unit(v),n],"signed_advance":signed}
    if abs(signed) <= 1e-10:
        return dict(result, status="coplanar ALONG" if abs(dot(n,sub(origin,a))) < 1e-10 else "parallel")
    t = dot(n,sub(a,origin))/signed
    point = add(origin,mul(direction,t))
    delta = sub(point,center)
    uv = [dot(sub(point,a), v0)/dot(v0,v0) for v0 in (u,v)]
    return dict(result, parameter=t, point=point, delta_from_center=lift(delta), center_residual=norm(delta),
                uv=uv, finite_face_hit=(t>0 and all(1e-10<x<1-1e-10 for x in uv)))


rays = {
    "ordinary fixed Eye": [data["ordinary"]["eye"]["origin"], data["ordinary"]["eye"]["direction"]],
    "Sixteenth seated issuance": [older["optics"]["regarding"]["from"], sub(older["optics"]["regarding"]["to"],older["optics"]["regarding"]["from"])],
    "independent Projectioning": [data["ordinary"]["light"]["origin"],data["ordinary"]["light"]["direction"]],
    "Table Camera to String /4": [data["table_camera"],sub(arch["seam"]["string"][4],data["table_camera"])],
    "VANISHING /5 toward Bellows": [arch["seam"]["string"][5],sub(arch["seam"]["ray"][-1],arch["seam"]["string"][5])],
}
glass = world["stock"]["cb:glass"]["bounds"]
screen = world["stock"]["cb:monitor"]["bounds"]
surfaces = {
    "Glass near": face_at_depth(glass,glass[0][2]),
    "Glass mid": face_at_depth(glass,average(glass)[2]),
    "Glass far": face_at_depth(glass,glass[1][2]),
    "screen near": face_at_depth(screen,screen[0][2]),
    "stock screen center": face_at_depth(screen,average(screen)[2]),
    "screen far": face_at_depth(screen,screen[1][2]),
    "reliable Monitor square": data["formal_surfaces"]["monitor"]["corners"],
    "prepared FOUR stage": data["formal_surfaces"]["staging"]["corners"],
    "registered Crossing": data["ordinary"]["crossing"]["corners"],
    "R59 FOUR wall comparison": data["wall"]["face"],
}
results = {}
for name,(origin,direction) in rays.items():
    origin_b=B(origin)
    vector_b=sub(B(add(origin,direction)),origin_b)
    row={"origin_A":origin,"direction_A":direction,"origin_B":origin_b,"direction_B":vector_b,"surfaces":{}}
    for face,vertices in surfaces.items():
        a=incidence(vertices,origin,direction)
        b=incidence(list(map(B,vertices)),origin_b,vector_b)
        if "point" in a:
            assert norm(sub(A(b["point"]),a["point"])) < 1e-10
            assert abs(a["parameter"]-b["parameter"]) < 1e-10
            assert a["finite_face_hit"] == b["finite_face_hit"]
            assert abs(incidence(vertices,origin,mul(direction,-1))["parameter"]+a["parameter"])<1e-10
        row["surfaces"][face]={"A":a,"B":b}
    results[name]=row

issuance=results["Sixteenth seated issuance"]["surfaces"]
hold=results["ordinary fixed Eye"]["surfaces"]
assert issuance["stock screen center"]["A"]["center_residual"] < 1e-10
assert abs(issuance["Glass mid"]["A"]["center_residual"]-.0113575) < 1e-10
assert issuance["Glass near"]["A"]["finite_face_hit"] and issuance["Glass far"]["A"]["finite_face_hit"]
assert not hold["Glass mid"]["A"]["finite_face_hit"]
center_glass=average(glass)
center_screen=average(screen)
eye=rays["ordinary fixed Eye"][0]
centers_direction=unit(sub(center_screen,center_glass))
residual=norm(cross(sub(eye,center_glass),centers_direction))
assert abs(residual-.77)<1e-10

helical = data["helix"]
previous_chain = data["terminal_chain"]
turns=data["pretend_turns"]
assert [row["turn"] for row in turns]==[1,2]
for t in turns:
    assert t["groundward_track"]["tail"]=="YT far Wall"
    assert t["protected_pin"] is None
    assert t["acquired"]["headTail"]["receiving"]["finite"]["contact"]["inside"]
    assert t["head_tail"]["tail"]["center"]==center_screen
    assert t["acquired"]["headTail"]["tail"]["point"]!=center_screen
tail=turns[0]["head_tail"]["tail"]
seated_bar=data["ordinary"]["bar"]["endpoints"]
upper_bar=[[p[0], center_screen[1], p[2]] for p in seated_bar]
tail_direction=unit(sub(*tail["edge"][::-1]))
assert norm(cross(tail_direction,unit(sub(*upper_bar[::-1]))))<1e-10
gap=norm(sub(tail["center"],average(seated_bar)))
assert abs(gap-1.3)<1e-10
previous_turn=turns[0]
next_turn=turns[1]
disp=sub(next_turn["receiving"]["origin"],previous_turn["receiving"]["origin"])
assert norm(disp)<1e-10
assert previous_turn["road"]["path"]==next_turn["road"]["path"]
assert previous_turn["road"]["developed"]==next_turn["road"]["developed"]
assert previous_turn["road"]["registration"]!=next_turn["road"]["registration"]
for chart in previous_chain["charts"].values():
    assert chart["return_residual"] < 1e-10

def point_at(path, distance):
    for a,b in zip(path,path[1:]):
        length=norm(sub(b,a))
        if distance <= length and length>0:
            return add(a,mul(sub(b,a),max(0,distance)/length))
        distance-=length
    return path[-1]


letters=data["native_letters"]
assert "".join(row["letter"] for row in letters)=="THEPUBLICSITUATIONMACHINE"
measure={}
for index in range(10,19):
    row=letters[index-1]
    old_points=[s["point"] for s in row["samples"]]
    local_mid=old_points[len(old_points)//2]
    measure[index]={"id":row["id"],"glyph":row["letter"],"interval":[(index-1)/25,index/25],
                    "source_center":local_mid,"source_chord":norm(sub(old_points[-1],old_points[0])),
                    "source_sampled_developed":path_length(old_points),
                    "turns":[]}
    for t in turns:
        road=t["road"]
        lo,hi=measure[index]["interval"]
        # Use the same normalized material distance on each distinct issued Road.
        points=[point_at(road["path"],road["developed"]*v) for v in (lo,(lo+hi)/2,hi)]
        measure[index]["turns"].append({"turn":t["turn"],"road":road["registration"],
            "from":points[0],"center":points[1],"toward":points[2],
            "projected_chord":norm(sub(points[2],points[0])),
            "developed_address_span":(hi-lo)*road["developed"]})
assert abs(measure[11]["source_sampled_developed"]-measure[16]["source_sampled_developed"])<1e-10
uat=[measure[i]["source_center"] for i in (13,14,15)]
iat=[measure[i]["source_center"] for i in (11,16)]
uv=sub(iat[1],iat[0])
uat_offsets=[]
for p in uat:
    q=dot(sub(p,iat[0]),uv)/dot(uv,uv)
    off=sub(p,add(iat[0],mul(uv,q)))
    uat_offsets.append({"normalized_I_to_I_position":q,"native_delta":off,"distance":norm(off)})
highest=[max(row["samples"],key=lambda s:s["point"][1]) for row in letters]
u_peak=highest[12]["point"][1]
native_max=max(s["point"][1] for s in highest)
assert u_peak<native_max
assert u_peak<highest[17]["point"][1]
phrase=[t["authored_text"].replace(" ","") for t in turns]
assert (len(phrase[0]),len(phrase[1]))==(26,25)
assert phrase[0][16]=="U" and phrase[0][:16]+phrase[0][17:]==phrase[1]
counts={
    "26_to_25_glyph_edit_alignment":{"relative_index":17,"glyph":"U","scope":"comparison of two preserved authored texts"},
    "assembly_catalogue_U13":measure[13]["id"],
    "approach_geometry_correspondence":None,
    "projectioning_receipts_1_2_preserved":True,
}
out={
    "build":BUILD, "optics":results,
    "common_center": {"glass_A":center_glass, "screen_A":center_screen,
                      "axis_A":centers_direction, "eye_axis_residual":residual},
    "tail_comparison":{"Dirt_track":turns[0]["groundward_track"]["tail"],"reserved_edge":tail,
                       "upper_bar_A":upper_bar,"seated_bar_A":seated_bar,"seated_bar_gap_A":gap,
                       "seated_bar_gap_vector_B":sub(B(tail["center"]),B(average(seated_bar))),
                       "actual_pinning":None, "measured_terminal_A":previous_chain["charts"]["A"]["terminal"],
                       "reserved_center_to_terminal_A":sub(previous_chain["charts"]["A"]["terminal"],tail["center"]),
                       "upper_bar_relation":".12 ALONG common centerline, positive optical intersection remains separate"},
    "letter_bar":{"counts":counts, "letters_S10_to_N18":measure, "UAT_relative_to_I_chord":uat_offsets,
                  "source_height":{"U13_max_Y":u_peak, "N18_max_Y":highest[17]["point"][1],
                                   "full_native_max_Y":native_max,
                                   "U13_deficit_to_full_highest_A":native_max-u_peak},
                  "pretend_turn_delta_A":disp,"residual_from_one_UP":norm(sub(disp,[0,1,0])),
                  "separate_table_half":data["table_half"],
                  "independent_fixed_eye_helix_step_A":helical["a"]["step"],
                  "periodic_same_ordinal_pitch_A":helical["a"]["same_ordinal_pitch"],
                  "two_detached_turns": [{"turn":t["turn"],"text":t["authored_text"],"revision":t["revision"],
                            "registration":t["road"]["registration"],"interval":t["road"]["interval"],
                            "chord":t["road"]["chord"],"developed":t["road"]["developed"]} for t in turns],
                  "law_hold":data["integrated_refusals"]},
    "semantic_candidate":run(data)
}
(HERE / "results.json").write_text(json.dumps(out,indent=2,ensure_ascii=False)+"\n")


def svg():
    w,h=1100,715
    colors=["#206c8c","#9e4824","#1d765b","#754784"]
    nodes=[f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}" role="img" aria-labelledby="title desc">',
      '<title id="title">THE PUBLIC SITUATION MACHINE · Central Ray and Letter Bar</title>',
      '<desc id="desc">Signed World A sightlines, a Glass and screen detail, native SITUATION letter centers and a two-TURN account.</desc>',
      '<rect width="1100" height="715" fill="#edf3f5"/><g font-family="system-ui,sans-serif" fill="#16303d">',
      '<text x="26" y="36" font-size="23" font-weight="700">THE PUBLIC SITUATION MACHINE</text>',
      '<text x="26" y="58" font-size="14">Central Ray FOR Regarding · Letter Bar · signed A sections and native lettering</text>']
    def panel(x,y,title,axes,points,labels,lines,detail=False):
        lx=min(p[axes[0]] for p in points); hx=max(p[axes[0]] for p in points)
        ly=min(p[axes[1]] for p in points); hy=max(p[axes[1]] for p in points)
        for _,p,_ in lines:
            lx=min(lx,*(q[axes[0]] for q in p)); hx=max(hx,*(q[axes[0]] for q in p))
            ly=min(ly,*(q[axes[1]] for q in p)); hy=max(hy,*(q[axes[1]] for q in p))
        sx=460/max(hx-lx,.005);sy=170/max(hy-ly,.005)
        if not detail:
            sx=sy=min(sx,sy)
        def project(p):
            return (260+(p[axes[0]]-(lx+hx)/2)*sx,139-(p[axes[1]]-(ly+hy)/2)*sy)
        nodes.extend([f'<g transform="translate({x} {y})"><rect width="515" height="300" rx="8" fill="#fff" stroke="#adbfc6"/>',
                      f'<text x="16" y="25" font-size="16" font-weight="700">{html.escape(title)}</text>',
                      f'<text x="16" y="46" font-size="11" fill="#49636f">{"XYZ"[axes[0]]} → · {"XYZ"[axes[1]]} ↑ · {"independent scales for detail" if detail else "equal axis scale"}</text>',
                      '<rect x="13" y="51" width="489" height="174" fill="#f1f6f8"/>'])
        for j,(name,p,color) in enumerate(lines):
            xy=list(map(project,p))
            s=" ".join(f"{a:.3f},{b:.3f}" for a,b in xy)
            nodes.append(f'<polyline points="{s}" fill="none" stroke="{color}" stroke-width="2"/>')
            if name:
                nodes.append(f'<text x="16" y="{241+j*13}" fill="{color}" font-size="11">{html.escape(name)}</text>')
        for j,p in enumerate(points):
            a,b=project(p)
            nodes.append(f'<circle cx="{a:.3f}" cy="{b:.3f}" r="3.5" fill="#263c4b"/>')
            if labels[j]:
                shift=-7 if j%2 else 14
                nodes.append(f'<text x="{min(a+5,440):.3f}" y="{b+shift:.3f}" font-size="10">{html.escape(labels[j])}</text>')
        nodes.append('</g>')
    glass_hit=issuance["Glass mid"]["A"]["point"]
    screen_hit=issuance["stock screen center"]["A"]["point"]
    eyep=hold["stock screen center"]["A"]["point"]
    panel(24,77,"01 · Seated Eye and earlier issued Ray",(2,1),[eye,center_glass,center_screen,eyep],
          ["Eye TWO","","Center THREE","+Z hit"],[
          ("Seated +Z is inside screen but exterior to Glass",[eye,eyep],colors[0]),
          ("Earlier issued Ray reaches the exact screen center",[eye,screen_hit],colors[1]),
          ("Centers share Y=2.4; Eye is .77 below that axis",[center_glass,center_screen],colors[2])])
    panel(561,77,"02 · Separate Glass and screen centers",(2,1),[center_glass,center_screen,glass_hit],
          ["Glass center","screen center","Glass hit"],[
          ("Glass center residual .0113575",[center_glass,glass_hit],colors[1]),
          ("Native surveyed center-to-center axis",[center_glass,center_screen],colors[0]),
          ("Issued historical sightline in the detail",[glass_hit,screen_hit],colors[2])],True)
    panel(24,396,"03 · Native S10–N18 centerline",(2,1),[measure[i]["source_center"] for i in range(10,19)],
          [f"{measure[i]['glyph']}{i}" for i in range(10,19)],[
          ("Current source coordinates · independent of structural U", [measure[i]["source_center"] for i in range(10,19)],colors[0]),
          ("UAT offsets are measured from I11→I16 source centers",[measure[i]["source_center"] for i in [11,16]],colors[1])])
    panel(561,396,"04 · Held Tail and succeeding PRETEND",(2,1),[tail["center"],average(seated_bar),previous_chain["charts"]["A"]["terminal"]],
          ["Wall edge","seated Bar","signed terminal"],[
          ("Same signed terminal position at TURNs 1 and 2",[previous_chain["charts"]["A"]["terminal"],previous_chain["charts"]["A"]["head"]],colors[2]),
          ("The reserved .12 edge lies on the upper Bar in A",[tail["center"],average(seated_bar)],colors[1]),
          ("Shown vertical segment measures the 1.30 Bar shift", [tail["center"],average(seated_bar)],colors[1])])
    (HERE/"plate.svg").write_text("\n".join(nodes+['</g></svg>'])+"\n")


svg()
