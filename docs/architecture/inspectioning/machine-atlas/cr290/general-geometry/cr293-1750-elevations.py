"""Signed paired elevation, finite perimeter and reversible hinge controls for CR-293."""
import argparse
import json
import math
import runpy
from pathlib import Path

ROOT = Path(__file__).resolve().parent
DATA = ROOT / "cr293-1750-elevations.json"
G = runpy.run_path(str(ROOT / "cr293-eye-glass.py"))
add, sub, dot, cross, scale, unit, signed, vec = (
    G[k] for k in ("add", "sub", "dot", "cross", "scale", "unit", "signed", "vec")
)
UP = [0, 1, 0]
EPS = 1e-9
Y = 1.75
J = [3,Y,0]
A = [[1,Y,-5],[5,Y,-5],[5,Y,-1],[1,Y,-1]]
B = [[1,Y,1],[5,Y,1],[5,Y,5],[1,Y,5]]
E = [3,1.63,-3]
E_PRIME = [3,Y,-3]
D = [0,0,6]
LABELS = ["ONE","TWO","THREE","FOUR"]
OLD = json.loads((ROOT / "cr293-gallery-bearings.json").read_text())


def one(point):
    return signed([point])


def rect(bounds, height=Y):
    lo,hi = bounds
    return [[lo[0],height,lo[2]],[hi[0],height,lo[2]],
            [hi[0],height,hi[2]],[lo[0],height,hi[2]]]


def ray_edges(origin,direction,corners,labels):
    cuts = []
    for i in range(4):
        a,b = corners[i],corners[(i+1)%4]
        edge = sub(b,a)
        ax,az = a[0]-origin[0], a[2]-origin[2]
        den = direction[0]*edge[2]-direction[2]*edge[0]
        if abs(den)<EPS:
            continue
        t = (ax*edge[2]-az*edge[0])/den
        u = (ax*direction[2]-az*direction[0])/den
        if t>=-EPS and -EPS<=u<=1+EPS:
            point = add(origin,scale(direction,t))
            back = add(point,scale(direction,-t))
            cuts.append({
                "joints":[labels[i],labels[(i+1)%4]],"edge":signed([a,b]),"t":t,"edge_fraction":u,
                "point":one(point),"inverse":one(back),"inverse_error":math.dist(back,origin),
            })
    return sorted(cuts,key=lambda row:row["t"])


def stock_interval(origin,direction,bounds,limit=math.inf):
    lo,hi = bounds
    near,far = 0.0,limit
    tangent = False
    for value,step,lower,upper in zip(origin,direction,lo,hi):
        if abs(step)<=EPS:
            if not lower-EPS<=value<=upper+EPS:
                return None
            tangent = tangent or min(abs(value-lower),abs(value-upper))<=EPS
        else:
            u,v=sorted(((lower-value)/step,(upper-value)/step))
            near,far=max(near,u),min(far,v)
    if near>far+EPS or far<-EPS:
        return None
    return {"entry":near,"exit":far,"boundary_only":tangent or abs(far-near)<=EPS,
            "point":add(origin,scale(direction,near))}


def stock_cuts(native,origin,direction,limit):
    out=[]
    for source,ref in native["stock"].items():
        hit=stock_interval(origin,direction,ref["bounds"],limit)
        if hit is not None:
            out.append({**hit,"point":one(hit["point"]),"stock":source})
    return sorted(out,key=lambda row:row["entry"])


