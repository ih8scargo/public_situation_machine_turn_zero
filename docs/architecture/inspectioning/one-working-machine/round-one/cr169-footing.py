"""Continue the sealed CR-169 static, signed and native source readback."""
import argparse
import csv
from fractions import Fraction
import json
from math import atan2, cos, degrees, dist, pi, radians, sin, sqrt, tan
from pathlib import Path
import sys

sys.dont_write_bytecode = True
from cr169 import HERE, EPS, at, hits, read, stock_clip
from plate import ISO, STAGE_SEAL, X, Y, Z, Plate, add, box_edges, cross, dot, from_git, git, mul, sub
from squares import XY, XZ, ZY, chart, closed, plane_cut, turn, unit

HALL = "docs/engineering/hardening-appliance-hallway/"
HISTORY = "a63be38b80d3ea9a9050627c6ee4809094e81a58"
HARBOR_HISTORY = "5b5d84b4a3612626c44936c34c9de182a9fbaf9c"
ROOMING_HISTORY = HALL + "gobbs-cr143-framing/"
TERM_SOURCE = HALL + "bill-xxii-janusite-atlas/reciprocal-workshop/scissors-gauge-bar-witness.json"
COIL_BOX = [[2.60, .12, -3.40], [3.40, .85, -2.60]]
XXV_REF = "1ef0875d4f5b3f8b7cb6461b122b5327a73862a4"
XXV_EVIDENCE = HALL + "bill-xxii-janusite-atlas/cr169-xxv/footing-term/evidence.json"
CAPTIONS = (
    "A15-course-starts", "A16-fixed-stanchions", "C05-fixed-five",
    "D01-footing", "E09-footing-harbor", "F10-groundward-remainder",
)


def measured_routes(old, views):
    gallery = old["gallery"]
    bases = gallery["ring"]["bases"]
    ground = old["diameter"]["G"]
    rows = []
    for row, view in zip(gallery["rows"], views, strict=True):
        assert row["id"] == view["door"]
        pocket, road, door, top, three, eight = row["joined"]
        assert dist(road, view["threshold"]) < EPS
        feet = [dist(at(door, 0), bases[index]) for index in (0, 1, 2, 3)]
        parts = [dist(a, b) for a, b in zip(row["joined"], row["joined"][1:])]
        expected = [1.50, 1.60, .42, .95, 5.00]
        assert max(abs(a-b) for a, b in zip(parts, expected)) < EPS
        forward = unit(sub(door, road))
        assert dist(add(road, mul(forward, 1.6)), door) < EPS
        assert dist(add(door, mul(Y, 1.37)), three) < EPS
        assert abs(dot(forward, Y)) < EPS and abs(dot(Y, row["normal"])) < EPS
        assert row["joined_return"] == row["joined"][::-1]
        chart_read = chart(row["joined"], old["chart"])
        assert chart_read["max_residual"] < EPS
        ring_point = bases[row["ring_nearest"]]
        assert abs(dist(ground, ring_point)-parts[0]) < EPS

        # Detached tangent quarter-turn in the incoming/UP plane. A fillet
        # sets back before Door and rises by its radius on the Post.
        curved = []
        for radius in (.42, 1.5, 2.):
            start = sub(door, mul(forward, radius))
            center = add(start, mul(Y, radius))
            points = [
                add(center, mul(add(mul(forward, sin(i*pi/24)), mul(Y, -cos(i*pi/24))), radius))
                for i in range(13)
            ]
            assert dist(points[-1], add(door, mul(Y, radius))) < EPS
            curved.append(dict(radius=radius, lip_margin=top[1]-points[-1][1],
                               points=points, reverse=points[::-1], registered_support=None))

        u3 = row["fore"]
        fore = {}
        for kind, trial, yaw in (
            ("relative", u3["line"], u3["yaw"]),
            ("absolute", u3["absolute"]["line"], u3["absolute"]["yaw"]),
            ("threshold_to_mixing", u3["to_fixed_mixing"]["line"], None),
        ):
            recovered = None if yaw is None else [turn(p, ground, Y, -yaw) for p in trial]
            if recovered is not None:
                assert max(dist(a, b) for a, b in zip(gallery["u3"], recovered)) < EPS
            fore[kind] = dict(line=trial, reverse=trial[::-1], original=recovered,
                              hits=hits(trial, gallery["stock"], .015))
        rows.append(dict(id=row["id"], bearing=row["bearing"], axis=row["normal"], door=row["door"],
                         post=row["post"], course=row["joined"], reverse=row["joined_return"],
                         road_return=row["joined_return"][:-1], A_B=chart_read, steps=parts,
                         developed=sum(parts), from_road=sum(parts[1:]), nearest=row["ring_nearest"]+1,
                         station_01_through_04_gaps=feet, nearest_gap=row["ring_gap"],
                         five_trial=row["from_own_post"], alternative=row["oriented_alt"],
                         five_gap=row["residual_length"], endpoint_minus_five=row["residual"], fore=fore,
                         quarter_curves=curved, native_regard=view))
    assert not any(row["nearest"] == 3 for row in rows)
    assert rows[5]["nearest"] == rows[6]["nearest"] == 2
    return rows


