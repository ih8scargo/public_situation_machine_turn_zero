"""Reproduce CR-173 forward Atlas comparisons from the retained source records."""
import argparse
import json
from math import atan2, cos, degrees, dist, hypot, pi, sin
from pathlib import Path
import sys

sys.dont_write_bytecode = True
from cr169 import EPS, HERE, at, hits, read
from plate import ISO, X, Y, Z, Plate, add, box_edges, cross, dot, from_git, mul, sub
from squares import XY, XZ, ZY, chart, closed, plane_cut, unit, window_cut

NATIVE = "f7d7c5c5f5f10435bc5cc5517b46c80d0cd1f261"
NATIVE_RECEIPT = "22b037d0ed37951186ab997cb217f4a813624b50"
HALL = "docs/engineering/hardening-appliance-hallway/"
GOBBS = HALL + "gobbs-groundward-standing/"
WITNESS = GOBBS + "cr172-first-touch-bar-a-b.json"
PLATES = ("A20-appointed-monitor", "C09-purchasing-five-plan",
          "C10-purchasing-sections", "F13-furnishing-a", "G10-alongside-tail", "F14-two-oag-marks")
MARKS = [[3, 5.02, .40], [4, 5.02, .40], [3, 5.02, -.60], [3, 6.02, .40]]


def signed(points):
    forward, reverse = chart(points, MARKS), chart(points[::-1], MARKS)
    assert forward["max_residual"] < EPS and reverse["B"] == forward["B"][::-1]
    return dict(A=points, B=forward["B"], inverse_A=reverse["inverse_A"])


def vector_record(origin, target):
    v = sub(target, origin)
    run = hypot(v[0], v[2])
    return dict(course=signed([origin, target]), vector=v, return_vector=mul(v, -1),
                run=run, rise=v[1], length=dist(origin, target),
                bearing=degrees(atan2(v[0], v[2])) % 360,
                elevation=degrees(atan2(v[1], run)))


def checked_window(a, b, corners):
    forward = window_cut(a, b, corners)
    reverse = window_cut(b, a, corners)
    if forward is not None:
        assert abs(forward["t"] + reverse["t"] - 1) < EPS
        assert dist(forward["point"], reverse["point"]) < EPS
        assert abs(forward["margin"] - reverse["margin"]) < EPS
    return dict(forward=forward, inverse=reverse)


def line_ring(a, b, center, radius):
    """Intersect the full plan line with the existing Groundward circle."""
    d, m = sub(at(b, 0), at(a, 0)), sub(at(a, 0), center)
    q, half_b, c = dot(d, d), dot(d, m), dot(m, m) - radius * radius
    discriminant = half_b * half_b - q * c
    if discriminant < -EPS:
        return []
    root = max(discriminant, 0) ** .5
    return [dict(t=t, point=add(at(a, 0), mul(d, t))) for t in
            sorted({(-half_b - root) / q, (-half_b + root) / q})]


def purchases(plan, gallery, old_purchase):
    five, g = plan["FIVE"], plan["G"]
    courses = []
    for row, survey in zip(plan["rows"], gallery["rows"]):
        pin = plan["bases"][row["assignment"] - 1]
        door, foot, face = survey["center"], row["foot"], survey["door"]
        upper = vector_record(door, five)
        down = vector_record(door, pin)
        direct = checked_window(five, pin, face)
        through_center = checked_window(five, door, face)
        continued = plane_cut(five, door, g, Y)
        straight_return = plane_cut(door, five, g, Y)
        assert abs(continued["t"] + straight_return["t"] - 1) < EPS
        assert dist(continued["point"], straight_return["point"]) < EPS
        assert through_center["forward"]["inside"] and abs(through_center["forward"]["t"] - 1) < EPS
        toward_here = vector_record(door, g)
        via = [foot, at(five, 0), pin, g]
        raw_ring_cuts = line_ring(foot, five, g, 1.50)
        plan_direction = unit(sub(at(five, 0), foot))
        closest = add(foot, mul(plan_direction, dot(sub(pin, foot), plan_direction)))
        pin_off_line = dist(closest, pin)
        mount_gap = dist(continued["point"], pin)
        assert mount_gap > EPS and abs(dist(g, pin) - 1.5) < EPS
        assert all(abs(dist(g, cut["point"]) - 1.5) < EPS for cut in raw_ring_cuts)
        stocked = hits([door, g], gallery["body_stock"])
        courses.append(dict(rooming=row["rooming"], survey_yaw=row["bearing"], foot=foot,
                            door=door, face=face, nearest=row["nearest"], assigned=row["assignment"],
                            pin=pin, plan_via_five=signed(via), upper=upper, groundward=down,
                            down_from_DOWN=90+down["elevation"], toward_here=toward_here,
                            straight_five_pin_door=direct, through_door_center=through_center,
                            straight_five_door_ground=continued, ground_inverse=straight_return,
                            gap_straight_ground_to_pin=mount_gap, pin_off_plan_line=pin_off_line,
                            straight_plan_ring=raw_ring_cuts, toward_here_stock=stocked,
                            first_missing="supported finite FIVE receiver and signed hinge for this Door, File File and pin"))
    table = plan["table_center"]
    up_one = add(table, Y)
    tip_to_five = vector_record(up_one, five)
    assert min(p[1] for p in tip_to_five["course"]["A"]) > 0
    return dict(FIVE=five, G=g, W=plan["W"], bases=plan["bases"], table=table,
                upper_ONE=signed([table, up_one]), upper_tip_to_five=tip_to_five,
                appointed_five_tip_trial=signed([five, add(five,Y)]),
                rows=courses, assignment_extra_06=plan["extra_06"], prior_01=old_purchase,
                mount=None, cob_ground_contact=False)


