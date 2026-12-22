"""Reconstruct the first paired operands and stage reversible Table sections."""
import argparse
import json
from math import dist, hypot
from pathlib import Path
import sys

sys.dont_write_bytecode = True
from cr169 import read
from cr173 import MARKS, signed
from plate import BILL, ISO, X, Y, Z, Plate, add, from_git, mul, sub
from squares import chart, plane_cut, window_cut

TOLERANCE = 1e-9
DESIGN_RESERVE = .01
PROBE_RADIUS = .05
ATLAS = "docs/architecture/inspectioning/one-working-machine/round-one/"
TABLE_PIN = "63359414dd42a6414dc39c0f54fde66150c4bbc0"
POINTER_PIN = "7d1306f63f13b7c3b94cb300b40b05aef23a41ef"
BILL_PIN = "2e7b2d235c8579ec243ea366972d61268db7c7b7"
GOBBS = "295f5488d3c18e974018213bb99977b70ade8487"


def source_operands():
    # Use the earliest examined explicit operands, then check against both
    # later Bill comparisons rather than deriving the answer from them.
    old = from_git(POINTER_PIN, BILL+"cr172-xxv/evidence.json")["Monitor_OFFSET"]
    table = from_git(TABLE_PIN,ATLAS+"squares-evidence.json")["table"]
    eye, aim = old["fixed_E_A"], old["fixed_W_A"]
    face = old["near_monitor"]["A"]
    pointer = window_cut(eye,aim,face)["point"]
    bore = table["native_pivot"]
    profiles = table["source_poses"]["0"]["bounds"]
    first, upper = (profiles[k]["inner"][0] for k in ("lower","upper"))
    radius = hypot(first[0]-bore[0],first[2]-bore[2])
    rim = profiles["upper"]["outer"][0]
    outer_radius = hypot(rim[0]-bore[0],rim[2]-bore[2])
    assert abs(radius-.32)<TOLERANCE and abs(outer_radius-1.50)<TOLERANCE
    xxvi = read("cr173-resounding.json")["geometry"]
    xxv = from_git(BILL_PIN,BILL+"cr173-xxv/resounding/evidence.json")["frames"]
    assert max(dist(pointer,xxvi["monitor_pointer"]),dist(bore,xxvi["table_bore"]))<TOLERANCE
    paired = signed([pointer,bore])
    delta_B = sub(paired["B"][1],paired["B"][0])
    assert dist(delta_B,xxv["delta_B"])<TOLERANCE
    assert dist(chart([xxv["bore_A"]], MARKS)["B"][0],
                xxv["bore_B"])<TOLERANCE
    return dict(eye=eye, aim=aim, pane=face, pointer=pointer, bore=bore,
                faces=[first[1],upper[1]], radius=radius, outer_radius=outer_radius,
                A_to_B=signed([pointer,bore]), inverse=signed([bore,pointer]),
                delta_A=sub(bore,pointer),delta_B=delta_B, bore_circle=profiles["upper"]["inner"],
                rim_circle=profiles["upper"]["outer"],
                earlier_table=TABLE_PIN, earlier_pointer=POINTER_PIN,
                midplane_substitution=dict(endpoint=aim, distance=dist(aim,bore),
                                           error=dist(aim,bore)-dist(pointer,bore)),
                independent_xxv_gap=xxv["distance"])


def build(route, table, probe_radius=PROBE_RADIUS, reserve=DESIGN_RESERVE):
    sections = []
    for index,(start,end) in enumerate(zip(route,route[1:])):
        cuts = []
        for y in table["faces"]:
            crossing = plane_cut(start,end,[0,y,0],Y)
            if crossing is not None and crossing["within_segment"]:
                radial = hypot(crossing["point"][0]-table["bore"][0],
                               crossing["point"][2]-table["bore"][2])
                cuts.append(dict(**crossing,radial=radial))
        # Each trial stock segment is either below the slab or has two slab
        # faces as delimiters (inclusive). Radial norm is convex on the chord.
        if cuts:
            assert len(cuts)==2
            inverse = plane_cut(end,start,[0,cuts[0]["point"][1],0],Y)
            assert abs(inverse["t"]+cuts[0]["t"]-1)<TOLERANCE
            assert dist(inverse["point"],cuts[0]["point"])<TOLERANCE
            sections.append(dict(segment=index,cuts=cuts,
                                 margin=min(table["radius"]-c["radial"]-probe_radius for c in cuts)))
    assert len(sections)==1
    above = sections[0]
    return dict(route=signed(route), inverse=signed(route[::-1]), section=above,
                length=sum(dist(a,b) for a,b in zip(route,route[1:])),
                accepted=above["margin"]>=reserve,
                first_interference=None if above["margin"]>=0 else above["cuts"][0]["point"])


