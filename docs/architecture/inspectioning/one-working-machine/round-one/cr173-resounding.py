"""Plate the A-first RE-SOUNDING comparison and its independent returns."""
import argparse
import json
from math import dist, hypot
from pathlib import Path
import sys

sys.dont_write_bytecode = True
from cr169 import EPS, read
from cr173 import signed
from plate import HALL, ISO, X, Y, Z, Plate, add, from_git, mul, sub
from squares import closed, plane_cut, unit, window_cut

HEAD = "7dd0d6f9179c4ee20208c1641b6e38967aa3e07a"
EARLINE = HALL + "earline-head-cr173-scoop/evidence.json"
PLATES = ("A26-held-center", "F20-hand-table", "H11-two-corrections")


def locate(handle, head, prepared):
    pane = handle["passage"]["native_ray"]
    eye = pane["eye_to_nominal"]["A"][0]
    pointer = pane["aimed_finite"]["point"]
    table = handle["handle"]
    bore = table["sole_table_cut_probes"]["eye_to_bore"]["forward"]["point"]
    radius = .32
    rim = 1.50
    to_table = plane_cut(eye, pointer, bore, Y)
    back = plane_cut(pointer, eye, bore, Y)
    assert to_table["t"]>1 and dist(to_table["point"],back["point"])<EPS
    assert abs(to_table["t"]+back["t"]-1)<EPS
    separation = sub(bore,pointer)
    cut_radius = hypot(to_table["point"][0]-bore[0],to_table["point"][2]-bore[2])
    assert cut_radius>rim>radius

    wrists = []
    for role, address in (("World +X","L"),("World −X","R")):
        source = head["hand"]["translations"][address]
        wrist, end = source["wrist"], source["priorPointer"]
        shift = sub(end,wrist)
        advanced = add(end,shift)
        assert dist(sub(advanced,shift),end)<EPS and dist(sub(end,shift),wrist)<EPS
        wrists.append(dict(role=role, archive=signed([wrist,end]), proposed=signed([end,advanced]),
                           inverse_translation=mul(shift,-1),
                           seated_to_same_pointer=signed([wrist,pointer]), native_dynamic_Wrist=None))
    # Take three existing corners for a separate triangular PLAN specimen.
    # It has no registered pivot or attachment to the historical Doll Stand.
    triangle = handle["passage"]["FOUR_HERE"]["A"][:3]
    monitor = pane["face"]["A"]
    cob = head["scene"]["standingTip"]
    projected = window_cut(eye,cob["tip"],monitor)
    return dict(monitor=signed(monitor), seat=handle["passage"]["chair"],
                eye_to_pointer=signed([eye,pointer]), pointer_to_table=signed([pointer,bore]),
                monitor_pointer=pointer, table_bore=bore, signed_delta=separation, gap=dist(pointer,bore),
                original_bearing_table_cut=to_table, reverse_bearing_table_cut=back,
                rim_margin=rim-cut_radius, bore_margin=radius-cut_radius,
                new_direction_monitor_to_bore=unit(separation), table_rim=table["circle_outer"],
                held_handle_cut=table["compared_native_cut"], fitting_unknown=[
                    "Same owner-local Door center → retained reference/actual LOCK and held Seat end",
                    "Supported wrist and pivot-to-moving-stock transmission in that occurrence",
                    "Finite TABLE/FIVE → same ordered Cage/loop receiver at fixed SIX → COB TIP"],
                archival_wrists=wrists,
                prepared_monitor_wrist=signed([pointer,add(pointer,[0,-.01,.082])]),
                stand_specimen=signed(triangle), actual_Doll_stand_mount=None,
                stationary_COB=cob, projected_COB=projected,
                cloth=prepared["comparisons"]["detached_cloth_section"])


