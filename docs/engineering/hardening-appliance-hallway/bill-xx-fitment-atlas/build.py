#!/usr/bin/env python3
"""Recompose the frozen CR-119 Atlas and render signed supplemental plates."""
import argparse
import hashlib
import html
import io
import json
import os
from pathlib import Path
import re
import subprocess
from tempfile import TemporaryDirectory
import textwrap

import fitz
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from reportlab.lib.pagesizes import A4, landscape
from reportlab.pdfgen.canvas import Canvas

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]
REPO = "https://github.com/ih8scargo/public_situation_machine_turn_zero"
HALL = "docs/engineering/hardening-appliance-hallway"
OLD = "b7e6923ac57098aa54a0af341589f026c61d6b08"
OLD_APP = "96eb5dbade46124b034eeecd3903d37177200d1f"
ASM = "65239c66a3865268d0bc038d48e0e46a27036996"
BILL = "c93c949fded75001fa352d9e0a2df9769c416bc0"
APP = "b8d8c72daf37903aac332b01e89d7a7c378115a3"
PEER = "c6bc613d022ca87ad18d7348df37f437b0991465"
EAR = "aa906db307f940026a2a75691b648106c361bcc5"
APPOINT = "702bb73ee1be9cdb0b088c8893946a0c7a16b81d"
ELECTION = "4931c6ae96d573e16a340464c800449c92c714bc"
ARCH = "lib/public_situation_machine_turn_zero/architecture/"
LIVING = HALL + "/bill-xx-living-chip"
CR119 = HALL + "/bill-cr119"
JOINT = HALL + "/bill-xx-atlas-assembly"
INK, TEAL, RED, AMBER, SILVER = "#142b3b", "#06716f", "#ab354b", "#8f530d", "#536b79"
PALE, PAPER = "#e8efef", "#fbfcfa"
SOURCES = {}


def blob(commit, path):
    raw = subprocess.check_output(["git", "show", f"{commit}:{path}"], cwd=ROOT)
    SOURCES[f"{commit}:{path}"] = hashlib.sha256(raw).hexdigest()
    return raw


def load(commit, path):
    return json.loads(blob(commit, path))


def url(commit, path):
    file, _, anchor = path.partition("#")
    return f"{REPO}/blob/{commit}/{file}" + (f"#{anchor}" if anchor else "")


def put_json(path, obj):
    path.write_text(json.dumps(obj, indent=2, ensure_ascii=False) + "\n")


def cyc(points):
    return [*points, points[0]]


def line(ax, points, dims, color, label=None, dashed=False, close=False, width=1.8):
    values = np.asarray(cyc(points) if close else points)
    ax.plot(values[:, dims[0]], values[:, dims[1]], "--" if dashed else "-",
            color=color, label=label, linewidth=width, solid_capstyle="round")


def point(ax, p, dims, label, color=INK, delta=(5, 5)):
    x, y = p[dims[0]], p[dims[1]]
    ax.scatter([x], [y], color=color, s=20, zorder=5)
    ax.annotate(label, (x, y), xytext=delta, textcoords="offset points",
                color=color, fontsize=8, weight="semibold", zorder=6,
                bbox={"fc": PAPER, "ec": "none", "alpha": .86, "pad": .6})


def frame(ax, title, x, y, equal=True):
    ax.set(title=title, xlabel=x, ylabel=y, facecolor=PAPER)
    ax.title.set_color(INK)
    ax.grid(color="#dce5e6", linewidth=.6)
    if equal:
        ax.set_aspect("equal", adjustable="box")
    ax.margins(.15, .18)
    for spine in ax.spines.values():
        spine.set_color("#adbec5")
    ax.tick_params(colors=SILVER, labelsize=8)


def legend(ax):
    ax.legend(loc="best", frameon=True, framealpha=.96, fontsize=7.2, ncol=1)


def sheet(meta, subtitle, cols=3):
    f, axs = plt.subplots(1, cols, figsize=(11.69, 8.27))
    f.patch.set_facecolor(PAPER)
    f.subplots_adjust(left=.07, right=.963, top=.775, bottom=.355, wspace=.40)
    f.text(.068, .943, "MACHINE ATLAS  /  WORKING FITMENTING", color=TEAL,
           weight="bold", fontsize=10)
    f.text(.957, .943, meta["id"], ha="right", color=TEAL, fontsize=10, weight="bold")
    f.text(.068, .882, meta["title"], color=INK, fontsize=22, weight="bold")
    f.text(.068, .835, subtitle, color=SILVER, fontsize=10, wrap=True)
    return f, axs


