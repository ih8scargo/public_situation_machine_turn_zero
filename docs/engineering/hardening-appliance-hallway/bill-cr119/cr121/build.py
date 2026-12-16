#!/usr/bin/env python3
"""Render only the three CR-121 supplements with the CR-119 plate renderer."""
import argparse
import json
import math
from pathlib import Path
import subprocess
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
import build as atlas
from build import AMBER, INK, ROSE, TEAL, YELLOW, add, label, mul, norm, panel, poly, sub
import importlib.util

spec = importlib.util.spec_from_file_location("plate_courses", HERE.parent / "plate-courses.py")
courses = importlib.util.module_from_spec(spec)
spec.loader.exec_module(courses)

NATIVE = courses.data
OPERATING = courses.operating
BASE = "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/"
HALL = "docs/engineering/hardening-appliance-hallway/conjoined-regarding.md"
ARCH = courses.ARCH
OLDER = courses.ATLAS + "third/ninth-perch-seam-and-table.md"
D_LEDGER = courses.WORKING + "seventeenth-d-frozen-ledger.json"
TERMS = courses.WORKING + "seventeenth-c-quarter.mjs"
REGISTER = {
    "commission": BASE + "251da0f86129495daef7e661ea41c7f11afb6b75/" + courses.HALL + "addenda/cr121-bill-twentieth-atlas-conjoint-coiling-plates.md",
    "3_6_9": BASE + "69f2270f3bd7c91bfb50cbdb3ef726750e88a5c3/docs/correspondencing/three-six-nine-at-rest-cupping-appointmenting-2026-12-14.md",
    "accounts": BASE + "fef822e52e9b10e55cb9c60b9d77de2b6273b151/" + HALL + "#L2549-L2564",
    "squares": BASE + "06e36b2fd34ddca9ca8b64d4deed14d84e9be827/" + HALL + "#L2353-L2358",
    "reservations": BASE + "5d7962620f51a98b9c8957cc60a0fc7f208a5644/" + HALL + "#L2261-L2267",
    "folded": BASE + "9f7811675ca82897efff844807c83f1d58a874d1/" + HALL + "#L2433-L2447",
    "seated_ray": BASE + "39cad312fc58416c5184085fae7fb6eeea3c32e3/"+HALL+"#L2645-L2665",
    "three_thirteens_return": BASE + "2b1dbcebf7e17bb3739d80602707615b27b514cf/" + courses.HALL + "bill-cr085/README.md",
    "ninth_historical": BASE + "e8a74e8e9149d04d3e90a0b3ab2ef94102abcf1a/" + OLDER,
    "ninth_native": ARCH + "ninth_perch.ex#L82-L154",
    "ray_formal": courses.WORKING + "engineering-storybooking/follow-the-material/steering/impression.mjs#L147",
    "cob_table": D_LEDGER + "#L1080-L1102",
    "table_halves_native": courses.HALL + "gobbs-cr072/README.md#signed-section-replay",
    "framing": courses.OPERATING,
    "seventh": D_LEDGER,
    "coil_cage": courses.HALL + "bill-cr119/adverse.json",
}
FORMAL_RAY = "THIS ONE RAY FOR THIS ONE CONSTITUTIONING HUMAN'S REGARDING FROM HERE"


def dot(a, b):
    return sum(x*y for x,y in zip(a,b))


def cross(a, b):
    return [a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0]]


def unit(a):
    return mul(a,1/norm(a))


def average(points):
    return [sum(p[k] for p in points)/len(points) for k in range(3)]


def edge_lengths(points):
    return [norm(sub(b,a)) for a,b in zip(points,points[1:]+points[:1])]


def finite_occurrence():
    path = f"./{TERMS}"
    command = f"import {{composeSeventeenthCQuarter}} from '{path}';const q=composeSeventeenthCQuarter();console.log(JSON.stringify({{arcs:q.arcs,squares:q.squares}}));"
    return json.loads(subprocess.check_output(
        ["node","--disable-warning=MODULE_TYPELESS_PACKAGE_JSON","--input-type=module","-e",command],
        cwd=atlas.ROOT,
    ))