def perimeters(native):
    native6,native8=(native["world"][key] for key in ("six","eight"))
    adopted = {"A": [[0,0,-6],[6,6,0]],"B": [[0,0,0],[6,6,6]]}
    enclosure = {
        "appointed_local_SIX": adopted, "native_RE_STEPPING_SIX":native6,
        "native_Computatorium_EIGHT":native8,
    }
    filed_directions={row["room"]:row["unit_direction_A"] for row in OLD["bearing_rows"]}
    out = {}
    for title,origin,corners,owner in (("appointed_A",E_PRIME,A,"A"),
                                       ("B_translated_pose_trial",add(E_PRIME,D),B,"B")):
        rows=[]
        fixed_receiver = native6 if owner=="A" else [add(p,D) for p in native6]
        for room in native["doors"]:
            f=unit(room["direction_A"])
            filed_residual=math.dist(f,filed_directions[room["id"]])
            assert filed_residual<EPS
            p2=room["pockets"][1]["center"]
            elevation_delta=sub(origin,E)
            elevated=add(p2,elevation_delta)
            interval=math.dist(origin,elevated)
            local=ray_edges(origin,f,corners,LABELS)
            assert local
            rows.append({
                "id":room["id"],"chart_scope":title,"origin":one(origin),"unit_A":f,"unit_B":vec(f),
                "heading_degrees":math.degrees(math.atan2(f[0],f[2])),
                "direction_residual_vs_signed_Gallery":filed_residual,
                "local_FOUR":local,
                "appointed_local_SIX":ray_edges(origin,f,rect(adopted[owner]),LABELS),
                "native_RE_STEPPING_SIX":ray_edges(origin,f,rect(native6),LABELS),
                "translated_SIX_comparison":ray_edges(origin,f,rect(fixed_receiver),LABELS),
                "native_Computatorium_EIGHT":ray_edges(origin,f,rect(native8),LABELS),
                "original_Eye_stock_to_Pocket":stock_cuts(native,E,f,interval),
                "elevated_stock_to_Pocket":stock_cuts(native,origin,f,interval),
                "outstanding_Pocket_TWO_trial":one(elevated),"depth":interval,
                "beyond_local_FOUR":interval-local[0]["t"],
                "actual_camera_moved":False,"installed_receiver":None,
            })
        out[title]={"furnishing":owner,"actual_owner_origin":None if owner=="B" else one(E),
                    "trial_origin":one(origin),"bounds":signed(corners),"rows":rows}
    return {"enclosure_bounds":enclosure,"trials":out,
            "B_scope":"Declared +6Z plan translation of the trial Eye and Pocket targets. Chart B uses the same C transform on all operands. No independent authenticated B Eye or stock transport inferred."}


def rotate_x(point,hinge,theta):
    d=sub(point,hinge)
    c,s=math.cos(theta),math.sin(theta)
    return add(hinge,[d[0],d[1]*c-d[2]*s,d[1]*s+d[2]*c])


def first_swing_stock(native,hinge,span,sense,radius,limit=math.pi/4,axial_limits=(1,5)):
    # The X-parallel leaf keeps X unchanged. In the Y/Z section its occupied strip is radial.
    xlo,xhi=axial_limits
    candidates=[]
    for name,row in native["stock"].items():
        lo,hi=row["bounds"]
        left,right=max(xlo,lo[0]),min(xhi,hi[0])
        if right<left-EPS:
            continue
        origin=[(left+right)/2,*hinge[1:]]
        relative=[[lo[1]-origin[1],hi[1]-origin[1]],[lo[2]-origin[2],hi[2]-origin[2]]]
        ys,zs=relative
        edge_points=[[y,z] for y in ys for z in zs]
        # A first angular hit lies at a clipped rectangle vertex or a circle-edge intersection.
        for y in ys:
            if abs(y)<=radius:
                a=math.sqrt(max(0,radius**2-y*y))
                edge_points.extend([y,z] for z in (-a,a) if zs[0]-EPS<=z<=zs[1]+EPS)
        for z in zs:
            if abs(z)<=radius:
                a=math.sqrt(max(0,radius**2-z*z))
                edge_points.extend([y,z] for y in (-a,a) if ys[0]-EPS<=y<=ys[1]+EPS)
        angles=[0,limit]
        for y,z in edge_points:
            if math.hypot(y,z)<=radius+EPS:
                t=math.atan2(-span*y,span*z)*sense
                if -EPS<=t<=limit+EPS:
                    angles.append(max(0,t))
        for t in sorted(angles):
            v=[0,-span*math.sin(t*sense),span*math.cos(t)]
            hit=stock_interval(origin,v,row["bounds"],radius)
            if hit is not None:
                candidates.append({"stock":name,"degrees":sense*math.degrees(t),"radial_extent":radius,
                                   "radial_contact":hit["entry"],"boundary_only":hit["boundary_only"],
                                   "point":one(hit["point"])})
                break
    return min(candidates,key=lambda row:abs(row["degrees"]),default=None)


def leaf(native,hinge_z,span,radius,positive_sense):
    hinge=[1,Y,hinge_z]
    original=[[1,Y,hinge_z],[5,Y,hinge_z],[5,Y,hinge_z+span*radius],[1,Y,hinge_z+span*radius]]
    out=[]
    for value in (-45,-30,-15,0,15,30,45):
        t=math.radians(value)*positive_sense
        moved=[rotate_x(q,hinge,t) for q in original]
        restored=[rotate_x(q,hinge,-t) for q in moved]
        error=max(math.dist(q,r) for q,r in zip(original,restored))
        assert error<EPS and abs(math.dist(moved[1],moved[2])-radius)<EPS
        out.append({
            "command_degrees":value,"signed_about_A_plus_X":value*positive_sense,
            "signed_corners":signed(moved),"inverse":signed(restored),"inverse_error":error,
            "moving_corner_travel":math.dist(original[2],moved[2]),"fixed_hinge_y_A":Y,
            "free_edge_y_A":moved[2][1],
        })
    return {
        "hinge":signed(original[:2]),"hinge_axis_A":[1,0,0],"hinge_axis_B":[1,0,0],
        "original":signed(original),"longitudinal_developed_extent":radius,"hinge_extent":4,
        "sequence":out,"first_stock_positive":first_swing_stock(native,hinge,span,positive_sense,radius),
        "first_stock_negative":first_swing_stock(native,hinge,span,-positive_sense,radius),
        "installed_hinge":None,
    }


