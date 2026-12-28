"""Reproduce Bill XXVI's signed Drawbridge delta from exact filed sources."""
import argparse
import json
import math
from pathlib import Path
import re
import runpy
import subprocess

BASE = "80753bf04ed5bff7a439283ac7855b1e4c8c276e"
BUILD = "0f060a2fe4777e528f7a036c986ec5180991afe2"
PRINT = "74b749aec5edd5c29ea6d63c05949a4472a90f4c"
ATLAS = "docs/architecture/inspectioning/machine-atlas/cr290/general-geometry"
BOARD = "cf19795190317fcc8b75fc4611a82f0bd4adac9d"
GEOMETRY = "docs/architecture/inspectioning/one-working-machine"
WORLD = "docs/architecture/inspectioning/machine-atlas/source-world.json"
C_SOURCE = "priv/grounding/twentieth/twentieth-c-relationings.json"
EPS = 1e-9
NATIVE_AXES = ((1,0,0),(0,1,0),(0,0,1))
PRIOR = runpy.run_path(str(Path(__file__).with_name("cr293-roundabout-detents.py")))
add, sub, mul, dot, chart, signed, turn, unit = (
    PRIOR[name] for name in ("add","sub","mul","dot","chart","signed","turn","unit")
)


def source(commit, path):
    return subprocess.check_output(["git","show",f"{commit}:{path}"], cwd=Path(__file__).parent, text=True)


def filed(commit, path):
    return json.loads(source(commit,path))


def wrap(angle):
    return (angle+180) % 360 - 180


def path_distances(points):
    return {
        "developed":sum(math.dist(a,b) for a,b in zip(points,points[1:])),
        "chord":math.dist(points[0],points[-1]),
        "A_Z_projection": points[-1][2]-points[0][2],
        "A_X_projection": points[-1][0]-points[0][0],
    }


def step_and_stations(prior, operating, deformation):
    detents = prior["detent_letter_station_rooming_register"]
    stations = detents["stations_24_28"]
    survey = prior["camera_courses"]
    rail = operating["assembly"]["coil"]
    bounds = (1.17,1.32)
    original = (3.18,1.04,-3.02)  # Filed Station 24 section
    exit_point = operating["route"]["valve"]
    offset = .13
    before = add(original,(offset,0,0))
    after = turn(before,original,(0,0,1),math.pi/2)
    assert abs(after[1]-bounds[0]) < EPS
    assert math.dist(before,turn(after,original,(0,0,1),-math.pi/2)) < EPS
    expected = lambda t: .20*t*(1-t)
    assert all(math.isclose(expected(j/4), h, abs_tol=EPS) for j,h in enumerate(deformation))
    assert [s["trial_up"] for s in stations] == deformation
    assert all(math.isclose(rail[s["coil_sample"]][1]-rail[48][1],s["helical_up"],abs_tol=EPS)
               for s in stations)
    midpoints = []
    for j in range(4):
        t = (j+.5)/4
        chord = (deformation[j]+deformation[j+1])/2
        midpoints.append({"t":t,"quadratic":expected(t),"linear_between_filed_nodes":chord,
                          "difference":expected(t)-chord,"native_drawbridge_sample":None})
    helical = []
    for i in range(48,35,-1):
        t = (48-i)/12
        measured = rail[i][1]-rail[48][1]
        helical.append({"coil_index":i,"t":t,"helical_point":signed(rail[i]),
                        "helical_delta":measured,"quadratic_detached":expected(t),
                        "difference_on_relative_Y_only":expected(t)-measured,
                        "same_bridge_sample":None})
    bearings = []
    for i,row in enumerate(stations):
        pipe_degrees = -90+11.25*i
        measures = []
        for room in survey:
            for reverse in (False,True):
                angle = wrap(room["survey_degrees"]+(180 if reverse else 0))
                measures.append({"room":room["room"],"reversed":reverse,"bearing":angle,
                                 "residual":wrap(angle-pipe_degrees)})
        nearest = min(measures,key=lambda q:abs(q["residual"]))
        bearings.append({"station":row["station"],"pipe_degrees":pipe_degrees,
                         "closest_surveyed_line":nearest,"all_differences":measures,
                         "applied_detent":None})
    assert bearings[1]["closest_surveyed_line"]["room"] == "ROOMING/04"
    assert math.isclose(bearings[2]["closest_surveyed_line"]["residual"],9.97119229084849,abs_tol=EPS)
    assert math.isclose(bearings[3]["closest_surveyed_line"]["residual"],-1.27880770915151,abs_tol=EPS)
    # The 1.04→1.17 trial shares the Station 24 plan coordinates. Reuse that
    # detached plane to compare proposed heights and keep the modeled mark independent.
    prepared = (3,.52,-2.5)
    proposals = []
    for value in (1.169,1.17,1.23,1.245,1.275,1.32,1.321):
        admits = bounds[0] <= value <= bounds[1]
        point = (original[0],value,original[2])
        diff = sub(point,prepared)
        if admits:
            assert math.dist(sub(point,diff),prepared) < EPS
        proposals.append({"requested_ordinate":value,"prepared_scope":"Station 24 plan only",
                          "in_range":admits,"retained_COB":signed(prepared),"actual_COB_mark":None,
                          "comparison_point":signed(point) if admits else None,
                          "difference_A_if_admitted":diff if admits else None,
                          "difference_B_if_admitted":chart(diff) if admits else None,
                          "signed_inverse_A_if_admitted":mul(diff,-1) if admits else None,
                          "signed_inverse_B_if_admitted":chart(mul(diff,-1)) if admits else None,
                          "consequential_step":None})
    return {
        "appointment":{"lower":1.17,"lower_wording":None,"sixth":1.23,"collar_midpoint":1.275,
                       "seventh":1.32,"directed_ordinate_difference":.09},
        "source_stations":stations,"corrected_surveyed_bearings":bearings,
        "quadratic_midpoint_trials":midpoints,"helical_native_interleaved_samples":helical,
        "interior_filed_departures_sum":sum(deformation[1:-1]),
        "difference_region_minus_helix":.025,"parts":[.02,.04,.045,.045],
        "Table_reference":{"finished_center":(6,3.02,-2),"native_radii_or_diameter_comparisons":
                           ((1,2,.02),(1.5,3,.03),(2,4,.04)),"common_excursioning_receipt":None},
        "wall_hinge":prior["wall_floor_comparison"]["folds"],
        "wall_sweep_interference":prior["wall_floor_comparison"]["four_fold_stock_control"],
        "local_13_trial":{"pivot":signed(original),"exit":signed(exit_point),
                          "before":signed(before),"after":signed(after),
                          "A_axis":(0,0,1),"B_axis":(0,1,0),"degrees":90,
                          "exit_after":signed(add(exit_point,(0,.13,0))),"mounted_hinge":None},
        "bounded_prospective_mark_trials":proposals,
    }


