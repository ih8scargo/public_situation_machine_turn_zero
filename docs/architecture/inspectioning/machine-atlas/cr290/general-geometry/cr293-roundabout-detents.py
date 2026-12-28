"""Rebuild the Station 25 ROUNDABOUT signed comparison from pinned sources."""
import argparse
from itertools import combinations
import json
import math
from pathlib import Path
import re
import subprocess

BASE = "50e44813a7015e34c3f2f0a87dbb00c3d49d277d"
BUILD = "9f79a063ed02c470a9c7cd60a6479abac827c913"
PRINT = "1e3b085808f1a6fde1d75d596687a39a2151f87e"
BOARD = "cf19795190317fcc8b75fc4611a82f0bd4adac9d"
CAMERAS = "20a5c3e52405a0679c2673c7d37d78da44181204"
CLOTH = "51ff9c806e9fad6642feb1c1a4df80a1a8e37f1d"
CUPPING = "63127aaa8944f27d8f55f5db602027afb29c95a1"
ATLAS = "docs/architecture/inspectioning/machine-atlas/cr290/general-geometry"
CAMERA_PATH = "docs/correspondencing/inspectioning-er-mobs-cr293-seated-eye/gallery/geometry.json"
PRINT_PATH = "docs/correspondencing/cr293-roundabout-gallery-valve-collar-sailcloth-detents-all-eight-2026-12-28.md"
CUPPING_PATH = "docs/correspondencing/conjoint-cr255-human-appointed-at-rest-diorama-four-toe-stitchings-two-half-lines-all-six-2026-12-25.md"
APP = "lib/public_situation_machine_turn_zero/architecture"
LAWFUL = "priv/grounding/twentieth/lawful-relationings.json"
POCKETS = "priv/grounding/twentieth/twentieth-c-relationings.json"
WORLD = "docs/architecture/inspectioning/machine-atlas/source-world.json"
ROUTE = "docs/architecture/inspectioning/one-working-machine/operating-witness.json"
EPS = 1e-9
UP = (0, 1, 0)
OFFICES = ("seated", "regarding and initial Holding", "Input and Output", "Purchasing Surfacing and Wall",
           "pivot and UPSTANDING", "offset Regard of excursion and Closure", "UP OVER SIXTH",
           "Correspondencing and RE-SOUNDING")


def source(commit, path):
    return subprocess.check_output(["git", "show", f"{commit}:{path}"], cwd=Path(__file__).parent, text=True)


def filed(commit, path):
    return json.loads(source(commit, path))


def add(a, b):
    return tuple(x + y for x, y in zip(a, b))


def sub(a, b):
    return tuple(x - y for x, y in zip(a, b))


def mul(v, scalar):
    return tuple(x * scalar for x in v)


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def cross(a, b):
    x, y, z = a
    u, v, w = b
    return (y*w-z*v, z*u-x*w, x*v-y*u)


def unit(vector):
    return mul(vector, 1 / math.hypot(*vector))


def chart(v):
    x, y, z = v
    return (x, z, -y)


def signed(point):
    x, y, z = point
    b = (x + 3, z + 5.02, .4 - y)
    inverse = (b[0] - 3, .4 - b[2], b[1] - 5.02)
    assert math.dist(point, inverse) < EPS
    return {"A": point, "B": b, "back": inverse}


def rotate(vector, axis, radians):
    sine, cosine = math.sin(radians), math.cos(radians)
    return add(add(mul(vector, cosine), mul(cross(axis, vector), sine)),
               mul(axis, dot(vector, axis) * (1 - cosine)))


def turn(point, pivot, axis, angle):
    return add(pivot, rotate(sub(point, pivot), axis, angle))


def signed_angle(a, b, normal):
    return math.atan2(dot(cross(a, b), normal), dot(a, b))


def stock_slice(start, direction, key, bounds, length=math.inf):
    entry, departure = -math.inf, math.inf
    near_face, far_face = None, None
    for coordinate, movement, low, high, axis in zip(start, direction, *bounds, "XYZ"):
        if abs(movement) < EPS:
            if coordinate < low or coordinate > high:
                return None
            continue
        low_t, high_t = (low-coordinate)/movement, (high-coordinate)/movement
        first, last = ((low_t, axis+"−"), (high_t, axis+"+"))
        if low_t > high_t:
            first, last = last, first
        if first[0] > entry:
            entry, near_face = first
        if last[0] < departure:
            departure, far_face = last
    if departure < max(entry, 0) - EPS or entry > length + EPS:
        return None
    return {
        "stock": key, "entry": entry, "departure": departure,
        "entry_face": near_face, "departure_face": far_face,
        "entry_point": signed(add(start, mul(direction, entry))),
        "departure_point": signed(add(start, mul(direction, departure))),
        "interval_inside_segment": min(departure, length) - max(entry, 0),
    }


