"""Reduce the exact native export to a body-relative plane ledger and RAIL controls."""
import csv
import json
import math
import sys
from collections import Counter
from itertools import pairwise
from pathlib import Path

ROOT = Path(__file__).parent
NATIVE = json.loads(Path(sys.argv[1]).read_text())
A = NATIVE["charts"]["A"]
B = NATIVE["charts"]["B"]
BUILD = NATIVE["build"]
BODY = NATIVE["body"]["landmarks"]
EYE = BODY["eye"]
GROUND = NATIVE["planes"][0]
CONSTITUTIONAL = NATIVE["planes"][1]
G = GROUND["center"]
rows = []


def dot(a, b):
    return sum(x*y for x, y in zip(a, b))


def add(a, b):
    return [x+y for x, y in zip(a, b)]


def sub(a, b):
    return [x-y for x, y in zip(a, b)]


def mul(n, x):
    return [n*t for t in x]


def norm(a):
    return math.hypot(*a)


def unit(a):
    return mul(1/norm(a), a)


def cross(a, b):
    x, y, z = a
    u, v, w = b
    return [y*w-z*v, z*u-x*w, x*v-y*u]


def centroid(points):
    return [sum(values)/len(points) for values in zip(*points)]


def orient(a):
    return [a[0], a[2], -a[1]]


def signed(a):
    return add(orient(a), [3, 5.02, .4])


def inverse(b):
    return [b[0]-3, .4-b[2], b[1]-5.02]


def repr_point(p, origin, axes):
    return [dot(sub(p, origin), axis) for axis in axes]


def difference_angle(a, b):
    return math.degrees(math.atan2(norm(cross(a, b)), dot(a, b)))


def local_basis(normal, guide):
    n = unit(normal)
    u = unit(sub(guide, mul(dot(guide, n), n)))
    return [u, cross(n, u), n]


def from_tangent(tangent):
    t = unit(tangent)
    guide = [0, 1, 0] if abs(t[1]) < .98 else [1, 0, 0]
    return local_basis(t, guide)


# Eye chart uses the filed hip lateral line, neutral Eye direction and calibrated native UP.
BODY_AXES = [unit(sub(BODY["Lhip"], BODY["Rhip"])), [0, 1, 0], A["sources"]["eye"]["direction"]]
GROUND_AXES = [GROUND[k] for k in ("u", "v", "normal")]
assert norm(sub(cross(*BODY_AXES[:2]), BODY_AXES[2])) < 1e-12
rays = {k: A["sources"][k] for k in ("eye", "light", "voicing")}


def incidence(origin, basis, corners, ray, segment=False):
    p, d = ray["origin"], ray["direction"]
    n = basis[2]
    cos = dot(unit(d), n)
    numerator = dot(sub(origin, p), n)
    if abs(cos) < 1e-10:
        return {"status": "coplanar" if abs(numerator) < 1e-10 else "parallel",
                "signed_origin_offset": -numerator}
    t = numerator/dot(n, d)
    hit = add(p, mul(t, d))
    # Winding-independent signed convex-edge distance toward the polygon centroid.
    margins = []
    for a, b in pairwise(corners + corners[:1]):
        edge_normal = unit(cross(n, sub(b, a)))
        if dot(sub(origin, a), edge_normal) < 0:
            edge_normal = mul(-1, edge_normal)
        margins.append(dot(sub(hit, a), edge_normal))
    margin = min(margins)
    permitted_t = t >= -1e-10 and (not segment or t <= 1+1e-10)
    return {"t": t, "reverse_same_origin_t": -t, "cos": cos, "edge_margin": margin,
            "forward_finite": permitted_t and margin >= -1e-10, "A_cut": hit, "B_cut": signed(hit)}


