"""Build the Head–Tail Round ONE Platings from exact source and read-only evidence."""
import argparse
import json
from math import cos, dist, pi, sin, sqrt
from pathlib import Path
import sys

sys.dont_write_bytecode = True
from plate import BILL, ISO, STAGE_SEAL, X, Y, Z, Plate, add, box_edges, dot, from_git, mul, sub, cross
from squares import XY, XZ, ZY, chart, closed, plane_cut, reciprocal_window, turn, unit

FOLDER = Path(__file__).parent
NEAR = "c753f62d343cbf229933099e0c822cb39d632909"
SNAIL = "1658f3de3d36a23268c67e0e1ddfe239ae9c590c"
EPS = 1e-10


def read(name):
    return json.loads((FOLDER / name).read_text())


def circle(g, k, w, p, eye, marks):
    foundations = from_git(STAGE_SEAL, "priv/grounding/twentieth/lawful-relationings.json")
    paths = foundations["frozen"]["groundward-foundations"]["paths"]
    assert paths["groundward-zero"] == [[g]]
    rim = [point for path in paths["landinging"] for point in path]
    radius_g = dist(rim[0], g)
    assert all(abs(dist(point, g)-radius_g) < EPS for point in rim)
    radius_k = dist(*read("squares-evidence.json")["squares"]["common_edge"])/2
    assert abs(radius_k-2) < EPS
    assert dist([p[0], p[1], w[2]], k) < EPS
    arc = [add(k, [radius_k*cos(i*pi/32), radius_k*sin(i*pi/32), 0]) for i in range(65)]
    courses = {"down": [w, p], "across": [eye, w]}
    comparison = {}
    for name, points in courses.items():
        floor = plane_cut(*points, g, Y)
        ground_margin = radius_g-dist(floor["point"], g)
        monitor = plane_cut(*points, k, Z)
        monitor_margin = radius_k-dist(monitor["point"], k)
        b_ray = chart(points, marks)
        cuts = chart([floor["point"], monitor["point"]], marks)
        g_b, k_b = chart([g,k], marks)["B"]
        down_b = plane_cut(*b_ray["B"], g_b, mul(Z, -1))
        across_b = plane_cut(*b_ray["B"], k_b, Y)
        assert dist(down_b["point"], cuts["B"][0]) < EPS
        assert dist(across_b["point"], cuts["B"][1]) < EPS
        comparison[name] = dict(ray=points, ray_B=b_ray["B"], ground=floor, monitor=monitor,
                                ground_margin=ground_margin, monitor_margin=monitor_margin,
                                reverse_ground_t=1-floor["t"], reverse_monitor_t=1-monitor["t"],
                                B=dict(ground=down_b, monitor=across_b))
    # The planes meet at y=0 and z=-1. Their two disks have no common section.
    station = [g[0], g[1], k[2]]
    width = sqrt(radius_k**2-(k[1]-station[1])**2)
    chord = [add(station, mul(X, sign*width)) for sign in (-1, 1)]
    exclusion = dist(station, g)-radius_g
    assert exclusion > 0 and comparison["down"]["monitor"]["point"] == comparison["across"]["monitor"]["point"]
    return dict(
        ground=dict(center=g, radius=radius_g, basis=[X, mul(Z,-1), Y], rim=rim, **chart(rim, marks)),
        bar=dict(center=k, radius=radius_k, basis=[X,Y,Z], rim=arc, **chart(arc, marks)),
        courses=comparison, common_endpoint=w, common_endpoint_B=chart([w],marks)["B"][0],
        intersection_line_point=station, bar_disk_section=chord, bar_disk_section_length=2*width,
        ground_disk_gap=exclusion, common_disk_section=None, mounted_crossing=None,
        head_tail_identity=None
    )


