"""CR-172 source readback for first touch, signed remainders and the PRETENDING Bar."""
import argparse
from fractions import Fraction
import json
from math import atan2, cos, degrees, dist, hypot, pi, radians, sin, sqrt, tan
from pathlib import Path
import sys

sys.dont_write_bytecode = True
from cr169 import EPS, HERE, at, read, stock_clip
from plate import ISO, X, Y, Z, Plate, add, box_edges, cross, dot, from_git, mul, sub
from squares import XY, XZ, ZY, chart, closed, plane_cut, reciprocal_window, turn, unit

PLATES = ("A19-first-touch", "B10-half-remainders", "C08-purchasing-reference",
          "F12-bar-return", "G09-footing-detents", "E11-monitor-offset")
GESTURES = "1d0b4f98289e839b04d683faec00c4c4cf3cff9a"
HEAD = "25bc6e874fff329ce69e341a1a1abd8eff822731"
TAIL = "382d981f923f7497448910d6b6b2bc39f69568c1"
GOBBS = "f8499fd1d74852bbfcbb7f8b52b3836100c6cba0"


def trace(points, marks):
    steps = [dict(delta=sub(b,a), length=dist(a,b)) for a,b in zip(points,points[1:])]
    return dict(A=points,inverse=points[::-1],signed=chart(points,marks),
                length=sum(step["length"] for step in steps),steps=steps)


def first_touch(native, prior, earlier):
    archive = from_git(GESTURES,"docs/architecture/inspectioning/earlene-threshold-gestures/rehearsal.json")
    assert all(case["returnedAtRestWithStandingHeld"] and case["surveyedDoorAndProspectiveLock"]
               for case in archive["cases"])
    ordinary = from_git(GOBBS,"docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr171-working-appliance-a-b.json")
    archived = ordinary["ordinary"]
    assert archived["a"]["restored"] and archived["a"]["input"] == "keyboard"
    assert archived["b"]["restored"] and archived["b"]["input"] == "touch"
    c = prior["purchasing"]["c"]
    door = read("cr169-footing.json")["rows"][0]["door"]
    eye = native["rooming_view"]["eye"]
    display_plane = prior["views"]["ninth"]
    forward = unit(sub(native["rooming_view"]["toward"],eye))
    right = unit(cross(forward,Y))
    up = cross(right,forward)
    fov = tan(radians(22))
    ray = sub(c,eye)
    lateral,height,depth = (dot(ray,axis) for axis in (right,up,forward))
    uv = [.5*(1+lateral/(depth*fov)), .5*(1-height/(depth*fov))]
    assert all(0<u<1 for u in uv)

    def shoot(start, uv):
        u,v = uv
        aim = add(add(forward,mul(right,(2*u-1)*fov)),mul(up,(1-2*v)*fov))
        return reciprocal_window(start,add(start,aim),door)

    fixed=shoot(eye,uv)
    assert fixed["inside"] and dist(fixed["point"],c)<EPS
    shifted_eye=add(eye,mul(Y,.50))
    changed=shoot(shifted_eye,uv)
    mirror=shoot(eye,[uv[0],1-uv[1]])
    assert dist(changed["point"],fixed["point"])>.10
    assert dist(mirror["point"],fixed["point"])>.10
    director=sub(c,eye)
    inward=fixed["basis"][-1]
    incidence=degrees(atan2(hypot(dot(director,fixed["basis"][0]),dot(director,fixed["basis"][1])),
                            abs(dot(director,inward))))
    input_controls = [
        ["screen short SWIRL","Below native locative threshold"],
        ["drawn SWIRL then Focus/Space","Archived A and portrait Door/LOCK read"],
        ["drawn SWIRL then pointer/Enter","Archived delivery gap"],
        ["pointercancel or Escape","Capture clears and offered view can restore"],
        ["stale context or wrong source","No carried eligible Door command"],
        ["opposed SWIRL","Opposite signed ordering, no automatic Door election"],
        ["withhold","No offered LOCK or Bar carry"],
    ]
    return dict(archived=archive,appliance=archived,swirl=native["swirl"],controls=input_controls,
                actual_touch_coordinate=None,actual_contact_ray=None,physical_purchase_angle=None,
                screen_trial=dict(eye=eye,C=c,uv=uv,forward=forward,right=right,up=up,
                                  normalized_600=[u*600 for u in uv],signed_normal=dot(unit(director),inward),
                                  acute_angle_from_face_normal=incidence,same_screen_other_eye=changed,
                                  shifted_eye=shifted_eye,opposite=mirror,fixed=fixed,
                                  forward_course=[eye,c],reverse=[c,eye],signed=chart([eye,c],native["chart"])),
                held_ninth=display_plane, archived_rooming=earlier["rodding"]["extrapolated_door"]["door"],
                elected_now=None)


