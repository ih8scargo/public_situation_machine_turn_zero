"""Independent CR-157 numerical readback on the exact Git-sourced native packet."""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

HERE = Path(__file__).resolve().parent
Q = np.array([[1, 0, 0], [0, 0, 1], [0, -1, 0]])
SHIFT = np.array([3, 5.02, .4])
CARD = "priv/grounding/twentieth/twentieth-c-relationings.json"
STORY = "giraffe/video-one/GIRAFFE-VIDEO-ONE.md"
STORY_REF = "4d312b228fe9d5132b1a248e9a1bf01a7c4e0196"
DECEMBER_7_REF = "228914382f9ecd304c3a379eae099083f5b56502"
RETREADING = "docs/correspondencing/retreading-correspondencing-mobs.md"
TOL = 1e-10


def blob(ref, path):
    return subprocess.check_output(["git", "show", f"{ref}:{path}"], cwd=HERE)


def close(p, q):
    np.testing.assert_allclose(p, q, atol=TOL, rtol=0)


def chart_b(p):
    return np.asarray(p) @ Q.T + SHIFT


def chart_a(p):
    return (np.asarray(p) - SHIFT) @ Q


def length(points):
    return float(np.linalg.norm(np.diff(points, axis=0), axis=1).sum())


def section_intersection(origin, direction, corners, finite):
    # Work in B from the exact A operands. Side normals are ordered with the face.
    o = chart_b(origin)
    d = Q @ np.asarray(direction)
    p, q, _, r = chart_b(corners)
    u, v = q - p, r - p
    n = np.cross(u, v)
    n /= np.linalg.norm(n)
    denominator = n @ d
    if abs(denominator) < TOL:
        return dict(t=None, reason="parallel")
    t = (n @ (p - o)) / denominator
    point = o + t * d
    uv = [(point - p) @ u / (u @ u), (point - p) @ v / (v @ v)]
    reverse = -(n @ (p - o)) / denominator
    close(o - reverse*d, point)
    return dict(t=float(t), reverse_same_origin_t=float(reverse), point_B=point, point_A=chart_a(point),
                uv=uv, inside=bool(min(uv)>=-TOL and max(uv)<=1+TOL),
                directed=bool(t>=0 and (not finite or t<=1)))


