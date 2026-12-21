"""B-first CR-158 measures with independent source identities and finite refusals."""
import argparse
from pathlib import Path
import json

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

HERE = Path(__file__).resolve().parent
Q = np.array([[1, 0, 0], [0, 0, 1], [0, -1, 0]])
SHIFT = np.array([3, 5.02, .4])
TOL = 1e-10


def close(left, right):
    np.testing.assert_allclose(left, right, rtol=0, atol=TOL)


def b(p):
    return np.asarray(p) @ Q.T + SHIFT


def a(p):
    return (np.asarray(p)-SHIFT) @ Q


def unit(v):
    return v / np.linalg.norm(v)


def fit(points, index):
    left, mid, right = points[index-1:index+2]
    u, v = mid-left, right-mid
    cross = np.cross(u, v)
    curvature = 2*np.linalg.norm(cross)/(np.linalg.norm(u)*np.linalg.norm(v)*np.linalg.norm(u+v))
    t, z = unit(right-left), unit(cross)
    return dict(station=index, point=mid, curvature=curvature, tangent=t, normal=np.cross(z,t), binormal=z)


def length(points):
    return float(np.linalg.norm(np.diff(points,axis=0),axis=1).sum())


def incidence(p, d, center, axes):
    """Signed plane t and bounded HERE coordinates. Here square is 4 by 4."""
    u, v, n = axes
    signed = float(n@d)
    if abs(signed)<TOL:
        return dict(t=None, reason="parallel", normal_offset=float(n@(p-center)))
    t = float(n@(center-p)/signed)
    hit = p+t*d
    uv = (hit-center)@np.array([u,v]).T
    return dict(t=t, denominator=signed, B=hit, A=a(hit), uv=uv, inside=bool(np.max(np.abs(uv))<=2+TOL))


def cross2(u,v):
    return u[0]*v[1]-u[1]*v[0]


def area(poly):
    return .5*sum(cross2(p,q) for p,q in zip(poly,np.roll(poly,-1,axis=0)))


def clip_polygon(subject, window):
    if area(window)<0:
        window=window[::-1]
    for u,v in zip(window,np.roll(window,-1,axis=0)):
        edge=v-u
        result=[]
        for p,q in zip(subject,np.roll(subject,-1,axis=0)):
            x,y=cross2(edge,p-u),cross2(edge,q-u)
            if (x>=0)!=(y>=0):
                result.append(p+x/(x-y)*(q-p))
            if y>=0:
                result.append(q)
        subject=np.asarray(result)
    return subject


