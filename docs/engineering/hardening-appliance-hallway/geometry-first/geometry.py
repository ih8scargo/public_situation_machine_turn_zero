"""Exact source relationships and finite negatives for the geometry-first charge."""
import json
import math
import sys

EPS = 1e-9


def sub(a, b):
    return [x-y for x,y in zip(a,b)]


def add(a, b):
    return [x+y for x,y in zip(a,b)]


def mul(p, s):
    return [x*s for x in p]


def B(p):
    x,y,z = p
    return [x+3,z+5.02,.4-y]


def Bv(p):
    x,y,z = p
    return [x,z,-y]


def signed(a, b):
    delta = sub(b,a)
    return {"A":[a,b], "B":[B(a),B(b)], "deltaA":delta, "deltaB":Bv(delta), "extent":math.hypot(*delta)}


def bounds(points):
    return [list(map(min,zip(*points))),list(map(max,zip(*points)))]


def margin(outer, inner):
    return [sub(inner[0],outer[0]),sub(outer[1],inner[1])]


def box_hit(a, b, interval):
    t0,t1 = 0.,1.
    for from_coord, delta, low, high in zip(a,sub(b,a),*interval):
        if abs(delta)<EPS:
            if not low-EPS <= from_coord <= high+EPS:
                return None
            continue
        u,v = sorted([(low-from_coord)/delta,(high-from_coord)/delta])
        t0,t1 = max(t0,u), min(t1,v)
        if t0 > t1:
            return None
    return {"entry":t0, "exit":t1, "atA":add(a,mul(sub(b,a),t0)), "atB":B(add(a,mul(sub(b,a),t0)))}


def plane_z(a,b,z):
    direction = sub(b,a)
    if abs(direction[2]) < EPS:
        return None
    t = (z-a[2])/direction[2]
    p = add(a,mul(direction,t))
    return {"t":t, "A":p, "B":B(p)}


def contains(interval, p):
    return all(lo-EPS <= x <= hi+EPS for x,lo,hi in zip(p,*interval))


def frame(raw, six):
    c = raw["corners"]
    return {"A":{"center":raw["center"],"basis":raw["basis"],"corners":c},
            "B":{"center":B(raw["center"]),"basis":list(map(Bv,raw["basis"])),"corners":list(map(B,c))},
            "SIX_margins_low_high":margin(six,bounds(c))}


def cube_faces(bounds_a):
    lo, hi = bounds_a
    rows = {}
    for axis, normal in enumerate("XYZ"):
        i,j = (axis+1)%3,(axis+2)%3
        for side in (1,-1):
            n = [0,0,0]
            n[axis] = side
            plane = hi[axis] if side==1 else lo[axis]
            uv = [(0,0),(1,0),(1,1),(0,1)] if side==1 else [(0,0),(0,1),(1,1),(1,0)]
            corners = []
            for u,v in uv:
                corner = list(lo)
                corner[axis] = plane
                corner[i],corner[j] = (hi[i] if u else lo[i]),(hi[j] if v else lo[j])
                corners.append(corner)
            rows[f"{normal}/{side}"] = {"A_corners":corners,"B_corners":list(map(B,corners)),
                                         "A_normal":n,"B_normal":Bv(n)}
    return rows