def monitor_offset(native, prior):
    # Use the signed native World stock front. The ideal midplane remains
    # the centered appointment and the flat NINTH screen is a separate face.
    seal=native["seal"]
    world=from_git(seal,"docs/architecture/inspectioning/machine-atlas/source-world.json")
    low,high=world["stock"]["cb:monitor"]["bounds"]
    lx,ly,z=low
    hx,hy,rear=high
    face=[[lx,ly,z],[hx,ly,z],[hx,hy,z],[lx,hy,z]]
    g=prior["plan"]["G"]
    eye=native["rooming_view"]["eye"]
    w=prior["plan"]["W"]
    monitor_ground=at(w,0)
    centerward=sub(w,eye)
    view=unit(centerward)
    right=unit(cross(view,Y))
    up=cross(right,view)
    field=tan(radians(22))
    elevation=degrees(atan2(centerward[1],hypot(centerward[0],centerward[2])))
    assert abs(dist(g,monitor_ground)-2)<EPS

    def uv(point):
        vector=sub(point,eye)
        depth=dot(vector,view)
        return [0.5+dot(vector,right)/(2*field*depth),0.5-dot(vector,up)/(2*field*depth)],depth

    def read_at(display):
        a,b=display
        ray=add(view,add(mul(right,(2*a-1)*field),mul(up,(1-2*b)*field)))
        cut=reciprocal_window(eye,add(eye,mul(ray,8)),face)
        assert cut
        point=cut["point"]
        if cut["inside"]:
            assert dist(uv(point)[0],display)<EPS
        return dict(screen=display,hit=cut,depth=uv(point)[1],displacement=sub(point,eye),
                    signed=chart([eye,point],native["chart"]))

    ctrl=read_at([.5,.5])
    center_cut=ctrl["hit"]["point"]
    offsets=[]
    for i in range(8):
        t=i*pi/4
        point=[(lx+hx)/2+.45*cos(t),(ly+hy)/2+.45*sin(t),z]
        projection,_=uv(point)
        read=read_at(projection)
        read["offset"]=sub(point,center_cut)
        read["station"]=i+1
        read["elevation"]=degrees(atan2(point[1]-eye[1],hypot(point[0]-eye[0],point[2]-eye[2])))
        assert read["hit"]["inside"] and read["hit"]["within_segment"]
        assert dist(read["hit"]["point"],point)<EPS
        assert all(0<=value<=1 for value in projection)
        offsets.append(read)
    elected=offsets[1]
    assert read_at(elected["screen"])['hit']==elected['hit']
    p=elected["hit"]["point"]
    bearing_reverse=plane_cut(p,eye,face[0],Z)
    opposite=add(w,sub(w,eye))
    opposite_hit=plane_cut(opposite,eye,[0,0,rear],Z)
    assert bearing_reverse["t"]==0
    css=[]
    for width,height in ((390,844),(844,390)):
        size=min(width,height)-24
        origin=[(width-size)/2,(height-size)/2]
        pixel=[origin[i]+elected["screen"][i]*size for i in range(2)]
        recovered=[(pixel[i]-origin[i])/size for i in range(2)]
        assert dist(read_at(recovered)["hit"]["point"],p)<EPS
        css.append(dict(viewport=[width,height],square_origin=origin,square=size,pixel=pixel,inverse=recovered))
    outside=read_at([-.5,.5])
    assert not outside["hit"]["inside"]
    near=plane_cut(eye,p,[0,0,-1.034],Z)
    ninth=prior["views"]["ninth"]["marks"]["Flat center"]["point"]
    return dict(G=g,E=eye,W=w,P=monitor_ground,centerward=centerward,elevation=elevation,
                face=face,front=z,rear=rear,center=ctrl,ring_of_regards=offsets,
                selected_example=elected,reciprocal_segment=[p,eye],display_css=css,
                opposite_bearing=opposite_hit,near_reference=near,ninth_reference=ninth,
                outside_control=outside,calibrated_finger_angle=None,actual_touch_offset=None,
                controls=dict(repeated="same normalized identified point in comparison",
                              canceled="restore the incoming view",
                              stale="different context or receiver does not carry forward the election",
                              outside="finite face refused",
                              ambiguous="requires a new identified native target",
                              keyboard="named source control, no inferred raw touch sample"))