def monitor(previous, civic, halves):
    center = previous["W"]
    front = civic["origin"]
    assert abs(front[2] + 1.01) < EPS and center[:2] == front[:2]
    e, g, p = (previous[key] for key in ("E", "G", "P"))
    radius = .45
    model = []
    for i in range(8):
        theta = i*pi/4
        v = [radius*cos(theta), radius*sin(theta), 0]
        world, face = add(center, v), add(front, v)
        native = previous["ring_of_regards"][i]
        assert dist(face, native["hit"]["point"]) < EPS
        assert abs(dist(world, center)-radius) < EPS and native["hit"]["inside"]
        model.append(dict(ordinal=i+1, offset=v, world=world, face=face,
                          uv=native["hit"]["normalized_uv"], display=native["screen"],
                          face_ray=signed([e, face])))
    center_ray = checked_window(e, center, previous["face"])
    assert dist(center_ray["forward"]["point"], front) > EPS
    reference = []
    for extent in (1,2,3):
        u = unit(sub(p,g))
        reference.append(dict(extent=extent, centerward=signed([g,add(g,mul(u,extent))]),
                              outward=signed([g,sub(g,mul(u,extent))])))
    return dict(W=center, G=g, E=e, projected_W=p, front_center=front, face=previous["face"],
                optical_center_cut=center_ray, radius=radius, eight=model,
                grounded_extent_comparisons=reference, measured_detent_mount=None,
                OAG_comparator=halves["oag_halves"], native_fixed_SIX=halves["fixed_SIX"],
                qualified_offset_reference=vector_record(e,center))