def plane(family, ident, source, *, corners=None, origin=None, axes=None, bounds=None,
          status="registered", frame="A-world", limitation="", entering=None, receiving=None):
    if corners and len(corners) > 3 and math.dist(corners[0],corners[-1]) < 1e-10:
        corners = corners[:-1]
    if corners and axes is None:
        first = sub(corners[1], corners[0])
        axes = local_basis(cross(first, sub(corners[-1],corners[0])), first)
    origin = origin if origin is not None else centroid(corners) if corners else None
    row = {"family":family,"id":ident,"source":source,"revision":BUILD,
           "occurrence":"neutral synthetic TURN 0; no selected File or acquisition",
           "space":frame,"units":"EX-TENT" if frame=="A-world" else "source-local units",
           "status":status,"A_origin":origin,"A_basis":axes,"A_corners":corners,
           "limits":bounds,"entering_address":entering,"receiving_address":receiving,
           "body_landmark":"filed seated Eye, neutral pivot" if frame=="A-world" else None,
           "hold_or_limitation":limitation}
    if axes is not None:
        row["basis_error"] = max(abs(dot(a,b)-(i==j)) for i,a in enumerate(axes) for j,b in enumerate(axes))
        assert row["basis_error"] < 5e-8, (ident,row["basis_error"])
    if frame == "A-world" and origin is not None and axes is not None:
        row.update({"body_origin_local":repr_point(origin,EYE,BODY_AXES),
                    "body_basis_local":[[dot(v,a) for a in BODY_AXES] for v in axes],
                    "ground_origin_local":repr_point(origin,G,GROUND_AXES),
                    "ground_basis_local":[[dot(v,a) for a in GROUND_AXES] for v in axes],
                    "eye_signed_normal_offset":dot(sub(EYE,origin),axes[2]),
                    "B_origin":signed(origin),"B_basis":[orient(x) for x in axes],
                    "B_corners":[signed(p) for p in corners] if corners else None,
                    "inverse_error":max(math.dist(p,inverse(signed(p))) for p in [origin]+(corners or []))})
    if corners and axes:
        row["planarity_residual"] = max(abs(dot(sub(p,origin),axes[2])) for p in corners)
        row["finite_edges"] = [math.dist(a,b) for a,b in pairwise(corners+corners[:1])]
        if row["planarity_residual"] > 1e-8:
            row["status"] = "nonplanar comparison boundary"
            row["hold_or_limitation"] += " No single finite plane incidence."
        elif frame == "A-world":
            row["finite_optical"] = {k:incidence(origin,axes,corners,v,k=="voicing") for k,v in rays.items()}
    elif axes is not None and frame == "A-world":
        row["finite_optical"] = "No bounded receiving polygon established."
    rows.append(row)


def box(family, ident, source, bounds, status):
    (x,y,z),(xx,yy,zz)=bounds
    pts=[[x,y,z],[xx,y,z],[xx,yy,z],[x,yy,z],[x,y,zz],[xx,y,zz],[xx,yy,zz],[x,yy,zz]]
    for side,ids in zip(("z-lo","z-hi","y-lo","x-hi","y-hi","x-lo"),
                        ([0,3,2,1],[4,5,6,7],[0,1,5,4],[1,2,6,5],[2,3,7,6],[3,0,4,7])):
        plane(family, f"{ident}/{side}", source, corners=[pts[i] for i in ids],status=status)


for p in NATIVE["planes"]:
    plane("HERE",p["id"],"priv/grounding/nineteenth-registration.json#/planes/"+p["id"],
          corners=p["boundary"],origin=p["center"],axes=[p["u"],p["v"],p["normal"]],
          limitation="Coordinate registration only; no elected same-occurrence body attachment.")
for name in ("here","monitor","staging"):
    p=NATIVE["reference"][name]
    plane("manifold",name,"ProjectioningManifold.reliable/0#"+name,
          corners=p["corners"],origin=p["center"],axes=p["basis"])
for name, p in NATIVE["world_stock"].items():
    box("stock",name,"source-world.json#/stock/"+name+" @ "+p["revision"],p["bounds"],"filed stock")
box("near aperture","near-aperture","source-world.json#/aperture",
    list(map(list,zip(*(NATIVE["near_aperture"][q] for q in "xyz")))),"filed aperture bounds")
