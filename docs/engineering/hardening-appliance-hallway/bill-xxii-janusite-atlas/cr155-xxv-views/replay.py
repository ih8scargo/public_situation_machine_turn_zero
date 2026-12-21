"""Replay CR-155 signed comparisons and redraw the eight XXV source views."""
import argparse
import hashlib
import json
import subprocess
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle
import numpy as np

HERE = Path(__file__).resolve().parent
CARD = "priv/grounding/twentieth/twentieth-c-relationings.json"
WORLD = "docs/architecture/inspectioning/machine-atlas/source-world.json"
EXPORT = "docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/fifth-purchase-cr155-a-b.json"
SEAL = "f5f4847ed52a81f884732c63a7c5a0912d3b1b2e"
Q = np.array([[1, 0, 0], [0, 0, 1], [0, -1, 0]])
OFFSET = np.array([3, 5.02, 0.4])
TOL = 1e-10
BLUE, GREEN, ORANGE, INK = "#25517c", "#13675d", "#b24427", "#172635"


def source(path, build):
    raw = subprocess.check_output(["git", "show", f"{build}:{path}"], cwd=HERE)
    return json.loads(raw), hashlib.sha256(raw).hexdigest()


def close(actual, expected):
    np.testing.assert_allclose(actual, expected, rtol=0, atol=TOL)


def to_b(p):
    return np.asarray(p) @ Q.T + OFFSET


def to_a(p):
    return (np.asarray(p) - OFFSET) @ Q


def norm(p):
    return np.linalg.norm(p)


def unit(p):
    return p / norm(p)


def point_at(p, d, q, n):
    operand = n @ d
    if norm(d) < TOL or abs(operand) < TOL:
        return None
    t = (n @ (q - p)) / operand
    return float(t), p + t * d


def directed_faces(line, bounds, segment):
    p, endpoint = np.asarray(line)
    d = endpoint - p
    lo, hi = np.asarray(bounds)
    normal = np.array([0, 0, 1])
    faces = []
    for z in (lo[2], hi[2]):
        q = np.array([0, 0, z])
        t, hit = point_at(p, d, q, normal)
        # Start at the authored endpoint and take the opposed direction.
        rt, rhit = point_at(to_b(endpoint), -Q @ d, to_b(q), Q @ normal)
        close([rt, *to_a(rhit)], [1 - t, *hit])
        miss = np.maximum(np.maximum(lo[:2] - hit[:2], hit[:2] - hi[:2]), 0)
        in_face = bool(np.max(miss) < TOL)
        directed = bool(t >= 0 and (not segment or t <= 1))
        faces.append(dict(t=t, reverse_parameter=rt, point=hit, point_B=rhit,
                          face_miss_XY=miss, directed=directed, within_face=in_face,
                          result="finite hit" if directed and in_face else "NIL"))
    delta = faces[1]["point"] - faces[0]["point"]
    delta_b = faces[0]["point_B"] - faces[1]["point_B"]
    close(delta_b, -(Q @ delta))
    return dict(faces=faces, forward_plane_delta=delta, reverse_plane_delta_B=delta_b)


def curvature(points, i):
    a, b, c = points[i - 1:i + 2]
    ab, bc = b - a, c - b
    bend = np.cross(ab, bc)
    k = 2 * norm(bend) / (norm(ab) * norm(bc) * norm(c - a))
    if norm(bend) < TOL:
        return k, None, None, None
    tangent, binormal = unit(c - a), unit(bend)
    return k, tangent, np.cross(binormal, tangent), binormal


def profile(points):
    return np.array([curvature(points, i)[0] for i in range(1, len(points) - 1)])


def frame(curve, i):
    k, tangent, normal, binormal = curvature(curve, i)
    reverse = curvature(curve[::-1], len(curve) - i - 1)
    close([reverse[0], *reverse[1], *reverse[2], *reverse[3]],
          [k, *(-tangent), *normal, *(-binormal)])
    b = curvature(to_b(curve), i)
    close([b[0], *b[1], *b[2], *b[3]],
          [k, *(Q @ tangent), *(Q @ normal), *(Q @ binormal)])
    return dict(station=i, point=curve[i], k=k, tangent=tangent, normal=normal,
                binormal=binormal, reverse_tangent=reverse[1], reverse_binormal=reverse[3])


def azimuth(vector, confirmed):
    x, y, z = vector
    if not confirmed or np.hypot(x, z) < TOL:
        return None
    return float(np.degrees(np.arctan2(x, -z)) % 360)


