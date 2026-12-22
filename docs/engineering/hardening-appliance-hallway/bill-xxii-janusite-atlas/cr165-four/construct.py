"""Generate the CR-165 forward construction in both signed charts."""
import argparse
import csv
import json
import math
import sys
from pathlib import Path
from xml.sax.saxutils import escape

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "cr164-ground"))
from construct import add, cross, dot, frame, scale, sub, unit

EPS = 1e-9


def ray(origin, target):
    return {"origin": origin, "direction": unit(sub(target, origin))}


def closest(first, second):
    p, u = first["origin"], first["direction"]
    q, v = second["origin"], second["direction"]
    w = sub(q, p)
    n = cross(u, v)
    det = dot(n, n)
    if det <= EPS:
        return {"case": "parallel or coincident", "parameters": None, "point": None,
                "residual": math.hypot(*cross(w, u))}
    t, s = dot(cross(w, v), n) / det, dot(cross(w, u), n) / det
    near = add(p, scale(u, t)), add(q, scale(v, s))
    residual = math.dist(*near)
    case = "skew" if residual > EPS else "forward" if min(t, s) >= 0 else "behind origin"
    return {"case": case, "parameters": [t, s], "closest_points": near,
            "point": near[0] if case == "forward" else None, "residual": residual}


def intercept(r, corners):
    a, b, _, d = corners
    u, v = sub(b, a), sub(d, a)
    n = unit(cross(u, v))
    incidence = dot(n, r["direction"])
    distance = dot(n, sub(a, r["origin"]))
    if abs(incidence) <= EPS:
        return {"case": "parallel or coplanar", "parameter": None, "signed_plane_distance": -distance}
    t = distance / incidence
    point = add(r["origin"], scale(r["direction"], t))
    rel = sub(point, a)
    x, y = dot(rel, u) / dot(u, u), dot(rel, v) / dot(v, v)
    margin = min(x * math.hypot(*u), (1 - x) * math.hypot(*u),
                 y * math.hypot(*v), (1 - y) * math.hypot(*v))
    case = "behind origin" if t < -EPS else "inside finite face" if margin >= -EPS else "outside finite face"
    return {"case": case, "parameter": t, "point": point, "uv": [x, y], "margin": margin,
            "signed_incidence": incidence, "on_plane_residual": dot(n, rel)}


