"""Reconstruct CR-156 from signed B operands and regenerate the eight source plates."""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle
import numpy as np

HERE = Path(__file__).resolve().parent
WORLD = "docs/architecture/inspectioning/machine-atlas/source-world.json"
CARD = "priv/grounding/twentieth/twentieth-c-relationings.json"
LAWFUL = "priv/grounding/twentieth/lawful-relationings.json"
EXPORT = "docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/square-axle-cr156-a-b.json"
EXPORT_CHECKPOINT = "81edd9230131475925e05b3ae6c0bf35b196fcfd"
EXPORT_SEAL = "51f9349e76fa1f83e33270cb535f5bf28c758fed"
Q = np.array([[1, 0, 0], [0, 0, 1], [0, -1, 0]])
OFFSET = np.array([3, 5.02, .4])
UP = np.array([0, 1, 0])
Z = np.array([0, 0, 1])
TOL = 1e-10
BLUE, GREEN, ORANGE, INK, PURPLE = "#27537a", "#12665f", "#ad482c", "#172635", "#705487"


def blob(commit, path):
    return subprocess.check_output(["git", "show", f"{commit}:{path}"], cwd=HERE)


def source(commit, path):
    content = blob(commit, path)
    return json.loads(content), hashlib.sha256(content).hexdigest()


def close(actual, expected):
    np.testing.assert_allclose(actual, expected, rtol=0, atol=TOL)


def b(point):
    return np.asarray(point) @ Q.T + OFFSET


def a(point):
    return (np.asarray(point) - OFFSET) @ Q


def normal(v):
    return v / np.linalg.norm(v)


def corners(lo, hi, z):
    return np.array([[lo[0], lo[1], z], [hi[0], lo[1], z],
                     [hi[0], hi[1], z], [lo[0], hi[1], z]])


def face_read(origin, toward, bounds, z, finite):
    lo, hi = bounds
    p, q = b([origin, toward])
    face = b(corners(lo, hi, z))
    u, v = face[1] - face[0], face[3] - face[0]
    n = normal(np.cross(u, v))
    d = q - p
    assert np.linalg.norm(d) > TOL
    if abs(n @ d) < TOL:
        return {"result": "parallel", "t": None, "offset_B": float(n @ (p - face[0]))}
    tr = (n @ (face[0] - q)) / (n @ -d)
    hit = q - tr * d
    tf = (a(hit) - origin) @ (toward - origin) / np.dot(toward - origin, toward - origin)
    close(tf + tr, 1)
    local = np.array([(hit - face[0]) @ u / (u @ u), (hit - face[0]) @ v / (v @ v)])
    distance_to_edge = np.minimum(local, 1 - local) * np.array([np.linalg.norm(u), np.linalg.norm(v)])
    directed = tf >= -TOL and (not finite or tf <= 1 + TOL)
    return dict(t=float(tf), reverse_from_endpoint_t=float(tr), A=a(hit), B=hit,
                UV=local, face_margin=distance_to_edge, signed_incidence_B=float(n @ d),
                reverse_signed_incidence_B=float(n @ -d),
                result="finite face hit" if directed and min(distance_to_edge) >= -TOL else "NIL")


def segment_box(endpoints, bounds):
    """Exact minimum on each interval delimited by a stock-face crossing."""
    p, q = np.asarray(endpoints)
    lo, hi = np.asarray(bounds)
    d = q - p
    cuts = {0., 1.}
    for i in np.flatnonzero(np.abs(d) > TOL):
        cuts.update(t for t in ((lo[i] - p[i]) / d[i], (hi[i] - p[i]) / d[i]) if 0 < t < 1)
    ordered = sorted(cuts)
    candidates = set(ordered)
    for left, right in zip(ordered[:-1], ordered[1:]):
        trial = p + .5 * (left + right) * d
        ix = (trial < lo) | (trial > hi)
        slope = d[ix]
        c = np.clip(trial, lo, hi)[ix]
        if slope @ slope > TOL:
            candidates.add(float(np.clip((slope @ (c - p[ix])) / (slope @ slope), left, right)))
    def pair(t):
        pt = p + t * d
        cp = np.clip(pt, lo, hi)
        return float(np.linalg.norm(pt - cp)), t, pt, cp
    gap, t, pt, cp = min(map(pair, candidates), key=lambda r: (r[0], r[1]))
    return dict(gap=gap, t=t, line_A=pt, stock_A=cp, line_B=b(pt), stock_B=b(cp))


def course_box(course, stock):
    rows = [segment_box([p, q], stock) for p, q in zip(course[:-1], course[1:])]
    i = min(range(len(rows)), key=lambda k: rows[k]["gap"])
    return dict(station=i, **rows[i])


def path_frame(curve, i):
    p, m, q = curve[i - 1:i + 2]
    u, v = m - p, q - m
    tangent = normal(q - p)
    cross = np.cross(u, v)
    binormal = normal(cross)
    return dict(section=i, point=m, T=tangent, N=np.cross(binormal, tangent), B=binormal,
                curvature=2 * np.linalg.norm(cross) / (np.linalg.norm(u) * np.linalg.norm(v) * np.linalg.norm(u + v)))