def groundward(old):
    w, p = (old["diameter"][key] for key in ("W", "P"))
    cut = plane_cut(w, p, [0, 0, 0], Y)
    reverse = plane_cut(p, w, [0, 0, 0], Y)
    x = cut["point"]
    assert abs(cut["t"]-24/13) < EPS and abs(reverse["t"]+11/13) < EPS
    assert dist(x, [3, 0, -5-1/65]) < EPS
    boundaries = {"Grounded HERE FOUR / Closure SIX": -5., "World SIX": -5.5,
                  "Landinging far rim": -4.5}
    margins = {name: x[2]-z for name, z in boundaries.items()}
    assert abs(abs(margins["Landinging far rim"])+margins["World SIX"]-1) < EPS
    controls = []
    for dz in (0., 1/120, -1/120):
        comparison_p = add(p, mul(Z, dz))
        down = plane_cut(w, comparison_p, x, Y)
        back = plane_cut(comparison_p, w, x, Y)
        assert dist(back["point"], down["point"]) < EPS
        controls.append(dict(shift=dz, restoration=sub(comparison_p, mul(Z, dz)),
                             center=comparison_p, ground=down, reverse=back))
    roof_line = plane_cut(w, p, [0, 0, -3.40], Z)
    stock = old["gallery"]["body_stock"]
    valve = old["valve"]
    assert roof_line["point"][1] > COIL_BOX[1][1]
    valve_center = valve["run"][1]
    r58_center = [6.9, 3.03, -2.]
    run = valve["run"]
    assert stock_clip([run[0], run[-1]], stock["cb:seat"])
    half = read("half-tip-evidence.json")
    extent = dist(w,x)
    pan = stock_clip([w,x],stock["cb:seat"])
    backward = stock_clip([x,w],stock["cb:seat"])
    assert abs(pan["entry"]+backward["exit"]-1) < EPS
    assert abs(pan["exit"]+backward["entry"]-1) < EPS
    valve_at_height = plane_cut(w,p,valve_center,Y)["point"]
    valve_low_x = min(p[0] for p in valve["flap"]["outline"])
    assert abs(valve_low_x-valve_at_height[0]-.12) < EPS
    return dict(w=w, p=p, x=x, forward=cut, reverse=reverse, chart=chart([w,p,x], old["chart"]),
                boundaries=boundaries, margins=margins, controls=controls,
                pan=pan, pan_occupied=(pan["exit"]-pan["entry"])*extent, under_seat_box=COIL_BOX,
                box_incidence=stock_clip([w,x], COIL_BOX), rear_plane=roof_line,
                pan_reverse=backward, valve_plane_miss=valve_low_x-valve_at_height[0],
                valve=dict(run=run, inverse=run[::-1], center=valve_center, face=valve["flap"]["outline"],
                           frame=valve["cut"]["basis"], pan_block=valve["pan"],
                           occupied_margin=valve["pan_refusal"], closure=valve["closure"],
                           nominal_needle_fit_margin=min(valve["cut"]["margins"])-.015),
                tip=dict(center=r58_center, basis=[mul(Z,-1),Y,X],
                         retained=half["tip"]["earlier_source_01"], delta=1/65-.015, ratio=str(Fraction(40,39))))


