"""Rebuild the signed COB reach and matched Keyboard Slate controls."""
import argparse
import json
import math
import sys
from pathlib import Path
from xml.sax.saxutils import escape

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "cr164-ground"))
from construct import add, cross, dot, frame, plane_cut, scale, sub, unit


def lerp(a, b, t):
    return add(a, scale(sub(b, a), t))


def components(origin, endpoint, out, up):
    delta = sub(endpoint, origin)
    across = unit(cross(up, out))
    horizontal = unit(sub(out, scale(up, dot(out, up))))
    return {"origin": origin, "endpoint": endpoint, "delta": delta,
            "signed_OUT": dot(delta, out), "transverse_ACROSS": dot(delta, across),
            "horizontal_OUT": dot(delta, horizontal), "vertical_UP": dot(delta, up),
            "endpoint_chord": math.hypot(*delta)}


def cubic(controls, t):
    a, b, c, d = controls
    s = 1 - t
    point = add(add(scale(a, s**3), scale(b, 3*s*s*t)), add(scale(c, 3*s*t*t), scale(d, t**3)))
    tangent = add(add(scale(sub(b, a), 3*s*s), scale(sub(c, b), 6*s*t)), scale(sub(d, c), 3*t*t))
    return point, unit(tangent)


def station(control, widths, t):
    point, tangent = cubic(control, t)
    lateral = unit(cross([0, 1, 0], tangent))
    vertical = cross(tangent, lateral)
    radius = (widths[0] + t * (widths[1] - widths[0])) / 2
    corners = [add(point, add(scale(lateral, side * radius), scale(vertical, height * 0.05)))
               for side, height in [(-1, -1), (1, -1), (1, 1), (-1, 1)]]
    return {"center": point, "tangent": tangent, "corners": corners}


def clearance(previous, ground):
    leaf = previous["leaves"]["issuing"]
    curved = leaf["controls"]
    start, end = curved[0], curved[-1]
    chord = [start, lerp(start, end, 1 / 3), lerp(start, end, 2 / 3), end]
    a, b, c, d = previous["native"]["charts"]["A"]["cage"]["slate"]["corners"]
    u, v = sub(b, a), sub(d, a)
    normal = unit(cross(u, v))

    def hit(p, direction):
        relative = sub(p, a)
        s, t = dot(relative, u) / dot(u, u), dot(relative, v) / dot(v, v)
        margin = min(s * math.hypot(*u), (1-s) * math.hypot(*u),
                     t * math.hypot(*v), (1-t) * math.hypot(*v))
        return {"point": p, "uv": [s, t], "edge_margin": margin,
                "incidence_cosine": dot(normal, direction), "signed_depth": dot(normal, relative)}

    cases = []
    for amount in (0, 0.5, 1):
        control = [lerp(start, end, amount) for start, end in zip(chord, curved, strict=True)]
        assert control[0] == start and control[-1] == end
        low, high = 0., 1.
        for _ in range(55):
            middle = (low + high) / 2
            if dot(normal, sub(cubic(control, middle)[0], a)) < 0:
                low = middle
            else:
                high = middle
        t = (low + high) / 2
        point, tangent = cubic(control, t)
        stations = [station(control, leaf["widths"], i / 64) for i in range(65)]
        rails = []
        for i in range(4):
            for left, right in zip(stations[:-1], stations[1:], strict=True):
                x, y = left["corners"][i], right["corners"][i]
                cut = plane_cut([x, y], a, normal)
                if 0 <= cut["parameter"] <= 1:
                    rails.append(hit(cut["point"], unit(sub(y, x))))
                    break
        assert len(rails) == 4
        developed = sum(math.dist(x["center"], y["center"])
                        for x, y in zip(stations[:-1], stations[1:], strict=True))
        cases.append({"control_fraction": amount, "control_points": control,
                      "center_hit": hit(point, tangent), "center_parameter": t,
                      "section_at_center_hit": station(control, leaf["widths"], t),
                      "rails_64_segments": rails, "chord_length": math.dist(start, end),
                      "developed_64_segment_length": developed})
    gain = cases[2]["center_hit"]["edge_margin"] - cases[0]["center_hit"]["edge_margin"]
    assert abs(gain - 0.12474278756556) < 1e-9
    assert sum(rail["edge_margin"] < 0 for rail in cases[-1]["rails_64_segments"]) == 2
    return {"cases": cases, "edge_clearance_gain": gain, "gain_minus_point_125": gain - 0.125,
            "keyboard": [a, b, c, d], "prior_slit": ground["clearance"]["XXVI"]["slit_retested_margin"],
            "seat_back_finite_stock_controls": ground["clearance"]["Gobbs_native_matching_fixture"]}