def neighboring_leaf(native, z_lo, z_hi, side):
    """Keep one neighboring edge fixed along A +Z and test the opposite edge's freedom."""
    x = 1 if side == "left" else 5
    reach = 1 if side == "left" else -1
    pivot = [x,Y,z_lo]
    original = [pivot,[x,Y,z_hi],[x+4*reach,Y,z_hi],[x+4*reach,Y,z_lo]]

    def swing(q,t):
        dx,dy,dz=sub(q,pivot)
        c,s=math.cos(t),math.sin(t)
        return add(pivot,[dx*c-dy*s,dx*s+dy*c,dz])

    values=[]
    for command in (-45,-15,0,15,45):
        t = math.radians(command)*reach
        moved=[swing(q,t) for q in original]
        returned=[swing(q,-t) for q in moved]
        residual=max(math.dist(q,r) for q,r in zip(original,returned))
        assert residual<EPS and abs(math.dist(moved[1],moved[2])-4)<EPS
        values.append({"command_degrees":command,"signed_about_A_plus_Z":command*reach,
                       "signed_corners":signed(moved),"inverse":signed(returned),"inverse_error":residual,
                       "opposite_corner_travel":math.dist(moved[2],original[2])})
    # Exchange X and Z for the radial section and invert the rotation sign.
    def swap(q):
        return [q[2],q[1],q[0]]
    transposed = {"stock":{key:{"bounds":[swap(q) for q in value["bounds"]]}
                           for key,value in native["stock"].items()}}
    def obstruction(sign):
        hit=first_swing_stock(transposed,swap(pivot),reach,sign,4,axial_limits=(z_lo,z_hi))
        if hit is not None:
            hit["point"]=one(swap(hit["point"]["A"][0]))
            hit["degrees"]=-hit["degrees"]
        return hit
    return {"hinge":signed(original[:2]),"axis_A":[0,0,1],"axis_B":[0,1,0],
            "signed_values":values,"first_stock_positive":obstruction(-reach),
            "first_stock_negative":obstruction(reach),"installed_hinge":None}


def hinges(native):
    # Main leaves point away from their adjacent edges; the bridge candidates point toward J.
    adjoining={"A_body":leaf(native,-1,-1,4,1),"B_body":leaf(native,1,1,4,-1),
               "A_about_outer_edge":leaf(native,-5,1,4,-1),
               "B_about_outer_edge":leaf(native,5,-1,4,1),
               "ONE_FOR_HERE":leaf(native,-1,1,1,-1),"ONE_FOR_OVER_ACROSS":leaf(native,1,-1,1,1)}
    internal={}
    for name,center in (("A",-3),("B",3)):
        internal[name]={
            "opposing_near":leaf(native,center,-1,2,1),"opposing_far":leaf(native,center,1,2,-1),
            "fixed_opposite_outer_edges_z":[center-2,center+2],
            "adjacent_edges_x":[1,5],
            "neighboring_edge_left_fixed":neighboring_leaf(native,center-2,center+2,"left"),
            "neighboring_edge_right_fixed":neighboring_leaf(native,center-2,center+2,"right"),
            "from_opposite_outer_edge_alternative_as_one_leaf":leaf(native,center-2,1,4,-1),
        }
    general=[]
    for degrees in (-45,-30,-15,0,15,30,45):
        angle=math.radians(degrees)
        shortening=1-math.cos(angle)
        general.append({"degrees":degrees,"two_ONE_bridge_residual_gap":2*shortening,
                        "paired_whole_leafs_from_far_edges_gap":2+8*shortening,
                        "internal_two_half_span":4*math.cos(angle),
                        "internal_outer_edges_shortfall":4*shortening,
                        "neighboring_edges_corner_travel":4*abs(math.sin(angle/2)),
                        "fixed_Y":Y})
    return {"adjoining":adjoining,"within_each_FOUR":internal,"span_controls":general,
            "W_SEAM":{"y":2.4,"z":-1,"delta_y_vs_trial":.65,"coincident":False},
            "conjoint_actual_articulation":None,"actual_loaded_hinge_or_receiver":None}