def retained_history():
    ordinary = from_git(HISTORY, ROOMING_HISTORY+"ordinary.json")
    archived = from_git(HISTORY, ROOMING_HISTORY+"historical.json")
    comparison = from_git(HISTORY, ROOMING_HISTORY+"verification.json")
    assert ordinary["turns"][0]["terminal"] == ordinary["turns"][1]["pin"]
    assert ordinary["turns"][1]["terminal"] == ordinary["turns"][2]["pin"]
    material = from_git(HARBOR_HISTORY, HALL+"gobbs-cr058-observationing-harbor/verification.json")
    retained = material["harbor"]["evidence"]
    assert all(r["observedTurn"] == 1 and r["currentTurn"] == 2 for r in retained)
    assert all(r["term"] == retained[0]["term"] for r in retained)
    authored = from_git("09eb504195cf6d52cc755013af15b5ab71283b4a", TERM_SOURCE)["authored_turns"]
    previous, current = (case["binding"] for case in authored)
    assert current["file"] == previous["file"] and current["term"] != previous["term"]
    assert current["predecessor"] == previous["turn"]
    assert current["road"]["interval"] == previous["road"]["interval"]
    assert current["road"]["registration"] != previous["road"]["registration"]
    terms = [dict(binding=event["binding"], phase=event["phase"], marks=event["marks"],
                  receiving_faces=event["event"]["deformation"], signed_event=event["signed_event"])
             for event in authored]
    returns = []
    for order in ("within", "adjacent"):
        specimen = archived[order]
        assert specimen["receipt"] is None
        returns.append({key: specimen[key] for key in ("aperture","entry","feed","foot","receipt","slots")})
    return dict(authored_terms=terms, ordinary_turns=ordinary["turns"], frames=ordinary["frames"],
                whole_comparison=ordinary["whole"], within=returns[0], alongside=returns[1],
                connected_terms=retained, receipted_comparison=comparison["line"],
                retained_registration=comparison["paired"]["course"])