def plane_bounds(bounds, height):
    lo, hi = np.asarray(bounds)
    return np.array([[lo[0], height, lo[2]], [lo[0], height, hi[2]],
                     [hi[0], height, hi[2]], [hi[0], height, lo[2]]])


def compare_export(native, data):
    """Cross-check four sources and ordered quantities against both native packets."""
    if not native["charts"]["B"]["round_studies"]:
        return None
    assert blob(EXPORT_SEAL,EXPORT) == blob(EXPORT_CHECKPOINT,EXPORT)
    export, digest = source(EXPORT_SEAL, EXPORT)
    assert export["build"] == native["build"]
    for chart, payload in export["charts"].items():
        assert payload == native["charts"][chart]["round_studies"]["axle_regarding"]
        assert not payload["motor_turned"]
        assert [row["id"] for row in payload["studies"]] == [f"{i:02d}" for i in range(1,9)]
    e = {g["id"]: g["evidence"] for g in export["charts"]["B"]["studies"]}
    enclosure = data["enclosure"]
    close(e["01"]["ground"], enclosure["sections_B"]["Y=0"])
    close(e["01"]["four"], enclosure["sections_B"]["Y=4"])
    close(e["01"]["six"], enclosure["sections_B"]["Y=6"])
    close(e["01"]["reverse"], enclosure["reverse_span_B"])
    assert e["01"]["seated_ceiling"] is None and e["01"]["actual_support"] is None

    close(e["02"]["yt_to_xt"]["course"], data["bar"]["yt_return_B"])
    close(e["02"]["yt_to_xt"]["axial_gap"], data["bar"]["yt_return_gap"])
    assert e["02"]["yt_to_xt"]["axle_intersections"] == e["02"]["yt_axle_intersections"] == []
    close(e["03"]["normal"], Q @ Z)
    close(e["03"]["forward_aperture_to_rear"], Q @ (data["rear"]["aperture_face_to_pane_A"]))
    close(e["03"]["candidate"]["corners"], data["rear"]["candidate_face_B"])
    assert e["03"]["candidate"]["stock"] is e["03"]["actual_fitted_pane"] is None
    planes = {"monitor": ("cb:monitor", 0), "aperture": ("near aperture", 1),
              "candidate": ("cb:seat-back", 1), "seat_back_outer": ("cb:seat-back", 0)}
    ray_names = {"eye": "Seated Eye", "light": "Independent Light", "voicing": "Voice first leg"}
    for plane, rays in e["03"]["incidence"].items():
        stock, index = planes[plane]
        for key, hit in rays.items():
            row = data["rear"]["incidence"][ray_names[key]][stock][index]
            close([hit["parameter"], hit["reverse_parameter"], *hit["point"], *hit["finite_margins"]],
                  [row["t"], -row["t"], *row["B"], *row["face_margin"]])

    bend = data["coil"]["station_96_B"]
    g = e["05"]["frame"]
    close([g["curvature"], *g["point"], *g["tangent"], *g["normal"], *g["binormal"]],
          [bend["curvature"], *bend["point"], *bend["T"], *bend["N"], *bend["B"]])
    close(g["section"], data["coil"]["trial_section_B"])
    close(e["05"]["copper_tunnel"]["native_profile"]["analytic_developed_length"], data["copper"]["native_developed"])
    close(e["05"]["copper_tunnel"]["native_profile"]["sampled_developed_length"], data["copper"]["native_sampled"])
    assert e["05"]["copper_tunnel"]["exact_pin_plate"] is None
    assert e["05"]["copper_tunnel"]["registry_mutation"] is False
    close(e["06"]["inward_balance"], np.zeros(3))
    close(e["06"]["ideal_vanishing"]["toward"], data["coil"]["ideal_vanishing_B"][0])
    close(e["06"]["ideal_vanishing"]["from"], data["coil"]["ideal_vanishing_B"][1])
    close(e["07"]["developed_sampled_length"], data["coil"]["sampled_total"])
    for g, r in zip(e["07"]["states"], data["coil"]["adjacent"][1:], strict=True):
        assert g["station"] == r["station"]
        close(g["shared_endpoint"], r["point_B"])
        close([g["prefix_length"], g["suffix_length"]], [r["prefix_length"], r["suffix_length"]])
    assert e["07"]["payout"] is None and e["08"]["motor_turned"] is False
    return dict(checkpoint=EXPORT_CHECKPOINT, seal=EXPORT_SEAL, path=EXPORT, sha256=digest,
                matched_all_eight_packets_in_each_chart=True,
                replayed_B_first=["enclosure", "YT gap", "PANE ray incidence", "coil frame and adjacent cuts",
                                  "Copper identity", "held material and TURN"])


