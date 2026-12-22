"""Generate the CR-168 HALFs and COB Tip source comparisons."""
import argparse
from fractions import Fraction
import json
from math import dist, sqrt
from pathlib import Path
import sys

sys.dont_write_bytecode = True
from plate import BILL, ISO, STAGE_SEAL, X, Y, Z, Plate, add, cross, dot, from_git, mul, sub
from squares import XY, XZ, ZY, chart, closed, plane_cut, turn, unit

FOLDER = Path(__file__).parent
OPERATING = "docs/architecture/inspectioning/one-working-machine/operating-witness.json"
ARCHIVED_HELIX = "88b6349646e0bb8febb20ba8ad1998407ecfe857"
EPS = 1e-10


def read(name):
    return json.loads((FOLDER / name).read_text())


def halfs(native, prior):
    z0, g, seat = native["zero_one"]
    w = prior["circle"]["common_endpoint"]
    bar_ground = [w[0],0,w[2]]
    radius = prior["circle"]["ground"]["radius"]
    rim = add(g,mul(Z,radius))
    far_rim = add(g,mul(Z,-radius))
    chain = [g,z0,rim,bar_ground]
    marks = native["charts"]
    assert [dist(a,b) for a,b in zip(chain,chain[1:])] == [1,.5,.5]
    prepared = native["halves"]
    assert all(abs(dist(*row["points"])-.5) < EPS for row in prepared)
    assert prepared[0]["points"][1] == prepared[1]["points"][0]
    seated = [*prepared[0]["points"],prepared[1]["points"][1]]
    poses = {}
    for angle in (0,-45,-90,90):
        points = [turn(pt,g,X,angle) for pt in chain]
        restored = [turn(pt,g,X,-angle) for pt in points]
        residual = max(dist(a,b) for a,b in zip(restored,chain))
        assert residual < EPS
        poses[str(angle)] = dict(A=points,returned=restored,error=residual,**chart(points,marks))
    assert dist(poses["-90"]["A"][1],seat) < EPS
    assert dist(poses["90"]["A"][1],seat) == 2
    return dict(ground_chain=chain,ground_chart=chart(chain,marks),
                ground_signed_halfs=[sub(rim,z0),sub(bar_ground,rim)],
                ground_reverse=[bar_ground,rim,z0],far_rim=far_rim,
                seated_native=prepared,seated_chain=seated,seated_chart=chart(seated,marks),
                developed=1,seated_chord=dist(seated[0],seated[-1]),
                poses=poses,half_office_transfer=None,native_first_xt_fold=None)


def tip(native, prior):
    operating = from_git(ARCHIVED_HELIX,OPERATING)
    route = operating["route"]
    tail = route["ribbon"][-1]
    marks = native["charts"]
    assert "Tail at Table" in tail["id"]
    signed = [mul(tail["up"],sign*.01) for sign in (-1,1)]
    tail_axis = tail["axis"]
    transported = dict(A=signed, B=[sub(chart([p],marks)["B"][0],marks[0]) for p in signed],
                       axial_components=[dot(v,tail_axis) for v in signed],
                       groundward_half_components=[dot(v,Z) for v in signed])
    assert transported["axial_components"] == transported["groundward_half_components"] == [0,0]
    assert abs(dist(tail["vertices"][0],tail["vertices"][3])-.02) < EPS
    assert dist(native["table"]["sections"][-1]["center"],tail["point"]) < EPS
    allowance, purchase, gap = map(Fraction, ("0.10","0.01","1.30"))
    widths = [allowance-purchase,purchase,gap,purchase,allowance-purchase]
    levels = [0.]
    for i in range(len(widths)):
        levels.append(float(sum(widths[:i+1])))
    old_purchases = from_git("09eb504195cf6d52cc755013af15b5ab71283b4a",
                             BILL+"reciprocal-workshop/scissors-gauge-bar-witness.json")
    purchased = old_purchases["authored_turns"][-1]["purchases"]
    original_01 = {}
    for name in ("here","over_across"):
        def endpoints(side):
            row = purchased[side][name]
            return row if name == "here" else [row["from"],row["toward"]]
        points = endpoints("A")
        signed_points = chart(points,marks)
        assert abs(dist(*points)-.01) < EPS
        assert max(dist(p,q) for p,q in zip(signed_points["B"],endpoints("B"))) < EPS
        delta = sub(points[1],points[0])
        original_01[name] = dict(A=points, B=endpoints("B"), direction=delta,
                                 A_return=points[::-1], B_return=endpoints("B")[::-1],
                                 projected_through_R58=dot(delta,tail_axis))
    before = prior["circle"]["common_endpoint"]
    k = prior["circle"]["bar"]["center"]
    assert abs(dist(before,k)-float(gap)) < EPS
    seat = prior["one"]["seat"]
    return dict(tail=tail, tail_chart=chart(tail["vertices"],marks),
                cob=route["cobAtTable"],table=route["table"],support=route["support"],
                signed_offsets=transported,earlier_source_01=original_01,
                budget=levels,budget_reverse=levels[::-1],
                allowance=float(allowance),purchase=float(purchase),clear_each=float(allowance-purchase),
                proposed_sum=float(sum(widths)),historical_net=float(Fraction(".90")-2*purchase),
                mounted_budget_axis=None, mounted_tip_to_groundward=None,
                gap_vector=sub(before,k),seat_to_K=sub(k,seat),seat_to_K_distance=dist(k,seat),
                helical=native["helical"],helical_stations=native["helical_stations"])