def gather(native):
    old = read("cr169-evidence.json")
    rows = measured_routes(old, native["views"])
    xxv = from_git(XXV_REF,XXV_EVIDENCE)
    for row, witness in zip(rows,xxv["rows"],strict=True):
        for kind,label in (("relative","relative"),("absolute","absolute"),("threshold_to_mixing","fixed_mixing")):
            own = row["fore"][kind]["hits"]
            other = witness["fore"][label]["hits"]
            assert {hit["stock"] for hit in own} == set(other)
            assert all(abs(hit["entry"]-other[hit["stock"]]["interval"][0]) < EPS
                       and abs(hit["exit"]-other[hit["stock"]]["interval"][1]) < EPS for hit in own)
            if own:
                row["fore"][kind]["first_contacts"] = [
                    hit["stock"] for hit in own if abs(hit["entry"]-own[0]["entry"]) < EPS]
    gallery = old["gallery"]
    motor = git("show", STAGE_SEAL+":lib/public_situation_machine_turn_zero/architecture/card_motor.ex")
    bar_source = motor.split('}, "Curving Bar", %{',1)[1].split("})",1)[0]
    assert '"reach" => 0.5' in bar_source and "finite mounting YELLOW" in bar_source
    bar = dict(reach=.5, all_up_margin=rows[0]["steps"][2]-.5, mounted=None)
    eye = old["harbor"]["native"]["ninth"]["eye"]["from"]
    u3 = gallery["u3"]
    d = sub(u3[1], u3[0])
    inclination = degrees(atan2(-d[1], dist(at(u3[0],0),at(u3[1],0))))
    folded = {}
    for axis, angle, name in ((X,90,"quarter_about_X"),(Y,45,"fashion_about_Y"),(X,45,"fashion_about_X")):
        route = [turn(p, eye, axis, angle) for p in u3]
        backward = [turn(p, eye, axis, -angle) for p in route]
        assert max(dist(p,q) for p,q in zip(u3,backward)) < EPS
        folded[name] = dict(axis=axis, signed_degrees=angle, course=route, inverse=backward)
    for a,b in ((90,45),(45,90)):
        first_axis, last_axis = (X,Y) if a == 90 else (Y,X)
        out = [turn(turn(p,eye,first_axis,a),eye,last_axis,b) for p in u3]
        back = [turn(turn(p,eye,last_axis,-b),eye,first_axis,-a) for p in out]
        assert max(dist(p,q) for p,q in zip(u3, back)) < EPS
        folded[f"order_{a}_{b}"] = dict(route=out,inverse=back)
    assert dist(folded["order_90_45"]["route"][-1],folded["order_45_90"]["route"][-1]) > EPS
    fixed = gallery["structural_route"]
    assert dist(sub(*fixed[::-1]), [2,sqrt(2),sqrt(2)]) < EPS
    obs = old["harbor"]
    assert obs["r59_joined"][1] == obs["r59_cut"]["point"]
    assert native["contact"]["reason"] == "occupied_common_aperture_contact"
    assert abs(sum(dist(a,b) for a,b in zip(obs["r59_joined"],obs["r59_joined"][1:]))-1.5) < EPS
    ninth = native["ninth"]
    harbor_js = git("show",STAGE_SEAL+":assets/js/at-rest-harbor.js")
    aperture_js = git("show",STAGE_SEAL+":assets/js/at-rest-aperture.js")
    assert "[[3.6, 2.5, -4.45], [5, 2.5, -1.8]]" in harbor_js
    assert "fieldOfView = 44" in aperture_js and "viewFrom(reading.eye, reading.toward)" in aperture_js
    camera = dict(ninth=ninth, harbor_five_A=[[3.6,2.5,-4.45],[5,2.5,-1.8]],
                  harbor_five_B=[[8.2,4,.2],[5.4,2.6,-2.4]], fov=44, fitted_door_to_ninth=None)
    return dict(rows=rows, gallery=gallery, bar=bar, groundward=groundward(old), coils=native["coils"],
                camera=camera,
                collision=native["contact"], history=retained_history(), optical=obs,
                fifth=dict(course=fixed, inverse=fixed[::-1], bore=old["table_first_top"]),
                angle=dict(u3=u3, slope=inclination, excess=inclination-45, trials=folded),
                heights=dict(developed_less_eight=rows[0]["developed"]-8,
                             approach_less_door=3.10-eye[1], upper_k_less_eye=old["diameter"]["K"][1]+2-eye[1],
                             mixing_y=old["valve"]["run"][-1][1]),
                election=dict(order=["ROOMING/06","ROOMING/07","ROOMING/06"],
                              door_gap=dist(rows[5]["course"][2],rows[6]["course"][2]),
                              fixed_origin=eye, fixed_inlet=obs["surveyed_inlet"]["point"],
                              fixed_ring=gallery["ring"]["bases"], selected_turn_delta=0))