box("bodily support","Cushion","SeatEqualization.read/1#/airCourse/cushionTrial",A["cushion"]["bounds"],"prepared")
box("bodily support","Pan","WorkshopNeedleCollar.read/3#/cushion/pan",A["cushion"]["pan"],"filed duplicate of the Seat stock bounds")
for side, points in NATIVE["body"]["contactPatches"].items():
    plane("body witness contact", side, NATIVE["body_filing"]+"#/contactPatches/"+side,
          corners=points, status="model contact patch",
          limitation="Approximate anatomical patch from body model. Loaded interface is unresolved.")
for case in A["support"]:
    for face in case["faces"]:
        plane("bodily support",case["name"]+"/"+face["name"],"WorkshopNeedleCollar.read/3#/support_sections",
              corners=face["native"],status="prepared" if face["contains"] else "refused support trial",
              bounds={"shaft_radius":case["radius"],"source_edges":face["edges"]})
for name in ("eye","light","voicing"):
    r=rays[name]
    plane("optical sections",name+"-normal","AtRestTupleship.read/4#/zeros/"+name,
          origin=r["origin"],axes=from_tangent(r["direction"]),status="derived normal section",
          limitation="A ray fixes origin and direction; no finite rim or installed section. In-plane axes are a comparison convention.")
for p in A["optics"]["surfaces"]:
    plane("optical duplicate",p["source"]+"/"+p["face"],"AtRestFifthRegarding.read/3#/studies/04",
          corners=p["corners"],bounds={"native_incidence":p["hits"]},status="filed optical readback")
p=A["axle"]["03"]["candidate"]
plane("PANE","proposed-rear-pane","AtRestAxleRegarding.read/1#/studies/03",
      corners=p["corners"],status="prepared; actual receiver unresolved",
      limitation="Same profile as the front Seat-back stock face; no elected installed PANE.")
plane("stock","axle-rear-wall","source-world.json#/fixed/wall",corners=NATIVE["world_fixed"]["wall"]["points"])
for s in A["purchasing"]["course"]["sections"]:
    plane("Purchasing FROM FIVE",s["id"],"AtRestFitment.read/3#/course/sections",
          corners=s["native"],bounds={k:s[k] for k in ("up","onward","half_error","heights")},
          status="prepared sequence; occupied passage unqualified")
plane("Purchasing FROM FIVE","Footing platform","AtRestFitment.read/3#/course/platform",
      corners=A["purchasing"]["course"]["platform"],bounds={"margin":A["purchasing"]["course"]["platform_margin"]},status="prepared")
plane("Purchasing FROM FIVE","Bellows surrounding FOUR","AtRestFifthRegarding.read/3#/studies/06",
      corners=A["bellows"]["surrounding_four"],status="prepared; actual FIFTH held")
for k in ("from_purchases","toward_purchases"):
    p=A["cubical"]["collar"]
    plane("Cup / Sailcloth / Collar",k,p["source"],corners=p[k],status="prepared ordered Cloth face",
          limitation="Four purchases on one section; no opposite installed Hourglass profile.")
plane("Cup / Sailcloth / Collar","Cup normal section","CollarRegistration.prospective/3#/cupToCollar",
      origin=A["cubical"]["collar"]["from"],axes=A["cubical"]["collar"]["from_basis"],
      limitation="Cup center and basis filed; load and separate finite Cup rim open.")
plane("Valve","archived-exit-flap","operating-witness.json#/route/ribbon/16",
      corners=NATIVE["collar_ordered"]["valveSection"],bounds=NATIVE["collar_ordered"]["finiteParallel"],
      status="filed; transported Collar fit refused")
for f in A["cubical"]["cubical"]["faces"]:
    plane("CUBICAL",".04-Groundward/"+str(f["id"]),"AtRestCubicalRegarding.read/2#/cubical/faces",
          corners=f["corners"],bounds={"corner_order":f["order"],"filed_normal":f["normal"]},status="prepared")
