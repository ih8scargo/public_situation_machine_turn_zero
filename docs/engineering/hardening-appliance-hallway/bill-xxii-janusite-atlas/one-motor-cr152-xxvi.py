"""Replay the CR-152 signed reference geometry and generate the whole-Motor plate."""

import argparse
import csv
import json
import math
from pathlib import Path
import subprocess

EX = "4ce6a3dc5bb44ee39d870523465e127926e4d7fa"
ARCH = "lib/public_situation_machine_turn_zero/architecture/"
WORLD = "docs/architecture/inspectioning/machine-atlas/source-world.json"
LEGACY_HIPS = ((3.175, 1.18, -3.09), (2.825, 1.18, -3.09))
EPSILON = 1e-12


def q(point):
    x, y, z = point
    return x + 3, z + 5.02, 0.40 - y


def inverse(point):
    x, y, z = point
    return x - 3, 0.40 - z, y - 5.02


def subtract(a, b):
    return tuple(x - y for x, y in zip(a, b, strict=True))


def close(a, b):
    assert math.dist(a, b) < EPSILON, (a, b)


def coordinate(point):
    return " ".join(f"{value:.12g}" if abs(value) > 1e-14 else "0" for value in point)


def margins(point, triangle):
    distances = []
    for start, end in zip(triangle, triangle[1:] + triangle[:1], strict=True):
        x, _, z = subtract(end, start)
        dx, _, dz = subtract(point, start)
        distances.append((x*dz - z*dx) / math.hypot(x, z))
    return distances


def compare(a, b):
    assert len(a) == len(b)
    return max(max(math.dist(q(left), right), math.dist(inverse(right), left))
               for left, right in zip(a, b, strict=True))


def evidence(payload, world_zero):
    a, b = (payload[chart] for chart in "AB")
    lower_a, lower_b = (view["zero"]["lower"] for view in (a, b))
    upper_a, upper_b = (view["zero"]["upper"] for view in (a, b))
    workshop_a, workshop_b = (view["workshop"] for view in (a, b))
    aj, bj = (workshop["active_fitment"]["conjoint_investigation"] for workshop in (workshop_a, workshop_b))
    support_a, support_b = aj["support"], bj["support"]
    trial, trial_b = aj["trial"], bj["trial"]
    foot, sacral = support_a["grounding_line"]
    target = support_a["point"]
    height = workshop_a["cushion"]["bounds"][1][1]
    delta = subtract(sacral, foot)
    parameter = (height - foot[1]) / delta[1]
    close(tuple(x + parameter*d for x, d in zip(foot, delta, strict=True)), target)
    assert math.isclose(parameter, support_a["parameter"], abs_tol=EPSILON)
    current = margins(target, support_a["projected_support"])
    close(current, support_a["support_edge_margins"])
    older_triangle = [(x, height, z) for x, _, z in LEGACY_HIPS] + [(sacral[0], height, sacral[2])]
    earlier = margins(target, older_triangle)
    shifts = [math.dist(older, native) for older, native in
              zip(LEGACY_HIPS, support_a["three_native_pittons"][:2], strict=True)]
    assert all(value > 0.03 for value in shifts)
    assert current[0] > 0 and all(value < 0 for value in current[1:])
    assert earlier[0] > 0 and all(value < 0 for value in earlier[1:])
    assert math.dist(foot, world_zero) == 1

    lower = compare(lower_a["through_sacral"], lower_b["through_sacral"])
    upper = compare([upper_a["native_eye"], *upper_a["pretend"]["reference"]],
                    [upper_b["native_eye"], *upper_b["pretend"]["reference"]])
    tripod = compare(support_a["three_native_pittons"], support_b["three_native_pittons"])
    stock = compare(trial["course"]["forward"], trial_b["course"]["forward"])
    xt = compare(trial["second_xt_face"]["tie"], trial_b["second_xt_face"]["tie"])
    yt = compare(a["groundward"]["prepared_step"]["points"], b["groundward"]["prepared_step"]["points"])
    assert max(lower, upper, tripod, stock, xt, yt) < EPSILON
    for part in (trial, trial_b):
        assert part["course"]["reverse"] == list(reversed(part["course"]["forward"]))
        assert part["valve"]["incidence"] == -part["reverse_valve"]["incidence"]
        assert part["second_xt_face"]["contact"]["incidence"] == -part["second_xt_face"]["reverse_contact"]["incidence"]
        assert part["material_pressure"] is None and not part["qualified"]
    for view in (a, b):
        assert view["zero"]["upper"]["mounted_ray_origin"] is None
        assert view["zero"]["lower"]["originating_pinning"] is None
        assert view["u13"]["mounting"]["actual_return"]["finite_line"] is None
        assert view["workshop"]["cushion"]["fitted_support"] is None
        assert view["workshop"]["xt"]["mounted_joint"] is None
        assert view["groundward"]["computers"]["real_real"]["point"] is None
        assert all(face["mounted_receiver"] is None and len(face["candidates"]) == 4 and
                   all(slot["resolutioning"] is None for slot in face["candidates"]) for face in view["faces"])

    fixed_gaps = [a["u13"]["center"][0] - max(p[0] for p in face["boundary"]) for face in a["faces"]]
    assert fixed_gaps == [10, 10, 10, 7]
    assert a["u13"]["zeroeth"]["direction"] == [0, 0, 1]
    assert b["u13"]["zeroeth"]["direction"] == [0, 1, 0]
    print("Current signed margins:", coordinate(current))
    print("Antecedent comparator margins:", coordinate(earlier))
    print("Hip reference displacements:", coordinate(shifts))
    print("A↔B maximum geometric residual:", f"{max(lower, upper, tripod, stock, xt, yt):.3g}")
    print("Mouth→sacral / sacral→foot lengths:",
          coordinate([math.dist(x, y) for x, y in zip(lower_a["through_sacral"], lower_a["through_sacral"][1:])]))
    print("Historical CENTER X lower bounds:", fixed_gaps)
    return a, support_a, trial, [lower, upper, tripod, stock, xt, yt]


