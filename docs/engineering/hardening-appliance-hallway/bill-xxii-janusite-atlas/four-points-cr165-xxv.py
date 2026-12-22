"""Rebuild ordered CR-165 rays and compare the four-point candidates from their target."""

import argparse
from html import escape
import json
from math import dist, sqrt
from pathlib import Path
from runpy import run_path

helpers = run_path(str(Path(__file__).with_name("groundward-gallery-cr164-xxv.py")))
add, sub, times, dot, cross, unit, to_b, direction_b, reverse_b, ray_face = (
    helpers[k] for k in ("add", "sub", "times", "dot", "cross", "unit", "to_b",
                         "direction_b", "reverse_b", "ray_face")
)
ZERO = (0., 0., 0.)
EPS = 1e-9


def solve(p, u, q, v):
    """Return both closest points on directed unit lines and classify the ray test."""
    normal = cross(u, v)
    denominator = dot(normal, normal)
    span = sub(q, p)
    if denominator <= EPS * EPS:
        return dict(kind="parallel", residual=dist(cross(span, u), ZERO), parameters=None)
    t = dot(cross(span, v), normal) / denominator
    s = dot(cross(span, u), normal) / denominator
    a, b = add(p, times(u, t)), add(q, times(v, s))
    residual = dist(a, b)
    kind = "skew" if residual > EPS else "behind" if min(t, s) < -EPS else "forward_hit"
    return dict(kind=kind, residual=residual, parameters=(t, s), nearest=(a, b),
                point=a if kind == "forward_hit" else None)


def finite_plane(stock, side):
    low, high = stock
    z = (low, high)[side][2]
    x, y, _ = low
    u, v, _ = high
    return [(x, y, z), (u, y, z), (u, v, z), (x, v, z)]


def signed_row(origins, endpoint, face_stock, virtual_slate, thing_face, axes, chart):
    point, vector = axes
    p, q = origins
    u, v = unit(sub(endpoint, p)), unit(sub(endpoint, q))
    p, q, u, v = point(p), point(q), vector(u), vector(v)
    target = point(endpoint)
    pair = solve(p, u, q, v)
    assert pair["kind"] == "forward_hit" and dist(pair["point"], target) < EPS
    assert dist(add(target, times(u, -pair["parameters"][0])), p) < EPS
    assert dist(add(target, times(v, -pair["parameters"][1])), q) < EPS
    reverse = []
    for origin in (p, q):
        assert dist(add(target, sub(origin, target)), origin) < EPS
        reverse.append((target, unit(sub(origin, target)), dist(origin, target)))
    stock = [[point(vertex) for vertex in face] for face in face_stock]

    def cuts(face):
        hits = []
        for origin in (p, q):
            hit = ray_face(origin, target, face)
            if hit is not None:
                x, y = hit["uv"]
                a, b, _, d = face
                width, height = dist(a, b), dist(a, d)
                hit.update(signed_distance=hit["parameter"] * dist(origin, target),
                           margin=min(x * width, (1 - x) * width, y * height, (1 - y) * height),
                           within_target_leg=0 <= hit["parameter"] <= 1)
            hits.append(hit)
        return hits

    return dict(chart=chart, origins=(p, q), directions=(u, v), target=target,
                resolved=pair, reverse_to_distinct_origins=reverse,
                screen_near=cuts(stock[0]), screen_far=cuts(stock[1]),
                keyboard_slate=cuts([point(vertex) for vertex in virtual_slate]),
                registered_thing_face=cuts([point(vertex) for vertex in thing_face]))