def main(n):
    eight,six = n["world"]["eight"],n["world"]["six"]
    ground = n["world"]["fixed"]["post"][0]
    table=n["table"]["finished_table"]
    eye,light=n["optics"]["eye"]["a"],n["optics"]["light"]["a"]
    cross=n["cross"]["point"]
    seam=n["four"]["seam"]
    cross_square=n["cross"]["paths"][0][:4]
    floor = [x for x in n["addresses"] if contains(six,x["center"])]
    assert len(floor)==216 and len(n["addresses"])==512

    def locate(p):
        xyz=[math.floor(a-b) for a,b in zip(p,eight[0])]
        return next(d for d in n["addresses"] if d["indices"]==xyz)

    cross_box=bounds(cross_square)
    cross_rays={}
    for key,a,b in [("Eye_to_Cross",eye,cross),("Eye_to_Table",eye,table),
                    ("Light_to_Table",light,table),("Eye_to_NINTH",eye,n["perch"]["origin"]),
                    ("NINTH_to_prepared_SEVENTH",n["perch"]["origin"],n["pocket"]["center"])]:
        hit=plane_z(a,b,cross[2])
        if hit:
            hit["inside_cross_square"]=contains(cross_box,hit["A"])
            hit["in_source_segment"]=0<=hit["t"]<=1
        cross_rays[key]={"course":signed(a,b), "plane":hit,
            "monitor":box_hit(a,b,n["stock"]["cb:monitor"]["bounds"]),
            "glass":box_hit(a,b,n["stock"]["cb:glass"]["bounds"])}
    assert cross_rays["Eye_to_Cross"]["monitor"]["entry"]<1
    assert cross_rays["Eye_to_Table"]["plane"]["t"]>1
    assert not cross_rays["Light_to_Table"]["plane"]["inside_cross_square"]

    radius=n["rail"]["radius"]
    original=n["rail"]["original"]
    rail=n["rail"]["rail"][-1]["point"]
    portals=[]
    for corners in n["perch"]["aperture"]:
        lo,hi=bounds(corners)
        center=mul(add(lo,hi),.5)
        p=plane_z(rail,original,center[2])
        axes_margin=[min(p["A"][i]-lo[i],hi[i]-p["A"][i])-radius for i in [0,1]]
        portals.append({"A_corners":corners,"B_corners":list(map(B,corners)),
            "original_COB_plane_depth":original[2]-center[2],
            "rail_center_plane_incidence":p,"radial_margins":axes_margin,
            "centered_gauge_margins":[(hi[i]-lo[i])/2-radius for i in [0,1]]})
    assert all(min(row["radial_margins"])<0 for row in portals)

    # Distinguish the appointed orthogonal unit-pair diagonal from native oblique UP + OUT.
    up,out = n["axes"]["up"], n["axes"]["out"]
    pivot = [3,1.1,-1]
    bridges = {
        "Bar_positive": signed(pivot,add(pivot,[0,1,1])),
        "Bar_negative": signed(pivot,add(pivot,[0,1,-1])),
        "orthogonal_FOR_HERE_bridge": signed([3,.65,-2.5],[3,1.65,-1.5]),
        "registered_UP_plus_OUT_comparison": signed(pivot,add(pivot,add(up,out)))
    }
    assert all(abs(bridges[k]["extent"]-math.sqrt(2))<EPS for k in ("Bar_positive","Bar_negative","orthogonal_FOR_HERE_bridge"))
    assert abs(bridges["registered_UP_plus_OUT_comparison"]["extent"]-math.sqrt(2))>.4

    frames={k:frame(n["four"][k],six) for k in ("here","monitor","staging")}
    frames["historical"]=frame(n["historical_four"],six)
    assert all(min(*x["SIX_margins_low_high"][0],*x["SIX_margins_low_high"][1])<0 for x in frames.values())
    return {"census":n["census"], "envelopes":{"EIGHT":{"boundsA":eight,"faces":cube_faces(eight)},
        "SIX":{"boundsA":six,"faces":cube_faces(six), "EIGHT_margins_low_high":margin(eight,six),
               "whole_cells":{"count":len(floor),"first":floor[0]["id"],"last":floor[-1]["id"]}},
        "four":frames},"elected_addresses": {k:locate(v) for k,v in {"Groundward":ground,"Cross":cross,"Table":table}.items()},
        "cross":{"centerA":cross,"centerB":B(cross),"TWO_faceA":cross_square,"TWO_faceB":list(map(B,cross_square)),
            "normalA":[0,0,1],"normalB":[0,1,0],"working_seam":signed(*seam),"short_bar":signed(*n["reference"]["bar"]),
            "shell_working_seam":signed(*n["reference"]["seam"]),
            "native":n["cross"]["registeredAddress"],"rays":cross_rays},"eye":eye,"light":light,
        "pocket":n["pocket"],"screen_offset_antecedents":bridges,
        "COB":{"A":original,"B":B(original),"radius":radius,"rays":portals, "observed_globe":n["rail"]["source"],"mounted_tunnel_binding":None},
        "ZERO_to_THREE_source":signed(ground,table),
        "THREE_to_ZERO_source":signed(table,ground),
        "ZERO_to_THREE_is_one_occupied_path":False}


print(json.dumps(main(json.load(sys.stdin)),indent=2,sort_keys=True))