def compare_native_packets(native, card, world):
    export, digest = source(EXPORT, SEAL)
    assert export["build"] == native["build"]
    assert export["charts"] == native["packets"]
    packets = {chart: {r["id"]: r["evidence"] for r in reading["studies"]}
               for chart, reading in export["charts"].items()}
    a, b = (packets[chart] for chart in ("A", "B"))
    for chart, reading in export["charts"].items():
        assert reading["share"] is None and reading["motor_turned"] is False and reading["synthetic"]
        assert list(packets[chart]) == [f"{n:02d}" for n in range(1, 9)]
    for views in packets.values():
        assert views["01"]["standing"][0]["cob"] != views["01"]["standing"][1]["cob"]
        assert views["01"]["received_regard"] is None
        require_none = {"03": ["authorized_exchange", "current_consent", "return_receipt"],
                        "04": ["clearance", "supported_wedging"],
                        "05": ["physical_cup_receiver", "loaded_joint", "reciprocal_material_receipt"],
                        "06": ["retained_four", "actual_fifth", "actual_support"],
                        "07": ["material_curvature_binding", "lattice_join", "occupied_clearance"]}
        for number, keys in require_none.items():
            assert all(views[number][key] is None for key in keys)
        assert set(views["02"]["publication_preview"].values()) == {None}
        assert views["02"]["confirmed"] is False
        assert views["08"]["continuity"]["entering_turn"] == 0
        assert views["08"]["folder"]["authorized_acquired_file"] is None
    close(to_a(b["02"]["signed_position"]), a["02"]["local_position"])
    close(Q.T @ np.asarray(b["02"]["signed_heading"]), a["02"]["local_heading"])
    close(b["02"]["returned_heading"], a["02"]["local_heading"])

    rays = {"Eye": a["04"]["eye"], "Light": a["04"]["light"],
            "Voicing comparison": a["04"]["voicing"]}
    close(a["04"]["voicing"]["path"], card["paths"]["c-voice"][0])
    close(to_a(b["04"]["voicing"]["path"]), card["paths"]["c-voice"][0])
    for af, bf in zip(a["04"]["surfaces"], b["04"]["surfaces"], strict=True):
        close(to_a(bf["corners"]), af["corners"])
        zvalue = af["corners"][0][-1]
        bounds = np.asarray(world["stock"][af["source"]]["bounds"])[:, :2]
        for name, ray in rays.items():
            o, d = (np.asarray(ray[k]) for k in ("origin", "direction"))
            t, hit = point_at(o, d, np.array([0, 0, zvalue]), np.array([0, 0, 1]))
            finite = bool(t >= 0 and np.all(hit[:2] >= bounds[0]) and np.all(hit[:2] <= bounds[1]))
            ah, bh = af["hits"][name], bf["hits"][name]
            close([ah["parameter"], ah["reverse_parameter"], *ah["point"]], [t, -t, *hit])
            close([bh["parameter"], bh["reverse_parameter"], *to_a(bh["point"])], [t, -t, *hit])
            assert ah["forward_inside"] == bh["forward_inside"] == finite
        assert af["eye_to_voicing"] is None and bf["eye_to_voicing"] is None

    close(to_a(b["05"]["prepared_needle"]), a["05"]["prepared_needle"])
    close(to_a(b["05"]["reverse"]), a["05"]["prepared_needle"][::-1])
    f, r = a["06"]["reference"], b["06"]["reference"]
    close(to_a(b["06"]["surrounding_four"]), native["pocket_plane"]["corners"])
    close(to_a(r["from"]), f["from"])
    close(to_a(r["toward"]), f["toward"])
    close(r["forward"], Q @ np.asarray(f["forward"]))
    close(r["reverse"], -(Q @ np.asarray(f["forward"])))
    close(r["tangent"], Q @ np.asarray(f["tangent"]))
    close(a["06"]["bellows"]["sight"], native["bellows"]["sight"])
    close(to_a(b["06"]["bellows"]["comparator"]), native["bellows"]["comparator"])

    points = np.asarray(a["07"]["points"])
    computed = curvature(points, 1)
    close([computed[0], *computed[1], *computed[3]],
          [a["07"]["reference_curvature"], *a["07"]["tangent"], *a["07"]["binormal"]])
    close(to_a(b["07"]["points"]), points)
    close(b["07"]["binormal"], Q @ computed[3])
    close(to_a(b["08"]["groundward"]["foot"]), a["08"]["groundward"]["foot"])
    close(to_a(b["08"]["table"]["center"]), a["08"]["table"]["center"])
    return {"seal": SEAL, "sha256": digest, "separate_chart_packets": [8, 8],
            "export_exactly_matches_local_native_read": True,
            "structural_out_A": f["forward"], "structural_out_B": r["forward"],
            "eye_direction_A": a["04"]["eye"]["direction"], "light_direction_A": a["04"]["light"]["direction"],
            "prepared_cloth_difference_degrees": a["05"]["cloth"]["signed_elevation_difference"],
            "curvature_stations": a["07"]["stations"], "curvature_inverse_extents": computed[0]}


