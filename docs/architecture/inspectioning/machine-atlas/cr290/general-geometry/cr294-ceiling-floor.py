"""Recompute CR-294's ordered finite comparisons from the Station 25 evidence."""
import json
import math
import subprocess
import sys
from pathlib import Path

ENTERING = "f8f98c559404683a9b16f92224eba146066e17d5"
ROOT = Path(__file__).resolve().parents[6]
EPS = 1e-9


def filed(path, commit=ENTERING):
    return json.loads(subprocess.check_output(
        ["git", "show", f"{commit}:{path}"], cwd=ROOT
    ))


def add(a, b):
    return tuple(x + y for x, y in zip(a, b, strict=True))


def scale(v, amount):
    return tuple(x * amount for x in v)


def sub(a, b):
    return add(a, scale(b, -1))


def dot(a, b):
    return sum(x * y for x, y in zip(a, b, strict=True))


def cross(a, b):
    x, y, z = a
    u, v, w = b
    return (y * w - z * v, z * u - x * w, x * v - y * u)


def unit(v):
    return scale(v, 1 / math.hypot(*v))


def centroid(points):
    return tuple(sum(coords) / len(points) for coords in zip(*points, strict=True))


def verify_close(a, b):
    assert math.hypot(*sub(a, b)) < EPS, (a, b)


def point_b(point):
    x, y, z = point
    return (x + 3, z + 5.02, .40 - y)


def vector_b(vector):
    x, y, z = vector
    return (x, z, -y)


def native_b(point):
    x, y, z = point
    return (x - 3, .40 - z, y - 5.02)


def basis(quad):
    a, b, *_, d = quad
    right, along = unit(sub(b, a)), unit(sub(d, a))
    return (right, along, cross(right, along))


def coordinates(point, origin, axes):
    return tuple(dot(sub(point, origin), axis) for axis in axes)


def resolve(local, origin, axes):
    return tuple(origin[i] + sum(c * axis[i] for c, axis in zip(local, axes, strict=True))
                 for i in range(3))


def polygon_margin(point, corners, inward):
    adjacent = zip(corners, corners[1:] + corners[:1], strict=True)
    return min(dot(cross(unit(sub(b, a)), sub(point, a)), inward) for a, b in adjacent)


def project(eye, target, origin, axes):
    ray = sub(target, eye)
    denominator = dot(ray, axes[2])
    assert abs(denominator) > EPS
    t = dot(sub(origin, eye), axes[2]) / denominator
    hit = add(eye, scale(ray, t))
    return t, hit, coordinates(hit, origin, axes)[:2]


def clip_polygon(polygon, axis, boundary, sense):
    """Retain the polygon inside one signed line in Door-local coordinates."""
    result = []
    if polygon:
        for a, b in zip(polygon[-1:] + polygon[:-1], polygon, strict=True):
            distance_a = sense * (a[axis] - boundary)
            distance_b = sense * (b[axis] - boundary)
            inside_a, inside_b = distance_a >= -EPS, distance_b >= -EPS
            if inside_a != inside_b:
                fraction = distance_a / (distance_a - distance_b)
                result.append(add(a, scale(sub(b, a), fraction)))
            if inside_b:
                result.append(b)
    return result


def area(polygon):
    pairs = zip(polygon, polygon[1:] + polygon[:1], strict=True)
    return abs(sum(a[0] * b[1] - a[1] * b[0] for a, b in pairs)) / 2