def furnishing(previous, older, calibration, marble, file_ledger):
    sections = [r["path"] for r in calibration["sealed_native"]["half_sections"]]
    bands = []
    for name, first, last, nominal, office in (
            ("LARGE",0,1,[0,.5],"ROOMING"),
            ("MEDIUM",1,4,[.5,2],"OVER ACROSS Table"),
            ("LITTLE",4,5,[2,2.5],"OUT BY UPON Table")):
        path = sections[first].copy()
        for segment in sections[first+1:last]:
            assert dist(path[-1],segment[0]) < EPS
            path.extend(segment[1:])
        chords = sum(dist(a,b) for a,b in zip(path,path[1:]))
        bands.append(dict(name=name, office=office, nominal=nominal, chords=chords, course=signed(path)))
    assert bands[0]["course"]["A"][-1] == bands[1]["course"]["A"][0]
    assert bands[1]["course"]["A"][-1] == bands[2]["course"]["A"][0]
    curve = [s["point"] for s in marble["charts"]["A"]["stations"]]
    assert all(abs(hypot(p[0]-3,p[2]+3)-1.50) < EPS for p in curve)
    sampled = signed(curve)
    assert max(dist(p, s["point"]) for p,s in zip(sampled["B"],marble["charts"]["B"]["stations"])) < EPS
    # The signed turn is measured about world UP using the first three projected radius vectors.
    u,v = (sub(at(p,0),[3,0,-3]) for p in curve[:2])
    angle = degrees(atan2(dot(cross(u,v),Y),dot(u,v)))
    assert abs(angle-45)<EPS
    authored = older["authored"]
    tail = [authored["tail"]["from"], authored["tail"]["point"]]
    # A deliberately detached distinct-owner frame, expressed in world A.
    owner_b_origin = [6., 1., -2.]
    owner_b_axes = [Z,Y,mul(X,-1)]
    side = unit(cross(Y,sub(tail[-1],tail[0])))
    separate = [add(p,mul(side,.25)) for p in tail]
    b_local = [[dot(sub(p,owner_b_origin),axis) for axis in owner_b_axes] for p in separate]
    reconstruct = [add(owner_b_origin,[dot(row,p) for row in zip(*owner_b_axes)]) for p in b_local]
    assert max(dist(p,q) for p,q in zip(reconstruct,separate)) < EPS
    assert all(abs(dot(sub(q,p),sub(tail[-1],tail[0]))) < EPS for p,q in zip(tail,separate))
    wrong = [add(owner_b_origin,p) for p in b_local]
    r = previous["remainders"]
    assert abs(r["blocked"]["length"]-.066900188)<1e-8
    return dict(bands=bands, reverse_offer=[b["name"] for b in bands[::-1]], mounted_detents=None,
                curvature=dict(course=sampled,radius=1.50,signed_degrees_per_sample=angle,
                               rise_per_sample=.125, mounted_hailing=None),
                framing=dict(gauge=signed(r["gauge"]), stock=r["stock"], cut=r["clip"],
                             inverse_cut=r["reverse_clip"], obstruction=r["blocked"]["length"], occupied_pan=r["pan"],
                             mounted_tail_through=None),
                owner_reference=dict(A=signed(tail), B_presented_in_A=signed(separate), B_local=b_local,
                                     B_local_return=b_local[::-1], owner_B_origin=owner_b_origin,
                                     owner_B_axes=owner_b_axes, detached_normal=side, detached_distance=.25,
                                     signed_alignment=dot(unit(sub(tail[-1],tail[0])),
                                                          unit(sub(separate[-1],separate[0]))),
                                     wrong_frame_residual=[dist(p,q) for p,q in zip(wrong,separate)],
                                     actual_B_tail=None, actual_successor_receipt=None),
                authored=dict(head=authored["head"], tail=authored["tail"],
                              exact_source=file_ledger, prior_marks=authored["marks"]),
                material_confirmation=None)


def marks(native, civic, previous):
    rows = native["at_rest"]
    zero, positive, opposite = rows[:3]
    assert abs(positive["bar"]["ratio"] - opposite["bar"]["ratio"]) < EPS
    assert positive["prospective_terminal"] != opposite["prospective_terminal"]
    assert zero["bar"]["ratio"] == 1 and not zero["bar"]["eligible"]
    assert all(row["gauge"] is None for row in rows)
    paired = []
    for key in ("first", "successor"):
        pair = native[key]
        a, b = pair["A"], pair["B"]
        h, g = a["bar"], a["gauge"]
        assert g["road"] and h["road"] is None and h["prospectiveRoadComparison"] is None
        assert abs(h["entered"]-max(0,h["developed"]-h["chord"])*abs(h["station"])/native["limit"]) < EPS
        assert abs(g["entered"]-g["chord"]*(1/g["ratio"]-1)) < EPS
        assert abs(h["entered"]-h["chord"]*(1/h["ratio"]-1)) < EPS
        bar_end = a["prospective_terminal"]
        gauge_end = pair["gauge_ends"][0]
        coordinate_difference = sub(gauge_end, bar_end)
        assert dist(signed([bar_end])["B"][0], b["prospective_terminal"]) < EPS
        assert dist(signed([gauge_end])["B"][0], pair["gauge_ends"][1]) < EPS
        paired.append(dict(turn=a["current_turn"], ratio_delta=g["ratio"]-h["ratio"],
                           reverse_ratio_delta=h["ratio"]-g["ratio"],
                           q_delta=g["entered"]-h["entered"],
                           plotted_coordinate_difference=coordinate_difference,
                           plotted_reverse=mul(coordinate_difference,-1),
                           plotted_addresses=signed([bar_end,gauge_end]),
                           common_occurrence=None, same_reference=False))
    assert native["first"]["reference_identity"]["road"] != native["successor"]["reference_identity"]["road"]
    assert abs(paired[0]["ratio_delta"]-paired[1]["ratio_delta"]) < EPS
    mark = native["fixed"]["section"][0]
    assert mark == previous["remainders"]["gauge"][0]
    native_cob = civic["cob"]
    return dict(standing_cob=dict(source=native_cob["filing"], point=signed([native_cob["point"]]),
                                 office=native_cob["office"], gauge_reference=signed([mark])),
                native=native, detached_pairs=paired,
                fixed_six=previous["bar"]["registry_27_to_24"][0],
                archived_phase=previous["bar"]["filed_phase"], qualified_27_to_24=None)


