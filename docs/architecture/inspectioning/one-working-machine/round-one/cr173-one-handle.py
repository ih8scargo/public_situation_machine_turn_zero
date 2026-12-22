"""Forward geometry for the ONE Handle and U13 Passageing recommissioning."""
import argparse
import json
from math import degrees, dist, hypot
from pathlib import Path
import sys

sys.dont_write_bytecode = True
from cr169 import EPS, HERE, hits, read
from cr173 import signed
from plate import BILL, ISO, X, Y, Z, Plate, add, box_edges, cross, dot, from_git, mul, sub
from squares import XY, XZ, ZY, closed, plane_cut, turn, unit, window_cut

HANDLE = "a7c0a0680749906bff9f3ce069f93f083dda62d0"
XXV = "228c360b59c47438009b0af0634dc545000c347a"
PLATES = ("A23-one-handle", "B12-u13-passage", "D08-two-leaves",
          "F17-cage-push-pull", "H08-mutual-regarding")


def handle_table(sources, seat, old):
    h=sources["handle"]
    table=old["table"]
    q,p=h["reliable_xt_to_yt"]["a"]
    assert abs(dist(q,p)-6)<EPS
    continued=h["appointed_issuing_yt"]["a"]
    assert continued[0]==p and abs(dist(*continued)-6)<EPS
    pivot=table["native_pivot"]
    center=[pivot[0],3,pivot[2]]
    circle=table["source_poses"]["0"]["bounds"]["upper"]
    outer,inner=(circle[k] for k in ("outer","inner"))
    assert abs(dist(outer[0],pivot)-1.5)<EPS and abs(dist(inner[0],pivot)-.32)<EPS

    def cut(a,b):
        hit=plane_cut(a,b,pivot,Y)
        reverse=plane_cut(b,a,pivot,Y)
        assert abs(hit["t"]+reverse["t"]-1)<EPS
        radius=hypot(hit["point"][0]-center[0],hit["point"][2]-center[2])
        return dict(forward=hit,reverse=reverse,radius=radius,rim_margin=1.5-radius,
                    bore_margin=.32-radius)

    # The prepared handle and the native Bar keep independent axes and held ends.
    collider=cut(q,p)
    assert collider["rim_margin"]<0
    center_test=cut(seat["eye"],pivot)
    assert abs(center_test["radius"])<EPS and center_test["bore_margin"]>.31
    edge_test=cut(seat["eye"],outer[0])
    assert abs(edge_test["rim_margin"])<EPS
    lower=h["civic_to_table_lower_bound"]["extent"]
    assert lower>1.50
    compare=table["inherited_comparison"]
    assert compare["inverse_error"]<EPS and compare["wrong_order_separation"]>2.5
    old_table=from_git(XXV,BILL+"gallery-handle-cr161-xxv.json")["table"]
    return dict(handle=signed([q,p]),issuing=signed(continued),bar=signed(table["native_bar"]),
                eye=signed([seat["eye"]]),W=signed([seat["W"]]),table=signed([center,pivot]),
                circle_outer=signed(outer),circle_inner=signed(inner),
                lower_bound=lower,paired_point_trials=h["one_half_trials"],
                cross_to_table=h["one_half_trials"][0],compared_native_cut=collider,
                sole_table_cut_probes=dict(eye_to_bore=center_test,eye_to_rim=edge_test),
                prepared_older_cut=old_table,ordered_pivot=compare,grasp_surface=None,
                stock_support=None,physical_hinge=None,Table_halves=[1.50,1.50])


