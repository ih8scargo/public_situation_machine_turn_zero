"""Verify and plate existing signed CR-292 geometry and its Atlas crosswalk."""

import argparse
import json
import math
from collections import Counter
from html import escape
from pathlib import Path

ROOT = Path(__file__).parent
JSON_PATH = ROOT / "standing-geometry.json"
SVG_PATH = ROOT / "standing-geometry.svg"
ACTUARIAL = ROOT / "actuarial.json"
EPS = 1e-9


def signed(point):
    x, y, z = point
    return [x + 3, z + 5.02, .4 - y]


def inverse(point):
    x, y, z = point
    return [x - 3, .4 - z, y - 5.02]


def signed_direction(vector):
    x, y, z = vector
    return [x, z, -y]


def sub(a, b):
    return [x - y for x, y in zip(a, b)]


def cross(a, b):
    return [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]]


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def unit(vector):
    scale = math.hypot(*vector)
    return [component / scale for component in vector]


def opposed(point, seat):
    return [2 * seat[0] - point[0], point[1], 2 * seat[2] - point[2]]


def derive(data, inherited):
    archive = data["archive"]
    archived = archive["landmarks"]
    A, B = (data["charts"][chart] for chart in ("A", "B"))
    current = A["body"]["a"]["landmarks"]
    current_b = B["body"]["a"]["landmarks"]
    seat = current["seat"]
    assert len(archived) == 29 and set(archived) == set(archive["reciprocalLandmarks"])
    assert set(current) - set(archived) == {"sacral", "seat"}
    assert set(current) == set(current_b) and len(current) == 31
    assert data["scoped_inventory"] == {"lawful_segments": 15, "lawful_endpoints": 30,
                                        "unique_lawful_coordinates": 20, "motor_witness_points": 8}
    projection = {chart: {row["id"]: row for row in read["archived_body_table_glass"]["rows"]}
                  for chart, read in data["charts"].items()}
    inverse_errors, archive_errors, inventory = [], [], []
    links = {
        "eye": ["EYE-BAR", "INCIDENCE"],
        "seat": ["GROUND"],
        "back": ["TENTH"],
    }

    for name, native in sorted(current.items()):
        old = archived.get(name)
        old_b = archive["reciprocalLandmarks"].get(name)
        error = math.dist(native, inverse(current_b[name]))
        inverse_errors.append(error)
        if old is not None:
            archive_errors.append(math.dist(opposed(old, seat), old_b))
        extra = [*links.get(name, [])]
        if old is not None:
            extra.append("TABLE")
        body_residual = None if old is None else math.dist(old, native)
        datum = {
            "id": name, "archived_A": old, "archived_opposed_world": old_b,
            "current_native_A": native, "current_signed_B_chart": current_b[name],
            "current_opposed_local": A["body"]["b"]["presented_landmarks"][name],
            "native_b_source_point": None, "signed_inverse_residual": error,
            "old_to_native_distance": body_residual,
            "source": A["body"]["a"]["source"] + "#/landmarks/" + name if old is not None
              else "TraversalingPurchase.medium/0#/" + name,
            "current_consumer": "AtRestGalleryHandle.body_model/2 · ordinary Conjoint Tuple Ship",
            "scope": "prepared origin/body comparison", "phase": "AT REST",
            "authored_occurrence": None, "owning_material_holding": None,
            "body_model_ids": {"archive": name if old is not None else None, "current": name},
            "comparison_only_rows": extra, "material_fit": None,
            "finite_projection": ({chart: projection[chart][name] for chart in ("A", "B")}
                                  if old is not None else None),
        }
        inventory.append(datum)

    assert max(inverse_errors) < EPS and max(archive_errors) < EPS
    changed = [r["id"] for r in inventory if (r["old_to_native_distance"] or 0) > EPS]
    assert changed == ["Lhip", "Rhip"]
    assert math.dist(signed(archived["eye"]), current_b["eye"]) < EPS
    assert math.dist(archive["reciprocalLandmarks"]["eye"], current_b["eye"]) > 1
    # The archive eye is invariant under its BODY yaw. It changes coordinates in the B chart.

    cross_refs = {
        "EYE-BAR": {
            "kind": "shared prepared geometric reference", "source": "AtRestStanchion.regard/6; EmbodiedRegarding.read/4",
            "missing": "Independent installed operator alignment and matching retained occurrence where required"
        },
        "INCIDENCE": {
            "kind": "shared prepared ray origin", "source": "AtRestGlass.screen_incidence/1",
            "missing": "Loaded issued ray and current finite common material receiver"
        },
        "GROUND": {
            "kind": "current added seat point, Groundward comparison separately filed",
            "source": "TraversalingPurchase.medium/0; AtRestStanchion.reference_line/1",
            "missing": "Any proposed mounted attachment remains its own support proof"
        },
        "TENTH": {
            "kind": "contrary stock-plane comparison", "source": "AtRestScene.read/0 · rear Seat-back",
            "missing": "No authored link between the historical back landmark and the four mounted TENTH points"
        },
        "TABLE": {
            "kind": "per-landmark finite projection, not attachment", "source": "AtRestBodilySection.resurfacing/1",
            "missing": "Same-occurrence supported contact, calibrated owner frame and native matched receiver"
        },
    }
    crosswalk = []
    for inherited_row in inherited["rows"]:
        rid = inherited_row["id"]
        row = {key: inherited_row[key] for key in ("id", "sheet", "registered", "phase", "cut", "rawValue",
            "standing", "source", "producer", "consumer", "trigger", "owner", "frame", "inverse", "inhibition", "direction")}
        candidates = [p["id"] for p in inventory if rid in p["comparison_only_rows"]]
        row["body_reference_points"] = candidates
        row["comparison"] = cross_refs.get(rid)
        row["qualified_body_occurrence_match"] = None
        crosswalk.append(row)
    nils = [row["id"] for row in crosswalk if not row["registered"]]
    assert nils == ["ALCOVE", "GLASS", "POINTING-BAR", "JOINED-I", "COB-RAIL"]
    assert all(row["rawValue"] is None for row in crosswalk if row["id"] in nils)
    assert Counter(row["standing"] for row in crosswalk) == inherited["denominators"]["occurrence_rows"]["classifications"]
    assert len(inherited["candidate_cells"]) == 320
    assert all(len(read["rails"]) == 10 and all(card["cob_course"] is None for card in read["rails"])
               for read in (A, B))

    seat_order = {}
    for chart, read in data["charts"].items():
        face = read["rear_seat_back"]
        v0, v1, _, v3 = face["corners"]
        cross_normal = unit(cross(sub(v1, v0), sub(v3, v0)))
        outward_order = [face["corners"][i] for i in (0, 3, 2, 1)]
        p0, p1, _, p3 = outward_order
        outward_normal = unit(cross(sub(p1, p0), sub(p3, p0)))
        assert math.dist(cross_normal, face["basis_from_filed_order"]["normal"]) < EPS
        assert math.dist(outward_normal, face["outward"]) < EPS
        seat_order[chart] = {
            "filed_winding_normal": cross_normal, "native_outward_normal": outward_normal,
            "reverse_winding_corners": outward_order,
            "archive_back_relative_to_rear_face_outward": dot(sub(read["body"]["a"]["landmarks"]["back"], p0), outward_normal),
            "lifted_tenth_fitted_corners": None, "unit": "EX-TENT"
        }
    assert math.dist(signed_direction(seat_order["A"]["native_outward_normal"]),
                     seat_order["B"]["native_outward_normal"]) < EPS

    incoming, reverse, outgoing, outgoing_reverse = (
        A["incidence"][name]["hit"] for name in ("eye_to_cross", "cross_to_eye",
          "cross_to_finished_table", "table_to_cross"))
    assert abs(incoming["parameter"] + reverse["parameter"] - 1) < EPS
    assert abs(outgoing["parameter"] + outgoing_reverse["parameter"] - 1) < EPS
    assert A["incidence"]["off_face_trial"]["class"] == "off_face"
    assert A["incidence"]["beyond_endpoint_trial"]["class"] == "beyond_endpoint"
    assert math.dist(signed(incoming["point"]), B["incidence"]["eye_to_cross"]["hit"]["point"]) < EPS

    eye_point, cross_point = A["glass"]["from"], A["glass"]["toward"]
    table = data["optics"]["finished_table"]
    angle = math.degrees(math.acos(dot(unit(sub(cross_point, eye_point)), unit(sub(table, cross_point)))))
    assert abs(angle - inherited["measurements"]["cross_table_deflection_degrees"]) < EPS
    distance_between = math.dist(incoming["point"], outgoing["point"])
    assert abs(distance_between - inherited["measurements"]["two_rays_far_glass_point_distance"]) < EPS

    guard = data["detached_first_confirmation"]
    assert len(guard) == 2
    for case in guard:
        assert case["retained_first"].endswith("/01")
        assert case["valid_second"].endswith("/02")
        assert case["second_as_first_accepted_by_detached_confirmation"].endswith("/02")
        assert case["second_as_first_refused_by_native_poof"]
        assert case["same_coordinates_other_commitment_refused"]
        assert case["material_receipt"] is None

    light_adverse = {}
    for row, expected in zip(data["survey"][1:3], [.39736659610102654, .24831455224307625]):
        light_adverse[row["door"]] = {}
        for chart, first in row["first_optics"].items():
            assert first["light"]["inside"] and not first["directed_receiver"]
            assert abs(first["light"]["signed"] - expected) < EPS
            light_adverse[row["door"]][chart] = first["light"]["signed"]

    return {
        "first_light_wrong_direction": light_adverse,
        "counts": {"archived_named_landmarks": 29, "archived_opposed_coordinates": 29,
                   "currently_presented_landmarks": 31, "changed_common_coordinates": changed,
                   "historical_human_29_provenance": None, "independent_native_b_body_count": None,
                   **data["scoped_inventory"], "archived_to_current_id": 29,
                   "qualified_one_to_one_body_to_occurrence_rows": 0,
                   "actuarial": inherited["denominators"], "signed_corners_per_cell": 4,
                   "signed_corner_comparisons": 1280},
        "max_current_chart_inverse": max(inverse_errors), "max_archive_opposition_inverse": max(archive_errors),
        "body_inventory": inventory, "sampled_occurrence_crosswalk": crosswalk,
        "unassociated_row_ids": [r["id"] for r in crosswalk if not r["body_reference_points"]],
        "standalone_body_ids_without_sampled_row_comparison": [p["id"] for p in inventory if not p["comparison_only_rows"]],
        "five_raw_nil_joins": nils,
        "rear_face": seat_order,
        "signed_ray": {"cross_to_finished_table_vector_A": sub(table, cross_point),
            "cross_to_finished_table_vector_B": signed_direction(sub(table, cross_point)),
            "cross_to_finished_table_length": math.dist(table, cross_point),
            "incident_to_departing_angle_degrees": angle,
            "far_glass_cut_difference_A": sub(outgoing["point"], incoming["point"]),
            "far_glass_cut_separation": distance_between,
            "aimed_eye_ray_offset_to_far_glass_center_A": next(f["offset"] for f in A["glass"]["faces"] if f["name"] == "Far Glass"),
            "mount": None},
        "three_controls": {"axial_half_trial_square_side": 6.0,
            "corner_radial_trial_square_side": 3.0 * math.sqrt(2),
            "successive_stations_trial_per_interval": 1.0,
            "native_gauge_normalization": A["prepared_three"]["scale"],
            "native_gauge_measured_extent": A["prepared_three"]["measured_extent"],
            "adopted_installed_square_corners": None},
        "appointed_one": 1.10 * (1 - 1 / math.sqrt(2)),
    }


