"""Read-only comparisons for the CR-171 Round ONE Platings."""
import argparse
import csv
from itertools import permutations
import json
from math import acos, atan2, degrees, dist, hypot, radians, tan
from pathlib import Path
import sys

sys.dont_write_bytecode = True
from cr169 import HERE, EPS, at, read, stock_clip
from plate import ISO, Y, Plate, add, box_edges, cross, dot, mul, sub
from squares import XZ, ZY, chart, closed, plane_cut, unit

PLATES = ("A18-eight-offers", "C07-purchasing-angle", "E10-matched-ninth", "F11-seventh-oag", "G08-detents")


def angle(a, b):
    return degrees(acos(max(-1., min(1., dot(unit(a), unit(b))))))


def plan(previous, native):
    feet = [row["post"][0] for row in previous["rows"]]
    bases = previous["gallery"]["ring"]["bases"]
    g = native["straight_six"][0]
    w = previous["groundward"]["w"]
    matrix = [[dist(foot, base) for base in bases] for foot in feet]
    best = min(permutations(range(8)), key=lambda order: sum(row[order[i]] for i, row in enumerate(matrix)))
    assert best == (7, 6, 5, 4, 3, 2, 1, 0)
    rows = []
    for i, row in enumerate(previous["rows"]):
        near = min(range(8), key=matrix[i].__getitem__)
        assert near+1 == row["nearest"] and abs(dist(g, feet[i])-4.60) < EPS
        assert row["course"][::-1] == row["reverse"]
        rows.append(dict(rooming=row["id"], foot=feet[i], nearest=near+1, assignment=best[i]+1,
                         gaps=matrix[i], bearing=previous["gallery"]["rows"][i]["yaw"],
                         course=row["course"], reverse=row["reverse"], post=row["post"],
                         five_residual=row["five_gap"], signed=chart(row["course"], native["charts"])))
    center, five = previous["fifth"]["course"]
    return dict(rows=rows, bases=bases, G=g, W=w, ground_W=at(w, 0),
                ring_gaps=[dist(at(w, 0), b) for b in bases],
                detached_total=sum(matrix[i][best[i]] for i in range(8)), extra_06=matrix[5][2]-matrix[5][1],
                table_center=center, FIVE=five, five_over_rim=dist(at(five, 0), at(center, 0))-1.5,
                bar=read("head-tail-evidence.json")["circle"], O2_to_O3_mount=None)


def purchase(survey, tail, native):
    first, last = tail["tail"]
    incoming = unit(sub(last, first))
    recorded = tail["extrapolated_door"]["door_cut"]
    c, foot = recorded["point"], survey["rows"][0]["foot"]
    pointer = sub(foot, c)
    horizontal = hypot(pointer[0], pointer[2])
    down = -pointer[1]
    vertical = mul(Y, -1)
    equal = add(at(pointer, 0), mul(Y, -horizontal))
    opposed = add(at(pointer, 0), mul(Y, horizontal))
    direct = plane_cut(last, add(last, incoming), foot, Y)
    assert abs(angle(equal, vertical)-45)<EPS and abs(angle(opposed, vertical)-135)<EPS
    assert abs(dot(pointer, recorded["basis"][-1]))<EPS
    assert abs(angle(pointer, vertical)-angle(mul(pointer, -1), Y))<EPS
    path = [first,last,c,foot,*survey["rows"][0]["post"][1:]]
    uv = recorded["normalized_uv"]
    return dict(filed=[first,last], extended=[last,c], c=c, foot=foot, vector=pointer,
                horizontal=horizontal, down=down, length=dist(c,foot), down_excess=down-horizontal,
                angle=degrees(atan2(horizontal,down)), complement=angle(pointer,at(pointer,0)),
                incoming_angle=angle(incoming,vertical), turn_in=angle(incoming,pointer),
                turn_out=angle(pointer,Y), exact=add(c,equal), opposed=add(c,opposed),
                straight_ground=direct, ground_miss=dist(direct["point"],foot),
                vertical_trial=[c,at(c,3)], all_tail_cuts=tail["posts"], forward=path, inverse=path[::-1],
                signed=chart(path,native["charts"]), actual_file_pose=None,
                surveyed_UV=uv, surveyed_size=recorded["size"], detached_four_UV=mul(uv,4),
                mounted_FOUR_to_survey=None)


