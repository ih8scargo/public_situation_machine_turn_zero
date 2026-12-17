"""Reconcile the signed same-lesson readback with the retained comparison witnesses."""

import argparse
import csv
import hashlib
import json
from pathlib import Path

import matplotlib
import numpy as np

matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, Polygon


INK, TEAL, BLUE, AMBER, RED, GRAY = "#23374f", "#167b79", "#4f60a0", "#a56a22", "#aa4b40", "#647681"
PAPER = "#fbfaf7"
HALLWAY = Path(__file__).resolve().parent.parent
BASELINE = "84e015890d4187ec0aa6d8e3bffb51c844ae91a6"
EXECUTABLE = "dc240e4bfe4e21a0bb9faaf75564796b52e3bd3d"


def transform(points):
    return vector(points) + [3, 5.02, .4]


def vector(points):
    return np.asarray(points)[..., [0, 2, 1]] * [1, 1, -1]


def inverse(points):
    return np.asarray(points)[..., [0, 2, 1]] * [1, -1, 1] + [-3, .4, -5.02]


def magnitude(v):
    return float(np.linalg.norm(v))


def residual(a, b):
    return float(np.max(np.linalg.norm(np.asarray(a) - b, axis=-1)))


def signed_angle(entering, succeeding, up):
    axis = np.asarray(up) / magnitude(up)
    e = entering - np.dot(entering, axis) * axis
    n = succeeding - np.dot(succeeding, axis) * axis
    if min(magnitude(e), magnitude(n)) < 1e-10:
        return None
    return float(np.degrees(np.arctan2(axis @ np.cross(e, n), e @ n)))


def connect_native(evidence, ordinary, prior, fit, camera):
    evidence["ordinary_replay"] = ordinary
    evidence["comparison_archives"] = {
        "previous_lesson_commit": BASELINE,
        "fitted_contact_commit": "818fd5e48b5c7540ae6a21bb1304335f6a008e2c",
        "canonical_zeroeth_peer_executable": "51abed89797d29b45a6ab24a4a46f7d850db3222",
        "peer_verified_closeout": "ee17d3e0b733c5a40bee7253c7809948d68980d9",
        "independent_fitment": "74898561f9e9b1a3afaab56bc58b00a25d200626",
        "historical_ordinary_and_footings_executable": "0f86af71fed030a9c781f432d0324ca53201e6c1",
        "human_commission": "3fd90b695ac1344188539449cf2241d88ca0dcc2",
    }
    classes = evidence["owners"]
    for role, marks in [("teacher", 39), ("student", 20)]:
        owner = classes[role]
        assert owner["frame"] == prior[role]["frame"] == ordinary[role]["frame"]
        assert owner["file"] == prior[role]["file"] == ordinary[role]["file"]
        assert owner["term"] == prior[role]["authored_revision"]
        assert owner["selected_marks"] == prior[role]["selected_marks"]
        assert len(owner["selected_marks"]) == marks
        assert owner["received_material"] is None
        assert owner["observed_student_footings"] is None
        assert owner["acquired_yt_offset"] is None
        assert owner["rooming_signed_interval"] is None
        signed = owner["signed_owners"]
        gauge = owner["native_return"]
        a, b = gauge["charts"]["A"], gauge["charts"]["B"]
        a_line, b_line = np.asarray(a["return_line"]), np.asarray(b["return_line"])
        a_center = np.asarray(signed["A"]["receiver"]["origin"])
        b_center = np.asarray(signed["B"]["receiver"]["origin"])
        assert magnitude(a_line[-1] - a_center) < 1e-12
        assert magnitude(b_line[-1] - b_center) < 1e-12
        assert abs(magnitude(a_line[1] - a_line[0]) - 6) < 1e-12
        assert residual(a_line, inverse(b_line)) < 1e-12
        gauge["centered_inverse"] = residual(a_line, inverse(b_line))
        gauge["center_parameter"] = 1.0
        for trial in gauge["trials"]:
            points = np.asarray(trial["charts"]["A"]["toward_here"])
            assert abs(magnitude(points[1] - points[0]) - 6) < 1e-12
            trial["displayed_endpoint_offset"] = magnitude(points[-1] - a_center)
            assert residual(points, inverse(trial["charts"]["B"]["toward_here"])) < 1e-12
        assert gauge["trials"][1]["displayed_endpoint_offset"] < 1e-12
    assert ordinary["grant"]["recipientReturn"]
    assert ordinary["grant"]["sectionRefused"] and ordinary["grant"]["unauthorisedOwnerRefused"]
    assert classes["teacher"]["frame"] != classes["student"]["frame"]
    assert evidence["executable"] == EXECUTABLE
    five = classes["teacher"]["operative_five"]["structural_issuing"]["prepared_through"]
    assert np.allclose(five["wall"]["uv"], (.5, .5), atol=1e-11)
    assert abs(five["wall"]["parameter"] - 2/3) < 1e-11
    source = fit["fitment"]
    needle = source["needle_and_cage"]
    root = needle["survey_shaft_to_opening_plane"]
    evidence["pretending_comparison"] = {
        "appointment": "Human identifies the existing non-contact region FOR PRETENDING",
        "boundary_source": "Surveyed Needle segment, CAGE plane and finite rim. No acquired boundary or volume appointed.",
        "shaft": needle["survey_shaft_A"],
        "mouth": needle["Cage_opening_A"],
        "oblique_source_basis": needle["centered_cage_axis_capacity"]["A_source_frame"]["basis"],
        "plane_root": root,
        "shaft_length": needle["shaft_length"],
        "axial_gap_to_plane": (root["t"] - 1.) * needle["shaft_length"],
        "edge_overrun": -min(root["edge_margins"]),
        "unqualified_native_region_bounds": None,
        "same_lesson_fitted_needle_mark_support": None,
        "role": "retained signed comparison",
        "positive_nominal_mouth_designs": [
            {"width": .12, "thickness": .01, "edge_margin": prior["fitment_replay"]["oblique_12_by_01_minimum_edge_clearance"]},
            {"width": .36, "thickness": .05, "edge_margin": prior["fitment_replay"]["diagonal_36_by_05_minimum_edge_clearance"]},
        ],
        "paired_point_zero_one": source["paired_point_zero_one"],
        "two_sevenths": source["seventh_and_gauge"],
        "r59": {
            "length": source["R59"]["length"],
            "two_thirds_to_medium": source["R59"]["two_thirds_to_medium"],
            "two_thirds_to_little": source["R59"]["two_thirds_to_little"],
            "three_thirds_to_provisional_tail": source["R59"]["terminal_to_provisional_tail_distance"],
            "structural_bore": source["R59"]["through_Table_bore"],
        },
    }
    evidence["camera_comparison"] = [
        {k: row["chart_A"][k] for k in ["id", "yaw", "opening", "prepared", "return"]}
        for row in camera["native"]["bearings"]
    ]
    evidence["separation_of_offices"] = {
        "material_write": None,
        "confirmed_consequence_on_both_sides": None,
        "deferred_evaluation_payload": None,
        "hand_memo_or_later_human_update_record": None,
        "lesson_progress_disclosure": prior["independently_elected_progress_offer"],
        "native_tail_permission": None,
        "source_held_tail": True,
    }
    prior_a = prior["teacher"]["four_squares"]["source_planes"]
    prior_b = prior["student"]["four_squares"]["source_planes"]
    evidence["reciprocal_reference_planes"] = {
        "source": "Bill teacher-student-passage/verification.json · owner-local native planes",
        "A_real_here_in_A": prior_a["real_here"],
        "A_projected_here_comparison_in_A": prior_a["seam_projection"],
        "A_projected_here_comparison_in_B": transform(prior_a["seam_projection"]["center"]).tolist(),
        "B_real_here_in_B": prior_b["real_here"],
        "signed_lesson_Doll_to_B_attachment": None,
    }