def do_geometry(native, prior):
    eye = native["anatomy"]["A"]["anatomy"]["eye"]
    eye_origin = eye["origin"]
    pivot = native["anatomy"]["A"]["anatomy"]["sacral"]
    native_eye = {chart: row["anatomy"] for chart, row in native["anatomy"].items()}
    exact = {}
    for chart, row in native_eye.items():
        a, b = row["eye"], row["sacralRay"]
        exact[chart] = solve(a["origin"], a["direction"], b["origin"], b["direction"])
        assert exact[chart]["kind"] == "forward_hit"
        assert dist(exact[chart]["point"], row["cross"]) < EPS

    # Synthetic optical construction. This span is freely selected and is not
    # individual native anatomy or an optical ability requirement.
    half_baseline = .03
    origins = [add(eye_origin, (sign * half_baseline, 0, 0)) for sign in (-1, 1)]
    near, far = (finite_plane(native["stock"], i) for i in (0, 1))
    prior_receipt = prior["projection_first"]["purchase"]["filed"]
    automatic = prior_receipt["receiver"]["pivot"]
    receiver_face = prior_receipt["receiver"]["corners"]
    screen_sample = (3, 2.4, near[0][2])
    behind_screen = (3, 2.4, -.8)
    rows = {}
    for key, target in (("on_near_stock", screen_sample), ("virtual_over_across", behind_screen),
                        ("native_02_thing", automatic)):
        rows[key] = {}
        for chart, axes in (("A", (lambda x: x, lambda x: x)), ("B", (to_b, direction_b))):
            row = signed_row(origins, target, (near, far), native["slate"], receiver_face, axes, chart)
            assert all(hit is not None for hit in row["screen_near"])
            rows[key][chart] = row
        assert dist(rows[key]["A"]["target"], reverse_b(rows[key]["B"]["target"])) < EPS
        for a, b in zip(rows[key]["A"]["screen_near"], rows[key]["B"]["screen_near"]):
            assert dist(a["uv"], b["uv"]) < EPS
    assert all(hit["finite"] and abs(hit["parameter"] - 1) < EPS
               for hit in rows["on_near_stock"]["A"]["screen_near"])
    assert all(hit["finite"] and hit["parameter"] < 1
               for hit in rows["virtual_over_across"]["A"]["screen_near"])
    assert all(not hit["finite"] for hit in rows["native_02_thing"]["A"]["screen_near"])
    assert all(hit["finite"] and abs(hit["parameter"] - 1) < EPS
               for hit in rows["native_02_thing"]["A"]["registered_thing_face"])

    p, q = origins
    u, v = unit(sub(behind_screen, p)), unit(sub(behind_screen, q))
    bad = {
        "parallel": solve(p, (0, 0, 1), q, (0, 0, 1)),
        "skew": solve(p, u, q, unit(sub(add(behind_screen, (0, .02, 0)), q))),
        "behind": solve(p, times(u, -1), q, times(v, -1)),
        "mistaken_cross_charts": solve(p, u, to_b(q), direction_b(v)),
        "eye_tip_substituted_for_second_origin": solve(
            p, u, native["body_fittings"]["human-bearing"][0][1], v),
    }
    assert [value["kind"] for value in list(bad.values())[:4]] == ["parallel", "skew", "behind", "skew"]
    displaced = [add(vertex, (1.3, 0, 0)) for vertex in near]
    off = [ray_face(origin, behind_screen, displaced) for origin in origins]
    assert all(not hit["finite"] for hit in off)
    assert all(dist(result["point"], good["point"]) < EPS for result, good in
               zip(off, rows["virtual_over_across"]["A"]["screen_near"]))
    bad["withhold_screen"] = dict(upper_resolution=behind_screen, finite_screen_receipt=None)
    bad["displace_finite_screen"] = off

    hips = native["anatomy"]["A"]["hips"]
    prepared = hips["prepared"]
    centered = hips["centered"]
    assert abs(prepared["YT"][1] - prepared["XT"][1] - .05) < EPS
    assert abs(centered["YT"][1] - centered["XT"][1] - .05) < EPS
    assert dist(prepared["XT"], centered["XT"]) > 0
    head = native["head"]["point"]
    assert dist(head, eye_origin) > .05
    alternative = [head, eye_origin, centered["XT"], centered["YT"]]
    anatomical_trial = origins + [centered["XT"], centered["YT"]]
    candidate = dict(
        two_eyes_and_two_hips=dict(A=anatomical_trial, B=[to_b(p) for p in anatomical_trial],
                                    offices=["PRETEND ray origin", "PRETEND ray origin",
                                             "lower comparison landmark", "higher comparison landmark"]),
        FOR_Head_Eye_and_two_hips=dict(A=alternative, B=[to_b(p) for p in alternative],
                                        offices=["filed Head datum comparison", "filed Eye origin",
                                                 "lower comparison landmark", "higher comparison landmark"]),
        head_to_eye_separation=dist(head, eye_origin),
        upper_baseline=dist(origins[0], origins[1]),
        lower_baseline=dist(centered["XT"], centered["YT"]),
        upper_midpoint_to_lower_midpoint=sub(times(add(*origins), .5),
                                              times(add(centered["XT"], centered["YT"]), .5)),
        sacral_pivot=pivot, measured_identity_of_four=None,
        HERE_vs_PRETEND_partition=None,
        smallest_discrimination="Appoint the FOR Head's function and a signed second optical origin and target from the same model."
    )
    candidate_head = prior_receipt["head"]
    material_adverse = solve(eye_origin, eye["direction"], candidate_head["point"], candidate_head["direction"])
    assert material_adverse["kind"] == "skew" and max(material_adverse["parameters"]) < 0
    ideal = native["mathematical_screen"]["corners"]
    prepared_five = prior["projection_first"]["prepared_five"]
    five_screen_cuts = [ray_face(origin, prepared_five, ideal) for origin in origins]
    assert all(not hit["finite"] for hit in five_screen_cuts)
    candidate["filed_material_Head_alternative"] = {
        "reference": candidate_head, "Eye_to_material_Head_bearing_control": material_adverse,
        "PRETEND_FIVE_on_ideal_screen": five_screen_cuts, "mounted_FOR_Head_identity": None,
    }
    return dict(native_resolver=exact, source_Eye_and_Sacral_and_Light=native_eye,
                trial_origins=origins, trial_eye_halfspan=half_baseline, target_cases=rows,
                controls=bad, lower=hips, possible_FOUR=candidate,
                actual_two_eye_registration=None, chart_card_eye_references=native["registered_card_eye_sources"])


