"""Render the corrected CR-168 Calibrationing supplement from pinned geometry."""
import argparse
import json
from math import atan2, cos, degrees, dist, sin, sqrt
from pathlib import Path
import sys

sys.dont_write_bytecode = True
from plate import BILL, COMPOSITION, HALL, SEAL, STAGE_SEAL, X, Y, Z, Plate, add, cross, dot, fmt, from_git, link, mul, sub

CORRECTION = "ecc6c8c3a5f17d244c808ec070cd138c5c544b7a"
PRINT = "docs/correspondencing/conjoint-cr168-round-one-calibrationing-three-bumps-ribbon-passageway-2026-12-21.md"
LEAVES = "075013ddae743be1309add95f87c7d38fb26da07"
LEAF_PATH = BILL+"cr164-leaves/evidence.json"
TOES = "2b38e6f2b93e47a354c40afe0680626365ccb3e5"
RETURN = COMPOSITION.replace("composition.json", "return-interval.json")
GAUGE = "f8d00640c2fb1b4bd66fb36d3258c424fedacc46"


def unit(v):
    return mul(v, 1/sqrt(dot(v,v)))


def signed_turn(frm, to, around):
    return degrees(atan2(dot(around,cross(frm,to)), dot(frm,to)))


def rodrigues(v, axis, angle):
    return add(add(mul(v,cos(angle)),mul(cross(axis,v),sin(angle))), mul(axis,dot(axis,v)*(1-cos(angle))))


def minimal_transport(v, first, last):
    normal=cross(first,last)
    normal_length=sqrt(dot(normal,normal))
    if normal_length < 1e-12:
        assert dot(first,last) > 0
        return v
    return rodrigues(v,mul(normal,1/normal_length),atan2(normal_length,dot(first,last)))


def cut_z(a,b,z,bounds):
    t=(z-a[2])/(b[2]-a[2])
    p=add(a,mul(sub(b,a),t))
    u,v=sub(p,bounds[0])[:2]
    w,h=sub(bounds[1],bounds[0])[:2]
    margin=min(u,v,w-u,h-v)
    return dict(point=p, parameter=t, within_segment=0<=t<=1, uv=[u/w,v/h],
                finite_hit=0<=t<=1 and margin>=0, margin=margin)


def line_distance(p,a,b):
    v=sub(b,a)
    t=max(0,min(1,dot(sub(p,a),v)/dot(v,v)))
    return dist(p,add(a,mul(v,t)))


def section(center,tangent,width,thickness):
    across=X
    binormal=unit(cross(tangent,across))
    corners=[add(center,add(mul(across,w*width),mul(binormal,h*thickness)))
             for w,h in [(-.5,-.5),(.5,-.5),(.5,.5),(-.5,.5)]]
    return {"center":center,"basis":[across,binormal,tangent],"width":width,
            "thickness":thickness,"corners":corners}


