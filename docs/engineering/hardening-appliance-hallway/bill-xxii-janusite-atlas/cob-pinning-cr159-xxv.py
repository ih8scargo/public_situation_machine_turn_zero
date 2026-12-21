"""Independently replay CR-159 B-first endpoint, finite aperture and WHERE comparisons."""
import argparse
import json
import math
from pathlib import Path

TOLERANCE=1e-9
G=[3,0,-3]
SEAT=[3,1,-3]
W=[3,2.4,-1]
LEFT=[1,2.4,-1]
RIGHT=[5,2.4,-1]


def add(a,b):
    return [x+y for x,y in zip(a,b,strict=True)]


def sub(a,b):
    return [x-y for x,y in zip(a,b,strict=True)]


def scale(a,k):
    return [x*k for x in a]


def dot(a,b):
    return sum(x*y for x,y in zip(a,b,strict=True))


def vector_b(a):
    x,y,z=a
    return [x,z,-y]


def point_b(a):
    return add(vector_b(a),[3,5.02,.40])


def inverse(b):
    x,y,z=sub(b,[3,5.02,.40])
    return [x,-z,y]


def metrics(a,b):
    return {"signed_delta":sub(b,a),"extent":math.dist(a,b)}


def unit(a):
    return scale(a,1/math.hypot(*a))


def cross(a,b):
    u,v,w=a
    x,y,z=b
    return [v*z-w*y,w*x-u*z,u*y-v*x]


def near(a,b):
    return math.dist(a,b)<TOLERANCE


def register(point):
    return {"A":point,"B":point_b(point),"plan_XZ":point[0::2],
            "elevation_XY":point[:2],"transverse_facing_X_Y_depth_Z":point}


def oriented_cut(corners,origin,direction):
    start,east,_,north=corners
    u=sub(east,start)
    v=sub(north,start)
    n=unit(cross(u,v))
    incidence=dot(direction,n)
    if abs(incidence)<TOLERANCE:
        return {"status":"parallel","normal":n,"signed_incidence":incidence,
                "signed_plane_offset":dot(sub(origin,start),n)}
    t=dot(sub(start,origin),n)/incidence
    point=add(origin,scale(direction,t))
    offset=sub(point,start)
    uv=[dot(offset,edge)/dot(edge,edge) for edge in (u,v)]
    margin=min(uv[0],uv[1],1-uv[0],1-uv[1])
    return {"status":"plane intersection","t":t,"point":point,"UV":uv,
            "inside":margin>=-TOLERANCE,"margin_on_unit_face":margin,
            "signed_incidence":incidence,"normal":n,"on_unit_segment":0<=t<=1}


def collar_pair(a,b):
    xt="xtTowardYt"
    reverse="ytToXt"
    onward="ytTowardYt"
    for key in (xt,reverse,onward):
        assert all(near(inverse(q),p) for p,q in zip(a[key],b[key],strict=True))
    assert a[reverse]==list(reversed(a[xt])) and b[reverse]==list(reversed(b[xt]))
    direction=sub(a[xt][1],a[xt][0])
    continuation=sub(a[onward][1],a[onward][0])
    assert near(direction,continuation)
    assert abs(math.hypot(*direction)-6)<TOLERANCE
    p_b=b[reverse][0]
    p=inverse(p_b)
    old=b[onward][0]
    assert near(p,a[xt][1])
    gap_b=sub(old,p_b)
    expected=[p,add(p,direction)]
    joined={"A":expected,"B":list(map(point_b,expected))}
    assert near(inverse(joined["B"][0]),p)
    changed_bearing=scale(unit(add(unit(direction),[.01,0,0])),6)
    return {"A_lines":{key:a[key] for key in (xt,reverse,onward)},
            "B_lines":{key:b[key] for key in (xt,reverse,onward)},
            "pocket":a["pocket"],"aperture_bearing":a["apertureBearing"],
            "openedAt":a.get("openedAt"),"P":{"B":p_b,"A_recovered_from_B":p},
            "continuation_start_residual_B":gap_b,"continuation_start_residual_A":sub(a[onward][0],p),
            "continuation_start_distance":math.hypot(*gap_b),
            "direction_residual":math.dist(direction,continuation),
            "appointed_PRETEND":joined,"installed_P":None,
            "wrong_terminal_monitor_YT_B_residual":sub(point_b(RIGHT),p_b),
            "wrong_terminal_monitor_YT_distance":math.dist(point_b(RIGHT),p_b),
            "same_length_changed_bearing_residual":math.dist(changed_bearing,direction),
            "retained_pin":a["pinning"]}