def compare_outline(frame):
    eye = frame["eye"]
    outline = frame["one"]["outline"]
    origin = frame["square"]["origin"]
    axes = frame["square"]["axes"]
    width, height = frame["square"]["scale"]
    native = frame["oneReadback"]["incidence"]
    center_t, center_hit, _ = project(eye, frame["one"]["center"], origin, axes)
    verify_close(center_hit, native["point"])
    projected = [project(eye, corner, origin, axes) for corner in outline]
    edges = [polygon_margin(point, frame["aperture"], axes[2]) for _, point, _ in projected]
    assert native["edge_margin"] > 0 and center_t > 1
    assert all(t > 1 for t, _, _ in projected)
    assert [margin > 0 for margin in edges] == [True, False, False, True]

    extended = [address for _, _, address in projected]
    clipped = extended
    for i, dim in enumerate((width, height)):
        clipped = clip_polygon(clipped, i, -dim / 2, 1)
        clipped = clip_polygon(clipped, i, dim / 2, -1)
    assert EPS < area(clipped) < area(extended) - EPS
    for source, (t, point, _) in zip(outline, projected, strict=True):
        verify_close(add(eye, scale(sub(point, eye), 1 / t)), source)
    return {"chart": frame["chart"], "trial": frame["trial"], "offsets": frame["offsets"],
            "signed_address": frame["oneReadback"]["address"],
            "center": {"point": center_hit, "t": center_t, "margin": native["edge_margin"]},
            "ordered_source_outline": frame["one"]["original"],
            "ordered_trial_outline": outline,
            "ordered_projected_corners": [
                {"t": t, "world": point, "local": address, "inward_margin": edge,
                 "extended_aperture": "HIT" if edge > 0 else "MISS", "placed_segment": "MISS"}
                for (t, point, address), edge in zip(projected, edges, strict=True)
            ],
            "clipped_projected_outline_local": clipped,
            "extended_outline_area": area(extended), "clipped_area": area(clipped),
            "visible_projected_fraction_before_veiling": area(clipped) / area(extended),
            "center_placed_segment": "MISS", "actual_veiling": None, "fitted_outline": None}