for name in ("prepared","retained","quarter_turn"):
    p=A["gallery"]["flats"][name]
    plane("OVER ACROSS and Table","Flat/"+name,A["gallery"]["flats"]["source"],
          corners=p["native"],bounds={"dimensions":p["dimensions"]},status="prepared")
for cube in A["seam"]["7"]["cubes"]:
    for i, f in enumerate(cube["faces"],1):
        plane("CUBICAL inherited monitor comparison",f'monitor-{cube["edge"]}/face/{i}',
              "AtRestSeamRegarding.read/1#/plates/7/cubes",
              corners=[cube["vertices"][k-1] for k in f["order"]],
              bounds={"filed_normal":f["normal"],"corner_order":f["order"],"edge":cube["edge"]},
              status="historical Monitor dimensional comparison",
              limitation="This displaced Monitor-centered comparator and its .08 sensitivity have a different center from the current Groundward CUBICAL.")
for name in ("prepared","retained","quarter_turn"):
    a=A["gallery"]["flats"][name]["signed"]
    b=B["gallery"]["flats"][name]["signed"]
    assert max(math.dist(signed(p),q) for p,q in zip(a,b))<1e-12
for p,q in zip(A["receiver"]["circuit"],B["receiver"]["circuit"]):
    assert math.dist(signed(p),q)<1e-12
for p in A["square_references"]:
    plane("lawful Quadrangling",p["id"],p["source"],corners=p["boundary"],axes=p["basis"],origin=p["origin"],
          bounds={"candidate_count":len(p["candidates"])},status="filed; receiver held")
plane("lawful Quadrangling","ordinary PRETEND receiver",A["receiver"]["source"],
      corners=A["receiver"]["circuit"],bounds={"legs":A["receiver"]["legs"]},status="prepared")
for p in NATIVE["plate_sections"]:
    plane("Square Cylinder",p["id"],p["source"],corners=p["corners"],origin=p["center"],
          axes=[p["u"],p["v"],p["normal"]],bounds={"circle":p["circle"],"constitutional_square":p["constitutional_square"]},
          status="section comparison",limitation="Independent Diorama section centered in the registered SIX scene.")
for d in A["gallery"]["surveyed_doors"]:
    plane("RAIL entrances and receivers",d["id"],d["source"],corners=d["points"],
          entering=d["threshold"],bounds={"approach_bearing":d["bearing"]},
          limitation="Surveyed Door. No RAIL ordinal selects it by itself.")
for f in NATIVE["facets"]:
    p=f["frame"]
    plane("Segmentationing",f["id"],"Diorama.build/0#/facets @ "+f["revision"],
          corners=f["face"],origin=p["origin"],axes=[p["u"],p["v"],p["normal"]],
          entering=f["stations"][0],receiving=f["stations"][1],status="prepared pipe facet")
for s in A["ribbon"]["sections"]:
    plane("Assembly Ribbon",s["id"],A["ribbon"]["source"],
          corners=s["vertices"],origin=s["center"],status="filed section")
    if s.get("open_strip"):
        face=s["open_strip"]
        for name,points in (("outside",face["vertices"]),("inside",list(reversed(face["vertices"])))):
            plane("Assembly Ribbon sides",s["id"]+"/"+name,A["ribbon"]["source"],corners=points,
                  entering=face["along"][0],receiving=face["along"][1],status="filed open strip")
for cage in NATIVE["cages"]:
    face_count=len(cage["native"]["faces"])
    for i,f in enumerate(cage["native"]["faces"]):
        plane("CUBICAL Letter Cage",f'{cage["id"]}/face/{i}',cage["source"],
              corners=f, frame="Civic-Cage-local",bounds={"source_interval":cage["interval"],"native_face_count":face_count},
              entering=cage["interval"][0],receiving=cage["interval"][1],status="prepared source-local face",
              limitation="Ordered fixed alphabet source. Elected authored and global body transform held.")