def four_crossing(face, circles, marks):
    a,b,c,d = face
    across, up = unit(sub(b,a)), unit(sub(d,a))
    normal = unit(cross(across, up))
    k = circles["bar"]["center"]
    w = circles["common_endpoint"]
    chord_edge = [plane_cut(*side,k,Z)["point"] for side in ([a,d],[b,c])]
    assert all(abs(p[1]-w[1]) < EPS for p in chord_edge)
    half = sqrt(circles["bar"]["radius"]**2-(w[1]-k[1])**2)
    in_disk = [add(w,mul(X,sign*half)) for sign in (-1,1)]
    assert chord_edge[0][0] < in_disk[0][0] < in_disk[1][0] < chord_edge[1][0]
    floor_gap = min(point[1] for point in face)
    assert floor_gap > 0
    eye = circles["courses"]["across"]["ray"][0]
    across_cut = reciprocal_window(eye,w,face)
    assert across_cut["inside"] and abs(across_cut["t"]-1) < EPS
    crossing_b = chart([eye,w,*face],marks)["B"]
    cut_b = reciprocal_window(*crossing_b[:2],crossing_b[2:])
    assert cut_b["inside"] and abs(across_cut["t"]-cut_b["t"]) < EPS
    down = circles["courses"]["down"]["ray"]
    ordinates = []
    for point in down:
        difference = sub(point,a)
        u,v,n = [dot(difference,axis) for axis in (across,up,normal)]
        assert abs(n) < EPS and EPS < min(u,v) and max(u,v) < 4-EPS
        ordinates.append((u-2,v-2))
    return dict(face=face,face_chart=chart(face,marks),normal=normal,monitor_extent=chord_edge,
                finite_bar_chord=in_disk,bar_chord_chart=chart(in_disk,marks),
                chord_length=2*half,ground_gap=floor_gap,
                across=across_cut,across_B=cut_b,down_extent=dist(*down),down_ordinals=ordinates,
                down_reciprocal_ordinals=ordinates[::-1],down_unique_parameter=None)


def apertures():
    old = from_git(NEAR, BILL+"near-xxvi.json")
    house = from_git(SNAIL, BILL+"house-xxvi.json")
    owners = {}
    for name, room in old["rooms"].items():
        filed = house["apertures"][name]
        assert room["commonOnGlass"] == []
        assert not room["probe"]["out"]["inside"] and not room["probe"]["back"]["inside"]
        owners[name] = dict(
            **{key: filed[key] for key in ("G","basis","corners","eye","physicalPairing","phase")},
            probe=room["probe"], returned=room["endViews"], local_receipt=room["receiver"],
            commonOnGlass=[], original_holding_matched=room["sameOccurrence"]
        )
    selected = {}
    for row in old["rows"]:
        if row["id"] in ("ROOMING/02","ROOMING/03"):
            selected[row["id"]] = {k: row[k] for k in ("center","onDoor","fromS","fromW","common","stages")}
    return {"faces":old["faces"],"rooms":selected,"owner_witnesses":owners,
            "common_patch":selected["ROOMING/02"]["common"],"fitted_pair":None}


def ground_one(body, squares, marks):
    world = from_git(STAGE_SEAL, "docs/architecture/inspectioning/machine-atlas/source-world.json")
    zero, g, seat = world["fixed"]["zero_one"]
    assert [zero,g,seat] == [body["zero"],body["groundward"],body["seat"]]
    angles = [0,-45,-90,90]
    result = {}
    for angle in angles:
        carried = turn(zero,g,X,angle)
        inverse = turn(carried,g,X,-angle)
        assert dist(inverse,zero) < EPS
        result[str(angle)] = dict(carried=carried,returned=inverse,**chart([g,carried,inverse],marks))
    assert dist(result["-90"]["carried"],seat) < EPS
    hinge = squares["common_edge"]
    here = squares["here_flat"]["corners"]
    monitor = squares["monitor_comparison"]["corners"]
    across = []
    for angle in [0,-45,-90]:
        points = [turn(point,hinge[0],X,angle) for point in here]
        restored = [turn(point,hinge[0],X,-angle) for point in points]
        assert max(dist(p,q) for p,q in zip(restored,here)) < EPS
        across.append({"angle":angle,"A":points,"inverse":restored,**chart(points,marks)})
    assert max(dist(p,q) for p,q in zip(across[-1]["A"],monitor)) < EPS
    w = hinge[0].copy()
    w[0] = g[0]
    return dict(ground=g,zero=zero,seat=seat,groundward_xt=sub(g,zero),upright=sub(seat,g),
                angles=result,seam_hinge=hinge,seam_poses=across,monitor_landmark=w,
                projection_depth=[[g[0],0,w[2]],zero,g],actual_fold=None,
                wrong_hinge_endpoint=turn(zero,w,X,-90),
                wrong_hinge_miss=dist(turn(zero,w,X,-90),seat))


