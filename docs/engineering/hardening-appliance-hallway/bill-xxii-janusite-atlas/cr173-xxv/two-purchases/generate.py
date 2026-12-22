"""Publish a bounded B-first Table receiver handoff and its removal control."""
from hashlib import sha256
from html import escape
from math import degrees, dist, hypot, atan2
from pathlib import Path
import json
import runpy
import subprocess

HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[5]
ROLE=HERE.parent.parent.relative_to(ROOT).as_posix()
ATLAS="docs/architecture/inspectioning/one-working-machine/round-one/"
BASE="2e7b2d235c8579ec243ea366972d61268db7c7b7"
FORWARD="3c155e8cd71f0489b7334c1645e6e1dd4fd84fd2"
TOUCH="3b9fe9af18ff44a953aa148d6d8c4c0b511f1db2"
TABLE="63359414dd42a6414dc39c0f54fde66150c4bbc0"
EARLY_XXV="7d1306f63f13b7c3b94cb300b40b05aef23a41ef"
EARLIER="05fee917818b772c19efcb4505fcfe537a93ecaa"
NEW_FORWARD="b2b54473746b394501604da8ae4ffbd0239ce686"
GOBBS="295f5488d3c18e974018213bb99977b70ade8487"
SUCCESSOR="0a829369257fc31626ce896aad16e120f4bae614"
TAIL="ae7ab8c438c81538ccdc25b4233fa2bfff7a9ed9"
HEAD="754642f8abb0dc1fb6366f7cf99dc8cc57a3e8c2"
PRINT="a89e133b236774a2bf9b0fde06c58fd0a324f329"
NATIVE="93b55e5f68ff60c9950417eb110e2a65b72e90a0"
TOL=1.0e-10
SOURCES={}
COMMON=runpy.run_path(str(HERE.parent/"six-five/generate.py"))
add,sub,chart=(COMMON[k] for k in ("add","sub","chart"))
plan,elev,closed=(COMMON[k] for k in ("plan","elev","closed"))


def read(rev,path):
    blob=subprocess.check_output(["git","show",f"{rev}:{path}"],cwd=ROOT)
    key=f"{rev}:{path}"
    SOURCES[key]=dict(url=f"https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/{rev}/{path}",
                      sha256=sha256(blob).hexdigest())
    return blob


def packet(rev,path):
    return json.loads(read(rev,path))


def unchart(p):
    x,y,z=p
    return [x-3,.4-z,y-5.02]


def close(a,b):
    return dist(a,b)<TOL


def scope_check(pointer_path):
    # A timestamped source-tree comparison, without using later packet values as earlier evidence.
    preceding=subprocess.run(["git","cat-file","-e",f"{EARLIER}:{pointer_path}"],cwd=ROOT,
                             stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL,check=False)
    old_table=subprocess.run(["git","cat-file","-e",f"{EARLIER}:{ATLAS}squares-bellows-oag.md"],
                             cwd=ROOT,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL,check=False)
    assert preceding.returncode!=0 and old_table.returncode==0
    return dict(preceding_commit=EARLIER,preceding_pointer_packet_present=False,
                preceding_table_present=True,earliest_located_pair_available=EARLY_XXV,
                later_explicit_pointer=TOUCH,
                ordinary_TURN="not inferred from the repository boundary")


def plane_cut(start,end,level,table,footprint=0.0):
    dy=end[1]-start[1]
    if abs(dy)<TOL:
        raise ValueError("The prepared section needs a nonparallel line.")
    t=(level-start[1])/dy
    point=add(start,sub(end,start),t)
    radius=hypot(point[0]-table["bore_A"][0],point[2]-table["bore_A"][2])
    return dict(t=t,finite_segment=-TOL<=t<=1+TOL,point_A=point,point_B=chart(point),
                center_radius=radius,bore_margin=table["bore_radius"]-radius-footprint,
                outer_margin=table["outer_radius"]-radius-footprint)


