"""Build signed DOWN, UP and A04 sections from existing source readers."""
import argparse
import json
import math
import sys
from pathlib import Path
from xml.sax.saxutils import escape

BASE = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(BASE / "cr165-four"))
import importlib.util

spec = importlib.util.spec_from_file_location("four_points", BASE / "cr165-four" / "construct.py")
four = importlib.util.module_from_spec(spec)
spec.loader.exec_module(four)
add, sub, dot, frame = four.add, four.sub, four.dot, four.frame
ray, intercept = four.ray, four.intercept
EPS = 1e-9


def make(native, gauge):
    point_b, direction_b, inverse_b = frame(native["chart_B_probe"])
    perch = native["perch"]
    eye = perch["optics"]["eye"]["from"]
    target = perch["eighth_reference"]
    down_origin = perch["origin"]
    landing = native["scene"]["six"]["origin"]
    rim = native["scene"]["six"]["shapes"][0]["points"]
    radius = math.dist(landing, rim[0])
    assert all(abs(math.dist(landing, p) - radius) < EPS for p in rim)
    seam = native["charts"]["A"]["sixth"]["screen"]["seam"]
    low, high = native["doll_bounds"]
    x0, y0, z0 = low
    x1, y1, _ = high
    face = [[x0, y0, z0], [x1, y0, z0], [x1, y1, z0], [x0, y1, z0]]
    doll_center = [(x0+x1)/2, (y0+y1)/2, z0]
    screen = native["charts"]["A"]["sixth"]["screen"]["corners"]
    steeling = native["charts"]["A"]["gauge"]["a04"]
    table = native["table"]["finished_table"]

    def chart_section(point, vector):
        def signed_path(start, end):
            p, q = point(start), point(end)
            delta = sub(q, p)
            up = dot(delta, vector([0, 1, 0]))
            return {"FROM": p, "TOWARD": q, "delta": delta, "direction": ray(p, q)["direction"],
                    "UP": up, "chord": math.hypot(*delta),
                    "elevation": math.degrees(math.atan2(up, math.sqrt(max(0, dot(delta, delta) - up**2))))}

        path_up = signed_path(eye, target)
        path_down = signed_path(down_origin, landing)
        doll_trial = signed_path(eye, doll_center)
        doll_face = list(map(point, face))
        screen_face = list(map(point, screen))
        up_ray = ray(path_up["FROM"], path_up["TOWARD"])
        doll_ray = ray(doll_trial["FROM"], doll_trial["TOWARD"])
        doll_far = intercept(doll_ray, list(map(point, perch["eighth"])))
        doll_cut = intercept(up_ray, doll_face)
        if doll_far.get("point"):
            doll_far["target_residual"] = math.dist(doll_far["point"], point(target))
        return {
            "DOWN": {**path_down, "fixed_seat": point(perch["groundward"]["seat"]),
                     "landing_radius": radius, "principal": "SIX Landinging rim and center",
                     "ground_center_hit": 0.0, "finite_Screen_probe": intercept(ray(path_down["FROM"], path_down["TOWARD"]), screen_face)},
            "UP": {**path_up, "principal": "EIGHTH opening as read in NINTH",
                   "perch_to_same_target_comparison": signed_path(down_origin, target),
                   "near_far_eighth": [intercept(up_ray, list(map(point, corners)))
                                       for corners in [*perch["aperture"], perch["eighth"]]],
                   "Doll_face_probe": doll_cut},
            "Doll": {**doll_trial, "face": doll_face, "native_bounds_corners": list(map(point, [low, high])),
                     "finite_front_at_aim": intercept(doll_ray, doll_face), "continue_to_eighth": doll_far,
                     "local_axes": [vector(p) for p in ([1,0,0],[0,1,0],[0,0,1])],
                     "front_lower_corner": point(face[0]), "front_upper_right": point(face[2]),
                     "front_U_range": [0, x1-x0], "front_V_range": [0, y1-y0],
                     "actual_attachment": None, "same_occurrence_optical_mount": None},
            "seam": point(seam), "screen": screen_face,
            "historical_DOWN": signed_path(*native["inherited_upper"]["down_for_regarding"]),
            "gauge_frame": {"origin": point(table), "U": vector([1,0,0]), "V": vector([0,0,-1]),
                            "normal": vector([0,1,0])},
        }

    a = chart_section(lambda x: x, lambda x: x)
    b = chart_section(point_b, direction_b)
    assert a["UP"]["Doll_face_probe"]["case"] == "outside finite face"
    assert a["Doll"]["finite_front_at_aim"]["case"] == "inside finite face"
    assert a["Doll"]["continue_to_eighth"]["target_residual"] > EPS
    for name in ("UP", "DOWN", "Doll", "historical_DOWN"):
        assert math.dist(a[name]["FROM"], inverse_b(b[name]["FROM"])) < EPS
        assert math.dist(a[name]["TOWARD"], inverse_b(b[name]["TOWARD"])) < EPS

    live_a, live_b = (native["charts"][chart]["ordinary_airiness"] for chart in ("A", "B"))
    if live_a:
        assert live_b
        for kind in ("down", "up"):
            for key in ("from", "toward"):
                assert math.dist(live_a[kind][key], inverse_b(live_b[kind][key])) < EPS
        cut_a, cut_b = (view["up"]["direct_cut"] for view in (live_a, live_b))
        assert not cut_a["finite"] and abs(cut_a["margin"] - cut_b["margin"]) < EPS
        assert math.dist(cut_a["point"], inverse_b(cut_b["point"])) < EPS

    matched = []
    for native_address, gauge_row in zip(steeling["addresses"], gauge["rows"], strict=True):
        overlay = gauge_row["native"]
        assert overlay["address"] == native_address["address"]
        assert abs(overlay["angle"] - native_address["degrees"]) < EPS
        for sample, display in zip(native_address["samples"], overlay["readings"], strict=True):
            x, y, z = sample
            assert abs(x - 15) < EPS
            assert math.dist(add(table, [z,0,-y]), display["toward"]) < EPS
        matched.append({"address": native_address["address"], "steeling": native_address,
                        "Table_A": overlay, "Table_B_reference": point_b(overlay["reference"]),
                        "Table_B_samples": [point_b(r["toward"]) for r in overlay["readings"]],
                        "pivot_15": gauge_row["pivoted"], "exact_return": gauge_row["restored"] == overlay})
    return {
        "build": native["build"], "native_sources": native, "A": a, "B": b,
        "gauge": {"office": gauge["id"], "source": gauge["custody"], "matched": matched,
                  "selected": matched[12], "return_stock": gauge["returnInspection"], "actual_receipt": None,
                  "historical_TOY_separate_from_A04": True, "fitted_A04_to_material": None,
                  "A04_after_attentional_restore": 12},
        "authority": {"physical_move": None, "new_material_debit": 0, "TURN_before": 0, "TURN_after": 0},
    }