for label,points in (("dense",NATIVE["coil"]),("prepared",[s["point"] for s in NATIVE["prepared_stations"]])):
    for i,p in enumerate(points):
        tangent=unit(sub(points[min(i+1,len(points)-1)],points[max(0,i-1)]))
        plane("Coil "+label,f"{label}/{i:03d}","LayeringZero.model/0#/snail:coil" if label=="dense" else "HelicalNext.reference/0#/stations",
              axes=from_tangent(tangent),origin=p,entering=max(i-1,0),receiving=min(i+1,len(points)-1),
              status="derived sampled section",limitation="Curve tangent supplies orientation. Occupied section width and material association remain open.")
for glyph in A["bunting"]["letters"]:
    for i,(t,p) in enumerate(zip(glyph["trial_samples"],glyph["samples"])):
        across=unit(sub(t["edges"][1],t["edges"][0]))
        plane("Bunting trial",f'{glyph["id"]}/trial/{i}',A["bunting"]["historical_source"],frame="Bunting-local",
              origin=t["point"],axes=local_basis(t["tangent"],across),bounds={"ordered_edges":t["edges"]},
              entering=p["address"],status="filed source-local, decorative projection")
        neighbors=glyph["samples"]
        tangent=unit(sub(neighbors[min(i+1,len(neighbors)-1)]["native"],neighbors[max(0,i-1)]["native"]))
        plane("Bunting transported",f'{glyph["id"]}/placed/{i}',A["bunting"]["placed_source"],
              origin=p["native"],axes=from_tangent(tangent),bounds={"digitally_returned":p["returned"]},
              entering=p["address"],status="derived tangent section",
              limitation="No occupied rim or authored File binding. Corners are in the distinct civic source.")
rail=NATIVE["rail"]["samples"]
for i,p in enumerate(rail):
    plane("RAIL station sections",p["id"],"priv/floatationing/round-one-sources.json#/rail",
          origin=p["point"],axes=local_basis(p["tangent"],p["up"]),entering=rail[max(i-1,0)]["id"],
          receiving=rail[min(i+1,len(rail)-1)]["id"],bounds={"address_arclength":p["distance"]},status="filed station frame",
          limitation="Tangent/up gives a section plane. The same-occurrence Craft front/rear occupied profile is unmeasured.")