def section_trial(start,end,table,footprint):
    levels=table["levels"]
    cuts=[plane_cut(start,end,y,table,footprint) for y in levels]
    inverse=[plane_cut(end,start,y,table,footprint) for y in levels[::-1]]
    assert all(close(a["point_A"],b["point_A"]) and abs(a["t"]+b["t"]-1)<TOL
               for a,b in zip(cuts,inverse[::-1],strict=True))
    # Along a straight centerline, distance to the bore axis is convex. Ends bound it through the slab.
    worst_margin=min(c["bore_margin"] for c in (cuts[0],cuts[-1]))
    finite=all(c["finite_segment"] for c in cuts)
    first=next((c for c in cuts if c["finite_segment"] and c["bore_margin"]<-TOL),None)
    return dict(path_A=[start,end],path_B=[chart(start),chart(end)],
                horizontal_envelope_radius=footprint,from_underside=cuts,inverse_from_top=inverse,
                finite_slab_cuts=finite,minimum_bore_margin=worst_margin,
                clears_geometric_envelope=finite and worst_margin>TOL,
                first_slab_plane_adverse=first,physical_mount=None)


def finite_handoff(older,forward,table_source):
    frame=older["frames"]
    # Receive the other Bill's already-filed origins in A and reconstruct our B coordinates independently.
    a=forward["geometry"]
    p=a["monitor_pointer"]
    q=a["table_bore"]
    assert close(chart(p),frame["pointer_B"]) and close(chart(q),frame["bore_B"])
    assert close(unchart(frame["pointer_B"]),p) and close(unchart(frame["bore_B"]),q)
    delta=sub(q,p)
    assert close(add(q,delta,-1),p)
    delta_B=sub(chart(q),chart(p))
    table=dict(bore_A=q,bore_B=chart(q),levels=[2.98,3.0,3.02],bore_radius=.32,
               outer_radius=1.50,stock_thickness=.04)
    for numeral in ("3.02","2.98","1.50",".32",".04"):
        assert numeral.encode() in table_source
    eye=frame["eye_A"]
    old_ray=plane_cut(eye,p,q[1],table)
    assert not old_ray["finite_segment"] and old_ray["outer_margin"]<0
    oblique=section_trial(p,q,table,0)
    radius_10=section_trial(p,q,table,.10)
    radius_12=section_trial(p,q,table,.12)
    # A short separately supported terminal leg stands normal to the bore.
    # Its predecessor from the Pointer is intentionally unspecified.
    normal_start=add(q,[0,-.08,0])
    normal=section_trial(normal_start,q,table,.12)
    assert oblique["clears_geometric_envelope"] and radius_10["clears_geometric_envelope"]
    assert not radius_12["clears_geometric_envelope"] and normal["clears_geometric_envelope"]
    assert abs(radius_12["first_slab_plane_adverse"]["point_A"][1]-2.98)<TOL
    reverse_touch_t=(table["bore_radius"]-.12)/hypot(delta[0],delta[2])
    reverse_touch=add(q,delta,-reverse_touch_t)
    assert table["levels"][0]<reverse_touch[1]<table["levels"][-1]
    reverse_first_contact=dict(t_from_bore=reverse_touch_t,
                               point_A=reverse_touch,point_B=chart(reverse_touch),
                               margin=0.0,detached_horizontal_footprint=.12)
    return dict(pointer_A=p,pointer_B=chart(p),table=table,center_delta_A=delta,center_delta_B=delta_B,
                inverse_delta_B=[-v for v in delta_B],distance=dist(p,q),eye_A=eye,
                historical_extended_eye_ray=old_ray,table_rims_B=frame["table_rims_B"],
                received_forward=dict(pointer_A=p,bore_A=q,returned_B=[chart(q),chart(p)],
                                      handoff_error=dist(unchart(chart(q)),q)),
                oblique_from_below=oblique,horizontal_envelope_10=radius_10,
                horizontal_envelope_12=radius_12,normal_terminal_12=normal,
                reverse_first_contact_12=reverse_first_contact,
                oblique_angle_from_up=degrees(atan2(hypot(delta[0],delta[2]),delta[1])),
                missing_between_pointer_and_normal_terminal=None,
                actual_wrist_frame=None,loaded_receiver=None,
                verification_tolerance=TOL)


