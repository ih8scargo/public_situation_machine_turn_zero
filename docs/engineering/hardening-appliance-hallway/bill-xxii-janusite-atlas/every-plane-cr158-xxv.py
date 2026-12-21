"""Replay the public synthetic CR-158 Every Plane survey.

Run in the exact compiled Gobbs checkout with the normal development environment.
Pass --native to reuse a saved output of the read-only probe.
"""
import argparse
import json
import math
from pathlib import Path
import subprocess
import tempfile

NATIVE_PROBE = r"""
alias PublicSituationMachineTurnZero.Architecture.{AtRestBodilySection, AtRestConjoint, AtRestFootings, AtRestScene, BoundedStageOne, CardMotor, CardRelationings, CardThreshold, HelicalNext, OriginatingStanding, ProjectioningManifold}
alias PublicSituationMachineTurnZero.Floatationing.Diorama
alias PublicSituationMachineTurnZero.Workshop.{LayeringZero}
[output] = System.argv()
cards = CardMotor.initial()
scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})
{build,0} = System.cmd("git",["rev-parse","HEAD"])
build = String.trim(build)
context = BoundedStageOne.context(build,scene.geometry_revision,"fixture",%{turn: 0},cards)
groundward = %{folder: %{"id"=>"synthetic-plate-root","label"=>"Synthetic Grounding Folder"},file: nil}
reference = HelicalNext.reference()
charts = for sign <- ~w(A B), into: %{} do
  reading = AtRestConjoint.read(cards,sources,sign,groundward,reference,context)
  {sign, Map.take(reading,[:optical_origins,:motor_course,:seam_regarding,:collar,:groundward,:placed_inscriptions,:oag_regarding]) |> Map.put(:cubical,reading.tupleship.cubical) |> Map.put(:center, reading.tupleship.center)}
end
world = Diorama.build()
out = %{build: build, charts: charts, body: AtRestBodilySection.read(), pinning: AtRestBodilySection.pinning(), waistband: AtRestBodilySection.waistband(),
footings: AtRestFootings.read(cards), originating: OriginatingStanding.read(), threshold: Map.take(CardThreshold.source(),~w(paths pockets)), chart: CardRelationings.source()["chart"],
world: Map.take(world,[:stock,:seventh,:rail,:bunting,:inspection,:facets,:shell,:sailcloth]), manifold: ProjectioningManifold.reliable(),
layer: Enum.filter(LayeringZero.model().pieces,&(&1.id == "snail:coil"))}
File.write!(output,Jason.encode!(out))
"""
BUILD = "d01114196d8c2cb6122ccb5111febc6752600dd7"
TOLERANCE = 1e-9
GROUND = [3, 0, -3]
EYE = [3, 1.63, -3]
GROUND_AXES = [[1, 0, 0], [0, 0, -1], [0, 1, 0]]

def add(a, b):
    return [x + y for x, y in zip(a, b)]

def sub(a, b):
    return [x - y for x, y in zip(a, b)]

def scale(a, k):
    return [x*k for x in a]

def dot(a, b):
    return sum(x*y for x, y in zip(a, b))

def cross(a, b):
    return [a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0]]

def unit(a):
    return scale(a, 1/math.hypot(*a))

def center(points):
    return [sum(component)/len(points) for component in zip(*points)]

def rotate_b(a):
    x, y, z = a
    return [x, z, -y]

def point_b(a):
    return add(rotate_b(a), [3, 5.02, .40])

def inverse(b):
    x, y, z = sub(b, [3, 5.02, .40])
    return [x, -z, y]

def coordinates(point, origin, axes):
    return [dot(sub(point, origin), axis) for axis in axes]

def angle(a, b):
    cosine = dot(unit(a), unit(b))
    return math.degrees(math.acos(max(-1, min(1, cosine))))

