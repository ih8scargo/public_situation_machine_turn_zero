"""Rebuild XXV RE-SOUNDING plates and their signed detached comparison ledger."""
from copy import deepcopy
from hashlib import sha256
from html import escape
from math import dist, hypot
from pathlib import Path
import argparse
import json
import runpy
import subprocess

HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[5]
ROLE=HERE.parent.parent.relative_to(ROOT).as_posix()
ATLAS="docs/architecture/inspectioning/one-working-machine/round-one/"
BASE="400e259d0ff88f539891bbcb59a346ccbd64493a"
PRINT="03d74606fe0b739c5aa515ad5b470d42b7319b61"
NATIVE="93b55e5f68ff60c9950417eb110e2a65b72e90a0"
HEAD_A="7dd0d6f9179c4ee20208c1641b6e38967aa3e07a"
TAIL_B="9585af4fa4701a840adbf588b0abc7891fe9e681"
TOL=1e-10
SOURCES={}
COMMON=runpy.run_path(str(HERE.parent/"six-five/generate.py"))
add,sub,dot,chart=(COMMON[k] for k in ("add","sub","dot","chart"))
plan,elev,closed=(COMMON[k] for k in ("plan","elev","closed"))


def pinned(ref,path):
    blob=subprocess.check_output(["git","show",f"{ref}:{path}"],cwd=ROOT)
    SOURCES[f"{ref}:{path}"]=dict(
        url=f"https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/{ref}/{path}",
        sha256=sha256(blob).hexdigest())
    return blob


def document(path,ref=BASE):
    return json.loads(pinned(ref,path))


def unchart(p):
    x,y,z=p
    return [x-3,.4-z,y-5.02]


def vec_A(v):
    x,y,z=v
    return [x,-z,y]


def vec_B(v):
    x,y,z=v
    return [x,z,-y]


class Plate(COMMON["Plate"]):
    def save(self,slug):
        svg=[f'<svg xmlns="http://www.w3.org/2000/svg" width="360" height="{self.y}" '
             f'viewBox="0 0 360 {self.y}" role="img" aria-labelledby="title">',
             f'<title id="title">{escape(self.title)}</title>',
             f'<rect width="360" height="{self.y}" fill="#fbfaf3"/>',
             '<g font-family="system-ui,sans-serif">',*self.parts,'</g>','</svg>']
        (HERE/f"xxv-{self.id}-{slug}.svg").write_text("\n".join(svg)+"\n")


def near(a,b):
    return dist(a,b)<TOL


def frames(loaded,handle,touch,door):
    pointer_B=loaded["scoop"]["sightline"]["point"]
    bore_B=handle["table"]["pivot_B"]
    eye_B=loaded["scoop"]["eye_B"]
    pointer_A,bore_A,eye_A=map(unchart,(pointer_B,bore_B,eye_B))
    assert near(pointer_A,[3,2.39615,-1.01]) and near(bore_A,[6,3.02,-2])
    delta_B=sub(bore_B,pointer_B)
    delta_A=sub(bore_A,pointer_A)
    assert near(vec_A(delta_B),delta_A) and near(vec_B(delta_A),delta_B)
    assert near(add(bore_B,delta_B,-1),pointer_B)
    assert near(add(bore_A,delta_A,-1),pointer_A)
    # Continue the actual prepared Eye–Pointer segment to the Table top in A.
    axis=sub(pointer_A,eye_A)
    t=(bore_A[1]-eye_A[1])/axis[1]
    crossing=add(eye_A,axis,t)
    radial=hypot(crossing[0]-bore_A[0],crossing[2]-bore_A[2])
    assert t>1 and radial>1.5
    # In the separate Eye–bore sightline, Time 1 is the bore center.
    table_aim=sub(bore_A,eye_A)
    monitor_t=(pointer_A[2]-eye_A[2])/table_aim[2]
    monitor_cross=add(eye_A,table_aim,monitor_t)
    a,b,c,d=touch["monitor"]["face"]
    finite_monitor_margin=min(monitor_cross[0]-a[0],b[0]-monitor_cross[0],
                              monitor_cross[1]-a[1],c[1]-monitor_cross[1])
    assert monitor_t>1 and finite_monitor_margin<0
    corners=door["a"]["corners"]
    door_center=[sum(axis)/4 for axis in zip(*corners,strict=True)]
    assert near(chart(door["signed_face"]["a"]["point"]),door["signed_face"]["b"]["point"])
    return dict(pointer_A=pointer_A,pointer_B=pointer_B,bore_A=bore_A,bore_B=bore_B,
                door=dict(address=door["id"], surveyed_center_A=door_center,
                          surveyed_center_B=chart(door_center), eye_level_cut=door["signed_face"],
                          source=door["threshold_source"],mounted_owner_frame=door["mount"]),
                eye_A=eye_A,eye_B=eye_B,delta_A=delta_A,delta_B=delta_B,distance=dist(pointer_B,bore_B),
                reciprocal_delta_A=[-v for v in delta_A],reciprocal_delta_B=[-v for v in delta_B],
                monitor_center_B=chart(touch["monitor"]["W"]),
                monitor_rim_B=loaded["scoop"]["monitor_face_B"],table_rims_B=handle["table"]["rims_B"],
                eye_pointer_at_Table=dict(t=t,reverse_t=1-t,A=crossing,B=chart(crossing),
                                          radial=radial,rim_margin=1.50-radial),
                eye_bore_at_Monitor=dict(t=monitor_t,reverse_t=1-monitor_t,A=monitor_cross,
                                         B=chart(monitor_cross),face_margin=finite_monitor_margin),
                bore_center_stock_margin=-.32,origin_only_succession=True,
                physical_Pointer_to_Wrist=None,registered_Monitor_to_Table_support=None)