def u13_passage(w,p,re,native):
    s=w["seat"]
    m=p["monitor"]
    aperture=m["face"]
    eye,center=m["E"],m["W"]
    neutral_end=add(eye,[0,0,2])
    neutral=window_cut(eye,neutral_end,aperture)
    aimed=window_cut(eye,center,aperture)
    assert neutral["inside"] and aimed["inside"]
    assert abs(neutral["t"]-.995)<EPS
    assert abs(aimed["point"][1]-2.39615)<EPS
    assert abs(dot(unit(sub(neutral_end,eye)),neutral["basis"][2]))>1-EPS

    collar=re["pads"]["Collar_transport"]["A"]
    b=re["pads"]["Collar_transport"]["B"]
    assert collar["inverseResidual"]<EPS and b["inverseResidual"]<EPS
    for once,back in zip(collar["purchases"],collar["recovered"]):
        assert dist(once,back)<EPS
    cloth=collar["purchases"]
    cloth_center=mul(add(cloth[0],cloth[2]),.5)
    # Orientation-only control about the held Cloth center. Independent from
    # the appointed 180-degree route and the prepared Collar transport.
    turned=[turn(v,cloth_center,Y,180) for v in cloth]
    restored=[turn(v,cloth_center,Y,-180) for v in turned]
    source_normal=unit(cross(sub(cloth[1],cloth[0]),sub(cloth[3],cloth[0])))
    rotated_normal=unit(cross(sub(turned[1],turned[0]),sub(turned[3],turned[0])))
    assert dot(source_normal,rotated_normal)<-1+EPS
    assert max(dist(a,b) for a,b in zip(restored,cloth))<EPS
    valve=native["valve"]
    marked=valve["route"]
    stock=p["furnishing"]["framing"]
    u=w["toe"]["U13"]["A"][0]
    raw_perpendicular=[u[0],s["W"][1],s["W"][2]]
    assert abs(dist(raw_perpendicular,u)-w["toe"]["U_to_W"])<EPS
    return dict(appointed=["Perpendicular Monitor Regarding","Groundward Computatorium FOUR/Four",
                            "Valve–Collar and Sail Cloth","U UPSTANDING / invariant U13",
                            "single sacral PITTONING with two Hip Points","180° Sail Cloth behind Seat"],
                native_ray=dict(eye_to_nominal=signed([eye,neutral_end]),neutral_finite=neutral,
                                aim_to_W=signed([eye,center]),aimed_finite=aimed,
                                face=signed(aperture)),
                G=signed([s["ground"]]), FOUR_HERE=signed(s["squares"]["here_flat"]),
                FOUR_OVER_ACROSS=signed(s["squares"]["monitor_comparison"]),
                valve=signed(valve["outline"]),valve_course=signed([marked["origin"],marked["toward"]]),
                collar=signed([collar["cup"],collar["collar"]]),Cloth=signed(cloth),
                transported_Cloth=signed(collar["transported"]),prepared_native=collar,
                chair=signed([s["seat"],s["pivot"]]),hip_triangle=signed([s["XT"],s["pivot"],s["YT"]]),
                raw_U_projection=signed([raw_perpendicular,u]),invariant_U13=w["toe"]["U13"],
                pending_body_hip_height=s["actual_elevation_difference"],
                first_puffing_offset_law="Reliable particularization carries through appointed route",
                atlas_first_touch_comparison=read("cr172.json")["monitor"]["selected_example"],
                footprint_block=stock["obstruction"],pan=stock["occupied_pan"],
                mode_180=dict(pivot=cloth_center,orientation_only=signed(turned),
                              restored=signed(restored),normal=source_normal,other_normal=rotated_normal),
                phase_source_registered_mount=None)