def replay_companion(companion,finite):
    # Receive XXVI's chosen geometry, footprint and reserve as separate operands.
    test=companion["alternatives"]
    radius=test["probe_radius"]
    normal=test["normal"]["route"]["B"]
    shifted=test["offset"]["route"]["B"]
    table=finite["table"]
    normal_A=[unchart(p) for p in normal]
    shifted_A=[unchart(p) for p in shifted]
    assert close(normal_A[0],finite["pointer_A"])
    registered=section_trial(*normal_A[-2:],table,radius)
    adverse=section_trial(*shifted_A[-2:],table,radius)
    assert max(dist(a,b) for a,b in zip(shifted_A,test["offset"]["route"]["A"],strict=True))<TOL
    assert abs(registered["minimum_bore_margin"]-.27)<TOL
    assert abs(adverse["minimum_bore_margin"]+.03)<TOL
    first=adverse["first_slab_plane_adverse"]
    assert close(first["point_A"],test["offset"]["first_interference"])
    assert close(unchart(chart(normal_A[0])),finite["pointer_A"])
    return dict(received_packet=NEW_FORWARD,radius=radius,separate_reserve=test["reserve"],
                same_A_pointer_recovered=normal_A[0],guide_B=normal[1],exit_B=normal[2],
                return_B=normal[::-1],normal=registered,shifted=adverse,
                assembled_support=None,other_office_use_of_XXV_packet=None)


def ordinary(head,tail,older,gobbs):
    # Keep prospect, selected camera center, LOCK and receipt in the appropriate recorded lanes.
    runs=tail["baselineOrdinary"]["observations"]
    centered,= [row for row in runs if row["name"]=="center"]
    entry=centered["entering"]
    faced=centered["centered"]
    locked=centered["locked"]
    back=centered["returned"]
    named=locked["preparedGalleryCenter"]
    assert back["camera"]==entry["camera"]
    assert back["electedDoor"]==locked["electedDoor"]=="ROOMING/01"
    assert back["prospect"]==locked["prospect"]==[0,0]
    assert back["lock"] is True and back["regardRevision"][2]==3
    assert back["turn"]==entry["turn"]==0 and not back["material"] and not back["detent"]
    assert dist(named,faced["center"])>1
    direct=head["directDoorContact"]
    assert direct["build"]==NATIVE
    native_refusal=older["native_missing_lock_refusal"]
    assert native_refusal["result"]=="refused" and native_refusal["entered_lock"] is None
    assert gobbs["after"]["build"]==SUCCESSOR
    published=[]
    for run in gobbs["after"]["results"]:
        direct=run["direct"]
        assert direct["returnedFields"] and direct["understageRestoredCenterAndCorrections"]
        for key,label in (("displaced","+0.10"),("adjusted","+0.05"),("corrected","0.00")):
            assert f" · {label} EX-TENT" in direct[key]
        published.append(dict(viewport=run["viewport"],center=direct["center"],tip=direct["tip"],
                              ordered_outreadings=[direct[k] for k in ("displaced","adjusted","corrected")],
                              returned_fields=direct["returnedFields"],
                              separate_withholding=direct["distinguishWithholdInverseResetWithdrawBack"]))
    assert len(published)==2
    return dict(Tail_B=dict(entering=entry,centered=faced,locked=locked,returned=back,
                            alternatives=tail["returnDeltas"],retained_understage=tail["retainedOrdinary"],
                            prepared_center_A=named,prepared_center_B=chart(named),
                            surveyed_camera_center_A=faced["center"],
                            surveyed_camera_center_B=chart(faced["center"])),
                Head_A=dict(direct_Door=direct,missing_authored_file=head["missingFileGuard"]),
                XXV_exact_native_missing_signed_lock=native_refusal,
                successor_attributed=dict(revision=SUCCESSOR,publisher="Gobbs",runs=published,
                                          same_occurrence_Wrist_to_Table=None),
                current_successor_replayed=False,retained_same_owner_context_needed=True)