def draw_plate(path, result):
    a = result["A"]
    svg = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1140 738" role="img" aria-labelledby="title">',
           '<title id="title">NINTH Perch and particular Gauge return, signed Chart A</title>',
           '<style>text{font:14px sans-serif;fill:#23383b}.title{font:bold 28px sans-serif}.head{font:bold 18px sans-serif}.adverse{fill:#93432d}</style>',
           '<rect width="1140" height="738" fill="#f2eee3"/>']

    def label(x, y, value, style=""):
        svg.append(f'<text x="{x}" y="{y}" class="{style}">{escape(value)}</text>')

    def panel(x, y, title, description, height=318):
        svg.append(f'<rect x="{x}" y="{y}" width="538" height="{height}" rx="12" fill="#fffdf8" stroke="#ddd9cb"/>')
        label(x+20, y+32, title, "head")
        label(x+20, y+54, description)

    def draw(project, points, color="#12665e", dash="", width=2):
        coords = " ".join(f"{x:.2f},{y:.2f}" for x,y in map(project,points))
        svg.append(f'<polyline points="{coords}" fill="none" stroke="{color}" stroke-width="{width}" stroke-dasharray="{dash}"/>')

    def mark(project, point, value, dx=8, dy=-8, color="#12665e"):
        x, y = project(point)
        svg.append(f'<circle cx="{x:.2f}" cy="{y:.2f}" r="4" fill="{color}"/>')
        if value:
            label(x+dx,y+dy,value)

    label(22, 42, "THIS ONE OSCILLATIONING AIRINESS GAUGE", "title")
    label(23, 70, "Bill Green XXVI · NINTH Perch · Chart A / EX-TENT")
    panel(22, 94, "Two directed Regardings", "+Z right, +Y up · projection along X", 590)
    section = lambda p: (91 + 70*(p[2]+3.0), 595 - 47*p[1])
    down, upper, trial = (a[k] for k in ("DOWN", "UP", "Doll"))
    draw(section, [down["FROM"], down["TOWARD"]])
    draw(section, [upper["FROM"], upper["TOWARD"]], "#467099")
    draw(section, [trial["FROM"], trial["TOWARD"]], "#93432d", "6 4")
    draw(section, [a["screen"][0], a["screen"][3]], "#9aa195")
    mark(section, down["FROM"], "NINTH readable datum")
    mark(section, down["TOWARD"], "SIX Landinging", dy=21)
    mark(section, down["fixed_seat"], "Fixed Seat", dy=19)
    mark(section, upper["FROM"], "Eye", dy=-9)
    mark(section, upper["TOWARD"], "EIGHTH", color="#467099")
    mark(section, trial["TOWARD"], "Doll face center trial", dx=13, dy=17, color="#93432d")
    mark(section, a["seam"], "Working S-E-A-M", dx=10, dy=15, color="#5c726c")
    label(42, 652, "Doll housing is a separate PRETEND reference. Mounted relation open.")

    panel(580, 94, "WHERE WITHIN on THREE’s fixed arc", "Table U = +X, V = −Z · A04 address 12 of 0–24", 352)
    gauge = result["gauge"]["matched"]
    colors = ["#93432d", "#12665e", "#467099"]
    plan = lambda p: (698 + 103*(p[0]-6), 374 + 91*(p[2]+2))
    for i, color in enumerate(colors):
        draw(plan, [row["Table_A"]["readings"][i]["toward"] for row in gauge], color)
    chosen = result["gauge"]["selected"]["Table_A"]
    center = a["gauge_frame"]["origin"]
    draw(plan, [center, chosen["readings"][2]["toward"]], "#818e87", "5 3")
    mark(plan, center, "Table origin", dx=-64, dy=21)
    for i, (row, tag, color) in enumerate(zip(chosen["readings"], ["FOUR −.5", "SIX 0", "EIGHT +.5"], colors, strict=True)):
        mark(plan, row["toward"], tag, dx=16, dy=[8,5,0][i], color=color)
    label(601, 420, "Same angular address and fixed reference under pivot and Return.")

    panel(580, 465, "Doll extremity in its own face", "Native rectangular housing · finite U/V · z = −1.15", 219)
    doll = a["Doll"]
    p0 = doll["face"][0]
    face = lambda p: (813 + 278*(p[0]-p0[0]), 628 - 278*(p[1]-p0[1]))
    draw(face, doll["face"] + doll["face"][:1], "#467099")
    mark(face, doll["TOWARD"], "Aim to face center")
    mark(face, doll["front_upper_right"], "U = .25, V = .25", dx=8,dy=-5)
    label(601, 655, "Native Eye → EIGHTH misses the Doll face. The axes and fit are separate.", "adverse")
    label(24, 717, "The signed Gauge may disclose contact. Material acquisition, installed sensing and consequential TURN remain held.")
    svg.append("</svg>")
    path.write_text("\n".join(svg)+"\n")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("native", "gauge", "output"):
        parser.add_argument(name, type=Path)
    parser.add_argument("--browser-readback", action="append", type=Path, default=[])
    args = parser.parse_args()
    result = make(json.loads(args.native.read_text()), json.loads(args.gauge.read_text()))
    result["browser_readbacks"] = [json.loads(path.read_text()) for path in args.browser_readback]
    args.output.mkdir(parents=True, exist_ok=True)
    (args.output/"evidence.json").write_text(json.dumps(result, indent=2, sort_keys=True)+"\n")
    draw_plate(args.output/"sections.svg", result)


if __name__ == "__main__":
    main()