def body(native, prior):
    frames = native["frames"]
    neutral = frames["A"]["0"]
    marks = native["charts"]
    p = neutral["sacral"]
    a,b = [neutral["hips"][side] for side in ("left","right")]
    axis = native["gimbal"]["axis"]
    pan = neutral["seat"]
    comps = {}
    for angle in (0,25,-25):
        row = frames["A"][str(angle)]
        carried = [row["hips"][side] for side in ("left","right")]
        reciprocal = chart(carried,marks)
        expected = frames["B"][str(angle)]["hips"]
        restored = [turn(point,p,axis,-angle) for point in carried]
        assert max(dist(pt,expected[key]) for pt,key in zip(reciprocal["B"],("left","right"))) < EPS
        assert max(dist(pt,source) for pt,source in zip(restored,(a,b))) < EPS
        assert row["seat"] == pan and row["sacral"] == p
        comps[str(angle)] = dict(hips=carried,restored=restored,sections=row["hipSections"],
                                  optical_eye=row["eye"], **reciprocal)
    n = cross(sub(a,p),sub(b,p))
    w = prior["circle"]["common_endpoint"]
    k = prior["circle"]["bar"]["center"]
    g = prior["one"]["ground"]
    return dict(seat=pan,sacral=p,axis=axis,hips=[a,b],offsets=[sub(a,p),sub(b,p)],
                hip_span=dist(a,b),area=sqrt(dot(n,n))/2,ordered_normal=unit(n),
                projections={"K_to_P":[k,p],"W_to_P":[w,p],"P_to_G":[p,g]},
                vertical_sacral_foot=[p[0],0,p[2]], poses=comps, installed_support=None)


def residual(g, sacral, w, far_rim, radius, marks):
    source = [w,sacral]
    t = Fraction(24,13)
    shift = Fraction(1,120)
    changed = [sacral[0],sacral[1],float(Fraction(-19,6))]
    opposite = [sacral[0],sacral[1],sacral[2]-float(shift)]
    ground = {}
    for name, p in (("original",sacral),("toward_monitor",changed),("away_from_monitor",opposite)):
        cut = plane_cut(w,p,g,Y)
        back = plane_cut(p,w,g,Y)
        assert abs(cut["t"]-float(t)) < EPS and abs(back["t"]+11/13) < EPS
        gap = dist(cut["point"],far_rim)
        assert cut["point"][2] < far_rim[2]
        ground[name] = dict(line=[w,p], cut=cut,return_cut=back,outside_far_rim=gap,
                            **chart([w,p,cut["point"]],marks))
    excess = float(t*shift)
    assert abs(ground["toward_monitor"]["outside_far_rim"]-.50) < EPS
    return dict(ground=ground,far_rim=far_rim,shift=float(shift),endpoint_shift=excess,
                remainder=float(Fraction(".02")-t*shift),physical_allocation=None,
                fixed_monitorward_margin=radius-dist([g[0],g[1],w[2]],g))


