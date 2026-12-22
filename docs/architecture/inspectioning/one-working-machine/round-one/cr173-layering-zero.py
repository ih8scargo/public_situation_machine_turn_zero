"""Replay the Civic/Layering sections and plate the Human's U13 PRETEND appointment."""
import argparse
from itertools import product
import json
from math import atan2, degrees, dist, hypot
from pathlib import Path
import sys

sys.dont_write_bytecode = True
from cr169 import EPS, read
from cr173 import signed
from plate import BILL, ISO, X, Y, Z, Plate, add, dot, from_git, mul, sub
from squares import closed, turn

XXV = "13697a8a7a3ff56a743c07811649b5fc4c50ce54"
PACKET = BILL + "cr173-xxv/replatings/evidence.json"
PLATES = ("A24-layering-six-plan", "B13-layering-six-elevation", "D09-layering-six-sections",
          "F18-key-three-holds", "H09-u13-enclosure-course")


def cross_plan(a, b):
    return a[0]*b[2] - a[2]*b[0]


def crossing(a, b, c, d):
    u, v, offset = sub(b, a), sub(d, c), sub(c, a)
    denominator = cross_plan(u, v)
    if abs(denominator) < EPS:
        return None
    t, s = cross_plan(offset, v)/denominator, cross_plan(offset, u)/denominator
    if EPS < t < 1-EPS and EPS < s < 1-EPS:
        return t, s, add(a, mul(u, t)), add(c, mul(v, s))
    return None


def sections(plan, register):
    civic = plan["civic_tunnel"]["A"]
    layer = plan["filed_layering_curve"]["A"]
    expected = {(p["segment_one"], p["segment_two"]): p for p in plan["all_crossings"]}
    arc = register["continuous"][1]
    chords = register["registry_27_to_24"][1]["length"]
    rows = []
    for (i, (a, b)), (j, (c, d)) in product(
        enumerate(zip(civic, civic[1:])), enumerate(zip(layer, layer[1:]))
    ):
        hit = crossing(a, b, c, d)
        if hit is None:
            continue
        t, s, first, second = hit
        source = expected[i, j]
        rt, rs, rf, rl = crossing(b, a, d, c)
        assert max(abs(rt+t-1), abs(rs+s-1), dist(rf, first), dist(rl, second)) < EPS
        pair = signed([first, second])
        height = second[1]-first[1]
        depth = pair["B"][1][2]-pair["B"][0][2]
        assert 0 < abs(height) and abs(height+depth) < EPS
        assert max(abs(t-source["t"]), abs(s-source["s"]),
                   abs(height-source["signed_A_height_gap"])) < EPS
        run = ([a, first, b], [c, second, d])
        rows.append(dict(address=[i, j], local=[t, s], reverse_local=[rt, rs],
                         course_reverse_address=[len(civic)-2-i, len(layer)-2-j],
                         pair=pair, local_section=[signed(points) for points in run],
                         height=height, depth=depth, remainder=abs(height)-4,
                         continuous_residual=abs(height)-4-arc, chord_residual=abs(height)-4-chords,
                         registered_layering_measure=None,
                         elections={name: dict(independent_reference=name, mounted_sweep=None,
                                               local_finite_loop=None, local_cob_clearance=None)
                                    for name in ("push", "pull")}, withholding=True))
    assert {tuple(r["address"]) for r in rows} == expected.keys()
    assert len(rows) == 6
    for early, late in zip(rows[::2], rows[1::2]):
        assert late["address"][1]-early["address"][1] == 96
        assert abs(late["height"]-early["height"]+1) < EPS
    return dict(rows=rows, roads=dict(civic=signed(civic), layering=signed(layer)),
                measures=dict(layering_arc=arc, layering_chords=chords,
                              VII_arc=register["continuous"][0],
                              VII_chords=register["registry_27_to_24"][0]["length"],
                              ribbon=register["registry_27_to_24"][2]["length"]),
                human_rounded_residual=0.000283834, all_six_common_fit=False)