def cages_and_motion(n):
    native=n["native"]
    witnessed_ids=[r["id"] for r in native]
    assert witnessed_ids==["inscription-letter-"+str(v) for v in (11,12,13,14,16)]
    states={}
    for key in ("neutral","push","pull"):
        state=n[key]
        a,b=state["A"],state["B"]
        assert a["returning"]==a["approaching"][::-1]
        assert b["returning"]==b["approaching"][::-1]
        assert all(dist(c,d)<EPS for c,d in zip(signed(a["approaching"])["B"],b["approaching"]))
        prepared=[turn(point,a["held"],a["axis"],-a["degrees"]) for point in a["approaching"]]
        assert max(dist(p,q) for p,q in zip(prepared,n["neutral"]["A"]["approaching"]))<EPS
        assert abs(a["road"]["unscrolled"]+a["road"]["re_rolled"]-a["road"]["source_length"])<EPS
        assert [r["id"] for r in state["selected"]]==witnessed_ids
        rows=[]
        for row in state["selected"]:
            profiles={}
            for label in ("native","projection"):
                c=row[label]
                side_groups=[c["faces"][i:i+4] for i in range(2,len(c["faces"]),4)]
                first_group=side_groups[0]
                from_rim=[first_group[0][0],first_group[0][3],first_group[1][3],first_group[2][3]]
                assert from_rim==c["faces"][0]
                rims=[[side[0][0],side[0][3],side[1][3],side[2][3]] for side in side_groups]
                rim_tail=[side_groups[-1][0][1],side_groups[-1][0][2],side_groups[-1][1][2],side_groups[-1][2][2]]
                rims.append(rim_tail)
                assert len(rims)==len(c["centerline"])==9
                assert all(len(r)==4 and abs(dist(r[0],r[1])-1)<EPS
                           and abs(dist(r[0],r[3])-1)<EPS for r in rims)
                carried={name:value for name,value in c.items() if name!="faces"}
                ordered=[]
                for rim in rims:
                    chart=signed(rim)
                    ordered.append({k:chart[k] for k in ("A","B")})
                profiles[label]=dict(carried,rims=ordered,ordered_face_count=len(c["faces"]))
            rows.append(dict(id=row["id"],order=row["index"],interval=row["interval"],profiles=profiles))
        source_readback={name:value for name,value in state.items() if name!="selected"}
        states[key]=dict(native=source_readback,exact_inverse=signed(prepared),cages=rows)
    push,pull=(states[k]["native"]["A"] for k in ("push","pull"))
    opposed=max(dist(a,b) for a,b in zip(push["returning"],pull["returning"]))
    wrong_order=max(dist(a,b) for a,b in zip(push["returning"],pull["approaching"]))
    wrong_held=[turn(v,pull["held"],push["axis"],-push["degrees"]) for v in push["approaching"]]
    wrong_held_gap=max(dist(a,b) for a,b in zip(wrong_held,states["neutral"]["native"]["A"]["approaching"]))
    assert opposed>.1 and wrong_held_gap>.1
    assert n["exact_return"] and n["current_turn"] is None
    assert n["push"]["COB"]==n["pull"]["COB"]==n["neutral"]["COB"]
    g0=n["neutral"]["grip"]
    for key in ("push","pull"):
        states[key]["grip_offset"]=sub(n[key]["grip"],g0)
    u=states["neutral"]["cages"][2]["profiles"]["native"]["rims"][0]["A"]
    degenerate=[u[0],u[0],u[2],u[3]]
    assert dist(*degenerate[:2])==0
    return dict(states=states,independent_PULL_vs_reversed_PUSH=opposed,
                unreversed_PULL_index_control=wrong_order,
                wrong_HELD_inverse_residual=wrong_held_gap,original_Civic_Cages=native,
                ordered_side_quads=[[0,4,5,1],[1,5,6,2],[2,6,7,3],[3,7,4,0]],
                same_neutral_after_each=True,degenerate_repeated_rim_refused=True,
                loaded_handle_table_cage=None,actual_owned_TURN=None)


def leaves(w,re,cage):
    t=w["toe"]
    eyes=re["loop"]["eyes"]
    source=re["crossing"]["paired"]["same"]["courses"]
    return dict(civic_toes=t["native_toes"],Toe_addresses=t["native_identities"],U13=t["U13"],
                Eye=eyes,form_proposed="two curved leaves toward seated HERE in heart-shaped Regarding",
                surfaces_unified=None,independent_workshop_curves={k:signed(v["centerline"]) for k,v in source.items()},
                workshop_refusal=re["crossing"]["paired"]["previous"]["clearance"],
                comparisons=t["detached"],loop=re["loop"]["stages"],
                projected_controls=re["loop"]["finite_controls"],
                W_refusals=[x["contacts"][0] for x in t["W_trials"]],
                AKIMBO_first_refusal=.078538555,ordered_Cage_labels=[r["id"] for r in cage["original_Civic_Cages"]],
                net=w["net"])


def correspond(previous, re, w):
    a=previous["furnishing"]["curvature"]["course"]
    pair=previous["furnishing"]["owner_reference"]
    owners=re["whole"]["owner_comparisons"]
    fixed=previous["purchase"]["FIVE"]
    return dict(FIVE=signed([fixed]),A_Curvature=a,prepared_B_reference=pair["B_local"],
                A_Tail=pair["A"],B_Tail_illustrative=pair["B_presented_in_A"],
                independent_fixtures=owners,framing=previous["furnishing"]["framing"],
                order=["A furnishes curvature at its own source","B Looks FOR Finding from own FIVE",
                       "A receives the reciprocal Regard of the held furnished occurrence"],
                reciprocal_future=["B furnishes at own source","A Looks FOR Finding from own FIVE",
                                   "B receives the reciprocal Regard of its own prior occurrence"],
                bar_mark=previous["marks"]["standing_cob"],observed_Bar=w["bar"]["observed_native"]["ordinary_bar"],
                marks=previous["marks"]["detached_pairs"],
                archived_phase=previous["marks"]["archived_phase"],
                actual_B_to_A_loaded_receipt=None,guarded_27_to_24=None)