def staged_handoff(finite,source_addresses):
    # Test what the detached recipient packet can resolve without the added names and boundary data.
    endpoints=[finite["pointer_B"],finite["table"]["bore_B"]]
    unordered=dict(points_B=endpoints,world="reciprocal B")
    proposed=dict(Monitor_Pointer_B=endpoints[0],Table_bore_B=endpoints[1],
                  support_slab=dict(physical_table_source=source_addresses["table"],**finite["table"]),
                  first_control=dict(source=source_addresses["pointer"],
                                     opening_plane="upper Table Y=3.02",
                                     eye_to_pointer_miss=finite["historical_extended_eye_ray"]),
                  compare_envelopes=[.10,.12],inverse="from upper bore point to preceding Pointer")
    needed={"Monitor_Pointer_B","Table_bore_B","support_slab","first_control"}
    missing=sorted(needed-unordered.keys())
    assert len(missing)==4 and not needed-proposed.keys()
    start=unchart(proposed["Monitor_Pointer_B"])
    end=unchart(proposed["Table_bore_B"])
    reproduced=section_trial(start,end,proposed["support_slab"],proposed["compare_envelopes"][1])
    assert abs(reproduced["minimum_bore_margin"]-finite["horizontal_envelope_12"]["minimum_bore_margin"])<TOL
    return dict(own_change="publish named source addresses, ordered frame and the first finite adverse together",
                recipient="Bill Green XXVI",with_named_packet=proposed,
                removing_own_change=unordered,missing_when_removed=missing,computation_when_added=reproduced,
                same_geometry_available_upstream=True,actual_recipient_replay=None,
                recipient_feedback_expected="selection, signed axis and support of the TABLE and Wrist occurrence")


class Plate(COMMON["Plate"]):
    def save(self):
        svg=[f'<svg xmlns="http://www.w3.org/2000/svg" width="360" height="{self.y}" '
             f'viewBox="0 0 360 {self.y}" role="img" aria-labelledby="title">',
             f'<title id="title">{escape(self.title)}</title><rect width="360" height="{self.y}" fill="#fbfaf3"/>',
             '<g font-family="system-ui,sans-serif">',*self.parts,'</g>','</svg>']
        (HERE/"xxv-71-finite-handoff.svg").write_text("\n".join(svg)+"\n")


def draw(finite):
    p=Plate("Where the next leg can stand","71","B first · finite comparison FOR XXVI")
    bore=finite["table"]["bore_B"]
    pointer=finite["pointer_B"]
    miss=finite["historical_extended_eye_ray"]["point_B"]
    p.panel("Plan · original ray and staged P → bore",
            [(closed(r),"teal") for r in finite["table_rims_B"][:2]]+
            [([pointer,bore],"violet"),([chart(finite["eye_A"]),miss],"grey")],
            plan,[(bore,"bore"),(pointer,"P"),(miss,"miss")],height=184)
    axis=finite["oblique_from_below"]["from_underside"]
    normal=finite["normal_terminal_12"]
    loft=normal["path_A"]
    panels=[(c["point_A"],label) for c,label in zip(axis,("under","","top"),strict=True)]
    r=.32
    y0,_,y1=finite["table"]["levels"]
    o=finite["table"]["bore_A"]
    # Project the bore cylinder and line along the plane through the radial drift.
    d=sub(axis[0]["point_A"],o)
    n=hypot(d[0],d[2])
    u=[d[0]/n,0,d[2]/n]
    def cut(p):
        x=sub(p,o)
        return x[0]*u[0]+x[2]*u[2],p[1]-y0
    walls=[[add([o[0],y,o[2]],u,w) for y in (y0,y1)] for w in (-r,r)]
    p.panel("Bore section · top and underside",
            [(c,"teal") for c in walls]+[([axis[0]["point_A"],axis[-1]["point_A"]],"violet"),(loft,"grey")],
            cut,panels,height=132)
    margin=finite["horizontal_envelope_12"]["minimum_bore_margin"]
    p.notes("What the added section lets XXVI test",[
        f"Straight Eye extension misses by {abs(finite['historical_extended_eye_ray']['outer_margin']):.6f}.",
        f"Oblique .12 envelope margin {margin:+.6f}.",
        "Normal .12 envelope has +.20 margin.",
        "Return restores the same section points.",
        "A supported bridge and Wrist are still open.",
    ])
    p.save()