def draw(d, out):
    m, q, f = (d[key] for key in ("monitor", "purchase", "furnishing"))
    sheet = Plate(PLATES[0], "Monitor-centered Regarding", "Appointed W · fixed Eye · separate front face")
    sheet.drawing("A · centered sightline and finite stock", [
        ("E toward W","source",[[m["E"],m["W"]]]),
        ("Groundward TWO","comparison",[[m["G"],m["projected_W"]]]),
        ("Finite civic front","reference",[closed(m["face"])]),
        ("World W and front center","focus",[[m["W"]],[m["front_center"]]])], ZY, 225)
    sheet.drawing("Eight marks projected onto the face", [
        ("Native finite face","source",[closed(m["face"])]),
        ("W-transferred center","comparison",[[m["front_center"]]]),
        ("Eight finite trial points","focus",[[r["face"]] for r in m["eight"]])], XY, 223)
    sheet.note("One fixed center", "W is appointed. The .45 EX-TENT radius is the inherited Atlas trial. Native first touch and foreground ownership have their own readback.")
    sheet.finish(out,"CR-173 · Civic finite face · CR-172 signed operands")

    rows = q["rows"]
    sheet = Plate(PLATES[1], "Eight courses through FIVE", "A plan · fixed survey · proposed Groundward pins")
    sheet.drawing("Survey and appointed continuation",[
        ("Fixed ROOMING bearings","source",[[q["G"],r["foot"]] for r in rows]),
        ("Door feet to FIVE","comparison",[[r["foot"],at(q["FIVE"],0)] for r in rows]),
        ("FIVE to assigned pins","focus",[[at(q["FIVE"],0),r["pin"]] for r in rows]),
        ("G, projected W, FIVE","reference",[[q["G"],at(q["W"],0)],[at(q["FIVE"],0)]])],XZ,300)
    sheet.note("Distinct choices at /06 and /07","Both survey feet favor 02 independently. The detached one-to-one correlation gives /06 to 03 and /07 to 02. All survey feet stay fixed.")
    sheet.note("Read the direct control","Each pin lies 1.50 from G. The course turns at FIVE. Its straight extension and finite Doors have separately calculated refusals.")
    sheet.finish(out,"CR-171 surveyed courses · CR-173 FIVE placement")

    sheet = Plate(PLATES[2], "Two Purchasing Angles", "A sections · signed height and run")
    for r in rows:
        upper, lower = r["upper"], r["groundward"]
        door, five, pin = r["door"], q["FIVE"], r["pin"]
        # Plot two separately developed legs at the Door station.
        lift = [[0,door[1],0],[upper["run"],five[1],0]]
        descending = [[0,door[1],0],[-lower["run"],pin[1],0]]
        sheet.drawing(f'{r["rooming"]} · UP {upper["elevation"]:.1f}° · DOWN {lower["elevation"]:.1f}°',[
            ("Door toward FIVE","source",[lift]),
            ("Door toward assigned pin","focus",[descending]),
            ("Surveyed Door height","reference",[[[0,0,0],[0,2.05,0]]])],XY,145)
    sheet.note("Keep the two bearings","Section runs are developed independently. A turn through the same supported Door, FIVE and actual File File still needs registration.")
    sheet.finish(out,"CR-173 · eight detached sections · actual Door height")

    sheet = Plate(PLATES[3], "Furnishing Tuple Ship A", "Filed bump bands · fixed Table · invitation")
    sheet.drawing("Existing three bands, one ordered course",[
        (b["name"],style,[b["course"]["A"]]) for b,style in
         zip(f["bands"],("source","comparison","focus"))],ZY,219)
    sheet.drawing("Registered FIVE, Table and historical arc",[
        ("Table to UP by ONE","source",[q["upper_ONE"]["A"]]),
        ("UP datum to FIVE","focus",[q["upper_tip_to_five"]["course"]["A"]]),
        ("Archive: Elevator arc","reference",[f["curvature"]["course"]["A"]]),
        ("Ground datum","comparison",[[q["G"]]])],ISO,255)
    sheet.note("Furnishing and invitation","The three filed bump bands keep their own boundaries. Hailing retains the authored invitation and signed Elevator curve. Loaded fit and elected reception remain open.")
    sheet.finish(out,"Calibration F02 · Hailing CR-166 · appointed CR-173 A")

    shell = f["framing"]
    owner = f["owner_reference"]
    sheet = Plate(PLATES[4], "Two Tails ALONGSIDE WITH", "Framing refusal and reversible owner references")
    sheet.drawing("Actual stock retains the adverse cut",[
        ("Filed Gauge through stock","hold",[shell["gauge"]["A"]]),
        ("Seat-back edges","source",box_edges(shell["stock"])),
        ("First entry","focus",[[shell["cut"]["point"]]])],ZY,199)
    sheet.drawing("Retained authored Tail and distinct trial",[
        ("A authored Tail","source",[owner["A"]["A"]]),
        ("B detached comparison","focus",[owner["B_presented_in_A"]["A"]]),
        ("Alongside vector","comparison",[[owner["A"]["A"][-1],owner["B_presented_in_A"]["A"][-1]]])],ISO,214)
    sheet.note("Independent source and receipt","Reconstruct B through its own basis. Reversing the comparison restores both addresses. The same elected Hailing, furnished framing and new owner receipt still need a native witness.")
    sheet.finish(out,"CR-170 authored Tail · inherited Seat-back · CR-173 appointment")


    v = d["marks"]
    at_rest, positive, opposite = v["native"]["at_rest"][:3]
    fixture = v["native"]["first"]
    sheet = Plate(PLATES[5], "The TWO Marks through OAG", "Fixed SIX · prospective Bar · acquired Gauge")
    sheet.drawing("Filed standing and separate references",[
        ("Standing civic COB","focus",[v["standing_cob"]["point"]["A"]]),
        ("Filed Gauge reference","comparison",[v["native"]["fixed"]["section"]]),
        ("Fixed SIX reverse 27 to 24","source",[v["fixed_six"]["A"]])], ISO, 238)
    sheet.drawing("Native isolated operands · chart A",[
        ("Bar ZERO and held end","reference",[at_rest["bar_ends"]]),
        ("Bar +3 and −3 terminals","source",[positive["bar_ends"],opposite["bar_ends"]]),
        ("Acquired Gauge end","focus",[[fixture["gauge_ends"][0]]])], ISO, 230)
    sheet.note("Independent ratios", "At +3 the Bar gives .952879443. The isolated acquired Gauge gives .960422047 with a different entered length. A matched Road is still needed for a shared mark.")
    sheet.note("Withhold and Return", "The standing COB keeps its own Mark. A missing acquired ratio supplies no material conclusion. The archived .20 prepared and .20 filed give zero carried.")
    sheet.finish(out, "CR-173 Recovery · exact f7d7c5c5 in-memory readback")


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("native", type=Path)
    parser.add_argument("--out", type=Path, default=HERE)
    args=parser.parse_args()
    previous, ear, older = (read(name) for name in ("cr172.json","cr169-evidence.json","cr170.json"))
    civic=from_git(NATIVE,"priv/grounding/eighteenth/civic-registration.json")["registration"]
    marble=from_git(NATIVE,GOBBS+"hailing-marble-cr166-a-b.json")["native"]["marble"]
    receipt=from_git(NATIVE_RECEIPT,WITNESS)
    assert receipt["build"] == NATIVE and [r["input"] for r in receipt["firstTouch"]] == ["keyboard","pointer","touch"]
    data=dict(
        monitor=monitor(previous["monitor"],civic["monitor"],previous["halves"]),
        marks=marks(json.loads(args.native.read_text()),civic,previous),
        purchase=purchases(previous["prior"]["plan"],ear["gallery"],previous["prior"]["purchasing"]),
        furnishing=furnishing(previous,older,read("calibration-evidence.json"),marble,
                              "cr170.json#/authored"),
        original_readback=dict(native_build=NATIVE, receipt_revision=NATIVE_RECEIPT,
                               first_touch_keys=[r["input"] for r in receipt["firstTouch"]],
                               mounted_half=previous["halves"]["mounted_HALF_to_SEVENTH"],
                               phase=previous["bar"]["filed_phase"],
                               foot=previous["footing"]["collision"]))
    draw(data,args.out)
    (args.out/"cr173.json").write_text(json.dumps(data,indent=2,sort_keys=True,ensure_ascii=False)+"\n")


if __name__ == "__main__":
    main()