def footer(f, meta, notes):
    f.add_artist(plt.Line2D([.068, .957], [.224, .224], transform=f.transFigure, color=TEAL, linewidth=1))
    f.text(.068, .197, "READING AND NEXT FITMENT", color=TEAL, weight="bold", fontsize=9)
    y = .171
    for note in notes:
        for row in textwrap.wrap(note, width=126):
            f.text(.068, y, row, fontsize=8.4, color=INK)
            y -= .020
    f.text(.068, .042, "SOURCE  " + meta["plate_source"], fontsize=7.3, color=SILVER)
    f.text(.068, .022, "JOINTS  " + " · ".join(meta["joints"]) + "    /    " + meta["stand"],
           fontsize=7.3, color=AMBER, weight="semibold")


META = [
    dict(id="G08-r2", title="Needle Furnishing through the Wall center", parent="G08",
         family="Priority fitmenting", stand="APPOINTED DIRECTION · PREPARED HIT · FITTED CONTACT YELLOW",
         frame="A world model units and dimensionless Wall UV",
         joints=["II J06", "III T", "X14", "S03", "S04", "S05"],
         plate_source="c93c949f · Living Chip verification.json#/native_prepared_read/fifth_furnishing",
         sources=[(APPOINT, "docs/correspondencing/needle-wall-center-and-deterministic-oag-fitmenting-2026-12-16.md"),
                  (BILL, LIVING + "/verification.json"), (APP, ARCH + "same_needle_assembly.ex"),
                  (APP, ARCH + "card_motor.ex#L792-L830")],
         missing="Actual posed Needle face/mark boundaries, .01 issued patch and finite ordered receiving extent."),
    dict(id="G05-r2", title="Reciprocal A/B finite receiving", parent="G05",
         family="Priority fitmenting", stand="SIGNED NATIVE COMPARISON · INDEPENDENT B TRANSITION YELLOW",
         frame="Common B chart model units; normalized signed B depth parameter",
         joints=["I J06", "III O", "III W", "X17", "S05", "S06"],
         plate_source="65239c66 · Assembly verification.json#/receiver   |   b7e6923a · CR-109 verification.json#/native",
         sources=[(ASM, JOINT + "/verification.json"),
                  (OLD, HALL + "/gobbs-cr109/verification.json"),
                  (EAR, HALL + "/earline-reciprocal-addendum/README.md"),
                  (APP, ARCH + "rooming_fashion.ex#L143-L214")],
         missing="B’s own signed Table receipt and election, actual TWO material depth, complete finite passage and elected Tone."),
    dict(id="E07-r1", title="Realized Treadmill arrival and operative OAG", parent=None,
         family="Priority fitmenting", stand="NATIVE REDUCER · DETACHED CONTACTS · SAME-HOLDING BINDING YELLOW",
         frame="Detached Road u, signed BANK offset in u, independent World A Gauge rail",
         joints=["II J02", "III E", "III H", "X05", "S02"],
         plate_source="c93c949f · Living Chip verification.json#/detached/station   |   b8d8c72d · HelicalNext",
         sources=[(BILL, LIVING + "/verification.json"), (APP, "assets/js/elementary_opening.js#L185-L218"),
                  (APP, ARCH + "helical_next.ex#L27-L65"),
                  (PEER, HALL + "/gobbs-operative-oag-workshop/README.md")],
         missing="Common finite signed section bound to actual fixed-step producer, elected Gauge, same Holding and exact revisions."),
    dict(id="A01-r2", title="ONE Machine · common datum and signed cuts", parent="A01",
         family="Whole Machine", stand="RELIABLE REFERENCE AND NATIVE STOCK · MOUNTED JOINS YELLOW",
         frame="World chart A, source origin (0,0,0), geometric model units",
         joints=["I J04", "III A", "III B", "III F", "III G", "S01", "S02"],
         plate_source="b7e6923a · CR-119 native.json#/reliable, /optics, /scene   |   96eb5dba archive scope",
         sources=[(OLD, CR119 + "/native.json"), (APP, ARCH + "zeroth_issuing.ex"),
                  (APP, ARCH + "situated_camera.ex"), (APP, ARCH + "computatorium.ex")],
         missing="Mounted transitions across the declared reference frames and Camera WITH Eye transform."),
    dict(id="F07-r1", title="Situated RE-Surfacing Table", parent=None,
         family="Table affordmentings", stand="NATIVE AFFORDMENTINGS · HUMAN FURNISHING GATE SUSPENDED",
         frame="World A X/Z Plan and X/Y Elevation; signed HALF A/B in respective frames",
         joints=["I J03", "II J07", "III D", "III P", "X17", "S06"],
         plate_source="b7e6923a · CR-119 native.json#/table, /half   |   b8d8c72d · ordinary guards",
         sources=[(OLD, CR119 + "/native.json"), (APP, ARCH + "at_rest_table_gauge.ex"),
                  (APP, ARCH + "at_rest_restep.ex"), (APP, ARCH + "card_motor.ex")],
         missing="B’s independently elected Table and matched material depth; actual material sweep remains held."),
]


