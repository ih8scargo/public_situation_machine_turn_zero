"""CR-170 read-only replay of ordered cages, Toe comparisons and detached flap sweeps."""
import argparse
import csv
from fractions import Fraction
import json
from math import acos, asin, atan2, degrees, dist, hypot, pi, sqrt
from pathlib import Path
import sys

sys.dont_write_bytecode = True
from cr169 import HERE, EPS, bounds, read, stock_clip
from plate import ISO, X, Y, Z, Plate, add, box_edges, cross, dot, from_git, mul, sub
from squares import XY, XZ, ZY, chart, closed, plane_cut, reciprocal_window, turn, unit

BASE = "6756ac92572909c7a108414c244a596a6614e961"
SCISSORS = "09eb504195cf6d52cc755013af15b5ab71283b4a"
HALL = "docs/engineering/hardening-appliance-hallway/bill-xxii-janusite-atlas/"
WITNESS = HALL+"reciprocal-workshop/scissors-gauge-bar-witness.json"
GEOMETRY = ("H06-ordered-inscription","A17-two-zeroes","B09-two-eye-frames",
            "D04-one-flap","C06-tail-rodding")


def local(point, origin, axes):
    return [dot(sub(point,origin),axis) for axis in axes]


def world(components, origin, axes):
    return add(origin,[sum(values) for values in zip(*(mul(axis,s) for axis,s in zip(axes,components)))])


def chain(points):
    return sum(dist(a,b) for a,b in zip(points,points[1:]))