def ceilings(native):
    normal = unit(cross(sub(A[1],A[0]),sub(A[3],A[0])))
    assert normal == [0,-1,0]
    groups={}
    for name,bounds in {
        "appointed_A_SIX":[[0,0,-6],[6,6,0]],
        "appointed_B_SIX":[[0,0,0],[6,6,6]],
        "native_RE_STEPPING_SIX":native["world"]["six"],
        "Computatorium_EIGHT":native["world"]["eight"],
    }.items():
        lo,hi=bounds
        floor=rect(bounds,lo[1])[::-1]
        roof=rect(bounds,hi[1])
        groups[name]={"floor":signed(floor),"ceiling":signed(roof),"internal_plane":signed(rect(bounds)),
                      "floor_normal_A":UP,"floor_normal_B":vec(UP),"ceiling_normal_A":normal,
                      "ceiling_normal_B":vec(normal),"floor_to_trial":Y-lo[1],"trial_to_ceiling":hi[1]-Y,
                      "mirror_of_ceiling_in_trial_y":2*Y-hi[1],"mirror_of_floor_in_trial_y":2*Y-lo[1],
                      "height":hi[1]-lo[1]}
    return {"framing":native["framing"],"enclosures":groups,
            "aperture_margin_ex_tent":{"adopted_SIX_to_FOUR":[1,4,1],"native_SIX_A_left_overhang":.5,
                                       "current_EIGHT_B_positive_Z_overhang":3.5},
            "J_vertical_from_ground":signed([[3,0,0],J]),
            "distinct_reference_offsets":{
                "W_from_J_A":[0,.65,-1],
                "seated_PITTONING_from_J_A":sub(native["sacral"],J),
                "prior_structural_FIVE_from_J_A":sub(OLD["native"]["purchasing_five"]["A"]["point"],J),
                "installed_Globular_Bobbining_to_hinge":None
            },
            "possible_trial_ceiling_y":Y,"actual_RE_STEPPING_ceiling_election":None,
            "mirroring_only":"Y -> 3.5 - Y. It reverses the normal and preserves X/Z; it is a detached projection control."}


def u13_and_helix(native):
    u=native["u13"]
    z=u["zeroeth"]["line"]
    # The zeroeth is horizontal in its own workshop address.
    assert z[0]==[15,3,0] and z[1]==[15,3,2]
    supplied={8:2.914614088,11:2.066528282,13:0,16:2.737082061,23:2.132193027}
    civic=[]
    for row in native["civic_comparison"]:
        idx=row["source"]["index"]
        expected=(idx-.5)/25
        dist=row["displacement"]
        civic.append({
            "stable_ID":row["source"]["id"],"ordinal":idx,"display_boundary":idx+1,
            "center":expected,"native_forward":row["forward"],"reverse_on_same_placed_polyline":row["reverse"],
            "supplied_displacement":supplied[idx], "computed_displacement":dist,
            "residual_from_supplied":dist-supplied[idx],"authored_site_binding":None,
        })
    station = next(s for s in native["helix"]["stations"]["A"] if s["station"]["degrees"]==630)
    actual=station["station"]["point"]["a"]
    return {"transforms":{"workshop_U13":one(u["center"]),"zeroeth_line":signed(z),
                          "Horse":native["horse"],"J":one(J),
                          "J_from_Horse_Seat_A":sub(J,native["horse"]["A"][1]),
                          "U13_from_J_A_cross_source_comparison":sub(u["center"],J),
                          "workshop_to_seated_mount":None},
            "workshop":native["registered_u13_comparison"],"registered_Law":u,
            "normalized":{"civic":12.5/25,"Bar":13/26},
            "civic_reversal":civic,
            "first_missing_own_placement":"Same owner's signed material-to-placed-Coil-to-receiver transform at the eligible original directed Issuing.",
            "winding":{"epoch_rule":"+1 EX-TENT per +360° measured from the original native ZEROETH",
                       "offset_pitch":1.0,"distance_from_zero":1.75,"degrees":630.0,"native_630":one(actual),
                       "absolute_A_Y":actual[1],
                       "forward":native["helix"]["stations"],"reversed_signed_degrees":-630.0,
                       "first_reverse":"Return the recorded offset and original sample in inverse order",
                       "separate_270_degrees":native["helix"]["mechanism"],"gallery_helix_join":None}}