def witness():
    ledger = atlas.native(D_LEDGER)
    inherited = finite_occurrence()
    previous = atlas.load(HERE.parent / "adverse.json")
    control = courses.coil_controls()
    prior = previous["coil_preview_only"]
    assert control["terminal"] == prior["terminal"]
    assert control["intersectionsOfFullSourceWithPreviewPlane"] == []
    assert abs(control["lastChordLineParameter"]-prior["lastChordLineParameter"]) < 1.0e-12
    stock = OPERATING["route"]["gates"][1]
    stock_uv = [[dot(sub(p,stock["origin"]),axis) for axis in (stock["width"], stock["up"])] for p in stock["stockVertices"]]
    stock_margin = [limit/2-max(abs(p[i]) for p in stock_uv) for i,limit in enumerate(stock["dimensions"])]
    assert min(stock_margin) > 0 and abs(min(stock_margin)-stock["margin"]) < 1.0e-9
    borrowed_fit_shift = 0.10
    offset_control = stock["dimensions"][0]/2-max(abs(u+borrowed_fit_shift) for u,_ in stock_uv)
    assert offset_control < 0
    axle = OPERATING["datum"]["axleFoot"]
    radial = [[p[0]-axle[0],0,p[2]-axle[2]] for p in courses.coil]
    winding = math.degrees(sum(math.atan2(cross(a,b)[1],dot(a,b)) for a,b in zip(radial,radial[1:])))
    placed_length = sum(norm(sub(b,a)) for a,b in zip(courses.coil,courses.coil[1:]))
    assert abs(winding+540) < 1.0e-9 and len(radial) == 145
    former = OPERATING["assembly"]["ribbon"][-1]
    next_section = OPERATING["route"]["ribbon"][0]
    prepared_seam_errors = {
        key: norm(sub(former[key],next_section[key])) for key in ("point","normal","width","up")
    }
    prepared_seam_errors["ordered_vertices"] = max(
        norm(sub(a,b)) for a,b in zip(former["vertices"],next_section["vertices"],strict=True)
    )
    assert max(prepared_seam_errors.values()) < 1.0e-10
    tail = control["terminal"]
    projected_direction = unit(sub(tail,courses.coil[-2]))
    candidate_normal = stock["axis"]
    residual = sub(stock["origin"],tail)
    insertion_angles = math.degrees(math.acos(max(-1,min(1,dot(projected_direction,candidate_normal)))))
    letter = NATIVE["leading"]["native"]["from"]
    local_face = NATIVE["leading"]["native"]["faces"][0]
    assert abs(dot(sub(local_face[0],letter["origin"]),letter["basis"][0])) < 1.0e-9
    assert all(abs(norm(sub(local_face[(i+1)%4],p))-1) < 1.0e-9 for i,p in enumerate(local_face))
    # A and B are two proper representations of the identical native point.
    chart = NATIVE["shell"]["chart"]
    def unsign(p):
        return add(chart["native"],[dot(axis,sub(p,chart["table"])) for axis in chart["basis"]])
    reverse = max(norm(sub(unsign(courses.signed_b(p)),p)) for p in (*courses.coil,*stock["aperture"],*local_face))
    assert reverse < 1.0e-12

    cob = ledger["hereSquare"]["cob"]
    ground = OPERATING["datum"]["worldZero"]
    top = NATIVE["table"]["finished_table"]
    scene_cob = courses.scene["cob"]
    sphere = next(s for s in scene_cob["shapes"] if s["kind"] == "globe")
    upper = NATIVE["perch"]["optics"]["upper_inherited"]
    lower_authority = courses.gauge_witness["optics"]["outbearing"]["lowerUpOut"]
    lower = {"from":lower_authority["from"],"toward":lower_authority["toward"]}
    frame = OPERATING["assembly"]["frames"][0]
    follows = OPERATING["assembly"]["frames"][1]
    square = frame["face"]
    # Reuse the existing finite section tessellation [0,1,2] and [0,2,3].
    triangles = [[square[i] for i in ids] for ids in ((0,1,2),(0,2,3))]
    assert all(abs(x-4) < 1.0e-10 for x in edge_lengths(square))
    basis_results = {}
    for name,ray in [("down",upper),("up",lower)]:
        normal = unit(sub(ray["toward"],ray["from"]))
        viewing_u = [1,0,0]
        viewing_v = cross(normal,viewing_u)
        assert abs(norm(viewing_v)-1)<1.0e-12
        plane_coords = [[dot(sub(p,ray["from"]),axis) for axis in (viewing_u,viewing_v,normal)] for p in square]
        widths = edge_lengths([[*uvw[:2],0] for uvw in plane_coords])
        local_inverse = [add(ray["from"],add(add(mul(viewing_u,u),mul(viewing_v,v)),mul(normal,w))) for u,v,w in plane_coords]
        err = max(norm(sub(a,b)) for a,b in zip(square,local_inverse))
        basis_results[name] = {"ray":ray,"from":ray["from"],"u":viewing_u,"v":viewing_v,"depth_axis":normal,
                               "corners_uvw":plane_coords,"apparent_side_lengths":widths,
                               "projected_area":widths[0]*widths[1],"inverse_with_depth":err}
        assert err<1.0e-12 and abs(widths[1]-4/math.sqrt(2))<1.0e-12

    half = next(row["seven"] for row in ledger["poses"] if row["id"]=="pair")
    mixed = edge_lengths(half["corners"])
    rigid = edge_lengths(half["rigid"])
    assert abs(mixed[0]-4/math.sqrt(2))<1.0e-12 and abs(rigid[0]-4)<1.0e-12
    samples = inherited["arcs"]
    result = {
        "native_baseline":atlas.REVISION, "operative_predecessor":"b7e6923ac57098aa54a0af341589f026c61d6b08",
        "sources": REGISTER,
        "counts": [[i,13*i,3*i,16*i] for i in range(1,4)],
        "appointments": {
            "SIXTEEN":"Lawful quadrangling-menting, corresponding HERE and OVER ACROSS Cushions, centered perpendicular Needle reappointed at the same locality per Discrete TURN.",
            "scope":"16, 32 and 48 are cumulative accounts. No source supplies a conversion to extent, coil count, phase or angular scaling.",
            "date":"December 15 printed CR-085 and December 14 signed THREE–SIX–NINE are recovered. No independent morning transcript found.",
            "UPSTANDING":samples["groundwardOpening"],"MEDIUM":samples["towardHere"],"LITTLE":samples["overAcross"]
        },
        "loci": {
            "actual_ninth":NATIVE["perch"]["origin"],"ninth_trial_ray":upper,
            "constituting_human_ray": {"formal":FORMAL_RAY,**NATIVE["optics"]["eye"]},
            "independent_light":NATIVE["optics"]["light"],
            "bridge_image":ledger["registeredTable"],"structural_table":NATIVE["table"]["structural_table"],
            "finished_table":top,"ground_plane_y":ground[1],"cob_table_prepared":cob,
            "native_scene_cob_envelope":sphere,
            "finite_scene_cob_from_ground":sphere["center"][1]-sphere["radius"]-ground[1],
            "table_reference_point_from_ground":cob["standing"][1]-ground[1],
            "table_prepared_finite_shell":None,
        },
        "hundredths": {
            "local_up_transverse_observation":cob["relative"][1],
            "local_out_displacement_observed":cob["relative"][0],
            "local_out_unit_for_conditional_test": [1,0,0],
            "local_out_hundredth_hypothetical_endpoint":add(cob["imageFrom"],[.01,0,0]),
            "native_here_and_over_across": [.01,.01],
            "cr_080_tip_and_traversaling_arc": [.01,.01],
            "max_total_translation_if_applied_together":.02,
            "orthogonal_translation_norm":norm([.01,.01,0]),
            "best_possible_remaining_mouth_plane_separation_bound":abs(control["signedMouthNormalSeparation"])-.02,
        },
        "views":basis_results,
        "frames":{"initial":frame,"successor":follows,"triangles":triangles,
                  "translation":sub(follows["origin"],frame["origin"]),
                  "quarter":OPERATING["assembly"]["transitions"][0]["angle"],
                  "native_side_lengths":edge_lengths(square),
                  "half_phase": {"fraction":half["fraction"],"ordered_side_lengths":mixed,
                                 "rigid_control_side_lengths":rigid, "corners":half["corners"],"rigid":half["rigid"]}},
        "joining":{
            "coil_and_preview":control,"finite_stock_uv":stock_uv,"held_prepared_stock_margins":stock_margin,
            "receiver_minus_terminal_world_A":residual,
            "prepared_stock_offset_control": {"u_shift": borrowed_fit_shift, "remaining_u_margin": offset_control},
            "prepared_section_48_to_route_section_0": {"from":former["id"], "toward":next_section["id"], "errors":prepared_seam_errors},
            "signed_native_winding_about_positive_Y_degrees": winding,
            "native_sample_count":len(radial), "placed_polyline_extent":placed_length,
            "local_analytic_extent":NATIVE["native_arc"]["length"],
            "receiving_minus_terminal_in_proper_B":sub(courses.signed_b(stock["origin"]),courses.signed_b(tail)),
            "last_chord_vs_preview_axis_degrees":insertion_angles,
            "same_corners_chart_inverse":reverse,"free_rigid_transform_parameters_without_mount":6,
            "remaining_roll_after_center_and_oriented_normal":1,
            "world_entrance_mount":None,"loaded_support":None,"lawful_coil_deformation":None,
        },
    }
    return result, ledger, inherited


