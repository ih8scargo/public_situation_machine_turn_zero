"""Reproduce CR-293's exact-reference, finite-display and reciprocal tests."""
import argparse
import json
import math
import runpy
from fractions import Fraction as F
from html import escape
from pathlib import Path

ROOT=Path(__file__).resolve().parent
DATA=ROOT/"cr293-pre-referencing.json"
ART=ROOT/"cr293-pre-referencing.svg"
GEO=runpy.run_path(str(ROOT/"closing-register.py"))
add,sub,scale,turn,signed=(GEO[key] for key in ("add","sub","scale","turn","signed"))
PX=.554
O=(F(0),F(0))
P=(F(".0375"),F("-.020"))
SLOPE=F(".025")-F(".075")*F(7,23)


def screen(point, folded=False, depth=0):
    a,b=point
    if folded:
        return 406+37*a+14*b,120-27*b-140*depth
    return 406+37*a+14*b,120-27*b


def native(screen_point):
    x,y=screen_point
    b=(120-y)/27
    return (x-406-14*b)/37,b


def head(t):
    return F(".075"),F("-.025")+t*SLOPE


def references():
    t_order=[F(0),F(1,2),F(1),F(1,2),F(0)]
    edge=(screen(head(F(1,2)))[0]+screen(head(F(1)))[0])/2
    sp=screen(P)
    intended=[screen(head(t)) for t in t_order]
    retained = intended[0]
    rounded=tuple(round(float(value)*PX) for value in retained)
    rounded_start=rounded
    rows=[]
    for k,(t,desired) in enumerate(zip(t_order,intended)):
        q=head(t)
        plane_fraction=min(F(1),(edge-sp[0])/(desired[0]-sp[0]))
        clipped=tuple(a+plane_fraction*(b-a) for a,b in zip(sp,desired))
        rest=tuple(a-b for a,b in zip(desired,clipped))
        committed=tuple(map(float,(q[0]-native(clipped)[0],q[1]-native(clipped)[1])))
        if k:
            last=intended[k-1]
            advanced=tuple(a+c-b for a,b,c in zip(retained,last,desired))
            retained=min(advanced[0],edge),advanced[1]
            rounded=tuple(round(a+float(c-b)*PX) for a,b,c in zip(rounded,last,desired))
        projected=[float(i) for i in desired]
        native_gap=math.dist(P,q)
        three_gap=math.hypot(native_gap,.005)
        comparison={"address":float(t),"exact_native":[str(i) for i in q],"native":list(map(float,q)),
                    "display":projected,"depth_carry_separately":[.390,.395],"flat_native_gap":native_gap,
                    "separate_depth_gap":.005,"calculated_three_component_gap":three_gap}
        comparison.update({"bisector_degrees":.5*(math.degrees(math.atan2(-P[1],P[0]))+
                                             math.degrees(math.atan2(-q[1],q[0]))),
                           "signed_edge_correction":float(-F(".080")-F(".150")*q[1]/q[0]),
                           "intrinsic_gap":math.dist(sp,desired),"gap_css_at_point_554":math.dist(sp,desired)*PX,
                           "folded_equal_depth":math.dist(screen(P,True),screen(q,True)),
                           "folded_at_referenced_depths":math.dist(screen(P,True,F(".390")),screen(q,True,F(".395"))),
                           "visible_path_fraction":float(plane_fraction),
                           "display_boundary":"intrinsic right crop" if plane_fraction<1 else None,
                           "surface_boundary":None,"visible":list(map(float,clipped)),
                           "signed_remainder_intrinsic":list(map(float,rest)),
                           "signed_remainder_native_flat":committed,
                           "rounded_css": [round(float(value)*PX) for value in desired],
                           "rounded_accumulator_css":rounded,
                           "clipped_accumulator":list(map(float,retained)),
                           "inverse_of_intended_recovers_same_reference":native(desired)==q,
                           "material_receipt":None})
        rows.append(comparison)
    assert all(r["inverse_of_intended_recovers_same_reference"] for r in rows)
    assert [r["display_boundary"] is not None for r in rows]==[False,False,True,False,False]
    assert rows[0]["native"]==rows[-1]["native"] and rows[0]["display"]==rows[-1]["display"]
    for r,v,a in zip(rows,(1.324398,1.336899,1.350093,1.336899,1.324398),
                    (23.253718,22.878439,22.5,22.878439,23.253718)):
        assert abs(r["intrinsic_gap"]-v)<1e-6
        assert abs(r["bisector_degrees"]-a)<1e-6
    accumulated_error=tuple(b-a for a,b in zip(intended[0],retained))
    return {"origin":list(map(float,O)),"tail":list(map(float,P)),"flat_tail_pixel":list(map(float,sp)),
            "flat_o_to_p_extent":math.dist(O,P),"flat_o_to_p_pixels":math.dist(screen(O),sp),
            "phases":rows,"exact_limit":[str(edge),float(edge)],
            "exact_reference_return_error":0,"accumulated_clipped_return_pixel_error":list(map(float,accumulated_error)),
            "accumulated_clipped_return_flat_native_error":[float(x-y) for x,y in zip(native(retained),head(0))],
            "rounded_accumulator_start_css":rounded_start,
            "rounded_accumulator_return_css":rounded,
            "rounded_return_error_to_exact_css":[x-float(y)*PX for x,y in zip(rounded,intended[0])],
            "exact_max_display_step_css":math.dist(intended[0],intended[2])*PX,
            "ordered_inverse":"Remove display translation and scale, invert the full-rank flat map for the intended reference.",
            "rank_control":"Flat matrix determinant is -999. A display with collapsed Across has rank one. Preserve last valid bearing.",
            "viewport_scope":"Detached right crop chosen between the HALF and ONE projected endpoints. No material surface is placed."}