def square(plate, title, data, row, native, pose=None):
    plate.text(24, plate.y, title, "label")
    size, left, top = 342, 79, plate.y+15
    plate.rect(left,top,size,size,"frame")
    eye = row["native_regard"]["regarding"]["eye"]
    target = row["native_regard"]["regarding"]["toward"]
    if pose:
        eye,target = pose
    forward = unit(sub(target, eye)) if native else Z
    right = unit(cross(forward,Y)) if native else X
    up = cross(right,forward) if native else Y
    tangent = tan(radians(22)) if native else 1.
    limit = .025 if native else .06

    def project(p):
        v = sub(p,eye)
        x,y,z = (dot(v,axis) for axis in (right,up,forward))
        return [x/tangent,y/tangent,z]

    def canvas(p):
        x,y,z = p
        return [left+size*(1+x/z)/2,top+size*(1-y/z)/2]

    def stroke(path, color):
        for a,b in zip(path,path[1:]):
            a,b = project(a),project(b)
            low, high = 0.,1.
            for normal, shift in (((0,0,1),limit), ((1,0,1),0), ((-1,0,1),0),
                                  ((0,1,1),0), ((0,-1,1),0)):
                p,q = dot(a,normal)-shift,dot(b,normal)-shift
                if p < 0 and q < 0:
                    low,high = 1.,0.
                    break
                if p < 0:
                    low = max(low,p/(p-q))
                if q < 0:
                    high = min(high,p/(p-q))
            if low <= high:
                plate.poly([canvas(add(a,mul(sub(b,a),t))) for t in (low,high)],color,1.4)

    for box in data["gallery"]["body_stock"].values():
        for edge in box_edges(box):
            stroke(edge,"#a6a99c")
    for door in data["rows"]:
        stroke(closed(door["door"]), "#bbb8aa")
    stroke(closed(row["door"]), "#674480")
    stroke(data["optical"]["surveyed_inlet"]["course"], "#176357")
    if pose:
        if pose == data["camera"]["harbor_five_A"]:
            stroke(data["optical"]["r59_joined"], "#235880")
            stroke(closed(data["optical"]["native"]["four"]["face"]), "#235880")
        else:
            stroke(closed(data["camera"]["ninth"]["readable"]["corners"]), "#235880")
    mark = project(data["election"]["fixed_inlet"])
    inside = mark[2] >= limit and max(abs(mark[0]),abs(mark[1])) <= mark[2]
    if inside:
        plate.poly([canvas(mark)],"#176357")
    plate.y = top+size+29
    return dict(eye=eye, target=target if native else add(eye,Z), forward=forward, right=right,
                up=up, tangent=tangent, inlet_components=mark, inlet_visible=inside)