def historical_comparisons(evidence, ordinary, footings):
    pairs = ordinary["turns"][1:3]
    predecessor, succeeding = pairs
    assert succeeding["predecessor"] == predecessor["turn"]
    assert predecessor["pocket"] == succeeding["pocket"]
    assert predecessor["address"] == succeeding["address"]
    assert predecessor["terminal"] == succeeding["pin"]
    register = {"same_lesson": False, "turns": [],
                "source": "gobbs-cr143-framing/ordinary.json#/turns/1,2"}
    for row in pairs:
        corners = np.asarray(row["corners"])
        u = corners[1] - corners[0]
        v = corners[3] - corners[0]
        uu, vv = u / magnitude(u), v / magnitude(v)
        n = np.cross(uu, vv)
        center = corners.mean(axis=0)
        assert magnitude(center - row["terminal"]) < 1e-11
        assert residual(transform(corners), row["cornersB"]) < 1e-11
        line = np.vstack([center + 6 * vv, center])
        register["turns"].append({
            **{k: row[k] for k in ["turn", "predecessor", "pocket", "address", "pin", "terminal", "source", "phase"]},
            "recorded_section_A": corners.tolist(),
            "recorded_section_B": row["cornersB"],
            "derived_origin_A": center.tolist(),
            "derived_basis_A": [uu.tolist(), vv.tolist(), n.tolist()],
            "length_six_return_comparison_A": line.tolist(),
            "length_six_return_comparison_B": transform(line).tolist(),
            "actual_COB_return_receipt": None,
            "source_section_inverse": residual(corners, inverse(row["cornersB"])),
        })
    first, second = register["turns"]
    ua, va, _ = np.asarray(first["derived_basis_A"])
    ub, vb, _ = np.asarray(second["derived_basis_A"])
    up = np.array([0., 1., 0.])
    old, new = np.asarray(first["derived_origin_A"]), np.asarray(second["derived_origin_A"])
    sign_a = signed_angle(ua, ub, up)
    sign_b = signed_angle(vector(ua), vector(ub), vector(up))
    assert abs(sign_a - sign_b) < 1e-12
    assert signed_angle(va, vb, up) is None
    register["section_frame_difference"] = {
        "entering_and_succeeding_YT_in_section_A": [va.tolist(), vb.tolist()],
        "full_3D_YT_difference": magnitude(va - vb),
        "signed_YT_azimuth": None,
        "signed_YT_azimuth_refusal": "Both section YT directions are parallel to signed UP. Projected heading degenerates.",
        "sign_convention": "atan2(UP dot (projected_entering × projected_succeeding), projected_entering dot projected_succeeding) on (−180°,180°]",
        "XT_signed_angle_A": sign_a,
        "XT_signed_angle_B": sign_b,
        "ordinary_section_center_offset_A": (new - old).tolist(),
        "ordinary_section_center_offset_B": vector(new - old).tolist(),
        "vertical_frame_before": ordinary["frames"]["A"]["before"],
        "vertical_frame_whole": ordinary["frames"]["A"]["whole"],
        "actual_YT_ROOMING_interval": None,
    }
    register["footing_comparisons"] = {}
    for label in ["within", "adjacent"]:
        rows = footings[label]["foot"]
        assert len(rows) == 2
        assert rows[0]["sourceInterval"][-1] == rows[1]["sourceInterval"][0]
        kept = [{k: row[k] for k in ["ordinal", "parent", "pocket", "term", "extent", "material",
                 "sourceInterval", "actualAcquired", "receipt"]} for row in rows]
        for row in kept:
            assert not row["actualAcquired"] and row["receipt"] is None
            for name in ["head", "interimTail"]:
                point = row["extent"][name]
                assert magnitude(transform(point["point"]) - point["chartB"]) < 1e-11
        register["footing_comparisons"][label] = kept
    evidence["historical_succession"] = register


