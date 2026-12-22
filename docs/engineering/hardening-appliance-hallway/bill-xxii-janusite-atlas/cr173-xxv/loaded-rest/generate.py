"""Signed static Round ONE Loaded at Rest plates from immutable source records."""
from hashlib import sha256
from html import escape
from math import dist
from pathlib import Path
import json
import runpy
import subprocess

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[5]
ROLE = HERE.parent.parent.relative_to(ROOT).as_posix()
ATLAS = "docs/architecture/inspectioning/one-working-machine/round-one/"
BASE = "088ed5ffd68dfdf939b82cb061ad76ecea2cbce8"
SIX = "43237dabb97f6da76d2fb98ad38ac1458ac1ab15"
SCOOP = "4d0a8df09cc153c7b009fb4ad350e67144bd834f"
NATIVE = "93b55e5f68ff60c9950417eb110e2a65b72e90a0"
GIRAFFE = "c95077cff36dd7f2788ef89ba1037f25008d011e"
TOL = 1e-10
SOURCES = {}

# Use the preceding Round ONE plate typography and signed vector convention.
COMMON = runpy.run_path(str(HERE.parent / "six-five/generate.py"))
add, sub, dot, chart = (COMMON[name] for name in ("add", "sub", "dot", "chart"))
plan, elev, flat, closed = (COMMON[name] for name in ("plan", "elev", "flat", "closed"))
search, point_at = (COMMON[name] for name in ("crossing_search", "point_at"))


def source(ref, path):
    blob = subprocess.check_output(["git", "show", f"{ref}:{path}"], cwd=ROOT)
    SOURCES[f"{ref}:{path}"] = {
        "url": f"https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/{ref}/{path}",
        "sha256": sha256(blob).hexdigest(),
    }
    return blob


def packet(path, ref=BASE):
    return json.loads(source(ref, path))


def b_path(points):
    return [chart(p) for p in points]


def unchart(p):
    x, y, z = p
    return [x-3, .4-z, y-5.02]


def unit(v):
    return [x / dist(v, [0,0,0]) for x in v]


def cross(u,v):
    x,y,z=u
    a,b,c=v
    return [y*c-z*b,z*a-x*c,x*b-y*a]


def max_error(points, others):
    return max(dist(a,b) for a,b in zip(points,others,strict=True))


class Plate(COMMON["Plate"]):
    def save(self, slug):
        header = (f'<svg xmlns="http://www.w3.org/2000/svg" width="360" height="{self.y}" '
                  f'viewBox="0 0 360 {self.y}" role="img" aria-labelledby="title">')
        svg = [header, f'<title id="title">{escape(self.title)}</title>',
               f'<rect width="360" height="{self.y}" fill="#fbfaf3"/>',
               '<g font-family="system-ui,sans-serif">', *self.parts, '</g>', '</svg>']
        (HERE / f"xxv-{self.id}-{slug}.svg").write_text("\n".join(svg)+"\n")


def closest_distance(point, path):
    nearest = []
    for i, (a,b) in enumerate(zip(path,path[1:])):
        d = sub(b,a)
        t = max(0,min(1,dot(sub(point,a),d)/dot(d,d)))
        p = add(a,d,t)
        nearest.append((dist(point,p),i,t,p))
    measure,segment,t,p = min(nearest)
    return dict(distance=measure, local_chord=segment, t=t, point_A=p, point_B=chart(p))