def calculate(n,atlas):
    scene=atlas["native"]
    l=from_git(LEAVES,LEAF_PATH)
    archive=from_git(STAGE_SEAL,RETURN)
    twn=from_git(TOES,BILL+"cr166-toes/evidence.json")
    a,b=[n["collar"][chart] for chart in ("A","B")]
    base,*basis=n["chart_marks"]
    basis=[sub(v,base) for v in basis]

    def to_b(p):
        return add(base,[sum(basis[i][j]*p[i] for i in range(3)) for j in range(3)])

    def to_a(p):
        return [dot(sub(p,base),v) for v in basis]

    names=("xtToXt","xtTowardYt","ytToXt","ytTowardYt")
    lengths={chart:{name:dist(*n["collar"][chart][name]) for name in names}
             for chart in ("A","B")}
    assert all(abs(x-6)<1e-12 for chart in lengths.values() for x in chart.values())
    assert a["xtTowardYt"][::-1]==a["ytToXt"] and b["xtTowardYt"][::-1]==b["ytToXt"]
    collar_inverse=max(dist(p,to_a(q)) for name in names for p,q in zip(a[name],b[name]))
    assert collar_inverse<1e-12
    assert n["turn"] is None
    parts=n["half_sections"]
    boundaries=[{"station":0,"source":"/seam/halfSections/0/path/0","point":parts[0]["path"][0]},
                {"station":1,"source":"/seam/halfSections/0/path/6","point":parts[0]["path"][6]},
                {"station":4,"source":"/seam/halfSections/3/path/6","point":parts[3]["path"][6]},
                {"station":5,"source":"/seam/halfSections/4/path/7","point":parts[4]["path"][7]}]
    for row,nominal in zip(boundaries,[0,*n["calibration"]["boundaries"]]):
        row["nominal"]=nominal
        row["point_B"]=to_b(row["point"])
    slate=l["native"]["source_slate"]
    corners=slate["native"][0][:-1]
    bounds=[corners[0],corners[2]]
    slate_center=slate["center"]
    seam=scene["FOUR"]["seam"]
    bar=scene["bar"]
    bar_center=[sum(c)/2 for c in zip(*bar)]
    width,thickness=.20,.04
    stations=[]
    for label,z in (("Before Slate", -1.4),("At Slate",slate_center[2]),
                    ("SEAM / Monitor support",seam[0][2])):
        center=[*slate_center[:2],z]
        profile=section(center,Z,width,thickness)
        profile["label"]=label
        profile["corners_B"]=[to_b(p) for p in profile["corners"]]
        profile["center_B"]=to_b(center)
        profile["basis_B"]=[sub(to_b(v),base) for v in profile["basis"]]
        profile["reverse_basis_A"]=[profile["basis"][0],mul(profile["basis"][1],-1),mul(Z,-1)]
        profile["reverse_corners_A"]=[profile["corners"][i] for i in (3,2,1,0)]
        assert dot(cross(*profile["reverse_basis_A"][:2]),profile["reverse_basis_A"][2]) > .99999
        stations.append(profile)
    measured_roll=signed_turn(stations[0]["basis"][0],stations[-1]["basis"][0],Z)
    assert measured_roll == 0
    earlier_needle=atlas["historical_parts"]["needle"]["anchor"]
    aim=cut_z(earlier_needle,bar_center,slate_center[2],bounds)
    assert aim["within_segment"] and not aim["finite_hit"]
    rails=l["comparison"]["keyboard_corner_crossings_sampled"]
    for row in rails:
        row["minimum_to_filed_bar_line"]=line_distance(row["point"],*bar)
        row["point_B"]=to_b(row["point"])
    assert sum(row["margin"]>=0 for row in rails)==2
    straight={"sections":stations,"angles_between_width_axes_deg": measured_roll,
              "aperture_corners":corners,"slate_bounds":bounds,"seam":seam,"bar":bar,
              "bar_center":bar_center,"bar_nearest_distance":line_distance(stations[-1]["center"],*bar),
              "bar_directed_alternative":aim,
              "needle_historical_point":earlier_needle,
              "needle_to_first_trial_section_gap":dist(earlier_needle,stations[0]["center"]),
              "axis_A":Z,"axis_B":sub(to_b(Z),base),"reverse_A":mul(Z,-1),
              "actual_material_hand":None,"actual_supported_slate_to_bar":None,"post_bar_frame":None,
              "path_binding": [
                  {"office":"CUBICAL Letter Cage","qualified_exit":None},
                  {"office":"NEVER-ENDING BOBBINING STRINGING THING","same_occurrence_frame":None},
                  {"office":"Quilling Stitching Needle","registered_material_frame":None},
                  {"office":"Slate","prepared_frame":stations[1],"mounted":None},
                  {"office":"S-E-A-M","prepared_frame":stations[2],"mounted":None},
                  {"office":"transverse Bar OVER ACROSS the Monitor","source_line":bar,"receiving_frame":None},
                  {"office":"Projectioning Crossing / receiving","same_occurrence_frame":None}
              ]}
    assert straight["bar_nearest_distance"]>1.29
    leaf_read={}
    for key,leaf in l["leaves"].items():
        rows=leaf["A"]
        first=rows[0]["basis"][0]
        width_axis=first
        start_tangent=rows[0]["basis"][2]
        t=start_tangent
        for frame in rows[1:]:
            tangent=frame["basis"][2]
            width_axis=minimal_transport(width_axis,t,tangent)
            t=tangent
            assert dot(cross(*frame["basis"][:2]),t)>.99999
        tail=rows[-1]
        roll=signed_turn(width_axis,tail["basis"][0],t)
        turn=degrees(atan2(sqrt(dot(cross(start_tangent,t),cross(start_tangent,t))),dot(start_tangent,t)))
        leaf_read[key]={
            "sampled_bend_deg":turn,"sampled_frame_rotation_vs_parallel_transport_deg":roll,
            "samples": [rows[i] for i in (0,16,32,48,64)],
            "chart_inverse_error":leaf["chart_inverse_residual"],"centerline":[r["center"] for r in rows],
            "physical_locked_roll":None,"comparator":"CR-164 detached curved leaf frame construction"}
    ret=[{"hand":c["hand"],"first":c["frames"][0],"middle":c["frames"][4],"last":c["frames"][-1],
          "degrees":degrees(c["frames"][-1]["roll"])} for c in archive["candidates"]]
    assert [r["degrees"] for r in ret]==[180,-180] and archive["twist"]["angle"] is None
    up_a=[n["body"]["eye"], [4.5,6.5,1.5]]
    up_b=[[1.97,3.91,-1],[3,3.9363961030678926,-.3636038969321073]]
    needed_baseline=link(GAUGE,BILL+"airiness-gauge-cr165-xxv.md")
    return {"authority":link(CORRECTION,PRINT),"sealed_native":n,"collar_lengths":lengths,
            "collar_inverse":collar_inverse,"calibration_boundaries":boundaries,
            "bound_intervals":None,"first_unsupported_joint":"Two ordered directed finite same-occurrence contacts on the elected receiving Line.",
            "straight":straight,"detached_leaves":leaf_read,
            "slate_controls":{"narrow_margin":l["slit"]["minimum_root_margin"],
                              "curved_center":l["comparison"]["keyboard_center_curved"],
                              "chord":l["comparison"]["keyboard_center_straight"],
                              "rails":rails,"cap_margin":l["comparison"]["native_cap_projection_margin"]},
            "slit_corners":l["slit"]["A"],"historical_twist":archive["twist"],"historic_return_trials":ret,
            "recorded_body":{"mouth_to_slate":l["native"]["mouth_to_slate"],"chest":l["native"]["chest"],
                             "feeder":l["voicing_feeder"]["A"],"heart_mount":None,"cord_mount":None,
                             "exact_voicing_mount":l["native"]["exact_mounted_voicing_origin"]},
            "retained":{"address":l["addresses"]["rows"][0],"file":l["addresses"]["file"],
                        "term":l["addresses"]["term"],"other_slots":len(l["addresses"]["rows"])-1,
                        "separate_17":l["addresses"]["separate_17"]},
            "guide":{"local_angle_degrees":101.25,"global_degrees":90,"workshop":twn["workshop"],
                     "native_doll_miss":twn["optics"]["nativeDollMiss"],"guide_mount":None},
            "regards":{"eye_to_eighth_A":up_a,"perch_to_wall_A":up_b,"target_distance":dist(up_a[1],up_b[1]),
                       "eye_doll_margin":-1.683333333,"perch_doll_margin":-3.1681511145284125,
                       "source":needed_baseline},
            "pins":{"leaf_operand":link(LEAVES,LEAF_PATH),"ribbon_return":link(STAGE_SEAL,RETURN),
                    "collar_producer":link(STAGE_SEAL,"lib/public_situation_machine_turn_zero/architecture/collar_registration.ex"),
                    "receiving":link(STAGE_SEAL,"lib/public_situation_machine_turn_zero/architecture/at_rest_receiving_course.ex#L302-L339"),
                    "calibration_report":link("77d7069756705ed9ff88ba15dfa23cf7802de9f7","docs/correspondencing/gobbs-calibrationing-pointingable-three-bumps-report.md")}}