def account(native):
    point_b, vector_b, inverse_b = frame(native["chart_B_probe"])
    body = native["body"]["A"]
    screen = native["upper"]["screen"]["corners"]
    screen_point = native["upper"]["screen"]["eye_cut"]["point"]
    five = native["upper"]["specific_thing"]
    centered = native["lower"]["A"]["hips"]["centered"]
    x_axis = unit(sub(native["native_human_bearing"][1][0], native["native_human_bearing"][1][-1]))
    origin = body["eye"]["origin"]
    # Drawing width supplies orientation only. Trial spread is chosen explicitly.
    left, right = add(origin, scale(x_axis, -0.032)), add(origin, scale(x_axis, 0.032))
    toward_screen = [ray(left, screen_point), ray(right, screen_point)]
    toward_five = [ray(left, five), ray(right, five)]
    skew = {**toward_screen[1], "origin": add(right, [0, 0.02, 0])}
    parallel = [{"origin": left, "direction": body["eye"]["direction"]},
                {"origin": right, "direction": body["eye"]["direction"]}]
    backwards = [{**r, "direction": scale(r["direction"], -1)} for r in toward_screen]
    head = native["head"]
    head_ray = {"origin": head["toe"], "direction": head["frame"]["basis"][0]}
    named = {"two_Eyes_to_screen": toward_screen, "two_Eyes_to_FIVE": toward_five,
             "parallel": parallel, "skew_right_up_0_02": [toward_screen[0], skew],
             "both_reversed": backwards, "native_Eye_and_Sacral": [body["eye"], body["sacralRay"]],
             "native_Eye_and_FOR_Head": [body["eye"], head_ray]}

    def signed(chart):
        point = point_b if chart == "B" else lambda v: v
        vector = vector_b if chart == "B" else lambda v: v
        corners = list(map(point, screen))

        def convert(r):
            return {"origin": point(r["origin"]), "direction": vector(r["direction"])}

        cases = {}
        for name, rays in named.items():
            pair = list(map(convert, rays))
            cases[name] = {"rays": pair, "resolution": closest(*pair),
                           "screen_intercepts": [intercept(r, corners) for r in pair]}
        # A targetless pair lacks a 3D comparison when the second origin is withheld.
        sole = convert(toward_screen[0])
        shifted = [add(p, vector([2.25, 0, 0])) for p in corners]
        return {"screen_corners": corners, "SCREEN_target": point(screen_point), "FIVE_target": point(five),
                "cases": cases, "single_origin_control": {"ray": sole, "2D_intercept": intercept(sole, corners),
                                                           "two_ray_resolution": None},
                "shifted_screen_control": {"offset": vector([2.25, 0, 0]),
                                            "hits": [intercept(r, shifted) for r in cases["two_Eyes_to_screen"]["rays"]]},
                "light_independent": {"ray": convert(body["light"]),
                                       "screen_intercept": intercept(convert(body["light"]), corners),
                                       "human_directed_return": None},
                "root": {"seat": point(body["seat"]), "sacral": point(body["sacral"]),
                         "XT": point(centered["XT"]), "YT": point(centered["YT"])},
                "upper_outline": list(map(point, native["native_human_bearing"][1])),
                "term_head": {"cut_reference": point(head["toe"]), "ray": convert(head_ray),
                              "acquired_head_in_this_fixture": None}}

    a, b = signed("A"), signed("B")
    for name in named:
        ar, br = a["cases"][name]["resolution"], b["cases"][name]["resolution"]
        assert ar["case"] == br["case"] and abs(ar["residual"] - br["residual"]) < EPS
        if ar["point"] is not None:
            assert math.dist(ar["point"], inverse_b(br["point"])) < EPS
        for ah, bh in zip(a["cases"][name]["screen_intercepts"], b["cases"][name]["screen_intercepts"], strict=True):
            assert ah["case"] == bh["case"]
            if ah["parameter"] is not None:
                assert abs(ah["margin"] - bh["margin"]) < EPS
    assert math.dist(a["cases"]["native_Eye_and_Sacral"]["resolution"]["point"], body["cross"]) < EPS
    assert all(h["case"] == "outside finite face" for h in a["cases"]["two_Eyes_to_FIVE"]["screen_intercepts"])
    assert a["cases"]["skew_right_up_0_02"]["resolution"]["case"] == "skew"
    assert a["cases"]["both_reversed"]["resolution"]["case"] == "behind origin"

    offset = native["lower"]["A"]["offsets"]["modes"]["applied"]
    comparison = offset["steps"][0]
    return {"build": native["build"], "native_control": native, "signed_A": a, "signed_B": b,
            "trial": {"eye_separation": math.dist(left, right), "mounted_eye_pair": None,
                      "basis": x_axis, "drawn_transverse_endpoints": native["native_human_bearing"][1],
                      "FOR_Head": head, "HALF_FOR_HERE": "registered frame and anticipatory references",
                      "HALF_FOR_PRETENDING": "aimed rays and deliberately displaced finite controls",
                      "seat_and_sacral_during_offset": [body["seat"], body["sacral"]],
                      "first_offset": comparison, "mounted_lower_to_upper": None},
            "alternatives": {
                "two_Eyes_two_Hips": ["left eye ray origin", "right eye ray origin",
                                      "XT readiness endpoint", "YT readiness endpoint"],
                "Eye_FOR_Head_two_Hips": ["native Eye ray origin", "material Head leading toe",
                                         "XT readiness endpoint", "YT readiness endpoint"],
                "falsifier": ("A signed same-body second origin and bearing that resolve one finite target, "
                              "plus an independently identified FOR Head registration and phase."),
            }}


def cards(path, native):
    signed_b, _, _ = frame(native["chart_B_probe"])
    with path.open("w", newline="") as file:
        fields = ["ordinal", "A Face", "B Face", "A WEDGING office", "B WEDGING office",
                  "A FROM and TOWARD", "B FROM and TOWARD", "A/B supporting office",
                  "A/B previous", "A/B read-only transition", "refusal and unbound binding"]
        writer = csv.DictWriter(file, fields, lineterminator="\n")
        writer.writeheader()
        for i, (a, b) in enumerate(zip(native["courses"]["A"], native["courses"]["B"], strict=True)):
            assert all(row["motor_turn"] is None for row in (a, b))
            writer.writerow(dict(zip(fields, [
                i, a["face"]["id"], b["face"]["id"], a["face"]["office"], b["face"]["office"],
                json.dumps(a["first_path_endpoints"]), json.dumps(list(map(signed_b, b["first_path_endpoints"]))),
                f'{a["face"]["title"]} / {b["face"]["title"]}; retain Seat, Sacral and counterpart references',
                f'{a["previous"] or "ROOT"} / {b["previous"] or "ROOT"}',
                f'PRETEND next → {i + 1}; no Theatre TURN' if i < 9 else 'next refused; NINTH remains available',
                f'{a["face"]["standing"]}; {b["face"]["office"]}; fitted connection and consequential TURN require separate authority',
            ], strict=True)))