def plate(data):
    items=['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1120 675" role="img" aria-labelledby="title">',
           '<title id="title">CR-293 1.750 Elevationings and finite perimeter reference</title>',
           '<rect width="1120" height="675" fill="#fcfaf4"/><g fill="#203436" font-family="sans-serif" font-size="15">']
    def text(x,y,message):
        items.append(f'<text x="{x}" y="{y}">{message}</text>')
    def line(points,project,color,width=1.5):
        p=' '.join(f'{x:.3f},{y:.3f}' for x,y in map(project,points))
        items.append(f'<polyline points="{p}" fill="none" stroke="{color}" stroke-width="{width}"/>')
    text(25,37,"CR-293 · the 1.750 Elevationings · paired finite geometry")
    project=lambda q:(230+42*(q[0]-3),327-39*q[2])
    text(25,75,"A/B appointed footprints in common A plan · E′ rays")
    for footprint,title in ((A,"A"),(B,"B")):
        line(footprint+[footprint[0]],project,"#416b60",2)
        for i,q in enumerate(footprint):
            x,y=project(q)
            text(x+7,y+(17 if i>1 else -6),f"{title} {LABELS[i]}")
    for i,control in enumerate(data["perimeters"]["trials"]["appointed_A"]["rows"]):
        q=control["local_FOUR"][0]["point"]["A"][0]
        line([E_PRIME,q],project,"#a24742" if i==4 else "#649494")
        x,y=project(q)
        text(x-13,y+18,control["id"].split("/")[-1])
    x,y=project(J)
    items.append(f'<circle cx="{x}" cy="{y}" r="4" fill="#a24742"/>')
    text(x+9,y+5,"J · center of TWO")
    text(530,75,"Longitudinal Z/Y · finite levels and detached hinges")
    elevation=lambda q:(788+36*q[2],535-q[1]*47)
    for start,end,y,color in ((-6.5,1.5,8,"#a07a4d"),(-5.5,.5,6,"#4d6d65"),
                              (-6,6,1.75,"#556275"),(-6,6,0,"#3c544d")):
        line([[3,y,start],[3,y,end]],elevation,color,2)
        x,ordinate=elevation([3,y,end])
        text(x+8,ordinate+5,f"Y={y:g}")
    a=elevation(E_PRIME);b=elevation(J)
    line([E,E_PRIME],elevation,"#a24742",3)
    text(a[0]-36,a[1]-10,"E′"); text(b[0]+5,b[1]-10,"J")
    for leaf in (data["hinges"]["adjoining"]["ONE_FOR_HERE"],data["hinges"]["adjoining"]["ONE_FOR_OVER_ACROSS"]):
        sample=leaf["sequence"][-1]["signed_corners"]["A"]
        line([sample[0],sample[-1]],elevation,"#a24742",3)
    text(530,595,"EIGHT roof 8 · native SIX receiving ceiling 6 · internal trial 1.750")
    text(530,625,"Red detached leaves: a fixed hinge does not qualify their receiver.")
    items.append("</g></svg>\n")
    return "\n".join(items)


def main():
    cli=argparse.ArgumentParser()
    cli.add_argument("--capture",type=Path)
    cli.add_argument("--check",action="store_true")
    args=cli.parse_args()
    if args.capture:
        native=json.loads(args.capture.read_text().splitlines()[-1])
    else:
        native=json.loads(DATA.read_text())["native"]
    assert native["rails"]==[None]*20
    output={"native":native,"appointed":{"A":signed(A),"B":signed(B),"J":one(J),
        "normal_A":[0,-1,0],"normal_B":[0,0,1],"opposed_normal_comparison":{"A":[0,1,0],"B":[0,0,-1],"same_occurrence_receiver":None},
        "E":one(E),"E_PRIME":one(E_PRIME),"EYE_lift_A":sub(E_PRIME,E),"EYE_lift_B":vec(sub(E_PRIME,E)),
        "patch_width_depth":[.12,.12],"installed":None,"all_five_raw_NILs":["ALCOVE","GLASS","POINTING-BAR","JOINED-I","COB-RAIL"]},
        "perimeters":perimeters(native),"hinges":hinges(native),"ceilings":ceilings(native),
        "u13":u13_and_helix(native),"prior_Gallery_course":{k:OLD["course"][k] for k in
            ("angular_sum","position_wrap_residual","direction_wrap_residual_degrees")}}
    files={DATA:json.dumps(output,indent=1,sort_keys=True)+'\n',DATA.with_suffix(".svg"):plate(output)}
    for path,value in files.items():
        if args.check:
            assert path.read_text()==value,path
        else:
            path.write_text(value)

if __name__=="__main__":
    main()
