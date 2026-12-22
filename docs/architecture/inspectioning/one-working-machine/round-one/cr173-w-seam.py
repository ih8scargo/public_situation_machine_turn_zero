"""Forward A signed comparisons for the CR-173 W S-E-A-M recovery."""
import argparse
import json
from math import asin, atan2, cos, degrees, dist, hypot, radians, sin, tan
from pathlib import Path
import sys

sys.dont_write_bytecode = True
from cr169 import EPS, HERE, hits, read
from cr170 import sweep
from cr173 import signed
from plate import ISO, X, Plate, add, box_edges, dot, from_git, mul, sub
from squares import XY, XZ, ZY, closed, turn, unit, window_cut

BUILD = "4ac2e26f9359fa179b3a8895f2cdec3bb90f45b4"
FILED = "18fce89db5a8af56a655b9ef5654e6da7c794b79"
NET_SOURCE = "340ffc0285c8befd67a6ce23804b4ed8f599d04b"
PLATES = ("B11-seat-w-seam", "D05-u13-flap-sweeps", "F15-push-pull-bar", "H07-cob-netting")


def seat_geometry(civic, fold, squares):
    # The semantic labels follow the Human's ruling. The coordinates remain the filed anatomy.
    xt, yt = (civic["hips"][key] for key in ("left", "right"))
    pivot = [3, 1.10, -3.175]
    seat, eye, g = civic["seat"], civic["eye"], [3, 0, -3]
    assert all(isinstance(p, list) and len(p) == 3 for p in (seat, eye, xt, yt))
    axis = unit(sub(yt,xt))
    hinge = fold["reliable"]["native"]
    w = hinge["seam"]
    w_mid = mul(add(*w), .5)
    waist = hinge["waist_seam"]
    assert abs(w_mid[1] - waist[0][1] - 1.30) < EPS
    assert abs(yt[1]-xt[1]) < EPS
    line_mid = mul(add(xt,yt), .5)
    hip_trials = []
    for angle in (0,45,-45):
        points = [turn(p,pivot,X,angle) for p in (xt,yt)]
        returned = [turn(p,pivot,X,-angle) for p in points]
        assert max(dist(a,b) for a,b in zip(returned,(xt,yt))) < EPS
        hip_trials.append(dict(angle=angle, by_point=dict(XT=points[0],YT=points[1]),
                               delta=sub(*points[::-1]), line=signed(points),
                               signed_height=points[1][1]-points[0][1], restored=returned))
    assert hip_trials[1]["signed_height"] < 0 < hip_trials[2]["signed_height"]
    four = {key:(squares[key] if key=="grounded" else squares[key]["corners"])
            for key in ("grounded","here_flat","monitor_comparison","stage","there_prepared")}
    compare = {}
    halves = {}
    for name in ("here_flat","monitor_comparison"):
        corners=four[name]
        a,b,c,d=corners
        paths=[[a,c],[b,d]]
        compare[name] = [dict(course=signed(p),length=dist(*p)) for p in paths]
        mid=mul(add(a,c),.5)
        halves[name] = dict(origin=mid, signed_half_diagonals=[signed([mid,p]) for p in corners],
                            half_edge=signed([a,mul(add(a,b),.5)]),
                            one_half_unit=signed([mid,add(mid,mul(unit(sub(c,mid)),.5))]))
        assert all(abs(dist(*p)-4*2**.5)<EPS for p in paths)
    return dict(XT=xt,YT=yt,seat=seat,eye=eye,ground=g,pivot=pivot,W=w_mid,hip_span=dist(xt,yt),
                hip_axis=axis,hip_line=signed([xt,yt]),hip_center=line_mid,
                hip_to_Seat=dist(line_mid,seat),actual_elevation_difference=yt[1]-xt[1],
                appointed_YT_up=True,physical_hip_mount=None,hip_trials=hip_trials,
                reliable_W=signed(w),working_waist=signed(waist),W_to_waist=1.30,
                seat_line_to_parallel_W_angle=degrees(atan2(abs(axis[2]),abs(axis[0]))),
                squares=four,diagonals=compare,halves=halves)