def remainders(native, prior, older):
    ground=older["groundward"]
    w,p,x=(ground[key] for key in ("w","p","x"))
    cut=plane_cut(w,p,x,Y)
    back=plane_cut(p,w,x,Y)
    assert abs(cut["t"]-24/13)<EPS and abs(back["t"]+11/13)<EPS
    margin=Fraction(1,65)
    short,long=Fraction(63,130),Fraction(67,130)
    assert short+long==1 and Fraction(1,2)-short==long-Fraction(1,2)==margin
    trials=[]
    for dz in (0,1/120,-1/120):
        trial=add(p,mul(Z,dz))
        hit=plane_cut(w,trial,x,Y)
        inverse=plane_cut(trial,w,x,Y)
        assert dist(hit["point"],inverse["point"])<EPS
        trials.append(dict(depth_shift=dz,P=trial,hit=hit,reverse=inverse,here_margin=hit["point"][2]+5))
    assert abs(trials[1]["here_margin"])<EPS and abs(trials[2]["here_margin"]+2/65)<EPS
    s=prior["station"]
    ray=s["gauge"]
    stock=older["gallery"]["body_stock"]["cb:seat-back"]
    hit=stock_clip(ray,stock)
    reverse=stock_clip(ray[::-1],stock)
    assert abs(hit["entry"]+reverse["exit"]-1)<EPS and abs(hit["exit"]+reverse["entry"]-1)<EPS
    a,b=(add(ray[0],mul(sub(ray[1],ray[0]),t)) for t in (hit["entry"],hit["exit"]))
    virtual=add(ray[1],Y)
    virtual_clip=stock_clip([ray[0],virtual],stock)
    assert virtual_clip is None
    table=prior["station"]["a04"]["6"]
    original_plane=plane_cut(*ray,table,Y)
    virtual_plane=plane_cut(ray[0],virtual,table,Y)
    assert abs(original_plane["t"]+12.9)<EPS
    cloth_angle=degrees(atan2(1,sqrt(2)))
    discrepancy=cloth_angle-45
    upper=[2.52,2.03,-3.49]
    lower=[2.52,1.81,-3.49]
    moved_upper=turn(upper,lower,X,discrepancy)
    moved_lower=turn(lower,upper,X,discrepancy)
    assert dist(turn(moved_upper,lower,X,-discrepancy),upper)<EPS
    assert abs(dist(moved_upper,upper)-dist(moved_lower,lower))<EPS
    return dict(X=x,original=trace([w,p,x],native["chart"]), t=cut["t"], inverse_t=back["t"],
                ground_trials=trials, ground_margins=ground["margins"],half_partition=[float(short),float(long)],
                exact_partition=[str(short),str(long)],delta=float(margin),
                needle_delta=str(margin-Fraction(".015")),ratio=str(margin/Fraction(".015")),
                gauge=ray, clip=hit, reverse_clip=reverse, blocked=trace([a,b],native["chart"]),
                presentation_ONE=[ray[1],virtual], virtual_clip=virtual_clip, original_plane=original_plane,
                virtual_plane=virtual_plane, stock=stock, pan=s["blocked24"],
                cloth=dict(base=[lower,upper], lower_held=[lower,moved_upper],upper_held=[moved_lower,upper],
                           angle=cloth_angle,delta=discrepancy,reciprocal=-discrepancy,
                           excursion=dist(upper,moved_upper),depth_gap=.05394948716770464,
                           perpendicular_gap=.01742359336475996))


def halves(native,prior):
    historic=read("squares-evidence.json")
    squares=historic["squares"]
    reference={name:squares[name]["corners"] for name in ("here_flat","monitor_comparison","stage","there_prepared")}
    gauge=prior["station"]["a04"]
    rays=[gauge[key] for key in ("4","6","8")]
    pieces=[sub(b,a) for a,b in zip(rays,rays[1:])]
    assert all(abs(dist(a,b)-.50)<EPS for a,b in zip(rays,rays[1:]))
    assert abs(dist(rays[0],rays[-1])-1)<EPS
    assert max(abs(abs(pieces[0][i])-.5/sqrt(2)) for i in (0,2))<EPS
    g=prior["plan"]["G"]
    ww=prior["plan"]["ground_W"]
    near=add(g,mul(unit(sub(ww,g)),1.5))
    monitor=[3,2.4,-1]
    shell=[3,2.4,-2.5]
    assert abs(dist(g,near)-1.5)<EPS and abs(dist(shell,monitor)-1.5)<EPS
    return dict(squares=reference, TWO_reference=trace([g,ww],native["chart"]),
                oag_halves=trace(rays,native["chart"]), diagonal_components=pieces,
                grounding=[g,near,ww], monitor=[shell,monitor], separate_ground_gap=dist(near,ww),
                fixed_SIX=prior["station"]["six"], mounted_HALF_to_SEVENTH=None, selected_contact=None)