def ray_course(origin, point, sight_stock):
    displacement = sub(point, origin)
    distance = math.hypot(*displacement)
    direction = unit(displacement)
    hits = [hit for key, bounds in sight_stock.items()
            if (hit := stock_slice(origin, direction, key, bounds, distance))]
    hits.sort(key=lambda hit: hit["entry"])
    for hit in hits:
        reverse = stock_slice(point, mul(direction, -1), hit["stock"], sight_stock[hit["stock"]], distance)
        assert abs(distance - hit["entry"] - reverse["departure"]) < EPS
        assert abs(distance - hit["departure"] - reverse["entry"]) < EPS
    return {
        "origin": signed(origin), "point": signed(point), "depth": distance,
        "direction_A": direction, "direction_B": chart(direction),
        "return_residual": math.dist(origin, sub(point, mul(direction, distance))),
        "stock": hits, "first_opaque_stock": next((hit["stock"] for hit in hits
            if hit["stock"] != "cb:glass" and hit["interval_inside_segment"] > EPS), None),
    }


def plane_cut(origin, direction, normal, point):
    incidence = dot(direction, normal)
    if abs(incidence) < EPS:
        return None
    distance = dot(sub(point, origin), normal) / incidence
    return {"distance": distance, "point": signed(add(origin, mul(direction, distance)))}


def cross_2d(a, b):
    return a[0]*b[1] - a[1]*b[0]


def convex_hull(points):
    def chain(sequence):
        result = []
        for point in sequence:
            while len(result) > 1 and cross_2d(sub(result[-1], result[-2]), sub(point, result[-1])) <= 0:
                result.pop()
            result.append(point)
        return result

    ordered = sorted(set(points))
    if len(ordered) < 3:
        return []
    return chain(ordered)[:-1] + chain(reversed(ordered))[:-1]


def polyhedron_vertices(planes):
    for (a, da), (b, db), (c, dc) in combinations(planes, 3):
        bc, ca, ab = cross(b, c), cross(c, a), cross(a, b)
        determinant = dot(a, bc)
        if abs(determinant) <= EPS:
            continue
        point = mul(add(add(mul(bc, da), mul(ca, db)), mul(ab, dc)), 1/determinant)
        if all(dot(point, normal) <= extent + EPS for normal, extent in planes):
            yield point


def finite_stock_shadows(origin, corners, sight_stock):
    start, next_corner, _, last = corners
    u, v = unit(sub(next_corner, start)), unit(sub(last, start))
    width, height = math.dist(start, next_corner), math.dist(start, last)
    normal = cross(u, v)
    displacement = dot(sub(start, origin), normal)
    if abs(displacement) < EPS:
        return [{"first_missing": "camera lies in receiving plane", "area_fraction": None}]
    axis = mul(normal, 1/displacement)
    center = add(start, add(mul(u,width/2), mul(v,height/2)))
    cone = [(axis, dot(axis,start)), (mul(axis,-1), -dot(axis,origin))]
    for first, last in zip(corners, corners[1:]+corners[:1]):
        direction = unit(cross(sub(first,origin), sub(last,origin)))
        if dot(sub(center,origin), direction) > 0:
            direction = mul(direction,-1)
        cone.append((direction,dot(direction,origin)))
    shadows = []
    for key, bounds in sight_stock.items():
        planes = list(cone)
        for normal, low, high in zip(((1,0,0),(0,1,0),(0,0,1)), *bounds):
            planes.extend(((normal,high),(mul(normal,-1),-low)))
        hits = []
        for point in polyhedron_vertices(planes):
            ray = sub(point, origin)
            depth = dot(ray, axis)
            if depth > EPS:
                hit = sub(add(origin,mul(ray,1/depth)),start)
                hits.append((dot(hit,u),dot(hit,v)))
        projected = convex_hull(hits)
        area = abs(sum(cross_2d(a,b) for a,b in zip(projected, projected[1:]+projected[:1]))) / 2
        if area > EPS:
            shadows.append({"stock": key, "area_fraction": min(1, area/(width*height)),
                            "finite_receiver_local_polygon": projected, "opaque": key != "cb:glass"})
    return shadows