def incidence(origin, direction, boundary_origin, basis, limits=None):
    denominator = dot(direction, basis[2])
    if abs(denominator) < TOLERANCE:
        return {"classification": "parallel" if abs(dot(sub(origin, boundary_origin), basis[2])) > TOLERANCE else "in-plane"}
    parameter = dot(sub(boundary_origin, origin), basis[2]) / denominator
    point = add(origin, scale(direction, parameter))
    local = coordinates(point, boundary_origin, basis)
    return {"parameter": parameter, "point": point, "local": local,
            "classification": "backward" if parameter < 0 else "forward",
            "inside_rectangle": None if limits is None else all(lo-TOLERANCE <= x <= hi+TOLERANCE for x, (lo, hi) in zip(local, limits))}

def read(path):
    return json.loads(Path(path).read_text())

def native_read(path):
    if path:
        return read(path)
    with tempfile.TemporaryDirectory(prefix="cr158-every-", dir=Path.cwd()) as scratch:
        output = Path(scratch)/"native.json"
        subprocess.run(["mix","run","--no-start","--no-compile","-e",NATIVE_PROBE,"--",str(output)], check=True)
        return read(output)

def survey(data):
    assert data["build"] == BUILD
    A, B = (data["charts"][key] for key in "AB")
    registration = read("priv/grounding/nineteenth-registration.json")
    atlas = read("docs/architecture/inspectioning/machine-atlas/source-world.json")
    rail_source = read("docs/architecture/inspectioning/machine-atlas/third/rail-source.json")
    sail = read("priv/floatationing/round-one-sources.json")["sail"]
    world = data["world"]
    families = {}
    ledger = []

    def register(family, identifier, source, origin, axes=None, corners=(), *,
                 standing="prepared digital", occurrence="held synthetic TURN 0",
                 passage=None, landmark="seated Eye comparison origin", bounds=None, reported=None):
        corners = list(corners)
        if len(corners)>1 and corners[-1] == corners[0]:
            corners.pop()
        if axes is None and len(corners) >= 3:
            u = unit(sub(corners[1], corners[0]))
            n = unit(cross(u, sub(corners[2], corners[0])))
            axes = [u, cross(n, u), n]
        points = [origin, *corners] if origin is not None else corners
        local = [coordinates(p, origin, axes) for p in corners] if axes else []
        ordered_edges = [math.dist(first, second) for first,second in zip(corners,corners[1:]+corners[:1])] if len(corners)>2 else []
        residual = max((math.dist(p, inverse(point_b(p))) for p in points), default=None)
        if residual is not None:
            assert residual < TOLERANCE, identifier
        native_residual = None
        if reported is not None:
            native_residual = max(math.dist(point_b(p), q) for p,q in zip(points,reported,strict=True))
            assert native_residual < TOLERANCE, identifier
        if bounds is None and local:
            bounds = [[min(p[i] for p in local),max(p[i] for p in local)] for i in range(2)]
        row = {"family":family, "id":identifier, "source":source, "revision":BUILD,
               "occurrence":occurrence, "standing":standing, "units":"EX-TENT",
               "A":{"origin":origin,"axes_u_v_normal":axes,"ordered_corners":corners},
               "B":{"origin":point_b(origin) if origin else None,"axes_u_v_normal":[rotate_b(v) for v in axes] if axes else None,"ordered_corners":[point_b(p) for p in corners]},
               "finite_local_bounds":bounds,"ordered_edge_lengths":ordered_edges,
               "entering_receiving_addresses":passage or [source,identifier],
               "groundward_origin_coordinates":coordinates(origin,GROUND,GROUND_AXES) if origin else None,
               "axes_in_groundward":[coordinates(v,[0,0,0],GROUND_AXES) for v in axes] if axes else None,
               "eye_relative_origin_parallel_axes":coordinates(origin,EYE,GROUND_AXES) if origin else None,
               "body_landmark":landmark,"body_pose":"filed seated comparison, exact physical transform unresolved",
               "body_transform":None,"occupied_clearance":None,
               "planarity_residual":max((abs(p[2]) for p in local),default=None),
               "A_to_B_to_A_residual":residual,"native_B_agreement":native_residual}
        ledger.append(row)
        families[family] = families.get(family,0)+1
        return row

    for plane in registration["planes"]:
        register("registered squares",plane["id"],"nineteenth-registration.json#/planes/"+plane["id"],
                 plane["center"],[plane["u"],plane["v"],plane["normal"]],plane["boundary"],standing="registered and dimensionally appointed")
    seat = data["originating"]["charts"]["A"]["landmarks"]
    for key in ("seatedSupport","seatedSacral","seatedLeftHip","seatedRightHip","approachSupport","approachSacral","approachLeftHip","approachRightHip"):
        register("body landmarks",key,"OriginatingStanding.read/0#/charts/A/landmarks/"+key,seat[key],standing="modeled point, no participating plane at point alone",landmark=key)
    support = A["motor_course"]["interfaces"][2]["reference"]["probe"]
    register("body support","projected support triangle","AtRestConjoint bodily reference / TraversalingPurchase",
             center(support["projected_support"]),GROUND_AXES,support["projected_support"],standing="derived and refused at tested point",landmark="seated hip/sacral triangle")
    hips=[seat[key] for key in ("seatedLeftHip","seatedRightHip","seatedSacral")]
    register("body support","appointed hip–sacral THREE","OriginatingStanding.read/0 & CR-025 / subsequent hip appointment",center(hips),
             corners=hips,standing="appointed modeled plane; installed receiving not demonstrated",landmark="modeled seated hips and sacral")
    for identifier,point,path in [
        ("steering Wheel",[3,1.5,-2.48],[[3,1.5,-2.48],[3,1.5,-2.36]]),
        ("transverse Bar",[3,1.1,-1],[[1.8,1.1,-1],[4.2,1.1,-1]])]:
        register("body support",identifier,"Bill Nineteenth CR-025 attachment ledger, a8713961",point,
                 passage=path,standing="historical candidate axis; common straight attachment refused",landmark=identifier)
    register("Square Cylinder threshold","modeled cylinder threshold","OriginatingStanding.read/0#/charts/A/landmarks/cylinderThreshold",
             seat["cylinderThreshold"],standing="threshold datum separate from the Square Axle stock and unknown loaded receiver")
    register("body support","Cushion upper section","SeatEqualization via motor bodily probe",support["point"],GROUND_AXES,standing="prepared point/plane incidence, pressure and installed bounds unresolved",landmark="seated support")
    pan = A["motor_course"]["interfaces"][2]["reference"]["pan"]
    register("body support","Pan /24 refusal","operating-witness.json#/route/native/refusals/0",pan["point"],standing="refused finite route; single sample supplies no section",landmark="Pan /24")
    for key, datum in data["body"].items():
        if key in ("foot","seat"):
            register("body support","bodily "+key,"AtRestBodilySection.read/0",datum,standing="modeled support datum; no loaded bearing",landmark=key)
    machine_eye = A["center"]["frames"]["seated"]
    register("optics","seated Eye comparison",machine_eye["source"],machine_eye["origin"],machine_eye["axes"],
             reported=[B["center"]["frames"]["seated"]["origin"]],standing="prepared orientation parallel transported from Groundward",landmark="seated Eye")
    voicing = data["threshold"]["paths"]["c-voice"][0]
    register("optics","Voicing lower ZERO","CardThreshold.source/0#/paths/c-voice",voicing[0],standing="ordered polyline, no elected surface",landmark="seated mouth",passage=voicing)
    optical = A["optical_origins"]["native"]
    register("optics","independent Light","AtRestConjoint optical_origins",optical["projectioning"],standing="independent ray origin, no surface")
    stock_ids = {"cb:monitor":"Monitor stock","cb:glass":"Glass stock","cb:table":"Table stock","cb:seat":"Seat stock","cb:seat-back":"Seat stock","cb:square-axle":"Square Axle stock"}
    for stock in world["stock"]:
        if stock["id"] in stock_ids:
            for index,corners in enumerate(stock["faces"]):
                register(stock_ids[stock["id"]],f'{stock["id"]}/face/{index+1}',"Diorama.build/0#/stock/"+stock["id"],center(corners),corners=corners)
    for key, family in (("c-pane-near","Glass pane paths"),("c-pane-far","Glass pane paths"),("c-cage","Cage opening"),("c-four","Crossing duplicates")):
        for index,loop in enumerate(data["threshold"]["paths"][key]):
            register(family,f"{key}/{index}","CardThreshold.source/0#/paths/"+key,center(loop[:-1]),corners=loop)
    rear = [face for stock in world["stock"] if stock["id"]=="cb:seat-back" for face in stock["faces"] if all(abs(p[2]+3.34)<TOLERANCE for p in face)]
    assert len(rear)==1
    register("rear PANE","prepared rear PANE","CR-156 XXV rear PANE / cb:seat-back face",center(rear[0]),corners=rear[0],standing="PRETEND reuse of stock face; installation unresolved")
    projected = A["seam_regarding"]["plates"][4]["evidence"]["projected_here"]
    register("Monitor comparison",projected["id"],"AtRestSeamRegarding.read/1#/plates/4",projected["origin"],projected["basis"],projected["boundary"])
    table = A["placed_inscriptions"]["table_regarding"]
    register("Table comparison","finished Table plan",table["source"],table["surface_origin"],table["basis"],standing="prepared Gauge basis; Stand-to-Table binding withheld")
    collar = A["cubical"]["collar"]
    for name,purchases,basis,datum in (("Cup","from_purchases","from_basis","from"),("Collar","toward_purchases","toward_basis","toward")):
        corners=collar[purchases]
        register("Cup/Collar",name+" purchases",collar["source"],center(corners),collar[basis],corners,
                 passage=[collar["from"],collar["toward"]],reported=[center(B["cubical"]["collar"][purchases]),*B["cubical"]["collar"][purchases]])
        register("Cup/Collar",name+" datum",collar["source"],collar[datum],standing="part datum, offset from finite purchase plane")
    valve = collar["finite_valve"]["valve"]
    register("Valve","Valve incidence plane","CollarRegistration /route/ribbon/15–17",valve["intersection"],
             GROUND_AXES,passage=[valve["origin"],valve["intersection"]],standing="prepared incidence; ordered section outline and loaded tie unresolved")
    for index,face in enumerate(sail["faces"]):
        register("Sailcloth facets",f"sail/face/{index+1}","priv/floatationing/round-one-sources.json#/sail/faces",center(face),corners=face,
                 standing="trial cloth facet; loaded shape unresolved")
    for face,bface in zip(A["cubical"]["cubical"]["faces"],B["cubical"]["cubical"]["faces"],strict=True):
        pts=face["corners"]
        register(".04 CUBICAL",str(face["id"]),"AtRestCubicalRegarding.read/2#/cubical/faces",center(pts),corners=pts,
                 standing="appointed PRETEND flat face",reported=[center(bface["corners"]),*bface["corners"]],passage=face["order"])
        assert dot(ledger[-1]["A"]["axes_u_v_normal"][2],face["normal"]) > 1-TOLERANCE
    crossing = A["placed_inscriptions"]["crossing"]
    circuit = crossing["circuit"]
    for square in crossing["local_squares"]:
        register("Quadrangling offices",square["office"]+" / "+square["level"],crossing["source"],crossing["center"],
                 corners=circuit,standing="four office labels on the same prepared finite circuit")
    for square in crossing["native_squares"]:
        register("Quadrangling source squares",square["id"],"CardRelationings.source/0#/squares",center(square["corners"]),corners=square["corners"])
    for facet in world["facets"]:
        for name,item in (("source",facet["original"]),("opposed",facet)):
            f=item["frame"]
            register("SEVENTH facets",facet["id"]+"/"+name,"Diorama.build/0#/facets/"+facet["revision"],f["origin"],
                     [f["u"],f["v"],f["normal"]],item["face"],passage=facet["stations"])
    for i,point in enumerate(A["cubical"]["crossing"]["positions"]):
        counterpart=B["cubical"]["crossing"]["positions"][i]
        register("Segmentationing positions",str(point["address"]),"AtRestCubicalRegarding / Crossing circuit",point["point"],reported=[counterpart["point"]],
                 standing="ordered position on existing Crossing plane, no additional plane at position")
    for name in ("c-out-by","c-up-by","c-footing-interval","c-mouth-to-slate","c-pane-near","c-seam","c-seam-quarter","c-slate","c-slate-square","c-landing-frames","c-landinging","c-monitor","c-two","c-cup","c-cup-rail","c-bow","c-needle-origin","c-axle-interval"):
        for index,points in enumerate(data["threshold"]["paths"][name]):
            polygon = len(points)>3 and math.dist(points[0],points[-1])<TOLERANCE
            same = len(points)>2 and math.hypot(*cross(sub(points[1],points[0]),sub(points[2],points[0])))>TOLERANCE
            register("Card paths and sections",f"{name}/{index}","CardThreshold.source/0#/paths/"+name,center(points[:-1]) if polygon else points[0],
                     corners=points if polygon and same else [],passage=points,standing="registered loop or addressed path; no additional plane for an open path")
    r59=[[6,3,-2],[6.870501863,3.397529184,-1.709832712],[7.305752794,3.596293776,-1.564749069]]
    for index,name in enumerate(("structural THREE","prepared FOUR Wall","prepared FIVE")):
        register("appointed course",name,"R59 / wharf-eighth-return",r59[index],passage=r59,standing="historical prepared centerline address, rounded source",landmark="structural Table / COB course")
    for region in world["seventh"]["regions"]:
        register("appointed course",region["id"],"Diorama.build/0#/seventh/regions",center(region["points"]),GROUND_AXES,
                 passage=region["stations"],bounds=[[min(p[0] for p in region["points"]),max(p[0] for p in region["points"])],
                                                  [min(p[2] for p in region["points"]),max(p[2] for p in region["points"])]],
                 standing="prepared horizontal enclosing section with finite A X/Z span")
    for wing in A["cubical"]["wings"]:
        corners=wing["signed_corner_order"]
        register("paired Wings","prepared paired Bar "+str(wing["stations"]),wing["source"],center(corners),corners=corners,
                 standing="prepared finite cut" if wing["finite_cut"] else "refused as finite rectangular cut")
    for identifier, point in (
        ("/12", [4.2803300858899105,1.5293595512902538,-1.2150000000000007]),
        ("/24", [4.5,2.092091101,-1.09]),
    ):
        corners=[add(point,[u,0,-v]) for u,v in ((-.125,-.125),(.125,-.125),(.125,.125),(-.125,.125))]
        register("body support","prepared Little ROUNDING "+identifier,
                 "CR-025 Bill Nineteenth attachment ledger / Workshop contours",point,GROUND_AXES,corners,
                 occurrence="historical prepared .25 × .25 footing comparator",
                 standing="prepared contour; underlying workshop Snail and exploration trials stay in their own frames")
    for identifier,origin in (("Hourglass waist",None),("Hourglass first flare",None),("Hourglass opposite flare",None),
                              ("Purchasing Surfacing FROM FIVE",None),("Square Cylinder loaded receiver",None)):
        register("unresolved installed registers",identifier,"See exception ledger under the same identifier",origin,standing="unresolved fitted surface")
    rail = rail_source["samples"]
    for r in rail:
        t,up = r["tangent"],r["up"]
        u = unit(cross(up,t))
        register("RAIL station sections",r["id"],"machine-atlas/third/rail-source.json@"+rail_source["revision"],r["point"],[u,cross(t,u),t],
                 passage=[r["id"],r["distance"]],standing="prepared normal section, contact envelope unavailable")
    helix = data["layer"][0]["paths"][0]
    for i,p in enumerate(helix):
        u=unit([p[0]-GROUND[0],0,p[2]-GROUND[2]])
        tangent=unit([u[2],-1/(3*math.pi),-u[0]])
        register("Coil sections",f"placed/{i:03}","LayeringZero.model/0#/snail:coil",p,[u,cross(tangent,u),tangent],
                 passage=[i,len(helix)-1-i],standing="derived analytic tangent section; stock and fitted receiver withheld")
    for a,b in zip(A["center"]["bunting"]["letters"],B["center"]["bunting"]["letters"],strict=True):
        samples=[sample["native"] for sample in a["samples"]]
        signed=[sample["signed"] for sample in b["samples"]]
        assert len(samples)==len(signed)
        assert max(math.dist(point_b(p),q) for p,q in zip(samples,signed))<TOLERANCE
        mid=samples[len(samples)//2]
        tangent=unit(sub(samples[len(samples)//2+1],samples[len(samples)//2-1]))
        u=unit([mid[0]-GROUND[0],0,mid[2]-GROUND[2]])
        v=unit(cross(tangent,u))
        register("Cage and Bunting",a["id"],A["center"]["bunting"]["placed_source"],mid,[cross(v,tangent),v,tangent],
                 passage=a["interval"],standing="derived tangent section of placed ordered glyph",reported=[signed[len(samples)//2]])
    controls = geometry_controls(registration,rail,helix,A,B,data,atlas)
    bearing_count=sum(row["A"]["axes_u_v_normal"] is not None for row in ledger)
    refused_nonplanar=sum((row["planarity_residual"] or 0)>TOLERANCE for row in ledger)
    return {"build":BUILD,"counts":families,"bearing_count":bearing_count,
            "nonplanar_refusals":refused_nonplanar,"qualified_flat_or_section_bearings":bearing_count-refused_nonplanar,
            "entries":ledger,"controls":controls,
            "exceptions_source":"every-plane-cr158-xxv.md#exceptions-and-smallest-next-inputs"}

def geometry_controls(registration,rail,helix,A,B,data,atlas):
    ground,constitutional=registration["planes"]
    c,axes=constitutional["center"],[constitutional[k] for k in ("u","v","normal")]
    delta=sub(c,GROUND)
    tilt=math.degrees(math.atan2(axes[1][2],axes[1][1]))
    rotation=math.degrees(math.atan2(dot(cross(GROUND_AXES[1],axes[1]),GROUND_AXES[0]),dot(GROUND_AXES[1],axes[1])))
    square_limits=[[-2,2],[-2,2]]
    normal_hit=incidence(GROUND,GROUND_AXES[2],c,axes,square_limits)
    c_hit=incidence(c,axes[2],GROUND,GROUND_AXES,square_limits)
    ray_b=incidence(point_b(c),rotate_b(axes[2]),point_b(GROUND),[rotate_b(v) for v in GROUND_AXES],square_limits)
    assert math.dist(point_b(c_hit["point"]),ray_b["point"])<TOLERANCE
    assert abs(c_hit["parameter"]-ray_b["parameter"])<TOLERANCE
    assert c_hit["inside_rectangle"] and normal_hit["inside_rectangle"]
    same=incidence(c,axes[2],c,axes,square_limits)
    reverse_hit=incidence(c,scale(axes[2],-1),GROUND,GROUND_AXES,square_limits)
    assert abs(c_hit["parameter"]+reverse_hit["parameter"])<TOLERANCE
    fixed_eye=incidence(EYE,[0,0,1],GROUND,GROUND_AXES,square_limits)
    assert fixed_eye["classification"]=="parallel"
    circuit=A["placed_inscriptions"]["crossing"]["circuit"]
    circuit_b=B["placed_inscriptions"]["crossing"]["circuit"]
    assert all(math.dist(point_b(p),q)<TOLERANCE for p,q in zip(circuit,circuit_b,strict=True))
    corners=circuit[:-1]
    b_first=[inverse(point) for point in reversed(circuit_b)]
    assert all(math.dist(p,q)<TOLERANCE for p,q in zip(b_first,reversed(circuit),strict=True))
    correspondence=[]
    for j,(start,end) in enumerate(((0,10),(10,20),(20,30),(30,40))):
        first,last=rail[start],rail[end]
        radial=corners[j]
        receiving=corners[(j+1)%4]
        chord=sub(last["point"],first["point"])
        cross_chord=sub(receiving,radial)
        diffs=[math.dist(first["point"],radial),math.dist(last["point"],receiving)]
        assert min(diffs)>TOLERANCE
        assert math.dist(inverse(point_b(first["point"])),first["point"])<TOLERANCE
        first_section=admit_rail(first,radial)
        last_section=admit_rail(last, receiving)
        correspondence.append({"addresses":[first["id"],last["id"]],"candidate_crossing_leg":A["placed_inscriptions"]["crossing"]["legs"][j],
             "rail_endpoints_A":[first["point"],last["point"]],"crossing_endpoints_A":[radial,receiving],"signed_rail_minus_crossing_in_B":[rotate_b(sub(first["point"],radial)),rotate_b(sub(last["point"],receiving))],
             "endpoint_residuals":diffs,"all_corner_residuals":[[math.dist(r["point"],p) for p in corners] for r in (first,last)],"nearest_corner_residuals":[min(math.dist(r["point"],p) for p in corners) for r in (first,last)],"chord_bearing_mismatch_degrees":angle(chord,cross_chord),
             "rail_entry_receiving_plane_residuals":[first_section,last_section],
             "rail_developed":last["distance"]-first["distance"],"rail_height_change":chord[1],
             "rail_tangent_change_degrees":angle(first["tangent"],last["tangent"]),
             "reversed_addresses":[last["id"],first["id"]],"closure":"refused same fixed address; fitted alternative unmeasured"})
    rho=lambda p:math.hypot(p[0]-3,p[2]+3)
    assert all(abs(rho(p)-1.5)<TOLERANCE for p in helix)
    corner_distances=[math.dist(GROUND,p) for p in ground["boundary"][:-1]]
    assert all(abs(r-2*math.sqrt(2))<TOLERANCE for r in corner_distances)
    polar=[]
    for index in (0,12,24,36,48,60,72,84,96,108,120,132,144):
        p=helix[index]
        phi=math.atan2(p[2]+3,p[0]-3)
        square_radius=2/max(abs(math.sin(phi)),abs(math.cos(phi)))
        p_b=point_b(p)
        assert math.dist(inverse(p_b),p)<TOLERANCE
        polar.append({"index":index,"A":p,"B":p_b,"plan_bearing_degrees":math.degrees(phi),"height":p[1],
                      "radius_to_square":square_radius,"radius_1_50_gap":square_radius-1.5,
                      "radius_2_00_gap":square_radius-2,"radius_2_00_status":"cardinal contact" if abs(square_radius-2)<TOLERANCE else "short of square boundary"})
    assert abs(math.dist(helix[0],helix[96])-1.0)<TOLERANCE
    assert math.dist(rail[0]["point"],rail[-1]["point"])>8
    assert math.dist(circuit[0],circuit[-1])<TOLERANCE
    probe=A["motor_course"]["interfaces"][2]["reference"]["probe"]
    return {"groundward_to_constitutional":{"A_displacement":delta,"B_displacement":rotate_b(delta),
                "groundward_local_displacement":coordinates(c,GROUND,GROUND_AXES),"full_rotation_about_A_positive_X_degrees":rotation,
                "constitutional_V_from_A_positive_Y_degrees":tilt,
                "constitutional_components_of_groundward_basis":[coordinates(v,[0,0,0],axes) for v in GROUND_AXES],
                "constitutional_normal_from_its_origin_to_ground":c_hit,"same_B_incidence":ray_b,
                "same_start_reversed":reverse_hit,"coincident_control":same,"groundward_normal_to_constitutional":normal_hit,
                "corner_y_range":[min(p[1] for p in constitutional["boundary"]),max(p[1] for p in constitutional["boundary"])]},
            "optics_and_support":{"Eye":fixed_eye,
              "Voicing":incidence(A["motor_course"]["interfaces"][1]["reference"]["lower"],[0,-.068,-.098],GROUND,GROUND_AXES,square_limits),
              "Light":A["center"]["controls"]["light"],
              "off_center_and_finite_miss":A["cubical"]["controls"],
              "wheel_bar":{"infinite_axis_clearance":.4,"finite_nearest_points":[[3,1.5,-2.36],[3,1.1,-1]],
                           "finite_gap":math.dist([3,1.5,-2.36],[3,1.1,-1])},
              "cushion_incidence":probe,"pan":A["motor_course"]["interfaces"][2]["reference"]["pan"]},
            "circles_and_square":{"corner_distances":corner_distances,"stations":polar,
              "plan_repeat_0_to_96":sub(helix[96],helix[0]),"first_to_last":sub(helix[-1],helix[0]),
              "pitch_A_Y_per_revolution":-1,"inverse_pitch":1,
              "one_winding_analytic_lengths_at_radii_1_50_and_2_00":[math.hypot(2*math.pi*r,1) for r in (1.5,2)],
              "developed_polyline_extent":sum(math.dist(p,q) for p,q in zip(helix,helix[1:])),
              "monitor_X":[1.8,4.2],"bunting_X_comparator":[1.5,4.5],"groundward_X":[1,5],
              "occupied_underfold":A["center"]["coil"]["underfold_control"]},
            "RAIL": {"candidate_connections":correspondence,"rail_native_count":len(rail),
                     "diorama_sample_count":len(atlas["rail"]),"endpoints_000_168":[rail[0],rail[-1]],
                     "whole_A_end_minus_start":sub(rail[-1]["point"],rail[0]["point"]),
                     "last_regarded_sections":[rail[i] for i in (40,110,111,168)],
                     "circuit_closure":math.dist(circuit[0],circuit[-1]),"crossing_course":circuit,
                     "reverse_circuit_B":list(reversed(circuit_b)),"B_first_native_A_return":b_first},
            "three_four_seventh":{"raw_cage_opening":data["originating"]["charts"]["A"]["landmarks"]["cageOpeningCenter"],
                "seventh":data["world"]["seventh"],"interpolation_course_join":None,
                "prepared_OAG_stations":[{k:item[k] for k in ("index","native_sample","degrees","target","under","over","section_incidence")} for item in A["center"]["paired"]["stations"]]},
            "source_read":[A["cubical"]["segmentationing"]["from_under"],B["cubical"]["segmentationing"]["reverse"]],
            "sail_bearing":A["motor_course"]["interfaces"][3]["reference"]["cloth"],"collar":A["cubical"]["collar"],
            "cubical_adverse":A["cubical"]["comparisons"],"stock_refusal":A["cubical"]["stock"],"prepared_footings":data["footings"]["footings"],
            "body_comparison":data["body"],"installed_stock_fit":None}

def admit_rail(sample,corner):
    return dot(sub(corner,sample["point"]),sample["tangent"])

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output",type=Path)
    parser.add_argument("--native",type=Path)
    args=parser.parse_args()
    result=survey(native_read(args.native))
    args.output.write_text(json.dumps(result,ensure_ascii=False,sort_keys=True,separators=(",",":"))+"\n")
    print(f"{len(result['entries'])} addressed rows, {result['bearing_count']} bearings, {result['nonplanar_refusals']} explicitly nonplanar")

if __name__=="__main__":
    main()
