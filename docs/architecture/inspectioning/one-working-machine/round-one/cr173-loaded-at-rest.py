"""Produce the A-first, withheld CR-173 SCOOP / HAND / SAIL CLOTH comparison."""
import argparse
import json
from math import dist
from pathlib import Path
import sys

sys.dont_write_bytecode = True
from cr169 import EPS, read
from cr173 import signed
from plate import ISO, X, Y, Z, Plate, add, cross, mul, sub
from squares import closed, unit, window_cut

PLATES = ("A25-loaded-seated-scoop", "F19-pointer-wrist-cup", "H10-sail-cloth-succession")


def restore_order(points):
    result = signed(points)
    assert all(dist(a,b)<EPS for a,b in zip(points, result["inverse_A"][::-1]))
    return result


def comparisons(touch, handle, earlier):
    monitor = touch["monitor"]
    first = monitor["selected_example"]
    face, eye, point = monitor["face"], monitor["E"], first["hit"]["point"]
    rather = window_cut(eye, point, face)
    assert rather["inside"] and abs(rather["t"]-1)<EPS
    # An explicit screen-space control. No change of the actual COB or camera.
    downward = add(point, [0,-.20,0])
    upward = add(downward,[.15,.30,0])
    route = [point,downward,upward]
    assert all(window_cut(eye,p,face)["inside"] for p in route)

    table = handle["handle"]
    bore = table["sole_table_cut_probes"]["eye_to_bore"]["forward"]["point"]
    # Translate a local frame to the previous Pointer witness. The axes are
    # copied for this registration test and do not describe a fitted wrist.
    origin = handle["passage"]["chair"]["A"][0]
    delta = sub(bore,origin)
    frame = [origin,add(origin,X),add(origin,Y),add(origin,Z)]
    carried = [add(p,delta) for p in frame]
    restored = [sub(p,delta) for p in carried]
    assert dist(carried[0],bore)<EPS and max(dist(a,b) for a,b in zip(frame,restored))<EPS
    assert table["compared_native_cut"]["rim_margin"]<0

    rows = earlier["sections"]["rows"]
    groups = {}
    for row in rows:
        p = row["pair"]["A"][0]
        key = (round(p[0],10),round(p[2],10))
        groups.setdefault(key,[]).append(dict(segment=row["address"],A=p))
    assert len(groups)==2 and {row["address"][0] for row in rows}=={0,7,25}

    cloth = handle["passage"]["transported_Cloth"]["A"]
    center = mul(add(cloth[0], cloth[2]), .5)
    normal = unit(cross(sub(cloth[1], cloth[0]), sub(cloth[3], cloth[0])))
    start, end = add(center, mul(normal, -.1)), add(center, mul(normal, .1))
    through, returned = window_cut(start, end, cloth), window_cut(end, start, cloth)
    short = window_cut(start, add(center, mul(normal, -.05)), cloth)
    assert through["inside"] and through["within_segment"]
    assert dist(through["point"], returned["point"])<EPS and abs(through["t"]+returned["t"]-1)<EPS
    assert not short["within_segment"]

    phase = handle["mutual"]["archived_phase"]
    assert phase["carried"] == 0
    return dict(
        scoop=dict(face=restore_order(face), contact=restore_order([eye,point]), source_offset=first["offset"],
                   detached_path=restore_order(route), original_camera_ray=handle["passage"]["native_ray"],
                   screen_delta=restore_order([point,upward]), actual_SCOOP=None),
        wrist=dict(source_table_probe=restore_order([eye,bore]), source_frame=restore_order(frame),
                   succeeding_frame=restore_order(carried), returned_frame=restore_order(restored),
                   delta=delta, inverse_delta=mul(delta,-1), mounted_joint=None),
        plan=[dict(XZ=list(k),rows=v) for k,v in groups.items()],
        phase=phase, cloth=handle["passage"], table=table, leaves=handle["leaves"],
        detached_cloth_section=dict(course=restore_order([start, end]), forward=through,
                                    inverse=returned, short_control=short, mounted=False),
        source_plan_roads=earlier["sections"]["roads"],
        key_holdings=earlier["motion"]["locks"], marks=handle["mutual"]["marks"],
        fixed_SIX=earlier["controls"]["fixed_SIX"], FIVE=earlier["controls"]["FIVE"],
        pins=earlier["controls"]["registered_pins"],
        net_stations=[dict(angle=p["angle"],margin=p["pointing"]["margin"],
                          hit=p["pointing"]["inside"]) for p in handle["leaves"]["net"]["station_records"]],
    )


def ledger(d):
    scope = [
        ("I take seated Standing", "Human appointment; prepared source geometry", "cloth.chair", "Prepared unmounted Handle"),
        ("I point to a Door or elect SWIRL", "Separate archived controls", "scoop.contact", "Current independent action unexecuted"),
        ("I TOUCH Pocketing", "Human appointment", "scoop.contact", "Same-occurrence Pocketing input unavailable"),
        ("I regard a loaded Detent", "Human appointment and archived prepared phase", "phase", "Actual mount and carry held"),
        ("I sweep DOWN UNDER and bring UP", "Detached PRETEND section", "scoop.detached_path", "OAG finite passage held"),
        ("I pause and may open Understage", "Human appointment", "scoop.original_camera_ray", "Freeze-time/room action unverified"),
        ("I appoint Wrist where Pointer was", "Detached signed translation", "wrist.succeeding_frame", "Anatomical reach and mounted joint held"),
        ("I Fashion around TABLE and Doll Stand", "Historical source and prepared three holds", "key_holdings", "Triangular platter fit open"),
        ("I regard a reserved Character through Cup and Slate", "Human appointment; historical Voice and ordered Cage references", "leaves.ordered_Cage_labels", "Globular transition unregistered"),
        ("I PRETEND Airplane retreat by TERM", "Ordered custody rule and retained Marks", "marks", "Mechanical retreat and Character/TERM binding held"),
        ("I regard Sail Cloth receiving the loop", "Human appointment and prepared Cloth transport", "cloth.transported_Cloth", "Physical receiver continuity and loaded Tail held"),
        ("I withhold or Return from here", "Withheld comparison", "wrist.returned_frame", "No consequential election made"),
    ]
    return [dict(stage=i, action=action, scope=standing, comparator=comparator,
                 held=held, owner="A-first comparison; no operating owner selected",
                 File=None, TERM=None, TURN=None, elected_Tail=None,
                 predecessor=i-1 if i>1 else None, actual_acquisition=None,
                 material_phase="comparison only", withheld=dict(marks_ref="marks", retained=True))
            for i,(action,standing,comparator,held) in enumerate(scope,1)]