def needle(meta, living):
    ref = living["native_prepared_read"]["fifth_furnishing"]["chart_a"]
    wall, route = ref["wall"], ref["structural"]
    f, axes = sheet(meta, "Appointed TWO → FIVE BY WAY OF SEVEN   /   Signed reference views and finite Wall-face section")
    for ax, dims, title, y in zip(axes[:2], [(0, 2), (0, 1)],
                                 ["Plan · look down −Y", "Elevation · look along −Z"], ["+Z (u)", "+Y (u)"]):
        frame(ax, title, "+X (u)", y)
        line(ax, wall["face"], dims, SILVER, "Prepared Wall outline", close=True)
        line(ax, route[:2], dims, TEAL)
        line(ax, [route[0], wall["outside"]["point"]], dims, RED, dashed=True)
        point(ax, wall["contact"]["point"], dims, "center", TEAL, (4, -12))
        point(ax, route[0], dims, "R59 FROM", delta=(-25, 8))
        point(ax, wall["outside"]["point"], dims, "miss", RED, (-20, -13))
    a = axes[2]
    frame(a, "Wall section · ordered UV", "+U", "+V")
    line(a, [(0, 0), (1, 0), (1, 1), (0, 1)], (0, 1), SILVER, close=True)
    point(a, wall["contact"]["uv"], (0, 1), "(.5,.5)", TEAL, (-15, 7))
    point(a, wall["outside"]["uv"], (0, 1), "(1.0625,.5)", RED, (-52, -17))
    f.text(.077, .252, "Prepared R59 geometry above. The appointed operative TWO → SEVEN → FIVE path remains unplotted pending its source.", fontsize=8.3, color=AMBER)
    footer(f, meta, [
        "Furnishing: COB Tip issues YT TOWARD YT. The ordered .01 patch and the independent .01 developed Traversaling subarc have distinct sources.",
        "Retained Road: endpoint t=1; both edges miss. S-E-A-M .728842 u and Bar 1.319541 u; prepared/filed .2, carried 0.",
        "Recover the same Needle/mark and posed boundaries, PINNING THROUGH the INTERIM INTERIM Tail, ordered FOUR, Fold and finite SECOND YT.",
    ])
    assert wall["contact"]["inside"] and not wall["outside"]["inside"]
    corners = np.asarray(wall["face"])
    uv = np.linalg.lstsq(np.column_stack((corners[1]-corners[0], corners[3]-corners[0])),
                        np.asarray([wall[k]["point"] for k in ("contact", "outside")]).T-corners[0, :, None],
                        rcond=None)[0].T
    assert np.allclose(uv, [[.5, .5], [1.0625, .5]])
    return f, {"uv_independently_reconstructed": uv.tolist()}