def pose(eye,target,marks):
    forward=unit(sub(target,eye))
    right=unit(cross(forward,Y))
    up=cross(right,forward)
    field=tan(radians(22))
    result={}
    for name,point in marks.items():
        v=sub(point,eye)
        x,y,z=(dot(v,axis) for axis in (right,up,forward))
        uv=[.5*(1+x/(field*z)),.5*(1-y/(field*z))] if abs(z)>EPS else None
        result[name]=dict(point=point, depth=z, uv=uv, visible=z>=.025 and max(abs(x),abs(y))<=field*z)
        if uv:
            returned=add(eye,add(mul(forward,z),add(mul(right,(2*uv[0]-1)*field*z),
                                                   mul(up,(1-2*uv[1])*field*z))))
            assert dist(returned,point)<EPS
    return dict(eye=eye,target=target,marks=result,fov=44,axes=[right,up,forward])


def compare_views(native,previous,survey):
    perch=native["perch"]
    eye=perch["groundward"]["eye"]
    marks={f"Flat {i}":p for i,p in enumerate(perch["readable"]["corners"],1)}
    marks.update({"Flat center":perch["origin"],"W":survey["W"],
                  "Surveyed inlet":previous["election"]["fixed_inlet"],"FIVE":survey["FIVE"]})
    comparisons=[]
    for a,b in (("ROOMING/02","ROOMING/03"),("ROOMING/06","ROOMING/07")):
        order=[a,b,a]
        frames=[]
        for key in order:
            threshold=native["views"][key]["regarding"]["toward"]
            frames.append(pose(eye,threshold,{**marks,"Elected threshold":threshold}))
        assert frames[0]==frames[2] and frames[0]!=frames[1]
        comparisons.append(dict(order=order,poses=frames,turn_delta=0,
                                bearing_change=angle(frames[0]["axes"][2],frames[1]["axes"][2])))
    return dict(comparisons=comparisons,ninth=pose(eye,perch["origin"],marks),marks=marks,
                installed_NINTH_to_Door=None)


def station(native,previous):
    vii,viii=native["regions"]
    assert vii["points"][-1]==viii["points"][0]
    path=vii["points"][:4]
    intervals=[dict(source=i,delta=sub(b,a),length=dist(a,b)) for i,(a,b) in enumerate(zip(path,path[1:]),24)]
    assert all(item["length"]<1 for item in intervals)
    center=at(native["straight_six"][0],path[0][1])
    radius=dist(center,path[0])
    phases=[angle(sub(p,center),sub(q,center)) for p,q in zip(path,path[1:])]
    assert all(abs(dist(center,p)-radius)<EPS for p in path)
    assert all(abs(degrees-11.25)<EPS for degrees in phases)
    offer,back=native["gauge_forward"],native["gauge_back"]
    assert all(abs(v+back["offset"][k])<EPS for k,v in offer["offset"].items())
    source=native["gauge"]["section"]
    stock=previous["gallery"]["body_stock"]["cb:seat-back"]
    cut=stock_clip(source,stock)
    reverse=stock_clip(source[::-1],stock)
    assert abs(cut["entry"]+reverse["exit"]-1)<EPS and abs(cut["exit"]+reverse["entry"]-1)<EPS
    assert native["stage_at_rest"] is None and offer["mounted_gauge"] is None and native["turn"] is None
    samples=read("squares-evidence.json")["arc"]["curves"]
    a04={name:samples[f"gauge-{name}-x"]["inverse_A"][12] for name in (4,6,8)}
    gauge_plane=plane_cut(*source,a04[6],Y)
    gauge_plane_return=plane_cut(*source[::-1],a04[6],Y)
    assert abs(gauge_plane["t"]+12.9)<EPS and abs(gauge_plane_return["t"]-13.9)<EPS
    assert dist(gauge_plane["point"],gauge_plane_return["point"])<EPS
    optics=previous["optical"]
    old=read("cr169-evidence.json")
    return dict(regions=native["regions"],course=path,reverse=path[::-1],intervals=intervals,
                length=sum(x["length"] for x in intervals), radius=radius, phases=phases,
                circular_length=radius*radians(sum(phases)),signed=chart(path,native["charts"]),
                a04=a04,gauge_plane=gauge_plane,gauge_plane_return=gauge_plane_return,
                full_vii_A=native["seventh_A"],full_vii_B=native["seventh_B"],six=native["six"],
                blocked24=native["native_24"],seam28=vii["points"][-1],w_seam=native["seam"]["seam"],
                gauge=source,cut=cut,reverse_cut=reverse,blocked=(cut["exit"]-cut["entry"])*dist(*source),
                offer=offer,return_offer=back,actual_qualified_mark=None,
                positive_FOUR=optics["r59_joined"],outside_FOUR=optics["native"]["four"]["off_face"],
                two_pan_strikes=[old["gallery"]["u3_vertical"],old["gallery"]["eye_axle_hits"]],
                native_U3=old["gallery"]["u3"],seventh_elevation=35.264389683,variance=-9.735610317)


