"""Source-addressed geometry for the CR-173 Round ONE Atlas RE-PLATINGS."""
import argparse
import json
from math import dist, hypot
from pathlib import Path
import sys

sys.dont_write_bytecode = True
from cr169 import EPS, HERE, read
from cr173 import signed
from plate import BILL, COMPOSITION, ISO, X, Y, Z, Plate, add, box_edges, cross, dot, from_git, mul, sub
from squares import XY, XZ, ZY, closed, turn, unit, window_cut

BUILD = "93b55e5f68ff60c9950417eb110e2a65b72e90a0"
FILED = "cae6b71caddda7cd661166be46011cc7808d03ce"
PLATES = ("A21-common-locality", "A22-curves-in-plan", "D06-three-stitches",
          "D07-crossing-section", "E12-two-pad-frames", "F16-owner-election")


def midpoint(a, b):
    return mul(add(a,b), .5)


def line_hit(a, b, c, d):
    """Intersect finite projected XZ segments and retain their distinct Y values."""
    u,v,w = sub(b,a),sub(d,c),sub(c,a)

    def det(p,q):
        return p[0]*q[2]-p[2]*q[0]

    den=det(u,v)
    if abs(den) < EPS:
        return None
    t,s=det(w,v)/den,det(w,u)/den
    if not(-EPS <= t <= 1+EPS and -EPS <= s <= 1+EPS):
        return None
    p,q = add(a,mul(u,t)),add(c,mul(v,s))
    assert hypot(p[0]-q[0],p[2]-q[2]) < EPS
    return dict(t=t,s=s,first=p,second=q,separation_Y=q[1]-p[1])


def plan_curves(squares, previous, w, ground):
    curves = {f"A04 radius {row['radius']:g}":row["points"] for row in squares["arc"]["curves"].values()}
    curves.update({
        "Fixed SIX 27 to 24":previous["marks"]["fixed_six"]["A"],
        "Elevator":previous["furnishing"]["curvature"]["course"]["A"],
        "Bellows":w["net"]["center_path"]["A"],
        "W HERE outer corner":[turn(w["seat"]["squares"]["here_flat"][2],
                                   w["seat"]["reliable_W"]["A"][0],X,-5*i)
                              for i in range(19)]
    })
    names=list(curves)
    hits=[]
    for i,name in enumerate(names):
        a=curves[name]
        for target in names[i+1:]:
            b=curves[target]
            for j,(p,q) in enumerate(zip(a,a[1:])):
                for k,(r,s) in enumerate(zip(b,b[1:])):
                    cut=line_hit(p,q,r,s)
                    if cut and not any(x["paths"]==[name,target] and dist(x["first"],cut["first"])<EPS
                                       and dist(x["second"],cut["second"])<EPS for x in hits):
                        hits.append(dict(cut,paths=[name,target],indices=[j,k],
                                         signed_read=signed([cut["first"],cut["second"]])))
    separated=[r for r in hits if abs(r["separation_Y"])>EPS]
    elevator=curves["Elevator"]
    winding_repeats=[]
    for i,(first,second) in enumerate(zip(elevator[:9],elevator[8:])):
        assert hypot(first[0]-second[0],first[2]-second[2]) < EPS
        assert abs(second[1]-first[1]-1) < EPS
        winding_repeats.append(dict(ordinal=i,paths=["Elevator","Elevator"],
                                    first=first,second=second,separation_Y=second[1]-first[1],
                                    signed_read=signed([first,second])))
    example=max(separated,key=lambda hit:abs(hit["separation_Y"])) if separated else winding_repeats[4]
    radius=w["toe"]["U_to_W"]
    assert abs(radius-4-2.5*.04-.002338989384047)<EPS
    return dict(curves={n:signed(p) for n,p in curves.items()},intersections=hits,
                example=example,depth_separated=len(separated),repeated_plan_addresses=winding_repeats,
                radial_comparison=dict(FOUR=4,comparison=.04,count=2.5,residual=radius-4-.10,
                                       excess_over_FOUR=radius-4,raw=radius,inverse=-(radius-4),
                                       common_scale=None),
                deposited_history=previous["marks"]["archived_phase"],
                Ground_ring_stations=signed(previous["purchase"]["bases"]),
                reference_axes=dict(W=w["seat"]["reliable_W"],waist=w["seat"]["working_waist"],
                                    pad_directions=ground["pointing"]["directions_A"]),
                physical_common_frame=None)