def ray_supplement(evidence, ordinary):
    common = evidence["common"]["archway_crossing"]
    cross_a = common["native_crossing"]["A"]
    cross_b = common["native_crossing"]["B"]
    center = np.asarray(cross_a["regard"]["target"])
    circuit = np.asarray(cross_a["circuit"])
    assert residual(circuit, inverse(cross_b["circuit"])) < 1e-11
    assert magnitude(center - inverse(cross_b["regard"]["target"])) < 1e-11
    lengths = [magnitude(b-a) for a, b in zip(circuit, circuit[1:])]
    assert np.allclose(lengths, [4]*4, atol=1e-11, rtol=0)
    assert len(cross_a["local_registrations"]) == 4
    rows = sum(len(local["corners"]) for local in cross_a["local_registrations"])
    assert rows == 16 and cross_a["mounted_registration"] is None
    for chart in ["A", "B"]:
        assert common["zeroeth_reference"][chart]["width"] == 0
    native_box = np.asarray(common["cubical_bounds"])
    box_center = native_box.mean(axis=0)
    assert np.allclose(native_box[1] - native_box[0], [6]*3, rtol=0, atol=1e-11)
    arches = common["sampled_archways"]
    widths = [magnitude(np.asarray(a["points"][-1]) - a["points"][0]) for a in arches]
    assert np.allclose(widths, [.96,.96], atol=1e-11, rtol=0)
    for arch, fixed_axis in zip(arches, [2, 0]):
        assert np.max(np.abs(np.asarray(arch["points"])[:, fixed_axis])) < 1e-11

    screen = common["screen_filing"]
    a, b = np.asarray(screen["apron"]), np.asarray(screen["down"])
    hinge = np.asarray(screen["hinge"])
    assert np.allclose(a[2:], b[2:], atol=1e-11)
    assert np.allclose(np.array([a[3], a[2]]), hinge, atol=1e-11)
    signed_offset = b.mean(axis=0) - a.mean(axis=0)
    across = hinge[1] - hinge[0]
    closure = signed_angle(a[0]-a[3], b[0]-b[3], across)
    assert abs(abs(closure) - 59.134) < .01
    assert residual(a, inverse(transform(a))) < 1e-11
    detached = np.asarray(common["detached_radical_comparator"]["corners"])
    delta = detached[3] - detached[0]
    assert abs(magnitude(delta) - 1.5) < 1e-11
    assert np.allclose(delta, [0, 1.5/np.sqrt(2), 1.5/np.sqrt(2)], atol=1e-11)

    local = {}
    for role, owner in evidence["owners"].items():
        surfacing = owner["apprenticeship_surfacing"]
        optics = surfacing["prepared_optics"]
        a_eye, b_eye = optics["closed_eye"]["a"], optics["closed_eye"]["b"]
        a_light, b_light = optics["closed_light"]["a"], optics["closed_light"]["b"]
        assert a_eye["hit"]["inside"] and b_eye["hit"]["inside"]
        assert not (a_light["hit"]["inside"] or b_light["hit"]["inside"])
        assert magnitude(a_eye["hit"]["point"] - inverse(b_eye["hit"]["point"])) < 1e-11
        assert magnitude(a_light["hit"]["point"] - inverse(b_light["hit"]["point"])) < 1e-11
        paired = surfacing["paired_eye_and_light_comparison"]
        assert paired["installed_transverse_section"] is None
        transverse = [magnitude(s["transverse"]) for s in paired["stations"]]
        p = surfacing["owner_local_sacral_pittoning"]
        natural = {k:p[k]["native"] for k in ["left_hip", "right_hip", "sacral", "groundward"]}
        signed = {k:p[k]["signed"] for k in natural}
        assert p["acquired_landing"] is None and p["originating_pinning"] is None
        assert surfacing["author_opening_controls"]["unelected_refused"]
        assert surfacing["looked_furnished_phase"]["opened"] is False
        assert surfacing["held_purchase"] != "acquired"
        chart = owner["chart"]
        chart_points = np.array(list(signed.values()))
        chart_native = chart_points if chart == "A" else inverse(chart_points)
        assert residual(list(natural.values()), chart_native) < 1e-11
        bar = np.asarray(surfacing["second_and_seventh"]["bar"])
        local[role] = {
            "chart": chart, "file": owner["file"], "phase": owner["phase"],
            "signed_landmarks": signed, "read_only_cushion_minimum": p["support"]["support_minimum"],
            "hip_to_hip": magnitude(np.asarray(natural["left_hip"]) - natural["right_hip"]),
            "right_hip_to_sacral": magnitude(np.asarray(natural["right_hip"]) - natural["sacral"]),
            "left_hip_to_sacral": magnitude(np.asarray(natural["left_hip"]) - natural["sacral"]),
            "bar_extent": magnitude(bar[1] - bar[0]),
            "prepared_transverse_origin_offset_norm_interval": [min(transverse), max(transverse)],
            "fitted_sacral_deformationing_transform": None,
        }
    for sample in ordinary.get("crossing", []):
        assert sample["exactReturn"] and len(sample["results"]) == 8
        for result in sample["results"]:
            target_a = result["target"] if result["chart"] == "A" else inverse(result["target"])
            assert magnitude(target_a - center) < 1e-11
    evidence["ray_archways_supplement"] = {
        "authority": {
            "commit": "0e4ebe39ba62b58e6762d3f5e5f4ca2e6761e2dc",
            "sha256": "af3462c76808184b5a1fa6e05fefdc130a9b968ae03d56693e0c581ef432a27a",
            "archway_sketch_commit": "51abed89797d29b45a6ab24a4a46f7d850db3222",
        },
        "archways": {
            "canonical_short_titles": ["THIS ONE BEARINGING ARCHWAY ACROSS",
                                        "THIS ONE OTHER BEARINGING ARCHWAY OVER ACROSS"],
            "length_key_observed_segment": "STANDING UP FROM HERE TOWARD STANDING UP FROM HERE BY-WAY-OF STANDING UP FROM WITHIN HERE FOR SITUATIONING",
            "exact_THREE_UP_UNDER_sequence": None,
            "sampled_chords_workshop_u": widths,
            "mounted_common_basis": None,
            "conjoint_finite_width_u": None,
        },
        "crossing": {
            "center_A": center.tolist(), "center_B": cross_b["regard"]["target"],
            "edge_extents": lengths,
            "diagonal_lengths": [magnitude(circuit[2]-circuit[0]), magnitude(circuit[3]-circuit[1])],
            "inverse_residual": residual(circuit, inverse(cross_b["circuit"])),
            "four_local_corners_times_four_registrations": rows,
            "cubical_BOX_center_A": box_center.tolist(),
            "cubical_BOX_center_B": transform(box_center).tolist(),
            "BOX_to_Crossing_center_A": (center - box_center).tolist(),
            "BOX_to_Crossing_center_B": vector(center - box_center).tolist(),
            "mounted_common_center": None,
        },
        "screen": {
            "source": "ResponsiveApproach.source/0#/screens; detached comparator AtRestTheatre.read/2",
            "apron_center_A": a.mean(axis=0).tolist(), "down_center_A": b.mean(axis=0).tolist(),
            "apron_center_B": transform(a.mean(axis=0)).tolist(),
            "down_center_B": transform(b.mean(axis=0)).tolist(),
            "down_minus_apron_A": signed_offset.tolist(),
            "down_minus_apron_B": vector(signed_offset).tolist(),
            "from_apron_toward_down_angle_about_hinge": closure,
            "chart_inverse_residual": max(residual(a, inverse(transform(a))), residual(b, inverse(transform(b)))),
            "detached_CAB_radical_A": delta.tolist(), "detached_CAB_radical_B": vector(delta).tolist(),
            "detached_CAB_root": "1.5/sqrt(2) u for each raised ordinate",
            "installed_deterministic_signed_Screen_offset": None,
        },
        "owner_local": local,
        "ordered_prepositioning": {
            "exact": "OUTING AMONG WITH",
            "inscription": "giraffe/affordmentings - traversaling craft#L107,L142",
            "reciprocal_EIGHTH_installed_record": None,
        },
    }