# Record unmet fields alongside surveyed rows. No invented physical coordinates.
exceptions = [
    ("Constitutional HERE / Body","mounted origin and rotation","nineteenth-registration.json#/planes; CR-025 body-witness and live neutral model","Eye-anchored comparator exists. Sacral and hip midpoint give different origin offsets.","Elect three noncollinear same-occurrence body/receiver marks with posture and axis, or explicitly elect Eye for digital comparison only.","Physical body attachment and pressure remain held for the digital choice."),
    ("Seat/Pan/Cushion","load contact and occupied envelope","SeatEqualization.read/1; CR-025; WorkshopNeedleCollar support_sections","Cushion hit is on the face, outside the supported triangle by .027539883. The closed Pan margin is −.15.","Measure contact patch and loading/displacement in the elected posture, including phase extrema.","The prepared signed incidence is readable. A nonpositive loaded margin refuses passage."),
    ("Eye, Light, Voicing","mounted section and common pupil","EmbodiedRegarding, ConjointZero and AtRestAxleRegard optics","Separate ray origins and independent finite misses; a direction alone supplies no installed section outline.","Supply each ordered aperture rim, independently measured pupil, axis and finite receiver.","Independent rays remain readable. Coincidence and shared optical mount remain held."),
    ("Machine and human openings","issuing section through chest / camera","AtRestConjoint appointed_body.openings; CR-025 Bellows/Camera","Chest and Eye are positioned; no signed chest issuing basis or camera pupil/installation.","Supply pupil, ordered four or surveyed rim points and one same-occurrence camera/body placement.","A chosen visual origin cannot substitute for physical camera ray passage."),
    ("Monitor, Glass, PANE","fitted receiver and occupied depth","source-world.json stock, AtRestFifth and AtRestAxle readings","The .015 opening is .025 smaller than the .040 Ribbon. Rear PANE comparison is −2.305 signed Z; two stock faces independently known.","Survey installed ordered receiver faces, material thickness and swept minimum clearance.","The known adverse interval refuses any claim of physical THROUGH passage."),
    ("Table, Wheel and Bar","common bearing and occupied longitudinal sweep","CR-025 sealed ledger; world stock; AtRestFitment pivots","Wheel and Bar axes are skew with .40 separation. Prepared Table envelope and marks are separate.","Survey same-occurrence wheel/Bar contact pair, signed linkage axis, permitted travel and Table stop under load.","Keep steady independent pivot/Regard and refuse a forced straight shared axis."),
    ("Purchasing FROM FIVE","through section and support","AtRestFitment.read/3 course; AtRestFifthRegarding studies 06","Mixing to RAIL approach minimum signed advance −.48 and corner margin −.54; supported actual FIFTH NIL.","Measure ordered receiving face/profile and first positive occupied interval at that junction.","Negative witness remains. A future supported positive same-source cut might qualify the next preview only."),
    ("Sailcloth/Cup/Valve/Hourglass","opposite flares, installed waist and loaded receiver","Movement FIVE; CollarRegistration; CR-158 first addendum; latest .04 reader","Prepared .96×.22 section at W=.20, offset V=.11, archived Valve exit 1.430028139 miss, native W-face miss .007508394.","Survey the waist center, actual axis, two flare boundaries and matching Valve exit/load section.","The prepared .04 W ray is reversible. Direct fitted passage remains refused by the current operands."),
    ("Square Cylinder and .04 CUBICAL","mounted shape and common receiver","Floatationing.Diorama sections; AtRestCubicalRegarding; CR-153","Native three section charts and six dimensional faces present. No supported Cylinder-to-waist or common mounted .04 section.","Elect which source section participates, then survey its ordered common receiver and actual face axis.","Digital face navigation may proceed; new radius or new objects are unnecessary."),
    ("Lawful Quadrangling / THREE, FOUR, SEVENTH","common corner-to-station transform","native four square register, AtRestOutreading, ProjectioningManifold, CR-144, Floatationing.SEVENTH regions","Four ordered Crossing offices, 16 corner addresses, 17 prepared helix positions. SEVENTH pipe 24→28 and current FOUR roof/THREE structural sources have distinct frames.","Name the exact signed entrance, corner/receiver IDs, station interval and authorized scene occurrence.","A numbered coincidence cannot establish a coupled lead or fitted path."),
    ("Civic Cage and Bunting","same authored File and occupied frame","InscriptionResolution.curved_cages/0, AtRestCenterRegarding.bunting, CR-158","25 glyphs, 225 trial/placed samples, exact N18/M19 seam. Source-local cage facets and runtime placed sections have separate frames.","Bind immutable authored revision, directed section and geometry, with authorized owner and same center receipt.","Filed digital Presentationing can proceed without borrowing authored identity or installing a twist."),
    ("Segmentationing and Coil","installed section and source-bound supply","Diorama EIGHTH facets, LayeringZero, AtRestCenterRegarding and AtRestFootings","32 source facets; prepared radius 1.50 and source-local .85; first underfold contact occurs at both initial segments.","Survey exact intermediate section and positive occupied clearance under load at the selected station.","The existing occupied control refuses common aperture supply. Digital curvature survives."),
    ("RAIL versus Crossing corners","front/rear geometry, same occurrence and closure","Storybook 4699–4728, 5426–5444; Diorama #/rail; CR-025; ProjectioningManifold.corner_regard","Registered rail endpoints, tangents and a candidate interval map; none establishes a closed path or vehicle envelope.","Give front/rear contact offsets, rear articulation limit/phase and occupied cross sections, then elect precise corner address/physical width.","A centerline span is testable; Craft sweep, corner fit and Storybook loop closure remain separate."),
    ("1.50→2.00 interpolation","what is being changed and how the section is held","LayeringZero coil radius 1.50; FOUR ground boundary; Human addendum","2.00 can mean ground-plan radius or separate structural span. Radial interpolation reaches side midpoints, never all corners.","Elect plan radius or another named measurement, then provide the allowed receiver and any stock length/conservation constraint.","Plan-radius preview changes shape/length. A bearing-dependent corner track is a different path."),
    ("REAL REAL / Groundward Folder / File File","authorized descriptor and actual locality","CI-093/096/097; AtRestLive.conjoint_groundward; Grounding.ordinary_resources","REAL REAL spatial point is NIL. Neutral fixture has no selected descriptor; PRETEND square remains separate.","Use the existing owner-local election for exact Folder path and File revision with scoped authority. No real location is needed for the display.","Only acquired authority enables source-bound disclosure. No synthetic alias can stand for private custody."),
]
for title,field,source,known,measurement,consequence in exceptions:
    plane("unresolved ledger",title,source,status="unresolved / refused as stated",frame="unbound",
          limitation=f"{field}. {known} Further operand: {measurement} Consequence: {consequence}")