def cloth_controls(loaded):
    receiver=loaded["receiver"]
    tests=receiver["detached_rectangle_controls"]
    center=tests["center"]["forward"]
    displaced=tests["outside"]["forward"]
    short=tests["short"]["forward"]
    offset=dist(tests["outside"]["segment_B"][0],tests["center"]["segment_B"][0])
    assert abs(offset-.20)<TOL and abs(center["margin"]-.11)<TOL and center["inside"]
    assert abs(displaced["margin"]+.09)<TOL and not displaced["inside"] and not short["inside"]
    return dict(cloth_B=receiver["cloth_B"],tests=tests,offset=offset,
                mounted_same_occurrence=None,succeeding_receiver=None)


def proposal_mark(center, offset):
    return add(center,[offset[0]/100,0,offset[1]/100])


def changes(before,after):
    return {k:dict(before=before[k],after=after[k]) for k in before if before[k]!=after[k]}


def correction_example(frame,neutral):
    """A typed detached ledger. Only proposal position responds to correction."""
    center=frame["pointer_B"]
    retained=dict(owner="one synthetic owner",File=None,Folder=None,source_revision=NATIVE,TERM=None,
                  TURN=0,Tail=None,material=None,consent=None,receiver=None,
                  prior_FROM=center,original_furnished_mark=center,standing_cob=neutral["cob"])
    entry=dict(camera="entering NINTH",Door="ROOMING/01 prepared comparator",
               center_B=center,Door_surveyed_center_B=frame["door"]["surveyed_center_B"],focus="prepared",selection="prepared",
               LOCK="UNKNOWN",loaded_Detent="UNKNOWN",Regard_revision=0,proposal_offset=[0,0],
               election="prepared",predecessor=retained)
    # Integers count chosen hundredths only inside this display comparator.
    displaced=entry|dict(camera="detached proposal view",proposal_offset=[24,-16])
    steps=[]
    current=displaced
    for operation,motion in (("PUSH label",[-24,0]),("PULL label",[0,16])):
        offset=[a+b for a,b in zip(current["proposal_offset"],motion,strict=True)]
        updated=current|dict(proposal_offset=offset,Regard_revision=current["Regard_revision"]+1)
        delta_B=[motion[0]/100,0,motion[1]/100]
        assert near(sub(proposal_mark(center,offset),proposal_mark(center,current["proposal_offset"])),delta_B)
        assert near(add(proposal_mark(center,offset),delta_B,-1),
                    proposal_mark(center,current["proposal_offset"]))
        assert updated["predecessor"]==entry["predecessor"]
        steps.append(dict(operation=operation,declared_role="detached signed display correction",
                          before=current,after=updated,delta_B=delta_B,delta_A=vec_A(delta_B),
                          inverse_B=[-v for v in delta_B],norm=dist(delta_B,[0,0,0]),
                          changed=changes(current,updated)))
        current=updated
    assert current["proposal_offset"]==[0,0] and current["Regard_revision"]==2
    first_geometry=deepcopy(current)
    for step in reversed(steps):
        offset=first_geometry["proposal_offset"]
        delta=[round(v*100) for v in (step["inverse_B"][0],step["inverse_B"][2])]
        first_geometry["proposal_offset"]=[a+b for a,b in zip(offset,delta,strict=True)]
        assert first_geometry["proposal_offset"]==step["before"]["proposal_offset"]
    assert first_geometry["proposal_offset"]==displaced["proposal_offset"]

    # The same displaced entry is used to compare each branch independently.
    alternatives={
        "withhold":displaced|dict(election="withheld"),
        "camera_return":displaced|dict(camera=entry["camera"]),
        "proposal_reset":displaced|dict(proposal_offset=entry["proposal_offset"]),
        "withdraw_election":displaced|dict(election="withdrawn"),
        "back_regard":displaced|dict(camera=entry["camera"],Regard_revision=1),
    }
    expected={
        "withhold":{"election"}, "camera_return":{"camera"}, "proposal_reset":{"proposal_offset"},
        "withdraw_election":{"election"}, "back_regard":{"camera","Regard_revision"},
    }
    branches={}
    for k,state in alternatives.items():
        delta=changes(displaced,state)
        assert set(delta)==expected[k] and state["Door"]==entry["Door"]
        assert state["predecessor"]==retained
        branches[k]=dict(before=displaced,after=state,changed=delta,entered_native_event=False)
    return dict(source_scope="detached exemplar, no synthetic registration in the appliance",
                entry=entry,displaced=displaced,
                displacement_B=[.24,0,-.16],original_mark_B=center,
                two_corrections=steps,after_two=current,each_inverse_restores_geometry=True,
                after_ordered_geometry_inverse=first_geometry,branches=branches,
                detached_next_FROM=dict(proposed_center_B=proposal_mark(center,current["proposal_offset"]),
                                        previous_center_B=entry["center_B"],predecessor="original furnished Particular",
                                        successor="candidate corrected Regard",available_if_qualified=True,
                                        actual_promoted=False,TURN_preview="not allocated",
                                        promotion_guard="requires authorized same-owner CROSS, LOCK and receiving evidence"),
                held_fields=["actual Door owner", "signed Cross LOCK", "loaded Detent", "elected Tail",
                             "finite Sail Cloth receiver", "material consequence"])