def pivots(record):
    base=record["native_cut"]
    agar=base["agar"]
    older=record["station_25_agar"]
    right=[1,0,0]
    normal=[0,0,1]
    table=base["table"]["finished_table"]
    radius=base["table"]["radius"]
    marker=add(table,[radius/math.sqrt(2),0,radius/math.sqrt(2)])
    first=lambda p,amount=-90:turn(p,table,right,amount)
    second=lambda p,amount=22.5:turn(p,table,normal,amount)
    candidates={"reference_only":marker,"pivot_X_only":first(marker),"pivot_Z_only":second(marker),
                "X_then_Z":second(first(marker)),"Z_then_X":first(second(marker)),
                "opposed_X":first(marker,90)}
    reverted=first(second(candidates["X_then_Z"],-22.5),90)
    wrong=second(first(candidates["X_then_Z"],90),-22.5)
    assert math.dist(marker,reverted)<1e-9 and math.dist(wrong,marker)>1e-9
    return {"control_scope":"Detached Table-quarter marker comparison. The common supported PITTONING hinge remains NIL.",
            "center":signed([table]),"radius":radius,"axis_X":right,"axis_Z":normal,
            "poses":{name:signed([point]) for name,point in candidates.items()},
            "fixed_center":all(math.dist(f(table),table)<1e-9 for f in (first,second)),
            "point_order_residual":math.dist(candidates["X_then_Z"],candidates["Z_then_X"]),
            "inverse":signed([candidates["X_then_Z"],second(candidates["X_then_Z"],-22.5),reverted]),
            "inverse_residual":math.dist(marker,reverted),"wrong_inverse_residual":math.dist(marker,wrong),
            "negative_table_plane_controls":{
                name:point[1]-table[1] for name,point in candidates.items() if point[1]<table[1]
            },"installed_degree_of_freedom":None,"loaded_interference":None,
            "prior_ratio":{"source":"CR-173 native referencing · registered Bar station zero",
                           "c":3.318600686,"q":0,"c_over_c_plus_q":1,"recovered_q":0,
                           "same_occurrence_gauge_q":None},
            "earlier_perpendiculars":older["perpendiculars"],
            "earlier_prepared_terminal_gap":older["terminal_gap"],
            "earlier_prepared_axis_separation":older["axis_separation"],
            "native_Agar_canonical":agar["A"]["detent"],
            "native_Agar_reciprocal":agar["B"]["detent"]}