def reciprocal(meta, assembly, harbor):
    r = assembly["receiver"]
    f, axes = sheet(meta, "CR-109 signed finite Screen witness   /   A in B chart and B's own receiver remain separately sourced")
    transform = r["b_chart_basis"]
    basis = np.array(transform["basis"])
    bpoint = lambda p: np.asarray(transform["table"]) + (np.asarray(p)-transform["native"]) @ basis
    reconstructed = bpoint(harbor["native"]["issuing"]["screen"])
    residual = np.max(np.abs(reconstructed-r["a_screen_in_b"]))
    assert residual < 1e-12
    assert np.linalg.det(basis) > .999999
    shared = bpoint(r["independent_shared_cut"]["boundary"]).tolist()
    common = np.linalg.norm(np.subtract(*shared))
    assert abs(common-4) < 1e-12
    for ax, dims, title, yy in zip(axes[:2], [(0, 2), (0, 1)],
                                   ["Plan · chart B", "Elevation · chart B"], ["+Zᴮ (u)", "+Yᴮ (u)"]):
        frame(ax, title, "+Xᴮ (u)", yy)
        line(ax, r["a_screen_in_b"], dims, TEAL, "A Screen re-expressed", close=True)
        line(ax, r["b_own_screen"], dims, AMBER, "Independent B Screen", close=True)
        line(ax, shared, dims, INK, "Common cut", width=2.8)
        point(ax, bpoint(r["a_here"]), dims, "A HERE in B", TEAL, (4, -13))
        point(ax, r["b_here"], dims, "B's own HERE", AMBER, (4, 8))
    a = axes[2]
    frame(a, "Section · signed depth test", "B interval parameter t", "Ordered incidence", equal=False)
    a.axvspan(0, 1, color=PALE, label="Allowed [0,1]")
    t = r["b_parameters"]
    a.scatter(t, range(1, 5), s=33, color=RED, label="All four before entry")
    a.set(yticks=[1,2,3,4], xlim=(-.65,1.06), ylim=(.5,4.5))
    a.axvline(0, color=INK, linewidth=.9)
    legend(a)
    f.text(.077, .252, "Teal  A re-expressed  •  ochre  B's own Screen  •  ink  common cut, length 4 u and area 0", fontsize=8.3, color=INK)
    footer(f, meta, [
        "The receiving depth is [2,10] u in this witness. Closest shortfall .053949487 u. Actual TWO material depth and independent B Table stay open.",
        "B keeps its own HERE, Holding, elected Buttoning and guarded RE-STEP. A shared line or identical projection carries no independent grant.",
        "Require the actual signed issuing/receiving boundaries, accepted material event and separate elected completed-SEVENTH Tone.",
    ])
    return f, {"reexpressed_screen_max_residual": float(residual), "common_length": float(common),
               "common_area": r["independent_shared_cut"]["area"], "all_B_parameters_before_entry": all(x < 0 for x in t)}


def oag(meta, living, roller, fixture):
    station = living["detached"]["station"]
    gauge = living["native_prepared_read"]["gauge"][1]["chart_a"]["rail"]
    f, axes = sheet(meta, "FOUR modeled contacts and actual reducer ticks   /   Rail references remain in their own signed frame")
    a = axes[0]
    frame(a, "Plan · historical course", "+X (u)", "+Z (u)")
    course = fixture["course"]
    line(a, [s["point"] for s in course["samples"]], (0, 2), SILVER)
    for wheel in roller["native"]["wheels"]:
        cp = wheel["contact"]
        a.scatter(cp[0], cp[2], color=TEAL, zorder=4)
    point(a, station["center"], (0, 2), "BANK", AMBER, (11, -12))
    a.text(.02,.04,"4 modeled contacts", transform=a.transAxes, color=TEAL, fontsize=8)
    a = axes[1]
    frame(a, "BANK · signed section", "Offset to plane (u)", "Independent case", equal=False)
    for i, side, color in [(3,"forward", TEAL),(2,"reverse", TEAL)]:
        x0, x1 = station[side + "_signed_offsets"]
        a.annotate("", xy=(x1, i), xytext=(x0, i), arrowprops={"arrowstyle":"->","color":color,"lw":2})
    a.axvline(0, color=AMBER, linewidth=1.25)
    a.scatter([station["forward_signed_offsets"][1]], [1], color=RED, marker="x", zorder=5)
    a.set(yticks=[1,2,3], yticklabels=["scrub","reverse","tick"], xlim=(-.006,.006), ylim=(.6,3.4))
    a.tick_params(axis="x", labelrotation=25)
    a = axes[2]
    frame(a, "Gauge rail · World A", "+X (u)", "+Y (u)")
    line(a, [r["point"] for r in gauge], (0, 1), TEAL)
    for r in gauge:
        point(a, r["point"], (0, 1), f'{r["ordinal"]}  {r["point"][1]:.3f}', TEAL)
    a.set(xlim=(2.1,4.75), ylim=(3.50,7.85))
    f.text(.077, .252,"BANK address 6.976539916 u  •  1/120 s  •  Gauge order EIGHT → SIX → FOUR → FIVE → SEVEN",fontsize=8.3,color=INK)
    footer(f, meta, [
        "A release tick can still cross at .897667 u/s. Brake, reverse, sheet hold and actual stop have separate native histories. Restore entry on exact Return.",
        "Use actual fixed-step provenance. Same numerical address from scrub, play/reset or a stationary command supplies no arrival.",
        "Fit the finite signed station section in the same Holding, course, source, geometry and receiver revisions. Modes and bump relations remain open.",
    ])
    assert station["forward_signed_offsets"][0] < 0 < station["forward_signed_offsets"][1]
    assert station["reverse_signed_offsets"][1] < 0 < station["reverse_signed_offsets"][0]
    return f, {"forward": station["forward_signed_offsets"], "reverse": station["reverse_signed_offsets"],
               "same_address_scrub": station["refusals"]["same_address_scrub"]}