def toe_sweeps(old, world, seat, tip):
    u=old["letters"]["U"]
    center=u["center"]
    axis=u["basis"][1]
    native=[p["source_point"] for p in u["proxies"]]
    assert abs(dist(native[1],native[2])-u["separation"]) < EPS
    joined=[native[0],center,center,native[3]]
    stock={k:v["bounds"] for k,v in world["stock"].items()}
    trials=[]
    def regard(point):
        offset=sub(point,seat["eye"])
        depth=offset[2]
        aperture=depth*tan(radians(22))
        screen=[.5-.5*offset[0]/aperture,.5-.5*offset[1]/aperture]
        return dict(depth=depth, normalized=screen,
                    within_positive_trial=depth>0 and all(0 <= x <= 1 for x in screen),
                    finite_stock=hits([seat["eye"],point],stock))

    for selected, angle in ((None,0),("HEAD OVER TAIL",45),("TAIL UNDER HEAD",-45)):
        index = 0 if selected == "HEAD OVER TAIL" else 3
        waypoints=[]
        for i in range(19):
            theta=angle*i/18
            moved=joined.copy()
            moved[index]=turn(joined[index],center,axis,theta)
            assert moved[1]==moved[2]==center
            rays=[hits([center,moved[j]],stock) for j in (0,3)]
            waypoints.append(dict(angle=theta, toes=signed(moved), stock_at_sample=rays,
                                  Eye_A=[regard(moved[j]) for j in (0,3)]))
        end=waypoints[-1]["toes"]["A"]
        returned=end.copy()
        returned[index]=turn(end[index],center,axis,-angle)
        assert max(dist(a,b) for a,b in zip(returned,joined)) < EPS
        trials.append(dict(election=selected, moving_toe=index if selected else None,
                           start=signed(joined), sweep=waypoints, returned=signed(returned),
                           end_depth=[dot(sub(p,center),u["basis"][2]) for p in end],
                           fixed=dict(XT=seat["XT"],YT=seat["YT"],COB_tip=tip,eye=seat["eye"]),
                           turn=None))
    a,b=trials[1]["sweep"][-1]["toes"]["A"],trials[2]["sweep"][-1]["toes"]["A"]
    # Transport the whole second configuration, not the Seat, to compare relative orientation.
    mapped=[turn(p,center,axis,45) for p in b]
    for head,tail in zip(trials[1]["sweep"],trials[2]["sweep"]):
        recast=[turn(q,center,axis,head["angle"]) for q in tail["toes"]["A"]]
        assert max(dist(p,q) for p,q in zip(head["toes"]["A"],recast)) < EPS
    assert any(dist(p,q)>.4 for p,q in zip(a,b))
    fold=old["fold"]
    wedge=fold["reliable"]
    # Re-run the inherited analytic first-contact gate for each actual reference face.
    raw=wedge["native"]
    w,far=raw["seam"]
    for trial in wedge["trials"]:
        moving=[p for p in raw[trial["moving"]] if hypot(p[1]-w[1],p[2]-w[2])>EPS]
        tested=sweep([*moving,far,w],w,trial["angle"],fold["stock"])
        assert tested==trial["contacts"]
    apron=fold["filing"]
    for trial in fold["trials"]:
        assert sweep(trial["at_rest"],apron["hinge"],fold["signed_angle"],fold["stock"])==trial["swept_stock"]
    return dict(U13=signed([center]),axis=axis,inner_native_miss=u["separation"],
                normalized_center=.50,outgoing=.52,physical_joint=None,
                native_toes=signed(native),native_identities=[(p["identity"],p["address"]) for p in u["proxies"]],
                assigned_localities={"first_outer":joined[0],"invariant_stitch":center,"second_outer":joined[-1]},
                authored="e24 → SPACE25 → I26 → I27 · Trailing26 → Leading27",
                detached=trials, relative_transport=mapped,
                same_fixed_pose=False, U_to_W=wedge["U_to_axis"],
                W_trials=wedge["trials"], apron_trials=fold["trials"],
                apron_axis=signed([apron["hinge"],apron["toward"]]))


def push_pull(gauge, prior, observed):
    about = gauge["same_held_pivot_trial"]
    rows={}
    for key, row in about.items():
        motion=sub(*row["input"][::-1])
        other=sub(*row["output"][::-1])
        assert dist(add(motion,other),[0,0,0])<EPS
        assert dist(turn(row["input"][1],row["pivot"],X,-row["degrees"]),row["input"][0])<EPS
        rows[key]=dict(row, A_input=signed(row["input"]),A_output=signed(row["output"]),
                       vector=motion, reverse_vector=mul(motion,-1))
    scans = gauge["bar_reads"]
    for name,row in scans.items():
        assert row["inverse_error"] < EPS
    phases=observed["markPhases"]["a"]
    assert observed["build"] == BUILD
    assert all(row["after"]["acquired"]["phase"]["carried"] == 0 for row in phases)
    active=phases[0]["before"]
    cob=active["cob"]
    assert all(row["after"]["acquired"]["measure"] is None for row in phases)
    return dict(native_scans={k:scans[k] for k in ("-5","0","5")},
                reference=gauge["native_locking"],same_pivot=rows,
                Hailing=prior["furnishing"]["curvature"],Tail=prior["furnishing"]["owner_reference"],
                fixed_framing=prior["furnishing"]["framing"],
                agreed_gesture_sign=None, mounted_carry=None,
                observed_native=dict(source=FILED,build=BUILD,standing_tip=cob,
                                     ordinary_bar=active["bar"],owner_a_phases=phases,
                                     owner_b_phases=observed["markPhases"]["b"],
                                     same_occurrence=observed["sameOccurrenceBarGauge"]),
                archived_phase=prior["marks"]["archived_phase"],
                prior_detached_ratios=prior["marks"]["detached_pairs"])