def replay(native, world, card, lawful):
    close(np.linalg.det(Q), 1)
    close(Q.T @ Q, np.eye(3))
    ca, cb = (native["charts"][chart] for chart in ("A", "B"))
    stock = {k: np.asarray(v["bounds"], dtype=float) for k, v in world["stock"].items()}
    near = np.array([world["aperture"][k] for k in "xyz"]).T
    stock["near aperture"] = near
    box = np.asarray(world["six"])
    ground = np.asarray(next(row for row in lawful["squares"] if row["id"]=="grounded-HERE")["boundary"][:4])
    close([np.linalg.norm(ground[1]-ground[0]), np.linalg.norm(ground[3]-ground[0])], [4,4])
    section_a = [ground, ground+4*UP, plane_bounds(box,6)]
    pts = {f"Y={y}": b(points) for y,points in zip((0,4,6),section_a,strict=True)}
    for section, bp in zip(section_a, pts.values(),strict=True):
        close(a(bp), section)
        close(normal(np.cross(bp[1] - bp[0], bp[3] - bp[0])), Q @ UP)
    floor = next(x for x in world["groundward"]["references"] if x["id"] == "HERE")
    floor_a = np.array(floor["points"])
    source_vs_six = np.array([min(floor_a[:, 0]), max(floor_a[:, 0]),
                              min(floor_a[:, 2]), max(floor_a[:, 2])])
    close(source_vs_six, [0, 6, -6, 0])
    course = {k: np.array(coords[0]) for k, coords in native["courses"].items()}
    close(course["cob:approach"], [[3, 1, -3], [3, 4, -3], [3, 6, -3]])
    close(course["cob:approach"][-1], course["cob:bank"][0])
    close(course["cob:bank"][-1], course["cob:roundabout"][0])
    close(course["cob:roundabout"][-1], course["cob:return"][0])
    assert ca["transverse"]["seatedCeiling"] is cb["transverse"]["seatedCeiling"] is None

    axis_a = ca["axis_gagings"]["studies"][2]["evidence"]["courses"]
    axis_b = cb["axis_gagings"]["studies"][2]["evidence"]["courses"]
    axes = {}
    for course_a, course_b in zip(axis_a, axis_b, strict=True):
        assert course_a["id"] == course_b["id"] and course_b["actual_support"] is None
        x = np.asarray(course_b["endpoints"])
        close(a(x), course_a["endpoints"])
        close(a(x[::-1]), course_a["inverse"])
        close(x[1] - x[0], course_b["forward"]["vector"])
        close(x[0] - x[1], course_b["reverse"]["vector"])
        axes[course_b["id"]] = dict(A=a(x), B=x, reverse_B=x[::-1],
            source=course_a["source"], distance_to_axle=segment_box(a(x), stock["cb:square-axle"]),
            bearing=course_b["forward"], aperture_cut_B=course_b["forward_cut"])
    bar = a(cb["bar"])
    close(bar, ca["bar"])
    close(np.linalg.norm(bar[1] - bar[0]), 2.4)
    close(a(cb["collar"]["ytToXt"]), ca["collar"]["ytToXt"])
    close(cb["collar"]["ytToXt"], cb["collar"]["xtTowardYt"][::-1])
    port = native["axle_coupon"]
    close([port["bore"], port["width"], (port["bore"] - port["width"]) / 2], [.2, .12, .04])
    close(port["inverse_residual"], 0)
    monitor_gap = stock["cb:monitor"][0, 2] - stock["cb:glass"][1, 2]
    close(monitor_gap, .015)
    ribbon = dict(open_axial=monitor_gap, thickness=.04, deficit=.04 - monitor_gap,
        full_edge_glass_gap=-1.02-stock["cb:glass"][1, 2],
        full_edge_monitor_overlap=.020, half_edge_glass_overlap=.009,
        mounted_passage=None)

    pane = {}
    for name in ("cb:seat-back", "cb:monitor", "cb:glass", "near aperture"):
        bounds = stock[name]
        pane[name] = dict(sizes=bounds[1] - bounds[0], midpoint=np.mean(bounds, axis=0),
                          normals_B=[-(Q @ Z), Q @ Z],
                          faces_B=[b(corners(*bounds, z)) for z in bounds[:, 2]])
    for row in pane.values():
        for quad in row["faces_B"]:
            close(np.cross(quad[1] - quad[0], quad[3] - quad[0]) /
                  np.linalg.norm(np.cross(quad[1] - quad[0], quad[3] - quad[0])), Q @ Z)
    rear, mon = (pane[k]["midpoint"] for k in ("cb:seat-back", "cb:monitor"))
    close((rear - mon) @ Z, -2.37)
    close(b(rear) - b(mon), Q @ (rear - mon))
    near_lo, near_hi = near
    rear_lo, rear_hi = stock["cb:seat-back"]
    coverage = np.maximum(0, np.minimum(near_hi[:2], rear_hi[:2]) - np.maximum(near_lo[:2], rear_lo[:2]))
    close(coverage, [.7, .1])
    rear_projected = corners(*near, rear_hi[-1])
    rear_face = corners(rear_lo,rear_hi,rear_hi[-1])
    depth_to_pane = np.array([0,0,rear_hi[-1]-near_hi[-1]])
    close(depth_to_pane,[0,0,-2.305])
    wall = np.asarray(world["fixed"]["wall"]["points"])
    close(a(b(wall)), wall)

    rays = {}
    for name, optic in [("Seated Eye", cb["optics"]["regarding"]), ("Independent Light", cb["optics"]["projectioning"])]:
        p = a(optic["origin"])
        d = np.asarray(optic["direction"]) @ Q
        rays[name] = [p, p + d, False]
    voice = np.asarray(card["paths"]["c-voice"][0])
    rays["Voice first leg"] = [voice[0], voice[1], True]
    eye = rays["Seated Eye"]
    rays["Eye HEREward"] = [eye[0], eye[0] - (eye[1] - eye[0]), False]
    incidence = {name: {key: [face_read(p, q, stock[key], z, finite)
                             for z in stock[key][:, 2]]
                        for key in pane} for name, (p, q, finite) in rays.items()}
    assert all(row["result"] == "NIL" for row in incidence["Seated Eye"]["near aperture"])
    assert all(row["result"] == "finite face hit" for row in incidence["Eye HEREward"]["cb:seat-back"])
    assert all(row["result"] == "NIL" for row in incidence["Seated Eye"]["cb:seat-back"])

    cup = cb["collar"]["cupToCollar"]
    close(a(cup["cup"]), ca["collar"]["cupToCollar"]["cup"])
    close(a(cup["collar"]), ca["collar"]["cupToCollar"]["collar"])
    close(a(cup["purchases"]), ca["collar"]["cupToCollar"]["purchases"])
    close(cup["purchases"], cup["recovered"])
    close(a(cb["collar"]["valve"]["section"]), ca["collar"]["valve"]["section"])
    close(native["body"]["sacral"], [3, 1.10, -3.175])
    stringing = native["stringing"]["axialPresentation"]
    assert stringing["fittedAssembly"] is None and stringing["referenceRayThroughBore"] is True
    close(a(stringing["boreRim"]["b"]), stringing["boreRim"]["a"])
    close(a(stringing["cobThrough"]["b"]), stringing["cobThrough"]["a"])

    # Layering ZERO modifies the radius of the native Copper helix.
    c = np.array(native["coil"])
    c_b = b(c)
    raw = native["native_arc"]
    raw_points = np.array([row["point"] for row in raw["samples"]])
    assert len(c) == len(raw_points) == 145 and len(raw["purchases"]) == 6
    converted = raw_points * np.array([1.5 / .85, 1, 1.5 / .85]) + [3, .55, -3]
    close(c, converted)
    close(a(c_b), c)
    c0 = np.array(native["layer"]["center"])
    ri = c[:, (0, 2)] - c0[[0, 2]]
    theta = np.unwrap(np.arctan2(ri[:, 1], ri[:, 0]))
    close(theta[-1] - theta[0], 3 * np.pi)
    close(np.linalg.norm(ri, axis=1), np.full(145, 1.5))
    pitch = (c[-1, 1] - c[0, 1]) / 1.5
    close(pitch, -1)
    prefix = np.r_[0, np.cumsum(np.linalg.norm(np.diff(c, axis=0), axis=1))]
    suffix = prefix[-1] - prefix
    close(prefix + suffix, np.full(145, prefix[-1]))
    reverse = np.r_[0, np.cumsum(np.linalg.norm(np.diff(c_b[::-1], axis=0), axis=1))]
    close(reverse[::-1], suffix)
    bend = path_frame(c, 96)
    back = path_frame(c_b[::-1], 48)
    close(back["curvature"], bend["curvature"])
    close([back["T"], back["N"], back["B"]], np.array([-bend["T"], bend["N"], -bend["B"]]) @ Q.T)
    adjacent = [dict(station=i, point_B=c_b[i], prefix_length=prefix[i],
                     suffix_length=suffix[i], actual_material_end_B=None) for i in (95, 96, 97)]
    sample_i = [0, 24, 48, 72]
    inward = np.zeros((4, 3))
    inward[:, (0, 2)] = -ri[sample_i] / 1.5
    close(np.sum(inward, axis=0), np.zeros(3))
    close(np.sum(inward @ Q.T, axis=0), np.zeros(3))
    close(c[sample_i, 1], [0, -.25, -.50, -.75])
    rim = [bend["point"] + w*bend["B"] + t*bend["N"]
           for w,t in [(-.08,-.02),(.08,-.02),(.08,.02),(-.08,.02),(-.08,-.02)]]
    close([np.linalg.norm(rim[1]-rim[0]),np.linalg.norm(rim[2]-rim[1])],[.16,.04])
    coil_box = course_box(c, stock["cb:square-axle"])
    ret_box = course_box(course["cob:return"], stock["cb:square-axle"])
    assert coil_box["gap"] > 1.4 and ret_box["gap"] > 0

    # Two sides in the archived workshop renderer share every vertex.
    sheet = native["workshop_sheet"]
    assert len(sheet) == len(native["workshop_pocketing"]) - 1
    ws = np.array(native["workshop_pocketing"])
    modeled_shell = raw_points * np.array([3/.85,4,3/.85]) + [0,8.2,2]
    close(ws[48:193], modeled_shell)
    close(ws[144], [3,2,2])
    close(raw["samples"][96]["address"], (2/3)*raw["length"])
    for i, face in enumerate(sheet):
        front = np.asarray(face["world"])
        back_b = b(face["back_world"])
        close(a(back_b), front[::-1])
        close(.5*(front[0] + front[1]), ws[i])
        close(.5*(front[2] + front[3]), ws[i+1])
        if i:
            close(front[0:2], np.asarray(sheet[i-1]["world"])[[3, 2]])
    tube = ca["copper_section"]
    assert tube["id"] == cb["copper_section"]["id"] == "tunnels"
    for g, h in zip(tube["geometry"], cb["copper_section"]["geometry"], strict=True):
        close(a(h["signed"]), g["points"])
    roof = np.asarray([[2.5, 2, -4.5], [6.5, 6, -.5]])
    assert np.prod(roof[1] - roof[0]) == 64
    assert (roof[1,0] - roof[0,0]) * (roof[1,2] - roof[0,2]) == 16
    # Parallel and antiparallel oriented ideal points stay distinct as rays.
    ideal = [Q @ Z, Q @ -Z]
    close(ideal[0] + ideal[1], np.zeros(3))
    assert np.dot(*ideal) == -1

    return dict(
        enclosure=dict(horizontal_trial_basis="lawful-relationings#/squares/grounded-HERE 4×4 translates to Y=4; independent source-world#/six 6×6 roof",
                       sections_B=pts, signed_UP_B=Q@UP, trial_span_B=Q@(4*UP),
                       reverse_span_B=Q@(-4*UP), HERE_source_A=floor_a, ceiling_actual=None,
                       archived_roof=roof, roof_sites=[16, 36], historical_roof_local_reverse=[1,-1,-1],
                       ground_to_proposed=4, ground_to_six=6, unfolded_four_plus_four=8),
        axes=axes, bar=dict(A=bar, B=cb["bar"], axle_gap=segment_box(bar, stock["cb:square-axle"]),
                           coupon_width=port["width"], coupon_bore=port["bore"], coupon_face_margin=.04,
                           original_stock=stock["cb:square-axle"], ribbon=ribbon,
                           yt_return_B=cb["collar"]["ytToXt"], yt_return_gap=axes["xt-toward-yt"]["distance_to_axle"]["gap"],
                           mounted_YT_through_XT=None), pane=pane,
        rear=dict(seat_back_minus_monitor_A=rear-mon, signed_normal_seat_minus_monitor=-2.37,
                  reverse_separation=2.37, seat_back_minus_aperture_A=rear-pane["near aperture"]["midpoint"],
                  near_projection_overlap_XY=coverage, near_projection_area=float(np.prod(coverage)),
                  projected_aperture_comparison_A=rear_projected, axle_wall_A=wall,
                  candidate_face_B=b(rear_face), aperture_face_to_pane_A=depth_to_pane,
                  incidence=incidence, rays=rays, installed_pane=None),
        support=dict(cup_A=a(cup["cup"]), collar_A=a(cup["collar"]),
                     valve_A=native["valve"]["flap"]["site"], valve_native_pan_margin=native["valve"]["native_margin"],
                     prepared_cloth_inverse=cup["inverseResidual"], common_mount=None),
        coil=dict(stations=len(c), layer_radius=1.5, layer_winding_radians_about_UP=-3*np.pi,
                  reversed_winding_radians_about_transported_UP=3*np.pi,
                  plus_theta_convention="+Z from +X in A plan", pitch_per_positive_plan_revolution=pitch,
                  sampled_total=prefix[-1], analytic_developed=np.hypot(4.5*np.pi,1.5),
                  station_96=bend, station_96_B=path_frame(c_b,96), reverse_96_B=back,
                  stride_two_curvature=path_frame(c[94:99:2],1)["curvature"],
                  axial_gap_to_filed_stock=coil_box, provisional_return_gap_to_filed_stock=ret_box,
                  balanced_stations=sample_i, inward_unit_B=inward@Q.T,
                  radial_convergence=None, ideal_vanishing_B=ideal, near_PI_address=None,
                  adjacent=adjacent, connector_course_A=course, trial_section_B=b(rim), mounted_ribbon_section=None,
                  term=None, turn=0, paid_out=None),
        copper=dict(status="established source identity, registerable at proved scope",
                    ordinary_section=tube["id"], producer=tube["source"],
                    historical_source="9943c3a6cbd812f43d2f413f1107aa006e3ec534",
                    native_helix=raw["version"], native_purchases=len(raw["purchases"]),
                    native_radius=.85, native_developed=raw["length"],
                    native_sampled=float(np.linalg.norm(np.diff(raw_points,axis=0),axis=1).sum()),
                    native_station_96=raw["samples"][96],
                    workshop_mesh_faces=len(sheet), native_to_workshop_indices=[48,192],
                    workshop_station_96_index=144, workshop_station_96_source_position=ws[144],
                    workshop_station_96_B_comparison=b(ws[144]),
                    one_ordered_pair_B=[b(sheet[144]["world"]), b(sheet[144]["back_world"])],
                    exact_recent_PIN_plate=None, registered_physical_joint=None, registry_write=False),
        ordinary=dict(entering_turn_A=ca["continuity"]["entering_turn"],
                      entering_turn_B=cb["continuity"]["entering_turn"],
                      filed_succession=ca["continuity"]["filed_succession"],
                      distinct_owners="Witnessed by Gobbs/Earline in separate profiles; chart map is geometric.",
                      owner_source_fixture_only=True),
    )