def draw(data, native, world, out, extension):
    plt.rcParams.update({"svg.hashsalt": "cr155-xxv", "svg.fonttype": "none",
                         "font.family": "DejaVu Sans", "axes.spines.top": False,
                         "axes.spines.right": False, "axes.labelcolor": INK, "text.color": INK})
    out.mkdir(parents=True, exist_ok=True)
    build = native["build"][:8]

    def layout(n, title, source_label, detail, graphical=True):
        fig, axes = plt.subplots(1, 2, figsize=(11, 5.35), facecolor="#f7f8fa")
        fig.subplots_adjust(left=.09, right=.96, bottom=.25, top=.76, wspace=.3)
        fig.text(.08, .91, title, fontsize=21, weight="bold")
        fig.text(.08, .84, f"CR-155 · Bill Green XXV · {n:02d}/08 · {build} · {source_label}",
                 fontsize=10, color=BLUE)
        fig.text(.08, .075, detail, fontsize=9.3, linespacing=1.38, color=INK)
        for ax in axes:
            ax.set_facecolor("#f7f8fa")
            if graphical:
                ax.grid(alpha=.2)
            else:
                ax.axis("off")
        return fig, axes

    def save(fig, n):
        meta = {"Date": None} if extension == "svg" else {}
        path = out / f"view-{n:02d}.{extension}"
        fig.savefig(path, metadata=meta, dpi=130)
        if extension == "svg":
            path.write_text("\n".join(row.rstrip() for row in path.read_text().splitlines()) + "\n")
        plt.close(fig)

    def steps(ax, heading, rows):
        ax.set_title(heading, color=BLUE, loc="left", fontsize=13, pad=10)
        for i, row in enumerate(rows):
            y = .94 - i * .205
            ax.text(.01, y, row[0], fontsize=11.1, weight="bold", va="top", color=INK)
            ax.text(.01, y - .082, row[1], fontsize=9.4, va="top", color=BLUE)

    def path(ax, points, components, **style):
        points = np.asarray(points)
        ax.plot(points[:, components[0]], points[:, components[1]], **style)

    def box(ax, bounds, dims, label, color):
        lo, hi = np.asarray(bounds)[:, list(dims)]
        ax.add_patch(Rectangle(lo, *(hi - lo), fc=color, ec=color, alpha=.25, label=label))
        ax.update_datalim([lo, hi]); ax.autoscale_view()

    fig, (a, b) = layout(1, "ONE ordinary Coming-Aboard", "Private route and Hailing",
        "A and B stand as separate owners throughout. The Situation Cartridge is a historical furnishing reference.\n"
        "The exact historical Invitationing Storybook and the proposed sponsored Bobbing-to-COB handoff remain held.", False)
    steps(a, "A furnishes a bounded Regarding", [("A’s own Floatationing TupleShip", "A elects an eligible source in A’s own Standing."),
        ("Review audience and scope", "The existing private Hailing preview precedes confirmation."),
        ("B encounters the Bobbing Thing", "One ordinary entrance in the synthetic story.")])
    steps(b, "B responds from B’s Perch", [("B’s own COB points TOWARD", "B’s own Square and account establish the receiving frame."),
        ("A’s Regarding remains source bound", "The existing reader checks the current grant and source."),
        ("B may receive, return or decline", "Acquisition and a new disclosure require further election.")])
    save(fig, 1)

    fig, (a, b) = layout(2, "Human Registrationing", "Synthetic tangent frame",
        "EX-TENTS in the two native charts. Synthetic tangent coordinates are metres in an independent toy frame.\n"
        "The 30° yaw is a separate synthetic election. The preview bears no terrestrial authority.", False)
    steps(a, "Signed chart correspondence", [("A sample (2, 1, −3)", "B position (5, 2.02, −0.60) · inverse returns A."),
        ("Direction (1, 0, −1)", "B direction (1, −1, 0) · translation stays with points."),
        ("Exploratory bearing 45°", "+UP, zero and unconfirmed compass each yield NIL.")])
    steps(b, "Separate decisions", [("Synthetic tangent registration", "Origin, yaw, units, validity and uncertainty are explicit."),
        ("Human confirmation", "The sample and heading stay provisional until elected."),
        ("Furnishing confirmation", "Preview precision, recipient and duration separately.")])
    save(fig, 2)

    fig, (a, b) = layout(3, "A → B → A Resounding", "Synthetic provenance ledger",
        "A and B are independently constituted. Chart B alone conveys no authority. Withdraw stops future eligible reads\n"
        "within the existing scope. Previously viewed or retained material stays outside that control.", False)
    steps(a, "Prospective separately elected course", [("A / A-square / A-origin", "A confirms the B-bound Regarding and scope."),
        ("B / B-square / B-source", "B receives the Regarding; B’s source stays independent."),
        ("A / A-square / A-origin", "Only a separate B→A election could furnish a new Regarding.")])
    steps(b, "Reciprocal refusal controls", [("No Resounding", "Pocketings retain A’s original TupleShip and Square."),
        ("Receiver, source or scope fails", "Withhold on stale, revoked, foreign or unavailable scope."),
        ("Separate physical and legal gates", "Mounting and Pending Unbuttoning both require evidence.")])
    save(fig, 3)

    lines = data["incidence"]["lines"]
    fig, (a, b) = layout(4, "Seated incidence and finite stock", "A · Y–Z section / axial detail",
        "The Eye→Cross leg reaches Glass and stops inside Monitor. Eye, Light and Voice maintain their own directed operands.\n"
        ".040 Ribbon exceeds the .015 open axial interval by .025. Finite common wedging remains NIL.")
    for name, color in zip(lines, [BLUE, ORANGE, GREEN, "#78567a", "#395c70", "#76601b"]):
        path(a, lines[name], (2, 1), marker="o", ms=3, label=name, color=color)
    for name in ("cb:glass", "cb:monitor"):
        box(a, world["stock"][name]["bounds"], (2, 1), name[3:], "#8497aa")
    a.set(xlabel="A Z / EX-TENTS", ylabel="A Y / EX-TENTS")
    a.legend(fontsize=7, loc="upper left")
    for y, (name, first, last, color) in enumerate([
        ("Glass", -1.034, -1.025, BLUE), ("Monitor", -1.01, -.99, GREEN),
        ("±.020", -1.02, -.98, ORANGE), ("±.040", -1.04, -.96, "#78567a")]):
        b.barh(y, last - first, left=first, color=color, height=.56)
    b.axvspan(-1.025, -1.01, alpha=.13, color=GREEN)
    b.set(xlabel="A Z / EX-TENTS", yticks=range(4),
          yticklabels=["Glass", "Monitor", "±.020 cube", "±.040 cube"], xlim=(-1.047, -.954))
    b.invert_yaxis()
    save(fig, 4)

    fig, (a, b) = layout(5, "Sailcloth, Cup and Valve Collar", "A · signed source courses",
        "Cup→Collar and reverse use the two filed bases and preserve the ordered four corners.\n"
        "The +50.710593° approach comparison, fixed Valve and Bar retain distinct axes. Material mounting is NIL.")
    c = native["charts"]["A"]["collar"]["cupToCollar"]
    for points, label, color in [(c["purchases"], "Cup cloth", BLUE),
                                  (c["transported"], "Collar comparison", GREEN),
                                  (native["valve"]["flap"]["outline"], "Valve flap", ORANGE)]:
        path(a, [*points, points[0]], (0, 2), label=label, color=color, marker="o", ms=3)
    path(a, native["charts"]["A"]["bar"], (0, 2), label="Bar", color="#78567a")
    a.set(xlabel="A X / EX-TENTS", ylabel="A Z / EX-TENTS", aspect="equal")
    a.legend(fontsize=8)
    valve = native["valve"]["route"]
    path(b, [valve["origin"], valve["toward"]], (2, 1), color=ORANGE, lw=2, label="Valve +UP")
    cros = native["charts"]["A"]["collar"]["crossing"]["twoTowardThree"]
    path(b, cros, (2, 1), label="Seat→Table reference", color=BLUE, marker="o")
    box(b, world["stock"]["cb:seat"]["bounds"], (2, 1), "Seat stock", BLUE)
    box(b, world["stock"]["cb:table"]["bounds"], (2, 1), "Table stock", GREEN)
    b.set(xlabel="A Z / EX-TENTS", ylabel="A Y / EX-TENTS")
    b.legend(fontsize=8)
    save(fig, 5)

    fig, (a, b) = layout(6, "Bellows FOUR and prospective FIFTH", "Card C Bellows / native OUT control",
        "Slice 0 has a .620 square and a separately filed .180 × .140 opening. Eye projection is reversible.\n"
        "The OUT comparison meets the FOUR plane beyond its endpoint (t = 1.043063). Commissioned FIFTH contact is NIL.")
    bell = native["bellows"]
    for points, lab, color, style in [(bell["section"], "Source FOUR", BLUE, "-"),
            (bell["opening"], "Filed opening", GREEN, "-"),
            (data["bellows"]["projected_corners"], "Projected FOUR", ORANGE, "--")]:
        path(a, [*points, points[0]], (0, 1), label=lab, color=color, ls=style)
    a.set(xlabel="A X / EX-TENTS", ylabel="A Y / EX-TENTS", aspect="equal")
    a.legend(fontsize=8, loc="lower center")
    path(b, bell["sight"], (2, 1), color=BLUE, marker="o", label="Eye to section center")
    path(b, native["pointing"]["outComparison"], (2, 1), color=ORANGE, marker="o", label="OUT comparison")
    p = native["optics"]["five_control"]["from"]
    b.scatter(p[2], p[1], color=GREEN, marker="D", label="five_control (X omitted)")
    b.set(xlabel="A Z / EX-TENTS", ylabel="A Y / EX-TENTS")
    b.legend(fontsize=8)
    save(fig, 6)

    fig, (a, b) = layout(7, "JANUSITE source curvature and Footing", "Native profile / trial stock",
        "Curvature uses adjacent samples in each source’s own frame. Normal persists on course reversal.\n"
        "The reliable 3 EX-TENT reference and gauge-6-x are comparisons. Footing fit and Flowering remain held.")
    for name, samples, color in [("Snail reference", native["snail"]["samples"], BLUE),
                                  ("Footing 1", native["coil"]["sections"], ORANGE),
                                  ("Layering ZERO coil", [{"point": p} for p in native["layer_coil"]["paths"][0]], GREEN)]:
        curve = np.array([r["point"] for r in samples])
        path(a, curve, (0, 2), label=name, color=color)
        arc = np.hstack(([0], np.cumsum(np.linalg.norm(np.diff(curve, axis=0), axis=1))))
        b.plot(arc[1:-1], profile(curve), label=name, color=color)
    a.set(xlabel="Source X / local extent", ylabel="Source Z / local extent", aspect="equal")
    b.set(xlabel="Source arc length / local extent", ylabel="Curvature / local extent⁻¹")
    a.legend(fontsize=8); b.legend(fontsize=8)
    save(fig, 7)

    fig, (a, b) = layout(8, "ONE Diorama and two original Squares", "Groundward section / settled witness",
        "The Floor-to-Seat source and Table are shown in the fixed A chart. Owner-local Squares remain distinct.\n"
        "Settled Return/reload at TURN 0 comes from Gobbs’s exact-build browser witness. XXV independently replayed the source.")
    for name, color in [("cb:seat", INK), ("cb:table", GREEN),
                        ("cb:monitor", BLUE), ("cb:glass", ORANGE)]:
        box(a, world["stock"][name]["bounds"], (2, 1), name[3:], color)
    path(a, world["fixed"]["zero_one"], (2, 1), color=INK, marker="o", label="ZERO→Seat")
    eye = native["body"]["seatedEye"]
    a.scatter(eye[2], eye[1], color=BLUE, marker="D", label="Seated Eye")
    a.set(xlabel="A Z / EX-TENTS", ylabel="A Y / EX-TENTS")
    a.legend(fontsize=7, loc="upper left")
    b.axis("off")
    steps(b, "Return and locality", [("Owner A retains A-square", "A-first ordinary pointer witness · TURN 0."),
        ("Owner B retains B-square", "B-first ordinary touch witness · TURN 0."),
        ("Grounding Folder previews only", "Three candidates; physical PIN and shared mount NIL.")])
    save(fig, 8)