def measure(native, previous, ground):
    b_first = {row["chart"]: row for row in native["orders"]["B_first"]}
    a_first = {row["chart"]: row for row in native["orders"]["A_first"]}
    assert b_first == a_first
    for row in b_first.values():
        assert row["directed_hailing_without_offer"] == ["ok", None]
        assert row["stored_offer_without_acquired_file"] == "unavailable"
        assert row["raw_receiving_without_grant"] is None and row["purchased"] is None
        assert row["reference_NINTH"]["physical_receipt"] is None
    body = native["bodily"]
    out, up = unit(native["axes"]["out"]), native["ground"]["normal"]
    center, endpoint = body["pointing"]["outComparison"]
    point_b, direction_b, inverse_b = frame(b_first["B"]["chart_probe"])
    pairs = {
        "Cross_to_terminal": [center, endpoint], "Seat_to_terminal": [body["seat"], endpoint],
        "Post_foot_to_terminal": [body["foot"], endpoint], "Cross_to_display_body": [center, body["cob"]],
        "structural_Table_to_display_body": [body["table"], body["cob"]],
        "display_body_to_key": [body["cob"], body["a"][-1]],
    }
    readings = {}
    for label, (start, end) in pairs.items():
        a = components(start, end, out, up)
        b = components(point_b(start), point_b(end), direction_b(out), direction_b(up))
        assert abs(a["signed_OUT"] - b["signed_OUT"]) < 1e-9
        assert max(math.dist(p, inverse_b(point_b(p))) for p in (start, end)) < 1e-9
        readings[label] = {"A": a, "B": b, "return_A": components(end, start, out, up),
                           "return_B": components(point_b(end), point_b(start), direction_b(out), direction_b(up))}
    selected = ground["ground_first"]["selected"]
    ordinary = b_first["A"]["wedging"]
    planes = {}
    for name, foot, normal, corners in [
        ("XXVI_W1", selected["ground_intersection"], selected["plane"]["normal"], selected["plane"]["corners"]),
        ("ordinary_ROOMING_01", ordinary["points"][2], ordinary["normal"], ordinary["plane"]),
    ]:
        incidence = dot(normal, out)
        cut = plane_cut([center, endpoint], foot, normal) if abs(incidence) > 1e-9 else None
        planes[name] = {"foot_A": foot, "normal_A": normal, "corners_A": corners,
                        "corners_B": list(map(point_b, corners)), "OUT_dot_normal": incidence, "cut": cut,
                        "segment_intersects": cut is not None and 0 <= cut["parameter"] <= 1,
                        "distances": [dot(normal, sub(p, foot)) for p in (center, endpoint, body["cob"])]}
    filed = native["constitutional_cob"]
    filed_origin = native["ground"]["center"]
    filed_bearing = unit(filed["bearing"])
    filed_center = filed["point"]
    span = [[dot(sub(p, filed_origin), filed_bearing) for p in path] for path in filed["paths"]]
    constitutional = {
        "source_address": filed["registeredAddress"], "source_status": filed["standing"],
        "A_bearing": filed_bearing, "B_bearing": direction_b(filed_bearing),
        "A_ground": components(filed_origin, filed_center, filed_bearing, up),
        "B_ground": components(point_b(filed_origin), point_b(filed_center), direction_b(filed_bearing), direction_b(up)),
        "A_seat": components(body["seat"], filed_center, filed_bearing, up),
        "out_ranges_by_filed_outline": [[min(values), max(values)] for values in span],
        "out_range": [min(map(min, span)), max(map(max, span))],
        "outline_points_per_path": list(map(len, span)),
    }
    assert abs(constitutional["A_ground"]["signed_OUT"] - 4.5) < 1e-9
    return {
        "constitutional_fixture": constitutional,
        "build": native["build"], "authority": "28b7ee3cbc36a21b0a03bb81f0d9549bcc3436cb",
        "source_geometry_revision": native["source_revision"], "units": "EX-TENT",
        "A_axes": {"OUT": out, "UP": up, "ACROSS": unit(cross(up, out))},
        "B_axes": {"OUT": direction_b(out), "UP": direction_b(up), "ACROSS": direction_b(unit(cross(up, out)))},
        "native_source": body["pointing"]["source"], "references": native["references"],
        "measurements": readings, "wedging": planes, "leaf_and_stock": clearance(previous, ground),
        "physical": {"COB_mount": None, "finite_extremity": None, "survey_uncertainty": None,
                     "physical_OUT_extent": None, "developed_COB_passage": None,
                     "smallest_missing": "Signed mounted TENTH S-E-A-M to COB transform and finite tip or face."},
        "ordinary": {"executed_orders": ["B → A", "A → B"], "exact_read_return": True,
                     "standings": b_first, "owner_writes": 0, "TURN_before": 0, "TURN_after": 0,
                     "new_material_debit": 0, "accepted_live_relationing": None,
                     "reverse_live_hailing": None, "established_wedding_ring": None},
        "prior_Gallery": "0a9b73f27401694f678b5ef028c6af7d3745424e",
    }