def write_ledger(output, a, support, trial, residuals):
    lower, upper, tripod, stock, xt, yt = residuals
    def geometry(points):
        return " → ".join(coordinate(p) for p in points)

    data = [
        ("Originating CENTER → finite comparators", "Reference and physical joint pending",
         "projectioning_law_u13.ex | projectioning_law_u13_mount.ex", "AtRestOutreading / Braining Stemming",
         geometry([a["u13"]["center"]]), "X lower bounds 10, 10, 10, 7 EX-TENTS. Actual finite_line NIL.",
         "Measured same-occurrence CENTER, independently oriented Bearing, transverse axis, both ordered contacts and finite receiver"),
        ("Upper ZERO and lower ZERO", "Prepared 45° and independent Regarding reference",
         "conjoint_zero.ex", "AtRestConjoint / NINTH two ZERO",
         geometry([a["zero"]["upper"]["native_eye"]]), f"A/B inverse {upper:.3g}. Mounted upper ray origin NIL.",
         "Independent upper pivot and supported transmission into the elected adjoining section"),
        ("Voicing mouth → sacral → foot", "Ordered geometric reference",
         "conjoint_zero.ex | traversaling_purchase.ex", "AtRestConjoint / NINTH two ZERO",
         geometry(a["zero"]["lower"]["through_sacral"]), f"A/B inverse {lower:.3g}. Originating PINNING NIL.",
         "Bound lower origin, finite sacral support and actual adjoining Groundward receiver"),
        ("Sacral/hips → Cushion and Pan", "Projected support comparison",
         "workshop_needle_collar.ex | conjoint_zero.ex", "AtRestConjoint / Workshop",
         geometry(support["three_native_pittons"]), f"A/B inverse {tripod:.3g}. Two negative margins. Contact and load NIL.",
         "Measured occupied Cushion/Pan support, contact normals, travel and load under the same occurrence"),
        ("Needle → Valve → Collar / four Cloth purchases", "Detached finite trial",
         "workshop_needle_collar.ex", "AtRestConjoint / Workshop",
         geometry(trial["course"]["forward"]), f"A/B inverse {stock:.3g}. Ordered inverse and signed Valve reversal. Pressure and loaded Cloth NIL.",
         "Supported sleeve and occupied allowable travel, Valve-Collar coupling, pressure law and loaded Cloth"),
        ("First XT", "Refused direct alignment",
         "workshop_needle_collar.ex", "AtRestConjoint / Workshop",
         geometry(trial["first_xt_axis"]["native_axis"]), "Closest finite gap 0.797756074 EX-TENT. Mount NIL.",
         "Finite installed mounting faces, directed axis and loaded transfer"),
        ("Second XT → Pocketing", "Prepared incidence and inverse",
         "workshop_needle_collar.ex | groundward_upstanding.ex", "AtRestConjoint / Workshop and Groundward plate",
         geometry(trial["second_xt_face"]["tie"]), f"A/B inverse {xt:.3g}. Incidence −0.988956041, inverse +0.988956041. Mount NIL.",
         "Both mounted ends, phase, actual supported sweep and load"),
        ("Groundward HERE / prepared HALFs", "Finite reference and ordered prepared step",
         "groundward_upstanding.ex | projectioning_manifold.ex", "AtRestLive / Groundward plate",
         geometry(a["groundward"]["prepared_step"]["points"]), f"A/B inverse {yt:.3g}. Developed 1, chord √0.5. Selected support NIL.",
         "Owner-local attachment, exact originating and receiving PINNING, separately qualified RE-STEP"),
        ("Groundward → Folder / authored File", "Provenance",
         "card_motor.ex | continuity_production.ex", "CardMotor.groundward_track and authorized source_line",
         "Spatial point NIL", "REAL REAL descriptor has no point. Independent synthetic File checks preserve association.",
         "Exact authorized owner, Holding, authored File and ordered Folder path bound to the physical occurrence"),
        ("YT TOWARD YT → next FROM", "Lawful succession",
         "continuity_production.ex | card_motor.ex", "Native Continuity Production",
         "Occurrence and phase scoped", "No advancing read. One selected successor requires a qualified RE-STEP and receipt.",
         "Matching source/receiver revision, TERM, entering TURN, Pocketing/address and qualified receipt"),
    ]
    with output.open("w", newline="") as handle:
        writer = csv.writer(handle, lineterminator="\n")
        writer.writerow(["signed_interface", "relation_kind", "executable", "native_sources_under_" + ARCH,
                         "consumer", "ordered_reference_A", "result_or_refusal", "smallest_missing_operand",
                         "actual_mount", "actual_load", "occurrence_binding"])
        for joint, kind, sources, consumer, coords, result, missing in data:
            writer.writerow([joint, kind, EX, sources, consumer, coords, result, missing, "NIL", "NIL", "NIL"])