def draw(d,out):
    h,u,l,m,o=(d[k] for k in ("handle","passage","leaves","motion","mutual"))
    page=Plate(PLATES[0],"ONE Handle and ONE TABLE","Candidate SIX, native Bar and fixed finite Table")
    page.drawing("A · seated plan and Table section",[
        ("Native Table rim and bore","source",[h["circle_outer"]["A"],h["circle_inner"]["A"]]),
        ("Handle axis in plan","focus",[[h["handle"]["A"][0]]]),
        ("Native Bar and W","comparison",[h["bar"]["A"],[h["W"]["A"][0],h["eye"]["A"][0]]]),
        ("Eye to selected bore","reference",[[h["eye"]["A"][0],h["sole_table_cut_probes"]["eye_to_bore"]["forward"]["point"]]])],XZ,248)
    page.drawing("A · signed elevation and independent ends",[
        ("Handle SIX and issuing SIX","source",[h["handle"]["A"],h["issuing"]["A"]]),
        ("Table rim and stock center","focus",[h["circle_outer"]["A"],h["table"]["A"]]),
        ("Independent Bar","comparison",[h["bar"]["A"]])],ISO,268)
    page.note("Separately appointed 1.50","The ONE Table holds 1.50 FOR HERE and 1.50 FOR OVER ACROSS in its own office. The crossing-to-Table stock lower bound is 1.608229.")
    page.finish(out,"CR-161 signed SIX · fixed Table stock · CR-168 pivots")

    page=Plate(PLATES[1],"U13 Passageing Way","Human-appointed route through the Computatorium")
    page.drawing("A · perpendicular Regarding and FOURs",[
        ("Monitor finite stock face","source",[closed(u["native_ray"]["face"]["A"])]),
        ("Neutral ray and aim toward W","focus",[u["native_ray"]["eye_to_nominal"]["A"],u["native_ray"]["aim_to_W"]["A"]]),
        ("FOUR HERE and OVER ACROSS","reference",[closed(u[k]["A"]) for k in ("FOUR_HERE","FOUR_OVER_ACROSS")]),
        ("Groundward point","comparison",[u["G"]["A"]])],ZY,235)
    page.drawing("A · Valve, Collar, sacrum and Cloth",[
        ("Valve route and finite flap","source",[u["valve_course"]["A"],closed(u["valve"]["A"])]),
        ("Cup to Collar prepared frame","comparison",[u["collar"]["A"],closed(u["transported_Cloth"]["A"])]),
        ("Seat and single PITTONING","focus",[u["chair"]["A"],closed(u["hip_triangle"]["A"])]),
        ("Filed Cloth and 180° control","reference",[closed(u["Cloth"]["A"]),closed(u["mode_180"]["orientation_only"]["A"])])],ISO,245)
    page.drawing("A · U13 comparator and the rear Cloth",[
        ("Invariant civic U13","focus",[u["invariant_U13"]["A"]]),
        ("Raw W-axis radius","hold",[u["raw_U_projection"]["A"]]),
        ("Held Seat and sacral point","source",[u["chair"]["A"]]),
        ("Rear Cloth at 180°","comparison",[closed(u["mode_180"]["orientation_only"]["A"])])],ZY,208)
    page.note("Appointed U13 sequence","Monitor and Groundward · Valve–Collar and Cloth · U UPSTANDING · single sacral PITTONING with both Hip Points · 180° Cloth behind Seat.")
    page.note("Two distinct measurements","The 180° control returns the Cloth corners and reverses the normal. The physical transform from the prepared U frame remains YELLOW.")
    page.finish(out,"Human instructioning · civic U13 · native Cup/Collar")

    page=Plate(PLATES[2],"Two leaves and two ZEROES","Prepared curves · held Stitch · distinct outer Toes")
    page.drawing("Workshop-local paired curvature",[
        ("Ordinary course","source",[l["independent_workshop_curves"]["ordinary"]["A"]]),
        ("UP-OVER course","comparison",[l["independent_workshop_curves"]["up_over"]["A"]])],ISO,221)
    controls=l["comparisons"]
    page.drawing("A · civic and independently elected Toe traces",[
        ("Four original Toe addresses","reference",[[p] for p in l["civic_toes"]["A"]]),
        ("Invariant U13","source",[l["U13"]["A"]]),
        ("Head outer Toe","focus",[[r["toes"]["A"][0] for r in controls[1]["sweep"]]]),
        ("Tail outer Toe","comparison",[[r["toes"]["A"][3] for r in controls[2]["sweep"]]])],ISO,230)
    page.drawing("A · the three detached Stitching states",[
        ("Retained preceding outline","source",[closed(l["loop"][2]["retained"]["A"])]),
        ("Succeeding course and opening","focus",[l["loop"][2]["passage"]["course"]["A"],closed(l["loop"][2]["successor_opening"]["A"])]),
        ("Same projection with short reach","hold",[l["projected_controls"][1]["course"]["A"]])],ISO,197,metric=False)
    page.note("Same source and opposite election","Relative opening can agree between regardings while the fixed world Toe motion differs. Withholding and both exact restorations keep U13.")
    page.finish(out,"CR-170 · paired workshop · CR-173 W seam and prior Loop")

    page=Plate(PLATES[3],"Cage frames and locked curves","Neutral · PUSH FROM · restore · PULL TOWARD · restore")
    states=m["states"]
    page.drawing("A · same source and two held ends",[
        ("Neutral ordered path","source",[states["neutral"]["native"]["A"]["approaching"]]),
        ("PUSH and prefix","focus",[states["push"]["native"]["A"]["approaching"],states["push"]["native"]["A"]["road"]["path"]]),
        ("PULL and prefix","comparison",[states["pull"]["native"]["A"]["approaching"],states["pull"]["native"]["A"]["road"]["path"]]),
        ("Standing Pointing and Tip","reference",[states["neutral"]["native"]["COB"]])],ISO,245)
    for name,style in (("push","focus"),("pull","comparison")):
        chosen=states[name]["cages"][2]["profiles"]
        page.drawing(name.upper()+" · retained I/U/N frame order",[
            ("U13 native section rims","source",[closed(chosen["native"]["rims"][i]["A"]) for i in (0,4,8)]),
            ("Projected section rims",style,[closed(chosen["projection"]["rims"][i]["A"]) for i in (0,4,8)]),
            ("Neighbor origins","reference",[r["profiles"]["native"]["centerline"] for r in states[name]["cages"][1:4]])],ISO,198)
    page.note("Exact Return before changing end","Each opposing lock restores its own ordered path. The prepared Cage projection and prefix have no mounted grip or issued material debit.")
    page.finish(out,"TransverseRegarding · InscriptionResolution · same prepared Card")

    page=Plate(PLATES[4],"A to B to A Correspondencing","Furnishing curvature · own FIVE · eligible Regard")
    page.drawing("A · furnished curve and source references",[
        ("Archived furnished curvature","source",[o["A_Curvature"]["A"]]),
        ("Purchasing FIVE datum","focus",[o["FIVE"]["A"]]),
        ("A authored Tail","comparison",[o["A_Tail"]["A"]]),
        ("Fixed framing and Gauge","hold",list(box_edges(o["framing"]["stock"]))+[o["framing"]["gauge"]["A"]])],ISO,226)
    for name,own in o["independent_fixtures"].items():
        page.drawing("Owner "+name+" · independently addressed frame",[
            ("Own Ground and Chair","source",[[own["G"],own["chair"]]]),
            ("Own prepared section","comparison",[closed(own["corners"])])],ISO,178)
    page.note("Reciprocal conditioning","A furnishes. B Looks FOR Finding from B’s own FIVE. A receives the return Regard. In reciprocal AT REST composition B can furnish the corresponding route toward A.")
    page.note("Own source and election","Chart B is the inverse read of the same geometry. An independently authored B receipt requires its own relation, source and election.")
    page.finish(out,"CR-166 Hailing · appointed A–B–A · CR-173 owner custody")


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("native",type=Path)
    parser.add_argument("--out",type=Path,default=HERE)
    args=parser.parse_args()
    n=json.loads(args.native.read_text())
    w=read("cr173-w-seam.json")
    p=read("cr173.json")
    re=read("cr173-re-platings.json")
    h=from_git(HANDLE,BILL+"cr161-gallery/evidence.json")
    stages=cages_and_motion(n)
    data=dict(handle=handle_table(h,w["seat"],read("squares-evidence.json")),
              passage=u13_passage(w,p,re,n),leaves=leaves(w,re,stages),
              motion=stages,mutual=correspond(p,re,w))
    draw(data,args.out)
    (args.out/"cr173-one-handle.json").write_text(json.dumps(data,indent=2,ensure_ascii=False,sort_keys=True)+"\n")


if __name__=="__main__":
    main()