def common_atlas(meta, base, living):
    rel = base["reliable"]
    objects = {t["id"]: t for t in base["scene"]["things"]}
    evidence = living["native_prepared_read"]["gauge"][1]["chart_a"]
    f, axes = sheet(meta, "Origin (0,0,0) in World A   /   Common dimensioned references across Plan, Elevation and Section")
    for ax, dims, title, xlab, ylab in [
        (axes[0], (0,2), "Plan · look down −Y", "+X (u)", "+Z (u)"),
        (axes[1], (0,1), "Elevation · look along −Z", "+X (u)", "+Y (u)"),
        (axes[2], (2,1), "Seat section · look along +X", "+Z (u)", "+Y (u)"),
    ]:
        frame(ax, title, xlab, ylab)
        for key, color in [("here", TEAL), ("monitor", RED), ("staging", SILVER)]:
            line(ax, rel[key]["corners"], dims, color, close=True, dashed=key=="staging")
        line(ax, rel["seam"], dims, INK)
        line(ax, evidence["five"], dims, AMBER, dashed=True)
        line(ax, [[1.8,1.10,-1],[4.2,1.10,-1]], dims, "#6a538b")
        point(ax, base["optics"]["seat"], dims, "Seat", INK, (5,-8))
        point(ax, [3,2.4,-1], dims, "Needle FROM", RED, (4,8))
        point(ax, base["perch"]["origin"], dims, "NINTH", INK, (-9,8))
        point(ax, base["table"]["finished_table"], dims, "Table", AMBER, (6,-13))
        point(ax, objects["bodily-cob"]["origin"], dims, "COB", INK, (6,6))
        point(ax, base["optics"]["camera"], dims, "Camera", INK, (5,8))
    axes[2].quiver([-3,-1],[2.4,.4],[0,-1],[1,0],angles="xy",scale_units="xy",scale=2.2,color=[TEAL,RED])
    f.text(.077, .252,"Teal  HERE (+Y normal)  •  rose  Monitor (−Z normal)  •  purple  Bar  •  dashed  staging / R59",fontsize=8.1,color=INK)
    footer(f, meta, [
        "EIGHT bounds [0.5,0,−6.5] to [8.5,8,1.5]; CUBICAL SIX side 6 u, finite HERE and Monitor FOUR side 4 u.",
        "ZEROETH authenticated. Two perpendicular native faces and their opposing sides remain separately signed. A/B normals transform as directions.",
        "Bar 2.4 u; finite S-E-A-M 4 u; the fixed camera and directed Eye retain separate sources. Camera WITH Eye is appointed and unmounted here.",
    ])
    a = np.asarray(rel["here"]["basis"][-1])
    b = np.asarray(rel["monitor"]["basis"][-1])
    assert np.dot(a,b) == 0
    return f, {"plane_normal_dot": float(np.dot(a,b))}