def plate(data):
    points = data["possible_FOUR"]
    rows = data["target_cases"]
    parts = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1000 800" role="img" '
             'aria-label="CR-165 four points, plan and elevation"><rect width="1000" height="800" fill="#f5f1e7"/>',
             '<g font-family="system-ui,sans-serif" fill="#172b35">']

    def label(x, y, value, size=14):
        parts.append(f'<text x="{x:.1f}" y="{y:.1f}" font-size="{size}">{escape(value)}</text>')

    def mark(p, view, name, color, dx=8, dy=-7):
        x, y = view(p)
        parts.append(f'<circle cx="{x:.2f}" cy="{y:.2f}" r="4" fill="{color}"/>')
        label(x+dx, y+dy, name, 12)

    def line(points, view, color, dash=""):
        coords = ' '.join(f'{x:.2f},{y:.2f}' for x,y in map(view, points))
        parts.append(f'<polyline points="{coords}" stroke="{color}" stroke-width="2" '
                     f'fill="none" stroke-dasharray="{dash}"/>')

    label(30, 48, "CR-165   FOUR points TOWARD HERE", 31)
    label(30, 76, "Fixed native A chart · PRETEND two-Eye rays · supported landmarks remain distinct", 15)
    for x in (26, 515):
        parts.append(f'<rect x="{x}" y="100" width="457" height="448" rx="9" fill="#fffdf6" stroke="#c6cabc"/>')

    label(46, 133, "Plan · OUT right, across up", 18)
    label(535, 133, "Elevation · OUT right, UP", 18)
    plan = lambda p: (116 + (p[2] + 3) * 125, 435 - (p[0] - 3) * 91)
    elevation = lambda p: (603 + (p[2] + 3) * 125, 507 - p[1] * 125)
    stock_z = rows["on_near_stock"]["A"]["target"][2]
    line([(1.8, 0, stock_z), (4.2, 0, stock_z)], plan, "#3a617b")
    line([(3, 1.5, stock_z), (3, 2.7, stock_z)], elevation, "#3a617b")
    label(331, 446, "Finite Screen")
    label(842, 341, "Screen")
    for project in (plan, elevation):
        for key, color, dash in (("on_near_stock", "#207265", ""),
                                 ("native_02_thing", "#a44c36", "6 4")):
            row = rows[key]["A"]
            for origin in row["origins"]:
                line([origin,row["target"]], project,color,dash)
            mark(row["target"], project, "Near hit" if key=="on_near_stock" else "/02 target",
                 color, 8, -10 if key=="on_near_stock" else -6)
            for cut in row["screen_near"]:
                if not cut["finite"]:
                    mark(cut["point"], project, "", color)
    a = points["FOR_Head_Eye_and_two_hips"]["A"]
    mark(a[0], elevation, "Head datum", "#614f7e", -51, 32)
    mark(a[1], elevation, "Eye", "#172b35", 8, -9)
    mark(a[2], elevation, "XT / YT", "#614f7e", 8, 23)
    mark(points["sacral_pivot"], elevation, "Sacral pivot", "#172b35", -65, 38)
    label(49, 512, "The /02 optical lines miss the finite Screen", 14)
    label(538, 512, "Upper and lower points have separate sources", 14)
    label(30, 581, "Upper and lower candidates · front view of the fixed body · same scale in both panels", 16)
    for position, key, title, colors in [
        (36, "two_eyes_and_two_hips", "Two trial Eyes and two Hips", ["#207265", "#207265", "#614f7e", "#614f7e"]),
        (526, "FOR_Head_Eye_and_two_hips", "Separate Head datum and Eye, with two Hips",
         ["#614f7e", "#172b35", "#614f7e", "#614f7e"]),
    ]:
        parts.append(f'<rect x="{position}" y="599" width="428" height="144" rx="9" fill="#fffdf6" stroke="#c6cabc"/>')
        label(position+12, 622, title, 14)
        front = lambda p: (position+205+(p[0]-3)*280, 646-(p[1]-1.63)*155)
        first, second, xt, yt = points[key]["A"]
        line([xt,yt], front, "#a4a1ae")
        mark(first, front, "Left Eye trial" if position==36 else "Head", colors[0], -96, 6 if position==36 else 20)
        mark(second, front, "Right Eye trial" if position==36 else "Eye", colors[1], 10, 5)
        mark(xt, front, "XT", colors[2], 10, 7)
        mark(yt, front, "YT", colors[3], -25, -7)
    label(30, 775, "Green  near-face comparison     ·     Rust  /02 receiver path     ·     Purple  Head or Hip landmarks", 14)
    return '\n'.join(parts + ['</g></svg>']) + '\n'


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for key in ("native", "prior", "guarded", "retained", "withdrawn", "output", "svg"):
        parser.add_argument(key, type=Path)
    files = parser.parse_args()
    native, prior, guarded, retained, withdrawn = (json.loads(getattr(files,key).read_text())
                                                   for key in ("native", "prior", "guarded", "retained", "withdrawn"))
    assert native["build"] == guarded["build"] == retained["build"] == withdrawn["build"]
    assert withdrawn["material_unchanged"] and withdrawn["distinct_existing_pair_unchanged"]
    assert withdrawn["revoked"] == "correct refusal"
    active = guarded["result"]
    phases = active["trace"]
    assert [row["turn"] for row in phases] == [0, 0, 0, 1, 1, 1, 1]
    assert guarded["otherOwnerRemainedAtEnteringStanding"]
    addresses = phases[4]["addressRows"]
    assert len(addresses) == 31 and addresses[0]["authored_head"]
    assert all(row["position"] is None for row in addresses[1:])
    assert all(row["transverse_letter_orientation"] is None for row in addresses)
    assert {row["marks"] for row in retained["retained"]} == {17, 31}
    assert all(row["incrementalDebit"] == 0 and row["exactReturnAndReload"] for row in retained["retained"])
    geometry = do_geometry(native, prior)
    geometry.update(build=native["build"], seal=native["seal"], motors=native["motors"],
                    conditionings=native["conditionings"],
                    ordinary=dict(phase_trace=phases, retained=retained["retained"],
                                  views=retained["witnesses"], withdrawal_control=withdrawn, other_owner_unchanged=True))
    files.output.write_text(json.dumps(geometry, ensure_ascii=False, indent=2) + '\n')
    files.svg.write_text(plate(geometry))


if __name__ == "__main__":
    main()