def camera_pair(origin, points, sight_stock):
    forward = unit(sub(points[0], origin))
    right = unit(cross(forward, UP))
    up = cross(right, forward)
    depth = [dot(sub(p, origin), forward) for p in points]
    intrinsic = [(dot(sub(p, origin), right) / d, dot(sub(p, origin), up) / d)
                 for p, d in zip(points, depth)]
    samples = [ray_course(origin, point, sight_stock) for point in points]
    masked = sum(sample["first_opaque_stock"] is not None for sample in samples)
    return {
        "toward": signed(points[0]), "camera_axes_A": (right, up, forward),
        "camera_axes_B": tuple(map(chart, (right, up, forward))), "center": samples[0],
        "signed_axial_depths": depth,
        "projected_unscaled_slopes": intrinsic,
        "sampled_corner_first_opaque_stock": [s["first_opaque_stock"] for s in samples[1:]],
        "exposure_at_center_and_four_corners": "clear" if not masked else "fully masked samples" if masked == len(samples) else "partially masked samples",
        "finite_stock_shadows_by_source": finite_stock_shadows(origin, points[1:], sight_stock),
        "installed_combined_exposure": None,
    }


def pocket_overlap(origin, pair):
    forward = unit(sub(pair[0][0], origin))
    right = unit(cross(forward, UP))
    up = cross(right, forward)
    outlines = []
    depths = []
    for points in pair:
        shifted = [sub(point, origin) for point in points[1:]]
        depth = [dot(point, forward) for point in shifted]
        depths.append(depth)
        if any(d <= EPS for d in depth):
            return {"depths": depths, "overlap": None, "first_missing": "positive projected depth"}
        outlines.append(convex_hull([(dot(point,right)/d,dot(point,up)/d)
                                    for point,d in zip(shifted,depth)]))
    subject = outlines[0]
    for start, end in zip(outlines[1], outlines[1][1:]+outlines[1][:1]):
        edge = sub(end, start)
        clipped = []
        for a,b in zip(subject[-1:]+subject, subject):
            aa, bb = cross_2d(edge,sub(a,start)), cross_2d(edge,sub(b,start))
            if (aa < 0) != (bb < 0):
                clipped.append(add(a,mul(sub(b,a),aa/(aa-bb))))
            if bb >= 0:
                clipped.append(b)
        subject = clipped
    area = lambda outline: abs(sum(cross_2d(a,b) for a,b in zip(outline,outline[1:]+outline[:1])))/2
    common = area(subject)
    return {"depths": depths, "overlap": common, "common_polygon": subject,
            "fractions_of_projected_pocket_areas": [common/area(outline) for outline in outlines]}


def gallery(survey, station30, pockets, stock, eye, seat):
    rows = []
    camera = (6, 6, -2)
    glass_normal = (0, 0, 1)
    source_approach = unit(pockets[0]["signedRay"])
    folded_stock = {k: stock[k]["bounds"] for k in ("cb:glass", "cb:monitor", "cb:seat-back", "cb:table")}
    centered_origin = (4.5, eye[1], -2.5)
    for row, witness in zip(survey, station30):
        index = int(row["id"][-2:])-1
        forward = unit(row["survey"]["bearing"])
        azimuth = math.degrees(math.atan2(forward[0], forward[2]))
        centered = row["bearings"]["centered_azimuth"]
        assert witness["id"] == row["id"]
        assert math.dist(witness["d"], forward) < EPS
        assert abs(witness["gallery"] - azimuth) < EPS
        angle = signed_angle(source_approach, forward, UP)
        pocket_reads = []
        facing = []
        for pocket, filed_depth in zip(pockets, witness["depth"]):
            vertices = [pocket["center"], *pocket["footprint"]]
            points = [turn(vertex, seat, UP, angle) for vertex in vertices]
            facing.append(points)
            assert abs(math.dist(points[0], eye) - filed_depth) < EPS
            assert max(math.dist(vertex, turn(point, seat, UP, -angle))
                       for point, vertex in zip(points, vertices)) < EPS
            from_eye = camera_pair(eye, points, folded_stock)
            from_table = camera_pair(camera, points, folded_stock)
            opposite = mul(forward, -1)
            from_eye["negative_target_depth"] = dot(sub(points[0], eye), opposite)
            from_eye["signed_stock_face_extensions"] = {
                key: [plane_cut(eye, forward, glass_normal, bound) for bound in stock[key]["bounds"]]
                for key in ("cb:glass", "cb:monitor", "cb:seat-back")
            }
            pocket_reads.append({"source": pocket["key"], "center": signed(points[0]),
                                 "footprint": list(map(signed, points[1:])), "seated": from_eye,
                                 "table_camera": from_table, "installed_receiver": None})
        rows.append({
            "room": row["id"], "constitutional_office": OFFICES[index], "survey_degrees": azimuth,
            "centered_degrees": centered, "centered_reference": signed(centered_origin),
            "centered_opposite": (index + 4) % 8 + 1,
            "centered_135_flanks": [(index-3)%8+1, (index+3)%8+1],
            "relative_yaw_from_filed_one": math.degrees(angle),
            "direction_A": forward, "direction_B": chart(forward),
            "pockets": pocket_reads, "separation": math.dist(*(p["center"]["A"] for p in pocket_reads)),
            "projected_Pocket_overlap_from_seated_camera": pocket_overlap(eye,facing),
            "projected_Pocket_overlap_from_Table_aimed_at_ONE": pocket_overlap(camera,facing),
        })
    return rows