def ordinary_evidence(head,tail):
    reports=[]
    for run in head["ordinary"]:
        before=run["starting"]
        returned=run["returned"]
        assert run["nativeCameraRestored"] and run["exactUnderstageReturn"]
        assert before["turn"]==returned["turn"]==0
        reports.append(dict(input=run["input"],before=before,after_touch=run["afterTouch"],
                            returned=returned,camera_comparator_restored=run["nativeCameraRestored"],
                            first_touch_outreading=run["first"],swirl=run["swirlAndSeparateDoor"],
                            crossing_return_exact=run["exactUnderstageReturn"],
                            pre_SWIRL_doors=run["preSwirlDoors"],Regard_revision_change=run["regardRevisionChange"],
                            exact_field_difference_from_start=changes(before,returned),
                            opened_bounds=run["openedBounds"]))
    assert len(reports)==4
    return dict(Head_A=reports,Tail_B_owner_receipts=tail["ownerLocalTime"],
                Tail_B_scope=tail["currentOrdinary"]["build"],
                latest_actual_two_corrections=None)


def plot(frame,cloth,exercise):
    p=Plate("Monitor Pointer to bore","68","Same B chart · separate physical references")
    p.panel("B plan · Pointer, bore and two prepared rays",
            [(closed(frame["monitor_rim_B"]),"grey")]+
            [(closed(r),"teal") for r in frame["table_rims_B"][:2]]+
            [([frame["eye_B"],frame["pointer_B"]],"violet"),
             ([frame["eye_B"],frame["bore_B"]],"grey")],plan,
            [(frame["pointer_B"],"Pointer"),(frame["bore_B"],"bore")],height=186)
    p.panel("B elevation · origin difference and Table cut",
            [([frame["pointer_B"],frame["bore_B"]],"teal"),
             ([frame["eye_B"],frame["eye_pointer_at_Table"]["B"]],"violet"),
             (closed(frame["table_rims_B"][0]),"grey")],elev,
            [(frame["eye_pointer_at_Table"]["B"],"miss")],height=168)
    p.notes("The origin displacement in B",[
        "(+3.00000, −.99000, −.62385)",
        f"Distance {frame['distance']:.9f} EX-TENTS.",
        "Each ordered translation restores its origin.",
        "The seated Pointer ray misses the Table rim.",
        "A supported successor frame remains open.",
    ])
    p.save("pointer-bore")

    p=Plate("Correct the Particular twice","69","Detached outreading · prior FROM remains")
    orig=exercise["original_mark_B"]
    points=[proposal_mark(orig,exercise["displaced"]["proposal_offset"])]+[
        proposal_mark(orig,step["after"]["proposal_offset"]) for step in exercise["two_corrections"]]
    def face_coords(pt):
        return pt[0],-pt[2]
    p.panel("Monitor face · retained furnished Mark",
            [(closed(frame["monitor_rim_B"]),"grey"),(points,"violet")],face_coords,
            [(orig,"FROM")],height=155)
    p.panel("Local detail · preview → first → second",[(points,"teal")],face_coords,
            [(pt,label) for pt,label in zip(points,("preview","first","second"),strict=True)],height=175)
    cob=exercise["entry"]["predecessor"]["standing_cob"]
    p.panel("Separate native COB Mark and TIP", [([cob["point"],cob["tip"]],"rust")],
            elev,[(cob["tip"],"TIP")],height=102)
    p.notes("Same Particular, ordered changes",[
        "Preview offset +.24 across and +.16 UP.",
        "First correction −.24 across.",
        "Second correction −.16 UP.",
        "The original Mark remains readable.",
        "No material TURN in the detached ledger.",
    ])
    p.save("correct-twice")

    p=Plate("Return is field by field","70","One detached entry · distinct next actions")
    p.notes("Five separate branches",[
        "Withhold · prepared election withheld.",
        "Camera Return · view returns, Door holds.",
        "Reset · only the proposal returns to zero.",
        "Withdraw · prepared election withdrawn.",
        "BACK comparison · view and Regard only.",
    ])
    p.notes("Read back retained fields",[
        "Prior FROM, Door, original and COB Marks.",
        "LOCK and loaded Detent stay UNKNOWN.",
        "Four earlier camera Returns checked.",
        "Retained Door and revision can still differ.",
        "Missing signed Cross LOCK refused.",
    ])
    p.panel("Detached Sail Cloth · centered and adverse",
            [(closed(cloth["cloth_B"]),"teal")]+
            [(test["segment_B"],color) for test,color in
             zip(cloth["tests"].values(),("violet","grey","rust"),strict=True)],
            lambda pt:(pt[0]+.7*pt[1],-pt[2]+.16*pt[1]),height=136)
    p.notes("Next FROM stays prospective",[
        "Center margin +.11. Shifted .20 gives −.09.",
        "Each own signed inverse restores its cut.",
        "Actual same-owner receiving Cloth is held.",
        "Consequential RE-STEP requires qualification.",
    ])
    p.save("returns")