def plot(output, a, support, trial, world_zero):
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt

    plt.rcParams.update({"svg.hashsalt": "psm-cr152", "font.family": "DejaVu Sans"})
    fig, axes = plt.subplots(2, 3, figsize=(13, 7.8), layout="constrained",
                            gridspec_kw={"height_ratios": (1, 1.2)})
    fig.suptitle("CR-152 · ONE Motor · filed and prepared references in Chart A", fontsize=16)
    series = [
        ("Voicing → sacral → foot", a["zero"]["lower"]["through_sacral"], "#345985", "-"),
        ("Prepared Needle–Valve–Cloth", trial["course"]["forward"], "#a15b14", "--"),
        ("Prepared second XT", trial["second_xt_face"]["tie"], "#7d3786", "--"),
    ]
    triangle = support["projected_support"]
    for col, (i, j, title) in enumerate(((0, 2, "Plan"), (0, 1, "Elevation"), (2, 1, "Transverse"))):
        overview, detail = axes[:, col]
        for axis in (overview, detail):
            for label, points, color, line in series:
                axis.plot([p[i] for p in points], [p[j] for p in points], line, color=color,
                          marker=".", linewidth=1.5, label=label)
            axis.plot(world_zero[i], world_zero[j], "s", color="#2d827b", markersize=5, label="World ZERO")
            eye = a["zero"]["upper"]["native_eye"]
            axis.plot(eye[i], eye[j], "D", color="#5a4566", markersize=4, label="Upper ZERO Eye reference")
            axis.set(xlabel=f"{'XYZ'[i]} (EX-TENTS)", ylabel=f"{'XYZ'[j]} (EX-TENTS)")
            axis.grid(alpha=0.24)
            axis.margins(.16)
        ray = a["u13"]["zeroeth"]["line"]
        overview.plot([p[i] for p in ray], [p[j] for p in ray], color="#252936", marker=".",
                      label="Historical U13 Bearing")
        overview.set_title(title + " · overview")
        detail.set_title(title + " · Groundward detail")
        closed = triangle + triangle[:1]
        detail.plot([p[i] for p in closed], [p[j] for p in closed], linestyle=":", color="#b93d33",
                    marker="o", markersize=4, label="Projected support triangle")
        candidate = support["point"]
        detail.plot(candidate[i], candidate[j], "x", color="#b93d33", markersize=8, label="Rejected support hit")
    handles, labels = axes[1, 0].get_legend_handles_labels()
    h, l = axes[0, 0].get_legend_handles_labels()
    fig.legend(handles + h[-1:], labels + l[-1:], loc="outside lower center", ncols=4, frameon=False, fontsize=8)
    fig.savefig(output, metadata={"Date": None, "Description": "Filed or prepared comparisons. Folder provenance is unplotted."})
    plt.close(fig)
    if output.suffix == ".svg":
        output.write_text("\n".join(line.rstrip() for line in output.read_text().splitlines()) + "\n")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("native_json", type=Path)
    parser.add_argument("output_directory", type=Path)
    args = parser.parse_args()
    world = json.loads(subprocess.check_output(["git", "show", f"{EX}:{WORLD}"]))
    world_zero, ground_foot, _ = world["fixed"]["zero_one"]
    payload = json.loads(args.native_json.read_text())
    a, support, trial, residuals = evidence(payload, world_zero)
    close(ground_foot, support["grounding_line"][0])
    write_ledger(args.output_directory / "one-motor-cr152-xxvi.csv", a, support, trial, residuals)
    plot(args.output_directory / "one-motor-cr152-xxvi.svg", a, support, trial, world_zero)


if __name__ == "__main__":
    main()