def halves(c_source, world, prior):
    here = (3,1,-3)
    joint = (3,1,-3.5)
    end = (3.5,1,-3.5)
    assert world["fixed"]["zero_one"][-1] == list(here)
    ordered = (here,joint,end)
    sections = c_source["seam"]["halfSections"]
    first, second = [row["path"] for row in sections[:2]]
    assert first[-1] == second[0]
    assert all(math.isclose(path_distances(p)["developed"],.5,abs_tol=EPS) for p in (first,second))
    route = first + second[1:]
    assert abs(path_distances(route)["developed"]-1) < EPS
    reverse = list(reversed(route))
    assert abs(path_distances(reverse)["developed"]-1) < EPS
    assert math.dist(reverse[-1],first[0]) < EPS
    crossings = []
    for stock in ("cb:monitor","cb:glass"):
        bounds = world["stock"][stock]["bounds"]
        for face, bound in zip(("HERE","THERE"),bounds):
            z = bound[2]
            for j,(a,b) in enumerate(zip(route,route[1:])):
                if (a[2]-z)*(b[2]-z) > 0 or a[2] == b[2]:
                    continue
                hit = plane_hit(a,b,z,bounds)
                if hit["inside_finite_face"]:
                    crossings.append({"stock":stock,"face":face,"from_sample":j,"to_sample":j+1,
                                      "retained_cut":hit})
    crossings.sort(key=lambda hit: (hit["from_sample"],hit["retained_cut"]["parameter"]))
    valve = prior["valve_collar"]
    return {
        "native_commissioned_HALF_chain":{"source":"Computatorium.joining_lines/0 · half-here, half-across",
            "original_HERE":signed(here),"shared_joint":signed(joint),"resulting_prepared_ONE":{
                "path":list(map(signed,ordered)), "metrics":path_distances(ordered),
                "return":list(map(signed,reversed(ordered)))},
            "duplicate_first_HALF_trial":{"point":signed(add(joint,sub(joint,here))),
                "endpoint_miss":math.dist(add(joint,sub(joint,here)),end)}},
        "native_curved_HALF_comparison":{"source":C_SOURCE+"#/seam/halfSections/0–1",
            "first":{"points":list(map(signed,first)),"metric":path_distances(first)},
            "entering":{"points":list(map(signed,second)),"metric":path_distances(second)},
            "shared_exact_point":signed(first[-1]),"prepared_developed_ONE":path_distances(route),
            "inverse":list(map(signed,reverse)),"curved_vs_groundward_joint_distance":math.dist(first[-1],joint),
            "stock_face_crossings":crossings,
            "begins_inside_opaque_monitor":all(lo <= x <= hi
                for x,lo,hi in zip(route[0],*world["stock"]["cb:monitor"]["bounds"]))},
        "preserved_original_Sailcloth":valve["transported_plane_rows"][0]["original_purchases"],
        "retained_finite_Sailcloth_gap":valve["transported_plane_rows"][0]["nearest_finite_gap"],
        "hypothetical_straight_reach_with_both_halves_shortfall":
            valve["transported_plane_rows"][0]["nearest_finite_gap"] - (.28+.5+.5),
        "first_supported_current_Road_receipt":None,
        "requires":["same owner and Holding","same authored mark and occurrence","Road/TERM/TURN and source interval",
                    "coincident ordered finite joint","supported receiving face and tangent","exact inverse and separate election"],
    }