def crossing_controls(prior, previous):
    c=prior["plan"]["civic_tunnel"]["A"]
    l=prior["plan"]["filed_layering_curve"]["A"]
    forward=search(c,l)
    reverse=search(c[::-1],l[::-1])
    assert len(forward)==len(reverse)==6
    places=[]
    for row in previous["crossings"]:
        i,j=row["address"]
        t,s=forward[i,j]
        rt,rs=reverse[len(c)-2-i,len(l)-2-j]
        a,b=point_at(c,i,t),point_at(l,j,s)
        assert dist(flat(a),flat(b))<TOL and abs(a[1]-b[1])>TOL
        assert dist(a,point_at(c[::-1],len(c)-2-i,rt))<TOL
        assert dist(b,point_at(l[::-1],len(l)-2-j,rs))<TOL
        place=next((place for place in places if dist(flat(a),place["plan_A"])<TOL),None)
        if place is None:
            place=dict(plan_A=flat(a), plan_B=plan(chart(a)), cuts=[])
            places.append(place)
        place["cuts"].append(dict(C=i,L=j,civic_height=a[1],layer_height=b[1],gap_A=b[1]-a[1]))
    assert sorted(len(p["cuts"]) for p in places)==[2,4]
    ends=[]
    i=2
    start=flat(c[i])
    d=sub(flat(c[i+1]),start)
    for j in (24,120):
        p=l[j]
        t=dot(sub(flat(p),start),d)/dot(d,d)
        hit=point_at(c,i,t)
        assert 0<t<1 and dist(flat(p),flat(hit))<TOL
        assert (i,j-1) not in forward and (i,j) not in forward
        ends.append(dict(C=i,L_vertex=j,t=t, incident_L=[(j-1,1),(j,0)],
                         reverse_C=len(c)-2-i,reverse_t=1-t,reverse_vertex=len(l)-1-j,
                         pair_A=[hit,p],pair_B=b_path([hit,p]),gap_A=p[1]-hit[1]))
    marked=next(r for r in previous["crossings"] if r["address"]==[0,114])
    distance_to_measured_course=closest_distance(marked["pair_A"][1],l[24:28])
    assert distance_to_measured_course["distance"]>1
    return dict(civic_A=c,layering_A=l,places=places,six=previous["crossings"],
                endpoints=ends,marked_to_24_27=distance_to_measured_course,
                measures=previous["reference_measures"])


def section(ray,corners):
    first,second=ray
    a,b,_,d=corners
    u,v=sub(b,a),sub(d,a)
    n=unit(cross(u,v))
    direction=sub(second,first)
    t=dot(sub(a,first),n)/dot(direction,n)
    point=add(first,direction,t)
    lateral=[dot(sub(point,a),unit(axis)) for axis in (u,v)]
    sides=[dist(axis,[0,0,0]) for axis in (u,v)]
    margin=min(min(x,size-x) for x,size in zip(lateral,sides,strict=True))
    return dict(t=t,point=point,margin=margin,inside=0<=t<=1 and margin>=-TOL)


def scoop_controls(touch,net,marks):
    mon=touch["monitor"]
    present=touch["touch"]["screen_trial"]
    point=mon["center"]["hit"]["point"]
    eye=mon["E"]
    # Extend the existing sightline to the rear plane to recover a finite ordered cut.
    ray=[eye,add(eye,sub(point,eye),1.02)]
    view=section(b_path(ray),b_path(mon["face"]))
    undo=section(b_path(ray)[::-1],b_path(mon["face"]))
    assert abs(view["t"]+undo["t"]-1)<TOL and dist(view["point"],undo["point"])<TOL
    shifted=present["same_screen_other_eye"]["point"]
    source_point=present["fixed"]["point"]
    projection_shift=sub(chart(shifted),chart(source_point))
    assert max_error([projection_shift],[[0,0,-.5]])<TOL
    point_ray=net["COB_standing_directed"]["B"]
    # This is the archived directed TIP comparison. It is separate from neutral native marks.
    cuts=[]
    for station in net["station_records"]:
        rim=station["section"]["B"]
        fwd=section(point_ray,rim)
        rev=section(point_ray[::-1],rim)
        assert abs(fwd["t"]+rev["t"]-1)<TOL
        assert dist(fwd["point"],rev["point"])<TOL
        assert fwd["margin"]<-TOL
        cuts.append(dict(station=station["station"],rim=rim,forward=fwd,reverse=rev))
    assert len(cuts)==4
    return dict(eye_B=chart(eye),monitor_face_B=b_path(mon["face"]),presented_ray_B=b_path(ray),
                sightline=view,sightline_reverse=undo,door_initial_B=b_path([present["eye"],source_point]),
                door_shifted_B=b_path([present["shifted_eye"],shifted]),projected_delta_B=projection_shift,
                scoped_css=mon["display_css"],archived_net_tip_B=point_ray,net_center_B=net["center_path"]["B"],
                net_cuts=cuts,stationary_native_marks=marks,physical_scoop=None,loaded_Gauge_mount=None)