def main(guard_path):
    pinned(PRINT,"docs/correspondencing/conjoint-cr173-re-standing-human-resounding-build-plan-2026-12-22.md")
    pinned(NATIVE,"lib/public_situation_machine_turn_zero/architecture/at_rest_native_iii.ex")
    pinned(NATIVE,"lib/public_situation_machine_turn_zero/architecture/at_rest_restep.ex")
    pinned(NATIVE,"assets/js/at-rest-aperture.js")
    loaded=document(f"{ROLE}/cr173-xxv/loaded-rest/evidence.json")
    handle=document(f"{ROLE}/cr173-xxv/handle-cage/evidence.json")
    w=document(f"{ROLE}/cr173-xxv/w-seam/evidence.json")
    case=document(ATLAS+"cr172.json")
    a=document("docs/engineering/hardening-appliance-hallway/earline-head-cr173-scoop/evidence.json",HEAD_A)
    b=document("docs/architecture/inspectioning/one-working-machine/cr173-tail-b/loaded-rest/evidence.json",TAIL_B)
    guard=json.loads(guard_path.read_text())
    assert guard["source_revision"]==NATIVE and guard["result"]=="refused"
    assert guard["entered_lock"] is None and guard["material_turn"] is None
    assert "current signed Cross LOCK" in guard["reason"]
    door=document(f"{ROLE}/gallery-handle-cr161-xxv.json")["doors"][0]
    geometry=frames(loaded,handle,case,door)
    cloth=cloth_controls(loaded)
    rehearsal=correction_example(geometry,loaded["scoop"]["stationary_native_marks"])
    ordinary=ordinary_evidence(a,b)
    plot(geometry,cloth,rehearsal)
    evidence=dict(sources=SOURCES,frames=geometry,cloth=cloth,correction=rehearsal,
                  attributed_ordinary=ordinary,native_missing_lock_refusal=guard,
                  retained=dict(twelve_stages=loaded["rehearsal"],crossing_grouping=loaded["crossing"]["places"],
                  endpoints=loaded["crossing"]["endpoints"],six=loaded["crossing"]["six"],
                  measures=loaded["crossing"]["measures"],pins=loaded["retained"]["eight"],
                  hip_and_eye=loaded["receiver"]["held_flaps"],tip_adverse=loaded["retained"]["tip_adverse"],
                  OAG=w["OAG"],case_bar=dict(push=w["bar"]["push_exact_inverse"],
                  pull=w["bar"]["pull_exact_inverse"],separate_end_difference=w["bar"]["distinct_phase_max"]),
                  related_gaps=dict(bellows_civic=.968877445,hand_slate=.983,source="Gobbs #35 comment 7969600928",
                                    measured_same_contact=None)))
    (HERE/"evidence.json").write_text(json.dumps(evidence,indent=2,sort_keys=True)+"\n")


if __name__=="__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("guard_packet",type=Path)
    main(parser.parse_args().guard_packet)