def netting(bellows, stock, cob):
    origin=bellows[0]["reference"]
    radius=.90
    section_half=(dist(bellows[0]["section"][0],bellows[0]["section"][1]))/2
    assert abs(section_half-.31)<EPS

    def center(t):
        return [origin[0]+radius*(1-cos(t)),origin[1],origin[2]+radius*sin(t)]

    def corner_trace(u,v,t):
        return add(center(t),[u*cos(t),v,-u*sin(t)])

    theta=radians(bellows[-1]["angle"])
    sections=[]
    tip_line=[cob["point"],cob["tip"]]
    for s in bellows:
        t=radians(s["angle"])
        assert dist(center(t),s["reference"])<EPS
        section=s["section"][:4]
        matches=[corner_trace(u,v,t) for u,v in
                 ((-section_half,-section_half),(section_half,-section_half),
                  (section_half,section_half),(-section_half,section_half))]
        assert all(dist(p,q)<EPS for p,q in zip(matches,section))
        sight=window_cut(*tip_line,section)
        reverse=window_cut(*tip_line[::-1],section)
        assert abs(sight["t"]+reverse["t"]-1)<EPS
        assert not (sight["within_segment"] and sight["inside"])
        sections.append(dict(angle=s["angle"], station=radius*t, center=center(t),
                             section=signed(section), pointing=sight, inverse_pointing=reverse))
    low,high=stock
    cross_sections=[]
    for half,name in ((section_half,"archived sweep"),(.06,"passive square control")):
        first=asin((low[2]-origin[2])/(radius+half))
        last=asin((high[2]-origin[2])/(radius-half))
        assert 0<first<last<theta
        assert low[0] <= origin[0]-half and origin[0]+radius*(1-cos(last))+half <= high[0]
        assert low[1] <= origin[1]-half and origin[1]+half <= high[1]
        cross_sections.append(dict(trial=name,side=2*half,
                                   degrees=[degrees(first),degrees(last)],
                                   developed=[radius*first,radius*last],
                                   reverse_developed=[radius*(theta-last),radius*(theta-first)]))
    # A separately reported present location is not translated onto the archival course.
    assert min(p[1] for p in tip_line) > 0
    return dict(source=NET_SOURCE,station_records=sections,center_path=signed([center(theta*i/36) for i in range(37)]),
                corner_paths=[signed([corner_trace(u,v,theta*i/36) for i in range(37)]) for u in
                              (-section_half,section_half) for v in (-section_half,section_half)],
                stock=stock, continuous_refusals=cross_sections,
                COB_standing_directed=signed(tip_line), minimum_pointing_height=min(p[1] for p in tip_line),
                finite_flat_opening=signed(bellows[0]["opening"][:4]),
                actual_mounted_tip_clearance=None, authorized_PINNING=None)