def hold_controls(filed,bar,screen):
    source_ray=screen["presented_ray_B"]
    initial=source_ray[0]
    established=screen["sightline"]["point"]
    vector=sub(established,initial)
    # Prepared correspondence uses the same basis and moves its origin only.
    forwarded_frame=dict(origin_B=established,basis_B=[[1,0,0],[0,1,0],[0,0,1]])
    return_origin=sub(forwarded_frame["origin_B"],vector)
    assert dist(initial,return_origin)<TOL
    holds=[]
    for group in filed["motion"]["locks"]:
        held=group["held"]
        neutral=group["restored"]
        other=group["independent"]
        assert len(group["states"])==9
        results=[]
        coefficient_rows=set()
        for pose in group["states"]:
            assert pose[held]==0
            coefficient_rows.add(tuple(pose[axis] for axis in other))
            inverse={axis:-delta for axis,delta in pose.items()}
            restored={axis:pose[axis]+inverse[axis] for axis in pose}
            assert restored==neutral
            results.append(dict(pose=pose,inverse=inverse,restored=restored))
        assert coefficient_rows=={(p,q) for p in (-1,0,1) for q in (-1,0,1)}
        holds.append(dict(held=held,free=other,states=results,physical_lock=None))
    courses={}
    for key,start in (("push",bar["start"]["B"][::-1]),("pull",bar["start"]["B"])):
        restored=bar[key+"_exact_inverse"]["B"]
        assert max_error(restored,start)<TOL
        courses[key]=dict(held_B=chart(bar[key+"_fixed"]),path_B=bar[key+"_compared"]["B"],
                          restored_B=restored,return_order_B=start,error=max_error(restored,start))
    return dict(prepared_origin_B=initial,prior_pointer_B=established,detached_wrist_frame=forwarded_frame,
                signed_origin_step_B=vector,reverse_step_B=[-c for c in vector],restored_origin_B=return_origin,
                actual_wrist_fit=None,three_hold_comparisons=holds,bar_courses=courses,
                differing_fixed_ends=bar["distinct_phase_max"])


def cage_controls(native,stage):
    cages=native["ordinary"]
    assert len({*native["letter_ids"]})==25 and len(cages)==3
    frames=[]
    for cage in cages:
        section_cage=cage["native"]
        recovered=[unchart(chart(p)) for p in section_cage["faces"][0]]
        assert max_error(recovered,section_cage["faces"][0])<TOL
        assert len({tuple(p) for p in recovered})==4
        frames.append(dict(id=cage["id"], interval=cage["interval"],native=section_cage,
                           projected=cage["projection"],rim_inverse_error=max_error(recovered,section_cage["faces"][0])))
    adjacent=[]
    for a,b in zip(cages,cages[1:]):
        first=a["native"]["toward"]["origin"]
        second=b["native"]["from"]["origin"]
        assert a["interval"][1]==b["interval"][0] and dist(first,second)<TOL
        adjacent.append(dict(prior=a["id"],next=b["id"],shared_endpoint_B=chart(first),
                             gap=dist(first,second),material_transfer=None))
    return dict(identities=native["letter_ids"],frames=frames,adjacency=adjacent,
                producer_revision=native["source_revision"],source_antecedent=native["source_antecedent"],
                observed_term=native["term"],observed_turn=native["turn"],actual_character_reservation=None,
                measured_cage_to_globular=None,slate=stage["crossing"]["tab_comparators"]["slate"])


def cloth_controls(filed,stage,prior):
    cloth_A=filed["enclosure"]["cloth"]["A"]
    cloth_B=b_path(cloth_A)
    u,v=sub(cloth_B[1],cloth_B[0]),sub(cloth_B[3],cloth_B[0])
    normal=unit(cross(u,v))
    origin=add(add(cloth_B[0],u,.5),v,.5)
    assert abs(dist(cloth_B[0],cloth_B[1])-.96)<TOL
    assert abs(dist(cloth_B[0],cloth_B[3])-.22)<TOL
    assert max_error(cloth_A,[unchart(p) for p in cloth_B])<TOL
    # Two test segments share an orthogonal projected address in the detached Cloth frame.
    centered=[add(origin,normal,-.20),add(origin,normal,.20)]
    short=[add(origin,normal,.10),add(origin,normal,.20)]
    offset=[add(p,unit(v),.20) for p in centered]
    finite={}
    for name,ray in (("center",centered),("short",short),("outside",offset)):
        fwd=section(ray,cloth_B)
        back=section(ray[::-1],cloth_B)
        assert dist(fwd["point"],back["point"])<TOL and abs(fwd["t"]+back["t"]-1)<TOL
        finite[name]=dict(segment_B=ray,forward=fwd,reverse=back)
    assert finite["center"]["forward"]["inside"] and not any(finite[k]["forward"]["inside"] for k in ("short","outside"))
    return dict(cloth_A=cloth_A,cloth_B=cloth_B,normal_B=normal,trial_origin_B=origin,
                detached_rectangle_controls=finite,frame_inverse_error=max_error(cloth_A,[unchart(p) for p in cloth_B]),
                work_loop=prior["loop"],bounded_opening=stage["loop"]["finite_controls"],
                valve_B=filed["enclosure"]["valve"]["B"],u13_B=filed["enclosure"]["u13"]["B"],
                hip_triangle_B=filed["enclosure"]["hip_triangle"]["B"],held_flaps=prior["flaps"],
                actual_loop_to_Cloth=None,actual_succeeding_Cloth=None)