def wall_fold(rows, eye, envelopes):
    cuts = {}
    bounds = tuple(tuple(b[i] for i in (0, 2)) for b in envelopes)
    for room, axis_index, axis, sign in ((4, 0, (0, 0, 1), -1),
                                        (5, 0, (0, 0, 1), -1),
                                        (6, 2, (1, 0, 0), 1)):
        face = bounds[0][0 if axis_index == 0 else 1]
        bearing = rows[room-1]["direction_A"]
        parameter = (face - eye[axis_index]) / bearing[axis_index]
        hit = add(eye, mul(bearing, parameter))
        pivot = (hit[0], 0, hit[2])
        folded = turn(hit, pivot, axis, sign * math.pi / 2)
        reverse = turn(folded, pivot, axis, -sign * math.pi / 2)
        assert math.dist(hit, reverse) < EPS
        cuts[room] = {"original": signed(hit), "hinge_point": signed(pivot),
                      "axis_A": axis, "axis_B": chart(axis), "rotation": sign * 90,
                      "folded": signed(folded), "return_error": math.dist(hit, reverse)}
    four, five, six = (cuts[i]["folded"]["A"] for i in (4, 5, 6))
    x = four[0]
    assert abs(x - five[0]) < EPS
    flat_origin = (eye[0], 0, eye[2])
    two = rows[1]["direction_A"]
    eight = rows[7]["direction_A"]
    two_cut = plane_cut(flat_origin, two, (1, 0, 0), four)
    e_z = eye[2] - (x-eye[0])*eight[0]/eight[2]
    turn_delta = signed_angle(rows[3]["direction_A"], two, UP)
    turned_a, turned_b = (turn(point, flat_origin, UP, turn_delta) for point in (four, five))
    carried_normal = rotate((1, 0, 0), UP, turn_delta)
    adverse = plane_cut(flat_origin, two, carried_normal, turned_a)
    eight_component = mul(eight, rows[7]["separation"])[0]
    values = {
        "folded_span": four[2] - five[2], "six_division_from_four_and_five": (four[2]-six[2], six[2]-five[2]),
        "two_to_four": two_cut["point"]["A"][2]-four[2],
        "eight_transverse_point": signed((x, 0, e_z)), "eight_division_from_four_and_five": (four[2]-e_z,e_z-five[2]),
        "eight_transverse_depth_from_forward_orthogonal": (x-eye[0])/eight[2],
        "eight_transverse_depth_from_reverse_orthogonal": -(x-eye[0])/eight[2],
        "eight_x_component": eight_component, "eight_full_separation": rows[7]["separation"],
        "eight_1_73_minus_full": 1.73-rows[7]["separation"], "eight_1_73_minus_1_72": .01,
    }
    assert abs(values["folded_span"] - 2.4) < EPS
    assert math.dist(values["six_division_from_four_and_five"], (1.17,1.23)) < EPS
    assert abs(values["two_to_four"] - .09) < EPS
    assert math.dist(values["eight_division_from_four_and_five"], (1.73,.67)) < EPS
    assert abs(adverse["distance"] + .132575) < 1e-6
    return {"envelope_not_stock": True, "folds": cuts, "values": values,
            "six_transverse_on_four_five": signed((x, 0, six[2])), "two_extended": two_cut,
            "six_transverse_extension_in_A_X": x-six[0],
            "material_rotation_adverse": {"radians_signed": turn_delta, "degrees": math.degrees(turn_delta),
                                          "turned_endpoints": list(map(signed,(turned_a,turned_b))), "intersection": adverse},
            "installed_hinge": None, "supported_floor": None}