def letters(native):
    rows = native["cages"]
    assert "".join(row["letter"] for row in rows) == "THEPUBLICSITUATIONMACHINE"
    assert all(a["interval"][1] == b["interval"][0] for a,b in zip(rows,rows[1:]))
    assert native["law"]["extent_correspondence"]["ordered_signed_measure"] is None
    assert native["integrated"][0] == "error"
    middle = rows[12]["native"]
    origin = middle["centerline"][len(middle["centerline"])//2]
    axes = middle["glyph"]["basis"]
    assert dot(cross(*axes[:2]),axes[2]) > 1-EPS
    placement = []
    for label,cage in zip(("first","second"),(rows[10],rows[15])):
        own = cage["native"]
        for office,key,section in (("Leading","leadingToe","from"),("Trailing","trailingToe","toward")):
            p = own[key]
            u = local(p,origin,axes)
            assert dist(p,world(u,origin,axes)) < EPS
            source_basis = own[section]["basis"]
            # A change of coordinates carries vectors without a point translation.
            u_axes = [[dot(vector,axis) for axis in axes] for vector in source_basis]
            local_end = local(p,own[section]["origin"],source_basis)
            assert dist(local_end,[0,0,.5]) < EPS
            placement.append(dict(identity=label+" ZERO / "+office, proposed_glyph="0",
                                  proxy=cage["id"], source_glyph=cage["letter"], office=office,
                                  address=own[section]["address"], source_point=p, frame=source_basis,
                                  source_section_origin=own[section]["origin"], source_offset=local_end,
                                  U=u, U_frame=u_axes, U_residual=dist(origin,p),
                                  returned=world(u,origin,axes), framed=chart([p],native["chart"]),
                                  mounted_attachment=None))
    inner = [placement[i]["source_point"] for i in (1,2)]
    delta = sub(*inner[::-1])
    assert dist(*inner) > EPS
    means = []
    for offset in (.5,0.):
        addresses = [(ordinal-1+offset)/25 for ordinal in (11,16)]
        means.append(sum(addresses)/2)
    assert max(abs(a-b) for a,b in zip(means,(.52,.50))) < EPS
    u14 = rows[13]["native"]
    assert dist(u14["leadingToe"],middle["trailingToe"]) < EPS
    reverse = list(reversed(inner))
    assert dist(mul(delta,-1),sub(*reverse[::-1])) < EPS
    # An explicitly assigned join at U keeps two offices. Offset controls
    # have zero pair separation but a nonzero residual from the appointed U.
    shifted = add(origin,mul(axes[2],.20))
    length_sq = dot(delta,delta)
    chord_t = max(0.,min(1.,dot(sub(origin,inner[0]),delta)/length_sq))
    closest = add(inner[0],mul(delta,chord_t))
    arc_length = []
    for first,last in ((0,3),(3,9),(9,18),(18,25)):
        samples = [row["native"]["centerline"] for row in rows[first:last]]
        arc_length.append(sum(chain(section) for section in samples))
    chart_targets = [origin, middle["trailingToe"],u14["leadingToe"]]
    correspondence = [
        dict(bar_boundary=k, normalized=str(Fraction(k,26)), letter_coordinate=str(Fraction(25*k,26)),
             return_bar_coordinate=str(Fraction(25*k,26)*Fraction(26,25))) for k in range(27)
    ]
    return dict(cages=rows, U=dict(center=origin,basis=axes,middle_face=middle["glyph"]["point"],
                                  shared_boundary=middle["trailingToe"], proxies=placement,
                                  delta=delta, delta_U=local(inner[1],inner[0],axes),
                                  separation=dist(*inner), reversed_delta=sub(*reverse[::-1]),
                                  proposed_inner=[origin,origin], proposed_installed=None,
                                  displaced_inner=[shifted,shifted], displaced_gap=dist(origin,shifted),
                                  normalized_midpoints=means, tested_U_marks=chart_targets,
                                  closest_inner_chord=closest, closest_t=chord_t,
                                  closest_U_residual=dist(closest,origin)),
                trial_arc_lengths=arc_length, detached_26_to_25=correspondence,
                catalogue=native["law"]["catalogue"], native_law=native["law"],
                integrated=native["integrated"], relation_trial=native["relation_trial"])


def authored():
    archive = from_git(SCISSORS,WITNESS)
    first,last = archive["authored_turns"]
    a,b = last["caging"]["A"],last["caging"]["B"]
    m = last["marks"]
    assert [row["mark"] for row in m[23:]] == ["e"," ","I","I"]
    pairs = [{"trailing":x["identity"],"leading":y["identity"]} for x,y in zip(m,m[1:])]
    assert a["adjacency"] == pairs and len(pairs) == 26
    assert b["count"] == a["count"] and b["road"] == a["road"] and b["turn"] == a["turn"]
    assert a["mounted_stitches"] is None and b["mounted_stitches"] is None
    assert first["binding"]["file"] == last["binding"]["file"]
    assert last["binding"]["predecessor"] == first["binding"]["turn"]
    assert last["binding"]["term"] != first["binding"]["term"]
    tail = last["carried_geometry"]["headTail"]
    assert a["tail_of_string"] == tail["tail"]["point"]
    return dict(turn1=first["binding"],turn2=last["binding"],marks=m,previous_marks=first["marks"],
                adjacency=pairs,last_boundaries=a["boundaries"],head=tail["head"],tail=tail["tail"],
                receipts=[first["signed_event"],last["signed_event"]], space_physical_head=None,
                source_deformation=last["event"]["deformation"], bar=archive["bar"],
                chart_B_tail=b["tail_of_string"], mounted_stitches=a["mounted_stitches"])


def optical(data, native):
    center = data["U"]["center"]
    perch = native["perch"]
    eye = native["things"]["eye"]["point"]
    head = native["things"]["human"]["paths"][2][-1]
    both = from_git(BASE,HALL+"four-points-cr165-xxv.json")
    independent = [both["chart_card_eye_references"][side] for side in ("A","B")]
    origins = both["trial_origins"]
    target = add(eye,mul(Z,2))
    if isinstance(origins,dict):
        origins = origins["A"]
    origins = origins[:2]
    directions = [unit(sub(target,p)) for p in origins]
    assert all(dist(add(p,mul(v,dist(p,target))),target) < EPS for p,v in zip(origins,directions))
    swap = [plane_cut(p,add(p,mul(v,3)),target,Z) for p,v in zip(origins,directions[::-1])]
    assert dist(swap[0]["point"],swap[1]["point"]) > EPS
    u = data["U"]
    # A pinhole aligned on the native U normal supplies identical flat marks
    # at two depths. The geometric source frame and the Eye are separate.
    observer = add(center,mul(u["basis"][2],-2))
    depths = [center,add(center,mul(u["basis"][2],.20))]
    image = [plane_cut(observer,p,center,u["basis"][2]) for p in depths]
    assert dist(image[0]["point"],image[1]["point"]) < EPS
    return dict(seated_eye=eye, perched=perch, forehead_reference=head,
                forehead_offset=sub(head,eye), separate_card_eyes=independent,
                trial_two_eye_origins=origins, trial_target=target,
                trial_axes=directions, swapped_cuts=swap, common_axis=native["things"]["eye"]["bearing"],
                U_observer=observer, equal_image_depth_control=depths, equal_image=image,
                matched_near_far_eye_pair=None)


def panel(parts, fraction):
    a,b,c,d = parts
    return [add(a,mul(sub(b,a),fraction[0])),add(a,mul(sub(b,a),fraction[1])),
            add(d,mul(sub(c,d),fraction[1])),add(d,mul(sub(c,d),fraction[0]))]


def sweep(part, center, degrees_signed, stock):
    """Exact candidate angular boundaries for a thin rectangular face.

    With the X-parallel hinge fixed, any change in slice incidence occurs
    through a rectangle corner or an intersection with the radius boundary.
    These events partition the whole rotation, including interior contact.
    """
    pivot = [sum(x)/2 for x in zip(*part[2:])]
    tip = [sum(x)/2 for x in zip(*part[:2])]
    span = dist(pivot,tip)
    initial = atan2(tip[2]-center[2],tip[1]-center[1])
    x_low,x_high = sorted(v[0] for v in part[:2])
    report = []
    for name,box in stock.items():
        low,high = box
        x = max(x_low,low[0])
        if x > min(x_high,high[0])+EPS:
            continue
        y0,y1 = low[1]-center[1],high[1]-center[1]
        z0,z1 = low[2]-center[2],high[2]-center[2]
        events = [0.,1.]
        angles = [atan2(z,y) for z in (z0,z1) for y in (y0,y1)]
        for y in (y0,y1):
            if abs(y) <= span:
                angle = acos(y/span)
                angles.extend((angle,-angle))
        for z in (z0,z1):
            if abs(z) <= span:
                angle = asin(z/span)
                angles.extend((angle,pi-angle))
        for angle in angles:
            for wrap in (-360,0,360):
                fraction = (degrees(angle-initial)+wrap)/degrees_signed
                if 0 < fraction < 1:
                    events.append(fraction)
        events = sorted(set(events))

        def cut(fraction,pad=0):
            start = [x,center[1],center[2]]
            end = turn([x,tip[1],tip[2]],start,X,degrees_signed*fraction)
            return stock_clip([start,end],box,pad)

        # A narrow floating-point discrepancy at a boundary is recovered
        # by testing each open partition and preserving the boundary value.
        first = next((event for i,event in enumerate(events)
                      if cut(event) is not None or
                      (i+1 < len(events) and cut((event+events[i+1])/2) is not None)),None)
        if first is not None:
            crossing = cut(first)
            report.append(dict(stock=name,fraction=first,degrees=degrees_signed*first,
                               exact_boundary_cut=crossing,
                               precision_witness=None if crossing else cut(first,EPS)))
    return sorted(report,key=lambda x:(x["fraction"],x["stock"]))


def fold(native, optics, old):
    filed = native["apron"]
    shape,start = filed["folded"],filed["hinge"]
    source_ray,target_ray = sub(shape[0],start),sub(filed["down"][0],start)
    angle = degrees(atan2(dot(cross(source_ray,target_ray),X),dot(source_ray,target_ray)))
    assert abs(abs(angle)-filed["degrees"]) < EPS
    moved = [turn(p,start,X,angle) for p in shape]
    assert max(dist(a,b) for a,b in zip(moved,filed["down"])) < EPS
    assert filed["physicalMount"] is None
    body = old["gallery"]["body_stock"]
    cabinetry = old["gallery"]["cabinet"]
    posts = {row["id"]+" fixed Post centerline": bounds(row["post"]) for row in old["rows"]}
    stock = {**body,**cabinetry,**posts}
    parts = [panel(shape,span) for span in ((0,.5),(.5,1))]
    side_moving = []
    marks = native["chart"]
    for i,label in enumerate(("lower-X side","higher-X side")):
        moving = parts[i]
        fixed = parts[1-i]
        end = [turn(p,start,X,angle) for p in moving]
        mid = [turn(p,start,X,angle/2) for p in moving]
        inverse = [turn(p,start,X,-angle) for p in end]
        assert max(dist(a,b) for a,b in zip(moving,inverse)) < EPS
        assert max(dist(a,b) for a,b in zip(moving[2:],end[2:])) < EPS
        displaced = add(start,mul(Z,.20))
        wrong = [turn(p,displaced,X,angle) for p in moving]
        assert max(dist(a,b) for a,b in zip(moving[2:],wrong[2:])) > .1
        side_moving.append(dict(side_offered=label,election=None,chosen_for_detached_trial=label,
                                carried=None,at_rest=moving,stationary=fixed,middle=mid,end=end,
                                inverse=inverse,reciprocal=chart(end,marks),
                                swept_stock=sweep(moving,start,angle,stock),
                                reverse_stock=sweep(end,start,-angle,stock),
                                displaced_hinge_trial=wrong,
                                displaced_hinge_error=max(dist(a,b) for a,b in zip(moving[2:],wrong[2:]))))
    g = old["groundward"]
    world_ref = read("head-tail-evidence.json")
    one = world_ref["one"]
    g_p = one["ground"]
    # The World ZERO for this control is the forward ONE of the native order.
    zero = one["angles"]["0"]["carried"]
    seat = one["seat"]
    given = turn(zero,g_p,X,-90)
    wrong = turn(zero,g_p,X,90)
    assert dist(given,seat)<EPS and abs(dist(wrong,seat)-2)<EPS
    assert all(not any("fixed Post" in hit["stock"] for hit in trial["swept_stock"]) for trial in side_moving)
    return dict(filing=filed,canopy=native["canopy"],signed_angle=angle,stock=stock,parts=parts,withheld=dict(offered=["lower-X side","higher-X side"],
                election=None,carried=None,pose=parts),trials=side_moving,
                fixed_eye=optics["seated_eye"],fixed_ground=g["x"],purchase=old["gallery"]["fifth"],
                axle=dict(zero=zero,ground=g_p,seat=seat,negative=given,returned=turn(given,g_p,X,90),
                          opposite=wrong,miss=dist(wrong,seat)),installed_wedge=None,U_to_hinge=None)


def reliable_wedge(native, fold_data, civic):
    source = native["wedge"]
    pivot,far = source["seam"]
    assert dist(unit(sub(far,pivot)),X) < EPS
    courses = []
    for moving,fixed,angle in (("here","monitor",-90),("monitor","here",90)):
        own = source[moving]
        other = source[fixed]
        end = [turn(p,pivot,X,angle) for p in own]
        back = [turn(p,pivot,X,-angle) for p in end]
        assert max(min(dist(p,q) for q in other) for p in end) < EPS
        assert max(dist(p,q) for p,q in zip(own,back)) < EPS
        tips = sorted(own,key=lambda q:q[0])
        moving_tips = [p for p in tips if hypot(p[1]-pivot[1],p[2]-pivot[2]) > EPS]
        sweep_part = [*moving_tips,far,pivot]
        contacts = sweep(sweep_part,pivot,angle,fold_data["stock"])
        assert contacts
        courses.append(dict(moving=moving, fixed=fixed, angle=angle, start=own,end=end,inverse=back,
                            B=chart(end,native["chart"]),contacts=contacts,
                            reverse_contacts=sweep([turn(p,pivot,X,angle) for p in sweep_part],
                                                   pivot,-angle,fold_data["stock"])))
    u = civic["U"]["center"]
    hinge_residual = hypot(u[1]-pivot[1],u[2]-pivot[2])
    displaced = add(pivot,mul(Y,.25))
    wrong = [turn(p,displaced,X,-90) for p in source["here"]]
    return dict(native=source, trials=courses, U_to_axis=hinge_residual, displaced=wrong,
                displaced_error=max(dist(p,q) for p,q in zip(wrong,courses[0]["end"])))


def rodding(authored_read,native,prior):
    tail = authored_read["tail"]
    t = [tail["from"],tail["point"]]
    assert dist(unit(sub(*t[::-1])),tail["direction"]) < EPS
    read_b = chart(t,native["chart"])
    assert dist(read_b["B"][-1],authored_read["chart_B_tail"]) < EPS
    rows = []
    for row in prior["rows"]:
        foot,three,eight = row["post"]
        level = [foot[0],t[-1][1],foot[2]]
        # Compare the unchanged carried direction at the existing height.
        # Test incidence at both planes through the vertical Post.
        tests = [plane_cut(*t,level,axis) for axis in (X,Z)]
        through_door = reciprocal_window(t[-1],add(t[-1],tail["direction"]),row["door"])
        matched = through_door is not None and through_door["inside"] and through_door["t"] > 0
        lifted = [through_door["point"][0],three[1],through_door["point"][2]] if matched else None
        rows.append(dict(door=row["id"],post=row["post"],level=level,
                         tail_to_post_level=sub(level,t[-1]),level_gap=dist(level,t[-1]),
                         planes=tests,door_cut=through_door,finite_forward_cut=matched,
                         cut_to_three=lifted,cut_to_post_gap=dist(lifted,three) if lifted else None,
                         nearest_station=row["nearest"],
                         ring_gap=row["nearest_gap"],five_gap=row["five_gap"],
                         post_path=row["course"],post_inverse=row["reverse"],mounted_rodding=None))
    admitted = [row for row in rows if row["finite_forward_cut"]]
    assert len(admitted)==1 and admitted[0]["door"]=="ROOMING/01"
    assert abs(admitted[0]["cut_to_post_gap"]-.280509161)<5e-9
    return dict(tail=t,reverse=t[::-1],signed_chart=read_b,posts=rows,
                extrapolated_door=admitted[0],straight_SIX=[[3,0,-3],[3,6,-3]],
                tail_gap_to_center_SIX=hypot(t[-1][0]-3,t[-1][2]+3),
                head=authored_read["head"]["projected"],
                PINNING=prior["history"]["retained_registration"]["pin"],
                prior_next_terminal=prior["history"]["retained_registration"]["previous"]["tail"],
                corridor=prior["groundward"],bodily=native["zeros"],historic_circles=read("head-tail-evidence.json")["circle"],
                signature=dict(file=authored_read["turn2"]["file"], pocket=authored_read["turn2"]["pocket"],
                               term=authored_read["turn2"]["term"], predecessor=authored_read["turn2"]["predecessor"]),
                registered_folder_bridge=None)


def draw(out,d):
    glyphs,u = d["letters"]["cages"],d["letters"]["U"]
    a,o,f,r = (d[k] for k in ("authored","optical","fold","rodding"))
    words = []
    for word,style in (("THE","source"),("PUBLIC","comparison"),("SITUATION","focus"),("MACHINE","hold")):
        words.append((word,style,[row["native"]["centerline"] for row in glyphs if row["word"].upper()==word]))
    assert all(g[2] for g in words)
    origins = [row["native"]["glyph"]["point"] for row in glyphs if row["index"] in (3,8,13,18,23)]
    p = Plate(GEOMETRY[0],"The ordered 25 through U13","Native civic trial embedding · five FROMs and distinct authored order")
    p.drawing("A · ordered material centerlines",words+[("Five FROMs","reference",[[pt] for pt in origins])],ISO,280)
    p.drawing("A · four arcs and the N18 twist boundary",words+[("N18 → M19 at .72","reference",[[glyphs[17]["native"]["toward"]["origin"]]])],ZY,224)
    p.note("THE 1–3 · PUBLIC 4–9","XT TOWARD XT, then XT TOWARD YT through SITUATION 10–18. N18 furnishes the twist purchase. MACHINE 19–25 returns YT TOWARD YT. Signed mounted twist and 26→25 measure stay open.")
    p.note("Signed 26 → 25 address trial","At normalized center, Bar boundary 13 corresponds to Letter coordinate 12.5. The inverse multiplies by 26/25. This arithmetic supplies no installed measure, and the original native Bar stays independently signed.")
    p.note("A distinct authored register","TURN 1 ends at address 24. TURN 2 ends e24, SPACE25, I26, I27. The last paired attachment offices are Trailing 26 and Leading 27. No ZERO glyph is added to either source.")
    p.finish(out,"InscriptionResolution and Projectioning Law · 25-letter civic reference · separate authored 24/27 history")

    p = Plate(GEOMETRY[1],"Two numeral ZEROES, four Toes","Proposal at AT REST · native I11 and I16 supply test points only")
    markers = [(t["identity"].replace(" ZERO / "," "), "source" if i in (0,3) else "hold", [ [t["U"]] ])
               for i,t in enumerate(u["proxies"])]
    p.text(24,p.y,"AT REST · topology only","label")
    p.y += 15
    p.rect(24,p.y,452,125,"frame")
    p.text(116,p.y+50,"0","h")
    p.text(365,p.y+50,"0","h")
    p.poly([(80,p.y+74),(250,p.y+74)],"#176357")
    p.poly([(250,p.y+74),(420,p.y+74)],"#235880")
    for x,color in ((80,"#176357"),(250,"#674480"),(420,"#235880")):
        p.poly([(x,p.y+74)],color)
    p.text(40,p.y+103,"Leading 0₁","small")
    p.text(163,p.y+103,"Trailing 0₁ / Leading 0₂","small")
    p.text(368,p.y+103,"Trailing 0₂","small")
    p.y += 153
    p.drawing("Native U frame · tangent and transverse",markers+
              [("U13 center (0,0,0)","focus",[[[0,0,0]]]),
               ("Tested inner Toe gap","hold",[[u["proxies"][1]["U"],u["proxies"][2]["U"]]])],XY,266)
    p.note("The appointed order","First 0 Leading · First 0 Trailing · Second 0 Leading · Second 0 Trailing. The two inner offices are appointed through U13. Four distinct identities could occupy three localities with a common fitted inner stitch.")
    p.drawing("Center and off-center controls",[
              ("Four civic proxy Toes","source",[[t["U"]] for t in u["proxies"]]),
              ("Appointed common point","focus",[[[0,0,0]]]),
              ("Coincident away from U","hold",[[[0,0,.20]]])],ZY,228)
    p.note("Test the actual source alternatives","I centers .42 and .62 straddle .52. Their starts .40 and .60 straddle .50. The native civic facing points used for both tests keep their own coordinates. Inner Toe order reverses with a negated gap.")
    p.finish(out,"civic-registration.json · I11, U13, A14 and I16 native sections · exact local frame and inverse")

    p = Plate(GEOMETRY[2],"Two EYES, one source test","Near and far reference offices · installed paired registration open")
    p.drawing("Seated Eye and detached two-ray control",[
        ("Filed Eye and native axis","source",[[o["seated_eye"],add(o["seated_eye"],mul(o["common_axis"],2))]]),
        ("Two trial origins","comparison",[[t,o["trial_target"]] for t in o["trial_two_eye_origins"]]),
        ("Head reference","focus",[[o["forehead_reference"]]]),
        ("Exchanged bearings","hold",[[t,v["point"]] for t,v in zip(o["trial_two_eye_origins"],o["swapped_cuts"])])],
        XZ,245)
    p.drawing("Same screen coordinate, unequal depth",[
        ("Native U center and plane","focus",[[u["center"]]]),
        ("Same optical line","source",[[o["U_observer"],o["equal_image_depth_control"][-1]]]),
        ("Depth difference .20","hold",[o["equal_image_depth_control"]])],ISO,215)
    p.note("Separate fixed references","The native bodily Eye stands at (3,1.63,−3). The Head datum, two historical Card Eyes, two PRETEND same-body origins, Perch pupil and Light retain their own offices. I26 and I27 still lack a same-occurrence eye registration.")
    p.finish(out,"Card Motor · NinthPerch · CR-165 independent trial eyes · north and south hand withheld")

    p = Plate(GEOMETRY[3],"One offered flap at a time","Folded source stock · detached signed sweep, no Human election")
    for title, groups in [
        ("AT REST · neither carried",[("Two offered halves","source",list(map(closed,f["parts"])))]),
        *[(trial["side_offered"]+" · one trial",
           [("Held other half","source",[closed(trial["stationary"])]),
            ("Starting and intermediate","reference",[closed(trial["at_rest"]),closed(trial["middle"])]),
            ("Carried end in trial","comparison",[closed(trial["end"])]),
            ("Displaced-axis control","hold",[closed(trial["displaced_hinge_trial"])])]) for trial in f["trials"]]
    ]:
        p.drawing(title,groups+[("Filed hinge","focus",[[f["filing"]["hinge"],f["filing"]["toward"]]])],ISO,228)
    for trial in f["trials"]:
        contacts = trial["swept_stock"]
        note = ("The Pan and one under-Pan mount are in contact at the start."
                if contacts and abs(contacts[0]["fraction"]) < EPS else
                "The bounded sheet sweep has no starting contact in the compared boxes.")
        p.note(trial["side_offered"].capitalize(),note+" Reverse the same signed sweep. The other half and the original Eye, Post and purchases stay fixed.")
    for trial in f["reliable"]["trials"]:
        p.drawing("Native W seam · "+trial["moving"].upper()+" only",[
            ("Same withheld W seam","focus",[f["reliable"]["native"]["seam"]]),
            ("Moving original","source",[closed(trial["start"])]),
            ("Geometric end past refusal","hold",[closed(trial["end"])])],ISO,205)
        first = trial["contacts"][0]
        p.note("First ideal-face contact",f'{first["stock"]} at {abs(first["degrees"]):.6f}° of travel. The reverse restores this side before the other trial.')
    p.note("Separate Axle control","−90° about +X through G returns World ZERO to Seat ONE in the detached fit. Its inverse restores ZERO. The opposing signed endpoint misses Seat by 2.00.")
    p.finish(out,"Eighteenth filing /folding split at X=3 · candidate face collision only · native fit and side appointment open")

    p = Plate(GEOMETRY[4],"Tail PINNING and fixed Roddings","One filed Tail · two independent nearest-station comparisons")
    for title,plane in (("A · Groundward plan",XZ),("A · Traversaling Seat",ZY)):
        p.drawing(title,[
            ("All eight fixed Posts","reference",[row["post"] for row in r["posts"]]),
            ("Filed Tail and reverse","source",[r["tail"]]),
            ("Independent straight SIX","reference",[r["straight_SIX"]]),
            ("Beyond finite Tail to /01","hold",[[r["tail"][-1],r["extrapolated_door"]["door_cut"]["point"],
                                                r["extrapolated_door"]["cut_to_three"]]]),
            ("Tail terminal / PIN read","focus",[[r["tail"][-1]],[r["PINNING"]]]),
            ("Elected comparisons /06 /07","comparison",[r["posts"][5]["post"],r["posts"][6]["post"]]),
            ("Separate structural FIVE","source",[d["prior"]["fifth"]["course"]]),
            ("Distinct borrowed joint gaps","hold",[[r["tail"][-1],row["level"]] for row in r["posts"][5:7]])],
            plane,263)
    body = r["bodily"]["A"]
    p.drawing("Bodily ZERO offices · different source",[
        ("Mouth through sacral to G","source",[body["lower"]["through_sacral"]]),
        ("Upper ZERO / Eye","focus",[[body["upper"]["native_eye"]]]),
        ("45° bodily PRETEND","comparison",[body["upper"]["pretend"]["reference"]]),
        ("Original Ground disk","reference",[r["historic_circles"]["ground"]["rim"]])],ZY,221)
    p.note("Keep the support gap","The previous authored Tail becomes the next PIN in the historical fixture. The folded face gives no surveyed join from the ZERO pair to this Tail or from that Tail to a Post. NEAREST station 02 supplies no election.")
    p.finish(out,"Signed authored Tail and predecessor · CR-169 eight Roddings · separate two-ZERO bodily reference")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("native",type=Path)
    parser.add_argument("--out",type=Path,default=HERE)
    args = parser.parse_args()
    args.out.mkdir(parents=True,exist_ok=True)
    native = json.loads(args.native.read_text())
    d = dict(letters=letters(native),authored=authored(),prior=read("cr169-footing.json"))
    d["optical"] = optical(d["letters"],native)
    d["fold"] = fold(native,d["optical"],d["prior"])
    d["fold"]["reliable"] = reliable_wedge(native,d["fold"],d["letters"])
    d["rodding"] = rodding(d["authored"],native,d["prior"])
    draw(args.out,d)
    prior = d.pop("prior")
    d["prior_scope"] = dict(election=prior["election"],fifth=prior["fifth"],blocked_length=prior["optical"]["blocked_length"])
    d["seal"] = native["seal"]
    d["turn"] = native["turn"]
    (args.out/"cr170.json").write_text(json.dumps(d,indent=2,sort_keys=True)+"\n")
    with (args.out/"cr170-addresses.csv").open("w",newline="") as stream:
        writer = csv.writer(stream,lineterminator="\n")
        writer.writerow(("ordinal","glyph","word","interval","leading_A","trailing_A","center_A"))
        for row in d["letters"]["cages"]:
            c = row["native"]
            packed = (row["interval"],c["leadingToe"],c["trailingToe"],c["centerline"][len(c["centerline"])//2])
            writer.writerow([row["index"],row["letter"],row["word"],*(json.dumps(v,separators=(",",":")) for v in packed)])


if __name__ == "__main__":
    main()