def compare_courses(things, civic, longhouse_center):
    here_face = things["here-square"]["paths"][0][:-1]
    under_face = things["understage"]["paths"][0][:-1]
    here, under = centroid(here_face), centroid(under_face)
    sacral, monitor = things["sacral"]["point"], things["computer"]["point"]
    verify_close(here, centroid((sacral, monitor)))
    verify_close(sub(under, here), (0, 1, 1))
    here_basis, under_basis = basis(here_face), basis(under_face)
    here_direction = unit(sub(under, here))
    h_signed, h_edge = polygon_margin(under, under_face, under_basis[2]), dot(here_direction, under_basis[2])
    assert h_signed > 0 and abs(h_edge) > EPS

    wall = things["wall"]["paths"][0][:-1]
    wall_basis = basis(wall)
    wall_lower = centroid(wall[:2])
    verify_close(centroid(wall), longhouse_center)
    verify_close(here_direction, wall_basis[1])
    connecting = sub(wall_lower, under)
    along = dot(connecting, wall_basis[1])
    normal = dot(connecting, wall_basis[2])
    perpendicular_point = add(under, scale(wall_basis[2], normal))
    assert polygon_margin(perpendicular_point, wall, wall_basis[2]) < 0
    assert abs(dot(sub(wall_lower, here), wall_basis[2])) > EPS
    assert abs(dot(here_direction, wall_basis[2])) < EPS  # parallel, never on that face
    verify_close(
        add(perpendicular_point, scale(wall_basis[1], along)), wall_lower
    )

    # This is the map of equally addressed points in the two surveyed FOUR paths.
    # Keep their independent origins, their ordered normal, and their finite extents.
    def carry(point, source, source_axes, toward, toward_axes):
        return resolve(coordinates(point, source, source_axes), toward, toward_axes)

    for p, expected in zip(here_face, under_face, strict=True):
        target = carry(p, here, here_basis, under, under_basis)
        verify_close(target, expected)
        verify_close(carry(target, under, under_basis, here, here_basis), p)

    floor_hits = []
    wedge_paths = {wedge["id"]: wedge["floor"][:-1] for wedge in civic["wedgings"]}
    gallery = things["gallery-floor"]["paths"][0][:-1]
    gallery_normal = basis(gallery)[2]
    for name, direction, door in [
        ("45° HERE back DOWN AND IN", scale(here_direction, -1), "ROOMING/04"),
        ("directly DOWN UNDER HERE", (0, -1, 0), "ROOMING/02")
    ]:
        # Signed polygon membership uses each file's own winding.
        t = -here[1] / direction[1]
        groundward = add(here, scale(direction, t))
        wedge = wedge_paths[door]
        margin = polygon_margin(groundward, wedge, basis(wedge)[2])
        assert margin > 0
        t_gallery = (gallery[0][1] - here[1]) / direction[1]
        gallery_intersection = add(here, scale(direction, t_gallery))
        gallery_margin = polygon_margin(gallery_intersection, gallery, gallery_normal)
        assert gallery_margin < 0
        verify_close(add(groundward, scale(direction, -t)), here)
        floor_hits.append({"course": name, "direction": direction, "rooming_floor": door,
                           "groundward": groundward, "distance": t, "inward_margin": margin,
                           "gallery_floor": {"point": gallery_intersection,
                                             "inward_margin": gallery_margin, "result": "MISS"}})

    preceding, succeeding = (things[name] for name in ["here-approaching", "next-approaching"])
    predecessor_face, successor_face = preceding["paths"][0][:-1], succeeding["paths"][0][:-1]
    landing_delta = sub(succeeding["point"], preceding["point"])
    for a, b in zip(predecessor_face, successor_face, strict=True):
        verify_close(add(a, landing_delta), b)
        verify_close(sub(b, landing_delta), a)
    return {
        "references_A": {"Sacral": sacral, "HERE": here, "Monitor": monitor,
            "Understage_FOUR": under, "Understage_separate_reference": things["understage"]["point"],
            "eye": things["eye"]["point"], "TABLE_Camera": things["table-camera"]["point"]},
        "here_course": {"direction": here_direction, "to_understage": sub(under, here),
            "distance": math.dist(here, under), "Y_minus_Z": here[1] - here[2],
            "Understage_margin": h_signed, "signed_approach": h_edge, "groundward_comparisons": floor_hits},
        "longhouse": {"direction": wall_basis[1], "center": longhouse_center, "lower_midpoint": wall_lower,
            "ordered_corners": wall, "axes": wall_basis, "Y_minus_Z": wall_lower[1] - wall_lower[2],
            "vertical_separation": (wall_lower[1] - wall_lower[2]) - (here[1] - here[2]),
            "signed_normal_travel_to_plane": normal, "along_travel_to_lower_edge": along,
            "orthogonal_hit": perpendicular_point,
            "orthogonal_edge_margin": polygon_margin(perpendicular_point, wall, wall_basis[2]),
            "orthogonal_result": "MISS", "parallel_result": "MISS", "mounted_bend": None},
        "surveyed_four_map": {"FROM": {"origin": here, "basis": here_basis, "corners": here_face},
            "TOWARD": {"origin": under, "basis": under_basis, "corners": under_face},
            "signed_bend_about_RIGHT": math.degrees(math.atan2(dot(cross(here_basis[1], under_basis[1]), here_basis[0]),
                                                              dot(here_basis[1], under_basis[1]))),
            "inverse": "Swap origins and ordered bases. Exact inverse at all four corners.",
            "ceiling_mount": None, "floor_mount": None},
        "landingings": {"here": preceding["point"], "next": succeeding["point"],
            "preceding_square": predecessor_face, "succeeding_square": successor_face,
            "forward": landing_delta, "inverse": scale(landing_delta, -1),
            "signed_B_forward": vector_b(landing_delta), "supported_transfer": None}
    }