def optical_register(data,near_datum):
    a=data["reference"]["aperture"]["A"]
    face_names=("near","far","slate","monitor_near","monitor_far","reliable_four")
    faces={key:a["faces"][key]["corners"] for key in face_names}
    ground=load("priv/grounding/nineteenth-registration.json")["planes"][0]["boundary"][:4]
    faces["grounded-HERE"]=ground
    faces["constitutional-HERE"]=load("priv/grounding/nineteenth-registration.json")["planes"][1]["boundary"][:4]
    for row in data["reference"]["world"]["charts"]["A"][:2]:
        faces["NINTH "+row["label"]]=row["frame"]["corners"]
    rays={name:{"origin":row["origin"],"direction":row["direction"],"length_convention":"unit ray; finite mounted length held"}
          for name,row in a["rays"].items()}
    voicing=[3,1.568,-2.957]
    vnext=[3,1.5,-3.055]
    rays["Voicing first leg"]={"origin":voicing,"direction":sub(vnext,voicing),"length_convention":"finite source segment; valid interval [0,1]"}
    table_camera=[6,6,-2]
    camera_target=[6,3.02,-2]
    rays["fixed Table Camera datum comparison"]={"origin":table_camera,"direction":sub(camera_target,table_camera),
        "length_convention":"derived line from historical fixed Camera toward its Table; no asserted Eye authority"}
    tests={}
    for label,points in faces.items():
        tests[label]={}
        for name,ray in rays.items():
            hit=oriented_cut(points,ray["origin"],ray["direction"])
            b=oriented_cut(list(map(point_b,points)),point_b(ray["origin"]),vector_b(ray["direction"]))
            reverse=oriented_cut(points,ray["origin"],scale(ray["direction"],-1))
            if "point" in hit:
                assert near(point_b(hit["point"]),b["point"])
                assert abs(hit["t"]-b["t"])<TOLERANCE and abs(hit["t"]+reverse["t"])<TOLERANCE
            tests[label][name]={"A":hit,"B":b,"opposite_direction_from_same_origin":reverse}
    pane=a["faces"]["near"]
    assert not tests["near"]["eye"]["A"]["inside"]
    assert not tests["grounded-HERE"]["light"]["A"]["inside"]
    eye=a["rays"]["eye"]["origin"]
    projected=[add(eye,scale(sub(p,eye),-eye[1]/(p[1]-eye[1]))) for p in pane["corners"]]
    center=[sum(values)/4 for values in zip(*pane["corners"],strict=True)]
    down=[add(G,vector_b(sub(p,center))) for p in pane["corners"]]
    for p,q in zip(pane["corners"],down,strict=True):
        x,y,z=sub(q,G)
        assert near(add(center,[x,-z,y]),p)
    assert all(abs(point[1])<TOLERANCE for point in down)
    assert abs(math.dist(down[0],down[1])*math.dist(down[1],down[2])-2.08)<TOLERANCE
    return {"A_rays":rays,"faces_A":faces,"faces_B":{name:list(map(point_b,face)) for name,face in faces.items()},
            "finite_tests":tests,"historical_named_reference":near_datum,
            "literal_c-pane-near":{"four_ordered_corners":pane["corners"],"width":pane["width"],"height":pane["height"],
              "area":pane["width"]*pane["height"],"normal_depth_to_far":abs(pane["native_depth"]-a["faces"]["far"]["native_depth"]),
              "PRETEND_rigid_down_over_groundward":{"origin":center,"target":G,"rotation":"minus 90 degrees about +X",
              "A_ordered_ground_corners":down,"B_ordered_ground_corners":list(map(point_b,down)),"retained_region_area":2.08,"elected_spatial_receiver":None},
              "eye_to_ground_back_projection":projected,"every_eye_perspective_ground_intersection_backward":all(p[1]>eye[1] for p in pane["corners"])}}


def load(path):
    return json.loads(Path(path).read_text())