def correction(center, actual, location):
    # A synthetic UI-state contract. Original furnishing stays authoritative
    # for this rehearsal. No native selected Particular or receipt is inferred.
    entry = dict(owner="A fixture", particular="same-Particular fixture",
                 camera=json.loads(actual["firstEntry"]["view"]), door="ROOMING/01 (fixture)",
                 focus="center (fixture)", selection="ROOMING/01 (fixture)",
                 center=center, projected_Human_mark=center, standing_COB_tip=location["stationary_COB"]["tip"],
                 Tail="original Tail token (fixture)", File=None, Folder=None, Revision=None, TERM=None,
                 TURN=0, regard_revision=0, lock="UNKNOWN", detent="UNKNOWN", material=None,
                 election="PRETEND", preview=center)
    displaced = dict(entry,preview=add(center,mul(X,.24)),regard_revision=1)
    path = [displaced]
    operations = []
    for i,(name,extent) in enumerate((("PULL",-.32),("PUSH",.08)),2):
        before = path[-1]
        after = dict(before,preview=add(before["preview"],mul(X,extent)),regard_revision=i)
        assert dist(add(after["preview"],mul(X,-extent)),before["preview"])<EPS
        a,b = signed([before["preview"],after["preview"]])["B"]
        operations.append(dict(action=name, signed_A=[extent,0,0], signed_B=sub(b,a),
                               distance=abs(extent), before=before, after=after))
        path.append(after)
    assert dist(path[-1]["preview"],center)<EPS
    invariant = ("owner","particular","camera","door","center","projected_Human_mark","standing_COB_tip",
                 "Tail","File","Folder","Revision","TERM","TURN","lock","detent","material")
    assert all(all(s[k]==entry[k] for k in invariant) for s in path)
    end = path[-1]
    last_inverse = dict(end, preview=path[-2]["preview"], regard_revision=4)
    # Every alternative starts from the same displaced state. BACK restores
    # the prior Regard's view/selection and retains the later furnishing.
    branch_start = displaced
    prior = actual["starting"]
    branches = {
        "withhold": dict(after=branch_start, mechanism="retain the held preview"),
        "individual_inverse": dict(after=dict(branch_start, preview=add(branch_start["preview"],
                                       mul(X,-.24)), regard_revision=2),
                                   mechanism="undo the opening displacement by -0.24 in A"),
        "reset_only_proposal": dict(after=dict(branch_start, preview=entry["preview"],regard_revision=2),
                                    mechanism="copy the original proposal value from the retained entry"),
        "withdraw_election": dict(after=dict(branch_start,election=None,regard_revision=2),
                                   mechanism="withdraw PRETEND election while retaining proposal"),
        "back": dict(after=dict(branch_start,camera=json.loads(prior["view"]),selection=prior["selected"],
                                regard_revision=2),
                     mechanism="re-regard the prior view and selection while retaining Door and furnishing"),
    }
    diff = {name:{key:{"before":branch_start[key],"after":value}
                  for key,value in branch["after"].items() if branch_start[key]!=value}
            for name,branch in branches.items()}
    assert diff["withhold"] == {}
    assert "selection" in diff["back"] and branches["back"]["after"]["door"] == entry["door"]
    guard = {key: False for key in ("actual_LOCK","fitted_receiver","elected_Tail_with_receipt",
                                     "same_occurrence_COB_clearance","consequential_consent")}
    assert not all(guard.values()) and all(b["after"]["TURN"]==0 for b in branches.values())
    return dict(entering=entry, displaced=displaced, frozen=branch_start,
                amendments=operations, preview_course=signed([s["preview"] for s in path]),
                inverse_of_last_amendment=last_inverse, independent_alternatives=branches, changed_fields=diff,
                next_center_detached=path[-1]["preview"], predecessor_retained=entry,
                real_boundary=dict(evidence=guard, qualified=False, consequent_TURN=None))


def sources(head):
    rows = []
    for run in head["ordinary"]:
        before, after = run["firstEntry"], run["returned"]
        changes = {key:[before.get(key),after.get(key)] for key in
                   ("view","selected","reference","turn","file","term","acquired")}
        rows.append(dict(input=run["input"],viewport=run["initialBounds"]["viewport"],
                         preSwirlDoors=run["preSwirlDoors"], camera_restored=run["nativeCameraRestored"],
                         fields=changes, regard_revision_delta=run["regardRevisionChange"],
                         lock="UNKNOWN", detent="UNKNOWN"))
    return rows