def plate(path, result):
    svg = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1130 594" role="img" aria-labelledby="title">',
           '<title id="title">COB signed OUT reach and finite Keyboard Slate crossings</title>',
           '<style>text{font:15px sans-serif;fill:#263838}.heading{font:bold 28px sans-serif}.sub{font:bold 18px sans-serif}.warn{fill:#985036}</style>',
           '<defs><marker id="tip" markerWidth="8" markerHeight="8" refX="6" refY="3" orient="auto"><path d="M0 0 L6 3 L0 6" fill="none" stroke="#12655d"/></marker></defs>',
           '<rect width="1130" height="594" fill="#f1eee6"/><rect x="22" y="100" width="525" height="440" rx="12" fill="#fffdf7"/><rect x="564" y="100" width="544" height="440" rx="12" fill="#fffdf7"/>']

    def label(x, y, text, css=""):
        svg.append(f'<text x="{x}" y="{y}" class="{css}">{escape(text)}</text>')

    def line(a, b, color="#12655d", dash="", arrow=False):
        marker = ' marker-end="url(#tip)"' if arrow else ""
        svg.append(f'<line x1="{a[0]}" y1="{a[1]}" x2="{b[0]}" y2="{b[1]}" stroke="{color}" stroke-width="2.4" stroke-dasharray="{dash}"{marker}/>')

    def mark(x, y, color="#12655d"):
        svg.append(f'<circle cx="{x:.2f}" cy="{y:.2f}" r="5" fill="{color}"/>')

    label(25, 43, "COB standing OUT FROM HERE", "heading")
    label(25, 73, f"A ROUND ABOUT · Bill Green XXVI · {result['build'][:8]} · Chart A · EX-TENT")
    label(42, 131, "Signed Cross-to-terminal reach", "sub")
    label(42, 156, "Y–Z section at X = 3 · +Z right · +Y up")
    data = result["measurements"]
    reach = data["Cross_to_terminal"]["A"]
    project = lambda p: (82 + (p[2] + 3) * 145, 456 - p[1] * 84)
    a, b = reach["origin"], reach["endpoint"]
    seat = data["Seat_to_terminal"]["A"]["origin"]
    post = data["Post_foot_to_terminal"]["A"]["origin"]
    line((62, 456), (504, 456), "#84948a")
    line(project(seat), project(b), "#84948a", "5 4")
    line(project(a), project(b), arrow=True)
    for point, name, dx, dy in [(post, "Post foot", 8, 22), (seat, "Seat", 8, -8),
                                (a, "Cross", -38, 24), (b, "Terminal comparison", -90, -16)]:
        x, y = project(point)
        mark(x, y)
        label(x + dx, y + dy, name)
    label(42, 510, "OUT +.500000 · UP +.353553 · ACROSS 0")

    label(586, 131, "Matched finite Keyboard Slate crossings", "sub")
    label(586, 156, "Same endpoints · u/v coordinates on the Slate")
    project_key = lambda uv: (630 + 320 * uv[0], 423 - 210 * uv[1])
    rim = [[0, 0], [1, 0], [1, 1], [0, 1], [0, 0]]
    for a, b in zip(rim[:-1], rim[1:], strict=True):
        line(project_key(a), project_key(b), "#84948a")
    cases = result["leaf_and_stock"]["cases"]
    for case, name, at in zip(cases, ["Chord", "Half-curvature", "Curved center"],
                              [(981, 414), (778, 337), (765, 301)], strict=True):
        x, y = project_key(case["center_hit"]["uv"])
        dx = 2 if at[0] < x else -5
        line((x, y), (at[0] + dx, at[1] + 3), "#84948a")
        mark(x, y)
        label(*at, name)
    for rail in cases[-1]["rails_64_segments"]:
        x, y = project_key(rail["uv"])
        mark(x, y, "#985036")
    label(586, 482, "Brown points mark the four curved rails. Two lie outside.", "warn")
    label(586, 510, "Clearance gain +.124742788 EX-TENT.")
    label(24, 574, "The separate constitutional COB measures +4.50 OUT in its filed axis. Physical mounting remains open.")
    svg.append("</svg>")
    path.write_text("\n".join(svg) + "\n")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("native", "prior_leaves", "prior_ground", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    inputs = [json.loads(path.read_text()) for path in (args.native, args.prior_leaves, args.prior_ground)]
    result = measure(*inputs)
    args.output.mkdir(parents=True, exist_ok=True)
    (args.output / "evidence.json").write_text(json.dumps(result, indent=2, sort_keys=True) + "\n")
    plate(args.output / "sections.svg", result)


if __name__ == "__main__":
    main()