def evaluate(data, archived_mark):
    cases={}
    for phase in ("at_rest","acquired_first","retained_second"):
        a,b=[data[phase][chart] for chart in ("A","B")]
        cases[phase]={mode:collar_pair(a[mode],b[mode]) for mode in ("prospective","ordinary","retained") if a[mode]}
        cases[phase]["native_turn_identity"]=a["now"]
        cases[phase]["Stringing"]=a["stringing"]
    for bearing,row in data["bearing_controls"].items():
        cases["bearing_"+bearing]=collar_pair(row["A"],row["B"])
    assert abs(cases["retained_second"]["retained"]["continuation_start_distance"]-6)<TOLERANCE
    assert all(cases["bearing_"+b]["direction_residual"]<TOLERANCE for b in ("0","9","24","-24"))

    old=load("docs/engineering/hardening-appliance-hallway/gobbs-cr143-framing/ordinary.json")
    history=[]
    original_opening=old["turns"][0]
    for row in old["turns"]:
        reference=next(t for t in old["turns"] if t["turn"]==row["tunnel"]["openedAt"])
        a,_,_,d=reference["corners"]
        yt=unit(sub(d,a))
        pin=reference["pin"]
        terminal=reference["terminal"]
        p=add(pin,scale(yt,6))
        history.append({"turn":row["turn"],"openedAt":reference["turn"],"ordered_opening_YT_basis":yt,
                        "opening_pin":register(pin),"opening_terminal":register(terminal),
                        "P":register(p),"B_gap":sub(point_b(terminal),point_b(p)),
                        "current_row_terminal":row["terminal"],"current_row_pin":row["pin"],
                        "retains_first_opening":reference["turn"]==original_opening["turn"]})

    marking=load(archived_mark)["synthetic_restep"]
    assert marking["turn"]==1 and near(marking["writing"]["A"],LEFT)
    assert all(near(point_b(a),b) and near(inverse(b),a) for a,b in zip(marking["signedCorners"]["A"],marking["signedCorners"]["B"],strict=True))
    assert marking["authored_marks"]["count"]==31
    for item in data["whole"]["prepared_then_filed"]:
        assert item["locked"]==item["filed"]

    reliable=load("priv/grounding/nineteenth-registration.json")
    ground=reliable["planes"][0]
    near_source=load("docs/architecture/inspectioning/one-working-machine/fourteenth-geometry-authority.json")["seam"]
    pretend_shift=sub(SEAT,W)
    body_end=add(SEAT,[0,1,1])
    scale_legs=[near_source["comparisonFrom"],W,near_source["comparisonToward"]]
    assert all(abs(math.dist(a,b)-1.5)<TOLERANCE for a,b in zip(scale_legs,scale_legs[1:]))
    return {"build":data["build"],"endpoints":cases,"historical_retained_opening":history,
      "geometry":{
       "grounded_four":ground,"reliable_roundabout_squares":data["reliable"],
       "fixed_datums":{name:register(p) for name,p in {"ground":G,"seat":SEAT,"Monitor_CENTER":W,"writing_LEFT":LEFT,
                         "Monitor_YT":RIGHT,"neutral_Eye":[3,1.63,-3],"Light":[3,3.63,-1],"working_Bar_K":[3,1.1,-1]}.items()},
       "Monitor_ONE_PRETEND":{"from":register(G),"toward":register(SEAT),"translation_for_prepared_Monitor":pretend_shift,
          "inverse_translation":scale(pretend_shift,-1),"actual_Monitor_origin":register(W),"status":"Seat-height anchored comparison, no physical movement",
          "Monitor_stock_lower_edge_y":1.50,"Monitor_stock_center_y":2.40,"K_to_W":1.30},
       "paired_1_50":{"source":"fourteenth-geometry-authority.json#/seam/comparisonFrom/comparisonToward and CR-134 allocation",
          "A":[register(p) for p in scale_legs],"B_first":[point_b(p) for p in reversed(scale_legs)],
          "axis_A":[0,0,1],"axis_B":[0,1,0],"intervals_about_center":[[-1.5,0],[0,1.5]],
          "allocation_to_actual_Holding":None},
       "body":{
          "native":data["reference"]["chair"],"body_sqrt_2_leg":list(map(register,[SEAT,body_end])),
          "basis_source":"CR-148 Seat ONE then +UP ONE and seated +OUT ONE",
          "displacement_A":[0,1,1],"oag_coefficients_A":[0,0,math.sqrt(2)],
          "reverse_oag_coefficients_A":[0,0,-math.sqrt(2)],
          "body_sqrt_2_extent":math.dist(SEAT,body_end),
          "monitor_plane_on_extended_body_leg":oriented_cut(data["reliable"]["monitor"]["corners"],SEAT,[0,1,1]),
          "actual_Body_Model_to_P":None},
       "apertures_and_lines":optical_register(data,near_source)},
      "where":{"ordinary_in_memory":data["whole"],"fresh_read":data["reference"]["read_head"],
         "historical_authorized_Akimbo_synthetic":{key:marking[key] for key in (
            "turn","address","basis","optical","signedCorners","writing","authored_marks",
            "refusals_verified","second_owner_standing_retained")},
         "new_CR159_connected_lock_or_Center_PINNING_verified":False}}


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("native")
    parser.add_argument("archived_mark")
    parser.add_argument("output",type=Path)
    args=parser.parse_args()
    result=evaluate(load(args.native),args.archived_mark)
    args.output.write_text(json.dumps(result,ensure_ascii=False,sort_keys=True,indent=1)+"\n")
    print("Signed endpoint/inverse, retained opening, finite aperture tests and locked WHERE controls reproduced.")


if __name__=="__main__":
    main()