def build(e,out):
    n=e["sealed_native"]
    p=Plate("B02-calibrationing","Calibrating FROM HERE","FIXED SEATED DATUM · PROSPECTIVE BODY FIT")
    body=n["body"]
    p.drawing("A · Z →  Y ↑",[
        ("Groundward / ONE Seat","source",[[body["groundward"],body["seat"]]]),
        ("Sacral / both Hips","comparison",[[body["sacral"],h] for h in body["hips"].values()]),
        ("Eye / Cup","focus",[[body["eye"]],[body["soundCup"]]]),
        ("World ZERO","reference",[[body["zero"]]])],(Z,Y),height=246)
    p.note("Invariant origin", "Groundward (3,0,−3), Seat ONE (3,1,−3) and Eye (3,1.63,−3) retain their own addresses. World ZERO is (3,0,−2).")
    p.note("Ground through FOUR", "Floor, Ground, HERE Square and WEDGING precede signed Regard. Preserve .04 CUBICAL stock, both A references and independent Eye pivot.")
    p.note("J168-11 · Cushioning", "The fixed Seat comparison preserves all four Roller Feet obligations. Loaded contacts and the original three-part cushion ledger remain open.","hold")
    p.finish(out,"03e35642 · TraversalingPurchase / AtRestBodilySection")

    p=Plate("F02-three-bumps","THREE Bumps","FILED NOMINAL STATIONS · NOT LOADED LENGTHS")
    p.drawing("A · Z →  Y ↑ · five filed half-sections",[
        ("Big 0→1","source",[n["half_sections"][0]["path"]]),
        ("Medium 1→4","comparison",[f["path"] for f in n["half_sections"][1:4]]),
        ("Little 4→5","focus",[n["half_sections"][4]["path"]]),
        ("Filed boundary points","hold",[[q["point"]] for q in e["calibration_boundaries"]])],(Z,Y),height=234)
    p.note("0 → 1   Big   ·   0 → .50", "XT TOWARD XT FROM HERE. The ROOMING reference is XT TO XT; the nearer Table UP and intermediate Bar contact keep their own addresses.")
    p.note("1 → 4   Medium   ·   .50 → 2.00", "XT TOWARD YT with reciprocal YT TOWARD XT. Three half-sections keep the same surveyed order.")
    p.note("4 → 5   Little   ·   2.00 → 2.50", "FROM YT TOWARD YT TOWARD HERE. Earlier OUT qualification and the ordinary successor Tail retain their own offices.")
    p.finish(out,"GroundwardUpstanding.calibration/0 · CardThreshold halfSections")

    p=Plate("F03-collar-circuit","Collar: FOUR directed lines","SIX EX-TENTS EACH · SEPARATE TERMINAL")
    a,b=n["collar"]["A"],n["collar"]["B"]
    for chart,pose,plane in (("A",a,(X,Y)),("B",b,(X,(0,0,-1)))):
        p.drawing(chart+" · signed elevation projection",[
            ("XT TO XT","comparison",[pose["xtToXt"]]),
            ("Through and reversed","source",[pose["xtTowardYt"]]),
            ("YT TOWARD YT from T","focus",[pose["ytTowardYt"]]),
            ("Opening PIN P / terminal T","hold",[[pose["xtToXt"][0]],[pose["pinning"]["terminal"]]])],plane,height=170)
    p.note("Ordered same-reference return","P→P+6X. P→P+6Y. P+6Y→P. Native continuation begins at separately filed /01 terminal T→T+6Y.")
    p.note("J168-12 · Competing measured roles","Groundward ONE, presentation Bar FOUR and Collar SIX retain distinct identities. CHAINING, STRINGING and ONE Handle still require a source-bound loaded join.","hold")
    p.finish(out,"03e35642 · CollarRegistration.prospective/3 · A/B signed data")

    p=Plate("D02-slate","Voicing and the Slate","BODILY PRETEND MOUNT · STRAIGHT AHEAD APPOINTED")
    s=e["straight"]
    c=e["recorded_body"]
    p.drawing("A · Z →  Y ↑ · signed source comparisons",[
        ("Filed Mouth to Slate","source",[c["mouth_to_slate"]]),
        ("Trial Mouth to Slit","comparison",[c["feeder"],e["slit_corners"]+[e["slit_corners"][0]]]),
        ("Chest landmark","focus",[[c["chest"]]]),
        ("Native Slate face","reference",[s["aperture_corners"]+[s["aperture_corners"][0]]])],(Z,Y),height=245)
    p.note("Voicing Boxing and ordinary device","Chest and Mouth are filed references. Heart, vocal cord and throat mounts are developing. The ordinary device’s physical Keyboard remains wherever the Human uses it.")
    p.note("J168-13 · Need one registered body section","Trace the authored Cage occurrence through the continuing Stringing, Quilling Stitching Needle and Slate to S-E-A-M. Preserve one exact File, TERM and material identity.","hold")
    p.finish(out,"CR-164 Voicing and Slate evidence · corrective Human PRINT ecc6c8c3")

    p=Plate("D03-ribbon-sections","Straight Ribbon sections","INCOMING TRIAL · CONSTANT T, U AND V")
    for r in s["sections"]:
        p.drawing(r["label"]+"   ·   z="+str(r["center"][2]),[
            ("Ordered section edges","source",[r["corners"]+r["corners"][:1]]),
            ("Center · axis T +Z","focus",[[r["center"]]])],(X,Y),height=90)
    p.note("Transverse frame", "T = +Z, width U = +X, V = +Y. Plane normal T. Trial cross-section .20 × .04. The fixed-profile transport gives 0° incoming rotation.")
    p.note("J168-14 · Ends remain open","Needle mount, loaded passage into Bar and after-Bar section are NIL. Earlier curved leaves and the N ±180° return trials are independent comparisons.","hold")
    p.finish(out,"Straight-ahead corrective PRINT ecc6c8c3 · detached forward comparison")

    p=Plate("G02-two-contacts","Toward the transverse Bar","STRAIGHT PROPOSALS · NO BOUND INTERVAL")
    p.drawing("A · Z →  Y ↑",[
        ("Incoming normal trial","source",[[r["center"] for r in s["sections"]]]),
        ("Historical Needle → Bar","hold",[[s["needle_historical_point"],s["bar_center"]]]),
        ("Filed Bar and S-E-A-M","focus",[[s["bar_center"]],[s["sections"][-1]["center"]]]),
        ("Native Slate bounds","reference",[s["aperture_corners"]+[s["aperture_corners"][0]]])],(Z,Y),height=226)
    p.note("Two straight controls",f"Slate normal reaches the S-E-A-M at z=−1, missing the filed Bar line by {s['bar_nearest_distance']:.2f}. Aiming directly to Bar from the historical Needle misses finite Slate by {abs(s['bar_directed_alternative']['margin']):.6f}.")
    p.note("J168-15 · Two contacts still due","The older curved comparator’s Slate center HIT and two in-face corner crossings belong to a different trial. Verify two ordered directed contacts on one elected Line, material occurrence and signed Return.","hold")
    p.finish(out,"03e35642 receiving-course refusal · corrective PRINT ecc6c8c3")

    p=Plate("E02-guide","Doll: Toes and signed guide","WORKSHOP GEOMETRY · SAME-OCCURRENCE MOUNT HELD")
    g=e["guide"]["workshop"]
    p.drawing("Workshop R · Z →  Y ↑",[
       ("Leading / Trailing Toe","source",[g["toePoints"]]),
       ("Separate loop","comparison",[g["loop"]]),
       ("Native rail comparison","focus",[[g["guideRail"]]])],(Z,Y),height=238)
    p.note("An off-chord point is needed","Whole guide 90° and historical local normal 101.25° have distinct operands. Two Toes admit rotation about their chord; the loop is a separate guide.")
    p.note("J168-16 · Retain the misses","Native direct Doll margin −3.168151 EX-TENTS. Same authored A, signed Toe pair, guide point and actual receiver must agree. COB Return is an independent office.","hold")
    p.finish(out,"CR-166 exact native R and CR-167 whole-guide comparison")

    p=Plate("F04-oag","OAG FOR PRETENDING","FIXED EYE AND ORIGIN · DISTINCT UP BY AND OUT BY")
    point=n["bodily"]["pointing"]
    origin=point["origin"]
    p.drawing("A · Z →  Y ↑ · signed local directions",[
       ("UP BY · +Y","source",[[origin,add(origin,mul(n["directions"]["up"],.5))]]),
       ("OUT BY · +Y/+Z","comparison",[point["outComparison"]]),
       ("Independent Eye aim","focus",[[point["inheritedPointing"]["from"],point["inheritedPointing"]["point"]]]),
       ("Gauge return section","hold",[n["gauge"]["section"]])],(Z,Y),height=226)
    p.note("Calibration constraint","THREE is the invariant Table. SIX is the Reliable Reference Arc. The half-extent OUT comparison is at 45°; it keeps the independent Eye and fixed originating HERE.")
    p.note("J168-17 · Two UP receivers","Inherited EIGHT opening and the connected LONGHOUSE upper Wall differ by 3.506435 EX-TENTS. Both direct courses miss the Doll housing in their finite scope.","hold")
    p.note("First touch","The appointed Pointingable Thing follows Standing, Pretending Stick and COB ALONGSIDE WITH. Forehead/Eye LOCK and Gallery ENVISIONIZINGMENTINGABLE are developing. Acquired Tail remains separate.")
    p.finish(out,"03e35642 native OAG / Pointingable · signed CR-165 UP controls")


if __name__=="__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("native",type=Path)
    parser.add_argument("--atlas",type=Path,default=Path(__file__).with_name("measurements.json"))
    parser.add_argument("--out",type=Path,default=Path(__file__).parent)
    args=parser.parse_args()
    args.out.mkdir(parents=True,exist_ok=True)
    evidence=calculate(json.loads(args.native.read_text()),json.loads(args.atlas.read_text()))
    build(evidence,args.out)
    (args.out/"calibration-evidence.json").write_text(json.dumps(evidence,sort_keys=True,separators=(",",":"))+"\n")