def bar(native,prior):
    simple=prior["station"]
    registry=native["coil_registry"]["paths"][0][24:28]
    other=from_git(HEAD,"docs/engineering/hardening-appliance-hallway/earline-head-cr171/evidence.json")["stations"]
    peer=from_git(TAIL,"docs/architecture/inspectioning/one-working-machine/cr171-tail-b/evidence.json")["seventh"]
    assert max(dist(a,b["origin"]) for a,b in zip(registry,peer["stations"]))<EPS
    assembly=[s["point"] for s in other["stations"]]
    # Declared 27→24 comparison reverses each exact sampled course.
    families=[trace(path,native["chart"]) for path in (simple["reverse"],registry[::-1],assembly[::-1])]
    assert abs(families[2]["length"]-.306476164)<1e-9
    assert abs(families[1]["length"]-peer["chordSum"])<EPS
    assert native["stage"] is None and native["turn"] is None
    one=[simple["course"][0],add(simple["course"][0],unit(sub(simple["course"][-1],simple["course"][0])))]
    return dict(unbound_station=24,native_stage=native["stage"],turn=native["turn"],registry_27_to_24=families,
                marks_assembly=other["stations"],marks_layering=peer["stations"],
                continuous=[simple["circular_length"],peer["centerlineDeveloped"],None],
                filed_phase=dict(prepared_turn=2,prepared=.20,filed_turn=3,filed=.20,carried=0),
                paper_ONE=trace(one,native["chart"]),measure_gap_to_ONE=[1-family["length"] for family in families],
                mounted_orientation=None, same_occurrence_cob=None, conjoint_click=None)


def footing(native):
    connector=native["emergence"]["prefix"]
    lengths=[dist(a,b) for a,b in zip(connector,connector[1:])]
    assert len(connector)==65 and len(lengths)==64
    assert abs(sum(lengths)-1.9819191643)<1e-9
    assert native["contact"]["reason"]=="occupied_common_aperture_contact"
    return dict(connector=connector, reverse=connector[::-1], registration=native["emergence_registration"],
                source_addresses=native["emergence"]["prefix_addresses"],length=sum(lengths),
                range_step=[min(lengths),max(lengths)],mean_step=sum(lengths)/64,
                sample_intervals=64, normalized_step_difference=str(Fraction(1,64)-Fraction(1,65)),
                coils=native["folded_coils"],collision=native["contact"],relation_to_deficit=None)