def plate(path, result):
    a = result["signed_A"]
    eyed = a["cases"]["two_Eyes_to_screen"]
    beyond = a["cases"]["two_Eyes_to_FIVE"]
    left, right = [r["origin"] for r in eyed["rays"]]
    eye_target, five = a["SCREEN_target"], a["FIVE_target"]
    root = a["root"]
    svg = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1160 824" role="img" aria-labelledby="h">',
           '<title id="h">CR-165 signed upper and lower WEDGING from ROOT</title>',
           '<style>text{font:14px sans-serif;fill:#293939}.title{font:bold 28px sans-serif}.head{font:bold 18px sans-serif}.adverse{fill:#973d2e}</style>',
           '<rect width="1160" height="824" fill="#f2efe7"/>']

    def label(x, y, string, style=""):
        svg.append(f'<text x="{x}" y="{y}" class="{style}">{escape(string)}</text>')

    def panel(x, y, title, note):
        svg.append(f'<rect x="{x}" y="{y}" width="550" height="341" rx="12" fill="#fffdf7" stroke="#e1dfd1"/>')
        label(x + 20, y + 31, title, "head")
        label(x + 20, y + 54, note)

    def draw(projection, points, color, dash=""):
        corners = " ".join(f"{x:.2f},{y:.2f}" for x, y in map(projection, points))
        svg.append(f'<polyline points="{corners}" stroke="{color}" stroke-width="2" fill="none" stroke-dasharray="{dash}"/>')

    def mark(projection, p, tag, dx=6, dy=-8, color="#12655d"):
        x, y = projection(p)
        svg.append(f'<circle cx="{x:.2f}" cy="{y:.2f}" r="4" fill="{color}"/>')
        if tag:
            label(x + dx, y + dy, tag)

    label(24, 45, "FOUR points standing in Relationing", "title")
    label(26, 72, "Bill Green XXVI · Forward comparison from ROOT · Chart A · EX-TENT")
    panel(22, 94, "Upper WEDGING in plan", "+X right · +Z up")
    plan = lambda p: (79 + 66 * (p[0] - 1), 388 - 71 * (p[2] + 3))
    draw(plan, a["screen_corners"][:2], "#83978b")
    for start in (left, right):
        draw(plan, [start, eye_target], "#12655d")
        draw(plan, [start, five], "#973d2e", "5 4")
    mark(plan, eye_target, "Screen")
    mark(plan, five, "FIVE", dx=-30, dy=-9, color="#973d2e")
    mark(plan, left, "Trial Eye pair", dx=-91, dy=-4)
    mark(plan, a["term_head"]["cut_reference"], "FOR Head toe", dy=-8, color="#52729a")
    for h in beyond["screen_intercepts"]:
        mark(plan, h["point"], "", color="#973d2e")
    label(44, 415, "Rays to FIVE converge beyond Screen, outside its finite bounds.", "adverse")

    panel(586, 94, "Upper WEDGING in elevation", "Section looking along +X · +Z right · +Y up")
    elevation = lambda p: (655 + 145 * (p[2] + 3.2), 403 - 34 * (p[1] + 1.6))
    draw(elevation, [a["screen_corners"][1], a["screen_corners"][2]], "#83978b")
    draw(elevation, [left, eye_target], "#12655d")
    draw(elevation, [left, five], "#973d2e", "5 4")
    mark(elevation, eye_target, "Eye intercept", dx=10, dy=18)
    mark(elevation, five, "FIVE", dx=-12, dy=-9, color="#973d2e")
    cross_at = a["cases"]["native_Eye_and_Sacral"]["resolution"]["point"]
    draw(elevation, [root["sacral"], cross_at], "#52729a")
    mark(elevation, root["sacral"], "Sacral")
    mark(elevation, cross_at, "Native Eye/Sacral resolution", dy=-13)
    label(607, 415, "Native Eye/Sacral resolution is in front of the Eye, before Screen.")

    panel(22, 452, "Lower WEDGING from ROOT", "Signed X–Y elevation · vertical scale expanded")
    lower = lambda p: (282 + 450 * (p[0] - 3), 733 - 490 * (p[1] - 1))
    draw(lower, [root["XT"], root["sacral"], root["YT"], root["XT"]], "#12655d")
    draw(lower, [root["seat"], root["sacral"]], "#52729a")
    for key in ("Seat", "Sacral", "XT", "YT"):
        mark(lower, root[key.lower() if key in ("Seat", "Sacral") else key], key)
    label(44, 770, "Centered trial keeps YT +.050 above XT on the signed UP axis.")

    panel(586, 452, "Screen face and out-of-bounds incidence", "Finite face in u/v coordinates · u right and v down")
    uv = lambda p: (646 + 230 * p[0], 585 + 127 * p[1])
    draw(uv, [[0, 0], [1, 0], [1, 1], [0, 1], [0, 0]], "#83978b")
    mark(uv, eyed["screen_intercepts"][0]["uv"], "Two-Eye Screen hit")
    mark(uv, beyond["screen_intercepts"][0]["uv"], "FIVE rays", dx=-65, dy=-7, color="#973d2e")
    mark(uv, a["light_independent"]["screen_intercept"]["uv"], "Independent Light", dx=-86, dy=21, color="#973d2e")
    label(608, 770, "Separate optical rays, material FOR Head and positioned root.")
    svg.append("</svg>")
    path.write_text("\n".join(svg) + "\n")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("native", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    native = json.loads(args.native.read_text())
    result = account(native)
    args.output.mkdir(parents=True, exist_ok=True)
    (args.output / "evidence.json").write_text(json.dumps(result, indent=2, sort_keys=True) + "\n")
    cards(args.output / "motor-cards.csv", native)
    plate(args.output / "sections.svg", result)


if __name__ == "__main__":
    main()