def ribbon(trial, table, marks):
    # One rigid comparison on the prior reference axis; this binds no receiver.
    origin = table["native_bar"][0]
    original = trial["line"]
    candidates = {}
    for angle in [0,45,-45]:
        line = [turn(p,origin,X,angle) for p in original]
        face = [turn(p,origin,X,angle) for p in trial["sections"][-1]["corners"]]
        bar = [turn(p,origin,X,angle) for p in trial["candidate_bar"]]
        cut = reciprocal_window(*line,face)
        nearest = [cut["point"][0],bar[0][1],bar[0][2]]
        recovered = [turn(p,origin,X,-angle) for p in line]
        b_read = chart([*line,*face],marks)["B"]
        b_cut = reciprocal_window(*b_read[:2],b_read[2:])
        assert abs(cut["t"]-b_cut["t"]) < EPS
        assert max(dist(a,b) for a,b in zip(recovered,original)) < EPS
        assert abs(dist(cut["point"],nearest)-trial["C2_center_gap"]) < EPS
        candidates[str(angle)] = dict(line=line,face=face,bar=bar,cut=cut,nearest_bar=nearest,
                                      bar_gap=dist(cut["point"],nearest),returned=recovered,B=b_cut)
    return dict(comparisons=candidates, actual_C1=None, actual_C2=None, bound_intervals=None,
                previous=trial, necessary="Same elected Line, owner, Holding, File, TERM, revision and material mark")


def gather(native):
    atlas = read("measurements.json")
    vb = read("view-b-evidence.json")
    squares = read("squares-evidence.json")
    points = atlas["native"]["frame"]
    g,p,eye = (points[key] for key in ("groundward","sacral","eye"))
    k = vb["groundward"]["center"]
    w = vb["groundward"]["w"]
    marks = vb["chart_marks"]
    assert native["seal"] == STAGE_SEAL and native["turn"] is None
    assert native["clause"]["reason"] == "occupied_common_aperture_contact"
    circles = circle(g,k,w,p,eye,marks)
    circles["registered_four"] = four_crossing(squares["seventh"]["crossing"], circles, marks)
    return atlas,squares,vb,{
        "seal":STAGE_SEAL,"chart_marks":marks,
        "circle":circles,"near":apertures(),
        "one":ground_one(points,squares["squares"],marks),
        "contacts":ribbon(vb["contacts"],squares["table"],marks),
        "footings":native,"detent":vb["detent"],"table_historical":squares["table"]["inherited_comparison"],
        "roles":{"head":"UP OVER · holds Regarding","tail":"DOWN UNDER · advances when qualified",
                 "appointed_same_COB":True,"simultaneous_appointment":False,
                 "operative_role_driver":None,"current_release":"held"}
    }