def loop_states(old, w, things):
    u=old["letters"]["U"]
    center,axes=u["center"],u["basis"]
    first=w["net"]["finite_flat_opening"]["A"]
    width,height=dist(first[0],first[1]),dist(first[0],first[-1])
    assert abs(width-.18)<EPS and abs(height-.14)<EPS

    def A(local):
        return add(center,[dot(row,local) for row in zip(*axes)])

    def local(point):
        return [dot(axis,sub(point,center)) for axis in axes]

    def aperture(depth):
        return [A([x*width/2,y*height/2,depth]) for x,y in ((-1,-1),(1,-1),(1,1),(-1,1))]

    prior=things["upper-loop"]["paths"][0]
    previous_outline=aperture(0)
    successor_outline=aperture(height)
    # The comparison borrows the reported .12 passive square span and .04 ribbon
    # thickness independently, without identifying either with a mounted Needle.
    half=[.06,.02]
    common=[A([x,-height/4,0]) for x in (-width/2,width/2)]

    def control(name,u0,v0,ends):
        ray=[A([u0,v0,depth]) for depth in ends]
        hit=window_cut(*ray,previous_outline)
        back=window_cut(*ray[::-1],previous_outline)
        assert abs(hit["t"]+back["t"]-1)<EPS and dist(hit["point"],back["point"])<EPS
        xy=local(hit["point"])
        margin=min(width/2-abs(xy[0])-half[0],height/2-abs(xy[1])-half[1])
        return dict(name=name,course=signed(ray),signed_direction=unit(sub(*ray[::-1])),
                    hit=hit,inverse=back,footprint_margin=margin,
                    finite_positive=hit["within_segment"] and margin>EPS)

    bore=control("centered bounded comparison",0,0,[-height,height])
    depth=control("same plan point, stop short",0,0,[-height,-height/2])
    tangent=control("tangent footprint",width/2-half[0],0,[-height,height])
    outside=control("center inside, footprint refused",width/2-half[0]/2,0,[-height,height])
    assert bore["finite_positive"] and not any(r["finite_positive"] for r in (depth,tangent,outside))
    assert dist(bore["hit"]["point"],depth["hit"]["point"])<EPS and depth["hit"]["t"]>1
    assert all(dist(local(A(x)),x)<EPS for x in ([0,0,0],[width/2,height/2,0],[0,0,height]))
    return dict(source_preceding_R=dict(path=signed(prior),gap=dist(prior[0],prior[-1]),
                                       Letter=signed(things["letter"]["paths"][0]),
                                       Needle=signed(things["needle"]["paths"][0]),
                                       Doll=signed(things["doll"]["paths"][0]),
                                       closed_opening=None),
                selected_stitch=dict(center=signed([center]),basis=axes,local_displacement=half,
                                     common_comparison=signed(common),common_material_identity=None),
                stages=[
                    dict(order=1,office="Preceding Stitch furnishes its loop",registered_R=signed(prior)),
                    dict(order=2,office="Retained opening at common Stitch",common=signed(common),
                         borrowed_rectangle=signed(previous_outline)),
                    dict(order=3,office="Succeeding Stitch through retained loop",common=signed(common),
                         retained=signed(previous_outline),passage=bore,successor_opening=signed(successor_outline))
                ],
                finite_controls=[bore,depth,tangent,outside],
                source_toe=w["toe"]["native_identities"], four_toes=w["toe"]["native_toes"],
                held_flaps=w["toe"]["detached"],
                eyes=dict(filed_eye=signed([old["optical"]["seated_eye"]]),
                          modeled_pair=signed(old["optical"]["trial_two_eye_origins"]),
                          equal_plane=old["optical"]["equal_image"],
                          authored=["I26","I27"],civic=["I11","I16"],physical_bindings=None),
                measured_inner_gap=w["toe"]["inner_native_miss"],
                chord_to_U=u["closest_U_residual"],
                equation_controls=dict(normalized_center=.50,outgoing=.52,displaced_gap=u["displaced_gap"]),
                authored_adjacency=w["toe"]["authored"], material_turn=None)