def detents():
    return dict(rail=read("view-b-evidence.json")["detent"], paired_closure=None, measured_tone=None,
                inaugural="Completed inherited NAV; course and distance; THUNK in instructioning",
                drawer="CH/COB composed, p=1; explicit release keeps progress",
                click="Same eligible authorized sweep reply; DOM text; idempotent on replay",
                sounding="Separate elected profile; native SensoryRegarding.ratio and audio renderer",
                controls={"one_only":"unpaired", "inaugural_plus_midpoint":"drawer still traveling",
                          "opposed_bearing":"no physical common registration", "held":"no engagement",
                          "return":"no replay or repeated text event"})


def square(plate,name,view):
    plate.text(24,plate.y,name,"label")
    top,left,size=plate.y+14,95,310
    plate.rect(left,top,size,size,"frame")
    def canvas(mark):
        u,v=mark["uv"]
        return left+size*u,top+size*v
    flat=[view["marks"][f"Flat {i}"] for i in range(1,5)]
    if all(p["visible"] for p in flat):
        plate.poly(closed([canvas(p) for p in flat]),"#235880")
    labels=[]
    for name,color in (("Flat center","#235880"),("W","#674480"),("Surveyed inlet","#176357"),("FIVE","#ac4629"),("Elected threshold","#67645c")):
        p=view["marks"].get(name)
        if p and p["visible"]:
            plate.poly([canvas(p)],color)
            labels.append(name)
    plate.y=top+size+31
    plate.note("Visible surveyed marks",", ".join(labels) if labels else "The named points lie outside this square.")
    inlet=view["marks"]["Surveyed inlet"]
    seam=view["marks"]["W"]
    plate.note("Signed depths",f"Inlet {inlet['depth']:+.6f} and W {seam['depth']:+.6f} EX-TENTS. Negative depth lies behind the pupil.")