def draw(d,out):
    s,u,p,n=(d[key] for key in ("seat","toe","bar","net"))
    page=Plate(PLATES[0],"Seat Line and W S-E-A-M","Fixed landmarks and signed upward appointment")
    page.drawing("A · registered Hip Points and Seat",[
        ("XT and YT civic line","source",[s["hip_line"]["A"]]),
        ("Seat axis and Eye","reference",[[s["ground"],s["seat"],s["eye"]]]),
        ("Sacral pivot","focus",[[s["pivot"]]]),
        ("Detached −45° hip line","comparison",[s["hip_trials"][2]["line"]["A"]])],XZ,220)
    page.drawing("A · W and working Waistband",[
        ("Reliable W","source",[s["reliable_W"]["A"]]),
        ("Working Waistband","comparison",[s["working_waist"]["A"]]),
        ("Ordered FOUR profiles","reference",[closed(s["squares"][k]) for k in ("here_flat","monitor_comparison","stage")]),
        ("Seated Eye and sacral pivot","focus",[[s["eye"]],[s["pivot"]]] )],ZY,244)
    page.note("YT UP OVER XT","The civic pair is level. The appointed elevation needs supported registration. The −45° detached comparator gives the appointed sign in its own trial.")
    page.finish(out,"Civic Seat · native W · CR-173 handedness")

    page=Plate(PLATES[1],"U13 and both outer Toes","Withhold · one flap · Return · other flap")
    cases=u["detached"]
    page.drawing("A · fixed U13 and distinct final poses",[
        ("Four civic proxy points","reference",[[q] for q in u["native_toes"]["A"]]),
        ("Common appointed Stitch","focus",[u["U13"]["A"]]),
        ("Held comparison","source",[cases[0]["start"]["A"]]),
        ("HEAD outer Toe","comparison",[[row["toes"]["A"][0] for row in cases[1]["sweep"]]]),
        ("TAIL outer Toe","hold",[[row["toes"]["A"][3] for row in cases[2]["sweep"]]])],ISO,255)
    page.drawing("A · separate W and Apron trials",[
        ("Fixed Seat-back","source",box_edges(p["fixed_framing"]["stock"])),
        ("W moving HERE","focus",[closed(u["W_trials"][0]["start"]),closed(u["W_trials"][0]["end"])]),
        ("Apron first trial","hold",[closed(u["apron_trials"][0][k]) for k in ("at_rest","middle","end")])],ZY,230)
    page.note("Relative order and fixed stock","Both U13 trials preserve the same shared point. Their relative rotation can agree while their absolute positions and moving stock differ.")
    page.finish(out,"CR-170 Toe proxies · CR-173 invariant U13")

    page=Plate(PLATES[2],"Forward PUSH and PULL","Filed Bar and separate A-to-B relation")
    scans=p["native_scans"]
    page.drawing("A · station scan of the Bar",[
        ("Zero and native seam","source",[scans["0"]["points"],p["reference"]["seam"]]),
        ("Native +5 comparison","focus",[scans["5"]["points"]]),
        ("Native −5 comparison","hold",[scans["-5"]["points"]])],ISO,242)
    page.drawing("A · same pivot, opposite ends",[
        ("Input from the held pivot","source",[p["same_pivot"]["positive_trial"]["input"]]),
        ("Opposite end response","comparison",[p["same_pivot"]["positive_trial"]["output"]]),
        ("Independent Hailing arc","reference",[p["Hailing"]["course"]["A"][:9]])],ZY,234)
    page.note("Reciprocal bearings at one pivot","Opposite end displacement returns exactly in the trial. Independent A and B have different owners, contact and receipt authority.")
    page.note("Both Marks are retained","The standing COB has its own Mark. The Bar rides a qualified RE-STEP only by election. The filed synthetic phase gives zero carried.")
    page.finish(out,"F07 · filed CR-173 Bar and COB Mark · CR-166 Hailing")

    page=Plate(PLATES[3],"Catching the COB","Curved Netting and finite route refusal")
    page.drawing("A · registered Monitor stock and Netting",[
        ("Monitor stock edges","source",box_edges(n["stock"])),
        ("Four finite Net sections","comparison",[closed(r["section"]["A"]) for r in n["station_records"]]),
        ("Swept corner paths","hold",[q["A"] for q in n["corner_paths"]]),
        ("Standing COB Tip ray","focus",[n["COB_standing_directed"]["A"]])],ISO,290)
    page.drawing("A · view along the swept centerline",[
        ("Detached Netting sweep","source",[n["center_path"]["A"]]),
        ("Entrance control opening","reference",[closed(n["finite_flat_opening"]["A"])]),
        ("Ordered section corners","comparison",[closed(r["section"]["A"]) for r in n["station_records"]])],XZ,224)
    page.note("Geometry, sight and PINNING","The full .62 sweep and .12 passive section both meet intact Monitor stock. The standing Pointing line misses the local openings. Tip fit remains open.")
    page.finish(out,"CR-142 Macaroni sweep · exact CR-173 standing Tip")


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out",type=Path,default=HERE)
    args=parser.parse_args()
    old=read("cr170.json")
    previous=read("cr173.json")
    squares=read("squares-evidence.json")
    civic=from_git(BUILD,"priv/grounding/eighteenth/civic-registration.json")["registration"]
    world=from_git(BUILD,"docs/architecture/inspectioning/machine-atlas/source-world.json")
    observed=from_git(FILED,"docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr173-native-referencing-a-b.json")
    bellows=from_git(NET_SOURCE,"priv/grounding/twentieth/twentieth-c-relationings.json")["bellows"]
    s=seat_geometry(civic,old["fold"],squares["squares"])
    p=push_pull(squares["gauge"],previous,observed)
    cob=p["observed_native"]["standing_tip"]
    d=dict(seat=s,toe=toe_sweeps(old,world,s,cob["tip"]),bar=p,
           net=netting(bellows,world["stock"]["cb:monitor"]["bounds"],cob))
    draw(d,args.out)
    (args.out/"cr173-w-seam.json").write_text(json.dumps(d,sort_keys=True,indent=2,ensure_ascii=False)+"\n")


if __name__=="__main__":
    main()