def pads(squares, ground, cloth):
    sheet=squares["squares"]
    raw=ground["comparison"]
    a,b=ground["pointing"]["directions_A"]
    assert abs(dot(a,b)-1)<EPS
    copies={name:dict(corners=signed(sheet[key]["corners"]),center=sheet[key]["center"],
                       frame=sheet[key]["basis"],pointing=signed([sheet[key]["center"],
                                                               add(sheet[key]["center"],direction)]))
            for name,key,direction in (("HERE","here_flat",a),("THERE","there_prepared",b))}
    for entry in copies.values():
        basis=entry["frame"]
        assert abs(dot(cross(*basis[:2]),basis[2])-1)<EPS
    ground_post=ground["ground_first"]["selected"]["post"]
    projection_post=ground["projection_first"]["post"]
    delta=sub(projection_post[0], [ground_post[0][0],0,ground_post[0][2]])
    assert dist(delta,raw["post_delta"])<EPS
    assert dist(delta,[0,0,0])>5
    supports=cloth["cloth"]["A"]["purchases"]
    assert abs(dist(supports[0],supports[1])-.96)<EPS
    assert abs(dist(supports[0],supports[-1])-.22)<EPS
    assert all(dist(p,q)<EPS for p,q in zip(signed(supports)["B"],cloth["cloth"]["B"]["purchases"]))
    transport=cloth["collars"]["A"]["cupToCollar"]
    reverse=cloth["collars"]["B"]["cupToCollar"]
    assert transport["inverseResidual"]<EPS and reverse["inverseResidual"]<EPS
    assert all(dist(p,q)<EPS for p,q in zip(signed(transport["transported"])["B"],reverse["transported"]))
    for origin,basis in ((transport["cup"],transport["cupBasis"]),(transport["collar"],transport["collarBasis"])):
        assert abs(dot(cross(*basis[:2]),basis[2])-1)<EPS
    return dict(pads=copies,ground_first=dict(post=signed(ground_post),local=ground["ground_first"]["selected"],
                                            rails=ground["ground_first"]["posts"]),
                Bellows_first=dict(post=signed(projection_post),slices=ground["projection_first"]["slices"],
                                   FIVE=ground["projection_first"]["source_five"]),
                signed_post_delta=delta,ground_return=mul(delta,-1),independent=raw,
                direction_dot=dot(a,b),inverted_direction_dot=dot(a,mul(b,-1)),
                cylinder_margins=[-.807887,1.418861,.450490,-1.301163],
                Cup=signed([cloth["cup"]]),Cloth=signed(supports),Cloth_source=cloth["cloth"]["A"]["source"],
                Collar_transport=dict(A=transport,B=reverse),Collar_loaded=None,
                angle_offices=dict(regarding=180,projectioning=135,PRETEND_seventh=45,appointed_seventh=35.264389683,
                                   analytic_Bellows=[0,12,24,36]),
                discrete_TURN_clocking=None, actual_mount=None)