def draw(d, folder):
    g, c = d["geometry"], d["correction"]
    p = Plate(PLATES[0], "Center the same Particular", "A-FIRST · MONITOR AND TABLE")
    p.drawing("Plan · two source centers", [
        ("Monitor","reference",[closed(g["monitor"]["A"])]),
        ("Seated Eye to Pointer","source",[g["eye_to_pointer"]["A"]]),
        ("Pointer to bore","comparison",[g["pointer_to_table"]["A"]]),
        ("TABLE rim","hold",[g["table_rim"]["A"]]),
        ("Standing COB TIP","hold",[[g["stationary_COB"]["tip"]]])],(X,Z))
    p.drawing("Elevation · original bearing", [
        ("Monitor","reference",[closed(g["monitor"]["A"])]),
        ("Pointer to bore","comparison",[g["pointer_to_table"]["A"]]),
        ("Original ray extension","hold",[[g["monitor_pointer"],g["original_bearing_table_cut"]["point"]]]),
        ("Standing COB TIP","source",[[g["stationary_COB"]["tip"]]])],(Z,Y))
    p.note("First missing operand","An owner-local center bound to the same held Seat end and operative LOCK. The Monitor point and bore are 3.220138 EX-TENTS apart.")
    p.finish(folder,"Native Monitor aim · finished TABLE · Head A standing TIP witness")

    p = Plate(PLATES[1], "Pointer, Wrist and TABLE", "ARCHIVED HAND AND DETACHED SUCCESSION")
    p.drawing("A · archived and proposed Hand", [
        ("Archived wrist to Pointer","source",[w["archive"]["A"] for w in g["archival_wrists"]]),
        ("Wrist advanced in detail","comparison",[w["proposed"]["A"] for w in g["archival_wrists"]])],ISO,height=175)
    p.drawing("A · viewing supports", [
        ("HERE corner specimen","reference",[closed(g["stand_specimen"]["A"])]),
        ("Proposed Wrist at Monitor","comparison",[g["prepared_monitor_wrist"]["A"]]),
        ("Actual TABLE rim","source",[g["table_rim"]["A"]])],ISO)
    stock = d["adverse"]["held_ends"]
    p.drawing("A · held ends and moving stock", [
        ("PUSH · FROM +27°","source",[stock["push"]["end_stock"]["A"],[stock["push"]["held"]]]),
        ("PULL · TOWARD −27°","comparison",[stock["pull"]["end_stock"]["A"],[stock["pull"]["held"]]])],ISO)
    p.note("Doll Stand","The triangle uses three filed HERE corners as a specimen. Platter, reach, moving stock and Doll mounting require their operative supports.")
    p.finish(folder,"Head A archival hand · HERE Square · Human-appointed Doll relation")

    p = Plate(PLATES[2], "Correct the same furnishing twice", "DETACHED PRETEND · ORIGINAL MARK RETAINED")
    p.drawing("A · Monitor face", [
        ("Monitor","reference",[closed(g["monitor"]["A"])]),
        ("Original Human Mark","source",[[g["monitor_pointer"]]]),
        ("Preview path","comparison",[c["preview_course"]["A"]]),
        ("Projected COB TIP","hold",[[g["projected_COB"]["point"]]])],(X,Y))
    p.note("Read the signed correction", "Preview +.24 X. PULL −.32 to −.08. PUSH +.08 to center. Same fixture identity, original Mark and Tail through both revisions.")
    p.note("Withhold or return", "Individual inverse, proposal reset, withdrawal and BACK each keep separate records. The qualified RE-STEP boundary refuses the missing evidence.")
    p.finish(folder,"Synthetic state and geometry rehearsal · no acquired material or TURN")


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out",type=Path,default=Path(__file__).parent)
    args=parser.parse_args()
    head=from_git(HEAD,EARLINE)
    handle=read("cr173-one-handle.json")
    prepared=read("cr173-loaded-at-rest.json")
    g=locate(handle,head,prepared)
    arms=read("cr173-layering-zero.json")["motion"]
    net=read("cr173-w-seam.json")["net"]
    cloth=g["cloth"]
    corners=handle["passage"]["transported_Cloth"]["A"]
    shift=mul(unit(sub(corners[3],corners[0])),.20)
    refused=window_cut(*(add(p,shift) for p in cloth["course"]["A"]),corners)
    assert not refused["inside"] and abs(refused["margin"]+.09)<EPS
    d=dict(geometry=g, correction=correction(g["monitor_pointer"],head["ordinary"][1],g),
           native_attributed=sources(head), inherited_twelve=prepared["stages"],
           adverse=dict(cloth_shift=refused, Pull_versus_reversed_Push=arms["independent_pull_delta"],
                        held_ends={name:dict(
                            {k:arms["elections"][name][k] for k in ("held","end","angle","restore_error")},
                            end_stock=arms["elections"][name]["sweep"][-1])
                                   for name in ("push","pull")},
                        net_refusals=[item["pointing"]["margin"] for item in net["station_records"]],
                        hand_slate=.983, bellows_civic=.968877445),
           frozen_source=dict(commit=HEAD,path=EARLINE))
    args.out.mkdir(parents=True,exist_ok=True)
    draw(d,args.out)
    (args.out/"cr173-resounding.json").write_text(json.dumps(d,indent=2,sort_keys=True)+"\n")


if __name__=="__main__":
    main()