def inward_fold_stock_control(four, seat_bounds):
    # On the appointed lower-wall axis this witness follows x=x0+r sin(u), y=r cos(u).
    hit = four["original"]["A"]
    x0, radius, z = hit
    low, high = seat_bounds
    assert low[2] < z < high[2]
    entry_angle, exit_angle = (math.acos(y/radius) for y in (high[1],low[1]))
    cut = lambda angle: (x0+radius*math.sin(angle),radius*math.cos(angle),z)
    entry, departure = cut(entry_angle), cut(exit_angle)
    assert low[0] < entry[0] < departure[0] < high[0]
    return {"source": "cb:seat", "tested_witness": "FOUR point on detached 90-degree Wall trial",
            "signed_angle_A_Z_entry": -math.degrees(entry_angle), "signed_angle_A_Z_departure": -math.degrees(exit_angle),
            "entry": signed(entry), "departure": signed(departure), "finite_loaded_wall_support": None}


def sail_plane(row, cup, collar, exit_point, points):
    n = row["direction_A"]
    along = unit(cross(UP, n))
    axes = (along, UP, n)
    to = lambda v: add(collar, tuple(sum((v[i]-cup[i])*axes[i][j] for i in range(3)) for j in range(3)))
    back = lambda v: add(cup, tuple(dot(sub(v, collar), axis) for axis in axes))
    transported = [to(point) for point in points]
    first = transported[0]
    section = [(dot(sub(point, collar), along), point[1]-collar[1]) for point in transported]
    lateral = dot(sub(exit_point, collar), along)
    level = exit_point[1]-collar[1]
    gap = dot(sub(exit_point, first), n)
    projection = sub(exit_point, mul(n, gap))
    half = max(u for u, _ in section)
    dx = max(abs(lateral)-half, 0)
    dy = max(min(v for _, v in section)-level, level-max(v for _, v in section), 0)
    assert max(math.dist(p, back(q)) for p, q in zip(points, transported)) < EPS
    return {"room": row["room"], "scope": "filed /01" if row["room"].endswith("01") else "counterfactual chart yaw",
            "basis_A": axes, "basis_B": tuple(map(chart, axes)), "exit_incidence": dot(UP, n),
            "gap_signed": gap, "normal_projection": signed(projection),
            "lateral_miss": dx, "vertical_miss": dy, "nearest_finite_gap": math.hypot(gap, dx, dy),
            "original_purchases": list(map(signed, points)), "transported_purchases": list(map(signed, transported)),
            "returned": [back(q) for q in transported], "actual_receiver": None}


def inspect_filed_cloth(rows, eye, exit_point, cup, collar, filed_cloth):
    camera = (6, 6, -2)
    objects = {
        "valve_exit": exit_point, "cup": cup, "collar": collar,
        **{f"purchase_{index}": point["A"] for index,point in enumerate(filed_cloth, 1)},
    }
    readings = []
    for row in rows:
        toward = row["pockets"][1]["center"]["A"]
        aimed_direction = unit(sub(toward,camera))
        readings.append({"room": row["room"], "objects": {
            name: {"seated_depth": dot(sub(point,eye),row["direction_A"]),
                   "table_depth_aimed_at_TWO": dot(sub(point,camera),aimed_direction)}
            for name,point in objects.items()
        }})
    return readings