def table_plate(meta, base):
    f, axes = sheet(meta, "Existing Table and marked controls   /   Native sections, exact Holding and distinct consequent phases", 2)
    tab, half = base["table"], base["half"]
    world = base["reliable"]
    for ax,dims,title,y in zip(axes,[(0,2),(0,1)],["Plan · World A","Elevation · World A"],["+Z (u)","+Y (u)"]):
        frame(ax,title,"+X (u)",y)
        line(ax,world["here"]["corners"],dims,TEAL,close=True)
        line(ax,world["seam"],dims,INK)
        line(ax,tab["support"]["points"],dims,AMBER)
        line(ax,half["a"],dims,RED,width=2.8)
        point(ax,tab["finished_table"],dims,"Finished Table",AMBER,(-59,8))
        point(ax,tab["invariant_camera"],dims,"Fixed Camera",INK,(5,-12))
        point(ax,base["optics"]["seat"],dims,"Seat",INK,(5,-13))
    f.text(.077, .252,"A HALF signed extent −.50 u in Z   /   Same extent in B runs −.50 u in Y",fontsize=8.3,color=INK)
    footer(f, meta, [
        "Regard actual THREE/Table or FOUR/Gauge, re-reference the held Card, and Return to the exact source.",
        "Prepare an eligible Pocketing and pending Buttoning only in its own Holding. Stale, foreign, unsupported and premature operations refuse.",
        "Material RE-STEP needs the originating signed Cross LOCK, directed sweep and separate authority. B keeps an independent Table/election.",
    ])
    assert abs(np.linalg.norm(np.subtract(*half["a"]))-.5)<1e-12
    assert abs(np.linalg.norm(np.subtract(*half["b"]))-.5)<1e-12
    return f, {"signed_HALF":half["extent"],"both_HALF_magnitudes":.5}


def render(fig, plate, out, temp):
    name = plate["id"]
    folder = out / "plates"
    folder.mkdir(exist_ok=True)
    for ext in ("svg", "png"):
        options = {"dpi": 144} if ext=="png" else {"metadata": {"Date":None}}
        path = folder / f"{name}.{ext}"
        fig.savefig(path, **options)
        if ext == "svg":
            path.write_text("\n".join(row.rstrip() for row in path.read_text().splitlines()) + "\n")
    fig.savefig(temp / f"{name}.pdf", metadata={"CreationDate":None,"ModDate":None})
    plt.close(fig)