def recurrence(record):
    base=record["native_cut"]
    rows={}
    for name,pair in base["arrangements"].items():
        clearance=pair["translation_clear"]
        placed=pair["poses"]["standing"]
        approach=pair["poses"]["incoming"]
        rows[name]={"prepared_placement_parent":pair["parent"],"separate_adjacent_address":pair["incoming_pocket"],
                    "preceding_furnishing":{"reference":pair["standing_pocket"],"required":"same Holding and FIRST",
                                            "bound_material_receipt":None,"sourceFile":None,"term":None},
                    "placement_offset":pair["offset"],"carrier_clear":clearance,
                    "travel_contact_interval":pair["contact_interval"],"installed_clear":None,
                    "a_b_inverse_max":max(approach["inverse_residual"],placed["inverse_residual"]),
                    "standing_carrier":placed["address"],"incoming_carrier":approach["address"]}
    assert rows["alongside"]["prepared_placement_parent"] is None
    assert rows["within"]["prepared_placement_parent"]==base["pockets"][0]["key"]
    return {"previews":rows,"centres":signed([p["center"] for p in base["pockets"]]),
            "pocket_depth_difference":math.dist(*(p["center"] for p in base["pockets"])),
            "after_prepared":"The same directed FIRST guards actual SECOND. Arrangement is a prepared read.",
            "wharf":{"a_chart_public_fixture_file_read":True,"b_chart_separate_fixture_file_read":True,
                     "peer_presence_permission_receipt":None,"peer_acquisition":None,
                     "availability":"Local Gallery and File safeguards observed. No Wharf grant linked to these occurrences."}}


def centered_surveys(record):
    source=json.loads((ROOT/"cr293-eight-roomings.json").read_text())["measured"]["roomings"]["rows"]
    unit,dot,vec=(GEO[key] for key in ("unit","dot","vec"))
    cross=GEO["helpers"]["cross"]
    viewports=((1440,900),(390,844),(900,900))
    matrix=[]
    for door in source:
        p1,p2=door["same_sightline_from_fixed_eye"]["pocket_centres"]["A"]
        rays=[sub(p,[3,1.63,-3]) for p in (p1,p2)]
        forward=unit(rays[0])
        right=unit(cross(forward,[0,1,0]))
        up=cross(right,forward)
        points=[]
        for ray in rays:
            distance=dot(ray,forward)
            assert distance>0
            points.append({"depth":distance,"direction_A":unit(ray),"direction_B":vec(unit(ray)),
                           "centred_view_components":[dot(ray,right)/distance,dot(ray,up)/distance]})
        assert max(abs(v) for point in points for v in point["centred_view_components"])<1e-9
        for route in door["from_all_eight"]:
            assert route["inverse"]["inverse_residual"]<1e-9
            matrix.append({"from":route["from"],"toward":route["toward"],"source_centres":points,
                           "analytical_viewport_centers":[[w/2,h/2] for w,h in viewports]})
    actual=record["ordinary"]["depth_and_browse"]
    clips=[row["id"] for row in actual[-1]["depthWitness"]
           if "TABLE Camera aimed at Door: ONE clipped" in row["depthLabels"]["ONE"]]
    assert clips==["ROOMING/01","ROOMING/02","ROOMING/07","ROOMING/08"]
    assert len(matrix)==64
    return {"scope":"Analytical centred rays at three viewport sizes. Connected readback is separately recorded.",
            "views":viewports,"comparisons":matrix,"live_table_camera_one_clipped_wide":clips}