def detents():
    station = filed(BASE, f"{Path(ATLAS).parent}/six-toward-five-evidence.json")
    yt = {row["ordinal"]:row for row in filed(BASE, f"{Path(ATLAS).parent}/stationing-localities.json")["stations"]}
    letters = filed(BASE, f"{ATLAS}/u13-center.json")["letters"]
    civic = filed(BUILD, "priv/grounding/eighteenth/civic-registration.json")["registration"]["inscription"]["letters"]
    assert [row["glyph"] for row in letters] == [row["letter"] for row in civic]
    lexical_file = source(BUILD, f"{APP}/seventh_reference.ex")
    lexical = re.search(r'"(THIS ONE MACHINE FOUR EVERY ONE)"', lexical_file)[1]
    extended = [c for c in lexical if c != " "]
    assert extended[16] == "U"
    indexed = {row["id"]:row for row in letters}
    stations = [{
        "station": row["number"], "coil_sample": row["sample"], "bearing_from_24": row["bearing"],
        "helical_up": row["rise"], "trial_up": row["trial"], "detent_letter": row["letter"],
        "civic_source": indexed[row["letterId"]], "coil": signed(row["point"]),
        "YT_pipe": {"address": yt[row["number"]]["nativeAddress"], "point": signed(yt[row["number"]]["chartA"])},
        "surveyed_ROOMING_join": None, "actual_same_occurrence_Purchase": None,
    } for row in station["stations"]]
    assert [row["coil_sample"] for row in stations] == [48, 45, 42, 39, 36]
    assert [row["detent_letter"] for row in stations] == ["C9", "I8", "I8", "L7", "L7"]
    assert max(stations, key=lambda row: row["trial_up"])["station"] == 26
    assert all(row["surveyed_ROOMING_join"] is None for row in stations)
    return {
        "stations_24_28": stations, "civic_letters": letters,
        "native_YT_pipe_address_register": [
            {"ordinal": row["ordinal"], "source": row["nativeAddress"], "point": signed(row["chartA"]),
             "native_azimuth_degrees": row["azimuthDegreesExact"], "prior": row["priorAddress"],
             "ordinary_station_read_in_original_receipt": row["ordinaryStationRead"],
             "mounted_receipt": row["mountedFaceOrMaterialReceipt"]}
            for row in yt.values()
        ],
        "differentiated_civic_I": [row["id"] for row in letters if row["glyph"] == "I"],
        "differentiated_civic_U": [row["id"] for row in letters if row["glyph"] == "U"],
        "lexical_FOUR": {"source": lexical, "I_ordinal": [i for i,c in enumerate(extended,1) if c == "I"],
                         "U_ordinal": [i for i,c in enumerate(extended,1) if c == "U"], "U17_material_correspondence": None},
        "authored_I_at_TWO": None, "four_constitutional_U_source_and_mount_join": None,
        "U13": station["caging"]["u13"],
        "existing_E": {"civic_letter": "inscription-letter-25", "bar_office": "bar-e14", "detent_native_address": 3,
                       "strict_forward_interval": (4.4, 4.4001), "mounted_same_E_stage_road": None},
        "station_to_ROOMING_rule": None,
    }