def nearest_plan_segment(points, corner):
    xz=lambda p:[p[0],p[2]]
    c=xz(corner)
    best=None
    for i,(a,b) in enumerate(pairwise(points)):
        a,b=xz(a),xz(b)
        d=sub(b,a)
        relative=0 if dot(d,d)==0 else max(0,min(1,dot(sub(c,a),d)/dot(d,d)))
        hit=add(a,mul(relative,d))
        distance=math.dist(c,hit)
        if best is None or distance < best["distance"]:
            best={"distance":distance,"segment_offset":i,"t":relative,"plan_cut":hit}
    return best


def interval(i,k):
    a,b=rail[i],rail[k]
    pts=[r["point"] for r in rail[i:k+1]]
    d=sub(b["point"],a["point"])
    return {"from":a["id"],"toward":b["id"],"A": [a["point"],b["point"]],
            "B":[signed(a["point"]),signed(b["point"])],"delta_A":d,"delta_B":orient(d),
            "reverse_A":mul(-1,d),"reverse_B":mul(-1,orient(d)),
            "spatial_chord":norm(d),"plan_chord":math.hypot(d[0],d[2]),
            "developed":sum(math.dist(p,q) for p,q in pairwise(pts)),
            "bearing_delta_degrees":difference_angle(a["tangent"],b["tangent"]),
            "plan_bounds":[[min(p[i] for p in pts),max(p[i] for p in pts)] for i in (0,2)],
            "height_range":[min(p[1] for p in pts),max(p[1] for p in pts)],
            "nearest_groundward_corners":[nearest_plan_segment(pts,c) for c in GROUND["boundary"][:4]]}
rail_intervals=[interval(i,i+10) for i in range(0,40,10)]
for i,p in enumerate(rail_intervals):
    p["candidate_wedge"]=NATIVE["wedges"][i]
    corners=A["receiver"]["circuit"]
    p["receiver_control"]={"crossing_A":[corners[i],corners[i+1]],
        "crossing_offset_A":[sub(corners[i+j],p["A"][j]) for j in (0,1)],
        "same_endpoints":all(math.dist(corners[i+j],p["A"][j])<1e-12 for j in (0,1))}
# RAIL is registered as centerline/tangent geometry only. Front/rear dimensions are unelected.
rail_controls={"intervals":rail_intervals,"displayed_000_040":interval(0,40),
               "remaining_040_168":interval(40,168), "whole_000_168":interval(0,168),
               "authoritative_closed_join":None,"loaded_craft_sweep":None}

# A transparent preview: retain pitch and phase and vary plan radius only.
circle=[]
for r in (1.5,1.625,1.75,1.875,2.0):
    circle.append({"r":r,"cardinal_margin":2-r,"corner_deficit":2*math.sqrt(2)-r,
                   "one_winding_developed_preview":math.hypot(2*math.pi*r,1),
                   "one_repeat_plan_delta_A":[0,-1,0],"one_repeat_plan_delta_B":[0,0,1]})