def compare_gallery(frames):
    pairs = {}
    for frame in frames:
        chart = frame["chart"]
        square = frame["square"]
        center, axes = square["origin"], square["axes"]
        left = sub(center, scale(axes[0], 2))
        xt = sub(left, scale(axes[1], 2))
        verify_close(left, square["normalized_flat"]["left"])
        verify_close(xt, square["normalized_flat"]["xt"])
        verify_close(add(add(xt, scale(axes[1], 2)), scale(axes[0], 2)), center)
        opening = frame["opening"]
        displacement = (0, opening["gap"], 0)
        signed = displacement if chart == "A" else vector_b(displacement)
        for old, next_point in zip(opening["sourceCenters"], opening["next_centers"], strict=True):
            verify_close(add(old, signed), next_point)
            verify_close(sub(next_point, signed), old)
        assert opening["residual"] < EPS
        assert opening["exactBack"] and opening["oneFixedWhileTwoChanges"]
        pairs.setdefault(frame["door"], {})[chart] = {
            "bearing": frame["bearing"], "own_receiving_center": center, "axes": axes,
            "eye": frame["eye"], "seat": frame["seat"], "stanchion": frame["stanchion"],
            "I": center, "LEFT": left, "XT": xt, "surveyed_winding": square["handedness"],
            "aperture_size": square["scale"], "ceiling": opening["ceiling"],
            "default_opening": opening["defaultOpening"], "elected_trial_opening": opening["elevation"],
            "opening_displacement": signed, "opening_inverse": scale(signed, -1),
            "trial_footing_residual": opening["residual"], "supported_floor": None
        }

    for both in pairs.values():
        for key in ("own_receiving_center", "eye", "seat", "I", "LEFT", "XT"):
            verify_close(point_b(both["A"][key]), both["B"][key])
            verify_close(native_b(both["B"][key]), both["A"][key])
        for a, b in zip(both["A"]["axes"], both["B"]["axes"], strict=True):
            verify_close(vector_b(a), b)
        assert all(chart["surveyed_winding"] > 0 for chart in both.values())
    return pairs


def compare_halves(drawbridge):
    a, b = (drawbridge[chart]["halves"]["offices"] for chart in ("A", "B"))
    start, common = a[0]["endpoints"]
    shared, end = a[1]["endpoints"]
    verify_close(common, shared)
    segments = (sub(common, start), sub(end, shared))
    assert abs(dot(*segments)) < EPS and all(abs(math.hypot(*v) - .5) < EPS for v in segments)
    for left, right in zip(a, b, strict=True):
        assert left["extent"] == right["extent"] == .5
        for p, q in zip(left["endpoints"], right["endpoints"], strict=True):
            verify_close(point_b(p), q)
        assert left["actual"] is right["actual"] is None
    verify_close(sub(sub(end, segments[1]), segments[0]), start)
    chord = math.dist(start, end)
    return {"A": a, "B": b, "ordered_forward_A": segments,
            "ordered_inverse_A": [scale(v, -1) for v in reversed(segments)],
            "developed_purchase": 1.0, "chord": chord, "two_chords": 2 * chord,
            "ground_plane_projected_length": sum(math.hypot(v[0], v[2]) for v in segments),
            "right_angle": 90, "ordered_road_receipt": None, "loaded_purchase": None}


def compare_bow(readings):
    result = {}
    for chart, raw in readings.items():
        screen = raw["screen"]
        stock = raw["bow_string"]
        corners = screen["corners"]
        axes = basis(corners)
        center = screen["center"]
        assert stock["original_return"] == list(reversed(stock["forward"]))
        path = stock["original_return"]
        hits = []
        for ordinal, (start, end) in enumerate(zip(path, path[1:]), 1):
            if abs(dot(sub(end, start), axes[2])) <= EPS:
                continue
            t, hit, _ = project(start, end, center, axes)
            margin = polygon_margin(hit, corners, axes[2])
            if -EPS <= t <= 1 + EPS:
                hits.append({"segment": ordinal, "t": t, "point": hit, "margin": margin,
                             "result": "HIT" if margin >= -EPS else "MISS"})
        start, appointed = stock["center_return"]
        t, point, _ = project(start, appointed, center, axes)
        verify_close(point, center)
        assert abs(t - 1) < EPS
        delta = sub(appointed, start)
        verify_close(sub(appointed, delta), start)
        developed = sum(math.dist(a, b) for a, b in zip(path, path[1:]))
        assert abs(developed - stock["developed"]) < EPS
        result[chart] = {"source": stock["source"], "original_forward": stock["forward"],
                         "original_reverse": path, "signed_screen_depths": [dot(sub(p, center), axes[2]) for p in path],
                         "screen_encounters_in_order": hits, "developed_length": developed,
                         "stock_chord": stock["chord"], "appointed_center_return": stock["center_return"],
                         "center_return_tangent": unit(delta), "center_return_length": math.hypot(*delta),
                         "center_return_margin": polygon_margin(point, corners, axes[2]),
                         "actual_bow_support": None, "same_file_figure_eight": None}
    return result