def draw(out, fmt, native, world, data):
    plt.rcParams.update({"svg.hashsalt": "cr156-xxv", "svg.fonttype": "none",
                         "font.family": "DejaVu Sans", "axes.spines.top": False, "axes.spines.right": False,
                         "axes.labelcolor": INK, "text.color": INK})
    out.mkdir(parents=True, exist_ok=True)
    extents = "EX-TENTS"
    def layout(i, title, detail):
        fig, ax = plt.subplots(1, 2, figsize=(11, 5.5), facecolor="#f7f8fa")
        fig.subplots_adjust(left=.09, right=.97, top=.77, bottom=.25, wspace=.3)
        fig.text(.08, .91, title, fontsize=21, weight="bold")
        fig.text(.08, .84, f"CR-156 · Bill Green XXV · {i:02d}/08 · {native['build'][:8]} · Signed B source comparisons",
                 fontsize=10, color=BLUE)
        fig.text(.08, .08, detail, fontsize=9.4, linespacing=1.5)
        for panel in ax:
            panel.set_facecolor("#f7f8fa")
            panel.grid(alpha=.19)
        return fig, ax

    def path(ax, points, dims=(1, 2), **style):
        q = np.array(points)
        ax.plot(q[:, dims[0]], q[:, dims[1]], **style)

    def outline(ax, points, dims=(1, 2), **style):
        path(ax, np.vstack([points, points[0]]), dims, **style)

    def box(ax, bounds, dims, label, color):
        bounds = np.asarray(bounds)
        p, q = b(bounds)[:, list(dims)]
        lo, hi = np.minimum(p, q), np.maximum(p, q)
        ax.add_patch(Rectangle(lo, *(hi-lo), fc=color, ec=color, alpha=.27, label=label))
        ax.update_datalim([lo, hi])
        ax.autoscale_view()

    def labels(ax, dims, *, equal=False):
        ax.set(xlabel=f"B {'XYZ'[dims[0]]} / {extents}", ylabel=f"B {'XYZ'[dims[1]]} / {extents}")
        if dims[1] == 2:
            ax.invert_yaxis()
        if equal:
            ax.set_aspect("equal")
        ax.legend(fontsize=8, loc="best")

    def notes(ax, heading, rows):
        ax.axis("off")
        ax.set_title(heading, loc="left", fontsize=13, color=BLUE)
        for i, (head, tail) in enumerate(rows):
            y = .96 - i*.23
            ax.text(.01, y, head, va="top", fontsize=11, weight="bold")
            ax.text(.01, y-.087, tail, va="top", fontsize=9.2, color=BLUE)

    def save(fig, n):
        outfile = out / f"view-{n:02d}.{fmt}"
        fig.savefig(outfile, dpi=130, metadata={"Date": None} if fmt == "svg" else {})
        if fmt == "svg":
            outfile.write_text("\n".join(row.rstrip() for row in outfile.read_text().splitlines()) + "\n")
        plt.close(fig)

    stock = {k: p["bounds"] for k,p in world["stock"].items()}
    route = data["coil"]["connector_course_A"]
    sections = data["enclosure"]["sections_B"]

    fig,(x,y)=layout(1,"Groundward FOUR alongside SIX",
        "The Y=4 preview transports the registered 4×4 Grounded HERE. The independent 6×6 SIX roof has\n"
        "different horizontal bounds. Native seatedCeiling stays NIL. Regard the trial and return through the same B source.")
    for (name,points),col in zip(sections.items(), (INK,GREEN,BLUE)):
        path(x, points[:2], label=name, color=col, linestyle="--" if name=="Y=4" else "-")
    path(x,b(world["fixed"]["post"]), color=INK, linewidth=1.1, label="fixed post")
    path(x,b(route["cob:approach"]), color=ORANGE, marker="o", ms=4, label="filed course")
    box(x,stock["cb:table"],(1,2),"Table",PURPLE)
    labels(x,(1,2),equal=True)
    outline(y,b(data["enclosure"]["HERE_source_A"]),(0,1),color=INK,label="Groundward HERE")
    outline(y,sections["Y=6"],(0,1),color=BLUE,label="SIX plan")
    outline(y,sections["Y=4"],(0,1),color=GREEN,linestyle="--",label="registered 4×4")
    labels(y,(0,1),equal=True)
    save(fig,1)

    fig,(x,y)=layout(2,"Square Axle, transverse Bar and Return",
        "The ground axle and Bar have different finite addresses. The OAG orthogonal XT meets the floor coupon locality.\n"
        "The YT comparisons do not supply an occupied receiver. .040 Ribbon exceeds the open axial interval by .025.")
    for k,c,l in [("cb:square-axle",INK,"axle stock"),("cb:seat",GREEN,"Seat"),("cb:monitor",BLUE,"Monitor")]:
        box(x,stock[k],(0,1),l,c)
    path(x,data["bar"]["B"],(0,1),label="neutral Bar",color=ORANGE,marker="o",ms=3)
    path(x,data["axes"]["xt-to-xt"]["B"],(0,1),label="XT TO XT",color=PURPLE,marker="o",ms=3)
    path(x,b(route["cob:return"][-4:]),(0,1),label="provisional Seat return",color=GREEN,ls="--")
    labels(x,(0,1),equal=True)
    axle=stock["cb:square-axle"]
    box(y,axle,(0,1),"actual .12 square",INK)
    cx,cz=b([3,0,-3])[:2]
    y.add_patch(Rectangle((cx-.1,cz-.1),.2,.2,fill=False,ec=GREEN,lw=2,label="filed .20 bore"))
    y.set_xlim(cx-.15,cx+.15); y.set_ylim(cz-.15,cz+.15)
    labels(y,(0,1),equal=True)
    save(fig,2)

    fig,(x,y)=layout(3,"Parallel stock and rear Seat PANE",
        "The PANE reuses the inner rear Seat face. The dashed projected aperture is a separate overlap test.\n"
        "The reverse Eye hits the existing Seat back. The forward Eye misses the finite near aperture by .020 in Y.")
    for k,c in [("cb:seat-back",INK),("near aperture",GREEN),("cb:glass",PURPLE),("cb:monitor",BLUE)]:
        bounds = (data["pane"][k]["faces_B"] if k=="near aperture" else None)
        if bounds is not None:
            actual=a(np.vstack(bounds))
            box(x,[actual.min(axis=0),actual.max(axis=0)],(1,2),k,c)
        else:
            box(x,stock[k],(1,2),k[3:],c)
    for k,col,length in [("Seated Eye",BLUE,2.2),("Eye HEREward",ORANGE,.65),("Independent Light",GREEN,-.25)]:
        p,q,_=data["rear"]["rays"][k]
        path(x,b([p,p+length*(q-p)]),color=col,marker="o",ms=3,label=k,
             ls="--" if k=="Eye HEREward" else "-")
    labels(x,(1,2))
    back=np.asarray(stock["cb:seat-back"])
    outline(y,b(corners(*back,back[1,2])),(0,2),color=INK,label="seat-back face")
    outline(y,b(data["rear"]["projected_aperture_comparison_A"]),(0,2),color=GREEN,ls="--",label="projected near aperture")
    labels(y,(0,2),equal=True)
    save(fig,3)

    fig,(x,y)=layout(4,"Sacral support, Seat Cup and Table bore",
        "Seat support, sacral PITTONING, Sounding Cup and Valve retain different source positions. The bore is a\n"
        "native comparison for the reference ray. The loaded Cup/Valve–Collar receiver and fitted assembly remain NIL.")
    for k,c in [("cb:seat",INK),("cb:seat-back",PURPLE),("cb:table",GREEN)]:
        box(x,stock[k],(1,2),k[3:],c)
    body=native["body"]
    for name,p,col in [("Eye",body["eye"]["origin"],BLUE),("sacral",body["sacral"],PURPLE),
                        ("Cup",data["support"]["cup_A"],GREEN),("Valve",data["support"]["valve_A"],ORANGE)]:
        q=b(p)
        x.scatter(q[1],q[2],color=col,label=name,marker="D")
    labels(x,(1,2),equal=True)
    ax=native["stringing"]["axialPresentation"]
    outline(y,np.array(ax["boreRim"]["b"]),(0,1),color=BLUE,label=".32 bore rim at Table")
    path(y,ax["cobThrough"]["b"],(0,1),color=ORANGE,marker="o",ms=3,label="COB reference")
    labels(y,(0,1),equal=True)
    save(fig,4)

    fig,(x,y)=layout(5,"Old Copper Tunnel and Layering ZERO",
        "The inherited Copper Tunnel is established. Native radius .85 and Layering ZERO radius 1.50 use distinct origins.\n"
        "Workshop face 144 has opposite vertex order. The particular PIN plate and physical junction stay unresolved.")
    copper=np.array([r["point"] for r in native["native_arc"]["samples"]])
    layer=np.array(native["coil"])
    path(x,b(copper),(0,2),color=BLUE,label="Native Copper source")
    path(x,b(layer),(0,2),color=ORANGE,label="Layering ZERO remap")
    for p,col in [(copper[96],BLUE),(layer[96],ORANGE)]:
        q=b(p); x.scatter(q[0],q[2],color=col,marker="D",s=27)
    labels(x,(0,2),equal=True)
    face=np.array(data["copper"]["one_ordered_pair_B"])
    # Show the explicit reverse vertex order using the longitudinal sheet coordinate.
    for i,name,col in [(0,"front 0→1→2→3",BLUE),(1,"back 3→2→1→0",GREEN)]:
        xy=face[i][:,[0,2]]
        offset=0 if not i else -.035
        xy[:,1]+=offset
        y.plot(*np.vstack([xy,xy[0]]).T,color=col,marker="o",label=name,ms=4)
        for j,q in enumerate(xy):
            y.annotate(str(j if not i else 3-j),q,xytext=(5,4),textcoords="offset points",fontsize=8,color=col)
    y.set_title("One open sheet · back offset for visibility",fontsize=11)
    labels(y,(0,2))
    save(fig,5)

    fig,(x,y)=layout(6,"Opposing Regards and equal angular samples",
        "Four inward unit vectors balance in the radial comparison. The stations differ by .25 in elevation.\n"
        "The source radius stays fixed. Opposite ideal directions supply neither a finite near P-I nor flow.")
    path(x,b(layer[:97]),(0,1),color=BLUE,label="first winding")
    qs=b(layer[data["coil"]["balanced_stations"]])
    ds=np.array(data["coil"]["inward_unit_B"])
    x.quiver(qs[:,0],qs[:,1],ds[:,0],ds[:,1],angles="xy",scale_units="xy",scale=1,
             color=ORANGE,label="inward unit comparisons")
    labels(x,(0,1),equal=True)
    notes(y,"Opposite oriented rays",[
        ("A +Z becomes B +Y", "The reciprocal A −Z becomes B −Y."),
        ("Native source preserves pitch", "1 EX-TENT of descent per full plan revolution."),
        ("One ideal projective direction", "Finite seat, stock and source endpoints remain separate."),
        ("Near P-I source address", "Unverified in the recovered exact source.")])
    save(fig,6)

    fig,(x,y)=layout(7,"Adjacent Regarding states and one source",
        "Stages 96 and 97 preview the same source course from adjoining sections. The blue and green parts\n"
        "share the selected endpoint and retain total sampled length 14.214013 EX-TENTS under reversal.")
    path(x,b(layer[91:100]),(1,2),color=INK,marker="o",ms=3,label="Layering ZERO stations 91–99")
    for i,col in [(95,BLUE),(96,ORANGE),(97,GREEN)]:
        q=b(layer[i]); x.scatter(q[1],q[2],s=38,color=col,label=str(i))
    labels(x,(1,2))
    rows=data["coil"]["adjacent"]
    y.barh([r["station"] for r in rows],[r["prefix_length"] for r in rows],color=BLUE,label="read prefix")
    y.barh([r["station"] for r in rows],[r["suffix_length"] for r in rows],
           left=[r["prefix_length"] for r in rows],color=GREEN,label="remaining suffix")
    y.set(xlabel=extents,yticks=[95,96,97]); y.legend(fontsize=8)
    save(fig,7)

    fig,(x,y)=layout(8,"ONE Diorama · Regard and owner-local Return",
        "Use the existing Bearinging Archway and regard the source without advancing it. The connected owner tests\n"
        "are read at their own exact warrant. The separate interim B reset stays adverse.")
    for k,col in [("cb:seat",INK),("cb:table",GREEN),("cb:glass",PURPLE),("cb:monitor",BLUE)]:
        box(x,stock[k],(1,2),k[3:],col)
    path(x,b(route["cob:approach"]),color=ORANGE,marker="o",ms=3,label="Seat→FOUR→SIX reference")
    path(x,b(route["cob:bank"]),color=GREEN,ls="--",label="bank preview")
    labels(x,(1,2))
    notes(y,"Ordinary turn-free course",[
        ("Regard", "Read the filed apparatus from the entering Square."),
        ("Preview ALONG THROUGH", "Inspect the comparison and finite refusal."),
        ("Regard HERE FROM THERE", "Use the reciprocal chart of the same source."),
        ("Return", "Recover the entering owner’s Square and TURN 0.")])
    save(fig,8)


def main():
    parser=argparse.ArgumentParser()
    parser.add_argument("--format",choices=("svg","png"),default="svg")
    parser.add_argument("--out",type=Path,default=HERE)
    args=parser.parse_args()
    native=json.loads((HERE/"native-probe.json").read_text())
    world, wh=source(native["build"], WORLD)
    card, ch=source(native["build"], CARD)
    lawful, lh=source(native["build"], LAWFUL)
    data=replay(native,world,card,lawful)
    output=dict(build=native["build"], source_sha256={WORLD:wh,CARD:ch,LAWFUL:lh}, **data)
    export=compare_export(native,data)
    if export is not None:
        output["exact_native_export"]=export
    draw(args.out,args.format,native,world,data)
    if args.format=="svg":
        path=args.out/"evidence.json"
        path.write_text(json.dumps(output,indent=2,ensure_ascii=False,default=lambda v:v.tolist())+"\n")
    print(f"{native['build']}: B-first source and Copper comparisons passed; 8 {args.format.upper()} views")


if __name__=="__main__":
    main()