def main():
    board = source(BOARD, "docs/correspondencing/medium-correspondencing-board.md")
    appointment = source(PRINT, PRINT_PATH)
    original_cupping = source(CUPPING, CUPPING_PATH)
    assert "1.23 stands THROUGH the SIXTH" in board and "1.32 stands THROUGHBY the SEVENTH" in board
    assert "numerical registration of 1.17" in appointment and "exact arithmetic" in appointment.lower()
    assert "135° reverse-side arc" in original_cupping and "remaining 45°" in original_cupping
    world = filed(BUILD, WORLD)
    lawful = filed(BUILD, LAWFUL)
    pocket = filed(BUILD, POCKETS)["pockets"]
    survey = filed(BASE, f"{ATLAS}/eight-roomings.json")["rows"]
    station30 = filed(CAMERAS, CAMERA_PATH)["rows"]
    distinct = filed(BUILD, ROUTE)["route"]
    eye = pocket[0]["sourceEye"]
    seat = world["fixed"]["zero_one"][-1]
    rows = gallery(survey, station30, pocket, world["stock"], eye, seat)
    six_edges = [vertex for path in lawful["piece"]["fixed"]["six"] for vertex in path]
    envelope = [tuple(extreme(axis) for axis in zip(*six_edges)) for extreme in (min,max)]
    assert envelope == [(1.5,0,-5.5), (7.5,6,.5)]
    folds = wall_fold(rows, eye, envelope)
    folds["four_fold_stock_control"] = inward_fold_stock_control(folds["folds"][4], world["stock"]["cb:seat"]["bounds"])
    exit_point = distinct["valve"]
    fittings = lawful["piece"]["fittings"]
    cup = fittings["cup"][0][0]
    collar, collar_end = fittings["collar"][0]
    sail = fittings["sail"][0][:4]
    comparisons = [sail_plane(row, cup, collar, exit_point, sail) for row in rows]
    first = comparisons[0]
    assert abs(first["gap_signed"] + .490233987201) < 1e-12
    assert abs(first["lateral_miss"] - 1.343373037169) < 1e-12
    assert abs(first["vertical_miss"] - .085) < EPS
    assert all(abs(row["exit_incidence"]) < EPS for row in comparisons)
    section = (3.18,1.04,-3.02)
    local_90 = turn(add(section,(.13,0,0)), section, (0,0,1), math.pi/2)
    assert abs(local_90[1] - 1.17) < EPS
    assert abs((collar[1] - 1.23) - (1.32-collar[1])) < EPS
    assert abs(exit_point[1] - section[1] - .15) < EPS
    successive = [math.degrees(signed_angle(a["direction_A"],b["direction_A"],UP))
                  for a,b in zip(rows,rows[1:]+rows[:1])]
    assert abs(sum(successive) + 360) < EPS

    ledger = {
        "provenance": {"authority": PRINT, "constitutional_board": BOARD, "cut": BUILD, "antecedent": BASE,
                       "station30_gallery": CAMERAS, "station26_sailcloth": CLOTH, "inherited_cupping": CUPPING},
        "camera_courses": rows, "successive_roundabout_deltas": successive, "wrap_degrees": sum(successive),
        "wall_floor_comparison": folds,
        "valve_collar": {
            "section_station_24": signed(section), "exit": signed(exit_point), "cup": signed(cup), "collar": signed(collar),
            "native_collar_stock_axis_A": unit(sub(collar_end,collar)), "stock_pan_refusal": distinct["native"]["minimumSeparatingMargin"],
            "station24_to_exit": .15, "native_partition": [.06,.04,.06], "mount": None,
            "detached_local_90_trial": {"start": signed(section), "end": signed(local_90),
                                       "at_valve_exit_elevation": 1.32, "original_wall_hinge_identified": False},
            "ordinate_1_17": {"value": 1.17, "constitutional_wording": None}, "sixth": 1.23, "seventh": 1.32,
            "arithmetic_collar_midpoint": 1.275, "midpoint_half_each": .045,
            "parts_of_015": [.02,.04,.045,.045], "station_scale_parts": {"4x0375": .15, "3x05": .15, "minus_helical_125": .025},
            "original_cloth_Z_gap": abs(sail[0][2]-seat[2]), "abs_gap_minus_049": abs(first["gap_signed"])-.49,
            "remainder_to_half": .5-abs(first["gap_signed"]), "remainder_vs_glass_incidence": .5-abs(first["gap_signed"])-.009625,
            "transported_plane_rows": comparisons,
            "fixed_filed_Cloth_and_Valve_through_paired_Cameras":
                inspect_filed_cloth(rows,eye,exit_point,cup,collar,first["transported_purchases"]),
        },
        "cupping": {"outer_support":"outer U", "transverse":"middle curved Regarding U", "carrier":"straight within U",
                    "proper_transverse_same_axes_components":[-1/math.sqrt(2),1/math.sqrt(2)], "real_return_degrees":135,
                    "opening_degrees":45, "before":"Valve Collar", "after":"Traversaling Seat-back and Sounding Cupping",
                    "mounted_transform_FROM_centered_Gallery":None, "native_return_line": None,
                    "Voicing_Boxing_Slate": "distinct filed office"},
        "detent_letter_station_rooming_register": detents(),
        "same_occurrence_line_correspondence": {
            "native_COB_mark": "ResponsiveApproach.cob_base/2",
            "E_MERGING": "EmergingLine.reference/0 · independently filed Coil and Letter sampling",
            "Observationary_Netting": "AtRestObservationaryNetting.reference/2 · retained Crossing",
            "Macaroni_Tunnel": "retained enclosure trial, separate aperture and ceiling",
            "same_signed_owner_bound_mount": None,
        },
        "five_raw_NILs": ["ALCOVE","GLASS","POINTING-BAR","JOINED-I","COB-RAIL"],
    }
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    target = Path(__file__).with_suffix(".json")
    rendered = json.dumps(ledger, indent=2, sort_keys=True) + "\n"
    if args.check:
        assert json.loads(target.read_text()) == json.loads(rendered), "signed ledger differs from pinned source"
    else:
        target.write_text(rendered)
    print("ROUNDABOUT Gallery signed readback passed")


if __name__ == "__main__":
    main()