def render(data):
    out = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1190 1190" role="img" aria-labelledby="title desc">',
           '<title id="title">Standing geometry, signed TWO, FIVE and TEN</title>',
           '<desc id="desc">Dual signed sections, source planes and Table plan. The archive Body landmarks, the current signed frame, the ordered native rear Seat-back face and the appointed TENTH locality have independent references.</desc>',
           '<style>text{font:14px sans-serif;fill:#24342f}.title{font:bold 30px sans-serif}.heading{font:bold 18px sans-serif}.small{font:12px sans-serif}.muted{fill:#4b6157}.seat{stroke:#355f70;stroke-width:3}.glass{stroke:#0c746d;stroke-width:3}.axis{stroke:#597463;stroke-dasharray:3 5}.eye{stroke:#906122;stroke-width:1.8}.route{stroke:#9a3541;stroke-width:1.8}.trial{fill:none;stroke:#946646;stroke-dasharray:5 4}.table{fill:#dae9e1;stroke:#285a55;stroke-width:1.8}.body{fill:#c4d2b5;stroke:#335246;stroke-width:1}.label{fill:#7a3d37}</style>',
           '<rect width="1190" height="1190" fill="#f4f2e7" />']

    def text(x, y, label, css=""):
        out.append(f'<text x="{x:.3f}" y="{y:.3f}" class="{css}">{escape(str(label))}</text>')

    def line(a, b, style):
        out.append(f'<line x1="{a[0]:.3f}" y1="{a[1]:.3f}" x2="{b[0]:.3f}" y2="{b[1]:.3f}" class="{style}" />')

    def dot_at(p, css="body", size=3.8):
        out.append(f'<circle cx="{p[0]:.3f}" cy="{p[1]:.3f}" r="{size}" class="{css}" />')

    text(42, 52, "Register What Stands · TWO, FIVE, TEN", "title")
    text(42, 78, "Station 25 · Bill Green XXVI · signed source · AT REST YELLOW · TURN ZERO", "muted")
    text(42, 104, "Stock faces, optical sections, configured axes and appointed locality. World EX-TENT.", "small")

    for chart, panel_x in [("A", 40), ("B", 615)]:
        read = data["charts"][chart]
        point = (lambda p: p) if chart == "A" else signed
        vertical = 1 if chart == "A" else 2
        horizontal = 2 if chart == "A" else 1
        vertical_direction = 1 if chart == "A" else -1
        datum = point([3, 0, -3.6])

        def side(p):
            return (panel_x + 49 + 108 * (p[horizontal] - datum[horizontal]),
                    530 - vertical_direction * 92 * (p[vertical] - datum[vertical]))

        text(panel_x, 148, f"{chart} depth section · " + ("+Z right, +Y up" if chart == "A" else "+Y′ right, −Z′ up"), "heading")
        line(side(point([3, 0, -3.6])), side(point([3, 0, .1])), "axis")
        floor, seat = read["stanchion"]["line"]
        line(side(floor), side(seat), "seat")
        for p, caption, dx, dy in (
            (floor, "H Groundward", -18, 19), (seat, "Seat", 7, 17),
            (read["fixed_body"]["sacral"], "Sacral", -40, -10),
            (read["glass"]["from"], "Eye", 12, -12),
            (read["glass"]["toward"], "TWO", 8, -8),
            (point(data["optics"]["finished_table"]), "Table surface", 7, -16),
            (point(data["native_tenth_reference"]), "TENTH zero reference", 0, 18),
        ):
            screen = side(p)
            dot_at(screen)
            text(screen[0] + dx, screen[1] + dy, caption, "small")
        rear = read["rear_seat_back"]["corners"]
        fore = read["front_seat_back"]["corners"]
        line(side(rear[0]), side(rear[3]), "seat")
        line(side(fore[0]), side(fore[3]), "seat")
        glass = read["glass_registry"]["front"]
        line(side(glass[0]), side(glass[3]), "glass")
        glass_tag = side(glass[3])
        text(glass_tag[0] + 8, glass_tag[1] + 12, "Far Glass", "small")
        start, cross_point = read["glass"]["from"], read["glass"]["toward"]
        line(side(start), side(cross_point), "eye")
        line(side(cross_point), side(point(data["optics"]["finished_table"])), "route")
        for pid in ("Lhip", "Rhip"):
            dot_at(side(read["body"]["a"]["landmarks"][pid]),size=2.8)
        body = read["body"]["a"]["landmarks"]
        text(panel_x, 574, "Fixed Seat and Sacral point · native rear-face winding and opposite outward normal", "small")
        text(panel_x, 598, "Rear Seat-back center " + ", ".join(f"{v:.3f}" for v in read["rear_seat_back"]["center"]), "small")
        text(panel_x, 621, "Current body: " + str(len(body)) + " named display references from the shared standing source", "small")

    text(44, 683, "A Table plan · centered axial THREE trial", "heading")
    cx, cy, scale = 269, 914, 62
    out.append(f'<rect x="{cx-3*scale}" y="{cy-3*scale}" width="{6*scale}" height="{6*scale}" class="trial" />')
    for radius, style in [(1.5, "table"), (.32, "glass")]:
        out.append(f'<circle cx="{cx}" cy="{cy}" r="{radius*scale}" class="{style}" />')
    edge = scale * .25
    out.append(f'<rect x="{cx-edge/2}" y="{cy-edge/2}" width="{edge}" height="{edge}" class="trial" />')
    line((cx - 3*scale, cy), (cx + 3*scale, cy), "axis")
    line((cx, cy - 3*scale), (cx, cy + 3*scale), "axis")
    text(90, 1120, "Rim 1.50 · bore .32 · modeled .25 receiver · +X right / +Z up", "small")
    text(90, 1142, "Outer SIX × SIX is the axial half-extent trial.", "small")

    text(533, 683, "Source identity and finite results", "heading")
    for i, label in enumerate([
        "Stock rear FOUR .70 × .65 · thickness .06",
        "Glass 1.60 × 1.30 · thickness .009",
        "Far Glass incoming signed Y offset −.009625",
        "Incoming and Table cuts separated .079096559",
        "Physical Seat-back through Glass requires its fitted TENTH mate",
        "Archive: 29 synthetic landmarks · current reader: 31 display references",
        "Archive opposition: local 180° yaw · chart B: signed coordinate transform",
        "29 actuarial occurrence rows · 24 registered sources · 5 source joins NIL",
        "No qualified Body-to-occurrence row bijection or material transfer",
    ]):
        text(533, 727+36*i, label, "small")
    text(533, 1098, "ROOMING/01 first and successor eligible under separate native events.", "small")
    text(533, 1120, "Detached confirmation still admitted /02 as the first on this exact cut.", "small label")
    text(533, 1142, "Ordinary POOFING refused /02 as the opening; no material receipt.", "small")
    out.append("</svg>")
    return "\n".join(out) + "\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--capture", type=Path)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    source = args.capture or JSON_PATH
    data = json.loads(source.read_text())
    inherited = json.loads(ACTUARIAL.read_text())
    data["derived"] = derive(data, inherited)
    record = json.dumps(data, sort_keys=True, ensure_ascii=False, separators=(",", ":")) + "\n"
    plate = render(data)
    if args.check:
        assert JSON_PATH.read_text() == record
        assert SVG_PATH.read_text() == plate
    else:
        JSON_PATH.write_text(record)
        SVG_PATH.write_text(plate)
    print("29 archived points · 31 current display references · 29 occurrence rows · 320 inherited read-only cells")
    print("Exact-cut ordinary first source guard verified; detached wrong-order comparison recorded separately.")


if __name__ == "__main__":
    main()