def main():
    cli = argparse.ArgumentParser()
    cli.add_argument("--format", choices=("svg", "png"), default="svg")
    cli.add_argument("--out", type=Path, default=HERE)
    args = cli.parse_args()
    native = json.loads((HERE / "native-probe.json").read_text())
    build = native["build"]
    card, card_hash = source(CARD, build)
    world, world_hash = source(WORLD, build)
    native_compare = compare_native_packets(native, card, world)
    close(Q @ Q.T, np.eye(3))
    close(np.linalg.det(Q), 1)

    # A synthetic terrestrial tangent frame in metres, independently elected.
    # Native +Y maps to synthetic Up; native +Z maps away from synthetic North at zero yaw.
    yaw = np.radians(30)
    tangent_basis = np.array([[np.cos(yaw), 0, -np.sin(yaw)],
                              [-np.sin(yaw), 0, -np.cos(yaw)], [0, 1, 0]])
    location = np.array([2, 1, -3])
    heading = np.array([1, 0, -1])
    tangent_origin = np.array([20, -10, 4])
    meters_per_extent = 2
    tangent_point = tangent_origin + meters_per_extent * tangent_basis @ location
    tangent_heading = tangent_basis @ heading
    close((tangent_basis.T @ (tangent_point - tangent_origin)) / meters_per_extent, location)
    close(tangent_basis.T @ tangent_heading, heading)
    close(to_a(to_b(location)), location)
    close(Q.T @ (Q @ heading), heading)
    assert azimuth(heading, True) == 45
    assert all(azimuth(v, confirmation) is None for v, confirmation in
               [(heading, False), ([0, 1, 0], True), ([0, 0, 0], True)])
    z = np.array([0, 0, 1])
    assert all(point_at(np.zeros(3), v, z, z) is None for v in [np.zeros(3), [1, 0, 0]])

    optics = native["optics"]
    eye, light = (optics[key] for key in ("eye", "aimed_light"))
    voice = card["paths"]["c-voice"][0]
    mouth = card["paths"]["c-mouth-to-slate"][0]
    lines = {"Eye": [eye["from"], eye["toward"]], "Light": [light["from"], light["toward"]],
             "Voice 1": voice[:2], "Voice 2": voice[1:], "Mouth→Slate": mouth}
    regarding_origin = np.asarray(native["body"]["seatedEye"])
    regarding_target = np.asarray(native["pointing"]["origin"])
    central_regard = [regarding_origin, regarding_target]
    regarded = {stock: directed_faces(central_regard, world["stock"][stock]["bounds"], True)
                for stock in ("cb:glass", "cb:monitor")}
    assert [r["result"] for r in regarded["cb:glass"]["faces"]] == ["finite hit", "finite hit"]
    assert [r["result"] for r in regarded["cb:monitor"]["faces"]] == ["finite hit", "NIL"]
    lines["Eye→Cross"] = central_regard
    finite = {name: {stock: directed_faces(line, world["stock"][stock]["bounds"], name.startswith("Voice") or name == "Mouth→Slate")
                     for stock in ("cb:glass", "cb:monitor")} for name, line in lines.items() if name != "Eye→Cross"}
    assert all(face["result"] == "NIL" for row in finite.values()
               for stock in row.values() for face in stock["faces"])
    close(finite["Eye"]["cb:glass"]["faces"][0]["face_miss_XY"], [0, .707648888888889])
    intervals = {k: np.array(world["stock"][f"cb:{k}"]["bounds"])[:, i]
                 for k, i in [("monitor", 2), ("glass", 2), ("table", 1)]}
    monitor, glass = intervals["monitor"], intervals["glass"]
    gap = monitor[0] - glass[1]
    overlap = lambda a, b: max(0, min(a[1], b[1]) - max(a[0], b[0]))
    full, half = np.array([-1.02, -.98]), np.array([-1.04, -.96])
    clearances = [gap, .04 - gap, full[0] - glass[1], overlap(full, monitor), overlap(half, glass)]
    close(clearances, [.015, .025, .005, .020, .009])

    pair = native["charts"]
    for key in ["cup", "collar", "purchases", "transported", "recovered"]:
        close(to_a(pair["B"]["collar"]["cupToCollar"][key]), pair["A"]["collar"]["cupToCollar"][key])
    for chart in pair.values():
        c = chart["collar"]["cupToCollar"]
        cup, collar = np.asarray(c["cup"]), np.asarray(c["collar"])
        cb, rb = np.asarray(c["cupBasis"]), np.asarray(c["collarBasis"])
        local = (np.asarray(c["purchases"]) - cup) @ cb.T
        close(local @ rb + collar, c["transported"])
        close((np.asarray(c["transported"]) - collar) @ rb.T @ cb + cup, c["purchases"])
        close(c["inverseResidual"], 0)
        close(chart["collar"]["xtTowardYt"], chart["collar"]["ytToXt"][::-1])
        close(chart["collar"]["crossing"]["threeTowardTwo"],
              chart["collar"]["crossing"]["twoTowardThree"][::-1])
        v = chart["collar"]["valve"]
        close(v["roundTripResidual"], 0)
        close(np.asarray(v["collarCoordinates"]) @ rb + collar, v["section"])
    close(to_a(pair["B"]["bar"]), pair["A"]["bar"])
    close(to_a(pair["B"]["collar"]["valve"]["section"]), pair["A"]["collar"]["valve"]["section"])
    assert native["readiness"]["centered_receiver"]["mounting"] is None
    assert native["readiness"]["mounted_bar"] is None and native["readiness"]["fitted_support"] is None
    assert native["readiness"]["applied_twist"] is False and native["valve"]["installed_actuation"] is None

    bell = native["bellows"]
    assert bell == card["bellows"][0]
    section, opening = np.asarray(bell["section"][:4]), np.asarray(bell["opening"][:4])
    sight = np.asarray(bell["sight"][0])
    projected = [point_at(sight, corner - sight, opening[0], z)[1] for corner in section]
    for corner, projection in zip(section, projected):
        back = point_at(to_b(sight), Q @ (projection - sight), to_b(corner), Q @ z)
        close(to_a(back[1]), corner)
    center = np.mean(section, axis=0)
    close(center, bell["reference"])
    close(np.ptp(section, axis=0), [.62, .62, 0])
    close(np.ptp(opening, axis=0), [.18, .14, 0])
    origin, outward = np.asarray(native["pointing"]["outComparison"])
    _, inward = np.asarray(native["pointing"]["reciprocalComparison"])
    close(outward - origin, origin - inward)
    close(norm(outward - origin), .5)
    five = np.asarray(optics["five_control"]["from"])
    five_offset = five - center
    close(Q.T @ (to_b(five) - to_b(center)), five_offset)
    assert native["fifth_at_rest"] is None and norm(outward - five) > 1

    pocket = native["pocket_plane"]
    pc, pb = np.asarray(pocket["center"]), np.asarray(pocket["basis"])
    d = outward - origin
    t, hit = point_at(origin, d, pc, pb[2])
    rt, rp = point_at(to_b(outward), -Q @ d, to_b(pc), Q @ pb[2])
    close([rt, *to_a(rp)], [1 - t, *hit])
    local = (hit - pc) @ pb.T
    assert abs(t - 1.043062831) < 1e-9
    assert np.max(np.abs(local[:2])) < 2 and t > 1 and rt < 0
    tb, _ = point_at(origin, d, center, z)
    close(tb, -.0989949493661167)
    ts, _ = point_at(sight, center - sight, np.array([0, 0, glass[0]]), z)
    assert ts > 1

    layer_coil = np.array(native["layer_coil"]["paths"][0])
    matched_coil = frame(layer_coil, 96)
    matched_coil["stride_two_k"] = curvature(layer_coil[94:99:2], 1)[0]
    np.testing.assert_allclose([matched_coil["k"], matched_coil["stride_two_k"]],
                               [.659242326, .659234459], rtol=0, atol=1e-9)

    snail = np.array([row["point"] for row in native["snail"]["samples"]])
    coil = np.array([row["point"] for row in native["coil"]["sections"]])
    rail = np.array([row["point"] for row in world["rail"]])
    straight = np.array([[-1, 0, 0], [0, 0, 0], [1, 0, 0]])
    assert curvature(straight, 1) == (0, None, None, None)
    for curve in [snail, coil, rail, layer_coil]:
        close(profile(curve), profile(to_b(curve)))
        close(profile(curve) / 2, profile(2 * curve))
    for a, b, d, _ in np.array([row["corners"] for row in native["coil"]["sections"]]):
        close([norm(a - b), norm(b - d)], [.16, .04])
    control = np.asarray(native["cubic"]["reference"]["points"])
    close(profile(control), np.full(len(control)-2, 1 / 1.5))
    close(native["footing"]["reliable"]["extent"], 3)
    increments = [3 * 2.0**(-i) for i in range(1, 9)]
    assert next(i for i, depth in enumerate(increments, 1) if depth < .04) == 7

    data = {
        "build": build, "gobbs_exact_export": native_compare, "source_sha256": {CARD: card_hash, WORLD: world_hash},
        "frame": {"Q_A_to_B": Q, "offset_A_to_B": OFFSET, "A": location, "B": to_b(location),
                  "direction_A": heading, "direction_B": Q @ heading, "confirmed_preview_deg": 45,
                  "unconfirmed_deg": None, "vertical_deg": None, "zero_deg": None,
                  "tangent_origin_m": tangent_origin, "toy_yaw_deg": 30, "meters_per_extent": meters_per_extent,
                  "point_m": tangent_point, "vector_ENU": tangent_heading, "sample_validity_fixture": "epoch 10 through 15",
                  "sample_uncertainty_m": .25,
                  "synthetic_share_preview": {"recipient": "synthetic/B", "precision_m": 1, "duration_ticks": 2,
                                              "confirmed": False, "includes_heading": False},
                  "production_disclosure": None},
        "provenance": {"A_square": "synthetic/A/original", "B_square": "synthetic/B/original",
                      "A_source": "synthetic/A/Regarding-1", "B_source": "synthetic/B/Regarding-2",
                      "receiving_only_return_square": "synthetic/A/original", "without_resounding": "A-local Pocketings",
                      "new_confirmation_B_to_A": "required separately",
                      "adverse_expected_scope": ["anonymous", "missing consent", "wrong recipient", "wrong owner",
                          "forwarded or changed scope", "expired or superseded", "stale source", "withdrawn",
                          "regard without acquisition", "no separately elected reciprocal view"],
                      "evidence_type": "synthetic storyboard and committed guard source review"},
        "incidence": {"lines": lines, "finite": finite, "seated_eye_to_cross_segment": regarded,
                      "thickness_intervals": intervals,
                      "open_axial_gap": gap, "ribbon_excess_over_gap": .04 - gap,
                      "full_edge_glass_gap": clearances[2], "full_edge_monitor_overlap": clearances[3],
                      "half_edge_glass_overlap": clearances[4], "common_wedging_receiver": None},
        "cup": {"cloth_width_height": [.96, .22], "signed_degrees_A": pair["A"]["collar"]["cupToCollar"]["signedDegrees"],
                "valve_route_reverse": -(np.asarray(native["valve"]["route"]["direction"])),
                "mounting": None},
        "bellows": {"slice": bell["index"], "center": center, "projected_corners": projected,
                    "projection_tangent": unit(center - sight), "comparator_axis": unit(np.diff(bell["comparator"], axis=0)[0]),
                    "out_offset": outward - origin, "independent_five_offset": five_offset,
                    "out_to_pocket": {"t": t, "reverse_t": rt, "point_A": hit, "local": local, "finite": False},
                    "out_to_bellows_t": tb, "bellows_sight_to_glass_near_t": ts, "commissioned_fifth": None},
        "curvature": {"snail": frame(snail, 72), "footing_one": frame(coil, 16),
                      "atlas_rail": frame(rail, 12), "rail_station_id": world["rail"][12]["id"],
                      "layering_zero_coil_96": matched_coil,
                      "cubic_gauge_k": 1 / 1.5, "depth_increments": increments,
                      "native_footing_transfer": None},
        "inherited": {"folder_xxvi_edge": .80, "folder_xxvi_offset": [0, 0, -.052], "folder_xxvi_margin": 1.548,
                      "folder_native_edge": 3 / np.sqrt(2), "folder_native_offset": [0, 0, 1],
                      "folder_native_parent_margin": -.060660172, "folder_native_circle_margin": -.817610913,
                      "folder_tail_edge": .50, "folder_tail_offset": [.25, 1, -.25], "xxv_perimeter_control": .939339828,
                      "physical_PIN": None, "X_gaps": [10, 10, 10, 7], "operative_slots_held": 16,
                      "cushion_margins": [.113201313, -.023194740, -.027539883],
                      "first_XT_gap": .797756074, "road_bar_neutral_gap": 1.176308200,
                      "same_authored_E14_joint": None, "mounted_finite_line": None, "U13_supported": None}
    }
    draw(data, native, world, args.out, args.format)
    if args.format == "svg":
        (args.out / "evidence.json").write_text(json.dumps(data, indent=2, ensure_ascii=False,
            default=lambda value: value.tolist()) + "\n")
    print(f"{build}: signed source comparisons passed; 8 {args.format.upper()} views")


if __name__ == "__main__":
    main()