def export_offices(evidence, output):
    fields = ["office", "owner", "phase", "chart", "value", "units", "source", "qualification"]
    def row(office, owner, phase, chart, value, units, source, qualification):
        return (office, owner, phase, chart, json.dumps(value, ensure_ascii=False, separators=(",", ":")),
                units, source, qualification)
    records = []
    for name, owner in evidence["owners"].items():
        local = owner["signed_owners"][owner["chart"]]
        chart = owner["chart"]
        phase = owner["phase"]
        proposed = [
            ("identity_file_and_marks", {"frame": owner["frame"], "file": owner["file"], "term": owner["term"],
             "selected_marks": [item["address"] for item in owner["selected_marks"]]}, "grapheme ordinals", "Grounding.here_engaging/4 & FurnishingSurface.read/1", "owner-local"),
            ("turn_predecessor", [0, None], "ordinal", "TheatreStanding.current_turn/1", "no acquired predecessor"),
            ("groundward_and_ceiling", owner["local_extent"], "u", "AtRestSuccessor.read/2 and survey of ROOMING/01", "native preparation"),
            ("ray_and_light", owner["body_optics"], "u and unit directions", "EmbodiedRegarding.read/4", "independent Regarding and Projectioning"),
            ("return_six", owner["native_return"]["charts"][chart]["return_line"], "u", owner["native_return"]["source"], "native centered reference"),
            ("five_native", owner["operative_five"]["structural_issuing"]["prepared_through"], "u", "AtRestHarbor.issuing_reference/2 · R59", "finite prepared structural course"),
            ("five_fitted_lesson", None, "u", "Grounding.zeroth_issuing/4", "same authored mark, loaded Needle and oriented contact absent"),
            ("footings_acquired", None, "u", "ContinuityProduction.source_line/5", "no acquired lesson section"),
            ("yt_entering_succeeding_signed_angle", None, "degrees", "ContinuityProduction.source_line/5 · held", "lawful predecessor, associated FIVE and acquired YT frames absent"),
            ("aperture_and_tail", {"pocket": local["two"]["source"], "receiver": local["receiver"],
             "tail": local["holding_zeroes"]["tail"]}, "u", "Grounding.here_engaging/4", "B or A own prepared receiver and source-held Tail"),
            ("tail_pinning_acquired", None, "u", "HeldPurchase and actual source-local continuity", "full lawful receipt absent"),
            ("coiling_station_comparison", owner["coiling"]["station_step"], "degree and u", "HelicalNext.reference/0", "prepared recurrence"),
            ("rooming_signed_actual_interval", None, "u", "AtRestSuccessor.read/2 and source-bound TURN pair", "no acquired boundaries or interval"),
            ("reciprocal_readback", owner["native_return"]["centered_inverse"], "u", "CardRelationings.point/2 & native_point/2", "same owner chart inverse"),
            ("evaluation_and_joint_consequence", None, "none", "Human appointment §C", "separate satisfied offices unregistered"),
        ]
        records.extend(row(office, name, phase, chart, value, unit, source, qualification)
                       for office, value, unit, source, qualification in proposed)
    historical = evidence["historical_succession"]
    records.append(row("archived_turn_pair", "historical ordinary fixture", "acquired computational comparison", "A and B",
                       historical["section_frame_difference"], "u and degrees", historical["source"], "distinct fixture"))
    for label, items in historical["footing_comparisons"].items():
        records.append(row("archived_two_footings_" + label, "historical workshop fixture", "prepared", "A and B",
                           [item["sourceInterval"] for item in items], "u", "gobbs-cr143-framing/historical.json",
                           "distinct preparation, actual support unregistered"))
    if supplement := evidence.get("ray_archways_supplement"):
        guides = evidence["common"]["archway_crossing"]["zeroeth_reference"]
        subjects = [
            ("two_workshop_Archways", supplement["archways"], "workshop u", "M03 · SnailWeaveGeometry.model/6",
             "Exact short titles and two sampled chords; full UNDER sequence and mount held."),
            ("ZEROETH_line_reference", guides, "u", "Bearingings.zeroeth/1",
             "Reference line read in both charts with width zero."),
            ("conjoint_Ray_Light_Width", None, "u", "SnailWeaveGeometry.model/6 · Bearingings.zeroeth/1",
             "Zero-width reference and two workshop lines verified. Installed finite Width absent."),
            ("cubical_crossing_signed_center", supplement["crossing"], "u",
             "AtRestScene.read/0 · ProjectioningManifold.corner_regard/3", "16 native corner entries; mounting held"),
            ("deterministic_screen_offset", None, "u", "ResponsiveApproach.source/0 · screens · AtRestTheatre.read/2",
             "Historical and detached comparator recovered. Appointed source and transform absent."),
            ("filed_and_detached_Screen_comparisons", supplement["screen"], "u and degrees",
             "ResponsiveApproach.source/0 · screens · AtRestTheatre.read/2", "Signed comparison frames; installed offset held."),
            ("outing_among_with_EIGHTH", None, "none", "Traversaling Craft historical inscription · ConditionalCorrespondencing.mutual/2",
             "Inscription and ordered Human office established. Paired material receipts and installed EIGHTH binding held."),
        ]
        records.extend(row(office, "shared named office", "bounded supplement", "A and B", value, unit, source, qualification)
                       for office, value, unit, source, qualification in subjects)
        for role, local in supplement["owner_local"].items():
            surfacing = evidence["owners"][role]["apprenticeship_surfacing"]
            records.append(row("owner_local_sacral_hip_pittoning", role, local["phase"], local["chart"],
                               local["signed_landmarks"], "u", "AtRestFiniteRegistration.sacral/2",
                               "Native landmarks and signed prepared support control; mount held"))
            records.append(row("author_election_and_reciprocal_controls", role, local["phase"], local["chart"],
                               surfacing["author_opening_controls"], "none",
                               "BoundedStageOne · ConditionalCorrespondencing · OutingProjection",
                               "Refusals retained; lawful opening and paired receipt held."))
            records.append(row("SECOND_SEVENTH_and_Bar_extent", role, local["phase"], local["chart"],
                               local["bar_extent"], "u", "TransverseRegarding",
                               "Native Bar reading; mounting to the finite conjoint Width held."))
    with output.open("w", newline="") as file:
        writer = csv.writer(file)
        writer.writerow(fields)
        writer.writerows(records)