def draw(data):
    items=[]
    navy="#18363c"; teal="#12665d"; red="#a6412c"; mint="#eaf3ec"; gold="#8a6322"
    def txt(x,y,value,size=13,color=navy,bold=False):
        w=700 if bold else 400
        items.append(f'<text x="{x}" y="{y}" fill="{color}" font-size="{size}" font-weight="{w}">{escape(value)}</text>')
    def line(a,b,color,width=2,dash=False):
        stroke=' stroke-dasharray="6 4"' if dash else ""
        items.append(f'<path d="M {a[0]:.2f} {a[1]:.2f} L {b[0]:.2f} {b[1]:.2f}" fill="none" stroke="{color}" stroke-width="{width}"{stroke}/>')
    def rect(x,y,w,h,color):
        items.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="8" fill="{color}" stroke="#c7d8cf"/>')
    def mark(p,color,op=4):
        items.append(f'<circle cx="{p[0]:.2f}" cy="{p[1]:.2f}" r="{op}" fill="{color}" stroke="#fffdf7" />')

    txt(34,38,"CR-293  /  STATION 25  /  PRE-REFERENCING THROUGH FIVE",13,teal,True)
    txt(34,75,"Keep the exact reference through the display limit",31,navy,True)
    rect(32,110,570,315,"#fffdf7")
    rect(618,110,570,315,"#fffdf7")
    rect(32,446,570,300,"#fffdf7")
    rect(618,446,570,300,"#fffdf7")
    txt(55,145,"Plan · the same filed P",21,navy,True)
    txt(55,167,"Along and Across are source EX-TENTS. Native gap shrinks.",13)
    rows=data["references"]["phases"]
    project=lambda p:(105+5100*p[0],282-3200*(-p[1]))
    o=project([0,0])
    tail=project(data["references"]["tail"])
    line(o,tail,teal)
    mark(o,teal)
    mark(tail,teal)
    txt(o[0]-14,o[1]+24,"O",13,teal,True)
    txt(tail[0]-22,tail[1]+23,"P",13,teal,True)
    for r in rows[:3]:
        point=project(r["native"])
        line(tail,point,gold,1)
        mark(point,gold,3)
    txt(499,214,"Q 0 → ½ → 1",12,gold,True)
    txt(55,332,"P→Q .037831865 → .037703606 → .037606339",13,navy,True)
    txt(55,359,"Q returns through the same HALF and ZERO.",13)
    txt(55,385,"These are exact prepared points. The original File owns its separate Point.",12)

    txt(641,145,"Depth · the separated marks",21,navy,True)
    txt(641,167,"The filed depth offset is .005 EX-TENT.",13)
    line((704,282),(1094,282),teal)
    line((704,214),(1094,214),gold)
    mark((795,282),teal)
    mark((1000,214),gold)
    txt(702,306,"P · TAIL depth .390",13,teal,True)
    txt(931,199,"Q · HEAD depth .395",13,gold,True)
    txt(641,355,"A projected crossing needs two source-backed finite segments.",13)
    txt(641,381,"Shared material point, JOINED-I and mounted Light remain NIL.",12,red)

    txt(55,482,"Eye projection · exact aim and clipping",21,navy,True)
    txt(55,507,"Detached right crop at an explicit display coordinate.",13)
    panel=lambda p:(124+233*(p[0]-407.10),640-750*(p[1]-120.60))
    sp=panel(data["references"]["flat_tail_pixel"])
    edge=panel([data["references"]["exact_limit"][1],120.6])[0]
    line((edge,538),(edge,680),red,1)
    for r in rows[:3]:
        visible=panel(r["visible"])
        intended=panel(r["display"])
        line(sp,visible,teal,1)
        if r["display_boundary"]:
            line(visible,intended,red,2,True)
            mark(intended,red)
    mark(sp,teal)
    mark(panel(rows[-3]["visible"]),gold)
    txt(379,551,"Right crop",12,red,True)
    txt(55,720,"Retain the unrounded intended point. Label the visible edge witness.",12)

    txt(641,482,"Reciprocal · return in reverse order",21,navy,True)
    txt(641,508,"Prepared Table quadrant, exact held center.",13)
    txt(641,554,"Forward   X −90° → Z +22.5°",16,teal,True)
    txt(641,588,"Inverse    Z −22.5° → X +90°",16,teal,True)
    txt(641,638,"The opposite order lands on a different marked point.",13)
    txt(641,669,"ALONGSIDE carries FIRST even with placement parent NIL.",13)
    txt(641,700,"Mounted support and the elected material TURN retain their own gates.",12)
    return ('<svg xmlns="http://www.w3.org/2000/svg" width="1220" height="778" viewBox="0 0 1220 778" role="img" aria-labelledby="title">'
            '<title id="title">CR-293 exact reference and display limit</title><style>text{font-family:system-ui,sans-serif}</style>'
            f'<rect width="1220" height="778" fill="{mint}"/>'+"\n".join(items)+"</svg>\n")


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check",action="store_true")
    args=parser.parse_args()
    record=json.loads(DATA.read_text())
    computed={"references":references(),"pivot_controls":pivots(record),
              "prepared_recurrence":recurrence(record),"centred_surveys":centered_surveys(record)}
    record["computed"]=computed
    illustration=draw(computed)
    content=json.dumps(record,ensure_ascii=False,indent=2,sort_keys=True)+"\n"
    if args.check:
        assert DATA.read_text()==content,"Reference data changed"
        assert ART.read_text()==illustration,"Reference plate changed"
    else:
        DATA.write_text(content)
        ART.write_text(illustration)
    print("Five exact detent positions · retained display aim · signed pivot and Pocket recurrence controls")


if __name__=="__main__":
    main()