def local_view(p,read):
    # Express the same point in the appointed ray's longitudinal projection.
    return [dot(sub(p,read["from"]),axis) for axis in (read["u"],read["v"],read["depth_axis"])]


def make_plates(w, strong, exact):
    s = courses.scene_paths
    poses = w["views"]
    frame = w["frames"]
    mount = w["joining"]
    centers = w["loci"]
    cob = centers["cob_table_prepared"]
    first_square = frame["initial"]["face"]
    opening = NATIVE["perch"]["optics"]["upper_inherited"]
    triangle_lines = [poly(t,TEAL,1,fill=True) for t in frame["triangles"]]
    formal = centers["constituting_human_ray"]
    horizontal_eye = [formal["origin"],add(formal["origin"],mul(formal["direction"],1.3))]
    light = centers["independent_light"]
    independent_light = [light["origin"],add(light["origin"],mul(light["direction"],1.3))]
    optical_stock = s(["working-seam","ninth-perch","seat","table","gallery-floor","projectioning-crossing"])
    existing_stock = optical_stock + [poly(courses.coil,TEAL,1.8),poly([opening["from"],opening["toward"]],ROSE,2)]
    existing_stock += [poly(horizontal_eye,TEAL,2.4),poly(independent_light,AMBER,2.4),poly([cob["standing"]],AMBER,3)]
    u,med,little = [exact["arcs"][k] for k in ("groundwardOpening","towardHere","overAcross")]
    from_k = cob["imageFrom"]
    office_u = [from_k,add(from_k,[0,.01,0])]
    office_o = [from_k,add(from_k,[.01,0,0])]
    rays = [poly([d["ray"]["from"],d["ray"]["toward"]],AMBER,2) for d in poses.values()]
    source_frame = [poly(first_square,TEAL,2,fill=True),*triangle_lines,
                    poly(frame["successor"]["face"],AMBER,2,fill=True)]
    look = []
    for key,title in (("down","DOWN UNDER · inherited upper −45°"),("up","UP OVER · inherited lower +45°")):
        view = poses[key]
        focus = source_frame + [poly([from_k,cob["standing"]],AMBER,2),
                                poly(NATIVE["stringing_sections"]["table-bore"][0],TEAL,1.4),
                                poly(horizontal_eye,TEAL,1.4),poly(independent_light,AMBER,1.4)]
        lines = [{**p,"points":[local_view(q,view) for q in p["points"]]} for p in focus]
        look.append(panel(title,lines,"front",
            [label(local_view(first_square[0],view),"same FOUR face"),label(local_view(cob["standing"],view),"COB study")],
            scale="projection",axes="U = +X RIGHT · V = DEPTH AXIS × U UP · ORTHOGRAPHIC"))
    half = frame["half_phase"]
    lead = NATIVE["leading"]["native"]
    face = lead["faces"][0]
    forward = lead["from"]
    local_normal = poly([forward["origin"],add(forward["origin"],mul(forward["basis"][0],.35))],AMBER,2)
    mouth = mount["coil_and_preview"]["previewMouth"]
    exit_rim = mount["coil_and_preview"]["previewExit"]
    terminal = mount["coil_and_preview"]["terminal"]
    endpoint = mount["coil_and_preview"]
    near = [poly(mouth["aperture"],AMBER,2,fill=True),poly(exit_rim["aperture"],AMBER,1,fill=True),
            poly(mouth["stockVertices"],TEAL,2,fill=True),poly([mouth["origin"],exit_rim["origin"]],AMBER,1.7)]
    actual = [poly(courses.coil,TEAL,2),poly([terminal],ROSE,2.4),poly(mouth["aperture"],AMBER,1.5,fill=True)]
    actual += [poly(t["points"],t["color"],.75,fill=t["fill"]) for t in triangle_lines]
    return [
        courses.plate("C01-S1","NINTH and the conjoint coiling reference","One World A registration · detached inset only for the unmounted letter face",
          [panel("NINTH, bodily Ray, independent Light and COIL",existing_stock,"axon",[
              label(centers["actual_ninth"],"native NINTH"),label(opening["from"],"retained upper trial",ROSE),
              label(formal["origin"],"Eye"),label(light["origin"],"Light"),
              label(cob["standing"],"Table COB"),
              label(terminal,"coil /144",YELLOW)
          ]),
          panel("THREE / SIX / NINE · historical branches",[
              poly(u["samples"],AMBER,2),poly(med["points"],AMBER,2),poly(little["points"],AMBER,2),
              *source_frame
          ],"side",[
              label(u["from"],"13 + 3 = 16"),label(med["chart"]["tail"],"26 + 6 = 32"),
              label(little["chart"]["tail"],"39 + 9 = 48")
          ]),
          panel("UP BY .01 / OUT BY .01 · independent axes",[
              poly(office_u,TEAL,3),poly(office_o,AMBER,3),poly([from_k],TEAL,1)
          ],"front",[
              label(office_u[1],"UP · observed +.01Y"),label(office_o[1],"OUT · test +.01X",YELLOW)
          ], magnification=5700),
          panel("CIVIC Cage face · independent local chart",[
              poly(face,TEAL,2,fill=True),local_normal
          ],"axon",[label(forward["origin"],"entrance 0 · world mount missing",YELLOW)])],
          "16, 32 and 48 are cumulative accounts. Related SIXTEEN appoints the centered Needle and both Cushions. A numeric account sets no coil interval. "
          "The bodily Ray stays at the Eye; the upper NINTH trial remains a distinct negative.",
          "Native NinthPerch and operating-witness /144; CR-085 branches and CR-077 lawful quadrangling-menting; D-ledger Table comparison.",
          [REGISTER["ninth_native"],REGISTER["ray_formal"],REGISTER["accounts"],REGISTER["squares"]]),
        courses.plate("C01-S2","DOWN UNDER and UP OVER","Same ordered FOUR source and Table comparison · signed ray sections at equal scale",
          look+[
              panel("Ground and raised COB · distinct measured offices",
                    s(["table","cob","gallery-floor"])+[poly([cob["standFrom"],cob["standing"]],AMBER,2),
                         poly([centers["structural_table"],centers["finished_table"]],TEAL,2)],
                    "side",[label(cob["standing"],"Table COB comparison"),
                            label(centers["native_scene_cob_envelope"]["center"],"native bounded COB")]),
              panel("Half phase · interpolated and rigid controls",[
                   poly(half["corners"],AMBER,2.4,fill=True),poly(half["rigid"],TEAL,1.5,fill=True)
              ],"comparison_face",[label(half["corners"][0],"interpolation 2.828"),label(half["rigid"][2],"rigid FOUR")])],
          "FOUR appears 4 × 2.828427 in both signed 45° views; the native square stays 4 × 4. The separately authored HALF-phase interpolation "
          "shortens one 3-D side to 2.828427 while its rigid control stays FOUR. The native COB envelope clears Ground by 5.94.",
          "Historical NINTH ±45° sightings, Seventeenth D separate Table (1.01 above stock) and phase ledger. Optical hits and material support stay distinct.",
          [REGISTER["ninth_historical"],REGISTER["seventh"],REGISTER["ninth_native"]]),
        courses.plate("C01-S3","Coiling-to-Cage constraint and residual","Same World A comparison · native local face remains separate",
          [panel("Full coil vs detached portal · signed gap",actual,"axon",[
              label(terminal,"native terminal /144",YELLOW),label(mouth["origin"],"detached mouth",ROSE)
          ]),
          panel("Admitted prepared section at detached aperture",near,"axon",[
              label(mouth["aperture"][3],".30 × .30 mouth"),label(mouth["stockVertices"][0],"prepared stock")
          ]),
          panel("Native civic face and signed orientation",[
              poly(face,TEAL,2,fill=True),local_normal,
              poly([face[0],face[2]],AMBER,1)
          ],"axon",[label(forward["origin"],"PENDING World binding",YELLOW)]),
          panel("Independent local .01 directions · separate roles",[
              poly(office_u,TEAL,3),poly(office_o,AMBER,3)
          ],"front",[label(office_u[1],"UP .01"),label(office_o[1],"OUT .01 test")])],
          "Prepared portal stock clears by .090000; +.10 sideways fails by .010000. The native coil misses even the mouth plane. "
          "Terminal-to-center residual (+2.775128,+1.995552,+.052957). Center + oriented normal would still leave roll.",
          "The separate prepared ribbon /48 joins route section 0 exactly. That shared section, the local first-letter face and full /144 have separate custody.",
          [REGISTER["framing"],REGISTER["coil_cage"],REGISTER["reservations"],REGISTER["folded"]]),
    ]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--only",nargs="+",choices=("C01-S1","C01-S2","C01-S3"))
    opts=parser.parse_args()
    result, ledger, source = witness()
    atlas.CAMERAS["comparison_face"] = ((1/math.sqrt(2),0,1/math.sqrt(2)),(0,1,0))
    atlas.VIEWS["comparison_face"] = "FACE VIEW · (X+Z)/√2 RIGHT · +Y UP · LOOK +X/−Z"
    default_dimensions = atlas.dimensions
    atlas.dimensions = lambda drawing, rect: drawing.get("magnification") or default_dimensions(drawing, rect)
    (HERE/"witness.json").write_text(json.dumps(result,indent=2,ensure_ascii=False)+"\n")
    for item in make_plates(result,ledger,source):
        ident=item["id"]
        if opts.only and ident not in opts.only:
            continue
        data=atlas.svg(item).replace("CR-119  /","CR-121  /")
        file=HERE/(ident+".svg")
        file.write_text(data)
        subprocess.run(["inkscape",str(file),"--export-width=1500",
                        "--export-filename="+str(file.with_suffix(".png"))],check=True,
                       stdout=subprocess.DEVNULL,stderr=subprocess.PIPE)
    print("Verified native constraints and rendered requested C01 supplements.")


if __name__=="__main__":
    main()