def source_report(probe):
    close(np.linalg.det(Q), 1)
    build = probe["build"]
    story = blob(STORY_REF, STORY)
    lines = story.decode().splitlines()
    assert "curving upper end terminates in the Little Crystal Ball Thing" in lines[2127]
    assert "clear, cylindrical, elevator-looking thing" in lines[4628]
    assert "cream-colored canvas-like tunnels" in lines[2921]
    december_7 = blob(DECEMBER_7_REF, RETREADING).decode().splitlines()
    assert "December 7" in december_7[669] and "withdraws" in december_7[671]
    assert all(word in december_7[671] for word in ("Voicing Boxing", "CUBICAL Letter Cage", "INVOLUMING", "FLOATATIONING"))
    card = json.loads(blob(build, CARD))
    a, b = (probe["readings"][chart] for chart in ("A", "B"))

    faces = []
    for i, face in enumerate(probe["card_faces"]):
        ff, bb = face["chart_a"], face["chart_b"]
        assert ff["ordinal"] == bb["ordinal"] == i and ff["id"] != bb["id"]
        close(chart_a(face["b_signed_path"]), bb["paths"])
        close(ff["paths"], bb["paths"])
        faces.append(dict(ordinal=i, here=ff["id"], across=bb["id"], b_path=face["b_signed_path"],
                          regarding_a=sorted(set(face["moves_a"])), regarding_b=sorted(set(face["moves_b"]))))
    assert len(faces) == 10

    cages = probe["cages"]
    assert len(cages) == 25 and probe["cage_refusal"] is None
    assert "".join(p["letter"] for p in cages) == "THEPUBLICSITUATIONMACHINE"
    letters = []
    for i, cage in enumerate(cages):
        interval = cage["interval"]
        close(interval, [i/25, (i+1)/25])
        native = np.asarray(cage["native"]["centerline"])
        projected = np.asarray(cage["projection"]["centerline"])
        # Here the unplaced native reader deliberately uses the same source points.
        close(native, projected)
        close(chart_a(chart_b(native)), native)
        unit_basis = np.asarray(cage["native"]["glyph"]["basis"])
        close(unit_basis @ unit_basis.T, np.eye(3))
        v = np.asarray(cage["native"]["materialFace"])
        close(chart_a(chart_b(v)), v)
        letters.append(dict(id=cage["id"], letter=cage["letter"], word=cage["word"], bounds=interval,
                            developed_sampled=length(native), chord=float(np.linalg.norm(native[-1]-native[0]))))

    zero_a, zero_b = a["conjoint_zero"], b["conjoint_zero"]
    low = np.asarray(zero_a["lower"]["native_mouth"])
    high = np.asarray(zero_a["upper"]["native_eye"])
    close(chart_a(zero_b["lower"]["native_mouth"]), low)
    close(chart_a(zero_b["upper"]["native_eye"]), high)
    close(low, card["paths"]["c-voice"][0][0])
    assert zero_b["upper"]["mounted_ray_origin"] is None
    assert zero_b["lower"]["originating_pinning"] is None
    former, later = probe["body"]
    close(former["eye"]["origin"], high)
    close(former["sacral"], later["sacral"])
    close(former["light"]["origin"], later["light"]["origin"])
    close(former["light"]["direction"], later["light"]["direction"])
    angle = np.degrees(np.arccos(np.dot(former["eye"]["direction"], later["eye"]["direction"])))
    close(angle, 24)
    assert a["caging_passage"]["authored"] is b["caging_passage"]["authored"] is None

    flat = probe["flat"]
    corners = np.asarray(flat["readable"]["corners"])
    close(chart_a(flat["reciprocal"]["readable"]), corners)
    normal_b = Q @ flat["readable"]["normal"]
    close(flat["reciprocal"]["normal"], normal_b)
    width, height = (np.linalg.norm(corners[k]-corners[0]) for k in [1,3])
    close([width,height,flat["readable"]["thickness"]], [1.70,.74,.020])
    p, q = np.asarray(probe["voicing"][:2])
    rays = {
        "eye": (former["eye"]["origin"], former["eye"]["direction"], False),
        "light": (former["light"]["origin"], former["light"]["direction"], False),
        "voice": (p,q-p,True)
    }
    flat_hits = {name: section_intersection(o,d,corners,finite) for name,(o,d,finite) in rays.items()}
    assert not any(r["inside"] and r["directed"] for r in flat_hits.values())

    arc = probe["arc"]
    native = np.asarray([r["point"] for r in arc["samples"]])
    placed = np.asarray(probe["placed_coil"])
    close(placed, native*[1.5/.85,1,1.5/.85]+[3,.55,-3])
    close(chart_a(chart_b(placed)), placed)
    assert len(native) == 145 and len(arc["purchases"]) == 6
    close(arc["length"], np.hypot(.85*3*np.pi,1.5))
    close(arc["samples"][96]["address"], 2/3*arc["length"])
    close(probe["workshop_station_144"], native[96]*[3/.85,4,3/.85]+[0,8.2,2])
    close(chart_a(chart_b(probe["same_sheet"]["back_world"])), probe["same_sheet"]["world"][::-1])
    prefix = [dict(station=i, point_b=chart_b(placed[i]), prefix=length(placed[:i+1]),
                   suffix=length(placed[i:])) for i in [96,97]]
    close([r["prefix"]+r["suffix"] for r in prefix], [length(placed)]*2)

    prepared_a, prepared_b = (probe["native_station_previews"][chart] for chart in ("A","B"))
    for group in (prepared_a,prepared_b):
        assert group[0] is None and group[3] is None
    station_rows = []
    for aa, bb in zip(prepared_a[1:3], prepared_b[1:3],strict=True):
        a_sta,b_sta=aa["station"],bb["station"]
        close(chart_a(b_sta["point"]["regarded"]),a_sta["point"]["a"])
        close(np.asarray(b_sta["basis"])@Q,a_sta["basis"])
        close(np.asarray(b_sta["ray"])@Q,a_sta["ray"])
        close(chart_a(bb["fixed_eye"]["regarded"]),aa["fixed_eye"]["a"])
        station_rows.append(dict(source=aa["source"],ordinal=aa["station"]["index"],
                                 sample=a_sta["sample"], degrees=a_sta["degrees"],
                                 A=a_sta["point"]["a"], B=b_sta["point"]["regarded"], ray_B=b_sta["ray"]))
    door_rows=[]
    for door in probe["doors"]:
        poly=np.asarray(door["points"])
        close(chart_a(chart_b(poly)),poly)
        door_rows.append(dict(id=door["id"],source=door["source"],corners_B=chart_b(poly),
                              edge_lengths=np.linalg.norm(np.diff(np.vstack([poly,poly[0]]),axis=0),axis=1)))
    assert len(door_rows)==8
    close(sorted(set(np.round(door_rows[0]["edge_lengths"],6))), [.84,2.05])
    flat_pairs={}
    for name in ("here","monitor"):
        quad=np.asarray(probe["separate_flat_references"][name]["corners"])
        width_check,height_check=(np.linalg.norm(quad[k]-quad[0]) for k in (1,3))
        close([width_check,height_check],[4,4])
        flat_pairs[name]=chart_b(quad)
    close(np.linalg.norm(np.diff(probe["separate_flat_references"]["seam"],axis=0)),4)

    owner_guard = probe["ordinary_read_contract"]
    assert owner_guard["phase"] == {"phase":"pending", "opened":False, "turn":0}
    assert set(owner_guard["refused"].values()) == {"stale_turn","foreign_owner","stale_revision",
                                                     "stale_draft","stale_geometry_revision","wrong_source"}
    assert probe["initial"] == {"selected_card":0,"sequence":0,"turn":0}
    return dict(
        build=build, geometry_revision=probe["geometry_revision"],
        historical=dict(revision=STORY_REF, path=STORY, sha256=hashlib.sha256(story).hexdigest(),
                        movement_five=2128, clear_elevator_to_tunnel=[2895,2922],
                        seated_curved_selection=[4629,4673], december_seven={"revision":DECEMBER_7_REF,"path":RETREADING,"line":672}),
        cards=faces, cages=letters,
        two_zero=dict(lower_A=low, upper_A=high, upper_B=chart_b(high), lower_B=chart_b(low),
                      eye_pivot_deg=float(angle), eye_before_A=former["eye"], eye_after_A=later["eye"],
                      selected_preview_mount=None),
        flat=dict(id=flat["readable"]["id"], source=flat["ancestry"]["flat"], A=corners,
                  B=flat["reciprocal"]["readable"], normal_B=normal_b, width=float(width),
                  height=float(height), aspect=float(width/height), hits=flat_hits, installed_envelope=None),
        helical=dict(version=arc["version"], samples=145, purchases=6, native_analytic=arc["length"],
                     native_sampled=length(native), placed_sampled=length(placed), adjacent=prefix,
                     native_station_96=arc["samples"][96], old_copper_workshop_index=144,
                     workshop_pair=probe["same_sheet"], fitted_elevator=None, paid_out=None),
        navigation=dict(prepared=station_rows, doors=door_rows, separate_reference_flats_B=flat_pairs,
                        held_physical_connector=True, prepared_ordinal_is_door_authority=False),
        ordinary_read_contract=owner_guard,
        owner_transfer=dict(standing_A="synthetic A only", standing_B="synthetic B only",
                            onward_share=None, reciprocal_receipt=None, production_coordinates=None),
    )


