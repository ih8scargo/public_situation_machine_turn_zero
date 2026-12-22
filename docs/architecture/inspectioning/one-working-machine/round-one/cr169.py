"""Replay the CR-169 Gallery, FIFTH and Observationing Harbor Platings."""
import argparse
import csv
from itertools import permutations
import json
from math import atan2, degrees, dist, hypot, sqrt
from pathlib import Path
import sys

sys.dont_write_bytecode = True
from plate import ISO, STAGE_SEAL, X, Y, Z, Plate, add, box_edges, cross, dot, from_git, mul, sub
from squares import XY, XZ, ZY, chart, closed, plane_cut, reciprocal_window, turn, unit

HERE = Path(__file__).parent
GALLERY = "docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/groundward-gallery-cr164-a-b.json"
SEAT_REF = "b34245247ae1a41409dac46bd29b63837d3a3283"
SEAT_WITNESS = "docs/engineering/hardening-appliance-hallway/one-appliance/workshop-stitching/stitch.json"
HARBOR_REF = "27ef012bb66181ec1409034faaea7bb6c62fe06a"
HARBOR_EVIDENCE = "docs/architecture/inspectioning/earline-inherited-offices/native.json"
HEAD_REF = "ce6a05d13b282fdcffcd1f6a4205ab95a9e10ccf"
HEAD_WITNESS = "docs/engineering/hardening-appliance-hallway/earline-head-cr169/evidence.json"
WORLD_OLD = "docs/architecture/inspectioning/machine-atlas/third/measurements.json"
EPS = 1e-10


def read(file):
    return json.loads((HERE / file).read_text())


def at(p, y):
    return [p[0], y, p[2]]


def bounds(vertices):
    return [[joint(axis) for axis in zip(*vertices)] for joint in (min,max)]


def near_polygon(expected, offered):
    return max(min(dist(p,q) for q in offered) for p in expected)


def signed_y(first, second):
    return degrees(atan2(dot(cross(first,second),Y),dot(first,second)))


def stock_clip(line, box, pad=0):
    first, last = line
    a,b = 0.,1.
    for p,d,l,h in zip(first,sub(last,first),*box):
        if abs(d) < EPS:
            if p < l-pad or p > h+pad:
                return None
            continue
        enter,leave = sorted(((l-pad-p)/d,(h+pad-p)/d))
        a,b = max(a,enter),min(b,leave)
        if a > b:
            return None
    return {"entry":a,"exit":b,"point":add(first,mul(sub(last,first),a))}


def hits(line, stock, pad=0):
    report = []
    for name,box in stock.items():
        hit = stock_clip(line,box,pad)
        if hit:
            report.append({"stock":name,**hit})
    return sorted(report,key=lambda h: h["entry"])