def plane_hit(start,end,z,bounds):
    delta = sub(end,start)
    parameter = (z-start[2])/delta[2]
    hit = add(start,mul(delta,parameter))
    lower,upper = bounds
    uv = [(x-lo)/(hi-lo) for x,lo,hi in zip(hit[:2],lower[:2],upper[:2])]
    signed_vector = unit(delta)
    back = add(end,mul(sub(start,end),1-parameter))
    assert math.dist(hit,back) < EPS
    return {"point":signed(hit),"parameter":parameter,"inverse_parameter":1-parameter,
            "present_within_ray_segment":0 < parameter <=1,"UV":uv,
            "inside_finite_face":all(0<u<1 for u in uv),"direction_A":signed_vector,
            "direction_B":chart(signed_vector),"normal_A":(0,0,1),"normal_B":(0,1,0)}


def glass_slices(c_source,world):
    glass = world["stock"]["cb:glass"]["bounds"]
    monitor = world["stock"]["cb:monitor"]["bounds"]
    slices = []
    for j,row in enumerate(c_source["bellows"]):
        start,end = row["sight"]
        assert math.dist(end,row["reference"]) < EPS
        local_origin = row["reference"]
        corners = row["section"][:4]
        axes = row["basis"]
        assert math.isclose(math.dist(corners[0],corners[1]),.62,abs_tol=EPS)
        assert abs(dot(sub(end,corners[0]),axes[2])) < EPS
        near,far = (plane_hit(start,end,z[2],glass) for z in glass)
        monitor_hit = plane_hit(start,end,monitor[0][2],monitor)
        if row["nativeOcclusion"]:
            assert math.dist(monitor_hit["point"]["A"],row["nativeOcclusion"]) < EPS
        restored = []
        for point in corners:
            offsets = [dot(sub(point,local_origin),axis) for axis in axes]
            reconstructed = add(local_origin, tuple(sum(axis[k]*v for axis,v in zip(axes,offsets)) for k in range(3)))
            restored.append(reconstructed)
            assert math.dist(point,reconstructed) < EPS
        slices.append({"source":C_SOURCE+f"#/bellows/{j}","angle":row["angle"],
                       "basis_A":axes,"basis_B":list(map(chart,axes)),
                       "named_section_center":signed(local_origin),"section_corners":list(map(signed,corners)),
                       "eye":signed(start),"monitor_opening":list(map(signed,row["opening"][:4])),
                       "native_opening_fit":row["rayFits"],"source_monitor_obstruction":row["nativeOcclusion"],
                       "Glass_HERE":near,"Glass_THERE":far,"Monitor_HERE":monitor_hit,
                       "actual_elevation_registration":None,"return_section_A":restored})
    start,end = c_source["bellows"][-1]["sight"]
    changed = add(end,(0,.09,0))
    yt = {
        "office":"FOURTH YT · directed PRETEND ordinate comparison",
        "scope":"36-degree filed section held; shift detached target along its own UP",
        "original_target":signed(end),"preview_target":signed(changed),
        "return_target":signed(sub(changed,(0,.09,0))),
        "glazing_near_after":plane_hit(start,changed,glass[0][2],glass),
        "glazing_far_after":plane_hit(start,changed,glass[1][2],glass),
        "actual_elevation_nil":None,"same_occurrence_Bellows_binding":None,
    }
    compare = prior_incidence()
    return {"prepared_slices":slices,"fourth_YT_before_after":yt,
            "three_actual_offices": [
                {"name":"Near Approach","missing":"same owner actual Near approach and finite aperture incidence","actual":None},
                {"name":"original Down Under","missing":"same owner origin-to-face elevation and incidence","actual":None},
                {"name":"Down Under Upstanding","missing":"mounted Upstanding receiver and measured incidence","actual":None}],
            "pair_24_36_aperture_angles": [24,36],
            "retained_Gauge_assembly_slice_ids": ["snail:coil/27","snail:coil/28"],
            "legacy_24_36_localities_remain_separate_from_elevation_binding":True,
            "glass_stock":glass[1][2]-glass[0][2],
            "original_Glass_incidence":compare,
            "original_010":.01,"two_Half_extents_of_010":[.005,.005],
            "appointed_009_groundward_origin":None,"elevation_binding":None}