def draw(data,out):
    touch,r,h,b,f,prior=(data[k] for k in ("touch","remainders","halves","bar","footing","prior"))
    trial=touch["screen_trial"]
    page=Plate(PLATES[0],"First touch and its address","Captured input, finite viewing ray and elected receiver")
    page.drawing("Detached /01 screen-ray control",[
        ("Source Door","source",[closed(read("cr169-footing.json")["rows"][0]["door"])]),
        ("Fixed Eye to cut","focus",[trial["forward_course"]]),
        ("Same screen, other Eye","hold",[[trial["shifted_eye"],trial["same_screen_other_eye"]["point"]]]),
        ("Opposite screen ordinate","comparison",[[trial["eye"],trial["opposite"]["point"]]])],ISO,266)
    lifted=[[p[0],-p[1],0.] for p in touch["swirl"]["forward"]]
    page.drawing("Signed SWIRL · browser-coordinate comparison",[
        ("Signed sample loop","source",[lifted]),
        ("Start / finish same pixel","focus",[[lifted[0]]])],XY,207,metric=False)
    page.note("From contact to prospective LOCK","A qualified source selection gives a finite hit and retains its address. A distinct SWIRL and deliberate Door / Pocketing election supply the prospective next view. Cancel and Return restore the held Regard.")
    page.note("An independent delivery result","Focus and Space delivered the Door action after drawn SWIRL in the archived run. Pointer click and Enter did not in that handoff. The ray trial contains no captured physical finger angle.")
    page.finish(out,"Native selected Door and capture lifecycle · Earlene gesture witness · exact Gobbs dry readback")

    page=Plate(PLATES[1],"Separated HALFs and remainders","Groundward signed deficit, fixed Gauge stock and OAG")
    grounds=r["original"]["A"]
    page.drawing("Groundward · W→P→X in A",[
        ("Original W, P and X","source",[grounds]),
        ("Grounded FOUR / Closure SIX","focus",[[[3,0,-5]]]),
        ("World SIX and far rim","comparison",[[[3,0,-5.5]],[[3,0,-4.5]]]),
        ("Two detached depth trials","hold",[[t["P"],t["hit"]["point"]] for t in r["ground_trials"][1:]])],ZY,242)
    page.drawing("Two HALF increments inside OAG",[
        ("FOUR to SIX","source",[h["oag_halves"]["A"][:2]]),
        ("SIX to EIGHT","comparison",[h["oag_halves"]["A"][1:]]),
        ("Independent ground radius","reference",[h["grounding"]]),
        ("Shell to Monitor 1.50","hold",[h["monitor"]])],XZ,246)
    page.drawing("Keep the occupied Seat-back",[
        ("Filed Gauge","source",[r["gauge"]]),
        ("Blocked .066900188","hold",[r["blocked"]["A"]]),
        ("Same stock","reference",list(box_edges(r["stock"]))),
        ("ONE virtual shift and ray","comparison",[r["presentation_ONE"],[r["gauge"][0],r["presentation_ONE"][-1]]])],ZY,226)
    page.drawing("Four ordered candidate Squares",[
        ("Ground-referenced HERE","source",[closed(h["squares"]["here_flat"])]),
        ("Monitor","comparison",[closed(h["squares"]["monitor_comparison"])]),
        ("Prospective Stage","focus",[closed(h["squares"]["stage"])]),
        ("Prepared THERE","reference",[closed(h["squares"]["there_prepared"])])],ISO,229)
    page.note("Independent HALF offices","63/130 and 67/130 partition ONE. The two .50 increments in the OAG FOUR–SIX–EIGHT chart also form ONE. The separate G-to-projected-W line reads TWO. The two operative HALFs still need a mounted joint.")
    page.finish(out,"CR-169 W and P · SIXTH/SEVENTH OAG radial references · unchanged Seat-back")

    p=prior["purchasing"]
    page=Plate(PLATES[2],"Purchasing and the same reference","Detached /01 Pointer · seven other Door casts refuse")
    for title,view in (("Groundward plan",XZ),("Traversaling section",ZY)):
        page.drawing(title,[
            ("Finite Tail and extension","source",[p["filed"],p["extended"]]),
            ("Detached C→F","focus",[[p["c"],p["foot"]]]),
            ("Exact and opposed 45°","comparison",[[p["c"],p[key]] for key in ("exact","opposed")]),
            ("UP axis miss","hold",[p["vertical_trial"]]),
            ("Standing Post","source",[prior["plan"]["rows"][0]["post"]])],view,228)
    page.drawing("Surveyed Door and Ring remain fixed",[
        ("/06 and /07 surveys","source",[r["course"][:3] for r in prior["plan"]["rows"][5:7]]),
        ("Ring 02 and 03","focus",[[p] for p in prior["plan"]["bases"][1:3]]),
        ("Detached assignment","hold",[[prior["plan"]["rows"][5]["foot"],prior["plan"]["bases"][2]]]),
        ("Independent FIVE","comparison",[[prior["plan"]["table_center"],prior["plan"]["FIVE"]]])],XZ,244)
    page.note("Re-use the addressed Door","The signed /01 Pointer inclines 44.460823° from DOWN. The shortfall from 45° and the detached /06→03 gap keep different units and offices. The O2→O3 identity still needs appointment.")
    page.finish(out,"CR-170 cut · CR-171 forward and reciprocal operands · signed surveyed Door and Foot")

    page=Plate(PLATES[3],"Three registries · 27 TO 24","Independent source marks reversed on their filed course")
    for name,registry in zip(("Fixed-SIX Native VII","Layering ZERO","Assembly Ribbon"),b["registry_27_to_24"]):
        page.drawing(name+" · 27 toward 24",[
            ("Reversed signed source","source",[registry["A"]]),
            ("27 FROM, 24 TOWARD","focus",[[registry["A"][0]],[registry["A"][-1]]]),
            ("Compared ONE from 24","hold",[b["paper_ONE"]["A"]] if name=="Fixed-SIX Native VII" else [])],
            ISO,185)
    page.note("Prepared · filed · carried","The independent receipt shows .20 prepared at TURN 2, .20 filed at TURN 3 and 0 carried. Those fields supply no carried 27→24 interval. Withhold or retain the offered marks until the Human elects the qualified occasion.")
    page.finish(out,"Native VII, Layering ZERO and assembly Ribbon · authored and occupied Station 24 distinct")

    page=Plate(PLATES[4],"Footing and the first opening","Common aperture, separate connector and contingent THUNK")
    page.drawing("Little ROUNDING Footing",[
        ("Coil 1","source",[f["coils"][0]["points"]]),
        ("Coil 2, finite refusal","hold",[f["coils"][1]["points"]]),
        ("Deeper detached candidates","reference",[q["points"] for q in f["coils"][2:]]),
        ("Common aperture","focus",[[f["coils"][0]["entrance"]]])],ZY,244,metric=False)
    page.drawing("Seat-to-Spiral connector · 65 samples",[
        ("Original connector and HERE","source",[f["connector"]]),
        ("Two original ends","focus",[[f["connector"][0]],[f["connector"][-1]]])],ISO,223,metric=False)
    page.note("The sample count and the remainder","65 points give 64 intervals and .031 EX-TENT mean sampled length. The signed Groundward deficit is 1/65 in a different source. The second finite coil remains refused.")
    page.note("The Human brings 27 TO 24","Historical THUNK belongs to completed elected NAV. Modern receipt CLICK and Sounding have distinct guards. Actual paired SEVENTH contact and audible Tone remain YELLOW.")
    page.finish(out,"R12 native coil specimen · Seat-to-Spiral authored witness · historic NAV · qualified RE-STEP")

    m=data["monitor"]
    page=Plate(PLATES[5],"First touch sets the Monitor offset","Fixed G, seated Eye and W · prospective finite-face calculation")
    page.drawing("A · side section through the centered ray",[
        ("Seated Eye to fixed W","source",[[m["E"],m["W"]]]),
        ("G to Groundward P","comparison",[[m["G"],m["P"]]]),
        ("Finite Monitor stock face","reference",[closed(m["face"])]),
        ("Example off-center ray","focus",[[m["E"],m["selected_example"]["hit"]["point"]]]),
        ("Independent Flat NINTH","hold",[[m["ninth_reference"]]])],ZY,240)
    page.drawing("A · eight prospective Monitor-centered marks",[
        ("Native finite front","source",[closed(m["face"])]),
        ("Centered hit","reference",[[m["center"]["hit"]["point"]]]),
        ("Eight offered regards","comparison",[[r["hit"]["point"]] for r in m["ring_of_regards"]]),
        ("Selected sample for inverse","focus",[[m["selected_example"]["hit"]["point"]]])],XY,240)
    page.note("Appointment and signed inverse","The centerward reference rises .77 over TWO. Each off-center hit has its own viewport ordinate, face address, depth and A/B return. The same normalized sample resolves through a portrait or landscape square.")
    page.note("Independent scopes","These eight offered points are on the Monitor front. Groundward Ring stations, surveyed ROOMINGS, NEAR and NINTH retain their own frames. The actual native touch-to-offset and physical finger angle remain open.")
    page.finish(out,"Emergency Recovery · native Monitor stock front · theoretical screen-ray and reciprocal address proof")


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("native",type=Path)
    parser.add_argument("--out",type=Path,default=HERE)
    args=parser.parse_args()
    native=json.loads(args.native.read_text())
    old=read("cr169-footing.json")
    previous=read("cr171.json")
    data=dict(touch=first_touch(native,previous,read("cr170.json")),monitor=monitor_offset(native,previous),
              remainders=remainders(native,previous,old),halves=halves(native,previous),
              bar=bar(native,previous),footing=footing(native),
              prior={k:previous[k] for k in ("plan","purchasing","detents")},source=native["seal"])
    args.out.mkdir(parents=True,exist_ok=True)
    draw(data,args.out)
    (args.out/"cr172.json").write_text(json.dumps(data,indent=2,sort_keys=True)+"\n")


if __name__=="__main__":
    main()