def cabinet_boxes(atlas):
    # The archived REAL PRETEND source files six ordered faces per stock box.
    shapes = atlas["historical_parts"]["rp-computer"]["faces"]
    assert len(shapes) % 6 == 0
    boxes = {}
    for i in range(len(shapes)//6):
        facets = shapes[6*i:6*i+6]
        points = {tuple(p) for face in facets for p in face}
        box = bounds(points)
        assert points == {tuple(p) for edge in box_edges(box) for p in edge}
        boxes[f"RP cabinet bar {i+1:02}"] = box
    return boxes


def ring_slots(native, rows, ground):
    positions = [row["point"] for row in native["ring"]]
    assert len(positions)==9 and dist(at(positions[0],0),at(positions[-1],0)) < EPS
    foot = [at(p,0) for p in positions[:-1]]
    radial = [unit(sub(p,ground)) for p in foot]
    objectives = [[abs(signed_y(row["normal"],v)) for v in radial] for row in rows]
    # A minimum-disagreement bijection is a diagnostic; it is not a mounted identity.
    winner = min(permutations(range(8)),key=lambda config:sum(objectives[i][j] for i,j in enumerate(config)))
    return dict(stations=native["ring"], bases=foot, objectives=objectives,
                nearest=[min(range(8),key=row.__getitem__) for row in objectives],
                best_bijection=list(winner), mount=None)


def table_section(point, table):
    radius = hypot(point[0]-table["center"][0],point[2]-table["center"][2])
    return {"point":point,"radius":radius,"rim_margin":table["radius"]-radius,
            "bore_margin":radius-table["bore"],
            "in_stock":table["bore"] <= radius <= table["radius"]}


def courses(native, atlas, retained):
    source = from_git(STAGE_SEAL,GALLERY)["native_comparisons_A_B"]
    ground = source["A"]["origin"]
    marks = native["charts"]
    roomings = {row["id"]:row for row in atlas["stage"]["roomings"]}
    assert set(roomings)=={row["id"] for row in native["wedges"]}
    ring = ring_slots(native,source["A"]["wedgings"],ground)
    table = native["five"]["table"]
    fifth = native["five"]["point"]
    rise_offset = native["five"]["offset"]
    ref = native["five"]["axis"]
    slab = native["stock"]["cb:table"]["bounds"][1][1]
    rows = []
    u3 = [[3.08,1.45,-2.10],[3.08,.67,-2.82]]
    cabinet = cabinet_boxes(atlas)
    body_stock = {key:native["stock"][key]["bounds"] for key in ("cb:seat","cb:seat-back","cb:square-axle")}
    stock = {**body_stock,**cabinet}
    head_stock = from_git(HEAD_REF,HEAD_WITNESS)["seat"]["stock"]
    mounts = {key: box for key,box in head_stock.items() if key.startswith("cabinet mount ")}
    assert len(mounts)==4
    assert {tuple(map(tuple,box)) for box in cabinet.values()} == {
        tuple(map(tuple,box)) for key,box in head_stock.items()
        if key.startswith("cabinet ") and not key.startswith("cabinet mount ")
    }
    mounted_survey = {**stock,**mounts}
    for i,wedge in enumerate(native["wedges"]):
        ident = wedge["id"]
        room = roomings[ident]
        door = wedge["opening"][:4]
        foot = mul(add(door[0],door[1]),.5)
        center = mul(add(door[0],door[2]),.5)
        post = [foot,at(foot,3),at(foot,8)]
        normal = unit(sub(foot,ground))
        recorded = source["A"]["wedgings"][i]
        filed_B = source["B"]["wedgings"][i]
        assert max(dist(a,b) for a,b in zip(post,recorded["points"][2:5])) < EPS
        assert near_polygon(door,room["door_corners"]) < EPS
        assert near_polygon(door[:2],room["floor"]) < EPS
        floor_segments = list(zip(wedge["floor"],wedge["floor"][1:]))
        def edge_gap(edge):
            start,end = edge
            course = sub(end,start)
            t = max(0,min(1,dot(sub(foot,start),course)/dot(course,course)))
            return dist(foot,add(start,mul(course,t)))
        civic_floor_gap = min(map(edge_gap,floor_segments))
        # Actual filed approach can be extended to its actual Door. Its finite interval stops early.
        approach = room["forward"]["A"]
        cut = reciprocal_window(approach[0],approach[-1],door)
        assert cut["inside"] and cut["t"]>1
        continued = [approach[-1],cut["point"]]
        assert abs(dot(unit(sub(continued[1],continued[0])),room["bearing"])-1) < EPS
        # Take the real Door cut as the next Post input. This is centerline continuity.
        assert dist(at(cut["point"],0),foot) < EPS
        door_top = at(cut["point"],max(p[1] for p in door))
        joined = [approach[1], approach[-1], cut["point"], door_top, post[1], post[2]]
        developed = sum(dist(a,b) for a,b in zip(joined,joined[1:]))
        outgoing_incidence = dot(unit(sub(post[1],cut["point"])),cut["basis"][2])
        assert abs(outgoing_incidence)<EPS and abs(developed-9.47)<EPS
        joined_chart = chart(joined,marks)
        assert joined_chart["max_residual"]<EPS
        shaft_cut = plane_cut(foot,post[2],table["center"],Y)
        assert dist(shaft_cut["point"],post[1])<EPS
        # Test the attached footprint against the finite Table annulus at the actual top, without snapping.
        annulus = table_section(at(foot,slab),table)
        wrong_hand = reciprocal_window(approach[0],approach[-1],list(reversed(door)))
        assert abs(wrong_hand["t"]-cut["t"]) < EPS
        assert dot(wrong_hand["basis"][2],cut["basis"][2]) < -1+EPS
        near = ring["nearest"][i]
        selected = ring["best_bijection"][i]
        ring_base = ring["bases"][near]
        # Carry the filed FIFTH direction from the derived local Post output. A second trial carries
        # the same horizontal/vertical components but uses the authored Door bearing.
        local_cartesian = add(post[1],rise_offset)
        radial = add(post[1],add(mul(normal,hypot(rise_offset[0],rise_offset[2])),mul(Y,rise_offset[1])))
        direct = [post[1],local_cartesian]
        post_in_b = chart(post,marks)
        assert max(dist(p,q) for p,q in zip(post_in_b["B"],filed_B["points"][2:5])) < EPS
        wrong_face = reciprocal_window(approach[0],approach[-1],native["wedges"][(i+1)%8]["opening"][:4])
        wrongs = {other["id"]: reciprocal_window(approach[0],add(approach[0],mul(normal,6)),other["opening"][:4])
                  for other in native["wedges"] if other["id"]!=ident}
        assert not any(hit and hit["inside"] and hit["within_segment"] for hit in wrongs.values())
        reverse_five = reciprocal_window(fifth,table["center"],recorded["plane"])
        assert reverse_five is None or not (reverse_five["inside"] and reverse_five["within_segment"])
        yaw = signed_y(roomings["ROOMING/01"]["bearing"],room["bearing"])
        moved = [turn(p,ground,Y,yaw) for p in u3]
        absolute_yaw = signed_y(Z,room["bearing"])
        aimed = [turn(p,ground,Y,absolute_yaw) for p in u3]
        assert max(dist(a,b) for a,b in zip(u3,[turn(p,ground,Y,-absolute_yaw) for p in aimed]))<EPS
        fixed_target = [approach[-1],u3[1]]
        assert abs(dist(door_top,post[1])-.95)<EPS
        assert max(dist(a,b) for a,b in zip(u3,[turn(p,ground,Y,-yaw) for p in moved])) < EPS
        rows.append(dict(
            id=ident, normal=normal, bearing=room["bearing"], yaw=room["degrees"], door=door,
            floor=room["floor"], civic_floor=wedge["floor"], civic_foot_gap=civic_floor_gap, foot=foot, center=center, post=post, post_chart=post_in_b,
            approach=approach, door_cut=cut, continued=continued, source_approach=room["forward"],
            joined=joined, joined_chart=joined_chart, joined_return=joined[::-1], developed=developed,
            door_outgoing_incidence=outgoing_incidence, unsupported_above_door=dist(door_top,post[1]),
            wrong_doors=wrongs, reverse_five=reverse_five,
            post_point_at_five_height=at(foot,fifth[1]), post_to_five_at_height=sub(fifth,at(foot,fifth[1])) ,
            table_skin=annulus, post_table_datum_cut=shaft_cut, ring_nearest=near, ring_bijection=selected,
            ring_azimuth_error=ring["objectives"][i][near], ring_delta=sub(ring_base,foot),
            ring_gap=dist(ring_base,foot), from_own_post=direct, independent_end=local_cartesian,
            residual=sub(local_cartesian,fifth), residual_length=dist(local_cartesian,fifth),
            oriented_alt=[post[1],radial], oriented_residual=sub(radial,fifth),
            approach_to_five_angle=signed_y(rise_offset,sub(radial,post[1])),
            signed_hand=recorded["hand"], wrong_room=wrong_face,
            wrong_hand=wrong_hand,
            supplied_target_residual=recorded["comparison"]["target_to_FIVE"], actual_five_receiver=None,
            fore={"line":moved,"yaw":yaw,"stock_hits":hits(moved,mounted_survey,.015),
                  "absolute": {"line":aimed,"yaw":absolute_yaw,"hits":hits(aimed,mounted_survey,.015)},
                  "to_fixed_mixing":{"line":fixed_target,"hits":hits(fixed_target,mounted_survey,.015)}},
            return_path=list(reversed([*approach,cut["point"]])),
            turn=None, support=None
        ))
    assert all(row["ring_gap"]>EPS and row["residual_length"]>EPS for row in rows)
    assert rows[0]["fore"]["stock_hits"] == []
    fixed_view_return = rows[0]["approach"] + [rows[0]["door_cut"]["point"]]
    assert fixed_view_return == rows[0]["return_path"][::-1]
    return dict(rows=rows,ring=ring,stock=mounted_survey,body_stock=body_stock,cabinet={**cabinet,**mounts},fifth=fifth,
                five_axis=ref,structural_route=[table["center"],fifth],bellows_post=source["A"]["projection"]["post"],
                bellows_sections=source["A"]["projection"]["slices"],u3=u3,
                u3_vertical=hits([[3.08,1.45,-2.82],u3[1]],stock,.015),selected="ROOMING/02",
                comparison="ROOMING/01",exact_return=fixed_view_return,
                eye_axle_hits=hits([atlas["native"]["frame"]["eye"],[3,.94,-3]],stock,.015),
                static_election_order=["ROOMING/01","ROOMING/02","ROOMING/01"])


def harbor(native, gallery):
    old = from_git(HARBOR_REF,HARBOR_EVIDENCE)["latest"]["harbor"]
    h = native["harbor"]
    mark = from_git(STAGE_SEAL,WORLD_OLD)["reinspection"]["localities"][15]
    assert mark["point"]==old["inlet_a"]
    line = h["gauge"]["section"]
    clip = stock_clip(line,h["gauge"]["bounds"])
    back = stock_clip(line[::-1],h["gauge"]["bounds"])
    assert abs(clip["entry"]-(1-back["exit"]))<EPS and abs(clip["exit"]-(1-back["entry"]))<EPS
    block = [clip["point"],add(line[0],mul(sub(line[1],line[0]),clip["exit"]))]
    r59 = h["r59"]
    face = h["four"]["face"]
    cut = reciprocal_window(*r59[:2],face)
    assert cut["inside"] and dist(cut["point"],r59[1])<EPS
    # Use the cut itself, not a fresh aim, as the origin of the following native leg.
    assert dot(unit(sub(cut["point"],r59[0])),unit(sub(r59[-1],cut["point"])))>1-EPS
    arrived = [r59[0],cut["point"],r59[-1]]
    optical_eyepoint = h["ninth"]["eye"]["from"]
    inlet_obstacles = hits([optical_eyepoint,mark["point"]],gallery["stock"])
    return dict(native=h, r59_joined=arrived, r59_return=arrived[::-1], r59_cut=cut,
                surveyed_inlet=mark, inlet_selected_stock_hits=inlet_obstacles,
                obstruction=block, blocked_length=dist(*block), gauge_forward=clip,gauge_reverse=back,
                historical_same_read=old, published_camera_matrix=None)


def diameter(native, atlas, previous):
    p = native["harbor"]["sacrum"]
    k = previous["circle"]["bar"]["center"]
    w = previous["circle"]["common_endpoint"]
    g = previous["one"]["ground"]
    endpoints = [add(k,mul(Y,2)),add(k,mul(Y,-2))]
    two = [add(point,mul(Z,-2)) for point in endpoints]
    sacral = [add(point,mul(Z,-2.175)) for point in endpoints]
    moved_center = add(k,mul(Z,-2.175))
    assert dist(moved_center,p)<EPS
    historical = from_git(SEAT_REF,SEAT_WITNESS)["axle_and_seat"]
    return dict(K=k,W=w,P=p,G=g,source=endpoints,shift_TWO=two,shift_sacral=sacral,
                return_TWO=[add(point,mul(Z,2)) for point in two],
                return_sacral=[add(point,mul(Z,2.175)) for point in sacral],
                chart_B_first=chart(endpoints,native["charts"])["B"],
                native_collar=read("view-b-evidence.json")["collar"]["ytToXt"],
                C=read("view-b-evidence.json")["groundward"]["monitor_center"],
                bare_ground=[g[0],0,p[2]], Seat=previous["one"]["seat"],
                current_hips=atlas["native"]["frame"]["hips"],historical_hip_stock=historical,
                actual_diameter_election=None)


def gather(native):
    atlas = read("measurements.json")
    prev = read("head-tail-evidence.json")
    gallery = courses(native,atlas,prev)
    valve = native["valve"]
    run = [valve["route"]["origin"],valve["flap"]["site"],valve["route"]["toward"]]
    lower = reciprocal_window(*run[:2],valve["flap"]["outline"])
    assert lower["inside"] and abs(lower["t"]-1)<EPS
    throat = [lower["point"],run[-1]]
    pan = stock_clip([run[0],run[-1]],gallery["body_stock"]["cb:seat"])
    assert pan and abs(pan["point"][1]-1.04)<EPS
    table = native["five"]["table"]
    historical = from_git(SEAT_REF,SEAT_WITNESS)
    floor_gauge = historical["bearing_and_passage"]["floor_to_door"]
    a,b = floor_gauge["a"]
    source = [add(a,v) for v in ([-.3,0,-.3],[.3,0,-.3],[.3,0,.3],[-.3,0,.3])]
    output = [add(b,sub(turn(p,a,Z,-90),a)) for p in source]
    recovered = [turn(add(a,sub(p,b)),a,Z,90) for p in output]
    assert max(dist(p,q) for p,q in zip(source,recovered)) < EPS
    top = plane_cut(*gallery["structural_route"],at(table["center"],table["top"]),Y)
    return dict(native_seal=native["seal"],gallery=gallery,harbor=harbor(native,gallery),
                valve=dict(run=run,through_output=throat,cut=lower,pan=pan,flap=valve["flap"],
                           needle_radius=.015,pan_refusal=-.15,closure=.04),
                table_first_top=table_section(top["point"],table),
                diameter=diameter(native,atlas,prev),chart=native["charts"],
                historical_seat=historical["bearing_and_passage"],
                floor_gauge=dict(source=source, output=output, inverse=recovered, centers=[a,b]))


def draw(data, atlas):
    gallery, obs, valve, diameter_data = (data[key] for key in ("gallery","harbor","valve","diameter"))
    rows = gallery["rows"]
    ring = gallery["ring"]["bases"]
    rises = [[at(p,3),at(p,8)] for p in ring]
    chosen = rows[1]
    other = rows[0]
    fixed_eye = atlas["native"]["frame"]["eye"]
    fixed_seat = atlas["native"]["frame"]["seat"]
    inlet = obs["surveyed_inlet"]
    h = obs["native"]
    seat_pan = gallery["body_stock"]["cb:seat"]
    back = gallery["body_stock"]["cb:seat-back"]
    stock_edges = [*box_edges(seat_pan),*box_edges(back)]
    a02_mark = chosen["door_cut"]["point"]
    a01_mark = other["door_cut"]["point"]
    finish = lambda p, credit: p.finish(HERE,credit)

    p = Plate("A14-roddings","EIGHT standing Roddings","Eight Doors · one elected rise")
    p.drawing("A  /  ordered surveyed plan", [
        ("Eight fixed ROOMING faces","source",[closed(row["door"]) for row in rows]),
        ("Ring and marked bases","comparison",[closed(ring),*[[pt] for pt in ring]]),
        ("/02 Door and continued ray","focus",[closed(chosen["door"]),chosen["approach"],chosen["continued"]]),
        ("Post-to-Ring gaps","hold",[[row["foot"],ring[row["ring_nearest"]]] for row in rows])],XZ)
    p.drawing("A  /  actual rise references", [
        ("Eight Ring rises 3→8","source",rises),
        ("Eight threshold Posts","reference",[row["post"] for row in rows]),
        ("/02 selected Post","focus",[chosen["post"]]),
        ("Mixing occupied bars","comparison",[edge for box in gallery["cabinet"].values() for edge in box_edges(box)])],ISO)
    p.note("EIGHT standing UP","The repeated /8 sample closes the Ring. The monitorward /6 stands over the two HALF junction at (3,0,−1.50).")
    p.note("The first unmatched join","All Door feet reach their printed Posts. Ring pairing would move the feet. /06 and /07 both favor /1 by bearing.", "status")
    finish(p,"CR-164 signed Gallery and Wedding Ring · responsive ROOMING · sealed helical stations")

    p = Plate("B08-fore-oblique","FORE-oblique at the Seat","Both optical and occupied stock controls")
    p.drawing("A  /  U3 against source stock", [
        ("Seat Pan and Seat-back","source",stock_edges),
        ("Cabinet bars and Axle","reference",[edge for box in gallery["cabinet"].values() for edge in box_edges(box)]
         +list(box_edges(gallery["body_stock"]["cb:square-axle"]))),
        ("Original U3 clear","comparison",[gallery["u3"]]),
        ("Vertical control","hold",[[[3.08,1.45,-2.82],gallery["u3"][1]]]),
        ("Eye→Axle","focus",[[fixed_eye,[3,.94,-3]]])],ZY)
    p.drawing("A  /  selected azimuth trials", [
        ("Eight transformed U3s","reference",[r["fore"]["line"] for r in rows]),
        ("/01 and /02 clear","source",[r["fore"]["line"] for r in rows[:2]]),
        ("Other first contacts","hold",[[r["fore"]["stock_hits"][0]["point"]] for r in rows if r["fore"]["stock_hits"]])],XZ,211)
    p.drawing("A  /  different /02 aims",[
        ("Fixed Mixing target","focus",[chosen["fore"]["to_fixed_mixing"]["line"]]),
        ("Relative bearing trial","comparison",[chosen["fore"]["line"]]),
        ("From +Z control","hold",[chosen["fore"]["absolute"]["line"]]),
        ("Cabinet roof contact","hold",[[chosen["fore"]["absolute"]["hits"][0]["point"]]])],XZ,185)
    p.note("Different offices of .015","The reproduced U3 envelope uses .015 added to stock. .015 Needle radius belongs to the independent Needle. Vertical and seated Eye controls meet Pan.")
    p.note("Needle and Mixing route","ONWARD .92, Valve 1.19, UPSTANDING 1.47. Finite Valve takes the analytic centerline. The preceding intact Pan at Y=1.04 blocks occupied passage.", "status")
    finish(p,"Bill XVI U3 replay · v13 occupied cabinet bars · native Valve and Seat stock")

    p = Plate("C04-fifth","One prepared FIFTH","Actual Post output · two detached continuations")
    p.drawing("A  /  two files and the first break", [
        ("Prepared FIFTH reference","source",[gallery["structural_route"]]),
        ("Independent R59 FIVE","reference",[obs["r59_joined"]]),
        ("All independent endpoints","comparison",[[r["independent_end"]] for r in rows]),
        ("/02 from its own Post","focus",[chosen["from_own_post"]]),
        ("Eight signed residuals","hold",[[r["independent_end"],gallery["fifth"]] for r in rows]),
        ("0°/36° Bellows Post","reference",[gallery["bellows_post"]])],ISO)
    p.note("Table comparator rides the bore","The prepared line crosses the Table top at radius .034641. The .32 bore leaves .285359 to stock. The R59 FOUR cut can continue to its own THREE datum.")
    p.note("Keep the separate terminal","FIVE is the rise measure 3→8. The prepared FIFTH stays fixed in A and B. The selected /02 Post continuation ends 3.702 away.", "status")
    finish(p,"FurnishingSurface.fifth_projection · R59 FOUR and THREE · exact eight carried outputs")

    common_plan = [
        ("Occupied cabinet bars","reference",[edge for box in gallery["cabinet"].values() for edge in box_edges(box)]),
        ("Survey inlet from Wheel","source",[inlet["course"]]),
        ("Ring footprint fixed","source",[closed(ring)]),
        ("EIGHT original Doors","reference",[closed(row["door"]) for row in rows])
    ]
    p = Plate("E06-harbor-plan","Harbor · Groundward plan","Matching source mark in all three views")
    for row in (chosen,other):
        p.drawing(f"A  /  {row['id']} election",common_plan+[
            ("Elected Door ray","comparison",[row["approach"],row["continued"]]),
            ("Addressed Door cut","focus",[[row["door_cut"]["point"]]]),
            ("Near Ring and refusal","hold",[[row["foot"],ring[row["ring_nearest"]]]])],XZ,232)
    p.note("Compare /02 then /01","Door bearing and own Post differ. The Survey, Seat, all eight footprints and independently filed FIFTH remain fixed.")
    finish(p,"Sealed ROOMING ledger · Groundward Gallery · Harbor inlet survey")

    p = Plate("E07-harbor-seat","Harbor · Traversaling Seat","/02 and /01 · same Eye and stock")
    for row in (chosen,other):
        p.drawing(f"A  /  {row['id']} section",[
            ("Seat Pan and back","source",stock_edges),
            ("Elected Post and mark","comparison",[row["post"],[row["door_cut"]["point"]]]),
            ("FORE-oblique comparison","focus",[row["fore"]["line"]]),
            ("Harbor gauge stock interval","hold",[obs["obstruction"]]),
            ("Survey inlet and Eye","reference",[[inlet["point"]],[fixed_eye]])],ZY,238)
    p.note("The middle stock remains","Gauge traverses Seat-back for .066900188. The positive FOUR Regard has its own directed line. Neither switch removes the occupied Pan or back.")
    finish(p,"Same source marks · selected Post planes · Earline Harbor obstruction · fixed settled Seat")

    # A square central projection at the archived Eye. Horizontal and vertical angles use
    # a fixed +/-1 tangent window in both panels, distinct from a recovered camera matrix.
    p = Plate("E08-harbor-view","Harbor · square Eye view","Fixed Eye · /02 and /01 · static Comparisoning")
    for row in (chosen,other):
        p.text(24,p.y,row["id"]+"  /  same square projection","label")
        border = p.y+14
        size = 350
        x0 = 75
        p.rect(x0,border,size,size,"frame")

        def mapping(v):
            x,y,z = v
            return x0+size*(1+x/z)/2,border+size*(1-y/z)/2

        def segment(points,color):
            for first,last in zip(points,points[1:]):
                f,l = sub(first,fixed_eye),sub(last,fixed_eye)
                entering,leaving = 0.,1.
                tests = [(f[2]-.06,l[2]-.06)]
                for index in (0,1):
                    tests.extend((f[2]+sign*f[index],l[2]+sign*l[index]) for sign in (-1,1))
                for a,b in tests:
                    if a<0 and b<0:
                        entering,leaving = 1,0
                        break
                    if a<0:
                        entering = max(entering,a/(a-b))
                    if b<0:
                        leaving = min(leaving,a/(a-b))
                if entering <= leaving:
                    chord = sub(l,f)
                    p.poly([mapping(add(f,mul(chord,t))) for t in (entering,leaving)],color,1.5)

        def render(point,color):
            vector = sub(point,fixed_eye)
            x,y,z = vector
            if z>.06 and max(abs(x/z),abs(y/z))<=1:
                p.poly([mapping(vector)],color)

        for stock in (gallery["body_stock"]["cb:seat"],gallery["body_stock"]["cb:seat-back"]):
            for edge in box_edges(stock):
                segment(edge,"#a6a99c")
        segment(inlet["course"],"#176357")
        segment(closed(row["door"]),"#674480")
        for candidate in rows:
            render(candidate["door_cut"]["point"],"#67645c")
        render(inlet["point"],"#176357")
        render(row["door_cut"]["point"],"#674480")
        p.y = border+size+27
        available = "The elected center lies inside this square." if row["id"]=="ROOMING/02" else "The elected center is beyond the right edge in this square."
        p.note("Green: inlet · purple: elected Door", available+" Grey marks and Seat stock share the same fixed Eye and ±1 tangent bounds.")
    p.drawing("Native FOUR  /  separate frame",[
        ("Finite FOUR face","source",[closed(h["four"]["face"])]),
        ("Received center","comparison",[[obs["r59_cut"]["point"]]]),
        ("Outside control","hold",[[h["four"]["off_face"]["point"]]])],tuple(h["four"]["basis"][:2]),188)
    p.note("Actual available Regard","The surveyed inlet and native FOUR read separately. The latter takes the R59 ray at t=1. The gauge still crosses occupied back stock.", "status")
    finish(p,"Static seated Eye projection · surveyed inlet · exact R59 positive and exterior FOUR operands")

    p = Plate("F09-diameter-return","Circle diameter · reciprocal Return","VIEW B first · distinct Seat and sacral lines")
    marks=data["chart"]
    d = diameter_data
    lines=[d["source"],d["shift_TWO"],d["shift_sacral"]]
    p.drawing("VIEW B  /  signed section first",[
        ("Monitor Diameter FOUR","source",[d["chart_B_first"]]),
        ("Shift TWO to Seat and Axle","comparison",[chart(lines[1],marks)["B"]]),
        ("Shift 2.175 to sacral","focus",[chart(lines[2],marks)["B"]]),
        ("Reciprocal Collar SIX","reference",[d["native_collar"]["B"]])],(Y,mul(Z,-1)))
    p.drawing("VIEW A  /  independently read",[
        ("Original K Diameter","source",[lines[0]]),
        ("TWO and 2.175","comparison",lines[1:]),
        ("Original P and G","hold",[[d["P"],d["G"]]]),
        ("Independent W and C","focus",[[d["W"]],[d["C"]]])],ZY,234)
    p.note("Two exact inverse shifts","TWO reaches the Seat and G line. 2.175 reaches P and a Groundward point .175 behind G. Neither proves the diameter is elected by the Bearing.")
    p.note("Keep one marked HALF","Native −Z then +X seated HALFs and Groundward +Z HALFs retain their own origins. Return needs the same material mark and receipt.", "status")
    finish(p,"CR-168 View B · measured P, G and K · native reverse Collar · separate W hinge")

    p = Plate("H05-courses-return","Joined source · first breaks","One ROOMING elected · same COB and FIFTH")
    p.drawing("A  /  toward the elected rise",[
        ("Same Ring, eight rises","source",rises),
        ("Inherited /02 approach","comparison",[chosen["approach"],chosen["continued"]]),
        ("Door cut carried into Post","focus",[chosen["joined"][2:],[a02_mark]]),
        ("Independent post endpoint","hold",[chosen["from_own_post"],[chosen["independent_end"],gallery["fifth"]]]),
        ("Fixed prepared FIFTH","reference",[gallery["structural_route"]])],ISO)
    p.drawing("A  /  finite control and Return",[
        ("Harbor FOUR face","source",[closed(h["four"]["face"])]),
        ("Actual cut into next line","comparison",[obs["r59_joined"]]),
        ("Seat-back refusal","hold",[obs["obstruction"]]),
        ("Original /01 mark","focus",[[a01_mark]])],ISO,215)
    p.note("What joins and what returns","The prepared Pocketing→Door→Post reads 9.47. Its outgoing direction is tangent at the Door. The FOUR cut starts the next R59 leg.")
    p.note("What needs a mounted receiver","The Post and Ring bases differ. The carried endpoints miss the prepared FIFTH. Keep eight standing references and the fixed earlier Standing through Regard.", "status")
    finish(p,"CR-164 source openings · exact CR-167 structural FIFTH and Harbor · signed inspection only")


def write_rows(rows, filename):
    with filename.open("w",newline="") as stream:
        writer=csv.writer(stream,lineterminator="\n")
        writer.writerow(["rooming","bearing_degrees","door_t","door_margin","joined_reference",
                         "nearest_ring","one_to_one_trial","ring_angular_error_degrees","ring_gap",
                         "table_rim_margin","endpoint_A","endpoint_minus_FIFTH_A","residual_length",
                         "alternative_residual_A","fore_first_obstruction","fore_from_plus_Z_first_obstruction","first_receiver_refusal",
                         "joined_developed","door_outgoing_incidence","joined_return_A","return_A"])
        coord = lambda p: " ".join(f"{value:.9f}" for value in p)
        for row in rows:
            writer.writerow([
                row["id"], f"{row['yaw']:.9f}", f"{row['door_cut']['t']:.9f}", f"{row['door_cut']['margin']:.9f}",
                "ordered Door lower edge to threshold foot and Post; Door ray requires extension",
                row["ring_nearest"],row["ring_bijection"],f"{row['ring_azimuth_error']:.9f}",
                f"{row['ring_gap']:.9f}",f"{row['table_skin']['rim_margin']:.9f}",
                coord(row["independent_end"]),coord(row["residual"]),f"{row['residual_length']:.9f}",
                coord(row["oriented_residual"]),
                row["fore"]["stock_hits"][0]["stock"] if row["fore"]["stock_hits"] else "clear in scoped stock",
                row["fore"]["absolute"]["hits"][0]["stock"] if row["fore"]["absolute"]["hits"] else "clear in scoped stock",
                "native Door outgoing tangent; supported turn unfiled; Post and Ring bases differ",
                f"{row['developed']:.9f}",f"{row['door_outgoing_incidence']:.9f}",
                " | ".join(map(coord,row["joined_return"])),
                " | ".join(map(coord,row["return_path"]))
            ])


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("native",type=Path,help="Source JSON emitted by cr169-native.exs")
    args = parser.parse_args()
    data = gather(json.loads(args.native.read_text()))
    (HERE/"cr169-evidence.json").write_text(
        json.dumps(data,ensure_ascii=False,sort_keys=True,separators=(",",":"))+"\n"
    )
    write_rows(data["gallery"]["rows"],HERE/"cr169-roomings.csv")
    draw(data,read("measurements.json"))