radial={"interpretation":"Radius-only comparison in placed coil's Groundward plan chart; pitch retained as a preview, no same-stock assertion.",
        "boundary_ray": "2/max(|cos(theta)|,|sin(theta)|)",
        "circle_controls":circle,"transverse_ranges":{"Monitor":[1.8,4.2],"placed_bunting":[1.5,4.5],"Groundward":[1,5]},
        "dense_return":{"A":NATIVE["coil"][96],"B":signed(NATIVE["coil"][96])},
        "prepared_return":{"A":NATIVE["prepared_stations"][8]["point"],
                           "B":signed(NATIVE["prepared_stations"][8]["point"])},
        "authoritative_interpolation":None}
assert len({(r["family"],r["id"]) for r in rows})==len(rows)
counts=Counter(r["family"] for r in rows)
expected={"HERE":2,"stock":37,"near aperture":6,"RAIL station sections":169,
          "CUBICAL Letter Cage":sum(len(c["native"]["faces"]) for c in NATIVE["cages"]),
          "Bunting trial":225,"Bunting transported":225,"Coil dense":145,"Coil prepared":17,
          "RAIL entrances and receivers":8,"Segmentationing":32,"lawful Quadrangling":5}
assert all(counts[k]==v for k,v in expected.items()),(counts,expected)
assert len(A["ribbon"]["sections"])==counts["Assembly Ribbon"]
assert counts["Assembly Ribbon sides"] == 2*sum(bool(s.get("open_strip")) for s in A["ribbon"]["sections"])
assert all(not r["receiver_control"]["same_endpoints"] for r in rail_intervals)
theta=math.degrees(math.atan2(CONSTITUTIONAL["v"][1],-CONSTITUTIONAL["v"][2]))
summary={"build":BUILD,"geometry_revision":NATIVE["geometry_revision"],"turn":NATIVE["turn"],
         "rows":len(rows),"counts":dict(counts),"validated_source_counts":expected,
         "maximum_chart_inverse_residual":max(r.get("inverse_error",0) for r in rows),
         "nonplanar_boundary_count":sum(r.get("planarity_residual",0)>1e-8 for r in rows),
         "body_reference":{"origin":EYE,"axes":BODY_AXES,"landmarks":BODY,
                           "native_support":A["body"]["body"],"cushion_probe":A["ground_probe"],
                           "unbound_openings":A["body"]["openings"], "filed_scope":NATIVE["body"]["scope"]},
         "constitutional_registration":{"A_rotation_degrees_about_positive_X":theta,
              "A_displacement":sub(CONSTITUTIONAL["center"],G),"B_displacement":orient(sub(CONSTITUTIONAL["center"],G)),
              "ground_in_constitutional_frame":repr_point(G,CONSTITUTIONAL["center"],[CONSTITUTIONAL[k] for k in ("u","v","normal")]),
              "eye_in_constitutional_frame":repr_point(EYE,CONSTITUTIONAL["center"],[CONSTITUTIONAL[k] for k in ("u","v","normal")]),
              "machine_to_body_mount":None},

         "three_four_seventh":{"THREE_structural_table":A["axle"]["04"]["table"],
             "FOUR_reliable_corners":NATIVE["reference"]["here"]["corners"],
             "SEVENTH":NATIVE["seventh"],"prepared_cloth":A["cloth"]["cloth"],
             "source_axis_link":None},
         "rail":rail_controls,"interpolation":radial,"exceptions":exceptions}
(ROOT/"evidence.json").write_text(json.dumps(summary,sort_keys=True,indent=2,ensure_ascii=False)+"\n")
fields=list(dict.fromkeys(key for row in rows for key in row))
with (ROOT/"register.csv").open("w",newline="") as handle:
    writer=csv.DictWriter(handle,fieldnames=fields,lineterminator="\n")
    writer.writeheader()
    for row in rows:
        writer.writerow({k:json.dumps(v,separators=(",",":"),ensure_ascii=False) if isinstance(v,(list,dict)) else v
                         for k,v in row.items()})