def alternatives(table):
    pointer,bore,eye = (table[k] for k in ("pointer","bore","eye"))
    direct = build([pointer,bore],table)
    approach = [bore[0],2.80,bore[2]]
    normal = build([pointer,approach,[bore[0],3.20,bore[2]]],table)
    offset = [.30,0,0]
    adverse = build([pointer,add(approach,offset),add(normal["route"]["A"][-1],offset)],table)
    inherited = plane_cut(eye,pointer,bore,Y)
    assert direct["accepted"] and normal["accepted"]
    assert not adverse["accepted"] and adverse["first_interference"][1]==table["faces"][0]
    assert abs(adverse["section"]["margin"]+.03)<TOLERANCE
    assert not inherited["within_segment"]
    return dict(direct=direct,normal=normal,offset=adverse, inherited_eye_extension=inherited,
                support_scope="Detached horizontal disk in the fixed Table slab. Fixture, Wrist motion and scene clearance UNKNOWN.",
                probe_radius=PROBE_RADIUS,reserve=DESIGN_RESERVE,numerical_tolerance=TOLERANCE)


def removal_comparison(table, candidate):
    # In both cases the recipient can construct its original straight
    # Point-to-bore witness from endpoints. The new offer carries the
    # additional explicit design choices needed to reproduce this staging.
    before = dict(pointer=table["pointer"],bore=table["bore"],faces=table["faces"],
                  radius=table["radius"])
    after = dict(before, waypoints=candidate["normal"]["route"]["A"][1:],
                 probe_radius=candidate["probe_radius"],reserve=candidate["reserve"])
    needed = ("waypoints","probe_radius","reserve")

    def replay(record):
        if any(key not in record for key in needed):
            return dict(endpoint_gap=dist(record["pointer"],record["bore"]),
                        offered_staging=None,
                        unprovided=[key for key in needed if key not in record])
        result=build([record["pointer"],*record["waypoints"]],record,
                     record["probe_radius"],record["reserve"])
        return dict(endpoint_gap=dist(record["pointer"],record["bore"]),
                    offered_staging=result)

    previous, furnished = replay(before), replay(after)
    assert previous["endpoint_gap"]==furnished["endpoint_gap"]
    assert furnished["offered_staging"]==candidate["normal"]
    return dict(previous=previous, furnished=furnished, handoff_operands=after,
                comparison="Own replay from pinned records. Independent receipt of this new staging remains open.")


def recip():
    source=from_git(GOBBS,"docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr173-human-resounding-evidence.json")
    rows=[]
    for before,after in zip(source["before"]["results"], source["after"]["results"]):
        assert before["viewport"]==after["viewport"] and before["direct"] is None
        readout=after["direct"]
        assert readout["returnedFields"] and readout["nativeCommands"]==[]
        assert readout["history"][-2:]==["PULL +0.10 → +0.05 EX-TENT","PULL +0.05 → 0.00 EX-TENT"]
        assert after["swirl"]["nativeDoorRetained"] and after["swirl"]["turn"]==0
        rows.append(dict(viewport=after["viewport"],before_direct=None,after_direct=readout,
                         separate_partial_camera_return=after["swirl"]))
    return dict(before=source["before"]["build"],after=source["after"]["build"],rows=rows,
                common_registration=None)


def plate(d,folder):
    t=d["table"]
    a=d["alternatives"]
    p=Plate("F21-two-purchases","Two purchases at the bore","A-FIRST · DETACHED TABLE SECTION")
    p.drawing("A · Monitor to the new purchase", [
        ("Direct named leg","comparison",[a["direct"]["route"]["A"]]),
        ("Staged normal entry","source",[a["normal"]["route"]["A"]]),
        ("Finished TABLE rim","reference",[t["rim_circle"]]),
        ("Shifted adverse entry","hold",[a["offset"]["route"]["A"]])],ISO)
    p.drawing("A · Elevation at the bore", [
        ("Direct leg","comparison",[a["direct"]["route"]["A"]]),
        ("Staged normal entry","source",[a["normal"]["route"]["A"]]),
        ("First interference","hold",[[a["offset"]["first_interference"]]]),
        ("TABLE upper face","reference",[t["bore_circle"]])],(X,Y))
    p.note("Receiver dimensions", "Bore radius .32. Stock Y 2.98 to 3.02. Probe radius .05, reserve .01. Shift +.30 reaches the lower lip with margin −.03.")
    p.note("Return in reverse order", "Retain the previous Pointer and return along the same segments. The signed route is staging. Wrist support and native LOCK pairing require separate witnesses.")
    p.finish(folder,"CR-168 TABLE · CR-172 reciprocal Monitor · CR-173 Human PRINT")


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out",type=Path,default=Path(__file__).parent)
    args=parser.parse_args()
    t=source_operands()
    proposed=alternatives(t)
    d=dict(table=t, alternatives=proposed, recipient_trial=recip(),
           removal_comparison=removal_comparison(t,proposed))
    args.out.mkdir(parents=True,exist_ok=True)
    plate(d,args.out)
    (args.out/"cr173-two-purchases.json").write_text(json.dumps(d,indent=2,sort_keys=True)+"\n")


if __name__=="__main__":
    main()