def style(ax, title, xy):
    ax.set_title(title, loc="left", fontsize=12, color=INK, pad=9)
    ax.set(xlabel=xy[0], ylabel=xy[1], facecolor=PAPER)
    ax.spines[["right", "top"]].set_visible(False)
    ax.grid(True, color="#e1e5e6", lw=.6)
    ax.set_axisbelow(True)
    ax.tick_params(labelsize=8)


def course(ax, points, dims, color, label=None, line="-", close=False, lw=2):
    p = np.asarray(points)
    if close:
        p = np.vstack([p, p[0]])
    ax.plot(p[:, dims[0]], p[:, dims[1]], line, color=color, lw=lw, label=label)


def mark(ax, point, dims, label, color=GRAY, at=(5, 7)):
    x, y = np.asarray(point)[list(dims)]
    ax.scatter(x, y, s=24, color=color, zorder=8)
    ax.annotate(label, (x, y), xytext=at, textcoords="offset points", color=color, fontsize=8.4)


def new_figure(title, **kwargs):
    fig, axes = plt.subplots(**kwargs, layout="constrained", facecolor=PAPER)
    fig.suptitle(title, fontsize=17, color=INK)
    return fig, axes


def save(fig, path):
    fig.savefig(path, dpi=180, facecolor=PAPER)
    plt.close(fig)