def main():
    pointer_path=ATLAS+"cr172.json"
    table_path=ATLAS+"squares-bellows-oag.md"
    pinned_pointer=packet(TOUCH,pointer_path)
    pinned_table=read(TABLE,table_path)
    older=packet(BASE,f"{ROLE}/cr173-xxv/resounding/evidence.json")
    forward=packet(FORWARD,ATLAS+"cr173-resounding.json")
    head=packet(HEAD,"docs/engineering/hardening-appliance-hallway/earline-head-cr173-restand/evidence.json")
    tail=packet(TAIL,"docs/architecture/inspectioning/one-working-machine/cr173-tail-b/resounding/evidence.json")
    read(PRINT,"docs/correspondencing/conjoint-cr173-two-purchases-re-regarding-our-re-standings-2026-12-22.md")
    read(NATIVE,"lib/public_situation_machine_turn_zero/architecture/at_rest_restep.ex")
    finite=finite_handoff(older,forward,pinned_table)
    early_path=f"{ROLE}/cr172-xxv/evidence.json"
    early=packet(EARLY_XXV,early_path)["Monitor_OFFSET"]
    chronology=scope_check(early_path)
    eye=early["fixed_E_A"]
    w=early["fixed_W_A"]
    z=early["near_monitor"]["A"][0][2]
    t=(z-eye[2])/(w[2]-eye[2])
    reconstructed=add(eye,sub(w,eye),t)
    assert 0<t<1 and close(reconstructed,finite["pointer_A"])
    assert close(pinned_pointer["monitor"]["center"]["hit"]["point"],finite["pointer_A"])
    chronology["early_reconstructed_pointer_A"]=reconstructed
    chronology["W_substitute_gap_error"]=dist(w,finite["table"]["bore_A"])-finite["distance"]
    next_forward=packet(NEW_FORWARD,ATLAS+"cr173-two-purchases.json")
    gobbs=packet(GOBBS,"docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr173-human-resounding-evidence.json")
    handoff=staged_handoff(finite,dict(pointer=SOURCES[f"{EARLY_XXV}:{early_path}"]["url"],
                                      table=SOURCES[f"{TABLE}:{table_path}"]["url"]))
    draw(finite)
    output=dict(pinned_sources=SOURCES,chronology=chronology,finite=finite,
                recipient_offer=handoff,received_forward_companion=replay_companion(next_forward,finite),
                ordinary_critique=ordinary(head,tail,older,gobbs),
                retained=dict(cloth=older["cloth"],correction=older["correction"],
                              twelve_stages=older["retained"]["twelve_stages"],
                              OAG=older["retained"]["OAG"],crossing=older["retained"]["crossing_grouping"],
                              adverse=older["retained"]["tip_adverse"]))
    (HERE/"evidence.json").write_text(json.dumps(output,indent=2,sort_keys=True)+"\n")


if __name__=="__main__":
    main()