def local_views(configuration, courses, halves, six_return):
    things = configuration["things"]
    legs = [half["endpoints"] for half in halves["A"]]
    sources = {
        "centered_HERE_SIX_floor": courses["landingings"]["preceding_square"],
        "centered_NEXT_SIX_floor": courses["landingings"]["succeeding_square"],
        "fixed_native_SIX": things["six"]["paths"],
        "seated_reliable_SIX": six_return["path"],
        "seated_HALVES": legs,
        "seated_HALF_return": [legs[1][1], legs[0][1], legs[0][0]],
        "Wall": courses["longhouse"]["ordered_corners"],
        "Groundward_Sacral_HERE_Monitor": [courses["landingings"]["here"],
            courses["references_A"]["Sacral"], courses["references_A"]["HERE"], courses["references_A"]["Monitor"]]
    }

    def view(value, axes):
        if isinstance(value[0], (int, float)):
            return tuple(value[i] for i in axes)
        return [view(item, axes) for item in value]

    return {name: {key: view(points, coords) for key, coords in [
        ("plan_XZ", (0, 2)), ("front_elevation_XY", (0, 1)), ("side_section_ZY", (2, 1))
    ]} for name, points in sources.items()}


def main():
    witness = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).with_name("cr294-ceiling-floor-ordinary.json")
    data = json.loads(witness.read_text())
    if "nativeInputs" in data:
        data = data["nativeInputs"]
    configuration = filed("priv/grounding/eighteenth/configurationings.json")
    civic = filed("priv/grounding/eighteenth/civic-registration.json")
    operating = filed("docs/architecture/inspectioning/one-working-machine/operating-witness.json")
    finite = [compare_outline(frame) for frame in data["matched"] + [
        f for f in data["frames"] if f["door"] == "ROOMING/01"
    ]]
    for a, b in zip(finite[::2], finite[1::2], strict=True):
        verify_close([r["inward_margin"] for r in a["ordered_projected_corners"]],
                     [r["inward_margin"] for r in b["ordered_projected_corners"]])
        verify_close(point_b(a["center"]["point"]), b["center"]["point"])
    courses = compare_courses(configuration["things"], civic, operating["route"]["longhouse"])
    gallery = compare_gallery(data["frames"])
    purchase = compare_halves(data["drawbridge"])
    bearing_01 = gallery["ROOMING/01"]["A"]["bearing"]
    reverse_05 = gallery["ROOMING/05"]["A"]["bearing"] + 180
    assert abs((bearing_01 - reverse_05) - 15.1729153455253) < EPS
    results = {
        "entering_executable": ENTERING,
        "frame_scope": "Source-surveyed and detached native PRETEND. Material fit, custody and support are separate.",
        "courses": courses,
        "gallery": gallery,
        "A_01_minus_reversed_05_bearing_degrees": bearing_01 - reverse_05,
        "outline_reconciliation": finite,
        "purchase": purchase,
        "plan_elevation_section": local_views(configuration, courses, purchase, data["seatedSix"]),
        "bow": compare_bow(data["bow"]),
        "basis_refusals": ["Parallel HERE/Wall course", "Orthogonal extension below the finite Wall", "Projected Door overlap beyond placed segment"],
        "remaining": {"authored_ribbon_on_receiver": None, "operative_nav_step_on_this_course": None,
                      "actual_issuing_head_and_tangent": None, "confirmed_floor": None}
    }
    print(json.dumps(results, indent=2))


if __name__ == "__main__":
    main()