def one_turn(data, output):
    a = data["owners"]["teacher"]
    return_a = a["native_return"]["charts"]["A"]
    compare = data["pretending_comparison"]
    supplementary = "ray_archways_supplement" in data
    fig, panels = new_figure("One TURN · native FIVE, centered SIX, Archways and finite Crossing",
                             ncols=3, nrows=2 if supplementary else 1,
                             figsize=(16.4, 10.2 if supplementary else 6.15),
                             gridspec_kw={"width_ratios": [1.15, 1.15, 1]})
    axes = panels[0] if supplementary else panels
    for ax, dims, title, xy in [
        (axes[0], (0, 2), "A · plan and finite issuing", ("X (u)", "Z (u)")),
        (axes[1], (0, 1), "A · elevation and straight Return", ("X (u)", "Y (u)"))
    ]:
        style(ax, title, xy)
        course(ax, return_a["charted_road"], dims, TEAL, "Authored Road · 3.592113 u")
        course(ax, [return_a["charted_road"][0], return_a["charted_road"][-1]], dims, GRAY, "Road chord", "--", lw=1)
        course(ax, return_a["return_line"], dims, BLUE, "Straight Return · 6.000 u", lw=2.5)
        if dims == (0, 1):
            end = np.asarray(return_a["return_line"][-1])[list(dims)]
            ax.annotate("", end, end + [0, .8], arrowprops={"arrowstyle":"-|>", "color":BLUE, "lw":1.5})
        route = a["operative_five"]["structural_issuing"]
        course(ax, route["prepared_route"], dims, AMBER, "YT Issuing · 1.500 u")
        course(ax, route["boundary"], dims, AMBER, "Finite FOUR", ":", close=True, lw=1.1)
        course(ax, a["signed_owners"]["A"]["receiver"]["corners"], dims, GRAY, "Own TWO", ":", close=True, lw=1)
        course(ax, compare["shaft"], dims, RED, "Surveyed Needle", "-", lw=1.4)
        if dims == (0, 2):
            mark(ax, compare["shaft"][0], dims, "Needle in plan", RED, at=(3,-13))
        mouth_center = np.asarray(compare["mouth"]).mean(axis=0)
        mark(ax, mouth_center, dims, "Fixed CAGE", RED, at=(-53,-12))
        mark(ax, route["prepared_through"]["toward"], dims, "FIVE", AMBER)
        mark(ax, a["seat"], dims, "Seat", TEAL)
        mark(ax, return_a["return_line"][-1], dims, "Center", BLUE, at=(6, -13))
        ax.legend(loc="upper center", bbox_to_anchor=(.5, -.16), ncols=2,
                  fontsize=7.5, frameon=False)
        ax.set_aspect("equal", adjustable="datalim")
    section = axes[2]
    style(section, "CAGE · local signed section", ("U (u)", "V (u)"))
    section.add_patch(Polygon([[-.15,-.15],[.15,-.15],[.15,.15],[-.15,.15]],
                              closed=True, fill=False, edgecolor=INK, lw=2))
    rim = np.asarray(compare["mouth"])
    u = (rim[1] - rim[0]) / .3
    v = (rim[3] - rim[0]) / .3
    normal = np.cross(u, v)
    along, transverse, thickness = np.asarray(compare["oblique_source_basis"])

    def project(axis):
        shifted = axis - along * (normal @ axis) / (normal @ along)
        return np.array([u @ shifted, v @ shifted])

    signs = [(-1, -1), (1, -1), (1, 1), (-1, 1)]
    oblique = [i*.06*project(transverse) + j*.005*project(thickness) for i, j in signs]
    wide_u = np.array([1, 1]) / np.sqrt(2)
    wide_v = np.array([-1, 1]) / np.sqrt(2)
    diagonal = [i*.18*wide_u + j*.025*wide_v for i, j in signs]
    for points, design, color in zip([oblique, diagonal], compare["positive_nominal_mouth_designs"], [TEAL, BLUE]):
        assert abs(.15 - np.max(np.abs(points)) - design["edge_margin"]) < 1e-12
        size = f'{design["width"]:.2f} × {design["thickness"]:.2f} u'
        section.add_patch(Polygon(points, closed=True, color=color, alpha=.35, label=size))
    section.set(xlim=(-.19,.19), ylim=(-.23,.21), aspect="equal")
    section.text(0, -.183, "Surveyed .350 u Needle", ha="center", va="top", fontsize=9, color=RED)
    section.text(0, -.206, "plane gap .633457 u · rim miss 2.873398 u", ha="center", va="top", fontsize=8.1, color=RED)
    section.legend(loc="upper center", bbox_to_anchor=(.5, 1.01), ncols=2, frameon=False, fontsize=7.3)
    if supplementary:
        ray_panels(data, panels[1])
    save(fig, output)