def prior_incidence():
    old = filed(BASE,f"{ATLAS}/cr293-inaugural-holding.json")["glass_and_groundward"]
    return {
        "far_Glass_incidence_in_A_Y":old["glass_incidence_from_center_A_Y"],
        "far_Glass_incidence_in_B_Z":old["glass_incidence_from_center_B_Z"],
    }


def table_stock(prior,world):
    low,high = world["stock"]["cb:table"]["bounds"]
    center = ((low[0]+high[0])/2,(low[2]+high[2])/2)
    radius = (high[0]-low[0])/2
    apothem = radius*math.cos(math.pi/16)
    producer = source(BUILD,"lib/public_situation_machine_turn_zero/architecture/volumetric_standing.ex")
    bore = float(re.search(r"@bore_radius\s+(\d+\.\d+)",producer)[1])
    rows = []
    for room in prior["camera_courses"]:
        targets = []
        for pocket in room["pockets"]:
            origin = pocket["table_camera"]["center"]["origin"]["A"]
            samples = [pocket["center"],*pocket["footprint"]]
            for j, sample in enumerate(samples):
                direction = sub(sample["A"],origin)
                near,far = sorted((y-origin[1])/direction[1] for y in (low[1],high[1]))
                assert 0 < near < far < 1
                plan = (direction[0],direction[2])
                start = (origin[0]-center[0],origin[2]-center[1])
                closest = min(far,max(near,-dot(plan,start)/dot(plan,plan)))
                radial = lambda t: math.hypot(*add(start,mul(plan,t)))
                r_min,r_max = radial(closest),max(radial(near),radial(far))
                if r_max < apothem and r_min > bore:
                    status = "inside solid annulus throughout Table slab"
                elif r_min > radius or r_max < bore:
                    status = "clear of stock"
                else:
                    status = "further finite rim or bore interval needed"
                targets.append({"pocket":pocket["source"],"sample":j,"radial_bounds":(r_min,r_max),
                                "entry":signed(add(origin,mul(direction,near))),
                                "departure":signed(add(origin,mul(direction,far))),
                                "parameter_interval":(near,far),"inverse":(1-far,1-near),
                                "standing":status})
        rows.append({"room":room["room"],"targets":targets})
    assert sum(t["standing"].startswith("inside") for row in rows for t in row["targets"]) == 20
    assert sum(t["standing"].startswith("clear") for row in rows for t in row["targets"]) == 60
    return {"native_slab":(low[1],high[1]),"radius":radius,"apothem":apothem,"bore":bore,
            "native_live_occlusion_integration":None,
            "scope":"80 exact finite center and corner rays; no continuous area inference",
            "stock_rooms_with_both_centers_and_all_corners": ["ROOMING/01","ROOMING/08"],"rooms":rows}


def main():
    appointment = source(PRINT,"docs/correspondencing/cr293-drawbridge-oag-new-step-bellows-all-eight-2026-12-28.md")
    board = source(BOARD,"docs/correspondencing/medium-correspondencing-board.md")
    assert "1.23 stands THROUGH the SIXTH" in board and "1.32 stands THROUGHBY the SEVENTH" in board
    assert "remaining .025 is half the crest" in appointment
    c_source = filed(BUILD,C_SOURCE)
    world = filed(BUILD,WORLD)
    operating = filed(BUILD,f"{GEOMETRY}/operating-witness.json")
    rise = filed(BUILD,f"{GEOMETRY}/register.json")["deformationTrial"]
    prior = filed(BASE,f"{ATLAS}/cr293-roundabout-detents.json")
    ledger = {
        "provenance":{"Human_PRINT":PRINT,"Board":BOARD,"Station25_base":BASE,"executable":BUILD},
        "drawbridge":step_and_stations(prior,operating,rise),
        "curved_HALF":halves(c_source,world,prior),
        "Bellows":glass_slices(c_source,world),
        "finite_Table_stock_delta":table_stock(prior,world),
        "five_raw_NILs":prior["five_raw_NILs"],
    }
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check",action="store_true")
    args = parser.parse_args()
    path = Path(__file__).with_suffix(".json")
    rendered = json.dumps(ledger,indent=2,sort_keys=True)+"\n"
    if args.check:
        assert json.loads(path.read_text()) == json.loads(rendered),"signed readback differs from pinned sources"
    else:
        path.write_text(rendered)
    print("Drawbridge signed comparisons passed")


if __name__ == "__main__":
    main()