def draw(out, data, probe):
    """Three related measurements in the one inherited source topology."""
    plt.rcParams.update({"svg.hashsalt":"cr157-xxv","svg.fonttype":"none","font.family":"DejaVu Sans"})
    fig, axes = plt.subplots(1,3,figsize=(13,4.7),facecolor="#f7f8fa")
    fig.subplots_adjust(left=.07,right=.975,bottom=.235,top=.77,wspace=.33)
    fig.text(.07,.91,"CR-157 · Card, Flat and helical continuity",fontsize=22,weight="bold",color="#1b2d3e")
    fig.text(.07,.83,f"Bill Green XXV · B-first source readback · {data['build'][:8]}",fontsize=10,color="#335d80")
    fig.text(.07,.07,"The existing Flat returns to its original dimensions. Cage intervals, Card elections and helical stations keep separate addresses.\n"
             "Station 96/97 advance only the preview. Historical Crystal Ball, fitted Elevator and reciprocal disclosure remain held.",
             color="#213647",fontsize=9.4)
    chart = axes[0]
    for number, word in enumerate(["THE","PUBLIC","SITUATION","MACHINE"]):
        group=[c for c in data["cages"] if c["word"]==word]
        chart.barh(number,group[-1]["bounds"][1]-group[0]["bounds"][0],left=group[0]["bounds"][0],height=.54,color="#336786")
        for g in group:
            chart.text(np.mean(g["bounds"]),number,g["letter"],color="white",ha="center",va="center",fontsize=7)
    chart.set(title="Ordered CUBICAL cages",xlabel="Source interval",yticks=range(4),yticklabels=["THE","PUBLIC","SITUATION","MACHINE"],xlim=(0,1))
    chart.invert_yaxis()
    chart = axes[1]
    f=np.asarray(data["flat"]["B"])
    f=np.vstack([f,f[0]])
    chart.plot(f[:,0],f[:,2],color="#156a60",marker="o",ms=4)
    chart.set(title="NINTH Flat · 1.70 × .74",xlabel="B X / EX-TENTS",ylabel="B Z / EX-TENTS",aspect="equal")
    chart.invert_yaxis()
    chart = axes[2]
    b=chart_b(probe["placed_coil"])
    chart.plot(b[:,1],b[:,2],color="#336786")
    for i,color in [(96,"#ac4a34"),(97,"#156a60")]:
        chart.scatter(b[i,1],b[i,2],label=str(i),color=color)
    chart.set(title="Same placed source at 96 and 97",xlabel="B Y / EX-TENTS",ylabel="B Z / EX-TENTS")
    chart.legend(fontsize=8,loc="lower right")
    chart.invert_yaxis()
    for ax in axes:
        ax.set_facecolor("#f7f8fa")
        ax.grid(alpha=.18)
        ax.spines[["top","right"]].set_visible(False)
    path=out/"signed.svg"
    fig.savefig(path,metadata={"Date":None})
    path.write_text("\n".join(line.rstrip() for line in path.read_text().splitlines())+"\n")
    plt.close(fig)


def main():
    parser=argparse.ArgumentParser()
    parser.add_argument("--out",type=Path,default=HERE)
    parser.add_argument("--probe",type=Path,default=HERE/"native-probe.json")
    args=parser.parse_args()
    args.out.mkdir(parents=True,exist_ok=True)
    probe=json.loads(args.probe.read_text())
    data=source_report(probe)
    draw(args.out,data,probe)
    (args.out/"evidence.json").write_text(json.dumps(data,indent=2,ensure_ascii=False,
        default=lambda v:v.tolist())+"\n")
    print(f"{probe['build']}: B-first Card, Cage, Flat, Helix and source-bound refusal readback passed")


if __name__=="__main__":
    main()