def ray_panels(data, axes):
    arch_ax, cross_ax, screen_ax = axes
    common = data["common"]["archway_crossing"]
    supplement = data["ray_archways_supplement"]
    archways = common["sampled_archways"]
    style(arch_ax, "Two Archways · independent workshop planes", ("Local spanning coordinate (workshop u)", "Local UP (workshop u)"))
    course(arch_ax, archways[0]["points"], (0,1), TEAL, "I · ACROSS · X/Y", lw=2)
    course(arch_ax, archways[1]["points"], (2,1), BLUE, "II · OVER ACROSS · Z/Y", lw=2)
    arch_ax.set(ylim=(-.34,.88), xlim=(-.61,.61), aspect="equal")
    arch_ax.text(0, -.24, "Two 0.96 u chords. Operative common Width held.",
                 color=INK, ha="center", fontsize=8.2)
    arch_ax.legend(loc="upper left", frameon=False, fontsize=8)
    style(cross_ax, "CUBICAL Projectioning Crossing · native FOUR", ("Signed local U (u)", "Signed local V (u)"))
    face = np.array([[0,0],[4,0],[4,4],[0,4]])
    cross_ax.add_patch(Polygon(face, closed=True, fill=False, linewidth=2, edgecolor=INK))
    course(cross_ax, [[0,0],[4,4]], (0,1), GRAY, "4√2 u diagonals", "--", lw=.8)
    course(cross_ax, [[0,4],[4,0]], (0,1), GRAY, line="--", lw=.8)
    mark(cross_ax, [2,2], (0,1), "Crossing center", BLUE, at=(8,7))
    optics = data["owners"]["teacher"]["apprenticeship_surfacing"]["prepared_optics"]
    marks = [
        ("closed_eye", TEAL, "Fixed Eye hits", (6,-14)),
        ("closed_light", RED, "Fixed Light outside", (6,4)),
    ]
    for name, color, label, offset in marks:
        hit = optics[name]["a"]["hit"]
        mark(cross_ax, np.asarray(hit["uv"])*4, (0,1), label, color, at=offset)
    cross_ax.set(ylim=(-.55,5.35), xlim=(-.6,4.62), aspect="equal")
    cross_ax.text(.08,-.32,"4 corner references × 4 local registrations",fontsize=8.1,color=INK)
    style(screen_ax, "Screen · signed source comparisons", ("Native Z (u)", "Native Y (u)"))
    screen = common["screen_filing"]
    course(screen_ax, screen["apron"], (2,1), TEAL, "Filed apron", close=True)
    course(screen_ax, screen["down"], (2,1), BLUE, "Filed down plane", close=True)
    course(screen_ax, common["detached_radical_comparator"]["corners"], (2,1), AMBER,
           "Detached 45° CAB cut", line="--", close=True, lw=1.4)
    centers = [supplement["screen"][which] for which in ["apron_center_A", "down_center_A"]]
    x,z = [p[2] for p in centers], [p[1] for p in centers]
    screen_ax.annotate("", (x[1],z[1]), (x[0],z[0]), arrowprops={"arrowstyle":"->", "color":GRAY, "lw":1.2})
    screen_ax.scatter(x,z,color=[TEAL,BLUE],s=19,zorder=8)
    screen_ax.set_aspect("equal", adjustable="datalim")
    screen_ax.legend(loc="lower left", frameon=False, fontsize=7.4)


def succession(data, output):
    owner = data["owners"]["teacher"]
    past = data["historical_succession"]
    fig, axes = new_figure("Successive TURNs · historical receipts and prepared Coiling", ncols=3, figsize=(16.2, 5.9))
    history, arc, footing = axes
    style(history, "Historical TURN 2 → 3 · A elevation", ("X (u)", "Y (u)"))
    nudge = [-.055, .055]
    for i, item in enumerate(past["turns"]):
        color = [GRAY, BLUE][i]
        p = np.asarray(item["length_six_return_comparison_A"])
        plot = p.copy()
        plot[:, 0] += nudge[i]
        course(history, plot, (0,1), color, f"TURN {item['turn']} · 6 u reference", "--" if i == 0 else "-")
    frames = past["section_frame_difference"]
    before, after = frames["vertical_frame_before"], frames["vertical_frame_whole"]
    for label, point, color in [
        ("Prior floor", before["floor"], GRAY), ("Filed ceiling → floor", after["floor"], TEAL),
        ("Successor ceiling", after["ceiling"], BLUE)
    ]:
        history.axhline(point[1], lw=1, ls=":", color=color)
        history.text(3.1, point[1]+.22, label, color=color, fontsize=8.2)
    history.set(xlim=(3,6), ylim=(-.5,12.75))
    history.legend(loc="center left", bbox_to_anchor=(.00,.68), frameon=False, fontsize=8)
    history.text(.04,.08,"Two line strokes offset for legibility.\nTheir measured centers coincide.",transform=history.transAxes,fontsize=8.5,color=GRAY)
    styles = [item["point"]["regarded"] for item in owner["coiling"]["stations"]]
    style(arc, "Prepared stations · fixed seated Eye", ("X (u)", "Y (u)"))
    course(arc, styles, (0,1), TEAL, "Prepared helical recurrence", lw=1.75)
    for j in [0,4,8,12,16]:
        mark(arc, styles[j], (0,1), f"{j}", TEAL)
    mark(arc, owner["body_optics"]["eye"]["origin"], (0,1), "Fixed Eye", BLUE)
    arc.text(.02,.08,"45° and ⅛ u per prepared station\nAcquired TURN offset held",transform=arc.transAxes,fontsize=9,color=INK)
    style(footing, "Two prepared Little ROUNDING Footings", ("Coil source interval (u)", "Course"))
    for y,(name,items) in enumerate(past["footing_comparisons"].items()):
        for i,item in enumerate(items):
            x,t = item["sourceInterval"]
            footing.broken_barh([(x,t-x)],(y-.16,.32),facecolors=[BLUE,TEAL][i],alpha=.8)
            footing.text((x+t)/2,y,str(i+1),va="center",ha="center",color="white",fontweight="bold")
    footing.set(yticks=[0,1],yticklabels=["WITHIN","ALONGSIDE"],ylim=(-.7,1.55),xlim=(-.24,13))
    footing.axvline(5.721096079,color=GRAY,lw=1,ls="--")
    footing.text(5.721096079,1.35,"5.721096",ha="center",fontsize=8.5,color=INK)
    footing.text(.02,.09,"Historical intervals share the dressed boundary.\nLesson Footing receipts and support held.",transform=footing.transAxes,fontsize=8.5,color=INK)
    save(fig, output)