def motions(handle, w, replates):
    cases = {}
    neutral = handle["motion"]["states"]["neutral"]["native"]["A"]["approaching"]
    for name, station in (("push", "FROM"), ("pull", "TOWARD")):
        # The carried native +/-9 control supplies stock and held axis. The
        # commissioning's +/-27 comparison is evaluated around that same end.
        baseline = handle["motion"]["states"][name]["native"]["A"]
        angle = 27 if name == "push" else -27
        held, axis = baseline["held"], baseline["axis"]
        poses = [[turn(p, held, axis, angle*k/3) for p in neutral] for k in range(4)]
        restored = [turn(p, held, axis, -angle) for p in poses[-1]]
        error = max(dist(a, b) for a, b in zip(restored, neutral))
        assert min(dist(held, p) for p in neutral) < EPS and error < EPS
        cases[name] = dict(held=held, end=station, angle=angle, sweep=[signed(p) for p in poses],
                           restored=signed(restored), restore_error=error,
                           native_reference_degrees=baseline["degrees"], actual_fitted_leaf=None)
    reversed_push_delta = max(dist(a, b) for a, b in zip(cases["push"]["sweep"][-1]["A"],
                                                        cases["pull"]["sweep"][-1]["A"]))
    assert abs(reversed_push_delta-0.570892577) < EPS*10

    seat = w["seat"]
    hips = [seat["XT"], seat["YT"]]
    trials = []
    for step, angle in enumerate((0, -15, -30, -45)):
        tipped = [turn(hip, seat["pivot"], X, angle) for hip in hips]
        back = [turn(hip, seat["pivot"], X, -angle) for hip in tipped]
        assert max(dist(a, b) for a, b in zip(back,hips)) < EPS
        rise = tipped[1][1]-tipped[0][1]
        trials.append(dict(step=step, angle=angle, hips=signed(tipped), height=rise,
                           height_delta=None if not trials else rise-trials[-1]["height"],
                           restored=signed(back), actual_Head_or_Tail_angle_delta=None))
    assert abs(trials[-1]["height"]-seat["hip_trials"][-1]["signed_height"]) < EPS

    # Product of three independent PRETEND coordinates. One held, then a
    # complete 3-by-3 set on the other two. The physical mapping is pending.
    names = ("Center Bar", "XT", "YT")
    locks = []
    for fixed in names:
        free = [name for name in names if name != fixed]
        states = [{fixed: 0, free[0]: a, free[1]: b} for a, b in product((-1,0,1), repeat=2)]
        assert all(s[fixed] == 0 for s in states)
        locks.append(dict(held=fixed, independent=free, states=states,
                          restored={name: 0 for name in names}, physical_lock=None))

    tail = replates["owners"]["tails"]["A"]["A"]
    head = handle["mutual"]["A_Curvature"]["A"]
    references = {}
    for name, vector in (("initial_A_furnishing_segment", sub(head[1], head[0])),
                         ("detached_A_tail", sub(tail[1], tail[0]))):
        references[name] = dict(vector=vector, elevation=degrees(
            atan2(vector[1], hypot(vector[0], vector[2]))))
    return dict(elections=cases, independent_pull_delta=reversed_push_delta, hip_trials=trials,
                reference_elevations=references, registered_angle_differential=None,
                locks=locks, hip_pivot=seat["pivot"],
                leaf_comparators=handle["leaves"]["independent_workshop_curves"],
                mounted_key_over_cylinder=None)


