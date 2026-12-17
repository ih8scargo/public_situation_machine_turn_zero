#!/usr/bin/env python3
"""Recompose the frozen CR-119 Atlas and render signed supplemental plates."""
import argparse
from base64 import b64encode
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
from PIL import Image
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
CORNERS = "a0522e967c5dbfa3b11ee54920dd56ba0211b93c"
CORNER_APP = "2affd5017cde00dec51c31237fcbfdef01523cf5"
THROUGHBY = "3765fdeebd7f44422224d65dbaa58a8df33331e1"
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
    dict(id="06-r2", title="FOUR fours through the Projectioning Crossing", parent=None,
         family="Whole Machine", stand="COMMON BEARING APPOINTED · NATIVE REFERENCE FIT · CORNER CONSUMER YELLOW",
         frame="Local UV; reliable HERE World A and its proper B re-expression, in u",
         joints=["III A", "I J04", "II J03"],
         plate_source="65239c66 · original Plate 06 / Coming Aboard circuit   |   b8d8c72d · reliable HERE and R05",
         sources=[(CORNERS, "docs/correspondencing/conjoint-four-fours-roundabout-corner-bearinging-constructioning-2026-12-16.md"),
                  (ASM, "docs/architecture/inspectioning/machine-atlas/plates/06-quadrangling.svg"),
                  (ASM, "lib/public_situation_machine_turn_zero_web/components/coming_aboard_panel.ex#L283-L363"),
                  (APP, ARCH + "projectioning_manifold.ex#L22"),
                  (APP, ARCH + "card_relationings.ex#L63-L94")],
         missing="Same-occurrence native corner consumer and its common elected Bearing; installed support and material transfer remain open."),
    dict(id="G08-r3", title="Wall THROUGHBY · straight issue and developed Road", parent="G08",
         family="Priority fitmenting", stand="HUMAN-APPOINTED ORDER · PREPARED WALL AND FILED ROAD · ACTUAL FINITE ISSUE YELLOW",
         frame="R59 World A section and Wall UV; straight Relationing order and separate developed Road witnesses",
         joints=["II J06", "III T", "X14", "S03", "S04", "S05"],
         plate_source="3765fdee · Human order   |   c93c949f · prepared Wall   |   4e5d3bed · filed Road   |   65239c66 · two TURNs",
         sources=[(THROUGHBY, "docs/correspondencing/conjoint-wall-throughby-straight-issuing-road-refashioning-addendum-2026-12-16.md"),
                  (CORNER_APP, ARCH + "at_rest_harbor.ex#L68-L120"),
                  (BILL, LIVING + "/verification.json"),
                  ("4e5d3bed482daf0403416992ff9bc672f64ec045", HALL + "/bill-xx-seventh-road/verification.json"),
                  (ASM,"docs/architecture/inspectioning/machine-atlas/continuity.json")],
         missing="Source-bound entry, through-section, exit and actual terminal purchase at the authentic issuing mark."),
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
        is_plan = dims == (0,2)
        point(ax, base["optics"]["seat"], dims, "Seat / Eye" if is_plan else "Seat", INK, (5,-8))
        if not is_plan:
            point(ax, base["optics"]["eye"]["origin"], dims, "Eye", TEAL, (-20,-3))
        point(ax, [3,2.4,-1], dims, "Needle FROM", RED, (4,8))
        point(ax, base["perch"]["origin"], dims, "NINTH", INK, (13,12) if dims==(2,1) else (-9,8))
        point(ax, base["table"]["finished_table"], dims, "Table / Camera" if is_plan else "Table", AMBER, (6,-13))
        point(ax, objects["bodily-cob"]["origin"], dims, "COB", INK, (-28,4) if dims==(2,1) else (6,6))
        if is_plan:
            point(ax, objects["doll-source"]["origin"], dims, "Doll", SILVER, (-25,-14))
        else:
            point(ax, base["optics"]["camera"], dims, "Fixed Camera", INK, (5,8))
    axes[2].quiver([-3,-1],[2.4,.4],[0,-1],[1,0],angles="xy",scale_units="xy",scale=2.2,color=[TEAL,RED])
    f.text(.077, .252,"Teal  HERE (+Y normal)  •  rose  Monitor (−Z normal)  •  purple  Bar  •  dashed  staging / R59",fontsize=8.1,color=INK)
    footer(f, meta, [
        "EIGHT bounds [0.5,0,−6.5] to [8.5,8,1.5]; CUBICAL SIX side 6 u, finite HERE and Monitor FOUR side 4 u.",
        "ZEROETH authenticated. Two perpendicular native faces and their opposing sides remain separately signed. A/B normals transform as directions.",
        "Bar 2.4 u; finite S-E-A-M 4 u. Co-projected points retain their own depth. Camera WITH Eye is appointed and unmounted here.",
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


def corner_plate(meta, readback):
    f, axes = sheet(meta, "SIXTEEN · THE LAWFUL QUADRANGLING MENTING   /   Four separate entrances, one appointed OVER ACROSS office")
    rows = readback["entrances"]
    for ax, patch, pair, title, x, y in [
        (axes[0],None,(0,1),"Local FOUR · clockwise","+U (u)","+V (u)"),
        (axes[1],"chart_a",(0,2),"Reliable HERE · A plan","+X (u)","+Z (u)"),
        (axes[2],"chart_b",(0,1),"Same reference in B","+Xᴮ (u)","+Yᴮ (u)"),
    ]:
        frame(ax,title,x,y)
        points = [r["local"] if patch is None else r[patch]["from"] for r in rows]
        center = [2,2] if patch is None else rows[0][patch]["toward"]
        line(ax,points,pair,SILVER,close=True)
        for row,p in zip(rows,points):
            line(ax,[p,center],pair,TEAL if row["id"] in ("LL","UR") else AMBER,
                 dashed=row["id"] in ("UL","LR"))
            ax.annotate("", xy=(center[pair[0]],center[pair[1]]),
                        xytext=(p[pair[0]],p[pair[1]]),
                        arrowprops={"arrowstyle":"->","color":TEAL if row["id"] in ("LL","UR") else AMBER,"shrinkA":5,"shrinkB":9,"lw":.9})
            point(ax,p,pair,row["id"]+" "+row["source_side"],INK,(3,5))
        point(ax,center,pair,"Crossing",TEAL,(6,6))
        if patch is None:
            for p,q in zip(points,points[1:]+points[:1]):
                mid=np.add(p,np.multiply(np.subtract(q,p),.56))
                prev=np.add(p,np.multiply(np.subtract(q,p),.38))
                ax.annotate("",xy=mid,xytext=prev,arrowprops={"arrowstyle":"->","color":SILVER,"lw":1.1})
    f.text(.077,.252,"ON  [FOUR] [FOUR]     /     UPON  [FOUR] [FOUR]     ·     Two FROM HERE, two FOR Regarding OVER ACROSS",fontsize=8.5,color=INK)
    footer(f,meta,[
        "Clockwise: LL XT → UL XT → UR YT → LR YT → LL XT. A LL→UR and B UL→LR are distinct XT TOWARD YT.",
        "Both local chords 4√2 u. Source R05 trial chords 6√2 extents; B is the current-TURN measure. XT TO XT stays separate.",
        "The four arrows use one reference center, with distinct signed vectors. Native corner election, exact held Return and support require joint evidence.",
    ])
    return f, {"entrances":4,"local_chord":readback["local_diagonals"]["chord"],
               "R05_chord":readback["r05_trial"]["length"],"chart_B_crossing":readback["chart_b_center"]}


def wall_throughby(meta, living, recorded, woven):
    f, axes = sheet(meta, "THROUGHBY the RE-STEPPING Wall, TOWARD the Purchasing Surfacing   /   Three source scopes")
    wall = living["native_prepared_read"]["fifth_furnishing"]["chart_a"]["wall"]
    boundary = np.asarray(wall["face"])
    origin = np.asarray(wall["contact"]["point"])
    along_u, along_v = boundary[1]-boundary[0], boundary[3]-boundary[0]
    normal = np.cross(along_u,along_v)
    normal /= np.linalg.norm(normal)
    prepared = living["native_prepared_read"]["fifth_furnishing"]["chart_a"]["structural"]
    signs = ((np.asarray(prepared)-origin) @ normal).tolist()
    assert signs[0]*signs[2] < 0 and abs(signs[1]) < 1e-12
    ax = axes[0]
    frame(ax,"Prepared Wall face","+U (fraction)","+V (fraction)")
    line(ax,[(0,0),(1,0),(1,1),(0,1)],(0,1),SILVER,close=True)
    point(ax,wall["contact"]["uv"],(0,1),"center (.5,.5)",TEAL,(-42,10))
    point(ax,wall["outside"]["uv"],(0,1),"shifted miss",RED,(-49,-16))
    ax.set(xlim=(-.15,1.24),ylim=(-.15,1.18))
    ax = axes[1]
    ax.set_title("Issued line and Wall office",color=INK)
    ax.set(xlim=(0,1),ylim=(0,1))
    ax.axis("off")
    ax.annotate("",xy=(.90,.75),xytext=(.10,.75),
                arrowprops={"arrowstyle":"->","color":TEAL,"lw":2})
    ax.text(.10,.80,"ZEROETH",color=INK,fontsize=9,weight="bold")
    ax.text(.90,.80,"NINTH",color=INK,fontsize=9,ha="right",weight="bold")
    ax.text(.5,.67,"Straight YT TOWARD YT\nAppointed order only",ha="center",color=TEAL,fontsize=8.5)
    for index,(title,copy) in enumerate([
        ("FROM HERE · Tip","TWO → by way of SEVEN"),
        ("THROUGHBY · Wall","Entry, section and departure held"),
        ("TOWARD · Surfacing","FIFTH terminal purchase held"),
    ]):
        y=.51-index*.17
        ax.text(.10,y,title,color=INK,fontsize=9,weight="bold")
        ax.text(.10,y-.058,copy,color=SILVER,fontsize=8)
    ax = axes[2]
    frame(ax,"Filed Road · separate witness","+X (u)","+Y (u)",equal=False)
    path = recorded["inputs"]["continued"][0]["road_path"]
    line(ax,path,(0,1),AMBER)
    for p in path[1:-1]:
        ax.scatter(p[0],p[1],s=9,color=AMBER)
    point(ax,path[0],(0,1),"Road FROM",AMBER,(5,-13))
    point(ax,path[-1],(0,1),"t = 1",RED,(-24,6))
    first, second = woven["turns"]
    assert first["addresses"][-1] == second["addresses"][0]
    assert first["material"] == second["material"]
    a,b,c=first["addresses"][0],first["addresses"][-1],second["addresses"][-1]
    f.text(.077,.252,f"Earlier two-TURN weave fixture, developed addresses {a:.3f} → {b:.6f} → {c:.6f}; same material and boundary address.",fontsize=8.3,color=INK)
    footer(f,meta,[
        "R59 signed center and shifted miss are prepared comparisons. The authenticated Tip and its .01 patch still need original signed bounds at that section.",
        "The filed Traversaling centerline ends at t=1, both edges miss, .2 prepared/filed and 0 carried. The independent developed .01 subarc and Fold/SECOND YT remain open.",
        "The Snail Shell structures Curving-Menting. Curvature develops ALONG THROUGH the Road by RE-Fashioning across discrete elected TURNs.",
    ])
    return f, {"prepared_wall_normal_from_ordered_uv":normal.tolist(),
               "prepared_R59_signed_distances_world_A":signs,
               "prepared_wall_uv_center_and_miss":[wall["contact"]["uv"],wall["outside"]["uv"]],
               "filed_road_points":len(path),
               "separate_two_turn_weave_boundary":b,"observed_wall_fit":None}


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
        for m in metadata:
            src = 'src="plates/' + m["id"] + '.png"'
            priorities = priorities.replace(src, 'src="' + thumbnails((out/"plates"/(m["id"]+".png")).read_bytes()) + '"')
        inherited = load(OLD, CR119 + "/plate-index.json")
        revs = {m["parent"]: m["id"] for m in metadata if m["parent"]}
        rows = ""
        for m in inherited:
            i = m["id"]
            svg = url(OLD, CR119 + f"/plates/{i}.svg")
            png = url(OLD, CR119 + f"/plates/{i}.png")
            disposition = '<a href="#'+revs[i]+'">Supplemented by '+revs[i]+'</a>' if i in revs else "Carried at inherited scope"
            thumb = thumbnails(blob(OLD,CR119 + f"/plates/{i}.png"))
            rows += (f'<tr><th scope="row">{i}</th><td><details><summary>{e(m["title"])}</summary>'
                     f'<img loading="lazy" alt="{e(m["title"])}" src="{thumb}">'
                     f'<p>{e(m["pose"])} · {e(m["finding"])}</p></details></td>'
                     f'<td>{disposition}</td><td><a href="{svg}">SVG</a> · <a href="{png}">PNG</a></td></tr>')
        final_sections = f'<section><h2>Inherited 48 plates</h2><table><thead><tr><th>ID</th><th>Plate</th><th>Disposition</th><th>Files</th></tr></thead><tbody>{rows}</tbody></table></section>'
        matrix = json.loads((out/"joints.json").read_text())
        matrix_rows = "".join(
            f'<tr id="{e(r["key"])}"><th scope="row">{e(r["id"]+" · "+r["name"])}</th><td>{e(r["state"])}</td><td>{e(r["readback"])}</td><td>{e(r["next"])}</td><td><a href="{e(r["evidence"])}">Witness</a> · <a href="#{e(r["current_plate"])}">Plate</a> · <a href="{e(r["inherited"])}">Inherited</a></td></tr>'
            for r in matrix)
        final_sections += '<section id="joints"><h2>65 joint dispositions</h2><table><thead><tr><th>Joint</th><th>State</th><th>Current readback</th><th>Smallest next check</th><th>Source</th></tr></thead><tbody>'+matrix_rows+'</tbody></table></section>'
        option_rows = []
        for ordinal,p in enumerate(bump_options()):
            y = 58+ordinal*65
            marks = "".join(f'<rect x="{220 + 140*s:g}" y="{y-p["amplitude"]*370:g}" width="5" height="{p["amplitude"]*370:g}" fill="#06716f"/>' for s in np.arange(0,3,p["spacing"]))
            option_rows.append(f'<text x="10" y="{y}" fill="#142b3b">{p["id"]} · {p["amplitude"]:.3f} u tall</text><path d="M220 {y}h420" stroke="#536b79"/>{marks}')
        option_plot = ('<svg viewBox="0 0 660 150" role="img" aria-labelledby="profiles-label"><title id="profiles-label">'
                       'Two detached amplitude and spacing profiles over the same 3-unit interval</title>'+ "".join(option_rows)+'</svg>')
        final_sections = ('<section id="options"><h2>OAG surface alternatives</h2>'+option_plot+
                          '<p>Four .08 u bumps at .75 u spacing, or ten .015 u bumps at .30 u spacing over [0,3) u. '
                          'The Human can regard either profile at either velocity. No gear-to-profile law is appointed.</p></section>'+final_sections)
        links = '<a href="atlas.pdf">Landscape PDF</a> · <a href="#options">OAG alternatives</a> · <a href="#joints">Joint matrix</a> · <a href="table.md">Table affordmentings</a> · <a href="plates.json">Plate/source index</a>'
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
    if not args.priority:
        native_corners = json.loads((HERE/"corners.json").read_text())
        painters.append((corner_plate,(native_corners,)))
        for name in ("projectioning_manifold", "card_relationings", "bearingings", "at_rest_restep"):
            path = ARCH+name+".ex"
            assert blob(CORNER_APP,path) == blob(APP,path),path
        checks["corner_source"] = {"application_replayed":APP,"advancing_application_compared":CORNER_APP,
                                   "native_corner_event":None,"commission":CORNERS}
        road = load("4e5d3bed482daf0403416992ff9bc672f64ec045", HALL+"/bill-xx-seventh-road/verification.json")
        woven = load(ASM,"docs/architecture/inspectioning/machine-atlas/continuity.json")
        blob(CORNER_APP,ARCH+"at_rest_harbor.ex")
        blob(THROUGHBY,"docs/correspondencing/conjoint-wall-throughby-straight-issuing-road-refashioning-addendum-2026-12-16.md")
        painters.append((wall_throughby,(living,road,woven)))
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



# One reconciliation per original row, with its current discriminator. The
# original proposal and signed stock constraints are also retained verbatim.
REVIEWS = """
I J01|Conditional / YELLOW|The folding comparison still precedes occupation.|Survey the signed folded crease, loaded threshold and actual /000 entrance.|historic
I J02|Native reference / YELLOW|The ordered early RAIL admits a reference Return within its registered stop.|Measure the actual swept section and receiver under declared load at /013.|historic
I J03|Adverse / YELLOW|The .115497606 RAIL discrepancy and separate Table detent survive.|Recover the exact end tangent/rim pair in one authored occasion before testing support.|road
I J04|Detached positive and adverse / YELLOW|The two .070 comparisons admit the detached ring and the .040 or reverse comparison refuses.|Carry the actual stock and supports across the two signed /28 finite faces.|historic
I J05|Prepared / YELLOW|The +45° crease is source-bound. The +Z TWO receiver has a separate address.|Register the downstream face and obstruction in the same held hinge state.|historic
I J06|Independent refusal / YELLOW|The R58 trace survives, while four CR-109 B parameters remain before the receiving interval.|Supply ordered incident stock with same-turn support and B election.|bid
I J07|Adverse / YELLOW|The R58, 90544 and native Slate locality comparisons remain separately addressed.|Survey both jambs and the same-TURN Floor/Door passage, including Monitor occlusion.|historic
I J08|Native reference / YELLOW|The NINE orbit and reversed woven seam keep their own source and order.|Provide one finite native interior receiver and a supported join on that weave.|historic
II J01|Conditional / YELLOW|Inner and outer NINE keep their existing phase-specific opening conditions.|Match the signed S06–S09 crease to the actual first Standing and occupied clearance.|historic
II J02|Native reference / YELLOW|The Seat, Cushion and represented rollers stand in separate scopes. The native helical outlet still refuses.|Recover the loaded Cushion entry and common moving contacts, mount and Line.|oag
II J03|Detached positive and adverse / YELLOW|The /28 ring remains an independent reversible reference with sampled refusal.|Fit the actual carried stock and both supporting gates in the same signed frame.|historic
II J04|Adverse / YELLOW|Perch, Annex and Harbor mouth afford directed Regarding. Native material entry and optical support remain separate.|Register independent HERE, exact finite inlet boundaries and the return line.|bid
II J05|Adverse / YELLOW|The 90544 approach and R58 traces coexist with Floor Eye obstruction.|Fit an ordered sleeve from the correct Door through the selected lower route and supported Cage.|historic
II J06|Human-appointed / YELLOW|ZEROETH authorizes the Needle origin. Furnishing contact is appointed through the Wall center from TWO to FIVE by way of SEVEN.|Recover the actual posed mark, Tip patch and separate developed arc at the issuing occurrence.|needle
II J07|Native reference / YELLOW|The held Table/Seat comparison and its exact Return survive. The Human Furnishing Gate remains suspended.|Measure actual Table receiving support and its permitted sweep in the same datum.|table
II J08|Native replay / YELLOW|The retained inverse and File scope guard remain independent of a new receive event.|Use one authenticated current/preceding File and prove the finite supported re-entry.|earline
III A|Human-appointed / native reference / YELLOW|The clockwise circuit generates FOUR. Four signed local entrances share the Crossing and resolve to the same OVER ACROSS office. Grounded FOUR remains a trial.|Register each original corner and exact directed path to the current native common Bearing and inverse/Return. The mount and occupied support are separate.|corners
III B|Native origin / YELLOW|ZEROETH is authenticated. The World axle, Needle reference and Table are distinct datums.|Pair the actual Collar throat and its supports to the authorized issuing frame.|world
III C|Adverse / YELLOW|Prepared Seat/Cushion and Groundward reference coexist with the native Pan refusal.|Recover common fitted throat and support for the current ROOMING, Door and load.|historic
III D|Native custody / YELLOW|The owner-scoped File is authenticated and has its own exact revision/phase.|Carry its authenticated mark into the fitted issued-section receipt with the same PINNING.|needle
III E|Adverse / YELLOW|Prepared helical stations are available for Regarding. Terminal-to-helical address, finite entry, wheel and Line still refuse.|Register same-source terminal entry and coherent loaded moving frame before testing onward passage.|oag
III F|Native reference / YELLOW|Signed NINTH, its readable plate and the optical sources retain their own extents.|Prove source-specific directed incidence and both finite entry/exit sides under support.|world
III G|Native reference / YELLOW|Eye, Light and Camera have distinct origins and rays. Camera travels WITH Eye by Human appointment.|Recover the actual mounted carried Eye/Camera transform and test it against independent rays.|world
III H|Adverse / YELLOW|The prepared Needle/Cushion plan separation is 1.310419780 u.|Recover the placed support and permitted loaded sweep in the selected native Seat frame.|needle
III I|Conditional / YELLOW|The prepared Cloth/Collar transport supplies geometry and leaves the support open.|Measure the actual ordered Cloth edge and hinge through both signed Needle supports.|historic
III J|Native receipt / YELLOW|The retained Head, Tail and PINNING stand. No fitted same-Needle issue accompanies them.|Prove the ordered original boundaries at the appointed Wall center and preserve the full retained Tail.|needle
III K|Prospective / YELLOW|The compared Helmet and curved body remain separately furnished.|Sample the elected Seat–Cloth–Cup sweep and test closure without adding a connector.|historic
III L|Conditional / YELLOW|Hook and Cup references are source-addressed. No common loaded Line support is available.|Qualify same-occurrence anchors and a signed finite carried path.|historic
III M|Adverse / YELLOW|The finite Valve/Collar/Horn still refuses. The held ratio check is distinct from completed Tone.|Fit ordered supported stock and require an actual completed closure with its Tone election.|bid
III N|Adverse / YELLOW|The Quilling Needle and Wheel axes retain their .700 separation.|Recover the actual axial relation, both shaft ends and supported aperture before coupling.|historic
III O|Independent refusal / YELLOW|The finite Screen intersection is a zero-area line. B's four selected parameters fall before entry.|Bring B's own Table, grant and authorized signed receiving extent to a common finite test.|bid
III P|Native guarded Regarding / YELLOW|Hailing, independent acceptance and Return have their own guards.|Verify the actual material event separately from local viewing and revoked access.|earline
III Q|Native custody / YELLOW|Active Profile, scoped Filing and resource election each keep their sources.|Carry one current authorized resource to a signed occurrence with a refusal for foreign/stale scope.|earline
III R|Adverse / YELLOW|Ordered R58 and local Wind Bag geometry preserve the zero basin contact.|Recover common inlet/outlet support and pass both swept bends at the actual source.|historic
III S|Adverse / YELLOW|Intact Pan refusal and a detached aperture comparison have different support.|Fit both Lockings to the actual finite throat and repeat open/closed passage checks.|historic
III T|Human-appointed / YELLOW|The straight Furnishing issue stands THROUGHBY the Wall center, TOWARD the Purchasing Surfacing. The fitted contact is empty.|Measure the authenticated mark and .01 patch at finite entry, section and exit, and independently prove terminal purchase.|wall
III U|Conditional / YELLOW|The native Cage and Staging entrance keep their material custody and adverse Door/Screen controls.|Bind the ordered carried section through the actual 45° hinge and occupied support.|historic
III V|Native receipt / YELLOW|The complete retained Tail and marked Road each have their own source and extent.|Bind the next actual PINNING THROUGH INTERIM INTERIM to the same directed Tail and authored phase.|needle
III W|Native guard / YELLOW|Pending, elected and accepted are distinct. Premature UN-BUTTONING and reciprocal LOCK substitution refuse.|Require B's own signed election and actual authorized transition separate from A's custody.|bid
III X|Native guarded read / YELLOW|The returned Pathway evidence keeps obsolete sources and availability distinct.|Trace a same-scope move/withdrawal and independently retained receipt at its current revision.|earline
III Y|Native Hailing / YELLOW|Discovery and accepted addressed Hailing have separate provenance. The native receive remains optional.|Keep exact source and recipient; test acknowledgement and lawful Return before any proposed material step.|earline
III Z|Conditional / YELLOW|The named local inquiry and scoped resource authorization remain separate offices.|Resolve one exact authorized ROOMING and show ambiguous and expired local addresses refuse.|earline
X01|Conditional / YELLOW|Both lawful Footings remain differentiated, with the individually loaded hip unresolved.|Measure both mounted knee/ankle lines while holding the opposite hip and sacral pivot.|historic
X02|Adverse / YELLOW|Two original clamps at r=1.689511764 miss the r=1.5 Table.|Recover the actual supported finite clamp and Table receiving faces.|historic
X03|Adverse / YELLOW|The .733052389 hinge miss stays attached to its own held lip/point comparison.|Survey the fitted hinge endpoint and ordered tangent without shifting the Table.|historic
X04|Adverse / YELLOW|The Needle finite plane incidence still has the stated in-plane miss.|Recover the actual two supports and the signed appointed finite Needle section.|needle
X05|Conditional / YELLOW|Lamp/Footing addresses survive; modeled cab and OAG rail are independently sourced.|Bind the exact fixed-step crossing to the elected station and retain physical lamp and loaded Footing scope.|oag
X06|Adverse / YELLOW|The published plane and finite Valve controls still disagree in their respective scopes.|Recover common supported PITON/Valve finite throat under the actual bearing.|historic
X07|Adverse / YELLOW|Separate Cup/Collar and locking trials do not establish downstream passage.|Carry an actual bidirectional support witness across both signed FT/TF Lockings.|historic
X08|Adverse / YELLOW|The nominal projected margin and the negative terminal twist are separate controls.|Recover the loaded two-sided support envelope and sweep the same ordered section.|historic
X09|Conditional / YELLOW|R58 rise, Apron and staged signed approaches remain available.|Resolve both ends of each actual bend and prove common Door/S-E-A-M support.|historic
X10|Adverse / YELLOW|Bellows and overhead misses remain concrete adverse controls.|Survey the exact roof opening, temporal source and carried finite profile in one basis.|historic
X11|Adverse / YELLOW|Nine checked exterior faces produce no native incidence.|Pair actual finite outer support with the appointed inner RAIL terminal and Tail.|historic
X12|Native reference / YELLOW|The sampled coil and Cage intervals remain reversible references.|Measure adjacent mounted WEDGING through the actual same-source closure event.|historic
X13|Native signed difference / YELLOW|The .90 receiver and ONE extent retain their .10 difference.|Measure actual fitted leading and trailing stock before prescribing any offset.|historic
X14|Human-appointed / YELLOW|Prepared center meets and shifted control misses. Actual fitted contact remains empty.|Recover the posed authenticated Tip boundary, actual .01 patch, ordered FOUR and finite SECOND YT.|needle
X15|Native guard / YELLOW|The .2 staged amount and 0 carried remain distinct. No completed SEVENTH Tone is established.|Bind the actual completed signed event and independently elected Tone once.|bid
X16|Adverse / YELLOW|The Screen–Door miss, carried VII hit and separate Horn refusal retain their sources.|Prove one fitted ordered File passage in the same authored occurrence without replacing the contrary controls.|bid
X17|Independent refusal / YELLOW|B's own Table rim is not registered at this occurrence even where signed comparison exists.|Elect B's exact independent Table and acquire the same authorized source-bound finite depth.|bid
S01|Native reference / YELLOW|NINTH at (1.97,3.91,−1), transverse Bar and S-E-A-M are separately signed.|Recover common loaded support and read both signed ends on the same occurrence.|world
S02|Conditional / YELLOW|±.2 prepared/filed and 0 carried remain distinct from actual arrival or closure.|Bind native ordered stock to the Bar under exact phase and finite receiver authority.|road
S03|Human-appointed / YELLOW|The Wall-center reference agrees with the THROUGHBY appointment. Surfacing is the terminal TOWARD office.|Measure original issued Tip bounds and finite passage on the actual signed occurrence.|wall
S04|Conditional / YELLOW|The straight issuing reference and developed Road across discrete TURNs have distinct sources.|Recover the distinct .01 subarc on the actual elected developed source and prove its ordered endpoints.|wall
S05|Adverse / YELLOW|The filed centerline endpoint and both edge misses preserve finite refusal.|Bring actual Fold/SIDE-SIDE through authorized finite SECOND YT entry and exit, then qualify the terminal purchase.|wall
S06|Native guard / YELLOW|Both charts return missing actual closure or elected Tone. A displayed preview cannot establish the event.|Bind the completed accepted source and the elected Tone into one exact, nonduplicated receipt.|bid
""".strip()


def joint_matrix():
    links = {
        "historic": url(ASM, JOINT + "/joints.md"),
        "road": url(BILL, HALL + "/bill-xx-seventh-road/verification.json"),
        "bid": url(ASM, JOINT + "/verification.json#L100"),
        "oag": url(PEER, HALL + "/gobbs-operative-oag-workshop/README.md"),
        "earline": url(EAR, HALL + "/earline-reciprocal-addendum/README.md"),
        "needle": url(BILL, LIVING + "/verification.json"),
        "table": url(APP, ARCH + "at_rest_table_gauge.ex"),
        "world": url(OLD, CR119 + "/native.json"),
        "corners": url(CORNERS,"docs/correspondencing/conjoint-four-fours-roundabout-corner-bearinging-constructioning-2026-12-16.md"),
        "wall": url(THROUGHBY,"docs/correspondencing/conjoint-wall-throughby-straight-issuing-road-refashioning-addendum-2026-12-16.md"),
    }
    plates = {"historic":"A01-r2","road":"G08-r2","bid":"G05-r2","oag":"E07-r1",
              "earline":"G05-r2","needle":"G08-r2","table":"F07-r1","world":"A01-r2","corners":"06-r2","wall":"G08-r3"}
    rev = [line.split("|") for line in REVIEWS.splitlines()]
    old = blob(ASM, JOINT + "/joints.md").decode()
    originals = []
    for n, row in enumerate(old.splitlines(), 1):
        if row.startswith("| **"):
            cols = [s.strip() for s in row.split("|")[1:-1]]
            originals.append((n,cols))
    assert len(originals) == len(rev) == 65
    result = []
    for (n,cols),(key,state,readback,next_step,source) in zip(originals,rev):
        title = re.search(r"\*\*(.*?)\*\*",cols[0]).group(1)
        if key.startswith(("I ","II ")):
            assert title.startswith(key+" ·")
        if key.startswith("III "):
            assert title.startswith(key[-1]+" ·")
        if key.startswith("X") or key.startswith("S"):
            name = title
        else:
            name = title.split(" · ",1)[1].rstrip(".")
        result.append(dict(id=key,key=key.replace(" ","-").lower(),name=name,state=state,
                           readback=readback,next=next_step,evidence=links[source],
                           current_plate=plates[source],
                           inherited=url(ASM,JOINT+f"/joints.md#L{n}"),
                           inherited_comparison=cols[1] if len(cols)==3 else None,
                           inherited_proposal=cols[-1]))
    assert len({r["id"] for r in result}) == 65
    return result

def bump_options():
    """Dimensionless elections and separate toy geometry over a signed Road interval."""
    window = 3.0
    profiles = [
        dict(id="sparse", amplitude=.08, spacing=.75),
        dict(id="dense", amplitude=.015, spacing=.30),
    ]
    for p in profiles:
        p["count_in_left_closed_3u_interval"] = len(np.arange(0, window, p["spacing"]))
        p["frequency_hz_at_0.6_u_s"] = .6/p["spacing"]
        p["frequency_hz_at_1.2_u_s"] = 1.2/p["spacing"]
    return profiles


def thumbnails(raw):
    with Image.open(io.BytesIO(raw)) as image:
        image.thumbnail((730, 525))
        out = io.BytesIO()
        image.convert("RGB").save(out, format="JPEG", quality=78, optimize=True)
        return "data:image/jpeg;base64," + b64encode(out.getvalue()).decode("ascii")


def old_catalog():
    return load(OLD, CR119 + "/plate-index.json")


def pdf_contents(path, inherited, options, matrix):
    from reportlab.pdfbase import pdfmetrics
    from reportlab.pdfbase.ttfonts import TTFont
    font_root = Path(matplotlib.get_data_path()) / "fonts/ttf"
    pdfmetrics.registerFont(TTFont("AtlasRegular", str(font_root/"DejaVuSans.ttf")))
    pdfmetrics.registerFont(TTFont("AtlasBold", str(font_root/"DejaVuSans-Bold.ttf")))
    w, h = landscape(A4)
    p = Canvas(str(path), pagesize=(w,h), invariant=1, pageCompression=1)
    p.setTitle("Machine Atlas · Working Fitmenting")
    p.setAuthor("Bill Green the Twentieth")
    targets = []

    def text(x,y,value,size=9,bold=False,color=INK):
        p.setFont("AtlasBold" if bold else "AtlasRegular",size)
        p.setFillColor(color)
        p.drawString(x,y,value)

    def page(label,title,subtitle):
        p.setFillColor(PAPER)
        p.rect(0,0,w,h,fill=1,stroke=0)
        text(48,h-46,label,10,True,TEAL)
        text(48,h-84,title,25,True)
        text(48,h-106,subtitle,10,color=SILVER)
        p.setStrokeColor("#c5d9d9")
        p.line(48,43,w-48,43)
        text(48,27,"BILL GREEN THE TWENTIETH   /   WORKING FITMENTING   /   AT REST YELLOW",8,True,TEAL)

    def link(x,y,id,title,num):
        shown = f"{id}   {title}"
        while pdfmetrics.stringWidth(shown,"AtlasRegular",10)>315:
            shown = shown[:-2].rstrip("…") + "…"
        text(x,y,shown,10)
        targets.append((p.getPageNumber()-1, [x,h-y-13,x+343,h-y+4],num))

    old_start = 3+len(META)
    appendix_start = old_start+len(inherited)
    families = list(dict.fromkeys(row["family"] for row in inherited))
    page("WORKING MACHINE ATLAS","Fitmenting and Human Regarding",
         f"December 16, 2026  ·  48 inherited plates  ·  {len(META)} current signed plates  ·  65 joint dispositions")
    y = h-148
    text(48,y,"Current plates",11,True,TEAL)
    for index,m in enumerate(META):
        y-=26
        link(48,y,m["id"],m["title"],3+index)
    y-=52
    text(48,y,"Appendices",11,True,TEAL)
    for idx,title in enumerate(["OAG surface alternatives","RE-Surfacing Table controls","Joint dispositions (65)"]):
        y-=23
        link(48,y,["E07","F07","J"][idx],title,appendix_start+idx)
    y=h-148
    text(443,y,"Inherited CR-119 families",11,True,TEAL)
    for family in families:
        entries = [(i,m) for i,m in enumerate(inherited) if m["family"]==family]
        y-=26
        link(443,y,entries[0][1]["id"],family,old_start+entries[0][0])
    text(443,y-49,"The next two pages index every archived plate.",9,color=SILVER)
    text(48,75,"Held application b8d8c72d  ·  CR-119 archive b7e6923a  ·  Human election 4931c6ae",9,color=SILVER)
    p.showPage()
    for group in range(2):
        part = inherited[group*24:(group+1)*24]
        page("INHERITED PLATE INDEX",f"The CR-119 lineage · {group+1} of 2",
             "These plates retain their original frame, evidence, exact source, and verification scope.")
        for idx,m in enumerate(part):
            x = 48 if idx<12 else 443
            y = h-150-29*(idx%12)
            link(x,y,m["id"],m["title"],old_start+group*24+idx)
        p.showPage()

    page("E07-r1  /  DETACHED ALTERNATIVES","Bump size and spacing can vary independently",
         "Toy profiles on the same signed 3 u interval. Existing course, Gauge, station and contact measurements remain separate.")
    start, span = 73, 620
    for i,mode in enumerate(options):
        y=382-112*i
        text(start,y+43,f'{mode["id"].title()}  ·  {mode["amplitude"]:.3f} u amplitude  ·  {mode["spacing"]:.2f} u spacing',12,True,TEAL)
        p.setStrokeColor(SILVER)
        p.line(start,y,start+span,y)
        for edge in np.arange(0,3,mode["spacing"]):
            x=start+edge/3*span
            p.setFillColor(TEAL)
            p.rect(x,y,4,mode["amplitude"]*330,fill=1,stroke=0)
        text(start,y-20,f'{mode["count_in_left_closed_3u_interval"]} bumps in [0,3) u. At .6 u/s: '
             f'{mode["frequency_hz_at_0.6_u_s"]:.2f} Hz; at 1.2 u/s: '
             f'{mode["frequency_hz_at_1.2_u_s"]:.2f} Hz.',10)
    for line_idx,row in enumerate([
        "Keep gear selection, velocity, amplitude, spacing and event/stop separate. A higher or lower gear can refer to either profile.",
        "The example frequency is |velocity| / spacing for a constant speed on one uniform interval; profile and gear are independent inputs.",
        "Replay the same signed address and phase for reverse comparison. Release/coast, brake, BANK attachment and actual stop remain separate.",
        "No native gear/bump relation is appointed. The two alternative profiles are illustrative parameters for Human Regarding.",
    ]):
        text(48,166-18*line_idx,row,9)
    p.showPage()

    page("F07-r1  /  ORDINARY TABLE","RE-Surfacing Table affordmentings",
         "The Human Furnishing Gate remains suspended. Existing views, preparation, refusal and Return retain their usual guards.")
    sections = [
        ("TWO · Projectioning Cross","Regard the registered plane and finite opening. The originating signed material LOCK has a separate authority."),
        ("THREE and FOUR · Table and Gauge","Read the fixed datum, finite comparison and signed HALF. Elect and Return in the current Holding."),
        ("FIFTH and SIXTH · purchase and standing","Regard the signed purchase and held counterpart. The fitted mount and independent B Table need their own record."),
        ("SEVENTH · staging and SIDE-SIDE","Read the signed Bar state. A prepared .2 and carried 0 do not furnish closure. Require actual event and elected Tone."),
        ("NINTH · Regarding and Filing","Read the exact origin and retain the current authorized File. A/B copies and oppositely owned elections remain distinct."),
        ("Originating material RE-STEP","The native path checks Cross LOCK, deliberate directed sweep and release. A wrong or stale scope refuses."),
    ]
    y=h-151
    for title,copy in sections:
        text(48,y,title,11,True,TEAL)
        y-=17
        for row in textwrap.wrap(copy,width=129):
            text(48,y,row,9.5)
            y-=14
        y-=24
    p.showPage()
    groups = [matrix[i:i+7] for i in range(0,65,7)]
    for idx,rows in enumerate(groups):
        page("ASSEMBLY REGISTER",f"Joint dispositions · {idx+1} of {len(groups)}",
             "A reference, observed refusal or guarded Regarding keeps its own disposition beside the held physical joint.")
        y=h-140
        for r in rows:
            text(48,y,r["id"]+" · "+r["name"],9.5,True)
            text(635,y,r["state"],8,color=AMBER)
            y-=13
            for line in textwrap.wrap(r["readback"]+"  Next: "+r["next"],width=148):
                text(48,y,line,8.5)
                y-=12
            y-=13
        assert y>48
        p.showPage()
    p.save()
    return targets,old_start,appendix_start,len(groups)


def finish(out,temp,checks):
    inherited=old_catalog()
    assert len(inherited)==48
    lineage = []
    for i,m in enumerate(inherited):
        p=m["id"]
        children=[x["id"] for x in META if x["parent"]==p]
        lineage.append(dict(
            id=p,title=m["title"],family=m["family"],frame=m["pose"],revision="CR-119",
            original_sha=OLD,executable=OLD_APP,evidence=m["finding"],original_yellow=m["yellow"],
            source=m["source"],source_index=url(OLD,CR119+"/plate-index.json"),
            disposition="Retained and supplemented" if children else "Retained at inherited scope",
            supplementary=children,original_pdf_page=i+2,
            svg=url(OLD,CR119+f"/plates/{p}.svg"),png=url(OLD,CR119+f"/plates/{p}.png")))
    put_json(out/"plates.json",dict(current=META,inherited=lineage))
    matrix=joint_matrix()
    put_json(out/"joints.json",matrix)
    options=bump_options()
    targets,old_start,appendix_start,joint_pages=pdf_contents(temp/"guide.pdf",inherited,options,matrix)
    guide=fitz.open(temp/"guide.pdf")
    doc=fitz.open()
    doc.insert_pdf(guide,from_page=0,to_page=2)
    for m in META:
        with fitz.open(temp/(m["id"]+".pdf")) as page:
            doc.insert_pdf(page)
    with fitz.open(stream=blob(OLD,CR119+"/atlas.pdf"),filetype="pdf") as archive:
        assert len(archive)==49
        for index,m in enumerate(inherited,1):
            assert m["id"] in archive[index].get_text()
        doc.insert_pdf(archive,from_page=1,to_page=48)
    doc.insert_pdf(guide,from_page=3,to_page=len(guide)-1)
    contents=[[1,"Contents",1], [1,"Current signed priority and overview plates",4]]
    contents += [[2,m["id"]+" · "+m["title"],4+i] for i,m in enumerate(META)]
    contents += [[1,"Inherited CR-119 plates",old_start+1]]
    last = None
    for i,m in enumerate(inherited):
        if m["family"]!=last:
            contents.append([2,m["family"],old_start+i+1])
            last=m["family"]
        contents.append([3,m["id"]+" · "+m["title"],old_start+i+1])
    contents += [[1,"Appendices",appendix_start+1],[2,"OAG alternatives",appendix_start+1],
                 [2,"Table affordmentings",appendix_start+2],[2,"65 joint dispositions",appendix_start+3]]
    contents += [[3,f"Joint matrix {index+1}",appendix_start+3+index] for index in range(joint_pages)]
    doc.set_toc(contents)
    for page,rect,destination in targets:
        doc[page].insert_link(dict(kind=fitz.LINK_GOTO,**{"from":fitz.Rect(rect)},page=destination))
    doc.set_metadata(dict(title="Machine Atlas · Working Fitmenting",author="Bill Green the Twentieth",
                          subject="Signed priority sections, inherited plates and 65 fitmenting dispositions"))
    path=out/"atlas.pdf"
    doc.save(path, deflate=True,garbage=4,no_new_id=True)
    doc.close()
    guide.close()
    with fitz.open(path) as verified:
        assert all(page.rect.width>page.rect.height for page in verified)
        assert len(verified.get_toc())==len(contents)
        assert len(verified[0].get_links())==len([x for x in targets if x[0]==0])
        assert len(verified[1].get_links())==len(verified[2].get_links())==24
        assert len(verified)==appendix_start+2+joint_pages
        checks["compiled"]={"landscape_pages":len(verified),"outline_entries":len(contents),
                            "printed_index_links":len(targets),"inherited":48,"current":len(META),"joint_dispositions":65}
    checks["detached_oag_options"]=options


if __name__ == "__main__":
    main()