def rooming(atlas, calibration, prior, tip_data, marks):
    optics = calibration["regards"]
    a,b = (optics[key] for key in ("eye_to_eighth_A","perch_to_wall_A"))
    displacement = sub(a[-1],b[-1])
    length = dist(a[-1],b[-1])
    assert abs(length-optics["target_distance"]) < EPS
    room = atlas["stage"]["roomings"][0]
    return dict(a_ray=a,b_ray=b,a_ray_B=chart(a,marks)["B"],b_ray_B=chart(b,marks)["B"],
                receiver_delta_A=displacement,receiver_distance=length,
                up_component=displacement[1],horizontal_component=dist([displacement[0],0,displacement[2]],[0,0,0]),
                arithmetic=3.5,delta=length-3.5,W=prior["circle"]["common_endpoint"],
                height_interval=[1.,1.75,2.5],K=prior["circle"]["bar"]["center"],
                near=prior["near"]["faces"]["c-pane-near"], room={key:room[key] for key in (
                    "id","center","threshold","first","door_corners","mounted","near_cuts"
                )},table=tip_data["table"],finite_misses=[optics["eye_doll_margin"],optics["perch_doll_margin"]],
                mounted_unit_bridge=None)


def gather(native):
    atlas = read("measurements.json")
    previous = read("head-tail-evidence.json")
    calibration = read("calibration-evidence.json")
    squares = read("squares-evidence.json")
    assert native["seal"] == STAGE_SEAL and native["turn"] is None
    h = halfs(native,previous)
    t = tip(native,previous)
    b = body(native,previous)
    w = previous["circle"]["common_endpoint"]
    g = h["ground_chain"][0]
    r = residual(g,b["sacral"],w,h["far_rim"],1.5,native["charts"])
    return atlas,previous,squares,dict(
        halves=h, tip=t, body=b, residual=r,
        rooming=rooming(atlas,calibration,previous,t,native["charts"]),
        source_seal=STAGE_SEAL,one_movement="appointed; no conjoined actuator or fitted receipt"
    )