def enclosure(handle, replates, squares):
    passage = handle["passage"]
    here, there = (squares["squares"][k] for k in ("here_flat","there_prepared"))
    assert abs(dot(here["basis"][2], there["basis"][2])) < EPS
    # Address two complete circuits on the two reference charts. Each uses
    # the eight existing ring bearings. Square poses are layout specimens.
    ring = replates["plan"]["Ground_ring_stations"]["A"]
    origin = passage["G"]["A"][0]
    addresses = []
    for role, reference in (("HERE", here), ("THERE", there)):
        u, v, normal = reference["basis"]
        for ordinal, point in enumerate(ring):
            degrees_here = 45*ordinal
            center = add(reference["center"], add(mul(u, point[0]-origin[0]),
                                                 mul(v, origin[2]-point[2])))
            corners = [turn(add(center, add(mul(u,i),mul(v,j))),center,normal,degrees_here)
                       for i,j in ((.15,.15),(-.15,.15),(-.15,-.15),(.15,-.15))]
            assert all(abs(dist(a, b)-.30)<EPS for a, b in zip(corners,closed(corners)[1:]))
            addresses.append(dict(role=role, ordinal=ordinal, angle=degrees_here,
                                  center=center, corners=signed(corners), native_square=None))
    turns = {}
    for step in (1,2,4):
        controls = []
        for i in range(8):
            for direction in (1,-1):
                destination = (i+direction*step)%8
                inverse = (destination-direction*step)%8
                assert inverse == i
                controls.append(dict(origin=i, destination=destination,
                                     angle=direction*step*45, restored=inverse))
        turns[str(step*45)] = controls
    return dict(addresses=addresses, turn_controls=turns, here=signed(here["corners"]),
                there=signed(there["corners"]), center_axes=[here["basis"],there["basis"]],
                passage=passage["appointed"], u13=passage["invariant_U13"],
                monitor=passage["native_ray"]["face"], valve=passage["valve"],
                cloth=passage["transported_Cloth"], pads=replates["pads"]["pads"],
                eye=handle["handle"]["eye"], g=passage["G"],
                hip_triangle=passage["hip_triangle"], theatre_outline=replates["whole"]["theatre"],
                appointed_whole_tunnel=True,
                observation_harbor="over Seat Pan FROM YT TOWARD YT FROM HERE",
                physical_enclosure_and_wheel=None)