def draw(atlas, squares, vb, e):
    circle_data, n, one, contact, feet = (e[key] for key in ("circle","near","one","contacts","footings"))
    g,k = (circle_data[key] for key in ("ground","bar"))
    courses = circle_data["courses"]
    original = contact["comparisons"]["0"]
    original_frame = vb["groundward"]
    rail = e["detent"]["rail"]
    finish = lambda p, credit: p.finish(FOLDER, credit)
    four = circle_data["registered_four"]

    p = Plate("A12-two-circle-centers", "TWO Circle CENTERs", "ONE common endpoint · fitted Crossing open")
    p.drawing("A  /  plan and directed courses", [
        ("Groundward radius 1.50", "source", [closed(g["rim"])]),
        ("Bar Circle radius TWO", "focus", [closed(k["rim"])]),
        ("ACROSS  Eye→W", "comparison", [courses["across"]["ray"]]),
        ("DOWN  W→sacral", "source", [courses["down"]["ray"]]),
        ("Ground extension MISS", "hold", [[courses["down"]["ray"][1],courses["down"]["ground"]["point"]]]),
        ("Plane-intersection line", "reference", [circle_data["bar_disk_section"]])], XZ)
    p.drawing("B  /  reciprocal signed section", [
        ("Ground Circle carried", "source", [closed(g["B"])]), ("Bar Circle carried", "focus", [closed(k["B"])]),
        ("ACROSS and DOWN", "comparison", [row["ray_B"] for row in courses.values()]),
        ("W shared endpoint", "reference", [[circle_data["common_endpoint_B"]]])], (Y, mul(Z,-1)))
    p.drawing("A  /  the actual filed FOUR section", [
        ("Projectioning Crossing FOUR", "source", [closed(four["face"])]),
        ("K chord at W", "focus", [four["finite_bar_chord"]]),
        ("ACROSS endpoint", "comparison", [courses["across"]["ray"]]),
        ("DOWN inside FOUR", "reference", [courses["down"]["ray"]])], ISO, 225)
    p.note("W and the native FOUR", "ACROSS ends at W. DOWN lies inside the FOUR for 2.533895. FOUR cuts K for 3.039737 and is .723912 above Ground.")
    p.note("No common disk chord", "The planes meet at y=0, z=−1. The Bar disk supplies a 3.340659 chord. This line lies .50 beyond the Ground disk. The assigned HEAD/TAIL identities still need mounting.", "status")
    finish(p, "AtRestRecursive.circle_trials · groundward-foundations · HeadTailRegistration")

    p = Plate("A13-monitor-near-owners", "Monitor, Near and TupleShips", "Fixed faces · independent owner-local apertures")
    p.drawing("A  /  elevation through W and C", [
        ("Composition Square", "reference", [closed(n["faces"]["square"])]),
        ("Near / Far glass", "comparison", [closed(n["faces"][key]) for key in ("c-pane-near","c-pane-far")]),
        ("Reliable Monitor FOUR", "source", [closed(n["faces"]["FOUR"])]),
        ("Eye and Pocket aims", "hold", [[original_frame["points"]["eye"],row["center"]] for row in n["rooms"].values()]),
        ("W and Monitor FOUR C", "focus", [[original_frame["w"]],[original_frame["monitor_center"]]])], ZY)
    for name, owner in n["owner_witnesses"].items():
        basis = owner["basis"]
        p.drawing(f"{name}  /  filed receiver-local view", [
            ("Own finite pane", "source", [closed(owner["corners"])]),
            ("Filed reciprocal probe MISS", "hold", [[owner["probe"]["out"]["point"]]])],
            (basis[0],basis[1]), 176, metric=False)
    p.note("W, reliable FOUR and literal Near", "W is at y=2.4. Monitor FOUR center C is at y=.4. Slate, Near and Far depths are −1.035, −1.034 and −1.025.")
    p.note("Original owners and finite refusals", "/02 retains .108303 common square EX-TENTS. Both original centers miss literal Near. Alpha and beta glass reject the surviving patch.", "status")
    finish(p, "CR-124 signed Near · CR-167 reliable hinge · CR-161 literal Glass and LONGHOUSE")

    p = Plate("B05-groundward-one", "FROM WORLD ZERO · BY ONE", "Fixed CENTER Axle · different hinge axes")
    p.drawing("A  /  candidate Groundward quarter-turn", [
        ("Native ZERO to G to Seat", "source", [[one["zero"],one["ground"],one["seat"]]]),
        ("−45° and −90° poses", "comparison", [[one["ground"],one["angles"][name]["carried"]] for name in ("-45","-90")]),
        ("Opposite-sign +90°", "hold", [[one["ground"],one["angles"]["90"]["carried"]]]),
        ("Monitor projection depth", "reference", [one["projection_depth"]])], ZY)
    p.drawing("B  /  separate seam hinge", [
        ("Original reliable HERE", "source", [closed(one["seam_poses"][0]["B"])]),
        ("Partway −45°", "comparison", [closed(one["seam_poses"][1]["B"])]),
        ("Monitor FOUR −90°", "focus", [closed(one["seam_poses"][2]["B"])])], (Y,mul(Z,-1)), 225)
    p.note("Two exact ONEs", "WORLD ZERO→G is −Z. G→Seat ONE is +Y. Rotate G→ZERO −90° at G to compare, then +90° to restore. Reverse sign lands one below Ground.")
    p.note("Native First XT stays intact", "First XT binds the Seat and Pocketing occasions to the signed File source. Its physical fold stays empty. The seam hinge has a different origin.", "status")
    finish(p, "FirstXtLineage.zeroToOne · source-world.fixed.zero_one · reliable seam hinge")

    p = Plate("G05-head-tail-election", "ONE movement at a time", "HEAD Holding · TAIL advancement")
    p.drawing("Historical  /  the received travel precedent", [
        ("Filed Round FOUR rail", "source", [rail]),
        ("0°", "reference", [[e["detent"]["phases"][0]["point"]]]),
        ("90° still traveling", "comparison", [[e["detent"]["phases"][1]["point"]]]),
        ("180° held endpoint", "focus", [[e["detent"]["phases"][2]["point"]]])], ZY, 233)
    p.note("HEAD  /  UP OVER", "One elected free Regard can hold HERE and preserve both registered centers. The next role needs deliberate release from that elected movement.")
    p.note("TAIL  /  DOWN UNDER", "Prospective opening and second same-Pocketing Confirmationing retain different witnesses. Return clears the local election and restores the entering Regard.")
    p.note("Read the native refusal separately", "Wrong Face, repeated station, stale election and finite limits are guarded in ON-ON. Round FOUR Detent and native Cross LOCK have separate authorities.", "status")
    finish(p, "AtRestOnOn · AtRestRestep · Elementary Round FOUR · exact prior RE-STEPPING")

    p = Plate("G06-sections-in-phase", "C1 and C2 in the same phase", "Straight ahead · no bound receiving interval")
    for angle in ("0","45","-45"):
        frame = contact["comparisons"][angle]
        p.drawing(f"A  /  carried comparison {int(angle):+d}°", [
            ("Ribbon line", "source", [frame["line"]]),
            ("Prepared C1 section", "comparison", [closed(frame["face"])]),
            ("Filed finite Bar", "reference", [frame["bar"]]),
            ("C2 gap remains 1.30", "hold", [[frame["cut"]["point"],frame["nearest_bar"]]])], ZY, 195)
    p.note("Before, carried and returned", "Transporting the line and plate together keeps C1 at t=1 and the finite Bar gap at 1.30. The inverse restores both original ends.")
    p.note("Actual phases await the same material", "File both signed receivers and ordered bounds on one authorized Holding with the same Line, edge, owner, File, TERM and revision. J06 intervals stay empty.", "status")
    finish(p, "Corrected incoming Ribbon · preceding C1/C2 · rigid Bar-axis comparison")

    p = Plate("F08-ground-ceiling-one", "STANDING UP BY ONE", "Ground and Ceiling · distinct occasions")
    footings = feet["footings"]
    p.drawing("Workshop  /  Little ROUNDING Footings", [
        ("Station 12 candidate", "source", [closed(footings[0]["trial"]["points"])]),
        ("Station 24 candidate", "comparison", [closed(footings[1]["trial"]["points"])]),
        ("Both entry faces", "hold", [closed(row["aperture"]) for row in footings]),
        ("Sample 16 toward limit", "reference", [closed(feet["limit_sample"]["points"])])], ZY)
    p.note("Source law and finite refusal", "The same .75 plan radius and common aperture carry the two proposed coils. Their entry stock collides. Neither is an acquired Footing.")
    p.note("Contact offices", "Ground supplies datum and securing through furnished material. COB contact stays upon that layer. Actual Ceiling arrival needs its own recorded contact and return.")
    p.note("ONE becomes Standing", "Acquisition retains the lawful source and requires secure purchase, appropriate RE-STOMPING and RE-ZIPPERING, then confirmation. OAG remains FOR PRETENDING.", "status")
    finish(p, "AtRestFootings · GeometryExploration.coil · R10–R15 · signed ONE succession")

    p = Plate("H03-conjoint-crossing", "One signed Crossing inquiry", "Two Circles · two Squares · one fixed Seat")
    p.drawing("A  /  common signed frame", [
        ("Ground and Bar rims", "source", [closed(g["rim"]),closed(k["rim"])]),
        ("Reliable HERE and Monitor", "comparison", [closed(row["A"]) for row in (one["seam_poses"][0],one["seam_poses"][2])]),
        ("Fixed Axle and Seat", "focus", [[one["ground"],one["seat"]],*box_edges(original_frame["axle_bounds"])]),
        ("ACROSS and DOWN", "reference", [row["ray"] for row in courses.values()]),
        ("Prepared C1 and Bar gap", "hold", [original["line"],[original["cut"]["point"],original["nearest_bar"]]])], ISO)
    p.drawing("A  /  determinate and prospective", [
        ("W and K", "focus", [[circle_data["common_endpoint"]],[k["center"]]]),
        ("Groundward rim", "source", [closed(g["rim"])]),
        ("Fixed WORLD ZERO / Axle", "source", [[one["zero"],one["ground"],one["seat"]]]),
        ("Source lower miss", "hold", [[courses["down"]["ray"][1],courses["down"]["ground"]["point"]]]),
        ("Filed FOUR", "reference", [closed(four["face"])]),
        ("Circle plane-intersection line", "comparison", [circle_data["bar_disk_section"]])], ZY, 235)
    p.note("Missing common receiver", "The rays meet at W. The filed FOUR cuts K and stays above G. The actual shared mounting is unfiled. Keep both centers and preserve ONE elected movement.", "status")
    finish(p, "Native A · CR-167 seat and axle · TWO Circle courses · C1/C2 and fixed Round ONE holds")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("native", type=Path, help="JSON exported by head-tail-native.exs")
    args = parser.parse_args()
    atlas, squares, vb, data = gather(json.loads(args.native.read_text()))
    (FOLDER / "head-tail-evidence.json").write_text(
        json.dumps(data, ensure_ascii=False, sort_keys=True, separators=(",",":")) + "\n"
    )
    draw(atlas, squares, vb, data)