def draw(atlas, previous, squares, e):
    h,t,b,r,q = (e[key] for key in ("halves","tip","body","residual","rooming"))
    circles = previous["circle"]
    crossing = circles["registered_four"]
    g,k = circles["ground"],circles["bar"]
    origin,z0,rim,face = h["ground_chain"]
    finish = lambda p, credit: p.finish(FOLDER, credit)

    p = Plate("B06-groundward-halves","HALF FOR HERE · HALF OVER ACROSS","Groundward chain · native seated relation")
    p.drawing("A  /  Groundward plan", [
        ("Groundward original rim","source",[closed(g["rim"])]),
        ("G→WORLD ZERO · ONE","reference",[[origin,z0]]),
        ("ZERO→rim · HALF","comparison",[[z0,rim]]),
        ("Rim→Bar plane · HALF","focus",[[rim,face]]),
        ("Section at Bar plane","hold",[circles["bar_disk_section"]])],XZ)
    p.drawing("A  /  native prepared seated HALFs", [
        ("HALF FOR HERE","source",[h["seated_chain"][:2]]),
        ("HALF FROM OVER ACROSS","comparison",[h["seated_chain"][1:]]),
        ("Reciprocal chord","reference",[[h["seated_chain"][0],h["seated_chain"][-1]]])],XZ,212)
    p.note("Native sequence returns exactly","Seated −Z HALF then +X HALF gives one developed extent and chord .707107. Groundward +Z and +Z HALFs have a different origin and order.")
    p.note("An appointed HALF can change office","Follow the same marked HALF from Projectioning to Groundward. Exact material identity, support and the phase of transfer remain to be filed.", "status")
    finish(p,"Native Computatorium half-here and half-across · Landinging disk · signed A/B inverse")

    p = Plate("E05-cob-tip-purchasing","Purchasing WITHIN the allowance","R58 finite stock · two .01 offices")
    tail = t["tail"]
    p.drawing("R58  /  Table and finite terminal face", [
        ("Filed Table outer rim","source",[squares["table"]["source_poses"]["0"]["bounds"]["upper"]["outer"]]),
        ("Tail face and COB UP","focus",[closed(tail["vertices"]),[tail["point"],t["cob"]]]),
        ("Table center to Tail","comparison",[[t["table"]["center"],tail["point"]]])], ISO)
    p.drawing("R58  /  terminal face detail", [
        ("Outer ordered face","source",[closed(tail["vertices"])]),
        ("Separate local ±.01","comparison",[[tail["point"],add(tail["point"],offset)] for offset in t["signed_offsets"]["A"]])], ZY,180,metric=False)
    p.drawing("Budget  /  detached scalar sequence", [
        (".09 + .01 + 1.30 + .01 + .09","comparison",[[[x,0,0] for x in t["budget"]]]),
        ("Two inward reserves","focus",[[[x,0,0]] for x in t["budget"][1:-1]])],XY,145,metric=False)
    p.note("Keep the two source frames",".90−.01−.01=.88 in CR-074. Both R58 offsets are local UP and have zero Table-ACROSS component. .10 each leaves .09 each in the new scalar proposal.")
    p.note("Missing finite tip transfer","Table tail stock, 1.30 Bar Y separation, and 1.50 Groundward XZ radius need a measured common support and ordered local transform.", "status")
    finish(p,"CR-074 · R58 assembled route · HelicalNext independent pitch and stations")

    p = Plate("B07-sacral-hips","Sacral PITTONING and TWO Hips","Fixed Seat · signed carried bodily comparison")
    p.drawing("A  /  registered support candidates", [
        ("Seat and sacral","source",[[b["seat"],b["sacral"]]]),
        ("Two native hips","comparison",[closed([b["sacral"],*b["hips"]])]),
        ("25° Regarding comparison","focus",[closed([b["sacral"],*b["poses"]["25"]["hips"]])]),
        ("−25° opposite control","hold",[closed([b["sacral"],*b["poses"]["-25"]["hips"]])])],ISO,235)
    p.drawing("A  /  three differentiated courses", [
        ("K→P normal","source",[b["projections"]["K_to_P"]]),
        ("W→P inclined","comparison",[b["projections"]["W_to_P"]]),
        ("P→registered G","focus",[b["projections"]["P_to_G"]]),
        ("Vertical foot of P","hold",[[b["sacral"],b["vertical_sacral_foot"]]]),
        ("Far side trial cuts","reference",[[row["cut"]["point"]] for row in r["ground"].values()])],ZY)
    p.note("Seated body and exact inverse","Hip span .350000. The native gimbal comparison rotates about −Y through P. Both hips return. Actual supported joint and material transfer remain open.")
    p.note("The far-rim refusal","Original Ground cut misses by .515385. P +1/120 Z gives the detached .50 result. P −1/120 gives .530769. Native P stays fixed.", "status")
    finish(p,"Groundward body source · EmbodiedRegarding · exact sealed support and CR-125 far-rim control")

    p = Plate("C03-rooming","ROOMING and UP UPON Table","3.50 comparison · two spatial receivers")
    p.drawing("A  /  differentiated receiver directions", [
        ("Existing ROOMING door","reference",[closed(q["room"]["door_corners"])]),
        ("Prepared Table rim","source",[squares["table"]["source_poses"]["0"]["bounds"]["upper"]["outer"]]),
        ("Eye→EIGHTH","comparison",[q["a_ray"]]),
        ("NINTH→Wall","focus",[q["b_ray"]]),
        ("Receiver separation","hold",[[q["a_ray"][-1],q["b_ray"][-1]]])],ISO)
    p.drawing("A  /  vertical comparison only", [
        ("1.00 to 2.50","comparison",[[[3,y,-3] for y in q["height_interval"]]]),
        ("Midpoint 1.75","focus",[[[3,1.75,-3]]]),
        ("W and K source heights","source",[[q["K"],q["W"]]]),
        ("Literal Near Glass","reference",[closed(q["near"])])],ZY,228)
    p.note("3.50 and 3.506435","HALF of FOUR plus 1.50 gives 3.50. Twice the midpoint of heights 1.10 and 2.40 also gives 3.50. The separate UP receivers are 3.506435 apart.")
    p.note("Independent retainers","The receiver Y component is 2.563604. Preserve both finite Doll misses and the actual ROOMING threshold, Table and owner registrations.", "status")
    finish(p,"CR-167 ROOMING/01 · Table rim · two independent signed UP lines and retained Near Glass")

    p = Plate("G07-same-cob-halves","One COB · one particular HALF","Before · carried comparison · returned")
    for angle, label in [("0","Before: original extent"),("-45","During: detached carrier"),("-90","After: detached UP ONE")]:
        pose = h["poses"][angle]["A"]
        p.drawing(label.replace(":"," /"), [
            ("G→WORLD ZERO source","reference",[[origin,z0]]),
            ("First marked HALF","comparison",[pose[1:3]]),
            ("Second marked HALF","focus",[pose[2:]]),
            ("Fixed G and Seat ONE","source",[[origin,b["seat"]]])],ZY,178)
    p.note("HEAD holds · TAIL advances when qualified","Both centers remain registered. Holding the source and exact return is distinct from advancement. The −90° trial around G returns by +90°.")
    p.note("Where does the HALF change office?","A carried length stays .50 in every pose. Recover the elected tracked edge, actual receiver and direction before assigning Projectioning to Groundward.", "status")
    finish(p,"Native First XT fold empty · original one-movement appointment · signed G comparison")

    p = Plate("H04-conjoint-half-tip","Projectioning toward Groundward","Signed section · HALF, Crossing, sacral return")
    p.drawing("A  /  fixed support and Crossing", [
        ("Two original rims","source",[closed(g["rim"]),closed(k["rim"])]),
        ("FOUR and its K chord","comparison",[closed(crossing["face"]),crossing["finite_bar_chord"]]),
        ("Groundward HALFs","focus",[h["ground_chain"][1:]]),
        ("W→P and far-rim miss","hold",[[b["projections"]["W_to_P"][0],b["sacral"],r["ground"]["original"]["cut"]["point"]]]),
        ("P→G with both hips","reference",[b["projections"]["P_to_G"],[b["sacral"],*b["hips"]]])],ISO)
    p.drawing("A  /  same straight Ribbon inquiry", [
        ("C1 and straight line","source",[previous["contacts"]["previous"]["line"]]),
        ("Finite Bar and C2 gap","hold",[previous["contacts"]["previous"]["candidate_bar"],
          [previous["contacts"]["previous"]["C1_prepared"]["point"],previous["contacts"]["previous"]["C2_nearest_frame_point"]]]),
        ("W and K","focus",[[q["W"]],[q["K"]]]),
        ("Literal Near","reference",[closed(q["near"])])],ZY,219)
    p.note("HALF OUT and UP BY ONE","The appointed HALF OUT and whole OUT PRETEND share one COB. Neither gives a mounted course between tip, sacrum and actual Ground.")
    p.note("Carry the finite refusals","Original G exclusion, both UP receivers, C1/C2 and empty intervals stand. The distinct 180° Detent, release and qualified RE-STEP retain their signed offices.", "status")
    finish(p,"Common native A · two original circles and distinct source HALF offices · open fitted chain")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("native",type=Path,help="JSON from the sealed half-tip-native.exs")
    args = parser.parse_args()
    atlas, previous, squares, data = gather(json.loads(args.native.read_text()))
    (FOLDER/"half-tip-evidence.json").write_text(
        json.dumps(data,ensure_ascii=False,sort_keys=True,separators=(",",":"))+"\n"
    )
    draw(atlas,previous,squares,data)