def rehearsal(scoop,hand,cages,cloth):
    stages=[
        ("Seat grip","CR-161 prepared Handle, Traversaling Seat and fixed W","seated grip-to-hinge support"),
        ("Door TOUCH or SWIRL","CR-172 independent Door cut and attributed ordinary SWIRL","one elected owner-local Door occurrence"),
        ("Touch Pocketing","CR-172 source and current PRINT distinguish TOUCH","same-owner signed Pocketing event"),
        ("Regard loaded Detent","PRINT appointment, separate prospective detents","current available Detent with finite support"),
        ("Sweep DOWN, then UP","CR-172 presentation and finite Macaroni/OAG comparison","same-occurrence Scoop and supported path"),
        ("Pause and Regard","existing Understage source and Human FREEZE appointment","actual same-owner loaded pause observation"),
        ("Wrist at prior Pointer","detached origin-only translation in B","anatomical frame and signed grip load"),
        ("Fashion around the Table","filed Table and three prepared holds, Doll antecedent","registered Wrist, platter and supported Table"),
        ("One Character reserves space","existing I11–I13 Caging, FIRST Cup/Slate appointment","same Character and actual spatial reservation receipt"),
        ("Regard Airplane retreat","retained separated Airplane/COB offices and ordered Cage intervals","signed retreat vs fixed COB on one owner-local TERM"),
        ("Regard succeeding Cloth","preceding loop, detached Cloth and U13","mounted loop, predecessor Cloth and supported authorized Tail"),
        ("Withhold or Return","exact source inverses, preserved guards","qualified RE-STEP as a separate election"),
    ]
    frame_evidence=[
        "hand.bar_courses", "scoop.door_initial_B", "retained.touch", None,
        "scoop.door_shifted_B", None, "hand.detached_wrist_frame",
        "retained.filed_table", "reservation.frames", "reservation.adjacency",
        "receiver.detached_rectangle_controls", None,
    ]
    delta=[
        None, sub(*reversed(scoop["door_initial_B"])), None, None,
        scoop["projected_delta_B"], None, hand["signed_origin_step_B"], None,
        sub(cages["adjacency"][1]["shared_endpoint_B"],cages["adjacency"][0]["shared_endpoint_B"]),
        None, sub(*reversed(cloth["detached_rectangle_controls"]["center"]["segment_B"])), [0,0,0],
    ]
    stages_with_evidence=[]
    for i,((name,scope,missing),pointer,step) in enumerate(zip(stages,frame_evidence,delta,strict=True),1):
        stages_with_evidence.append(dict(
            stage=i,name=name,source_scope=scope,smallest_missing=missing,
            withholding="retain predecessor, Marks and owner-local authority",
            predecessor_stage=i-1 if i>1 else None,signed_source_packet=pointer,
            phase="detached reference" if pointer else "appointment, native witness not entered",
            comparator_delta_B=step,
            comparator_delta_A=[step[0],-step[2],step[1]] if step else None,
            comparator_inverse_B=[-n for n in step] if step else None,
            retained_neutral_COB_Mark_B=scoop["stationary_native_marks"]["cob"],
            actual_owner=None,actual_File=None,actual_Folder=None,actual_Revision=None,actual_TERM=None,
            actual_TURN=None,actual_Tail=None,actual_consent=None,actual_material_carry=None))
    return stages_with_evidence