def draw(e, out):
    rows, gallery = e["rows"],e["gallery"]
    first,second = rows[5:7]
    p = Plate(CAPTIONS[0],"One Door course, two starts","All EIGHT surveyed courses · signed forward and reverse")
    radial = first["axis"]
    for title, reverse in (("Forward /06 in its own section", False),
                           ("Reverse /06, same surveyed section", True)):
        a,b,c,d,f,g = first["course"]
        segments = ([a,b],[b,c],[c,d,f,g])
        if reverse:
            segments = tuple(path[::-1] for path in segments)
        p.drawing(title, [("Pocketing and Road","comparison",[segments[0]]),
                          ("Road and Door","source",[segments[1]]),
                          ("Door Post and EIGHT","source",[segments[2]]),
                          ("Terminal in this order","focus",[[a if reverse else g]]),
                          ("Door top, THREE","hold",[[first["course"][3]],[first["course"][4]]])],
                  (radial,Y),270)
    p.note("Read by marked operand","Pocketing→Road 1.50, Road→Door 1.60, Door→top .42, top→THREE .95, THREE→EIGHT 5.00. Total 9.47 or 7.97. At the Door a vertical Post is tangent to the finite face.")
    p.drawing("Three detached quarter-turn fits", [
        ("Filed incoming and Post","source",[first["course"][:4]]),
        (".42 meets the lip height","comparison",[first["quarter_curves"][0]["points"]]),
        ("Radius 1.50 and TWO","hold",[c["points"] for c in first["quarter_curves"][1:]])],
        (radial,Y),212)
    p.note("Missing support","The .42 construction meets a height only. The original Curving Bar has .50 PRETEND reach. All UP from the Door mark exceeds the lip by .08. The Bar, finite receiver and adjoining support lack a shared mounting.")
    p.finish(out,"CR-169 joined course · /06 signed example · eight routes in the companion CSV")

    p = Plate(CAPTIONS[1],"Fixed Stanchions, changing Regard","/06 → /07 → /06 · same stock and surveyed inlet")
    ring = gallery["ring"]["bases"]
    for name, view in (("Above",XZ),("Down Under",(mul(X,-1),Z))):
        for step,row in enumerate((first,second,first)):
            p.drawing(f"{name} · {step+1} · {row['id']}",[
                ("All surveyed Doors","reference",[closed(r["door"]) for r in rows]),
                ("R1 / station 02","source",[[ring[1]]]),
                ("R2 / station 03","focus",[[ring[2]]]),
                ("Station 01 and 04","comparison",[[ring[0]],[ring[3]]]),
                ("Ring and cabinet stock","reference",[closed(ring),*[edge for box in gallery["cabinet"].values() for edge in box_edges(box)]]),
                ("Fixed Eye and inlet","reference",[[e["election"]["fixed_origin"]],[e["election"]["fixed_inlet"]]]),
                ("Elected Door and Post","focus",[row["course"][:3],closed(row["door"])]),
                ("Refused Post/Ring join","hold",[[at(row["course"][2],0),ring[1]],[at(row["course"][2],0),ring[2]]])],
                view,218)
    p.note("Station 03 keeps its address","R2 has its own Ring section, along the original winding between R1 and R3. Neither /06 nor /07 attaches to R1 or R2. Their Door cuts are 2.715161588 EX-TENTS apart.")
    p.finish(out,"CR-169 native Ring, eight fixed Door surveys and cabinet stock · radial comparison")

    p = Plate(CAPTIONS[2],"The same FIFTH receiver","Table displacement stays fixed · Post trials keep their own origins")
    for plane,name in ((XZ,"Groundward offsets"),(ZY,"Elevation and receiver")):
        p.drawing(name,[
            ("Table center to FIVE","source",[e["fifth"]["course"]]),
            ("All eight local Post trials","comparison",[row["five_trial"] for row in rows]),
            ("Disjoint offered ends","hold",[[row["five_trial"][-1],gallery["fifth"]] for row in rows]),
            ("Fixed recipient mark","focus",[[gallery["fifth"]]])],plane,278)
    p.note("An independent route","Table center to FIVE is (+2,+√2,+√2). At the first skin the structural line is still in the .32 bore. Reversing returns the Table datum. Translated or radial Post trials leave a residual.")
    p.finish(out,"CR-169 exact FIVE definition · eight local Post starts · no displacement solved from an offered endpoint")

    p = Plate(CAPTIONS[3],"Little ROUNDING Footing","Native unacquired specimen · trial units")
    coils = e["coils"]
    for plane,name in ((XZ,"Same plan radius .75"),(ZY,"Aperture CENTER and lower folds")):
        p.drawing(name,[("First accepted proposal","source",[coils[0]["points"]]),
                        ("Second, contact refusal","hold",[coils[1]["points"]]),
                        ("Third, detached model","comparison",[coils[2]["points"]]),
                        ("Shared aperture CENTER","focus",[[coils[0]["entrance"]]])],
                  plane,246,metric=False)
    p.note("Finite common contact","The first two segment-0 solids interfere at the shared entrance. At trial depths 1.50, 2.25, 2.625 the minima approach Ground, leaving spacings .75 and .375. Radius, thickness .04 and predecessor stay in view.")
    for term in e["history"]["authored_terms"]:
        binding = term["binding"]
        faces = term["receiving_faces"]
        p.drawing(f"TURN {binding['turn']} · {len(term['marks'])} marks",[
            ("Ordered source SEVEN","source",[closed(faces["source"])]),
            ("Signed carried face","comparison",[closed(faces["carried"])]),
            ("Addressed first corners","focus",[[faces["source"][0]],[faces["carried"][0]]])],ISO,212)
    p.note("Retained material","The signed history has one File revision and two TERMs. WITHIN and ALONGSIDE preview receipts remain empty. Neither authored TURN supplies the mounted coil transform.")
    p.finish(out,"R12 · GeometryExploration.coil/1 and interference/2 · native source comparison, no acquisition")

    p = Plate(CAPTIONS[4],"Square Harbor and the same mark","44° software ROOMING view · distinct NINTH and fixed Eye offices")
    views = []
    for i,row in enumerate((first,second,first)):
        view = square(p,f"{i+1} · {row['id']} · ordinary pose",e,row,True)
        views.append(view)
        p.note("Surveyed inlet at A (3.42, 1.55, −2.18)",
               ("The mark is in this square." if view["inlet_visible"] else
                "The mark is outside this square.")+" Its World position, all Door faces and Seat stock stay fixed.")
    assert views[0] == views[-1]
    view = square(p,"/02 · independent software control",e,rows[1],True)
    fixed = square(p,"/02 · fixed +Z Eye comparison",e,rows[1],False)
    ninth = e["camera"]["ninth"]
    ninth_view = square(p,"NINTH Flat · software pose",e,rows[1],True,
                        [ninth["groundward"]["eye"],ninth["origin"]])
    harbor_view = square(p,"Harbor FIVE · software pose A",e,rows[1],True,e["camera"]["harbor_five_A"])
    p.drawing("Matched plan and Seat lines",[("Same inlet source","source",[e["optical"]["surveyed_inlet"]["course"]]),
                                          ("Elected /06 and /07 Posts","focus",[first["post"],second["post"]]),
                                          ("R59 positive at FOUR","comparison",[e["optical"]["r59_joined"]]),
                                          ("Seat-back obstruction","hold",[e["optical"]["obstruction"]])],
              ZY,255)
    p.note("Different camera offices","The native ROOMING aim changes through the surveyed threshold. Harbor FIVE and NINTH have their own poses or sight lines. Their fitted transform THROUGH the elected Door remains open.")
    p.finish(out,"CardThreshold.gallery_rotation · native Three renderer · same archived Harbor inlet in plan and Seat")
    e["election"]["software_views"] = views
    e["election"]["control_views"] = dict(native_02=view,fixed_02=fixed,ninth=ninth_view,harbor=harbor_view)

    p = Plate(CAPTIONS[5],"Groundward and the remainder","Actual fixed P · W→P→X and reverse extension")
    g = e["groundward"]
    p.drawing("Signed YZ section",[("W to fixed P","source",[[g["w"],g["p"]]]),
                                    ("Extended Ground cut","comparison",[[g["p"],g["x"]]]),
                                    ("Three receiver edges","focus",[[[3.,0,z]] for z in g["boundaries"].values()]),
                                    ("Pan and chamber stock","reference",[*box_edges(gallery["body_stock"]["cb:seat"]),
                                                                          *box_edges(COIL_BOX)]),
                                    ("Detached ±1/120 trials","hold",[[c["center"],c["ground"]["point"]]
                                                                        for c in g["controls"][1:]])],ZY,267)
    p.note("X cuts three receiver comparisons","Grounded FOUR / Closure SIX −1/65, World SIX +63/130, Landinging −67/130. Opposite departures from HALF partition ONE. Detached P-depth changes reverse to native P.")
    p.drawing("Mixing and finite Valve face",[("ONWARD to UPSTANDING","source",[g["valve"]["run"]]),
               ("Valve .12 × .02","comparison",[closed(g["valve"]["face"])]),
               ("Occupied Pan","hold",list(box_edges(gallery["body_stock"]["cb:seat"])))],XY,212)
    p.note("No shared fitted foot or tip","Ground extension misses the surveyed box. The separate .55 Mixing line meets the .06 Pan thickness before Valve. Valve and R58 share dimensions and have different directed frames.")
    p.finish(out,"CR-120 · CR-121 · CR-125 · CR-168 · sealed CR-169 Valve and Seat operands")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("native",type=Path)
    parser.add_argument("--out", type=Path, default=HERE)
    args = parser.parse_args()
    args.out.mkdir(parents=True, exist_ok=True)
    data = gather(json.loads(args.native.read_text()))
    draw(data,args.out)
    (args.out/"cr169-footing.json").write_text(json.dumps(data, indent=2, sort_keys=True)+"\n")
    keys = ("id","bearing","developed","from_road","nearest","nearest_gap","station_01_through_04_gaps",
            "five_gap","endpoint_minus_five","course","reverse","road_return")
    with (args.out/"cr169-footing-routes.csv").open("w",newline="") as target:
        writer = csv.writer(target,lineterminator="\n")
        writer.writerow(keys)
        for row in data["rows"]:
            writer.writerow(json.dumps(row[key],separators=(",",":")) if isinstance(row[key],list)
                            else row[key] for key in keys)


if __name__ == "__main__":
    main()