def gallery(out, metadata, final):
    e = html.escape
    priorities = "".join(
        '<article id="'+e(m["id"])+'"><a href="plates/'+e(m["id"])+'.svg"><img loading="lazy" src="plates/'+
        e(m["id"])+'.png" alt="'+e(m["title"])+'"></a><h2>'+e(m["id"]+" · "+m["title"])+'</h2><p class="status">'+
        e(m["stand"])+'</p><p>'+e(m["missing"])+'</p><p><a href="plates/'+e(m["id"])+'.svg">SVG</a> · <a href="plates/'+
        e(m["id"])+'.png">PNG</a></p><details><summary>Exact sources and joint IDs</summary><p>'+
        e(m["frame"]+" · "+", ".join(m["joints"]))+'</p><ul>'+
        "".join('<li><a href="'+e(url(c,p))+'">'+e(c[:8]+" · "+p)+'</a></li>' for c,p in m["sources"])+
        '</ul></details></article>' for m in metadata)
    if final:
        inherited = load(OLD, CR119 + "/plate-index.json")
        revs = {m["parent"]: m["id"] for m in metadata if m["parent"]}
        rows = ""
        for m in inherited:
            i = m["id"]
            svg = url(OLD, CR119 + f"/plates/{i}.svg")
            png = url(OLD, CR119 + f"/plates/{i}.png")
            disposition = '<a href="#'+revs[i]+'">Supplemented by '+revs[i]+'</a>' if i in revs else "Carried at inherited scope"
            rows += f'<tr><th scope="row">{i}</th><td>{e(m["title"])}</td><td>{disposition}</td><td><a href="{svg}">SVG</a> · <a href="{png}">PNG</a></td></tr>'
        final_sections = f'<section><h2>Inherited 48 plates</h2><table><thead><tr><th>ID</th><th>Plate</th><th>Disposition</th><th>Files</th></tr></thead><tbody>{rows}</tbody></table></section>'
        matrix = json.loads((out/"joints.json").read_text())
        matrix_rows = "".join(
            f'<tr id="{e(r["key"])}"><th scope="row">{e(r["id"]+" · "+r["name"])}</th><td>{e(r["state"])}</td><td>{e(r["readback"])}</td><td>{e(r["next"])}</td><td><a href="{e(r["evidence"])}">Witness</a></td></tr>'
            for r in matrix)
        final_sections += '<section id="joints"><h2>65 joint dispositions</h2><table><thead><tr><th>Joint</th><th>State</th><th>Current readback</th><th>Smallest next check</th><th>Source</th></tr></thead><tbody>'+matrix_rows+'</tbody></table></section>'
        links = '<a href="atlas.pdf">Landscape PDF</a> · <a href="#joints">Joint matrix</a> · <a href="table.md">Table affordmentings</a> · <a href="plates.json">Plate/source index</a>'
    else:
        final_sections = ""
        links = '<a href="receiving.md">Receiving Return</a>'
    page = f"""<!doctype html>
<html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Machine Atlas · Working Fitmenting</title>
<style>
:root{{color-scheme:light;--ink:#142b3b;--mute:#536b79;--teal:#06716f;--line:#cad7da;--paper:#fbfcfa}}
*{{box-sizing:border-box}}body{{margin:0;background:var(--paper);color:var(--ink);font:16px/1.55 system-ui,sans-serif}}
header,main{{max-width:1160px;padding:1.3rem 1.5rem;margin:auto}}header{{padding-top:3rem;border-bottom:1px solid var(--line)}}
h1{{font-size:clamp(2rem,4vw,3.4rem);line-height:1.07;margin:.45rem 0}}h2{{line-height:1.2}}a{{color:var(--teal)}}nav{{margin:1rem 0}}
article{{margin:1.1rem 0;padding:1.1rem;border:1px solid var(--line);background:white}}img{{width:100%;height:auto;display:block;border:1px solid var(--line)}}
.status{{color:#80500e;font-weight:700}}section{{margin:2rem 0}}table{{border-collapse:collapse;width:100%}}td,th{{border-bottom:1px solid var(--line);padding:.5rem;text-align:left;vertical-align:top}}td{{overflow-wrap:anywhere}}li{{overflow-wrap:anywhere}}
@media(max-width:680px){{th,td{{font-size:.84rem;padding:.25rem}}header,main{{padding:.85rem}}}}
</style><header><div>Bill Green the Twentieth</div><h1>Machine Atlas · Working Fitmenting</h1>
<p>Signed sections and joint dispositions for Human Regarding. AT REST remains YELLOW.</p><nav>{links}</nav></header>
<main><section aria-label="Current signed plates">{priorities}</section>{final_sections}</main></html>"""
    (out/"index.html").write_text(page)


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--output", type=Path, default=HERE)
    p.add_argument("--priority", action="store_true")
    args = p.parse_args()
    out = args.output
    out.mkdir(parents=True, exist_ok=True)
    matplotlib.rcParams.update({"svg.hashsalt":"bill-twentieth-fitment-atlas", "svg.fonttype":"none",
                                "font.family":"DejaVu Sans", "font.size":9, "axes.titlesize":11})
    os.environ["SOURCE_DATE_EPOCH"] = "0"
    living = load(BILL, LIVING + "/verification.json")
    assembly = load(ASM, JOINT + "/verification.json")
    harbor = load(OLD, HALL+"/gobbs-cr109/verification.json")
    roller = load("ee4ba1b28767612f9e452b4a54641fff07f937a3", HALL+"/bill-xx-roller-workshop/verification.json")
    fixture = load(APP, "docs/visual-witnesses/cob-alongside/course-contract.json")
    base = load(OLD, CR119 + "/native.json")
    checks = {}
    metadata = META[:3] if args.priority else META
    painters = [(needle,(living,)), (reciprocal,(assembly,harbor)), (oag,(living,roller,fixture)),
                (common_atlas,(base,living)), (table_plate,(base,))]
    with TemporaryDirectory(dir=out) as directory:
        temp = Path(directory)
        for meta,(painter,inputs) in zip(metadata, painters):
            fig, checks[meta["id"]] = painter(meta,*inputs)
            render(fig,meta,out,temp)
        if not args.priority:
            finish(out,temp,checks)
        gallery(out,metadata,not args.priority)
    put_json(out/"verification.json", {"observed_application":{"commit":APP,"kind":"read-only inherited native evidence and independent calculations","peer_candidate":PEER,"historical_CR119_executable":OLD_APP},
                                       "checks":checks,"source_sha256":SOURCES})


if __name__ == "__main__":
    main()