def write_plates(cuts,scoop,hand,cages,cloth,handle,air):
    p=Plate("Two projected positions","63","Three Civic addresses and six interior cuts")
    paths=[(b_path(cuts["civic_A"]),"teal"),(b_path(cuts["layering_A"]),"violet")]
    groups=[([*place["plan_B"],0],label) for place,label in zip(cuts["places"],("C0","C7 / C25"),strict=True)]
    ends=cuts["endpoints"]
    p.panel("Plan · strict cuts and C2 endpoint control",paths,plan,
            groups+[(ends[0]["pair_B"][0],"C2")],height=197)
    p.panel("Elevation · C7 and C25 at different heights",
            paths+[(row["pair_B"],"rust") for row in cuts["six"]],elev,height=202)
    p.notes("Endpoint controls and the residual",[
        "C2 / L24 and C2 / L120 are vertex cuts.",
        "They stay outside the six interior pairs.",
        "Marked δ −.000283835 with sampled traces.",
        "Analytic recut δ −.000264259.",
        "Fixed SIX and Purchasing FIVE stay distinct.",
    ])
    p.save("crossings")

    p=Plate("Scoop from Down Under","64","Camera presentation and the finite OAG section")
    p.panel("Seated view · independent Door comparison",
            [(scoop["door_initial_B"],"teal"),(scoop["door_shifted_B"],"violet"),
             (closed(scoop["monitor_face_B"]),"grey")],elev)
    p.panel("Macaroni section · four archived TIP misses",
            [(scoop["net_center_B"],"teal"),(scoop["archived_net_tip_B"],"rust")]+
            [(closed(c["rim"]),"grey") for c in scoop["net_cuts"]],plan)
    marks=scoop["stationary_native_marks"]["cob"]
    p.panel("Neutral COB Mark · separate native fixture",
            [([marks["point"],marks["tip"]],"rust")],elev,[(marks["tip"],"TIP")],height=108)
    ledge=air["seat_and_perch"]["charts"]["B"]
    p.panel("Prior Landinging and independent UP control",
            [([ledge["seat"],ledge["land"]],"teal"),([ledge["perch"],ledge["bear"]],"violet"),
             ([ledge["doll"],ledge["doll_comparison"]],"grey")],elev,
            [(ledge["land"],"Landing"),(ledge["perch"],"Perch")],height=136)
    p.notes("TOWARD, DOWN UNDER, then UP",[
        "The prepared Eye shift changes depth −.50.",
        "The standing native Mark retains its position.",
        "Loaded Detent and pause require own evidence.",
        "A finite grasp THROUGH remains open.",
    ])
    p.save("scoop")

    p=Plate("Wrist at prior Pointer","65","Detached origin succession and independent holds")
    p.panel("B origin transfer · then the exact inverse",
            [([hand["prepared_origin_B"],hand["prior_pointer_B"]],"teal")],elev,
            [(hand["prepared_origin_B"],"HERE"),(hand["prior_pointer_B"],"prior")])
    p.panel("Bar · FROM and TOWARD retain their own ends",
            [(case["path_B"],col) for case,col in zip(hand["bar_courses"].values(),("violet","teal"),strict=True)],
            elev,[(hand["bar_courses"]["push"]["held_B"],"FROM"),(hand["bar_courses"]["pull"]["held_B"],"TOWARD")])
    table=handle["table"]["rims_B"]
    p.panel("Table bore and independently filed Hip Points",
            [(closed(r),"teal") for r in table]+[(cloth["hip_triangle_B"],"violet")],plan)
    p.notes("Center Bar, XT and YT",[
        "Nine address states for each separate hold.",
        "The signed inverse restores all 27 states.",
        "An address state supplies no physical lock.",
        "Hand, Doll and supported pivot remain open.",
    ])
    p.save("hand")

    p=Plate("Time and reserved space","66","Three excerpted Letters · one earlier native fixture")
    for field,title in (("native","Native Caging · ordered rim faces"),("projected","Neutral projection · same Letter IDs")):
        p.panel(title,[(closed(b_path(face)),color) for frame,color in
                      zip(cages["frames"],("grey","teal","violet"),strict=True)
                      for face in frame[field]["faces"]],lambda pt:(pt[0]+.4*pt[1],-pt[2]+.22*pt[1]))
    p.panel("Prior Slate section · separate source",
            [(closed(b_path(outline)),"teal") for outline in cages["slate"]],lambda pt:(pt[0],-pt[2]),height=120)
    p.notes("I regard prior and succeeding EX-TENTS",[
        "I11 → I12 → I13 preserve ordered space.",
        "The original fixture carries 25 Letter IDs.",
        "TERM, TURN and Character stay independent.",
        "Cup to globular material remains unregistered.",
        "Airplane retreat does not move the COB Mark.",
    ])
    p.save("reservation")

    p=Plate("Sail Cloth receives the loop","67","Human appointment · mounted receiver open")
    p.panel("Cloth and Valve/Collar references",
            [(closed(cloth["cloth_B"]),"teal"),(closed(cloth["valve_B"]),"violet")],
            lambda pt:(pt[0]+.65*pt[1],-pt[2]+.35*pt[1]),[(cloth["u13_B"][0],"U13")])
    p.panel("Detached receiver section · center and refusals",
            [(closed(cloth["cloth_B"]),"teal")]+
            [(x["segment_B"],color) for x,color in
             zip(cloth["detached_rectangle_controls"].values(),("violet","grey","rust"),strict=True)],
            lambda pt:(pt[0]+.7*pt[1],-pt[2]+.16*pt[1]))
    p.panel("Preceding Workshop loop · its own basis",
            [(closed([x[:2]+[0] for x in cloth["work_loop"]["local_chords"]]),"teal")],plan,
            [([0,0,0],"trial")],height=118)
    p.notes("Preceding → retained → succeeding",[
        "U13 and the preceding source remain held.",
        "The detached Cloth section gives +.11.",
        "The short and displaced segments refuse.",
        "The succeeding aperture and Tail stay open.",
        "One qualified TURN at a time.",
    ])
    p.save("cloth")


