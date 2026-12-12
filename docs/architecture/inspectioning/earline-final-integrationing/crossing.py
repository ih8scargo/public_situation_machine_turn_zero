#!/usr/bin/env python3
"""Independently evaluate the measured historical phase and exact angular controls."""
import json
from math import acos, degrees, dist, sqrt
import subprocess

BILL = "a358a0094f111db451b684bff080e6a872a6d625"
PATH = "docs/engineering/hardening-appliance-hallway/one-appliance/conjoint-surfacing/native.json"


def vector(a, b):
    return [x-y for x,y in zip(a,b,strict=True)]


def dot(a,b):
    return sum(x*y for x,y in zip(a,b,strict=True))


def cross(a,b):
    return [a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]]


def linear(o,t,d):
    return [x+t*y for x,y in zip(o,d,strict=True)]


def relative_b(a):
    x,y,z=a
    return [x,z,-y]


def point_b(a):
    return linear([3,5.02,.4],1,relative_b(a))


def incidence(corners,origin,direction):
    low,right,_,upper=corners
    u,v=vector(right,low),vector(upper,low)
    normal=cross(u,v)
    t=dot(normal,vector(low,origin))/dot(normal,direction)
    point=linear(origin,t,direction)
    delta=vector(point,low)
    ab=dot(u,v)
    uu,vv=dot(u,u),dot(v,v)
    den=uu*vv-ab*ab
    coords=[(vv*dot(delta,u)-ab*dot(delta,v))/den,(uu*dot(delta,v)-ab*dot(delta,u))/den]
    return {"parameter":t,"point":point,"uv":coords,
            "finite_forward":t>0 and all(0<=q<=1 for q in coords),
            "v_overrun_extent":max(0,coords[1]-1)*sqrt(vv)}


def main():
    native=json.loads(subprocess.check_output(["git","show",f"{BILL}:{PATH}"]))
    crossing=native["crossing"]
    instrument=crossing["on_on_instrument"]
    corners=instrument["crossing"]["corners"]
    rays=[]
    for office in ("eye","light"):
        original=instrument[office]
        a=incidence(corners,original["origin"],original["direction"])
        b=incidence([point_b(p) for p in corners],point_b(original["origin"]),relative_b(original["direction"]))
        assert dist(a["uv"],original["hit"]["uv"])<1e-12
        assert dist(a["uv"],b["uv"])<1e-12
        assert abs(a["parameter"]-original["hit"]["parameter"])<1e-12
        assert dist(point_b(a["point"]),b["point"])<1e-12
        assert a["finite_forward"]==b["finite_forward"]==(office=="eye")
        rays.append({"office":office,"origin_a":original["origin"],"direction_a":original["direction"],
                     "closed_a":a,"closed_b":b,"opened_source_witness":None})

    crosses=[]
    for identity,registered in crossing["native_branches"].items():
        for chart in ("a","b"):
            (a,b),(c,d)=registered[chart]["branches"]
            u,v=vector(b,a),vector(d,c)
            middle_u=linear(a,.5,u); middle_v=linear(c,.5,v)
            angle=degrees(acos(dot(u,v)/sqrt(dot(u,u)*dot(v,v))))
            assert dist(middle_u,middle_v)<1e-12 and abs(angle-90)<1e-12
            crosses.append({"source":identity,"chart":chart,"midpoint":middle_u,"angle_degrees":angle})

    tangent=[1/sqrt(3)]*3
    transverse=[-1/sqrt(2),1/sqrt(2),0]
    third=cross(tangent,transverse)
    # A half-turn about unit a maps p to 2*a*(a·p)-p.
    def roll(p):
        return vector([2*dot(tangent,p)*q for q in tangent],p)
    def det(columns):
        a,b,c=columns
        return dot(a,cross(b,c))
    before=[tangent,transverse,third]
    after=[roll(p) for p in before]
    assert dist(after[0],before[0])<1e-12
    assert all(dist(a,[-v for v in b])<1e-12 for a,b in zip(after[1:],before[1:],strict=True))
    assert abs(det(after)-det(before))<1e-12
    print(json.dumps({"bill_source":BILL,"build":native["build"],"geometry":native["geometry"],
                      "rays":rays,"finite_X_midpoint_checks":crosses,
                      "regarding_projection_degrees":[180,135],"swap_error_degrees":[45,45],
                      "roll":{"generator_tangent":tangent,"before":before,"after":after,
                              "determinant":det(after),"receiver_readability_witness":None}},indent=2))


if __name__=="__main__":
    main()