def reciprocal(data, output):
    fig, (ax_a, ax_b, flow) = new_figure("Reciprocal Standing · separate apparatus and consequence", ncols=3, figsize=(16.4,6.2),
                                          gridspec_kw={"width_ratios":[1,1,1.12]})
    for role, ax, dims, display in [
        ("teacher",ax_a,(0,2),"A · teacher own native plan"),
        ("student",ax_b,(0,1),"B · student own native plan")
    ]:
        owner = data["owners"][role]
        chart = owner["chart"]
        local = owner["signed_owners"][chart]
        style(ax, display, ("X (u)", ["Z (u)","Y (u)"][chart=="B"]))
        course(ax, local["receiver"]["corners"],dims,BLUE,"Own saved TWO",":",close=True)
        course(ax, owner["consoling_surface"]["points"],dims,GRAY,"Own Consoling")
        cup = owner["cup_to_collar"]
        course(ax,[cup["cup"],cup["collar"]],dims,TEAL,"Cup / Collar reference",lw=1.3)
        mark(ax,owner["seat"],dims,"Traversaling Seat",TEAL)
        mark(ax,cup["cup"],dims,"RE-SOUNDING Cup",TEAL,(4,-13))
        mark(ax,local["here"]["point"],dims,"Own HERE",INK)
        mark(ax,local["two"]["point"],dims,"Own TWO",BLUE)
        mark(ax,local["holding_zeroes"]["tail"]["point"],dims,"Own Tail reference",RED,(4,-13))
        reference = data["reciprocal_reference_planes"]
        if supplement := data.get("ray_archways_supplement"):
            landmarks = supplement["owner_local"][role]["signed_landmarks"]
            signed = np.array([landmarks[k] for k in ["left_hip", "sacral", "right_hip"]])
            course(ax,signed,dims,RED,"Two hips / one sacral",lw=1.2)
            ax.scatter(signed[:,dims[0]], signed[:,dims[1]], color=RED, zorder=9, s=13)
            mark(ax,signed[1],dims,"Own sacral",RED,at=(7,-13))
        square = reference["A_real_here_in_A"] if role == "teacher" else reference["B_real_here_in_B"]
        course(ax, square["corners"], dims, GRAY, "Reliable HERE square", "--", close=True, lw=1)
        if role == "student":
            mark(ax,reference["A_projected_here_comparison_in_B"],dims,"A projected HERE",AMBER,at=(-50,12))
        else:
            mark(ax,reference["A_projected_here_comparison_in_A"]["center"],dims,"A projected HERE",AMBER,at=(-45,10))
        ax.legend(loc="lower left",fontsize=8,frameon=False)
        ax.set_aspect("equal",adjustable="datalim")
    flow.set(xlim=(0,1),ylim=(0,1),facecolor=PAPER)
    flow.axis("off")
    flow.set_title("Shared undertaking · grant and receipt offices",loc="left",color=INK,fontsize=12)
    labels = [
        ("A · Filed lesson / Billboard approach", "B elects private Regard · 39 marks", TEAL),
        ("B · independent RE-SEATING", "Own NINTH and TWO · physical approach held", BLUE),
        ("Voluntary full RE-STEP", "Actual consequence / source Tail held", RED),
        ("Separate Human Evaluationing", "Private Hand Memo or later update · held", AMBER),
    ]
    for i,(heading,body,color) in enumerate(labels):
        y = .82-i*.222
        flow.add_patch(FancyBboxPatch((.025,y-.071),.94,.135,boxstyle="round,pad=.015",facecolor=PAPER,
                                      edgecolor=color,linewidth=1.2,transform=flow.transAxes))
        flow.text(.07,y+.015,heading,transform=flow.transAxes,color=color,fontsize=11,fontweight="bold")
        flow.text(.07,y-.027,body,transform=flow.transAxes,color=INK,fontsize=8.6)
        if i<3:
            flow.annotate("",(.49,y-.150),(.49,y-.09),xycoords=flow.transAxes,arrowprops={"arrowstyle":"->","color":GRAY})
    flow.text(.025,.025,"B separately allows A to regard 20 local progress marks.",transform=flow.transAxes,
              color=INK,fontsize=8.5)
    save(fig, output)


def take_json(path):
    return json.loads(path.read_text())


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("native", type=Path)
    parser.add_argument("ordinary", type=Path)
    parser.add_argument("custody", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--browser-driver", type=Path)
    args = parser.parse_args()
    data = take_json(args.native)
    previous = take_json(HALLWAY / "bill-xxii-teacher-student-passage/verification.json")
    fit = take_json(HALLWAY / "bill-xxii-fitted-contact/verification.json")
    camera = take_json(HALLWAY / "bill-xxii-fashion-eligible-line/camera/verification.json")
    ordinary = take_json(args.ordinary)
    connect_native(data, ordinary, previous, fit, camera)
    if "archway_crossing" in data["common"]:
        ray_supplement(data, ordinary)
        if args.browser_driver:
            assert len(ordinary["crossing"]) == 2
            data["ray_archways_supplement"]["supplementary_browser_driver_sha256"] = hashlib.sha256(
                args.browser_driver.read_bytes()
            ).hexdigest()
    custody = take_json(args.custody)
    assert all(custody["checks"].values())
    for name, owner in data["owners"].items():
        assert custody[name]["frame"] == owner["frame"]
        assert custody[name]["authored_revision"] == owner["term"]
        assert owner["unrelated_holding_stale_sequence_and_wrong_revision_refused"]
    data["native_custody_replay"] = custody["checks"]
    archive = HALLWAY / "gobbs-cr143-framing"
    historical_comparisons(data, take_json(archive / "ordinary.json"), take_json(archive / "historical.json"))
    args.output.mkdir(parents=True, exist_ok=True)
    export_offices(data, args.output / "operand-register.csv")
    one_turn(data, args.output / "one-turn.png")
    succession(data, args.output / "successive-turns.png")
    reciprocal(data, args.output / "reciprocal-plan.png")
    output = json.dumps(data, indent=2, ensure_ascii=False) + "\n"
    assert "WITHHELD TEACHER KEY" not in output and "PRIVATE STUDENT NOTES" not in output
    (args.output / "operands.json").write_text(output)


if __name__ == "__main__":
    main()