def main():
    source(SCOOP,"docs/correspondencing/conjoint-cr173-loaded-at-rest-scoop-hand-recursion-sail-cloth-2026-12-22.md")
    source(GIRAFFE,"giraffe/video-one/GIRAFFE-VIDEO-ONE.md")
    source(GIRAFFE,"giraffe/PSM-MORPHOLOGY-AND-AGENT-RULES.md")
    for file in ("responsive_approach.ex","at_rest_stage_plate.ex","inscription_resolution.ex","furnishing_surface.ex"):
        source(NATIVE,"lib/public_situation_machine_turn_zero/architecture/"+file)
    source(NATIVE,"lib/public_situation_machine_turn_zero_web/components/shellhouse_view.ex")
    prior=packet(f"{ROLE}/cr173-xxv/replatings/evidence.json")
    previous=packet(f"{ROLE}/cr173-xxv/six-five/evidence.json",SIX)
    touch=packet(ATLAS+"cr172.json")
    stage=packet(ATLAS+"cr173-re-platings.json")
    filed=packet(ATLAS+"cr173-layering-zero.json")
    handle=packet(f"{ROLE}/cr173-xxv/handle-cage/evidence.json")
    w=packet(f"{ROLE}/cr173-xxv/w-seam/evidence.json")
    air=packet(f"{ROLE}/airiness-gauge-cr165-xxv.json")
    cuts=crossing_controls(prior,previous)
    scoop=scoop_controls(touch,stage["crossing"]["net"],handle["native_fixture"]["neutral_marks"]["B"])
    hand=hold_controls(filed,w["bar"],scoop)
    cages=cage_controls(handle["native_fixture"],stage)
    cloth=cloth_controls(filed,stage,prior)
    write_plates(cuts,scoop,hand,cages,cloth,handle,air)
    evidence=dict(sources=SOURCES,crossing=cuts,scoop=scoop,hand=hand,reservation=cages,receiver=cloth,
                  rehearsal=rehearsal(scoop,hand,cages,cloth),retained=dict(touch=touch["touch"],eight=prior["plan"]["ground_pin_offers"],
                  pad_sections=prior["sections"],filed_table=handle["table"],ledging_landinging=air["seat_and_perch"],
                  canopy=stage["crossing"]["faces"],OAG=w["OAG"],tip_adverse=previous["retained"]["tip_and_stock_controls"],
                  six=previous["retained"]["fixed_SIX_B"],five_A=previous["retained"]["purchasing_FIVE"]["FIVE"],
                  five_B=chart(previous["retained"]["purchasing_FIVE"]["FIVE"])))
    (HERE/"evidence.json").write_text(json.dumps(evidence,indent=2,sort_keys=True)+"\n")


if __name__=="__main__":
    main()