def generate(out,d):
    s,p,l,c,h,o=(d[key] for key in ("whole","plan","loop","crossing","pads","owners"))
    page=Plate(PLATES[0],"The common Atlas locality","Source dimensions · signed A and B · own owner frames")
    for name,chart_key,plane in (("View A · plan","A",XZ),("View B · signed elevation","B",(X,(0,0,-1)))):
        page.drawing(name,[
            ("World EIGHT and pillar","reference",[q[chart_key] for q in s["theatre"]]),
            ("Groundward and Posts","source",[q[chart_key] for q in s["groundward"]]),
            ("Prepared Pad Squares","comparison",[closed(v["corners"][chart_key]) for v in h["pads"].values()]),
            ("Monitor and Seat","focus",[q[chart_key] for q in s["stock"]]),
            ("COB and Eye reference","hold",[q[chart_key] for q in s["eyes"]])],plane,287)
    page.note("Dimensioned frame","World EIGHT is 8 × 8 × 8 EX-TENTS. Ground-first Post length is 7 in its detached study. HERE and prepared THERE retain their ordered 4 × 4 frames.")
    page.note("Two charts of one source","A uses +Y UP. B uses −Z UP. The independent owner frames below have their own origins and local resources.")
    for name,owner in s["owner_comparisons"].items():
        page.drawing("Owner "+name+" · own frame",[
            ("Local prepared corners","source",[closed(owner["corners"])]),
            ("Own Ground and chair","focus",[[owner["G"],owner["chair"]]])],ISO,160)
    page.finish(out,"World EIGHT · Groundward Posts · source owner-local specimens")

    page=Plate(PLATES[1],"Curves in plan","Ordered source samples · XZ projection · signed depth control")
    page.drawing("Common A · ordered plan traces",[
        ("A04 FOUR, SIX and EIGHT","source",[r["A"] for k,r in p["curves"].items() if k.startswith("A04")]),
        ("Elevator and Bellows","comparison",[p["curves"][k]["A"] for k in ("Elevator","Bellows")]),
        ("Fixed SIX 27 to 24","focus",[p["curves"]["Fixed SIX 27 to 24"]["A"]]),
        ("W corner and Ground pins","reference",[p["curves"]["W HERE outer corner"]["A"]]+[[v] for v in p["Ground_ring_stations"]["A"]]),
        ("Projected crossings","hold",[[r["first"]] for r in p["intersections"]+p["repeated_plan_addresses"]])],XZ,300)
    page.drawing("Companion section of one crossing",[
        ("Source path 1","source",[p["curves"][p["example"]["paths"][0]]["A"]]),
        ("Second source path","comparison",[p["curves"][p["example"]["paths"][1]]["A"]]
         if p["example"]["paths"][0]!=p["example"]["paths"][1] else []),
        ("Signed depth difference","hold",[p["example"]["signed_read"]["A"]])],ZY,235)
    page.note("FOUR and .04","FOUR stands. The raw remainder is .102338989, with a separate .04 office. Ordered sources give a layered plan with depth-separated repeated addresses.")
    page.finish(out,"A04 · CR-166 Elevator · Fixed SIX · Macaroni · W")

    page=Plate(PLATES[2],"Three Stitching states","Held U13 · preceding loop · succeeding Purchase")
    r=l["source_preceding_R"]; p2,p3=l["stages"][1:]
    page.drawing("1 · the filed R carriage loop",[
        ("Three retained loop samples","source",[r["path"]["A"]]),
        ("Letter R and Doll anchor","focus",[r["Letter"]["A"],r["Doll"]["A"]])],ZY,165,metric=False)
    page.drawing("2 · held opening and common Stitch",[
        ("Borrowed finite outline","source",[closed(p2["borrowed_rectangle"]["A"])]),
        ("Common Stitch comparator","focus",[p2["common"]["A"]]),
        ("Invariant U13","comparison",[l["selected_stitch"]["center"]["A"]])],ISO,184,metric=False)
    page.drawing("3 · succeeding and held predecessor",[
        ("Preceding opening held","source",[closed(p3["retained"]["A"])]),
        ("Succeeding through course","focus",[p3["passage"]["course"]["A"]]),
        ("Proposed successor opening","comparison",[closed(p3["successor_opening"]["A"])]),
        ("Same projection, short depth","hold",[l["finite_controls"][1]["course"]["A"]])],ISO,203,metric=False)
    flap=l["held_flaps"]
    page.drawing("Outer Toes, held Stitch and exact Return",[
        ("Civic Toe comparators","reference",[[p] for p in l["four_toes"]["A"]]),
        ("U13 invariant","source",[l["selected_stitch"]["center"]["A"]]),
        ("Head outer Toe trace","focus",[[v["toes"]["A"][0] for v in flap[1]["sweep"]]]),
        ("Tail outer Toe trace","comparison",[[v["toes"]["A"][3] for v in flap[2]["sweep"]]])],ISO,220)
    page.note("Finite control only","The filed R path has open endpoints. An independently borrowed rectangle tests the relation without assigning a material loop, receiver or TURN.")
    page.finish(out,"R carriage loop · civic U13 · Bellows finite opening")

    page=Plate(PLATES[3],"The Crossing in section","Original two bends · exact paired-elbow specimen · stock")
    specimen=c["paired"]["same"]["courses"]
    tab=c["tab_comparators"]
    page.drawing("A · Tab and aperture source comparisons",[
        ("Regarding Square","source",tab["square"]),
        ("Fixed Slate","reference",tab["slate"]),
        ("Pointing and aperture line","focus",[[tab["pointing"][0][0],tab["aperture"][0][0]]]),
        ("Cage face comparator","comparison",tab["cage"]),
        ("Prepared Net opening","hold",[closed(c["net"]["finite_flat_opening"]["A"])])],ISO,230)
    page.drawing("Workshop-local · ORDINARY and UP-OVER",[
        ("ORDINARY","source",[specimen["ordinary"]["centerline"]]),
        ("UP-OVER","comparison",[specimen["up_over"]["centerline"]]),
        ("Shared return point","focus",[[specimen["ordinary"]["return"]]])],ISO,234)
    page.drawing("Atlas A · finite Net section and Tip",[
        ("Curved Bellows sections","comparison",[closed(r["section"]["A"]) for r in c["net"]["station_records"]]),
        ("Monitor stock","source",box_edges(c["net"]["stock"])),
        ("Standing COB Tip ray","hold",[c["net"]["COB_standing_directed"]["A"]])],ZY,241)
    page.drawing("Fixed Seat, two Hip Points and optical sources",[
        ("Seat and Hip anchors","source",[[c["seat"]["seat"],c["seat"]["XT"],c["seat"]["YT"]]]),
        ("Two modeled Eye origins","focus",[[p] for p in l["eyes"]["modeled_pair"]["A"]]),
        ("Standing COB Tip","comparison",[c["net"]["COB_standing_directed"]["A"]]),
        ("Inherited W","reference",[c["seat"]["reliable_W"]["A"]])],ISO,205)
    page.note("Separate angular offices","The inaugural Tab and aperture precede two approximately 45° bearings and the 90° elbow. The two workshop courses retain their own return and the negative neighbor control.")
    page.finish(out,"Inaugural Approach · paired workshop · existing Netting")

    page=Plate(PLATES[4],"Two Lily Pad frames","Ground-first and Bellows-first · prepared Cup and Cloth")
    page.drawing("Independent Post and Pad placements",[
        ("Ground-first post","source",[h["ground_first"]["post"]["A"]]),
        ("Bellows-first post","comparison",[h["Bellows_first"]["post"]["A"]]),
        ("Prepared Squares","reference",[closed(x["corners"]["A"]) for x in h["pads"].values()]),
        ("Same-directed pointing","focus",[x["pointing"]["A"] for x in h["pads"].values()])],ISO,260)
    page.drawing("Valve, Cup and four Cloth purchases",[
        ("Filed Pan Valve","reference",s["valve"]),
        ("Rear Cup to Collar","focus",[[h["Cup"]["A"][0],h["Collar_transport"]["A"]["collar"]]]),
        ("Cloth corner order","source",[closed(h["Cloth"]["A"])]),
        ("Transported Cloth","comparison",[closed(h["Collar_transport"]["A"]["transported"])])],ZY,222)
    page.note("Distinct frames","Same-direction arrow dot is +1. Post bases remain 5.010339 apart. The 180° Regarding, 135° Projectioning and SEVENTH keep their own references.")
    page.finish(out,"CR-164 offsetting · CR-168 Squares · CR-141 Sail Cloth")

    page=Plate(PLATES[5],"Two owners and RE-STEP","Fixed survey · election and supported carriage")
    page.drawing("A · eight surveyed ROOMING courses",[
        ("Survey feet to FIVE","source",[[r["foot"],o["FIVE"]] for r in o["rows"]]),
        ("Particular Door to own pin","comparison",[r["groundward"]["course"]["A"] for r in o["rows"]]),
        ("Fixed FIVE and centers","focus",[[o["FIVE"]],[o["G"]],[o["W"]]])],XZ,282)
    page.drawing("A · Framing and referenced Tails",[
        ("Seat-back and Gauge ray","hold",list(box_edges(o["framing"]["stock"]))+[o["framing"]["gauge"]["A"]]),
        ("A original Tail","source",[o["tails"]["A"]["A"]]),
        ("B detached Tail control","comparison",[o["tails"]["B_presented_in_A"]["A"]]),
        ("Historical Hailing comparison","reference",[o["hailing"]["A"]])],ISO,250)
    page.drawing("Bar scan and fixed-SIX comparison",[
        ("Bar −5 and +5","source",[o["Bar"][name]["points"] for name in ("-5","5")]),
        ("Fixed SIX · 27 to 24","comparison",[o["fixed_SIX"]["A"]]),
        ("Both prepared mark sites","focus",[o["marks"][0]["plotted_addresses"]["A"]])],ISO,222)
    page.note("Elected phases and custody","Hailing, each owner’s File and TERM, and the elected receipt keep their own source. A filed phase and a zero-carried result yield no supported 27 TO 24.")
    page.finish(out,"CR-173 source survey · W seam · two Marks and Framing")


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("native",type=Path)
    parser.add_argument("--out",type=Path,default=HERE)
    args=parser.parse_args()
    native=json.loads(args.native.read_text())
    squares=read("squares-evidence.json")
    p=read("cr173.json")
    w=read("cr173-w-seam.json")
    old=read("cr170.json")
    g=from_git("23a82950f9a701bfd45e42263dedb5a55a058925", BILL+"cr164-ground/evidence.json")
    things={x["id"]:x for x in from_git(BUILD,COMPOSITION)["things"]}
    pairs=native["elbows"]
    assert pairs["previous"]["clearance"]<0<pairs["same"]["clearance"]
    assert pairs["same"]["curvature_measurements"]["whole_course_max_difference"]>0
    assert abs(pairs["same"]["curvature_measurements"]["local_elbow_max_difference"])<EPS
    prior=p["furnishing"]
    data=dict(
        whole=dict(theatre=[signed(q) for k in ("world","groundward-column") for q in things[k]["paths"]],
                   groundward=[signed(r["post"]) for r in g["ground_first"]["posts"]],
                   stock=[signed(q) for k in ("monitor","seat") for q in things[k]["paths"]],
                   eyes=[signed([w["seat"]["eye"]]),w["net"]["COB_standing_directed"]],
                   valve=things["pan"]["paths"],
                   owner_comparisons=squares["squares"]["owners"]),
        plan=plan_curves(squares,p,w,g),
        loop=loop_states(old,w,things),
        crossing=dict(paired=pairs,net=w["net"],seat=w["seat"],theatre_outline=native["theatre"],faces=dict(exterior_offices=6,interior_offices=2,
                      bounded_solid=None), stages=["appointed relationship","pivot and Regarding","PUFFING","POOFING"],
                      tab_comparators={k:things[k]["paths"] for k in ("square","slate","aperture","pointing","cage")},
                      shaft=things["needle"]["paths"],
                      diagonals=w["seat"]["diagonals"],halves=w["seat"]["halves"],
                      first_interference=[r["contacts"][0] for r in w["toe"]["W_trials"]],
                      apron_interference=[r["swept_stock"][:3] for r in w["toe"]["apron_trials"]]),
        pads=pads(squares,g,native),
        owners=dict(rows=p["purchase"]["rows"],FIVE=p["purchase"]["FIVE"],G=p["purchase"]["G"],
                    W=p["purchase"]["W"],framing=prior["framing"],tails=prior["owner_reference"],
                    hailing=prior["curvature"]["course"],marks=p["marks"]["detached_pairs"],
                    Bar=w["bar"]["native_scans"],fixed_SIX=p["marks"]["fixed_six"],
                    prepared_framing_angle_office="same occurrence still required",
                    actual_27_to_24=p["marks"]["qualified_27_to_24"],new_acquisition=None,
                    evidence=dict(Gobbs=FILED,Head_A="d431615a5d6dd4492dbc829a5504f5ab4c323ab6",
                                  Tail_B="a56f086b03045e7caaad0eab588da53e0018d885",
                                  XXV="13697a8a7a3ff56a743c07811649b5fc4c50ce54")))
    generate(args.out,data)
    (args.out/"cr173-re-platings.json").write_text(json.dumps(data,indent=2,ensure_ascii=False,sort_keys=True)+"\n")


if __name__=="__main__":
    main()