def integrated(native, placed, center_b, human_b, axes_b):
    readings=native["charts"]
    for chart in ("A","B"):
        assert all(readings[chart]["exact_center_check"].values())
    packet=readings["B"]["integrated_center"]
    frames=packet["frames"]
    close(frames["machine"]["origin"],center_b)
    close(frames["seated"]["origin"],human_b)
    close(frames["machine"]["axes"],axes_b)
    close(frames["toward_machine"],center_b-human_b)
    close(frames["toward_seated"],human_b-center_b)
    assert frames["seated"]["human_appointed_frame"] is None and frames["actual_mounted_center"] is None
    assert packet["controls"]["center"]["forward_finite"]
    assert not packet["controls"]["off_center"]["forward_finite"]
    assert packet["controls"]["eye"] is None
    close(packet["controls"]["center"]["uv"],[.5,.5])
    close(packet["controls"]["off_center"]["uv"],[.5+np.sqrt(2),.5])

    assert len(packet["paired"]["stations"])==17
    for row in packet["paired"]["stations"]:
        close(row["under"],row["over"][::-1])
        close(row["target"],b(placed[row["native_sample"]])+(row["index"]//8)*axes_b[2])
        close(row["signed_direction"],-np.array(row["inverse_direction"]))
        close(row["regard_extent"],row["offset_extent"])
    read=packet["paired"]["stations"][1]
    assert read["native_sample"]==84
    close(read["regard_extent"],np.linalg.norm(b(placed[84])-human_b))
    close(packet["coil"]["placed_curvature"],fit(placed,96)["curvature"])
    close(packet["coil"]["placed_chord_sum"],length(placed))
    assert packet["coil"]["underfold_control"]["reason"]=="occupied_common_aperture_contact"
    assert packet["bound_door"] is None and packet["motor_advanced"] is False

    # Compute piecewise-linear distance interpolation independently of SnailBody.prefix/2.
    cumulative=np.r_[0,np.cumsum(np.linalg.norm(np.diff(placed,axis=0),axis=1))]
    letters=packet["bunting"]["letters"]
    assert len(letters)==25
    for i, row in enumerate(letters,1):
        assert row["index"]==i and len(row["samples"])==9
        close(row["interval"],[(i-1)/25,i/25])
        for sample in row["samples"]:
            t=sample["address"]*cumulative[-1]
            expected=np.array([np.interp(t,cumulative,placed[:,j]) for j in range(3)])
            close(sample["native"],expected)
            close(sample["returned"],expected)
            close(sample["signed"],b(expected))
            close(sample["point"],(b(expected)-human_b)@axes_b.T)
        assert row["trial_samples"]==native["bunting"]["curvature"]["letters"][i-1]["samples"]
    n,m=letters[17:19]
    close(n["samples"][-1]["signed"],m["samples"][0]["signed"])
    close(packet["bunting"]["seam_residual"],0)
    close(packet["bunting"]["shared_endpoint"],n["samples"][-1]["signed"])
    assert all(packet["bunting"][k] is None for k in ("authored_file_binding","world_mount","actual_twist"))
    return dict(
        two_exact_exports_match=True,
        first_missing="current authorized immutable File, same-occurrence central material frame and qualified mounted receiver",
        selected_station_84=read,
        transported_return_boundary_B=packet["bunting"]["shared_endpoint"],
        historical_return_boundary=packet["bunting"]["trial_shared_endpoint"],
        sign_checks=packet["controls"], consumer_local_letters=letters,
        independent_interpolated_samples=225, turn_changes=0)


def cubical_and_collar(native, center_b, axes_b):
    """The .04 dimensional CUBICAL with explicitly elected trial axes only."""
    from itertools import combinations, product

    half=.020
    local=np.array(list(product((-half,half),repeat=3)))
    world_b=local@axes_b+center_b
    world_a=a(world_b)
    close(b(world_a),world_b)
    edges=[(i,j) for i,j in combinations(range(8),2) if np.count_nonzero(local[i]-local[j])==1]
    assert len(edges)==12
    close([np.linalg.norm(world_b[j]-world_b[i]) for i,j in edges],np.full(12,.04))
    faces={}
    for axis,name in enumerate("uvw"):
        for sign,label in ((-1,"-"),(1,"+")):
            ids=np.flatnonzero(local[:,axis]==sign*half)
            p=local[ids]
            mid=p.mean(axis=0)
            tangents=[i for i in range(3) if i!=axis]
            relative=p-mid
            theta=np.arctan2(relative[:,tangents[1]],relative[:,tangents[0]])
            ids=ids[np.argsort(theta)]
            points=world_b[ids]
            norm=unit(np.cross(points[1]-points[0],points[3]-points[0]))
            if norm@(sign*axes_b[axis])<0:
                ids=ids[::-1]
                points=points[::-1]
                norm=-norm
            close(norm,sign*axes_b[axis])
            close(np.linalg.norm(np.cross(points[1]-points[0],points[3]-points[0])),.0016)
            faces[label+name]={"ordered_indices":ids,"outward_B":norm,"start_B":points[0],
                               "corners_A":a(points),"corners_B":points}

    def cut(p,d,label):
        face=faces[label]
        n=face["outward_B"]
        corners=face["corners_B"]
        denominator=n@d
        if abs(denominator)<TOL:
            return dict(t=None,parallel=True,finite=False)
        t=float(n@(corners[0]-p)/denominator)
        q=p+t*d
        edges=corners[[1,3]]-corners[0]
        uv=(edges@(q-corners[0]))/np.sum(edges**2,axis=1)
        return dict(t=t,local_face_UV=uv,point_B=q,point_A=a(q),
                    finite=bool(t>=0 and np.all(uv>=-TOL) and np.all(uv<=1+TOL)))
    u,v,w=axes_b
    start=center_b-.04*w
    end=center_b+.04*w
    forward=[cut(start,w,label) for label in ("-w","+w")]
    reverse=[cut(end,-w,label) for label in ("+w","-w")]
    close([row["t"] for row in forward],[.02,.06])
    close([row["t"] for row in reverse],[.02,.06])
    close(np.linalg.norm(forward[1]["point_B"]-forward[0]["point_B"]),.04)
    for p,q in zip(forward,reverse[::-1],strict=True):
        close(p["point_B"],q["point_B"])
        close(p["local_face_UV"],[.5,.5])
    adverse=dict(off_center=cut(start+.0205*u,w,"-w"),wrong_sign=cut(start,-w,"-w"),
                 different_axis=cut(start,v,"-w"),swapped_face_label=cut(start,w,"+w"))
    assert not any(adverse[x]["finite"] for x in ("off_center","wrong_sign","different_axis"))
    close(adverse["swapped_face_label"]["t"],.06)

    ca, cb=(native["charts"][chart] for chart in ("A","B"))
    cup_a,cup_b=(row["collar"]["cupToCollar"] for row in (ca,cb))
    for field in ("cup","collar","purchases","transported","recovered"):
        close(a(cup_b[field]),cup_a[field])
    close(cup_b["purchases"],cup_b["recovered"])
    close(a(cb["collar"]["valve"]["section"]),ca["collar"]["valve"]["section"])
    close(cb["collar"]["ytToXt"],cb["collar"]["xtTowardYt"][::-1])
    a_base=np.asarray(cup_a["purchases"])
    sizes=np.linalg.norm(a_base[[1,3]]-a_base[0],axis=1)
    close(sizes,[.96,.22])
    common,differential=(.5,1.5)
    left,right=common-differential,common+differential
    close([(right+left)/2,(left-right)/2],[common,-differential])
    assert cb["computering"]["real_real"]["point"] is None
    assert cb["computering"]["door_assignment"]["standing"]=="held"
    assert cb["ordinary_groundward"]["file"] is None
    return dict(
        appointment="local dimensional PRETEND cube; surveyed Hourglass waist and bearing remain NIL",
        extent=.04, half_extent=half, face_area=.0016, volume=.000064, vertices_B=world_b,
        edges=edges, faces=faces, source_basis_B=axes_b, trial_center_B=center_b,
        forward=forward, reverse=reverse, adverse=adverse,
        inherited_ribbon_stock={"open_axial":.015,"shortfall":.025,"different_half_edge":.04},
        collar=dict(cup_A=cup_a["cup"],collar_A=cup_a["collar"],cup_B=cup_b["cup"],collar_B=cup_b["collar"],
                    ordered_four_B=cup_b["transported"],returned_four=cup_b["recovered"],
                    source_width_height=sizes,axis_B=cup_b["nativeCollarAxis"],
                    signed_angle= cup_b["signedDegrees"],signed_reverse_angle=-cup_b["signedDegrees"],
                    inverse_residual=cup_b["inverseResidual"],mounted_waist=None,
                    opposite_wings={"synthetic_station_pair":[left,right],"common":common,
                                    "differential":differential,"exchanged_differential":-differential,
                                    "physical_exchange":None}),
        groundward=dict(real_real=cb["computering"]["real_real"],
                           caretaker_descriptor=cb["ordinary_groundward"]["folder"],
                           lawful_file=cb["ordinary_groundward"]["file"],segmentationing_election=None),
        quadrangling=native["quadrangling"])


def facts(native):
    close(np.linalg.det(Q),1)
    ca,cb=(native["charts"][chart] for chart in ("A","B"))
    scope = native["grounded_frame"]
    machine_b = np.asarray(cb["grounded_center"])
    person_b = np.asarray(cb["human_center"])
    axes_a = np.array([scope["u"],scope["v"],scope["normal"]])
    axes_b = axes_a @ Q.T
    u,v,up = axes_b
    close(np.linalg.det(axes_b),1)
    oag = cb["oag_regarding"]["studies"][1]["evidence"]
    close([oag["basis"][k] for k in ("east","north","up")],axes_b)
    close(person_b,oag["origin"])
    close(a(machine_b),scope["center"])
    close(a(person_b),native["body"]["eye"]["origin"])
    offsets = (person_b-machine_b)@axes_b.T
    close(offsets,[0,0,1.63])
    returned = person_b - offsets@axes_b
    close(returned,machine_b)
    close(a(person_b+(-1.63)*up),scope["center"])
    # Apply the wrong sign and the forward displacement a second time separately.
    wrong_sign = incidence(person_b,up,machine_b,axes_b)
    close(wrong_sign["t"],-1.63)
    wrong_origin = person_b + offsets@axes_b
    close((wrong_origin-machine_b)@axes_b.T,[0,0,3.26])
    up_over = incidence(machine_b,up,person_b,axes_b)
    down_under = incidence(person_b,-up,machine_b,axes_b)
    close([up_over["t"],down_under["t"]],[1.63,1.63])
    close(up_over["B"],person_b)
    close(down_under["B"],machine_b)
    offset_control = incidence(person_b+.25*u,-up,machine_b,axes_b)
    close(offset_control["uv"],[.25,0])
    edge_control = incidence(person_b+2.125*u,-up,machine_b,axes_b)
    assert not edge_control["inside"]
    close(edge_control["uv"],[2.125,0])

    eye=native["body"]["eye"]
    light=native["body"]["light"]
    voice=np.asarray(native["voicing"])
    rays={"eye":(eye["origin"],eye["direction"]),
          "light":(light["origin"],light["direction"]),
          "voice":(voice[0],voice[1]-voice[0])}
    readings={name:incidence(b(p),Q@d,machine_b,axes_b) for name,(p,d) in rays.items()}
    assert readings["eye"]["reason"]=="parallel"
    assert readings["voice"]["t"]>1
    assert not readings["light"]["inside"]
    lower=cb["conjoint_zero"]["lower"]["native_mouth"]
    close(a(lower),voice[0])
    assert not np.allclose(lower,person_b)

    bodily=native["bodily_section"]
    optical=np.array(bodily["optical_comparison"])
    bodily_b=b(optical)
    bodily_d=unit(bodily_b[1]-bodily_b[0])
    held_cross=incidence(bodily_b[1],-bodily_d,machine_b,axes_b)
    # Reverse from Cross is upward and meets the grounded plane behind its origin.
    assert held_cross["t"]<0 and not held_cross["inside"]
    close(held_cross["A"],[-1.5,0,.5])
    close(np.linalg.norm(optical[1]-optical[0]),np.sqrt(12.56))
    close(a(b(bodily["a"])),bodily["a"])
    close(bodily["inverse_residual"],0)

    gauge=native["gauge"]
    g=np.array(gauge["section"])
    g_b=b(g)
    close(a(g_b),g)
    close(g[1],a(person_b))
    gauge_delta = g_b[1]-g_b[0]
    table=native["held_table_marks"]
    close(table["charts"]["B"]["displacement"],[3,0,0])
    close(a(table["charts"]["B"]["from"]),table["charts"]["A"]["from"])
    close(a(table["charts"]["B"]["toward"]),table["charts"]["A"]["toward"])
    assert table["mounted_gauge"] is None and table["inscription_binding"] is None
    close(table["inverse_residual"],0)

    arc=native["native_arc"]
    native_path=np.array([r["point"] for r in arc["samples"]])
    placed=np.asarray(native["placed_coil"])
    close(placed,native_path*[1.5/.85,1,1.5/.85]+[3,.55,-3])
    pb=b(placed)
    close(a(pb),placed)
    local=(pb-machine_b)@axes_b.T
    radius=np.linalg.norm(local[:,:2],axis=1)
    close(radius,np.full(145,1.5))
    theta=np.unwrap(np.arctan2(local[:,1],local[:,0]))
    close(theta[-1]-theta[0],-3*np.pi)
    close(local[-1,2]-local[0,2],-1.5)
    forward=fit(placed,96)
    rotated=fit(pb,96)
    reverse=fit(pb[::-1],48)
    close(rotated["curvature"],forward["curvature"])
    close([rotated[key] for key in ("tangent","normal","binormal")],
          np.array([forward[key] for key in ("tangent","normal","binormal")])@Q.T)
    close([reverse[key] for key in ("tangent","normal","binormal")],
          [-rotated["tangent"],rotated["normal"],-rotated["binormal"]])
    intrinsic=1.5/(1.5**2+(1/(2*np.pi))**2)
    projected=1/1.5
    at=cb["station"]["station"]
    nxt=cb["next_station"]["station"]
    assert [at["sample"],nxt["sample"]]==[96,84] and cb["invalid_station"] is cb["after_prepared_interval"] is None
    close(a(at["point"]["regarded"]),placed[96])
    close(a(nxt["point"]["regarded"]),placed[84])
    close(np.asarray(nxt["point"]["regarded"])-at["point"]["regarded"],Q@(placed[84]-placed[96]))
    close(placed[84,1]-placed[96,1],.125)
    close(length(placed[:97])+length(placed[96:]),length(placed))
    close(length(placed[:98])+length(placed[97:]),length(placed))
    assert nxt["sample"]!=97

    pair=native["footings"]
    f1,f2=pair["trials"]
    section_a=np.array(f1["sections"][0]["corners"])
    section_b=np.array(f2["sections"][0]["corners"])
    close(f1["entrance"],f2["entrance"])
    close(f1["entrance"],[3,3,0])
    close(a(b(section_a)),section_a)
    close(a(b(section_b)),section_b)
    overlap=clip_polygon(section_a[:,1:],section_b[:,1:])
    overlap_area=abs(area(overlap))
    assert overlap_area>0
    assert pair["interference"]["reason"]=="occupied_common_aperture_contact"
    assert pair["acquired"]==[False,False] and f1["material_length"]!=f2["material_length"]

    bunting=native["bunting"]
    letters=bunting["curvature"]["letters"]
    assert len(letters)==len(native["cages"])==len(bunting["stations"])==25
    assert bunting["upward"]==13 and bunting["return"]==[18,19]
    assert bunting["curvature"]["twist"]["angle"] is None
    label_rows=[]
    for i,(letter,cage,steel) in enumerate(zip(letters,native["cages"],bunting["stations"],strict=True),1):
        assert letter["index"]==cage["index"]==steel["index"]==i
        assert letter["letter"]==cage["letter"]==steel["letter"] and cage["id"]==letter["id"]
        close(cage["interval"],[(i-1)/25,i/25])
        source=np.asarray([sample["point"] for sample in letter["samples"]])
        close(cage["source_centerline"],source)
        transported=b(source)
        close(a(transported),source)
        close(length(transported[::-1]),length(source))
        rails=np.array([sample["edges"] for sample in letter["samples"]])
        close(a(b(rails[:,::-1])),rails[:,::-1])
        face=np.array([rails[3,0],rails[3,1],rails[4,1],rails[4,0]])
        def ordered_normal(quad):
            return unit(np.cross(quad[1]-quad[0],quad[3]-quad[0]))
        front_normal=ordered_normal(face)
        back_normal=ordered_normal(b(face[::-1]))
        # Check the common directed triangle when comparing opposed side normals.
        a0,a1,a2=face[:3]
        first_triangle=np.array([a0,a1,a2,a2])
        opposite_triangle=b(np.array([a2,a1,a0,a0]))
        close(ordered_normal(opposite_triangle),-(Q@ordered_normal(first_triangle)))
        glyph_frame=np.asarray(cage["glyph"]["basis"])
        close(glyph_frame@glyph_frame.T,np.eye(3))
        raster=source@np.array([[1,0],[0,-1],[-.65,-.32]])
        label_rows.append(dict(ordered=i, letter=letter["letter"], word=letter["word"], source_id=letter["id"],
                               interval=cage["interval"], steeling_ID=steel["id"], steeling_point=steel["point"],
                               B_preview=transported, B_reverse=transported[::-1], B_glyph_frame=glyph_frame@Q.T,
                               facing_B=glyph_frame[-1]@Q.T, sample_side_B=Q@front_normal, layered_reverse_side_B=back_normal, chord_3d=float(np.linalg.norm(source[-1]-source[0])),
                               developed_sampled=length(source), raster_2d_before_canvas_scale=length(raster),
                               local_mid_sample_curvature=fit(source,4)["curvature"]))
    assert "".join(row["letter"] for row in label_rows)=="THEPUBLICSITUATIONMACHINE"
    grouped=[sum(row["word"]==word for row in label_rows) for word in ("THE","PUBLIC","SITUATION","MACHINE")]
    assert grouped==[3,6,9,7]
    # These measurements are from three mid-letter positions, not across a bend seam.
    close([label_rows[i-1]["local_mid_sample_curvature"] for i in (13,18,19)],[.625]*3)
    close([length(placed),length(native_path)],[14.2140126199265,8.1488770000313])
    assert native["turn"]==0
    assert native["authority_read"]["positive"]=={"phase":"pending","turn":0,"opened":False}
    assert set(native["authority_read"]["refused"].values())=={"foreign_owner","stale_geometry_revision","stale_turn"}
    return {
        "build":native["build"],"turn":0,"authority_read":native["authority_read"],
        "aligned_origins":{"machine_source":scope["id"],"human_source":"OAG polar plan from seated Eye",
            "machine_B":machine_b,"human_B":person_b,"machine_A":a(machine_b),"human_A":a(person_b),
            "origin_offset_B":person_b-machine_b,"offset_in_registered_axes":offsets,
            "basis_B_ordered_across_north_up":axes_b,"machine_to_human":up_over,"human_to_machine":down_under,
            "opposite_ray_refuses":wrong_sign,"wrong_station_origin_A":a(wrong_origin),
            "off_center_quarter":offset_control,"outside_boundary_control":edge_control,
            "actual_ray_incidence":readings,"lower_zero_B":lower,"mounted_center":None,
            "bodily_COB_and_cross_B":bodily_b,"bodily_Cross_to_COB_extension":held_cross},
        "table":{"source":gauge["source"],"gauge_positional_section_B":g_b,"gauge_return_delta_B":gauge_delta,
            "original_mark_delta_B":table["charts"]["B"]["displacement"],"material_binding":None},
        "curvature":{"native_analytic":arc["length"],"native_chord_sum":length(native_path),"placed_chord_sum":length(placed),
            "placed_winding_radians":theta[-1]-theta[0],"placed_pitch":-1.0,
            "radius":1.5,"placed_analytic_k":intrinsic,"projected_plan_k":projected,
            "sampled_at_96_B":rotated,"reverse_at_96_B":reverse,
            "prepared_96_to_84_B":[at["point"]["regarded"],nxt["point"]["regarded"]],
            "prepared_near_station":nxt["sample"],"dense_adjacent_station":97,"stale_station":None},
        "common_aperture":{"trial_frame":f1["frame"],"common_entrance":f1["entrance"],"trial_aperture_overlap_area":overlap_area,
            "trial_lengths":[f1["material_length"],f2["material_length"]],"native_interference":pair["interference"],
            "measured_occupied_supply":None},
        "bunting":{"groups":grouped,"ordered":label_rows,"claims":{"U_UP":13,"RETURN":[18,19]},
                   "physical_twist":None,"authored_world_surface_binding":None,"renderer_screen_basis":[[1,0,-.65],[0,-1,-.32]]},
        "carried_cr157":{"A":ca["exact_carryover_check"],"B":cb["exact_carryover_check"],
                         "warrant":native.get("adopted_prior_warrant")},
        "hourglass_addendum": cubical_and_collar(native,machine_b,axes_b),
        "integrated_cr158": integrated(native,placed,machine_b,person_b,axes_b)
                               if cb.get("integrated_center") else None,
    }


def draw(probe, result, path):
    plt.rcParams.update({"svg.hashsalt":"cr158-xxv","svg.fonttype":"none"})
    fig,axes=plt.subplots(1,4,figsize=(15.5,4.85),facecolor="#f7f8fa")
    fig.subplots_adjust(left=.08,right=.98,top=.75,bottom=.24,wspace=.35)
    fig.text(.075,.9,"Through the OAG center and ordered Bunting",fontsize=21,weight="bold",color="#1b2939")
    fig.text(.075,.825,"CR-158 · Bill Green XXV · B-first independent source readback",fontsize=10,color="#275779")
    fig.text(.075,.07,"The two local origins are 1.63 EX-TENTS apart along the shared plan axis. The fixed Eye is parallel to Groundward.\n"
             "The signed coil returns to the same source. Ordered Bunting retains source fractions under the seated projection.",
             fontsize=9.3,color="#1b2939")
    center=result["aligned_origins"]
    model=b(np.asarray(probe["placed_coil"]))
    axes[0].plot(model[:,1],model[:,2],color="#886596",label="Layering coil")
    m,h=center["machine_B"],center["human_B"]
    axes[0].plot([m[1],h[1]],[m[2],h[2]],color="#136563",lw=2,marker="o",label="center comparison")
    axes[0].scatter([h[1]+1],[h[2]],marker=">",color="#b24930",label="Eye ray direction")
    axes[0].set(title="Human and grounded COB origins",xlabel="B Y / EX-TENTS",ylabel="B Z / EX-TENTS")
    axes[0].invert_yaxis()
    axes[0].legend(fontsize=7)
    row=result["curvature"]
    axes[1].barh(["Sampled at 96", "Analytic helix", "Plan projection"],
                 [row["sampled_at_96_B"]["curvature"],row["placed_analytic_k"],row["projected_plan_k"]],
                 color=["#456e94","#456e94","#b24930"])
    axes[1].set_xlim(.65,.67)
    axes[1].set(title="Intrinsic vs projected curvature",xlabel="Inverse EX-TENTS")
    axes[1].invert_yaxis()
    chart_letters=(result["integrated_cr158"]["consumer_local_letters"] if result["integrated_cr158"]
                   else probe["bunting"]["curvature"]["letters"])
    for letter in chart_letters:
        s=np.array([sample["point"] for sample in letter["samples"]])
        xy=s@np.array([[1,0],[0,-1],[-.65,-.32]])
        i=letter["index"]
        c="#b24930" if i in (13,18,19) else "#456e94"
        axes[2].plot(*xy.T,color=c)
        if i in (13,18,19):
            axes[2].annotate(f'{letter["letter"]}{i}',xy[4],xytext=(3,5 if i!=19 else -12),textcoords="offset points",fontsize=8)
    axes[2].set(title="Bunting consumer · seated projection" if result["integrated_cr158"] else "Bunting trial projection",xlabel="Screen X before canvas scale",ylabel="Screen Y",aspect="equal")
    axes[2].invert_yaxis()
    cube=result["hourglass_addendum"]
    center=result["aligned_origins"]
    local=(cube["vertices_B"]-center["machine_B"])@center["basis_B_ordered_across_north_up"].T
    uv=local[:,[0,2]]+.40*local[:,1,None]
    for k,l in cube["edges"]:
        axes[3].plot(*uv[[k,l]].T,color="#375e84")
    for row in cube["forward"]:
        uv_hit=(row["point_B"]-center["machine_B"])@center["basis_B_ordered_across_north_up"].T
        axes[3].scatter(*uv_hit[[0,2]],color="#b24930",zorder=4)
    axes[3].set(title="PRETEND CUBICAL · .04 full edge",xlabel="Local u / EX-TENTS",
                ylabel="Local w / EX-TENTS",aspect="equal")
    axes[3].set_xticks([-.02,0,.02]); axes[3].set_yticks([-.02,0,.02])
    for ax in axes:
        ax.grid(alpha=.18)
        ax.spines[["top","right"]].set_visible(False)
    fig.savefig(path,metadata={"Date":None})
    path.write_text("\n".join(row.rstrip() for row in path.read_text().splitlines())+"\n")
    plt.close(fig)


def main():
    cli=argparse.ArgumentParser()
    cli.add_argument("--probe",type=Path,default=HERE/"native-probe.json")
    cli.add_argument("--out",type=Path,default=HERE)
    args=cli.parse_args()
    args.out.mkdir(parents=True,exist_ok=True)
    probe=json.loads(args.probe.read_text())
    result=facts(probe)
    (args.out/"evidence.json").write_text(json.dumps(result,indent=2,ensure_ascii=False,
        default=lambda n:n.tolist())+"\n")
    draw(probe,result,args.out/"signed.svg")
    print(f"{result['build']}: B-first center, projected/intrinsic curvature, underfold and 25 Bunting addresses passed")


if __name__=="__main__":
    main()