def draw(d, folder):
    s, m, w = (d[k] for k in ("sections", "motion", "enclosure"))
    roads = s["roads"]
    places = {}
    for row in s["rows"]:
        point = row["pair"]["A"][0]
        places[(round(point[0], 10), round(point[2], 10))] = [point]
    assert len(places) == 2
    points = list(places.values())
    p = Plate(PLATES[0], "Civic and Layering ZERO", "TWO PLAN POSITIONS · SIX CROSSINGS")
    p.drawing("A · source Plan and windings", [("Civic Tunnel","source",[roads["civic"]["A"]]),
             ("Layering ZERO","comparison",[roads["layering"]["A"]]),
             ("Repeated Plan place","hold",points)], (X,Z))
    p.note("Paired addresses", "Civic 0: Layering 18 / 114. Civic 7: 6 / 102. Civic 25: 6 / 102. Civic 7 and 25 share one Plan position. The two Layering windings differ by 96 segments.")
    p.note("Fixed and purchasing references", "FOUR supplies the comparator. SIX remains fixed. FIVE is the separate Purchasing Surfacing.")
    p.finish(folder,"XXV-52 · CR-173 Human print · six ordered parameters in packet")

    p = Plate(PLATES[1], "Signed heights and depths", "A HEIGHT / B DEPTH · SIX SEPARATED")
    p.drawing("A · Elevation", [("Civic Tunnel","source",[roads["civic"]["A"]]),
              ("Layering ZERO","comparison",[roads["layering"]["A"]]),
              ("Measured gaps","hold",[r["pair"]["A"] for r in s["rows"]])], (Z,Y))
    p.drawing("B · reciprocal depth", [("Measured gaps","hold",[r["pair"]["B"] for r in s["rows"]])], (Y,Z))
    for r in s["rows"]:
        i,j = r["address"]
        p.note(f"Civic {i} / Layering {j}", f"A {r['height']:+.9f}, B {r['depth']:+.9f}. FOUR-plus-helix residual {r['continuous_residual']:+.9f}.")
    p.finish(folder,"XXV exact Plan · CR-172 continuous helix and three chords")

    p = Plate(PLATES[2], "Finite source sections", "SEPARATED STOCK · LOADED LEAF HELD")
    for r in s["rows"]:
        i,j = r["address"]
        p.drawing(f"Civic {i} / Layering {j}", [
            ("Civic segment","source",[r["local_section"][0]["A"]]),
            ("Layering segment","comparison",[r["local_section"][1]["A"]]),
            ("Signed separation","hold",[r["pair"]["A"]])], (Z,Y), height=156, metric=False)
    p.note("Preceding and succeeding", "Borrowed local opening has +.03 clearance in its own chart. Same-crossing loop, elected sweep and finite COB TIP clearance remain held for both PUSH and PULL.")
    p.finish(folder,"XXV ordered segments · D07/D08 preceding Stitch and finite controls")

    p = Plate(PLATES[3], "Heart Key and three holds", "PRETEND · RESTORE AFTER EACH ELECTION")
    p.drawing("Detached ±27° Bar comparisons", [
        ("PUSH · FROM","source",[s["A"] for s in m["elections"]["push"]["sweep"]]),
        ("PULL · TOWARD","comparison",[s["A"] for s in m["elections"]["pull"]["sweep"]])], ISO)
    p.drawing("Workshop leaf comparisons", [
        ("Ordinary elbow", "source", [m["leaf_comparators"]["ordinary"]["A"]]),
        ("UP-OVER elbow", "comparison", [m["leaf_comparators"]["up_over"]["A"]]),
    ], ISO, height=185)
    p.drawing("Detached Hip Points", [("XT to YT","source",[t["hips"]["A"] for t in m["hip_trials"]])], ISO, height=180)
    for lock in m["locks"]:
        p.note("Hold "+lock["held"], "Vary "+" and ".join(lock["independent"])+" independently. Return both to neutral.")
    p.note("At the Cylinder", "Heart Key stands directly over the Cylinder by Human appointment. Discrete Head or Tail angle correspondence and the supported Key mount remain open.")
    p.finish(folder,"Human instructioning · W S-E-A-M · existing locked Bar comparison")

    p = Plate(PLATES[4], "U13 enclosure course", "SIXTEEN PRETEND SQUARE ADDRESSES")
    for role, plane, reference in (("HERE",(X,Z),"here"),("THERE",(w["center_axes"][1][0],Y),"there")):
        p.drawing(role+" · eight bearings", [("Reliable FOUR","reference",[closed(w[reference]["A"])]),
                  ("Prepared squares","comparison",[closed(t["corners"]["A"]) for t in w["addresses"] if t["role"] == role])],plane,metric=False)
    p.drawing("U13 and enclosure landmarks", [("Monitor","source",[closed(w["monitor"]["A"])]),
              ("Valve","comparison",[w["valve"]["A"]]),("Cloth","comparison",[closed(w["cloth"]["A"])]),
              ("U13 and Hip Points","hold",[w["u13"]["A"],w["hip_triangle"]["A"]])],ISO,metric=False)
    p.note("Turn and Return", "Signed 45°, 90° and 180° moves and four corners per address. The two reference normals are perpendicular. The native 16-square mount remains open.")
    p.note("Observationing Harbor", "Over Seat Pan FROM YT TOWARD YT FROM HERE, alongside the furnishing HERE Square. Whole Copper Wire Tunnel extends to UP UPON NINTH.")
    p.finish(folder,"Human U13 and Cup · A04 and B12 · CR-173 enclosure appointment")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, default=Path(__file__).parent)
    args = parser.parse_args()
    plan = from_git(XXV, PACKET)["plan"]
    handle = read("cr173-one-handle.json")
    replates = read("cr173-re-platings.json")
    w = read("cr173-w-seam.json")
    squares = read("squares-evidence.json")
    register = read("cr172.json")["bar"]
    data = dict(sections=sections(plan, register), motion=motions(handle,w,replates),
                enclosure=enclosure(handle,replates,squares),
                controls=dict(TABLE=handle["handle"], fixed_SIX=replates["owners"]["fixed_SIX"],
                              FIVE=handle["mutual"]["FIVE"], Bellows=replates["pads"]["Bellows_first"],
                              ground=replates["pads"]["ground_first"], marks=handle["mutual"]["marks"],
                              registered_pins=plan["actual_post_offices"],
                              bar=handle["mutual"]["observed_Bar"], hip=w["seat"]["hip_trials"],
                              four_toes=handle["leaves"]["civic_toes"], eyes=handle["leaves"]["Eye"],
                              loop=handle["leaves"]["loop"], loop_refusals=handle["leaves"]["projected_controls"],
                              prior_bar_phase=register["filed_phase"],
                              tip_and_net=w["net"]["station_records"], W_refusals=handle["leaves"]["W_refusals"],
                              pan=handle["passage"]["pan"], cage_interval=.04,
                              table_faces_y=[2.98,3,3.02], bore_radius=.32, authorized_CATCH=None))
    args.out.mkdir(parents=True, exist_ok=True)
    draw(data,args.out)
    (args.out / "cr173-layering-zero.json").write_text(json.dumps(data,indent=2,sort_keys=True)+"\n")


if __name__ == "__main__":
    main()