def draw(data,out):
    q,p,v,s,d=(data[k] for k in ("plan","purchasing","views","station","detents"))
    rows=q["rows"]
    sheet=Plate(PLATES[0],"EIGHT offers around a fixed Seat","Independent Groundward centers and supplied FIVE")
    sheet.drawing("A · Groundward plan",[
        ("EIGHT surveyed courses","source",[r["course"][:3] for r in rows]),
        ("Ring radius 1.50","comparison",[closed(q["bases"])]),
        ("G to projected W","focus",[[q["G"],q["ground_W"]]]),
        ("Table to supplied FIVE","source",[[q["table_center"],q["FIVE"]]]),
        ("Nearest /06 and /07 to 02","hold",[[r["foot"],q["bases"][1]] for r in rows[5:7]])],XZ,290)
    sheet.drawing("The original independent circle planes",[
        ("Bar radius TWO","source",[q["bar"]["bar"]["rim"]]),
        ("Groundward radius 1.50","comparison",[q["bar"]["ground"]["rim"]]),
        ("K and W","focus",[[q["bar"]["bar"]["center"]],[q["W"]]])],ISO,240)
    sheet.note("Fixed survey and reversible offers","/06 and /07 share nearest Ring 02. The one-to-one assignment totals 25.317482355. It keeps all eight standing offers without electing a mounted join.")
    sheet.note("Table view","FIVE lies 2.449490 from Table center in plan, outside the 1.50 rim. A new tray or Doll mounting requires its own registration.")
    sheet.finish(out,"Native Gallery and Ring · independent K circle · paired historical Regardings")

    sheet=Plate(PLATES[1],"Purchasing Angle at Door /01","Signed Tail beyond its finite end · Pointer to the fixed Foot")
    for plane,title in ((XZ,"Groundward plan"),(ZY,"Vertical section")):
        sheet.drawing(title,[
            ("Finite authored Tail","source",[p["filed"]]),
            ("Extended cut at C","comparison",[p["extended"]]),
            ("Pointer C→F","focus",[[p["c"],p["foot"]]]),
            ("Straight UP axis miss","hold",[p["vertical_trial"]]),
            ("Actual fixed Post","source",[rows[0]["post"]]),
            ("Exact and opposed 45°","reference",[[p["c"],p[k]] for k in ("exact","opposed")])],plane,256)
    sheet.note("Signed departure","44.460823° from DOWN. Horizontal .280509161, DOWN .285838889. Reverse from the Foot gives the same angle from UP. The detached turn into the +Y Post is 135.539177°.")
    sheet.note("Keep the material receiver open","The straight Tail misses the fixed Foot at Ground. The cut, Pointer, Foot and rising Post describe a geometrical chain. The installed File File pose and supported joints are unavailable.")
    sheet.finish(out,"Filed Tail CR-170 · surveyed /01 Door · independent title FOUR-by-FOUR")

    sheet=Plate(PLATES[2],"The same NINTH marks","Fixed seated Eye · software ROOMING aims and exact Return")
    for comparison in v["comparisons"]:
        for label,key,view in zip(("Entry","Comparison","Restored"),comparison["order"],comparison["poses"]):
            square(sheet,label+" · "+key,view)
    square(sheet,"Registered NINTH Flat pose",v["ninth"])
    sheet.note("Two independent address systems","The ordinary ROOMING aims reproject the same fixed marks, while the dedicated NINTH Flat has its own source pose. The appointed O2 and O3 still need identity and receiver binding.")
    sheet.finish(out,"CardThreshold.gallery_rotation · native NinthPerch · square 44° software projection")

    sheet=Plate(PLATES[3],"SEVENTH stations and OAG","Three Native VII intervals · separate Pan Station 24")
    vii,viii=s["regions"]
    sheet.drawing("Fixed SIX and the VII→VIII boundary",[
        ("Native VII 24→28","source",[vii["points"]]),
        ("24→27 and node marks","focus",[s["course"],*[[point] for point in s["course"]]]),
        ("VIII from station 28","comparison",[viii["points"]]),
        ("Fixed SIX","reference",list(box_edges(s["six"])))],ISO,240)
    marks=[s["offer"]["charts"]["A"][k] for k in ("from","toward")]
    sheet.drawing("Table reference and Gauge plane",[
        ("Offered marked slope","focus",[marks]),
        ("Gauge return ray","comparison",[s["gauge"]]),
        ("Blocked Pan Station 24","hold",[[s["blocked24"]["point"]]]),
        ("Native R59 FOUR","source",[s["positive_FOUR"]]),
        ("W SEAM","reference",[s["w_seam"]])],ZY,245)
    sheet.note("What is available","Three sampled chords each measure .254845 EX-TENT. The radius-1.30 arc develops .765763209 overall. Table center to support 1 reverses all signed components. The Gauge crosses .066900188 EX-TENT of Seat-back. The acquired same-occurrence mark remains open.")
    sheet.finish(out,"Floatationing Native VII source · separate ClaspedSections Pan refusal · native OAG Table references")

    sheet=Plate(PLATES[4],"The two detent antecedents","Historical locks, modern text and the open paired Tone")
    phases=d["rail"]["phases"]
    sheet.drawing("Round FOUR rail at slot 4.1",[
        ("Filed travel sequence","source",[[r["point"] for r in phases]]),
        ("Intermediate, still traveling","comparison",[[phases[1]["point"]]]),
        ("Completed p=1","focus",[[phases[2]["point"]]])],ISO,236)
    sheet.note("Completed-motion THUNK","Inaugural native guard reads the inherited appointed course and endpoint distance. Historical THUNK belongs to completed motion.")
    sheet.note("Drawer and receipt CLICK","The drawer holds at p=1 after both sides are composed. Release retains its progress. The native local CLICK is a separate eligible sweep-reply text readback.")
    sheet.note("The paired Tone remains YELLOW","Opposed bearing, mismatched phase and deliberate withholding furnish no same-occurrence pair. A separately elected software sound has its own profile and source.")
    sheet.finish(out,"Inaugural and Round FOUR instructionings · pure reducers · native sweep receipt display")


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("native",type=Path)
    parser.add_argument("--out",type=Path,default=HERE)
    args=parser.parse_args()
    args.out.mkdir(parents=True,exist_ok=True)
    native=json.loads(args.native.read_text())
    prior=read("cr169-footing.json")
    q=plan(prior,native)
    data=dict(plan=q,purchasing=purchase(q,read("cr170.json")["rodding"],native),
              views=compare_views(native,prior,q),station=station(native,prior),detents=detents(),seal=native["seal"])
    draw(data,args.out)
    (args.out/"cr171.json").write_text(json.dumps(data,indent=2,sort_keys=True)+"\n")
    keys=("rooming","bearing","nearest","assignment","gaps","five_residual","course","reverse")
    with (args.out/"cr171-roomings.csv").open("w",newline="") as stream:
        writer=csv.writer(stream,lineterminator="\n")
        writer.writerow(keys)
        for row in q["rows"]:
            writer.writerow(json.dumps(row[k],separators=(",",":")) if isinstance(row[k],list) else row[k] for k in keys)


if __name__=="__main__":
    main()