def draw(data, folder):
    d = data["comparisons"]
    p = Plate(PLATES[0], "Seated grip and Scoop", "LOADED READINESS · DETACHED PRETEND")
    p.drawing("A · Seat and Monitor", [
        ("Seat / sacral","source",[d["cloth"]["chair"]["A"],d["cloth"]["hip_triangle"]["A"]]),
        ("Prepared Handle","hold",[d["table"]["handle"]["A"]]),
        ("First touch ray","comparison",[d["scoop"]["contact"]["A"]]),
        ("Monitor plane","reference",[closed(d["scoop"]["face"]["A"])])],ISO)
    p.drawing("A · TOUCH then sweep", [
        ("Monitor perimeter","reference",[closed(d["scoop"]["face"]["A"])]),
        ("TOUCH","source",[[d["scoop"]["detached_path"]["A"][0]]]),
        ("DOWN then UP","comparison",[d["scoop"]["detached_path"]["A"]])],(X,Y))
    roads = d["source_plan_roads"]
    p.drawing("A · source winding Plan", [
        ("Civic course", "source", [roads["civic"]["A"]]),
        ("Layering ZERO", "comparison", [roads["layering"]["A"]])], (X,Z))
    p.note("Pause", "At the chosen Detent I can withhold. The screen comparison leaves the actual COB and camera fixed. Curved OAG finite passage needs a common section.")
    p.finish(folder,"CR-172 first touch · CR-173 prepared Seat and Handle")

    p = Plate(PLATES[1], "Pointer, Wrist and Cup", "A PRIOR POINT AFFORDS THE NEXT FRAME")
    p.drawing("A · Table Pointing and Wrist", [
        ("Table bore","source",[d["table"]["circle_inner"]["A"]]),
        ("Prepared Pointing","comparison",[d["wrist"]["source_table_probe"]["A"]]),
        ("Entering frame","reference",axes(d["wrist"]["source_frame"]["A"])),
        ("Succeeding frame","hold",axes(d["wrist"]["succeeding_frame"]["A"]))],ISO)
    p.note("I keep one relation held", "Center Bar, XT or YT. The other two remain independently variable in PRETEND. The triangular Doll Stand and the lawful Table pivot retain their own supports.")
    p.note("Cup through Slate", "The historical Voice rear Cup and Doll Cup have separate source addresses. Ordered Cage rims carry a reserved extent. The globular transition awaits registration.")
    p.finish(folder,"Exact signed geometry and inverse · three earlier holds · Storybooking")

    p = Plate(PLATES[2], "Sail Cloth receives the loop", "PRECEDING AND SUCCEEDING · ONE TURN AT A TIME")
    loop = d["leaves"]["loop"]
    p.drawing("A · Loop and U13", [
        ("Prior R Stitch","source",[loop[0]["registered_R"]["A"]]),
        ("Common U13","source",[d["leaves"]["U13"]["A"]]),
        ("Borrowed opening","comparison",[closed(loop[1]["borrowed_rectangle"]["A"])]),
        ("Prepared successor","hold",[closed(loop[2]["successor_opening"]["A"])])],ISO)
    p.drawing("A · Valve, Collar and Cloth", [
        ("Valve","source",[d["cloth"]["valve"]["A"]]),
        ("Cup and Collar","comparison",[d["cloth"]["collar"]["A"]]),
        ("Prepared Sail Cloth","hold",[closed(d["cloth"]["transported_Cloth"]["A"])]),
        ("Fixed SIX","reference",[d["fixed_SIX"]["A"]]),
        ("Detached Cloth cut","source",[d["detached_cloth_section"]["course"]["A"]])],(Z,Y))
    p.note("A retained opening", "I retain both Marks and the ordered predecessor. Prepared or filed phase can be present while carried phase is zero. Qualified RE-STEP is a separate election.")
    p.finish(folder,"D08 preceding loop · B12 Collar · inherited fixed SIX and FIVE")


def axes(frame):
    return [[frame[0],endpoint] for endpoint in frame[1:]]


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--out", type=Path, default=Path(__file__).parent)
    args = p.parse_args()
    d = comparisons(read("cr172.json"),read("cr173-one-handle.json"),read("cr173-layering-zero.json"))
    data = dict(comparisons=d, stages=ledger(d), source_scope="Detached static replay. See Return for exact custody and independent native evidence.")
    args.out.mkdir(parents=True,exist_ok=True)
    draw(data,args.out)
    (args.out/"cr173-loaded-at-rest.json").write_text(json.dumps(data,indent=2,sort_keys=True)+"\n")


if __name__ == "__main__":
    main()
