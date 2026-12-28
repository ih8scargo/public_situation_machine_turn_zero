"""Build the printable Station 25 atlas from captured native and curated public records."""
import argparse
import csv
from collections import Counter
from html import escape
from itertools import product
import json
import math
from pathlib import Path
import textwrap

ROOT = Path(__file__).resolve().parent
OLD = ROOT.parent
REPO = ROOT.parents[5]
WORDS = "ZERO ONE TWO THREE FOUR FIVE SIX SEVEN EIGHT NINE".split()
INK, TEAL, AMBER, RED, SOFT = "#16333c", "#126766", "#8c4b12", "#943552", "#48626b"
COLORS = {"filed": TEAL, "trial": AMBER, "held": RED, "stock": SOFT}


def read(path):
    return json.loads(path.read_text(encoding="utf-8"))


N = read(ROOT / "native.json")
S = read(ROOT / "sources.json")
TABLE = read(REPO / "docs/architecture/inspectioning/one-working-machine/fountain-geometry-sources.json")
ATLAS = read(OLD / "measurements.json")
PIXELS = read(OLD / "gallery-bearings-evidence.json")
SHEETS = {sheet["id"]: sheet for sheet in S["sheets"]}
ROWS = {row["id"]: row for row in S["rows"]}
SOURCE = "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/" + N["executable"] + "/"


def point(p, chart):
    x, y, z = p
    return p if chart == "A" else [x + 3, z + 5.02, .4 - y]


def distance(a, b):
    return math.dist(a, b)


def add(a, b):
    return [x + y for x, y in zip(a, b)]


def display(value):
    if value is None:
        return "NIL"
    if value is False:
        return "false"
    if value is True:
        return "true"
    if isinstance(value, float):
        return f"{value:.12g}"
    if isinstance(value, (dict, list)):
        return json.dumps(value, ensure_ascii=False, separators=(", ", ": "))
    return str(value)


def text(x, y, value, size=14, color=INK, weight=400, anchor="start"):
    return f'<text x="{x:.2f}" y="{y:.2f}" fill="{color}" font-size="{size}" font-weight="{weight}" text-anchor="{anchor}">{escape(str(value))}</text>'


def rect(x, y, w, h, fill, stroke="#ccdbd7", rx=5):
    return f'<rect x="{x:.2f}" y="{y:.2f}" width="{w:.2f}" height="{h:.2f}" rx="{rx}" fill="{fill}" stroke="{stroke}"/>'


def svg_body(title, desc, content):
    return (
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1120 620" role="img" '
        'aria-labelledby="name scope" font-family="system-ui, sans-serif">'
        f'<title id="name">{escape(title)}</title><desc id="scope">{escape(desc)}</desc>'
        '<defs><marker id="arrow" markerWidth="6" markerHeight="6" refX="5" refY="3" orient="auto">'
        '<path d="M0 0L6 3L0 6z" fill="context-stroke"/></marker></defs>'
        + rect(0, 0, 1120, 620, "#f8f4e9", "#f8f4e9", 0)
        + text(28, 35, "CR-292  /  STATION 25  /  AT REST YELLOW", 13, TEAL, 700)
        + text(28, 70, title, 26, INK, 700)
        + content
        + text(28, 600, "Solid  filed reference   ·   Dashed  prepared comparison   ·   Dotted  held relation", 13)
        + text(1090, 600, N["executable"][:8] + "  /  native units EX-TENT", 13, SOFT, anchor="end")
        + "</svg>\n"
    )


def trace(label, coords, style="filed"):
    return label, coords, style


def edges(bounds):
    corners = list(product(*zip(*bounds)))
    return [[a, b] for i, a in enumerate(corners) for b in corners[i+1:]
            if sum(x != y for x, y in zip(a, b)) == 1]


def loop(coords):
    return coords + coords[:1]


def circle(center, radius, size=40):
    x, y, z = center
    return [[x + radius * math.cos(i * math.tau / size), y,
             z + radius * math.sin(i * math.tau / size)] for i in range(size + 1)]


def perimeter(origin, basis, sizes):
    u, v, _ = basis
    return [[origin[i] + a * u[i] * sizes[0] + b * v[i] * sizes[1] for i in range(3)]
            for a, b in [(-.5,-.5),(.5,-.5),(.5,.5),(-.5,.5),(-.5,-.5)]]


def plan_data():
    a = N["charts"]["A"]
    body = N["dry_body"]
    stock = N["world"]["stock"]
    u13 = a["caging"]["u13"]["native"]
    monitor = N["monitor"]["faces"]["A"]
    cross = a["optical"]["toward"]
    floor = a["squares"]["squares"][0]["corners"]
    table = TABLE["table"]
    cob = add(table["center"], [0, 1, 0])
    joined = {row["id"]: row["points"] for row in N["joins"]}
    coil = [a["caging"]["u13"]["prepared_next"]["point"]]
    coil.extend(ATLAS["coil_points"])
    fifth = a["five"]
    glass = stock["cb:glass"]["bounds"]
    near = [[glass[x][0], glass[y][1], glass[0][2]] for x, y in [(0,0),(1,0),(1,1),(0,1)]]
    far = [[glass[x][0], glass[y][1], glass[1][2]] for x, y in [(0,0),(1,0),(1,1),(0,1)]]
    far_hit = next(item["aimed"]["point"] for item in a["optical"]["faces"] if item["name"] == "Far Glass")
    fold = a["fold"][2]
    ledge = N["prepared_monitor"]["extent"] / 2
    cube = [[monitor["origin"][0] + x, monitor["origin"][1] + y, -1 + z]
            for x, y, z in [(-ledge,-ledge,-ledge),(ledge,ledge,ledge)]]
    bar = [body["eye"], add(body["eye"], [0,0,1.30])]
    i16 = next(letter for letter in N["letters"] if letter["index"] == 16)
    gallery = ATLAS["gallery"]
    return {
        "A": ([trace("world bounds", e, "stock") for e in edges(N["world"]["eight"])]
              + [trace(key, e, "stock") for key, value in stock.items() for e in edges(value["bounds"])]
              + [trace("Seat → Eye", [body["seat"],body["eye"]]), trace("Table → COB", [table["center"],cob]),
                 trace("signed Gallery", gallery[0]["face"], "trial"), trace("U13", [u13], "held")]),
        "B": [trace("Groundward Square", loop(floor)), trace("Ground → Seat ONE", [body["groundward"],body["seat"]]),
              trace("World ZERO", [a["tenth"]["zero"]]), trace("QUIET alcove fitting", [body["groundward"]], "held")],
        "C": [trace("Traversaling Seat → Eye", [body["seat"],body["eye"]]), trace("Sacral", [body["sacral"]]),
              trace("Table structural → COB UP ONE", [table["center"],cob]),
              trace("COB through length", a["tenth"]["through"], "trial"), trace("Table finished", [table["surface"]])],
        "D": [trace("Independent EYE BAR", bar), trace("Eye → Cross", [body["eye"],cross]),
              trace("Stanchion post", joined["post-roof"]), trace("Fixed light", [ATLAS["world"]["light"]], "trial"),
              trace("Transverse same-axis mounting", [body["sacral"]], "held")],
        "E": ([trace("Glass near", loop(near)), trace("Glass far", loop(far)),
               trace("Monitor near",perimeter(monitor["origin"],monitor["basis"],N["monitor"]["dimensions"])),
               trace("Eye → Cross", [body["eye"],cross]), trace("Far Glass", [far_hit]),
               trace("Slate", [a["optical"]["faces"][-1]["center"]], "trial")]
              + [trace("Prepared .04 CUBICAL", e, "trial") for e in edges(cube)]),
        "F": [trace("Filed 4×4", loop(fold["before"])), trace("Fold +.438527193°",loop(fold["after"]),"trial"),
              trace("Fold −.438527193°",loop(a["fold"][0]["after"]),"trial"),
              trace("Diagonal B", fold["diagonal_b"]), trace("Held framed center",[fold["center"]]),
              trace("Tip trials",fold["pinch"]["ordered"],"trial"),
              trace("Door ONE center", [N["doors"][0]["first"]],"trial")],
        "G": [trace("Valve archived", a["collar"]["lineReturn"]["pretending"]["points"], "trial"),
              trace("Valve ordered face",loop(a["collar"]["valveSection"])),
              trace("Collar face",loop(a["collar"]["collarSection"]),"trial"),
              trace("Four Cloth points",loop(N["cloth"]["purchases"])),
              trace("Transported Cloth",loop(N["cloth"]["transported"]),"trial"),
              trace("REAL Line origin", [a["collar"]["archivedExit"]],"held")],
        "H": [trace("Native SIX", a["six"]["ordered_path"]), trace("24→28 native stations",[v["native"] for v in a["framing"]["rows"]],"trial"),
              trace("Detent reference",fold["diagonal_b"]), trace("Seat engagement", [body["seat"]],"held")],
        "I": [trace("Table → COB UP ONE", [table["center"],cob]), trace("U13 comparison",[u13],"held"),
              trace("Needle/through reference", a["tenth"]["through"],"trial"), trace("NINTH Regard",N["ninth_join"]["down_for_regarding"],"trial"),
              trace(i16["id"]+" local Cage frame", [e["origin"] for e in i16["endpoints"]],"trial")],
        "J": [trace("Public voice path",a["voice"]), trace("Archived prepared coil",coil[1:],"trial"),
              trace("Cage U13",[u13],"held"),
              trace("Separate civic Cage endpoints",[l["endpoints"][0]["origin"] for l in N["letters"]],"trial")],
        "K": [trace("Public coil/Road comparison",coil[1:],"trial"),trace("Retained source U13",[u13]),
              trace("Cage leading/trailing Toes",list(i16["toes"].values()),"trial")],
        "L": [trace("Finished Table rim",table["outline"]),trace("Bore .32",circle(table["surface"],table["boreRadius"])),
              trace("Little receiving Square",table["receiver"]["path"],"trial"),
              trace("Monitor center → little Square",[monitor["origin"],table["receiver"]["anchor"]],"trial"),
              trace("Cubical → Table UP BY",joined["cubical-table"]),trace("SIX/PITON mounting",[table["receiver"]["anchor"]],"held")],
        "M": [trace(row["id"],loop(row["points"]),"filed" if row["id"]=="ROOMING/01" else "trial") for row in N["doors"]]
             + [trace("Four native Squares",loop(f["corners"]),"stock") for f in a["squares"]["squares"]],
        "N": [trace(WORDS[c["ordinal"]], c["faces"]["A"]["path"]) for c in N["cards"]],
        "O": [trace("NINTH approach",N["ninth_join"]["joining"]),
              trace("Independent downward NINTH", N["ninth_join"]["down_for_regarding"],"trial"),
              trace("TENTH through",a["tenth"]["through"]), trace("TENTH ZERO",[a["tenth"]["zero"]]),
              trace("TENTH voice",a["voice"],"trial"),trace("TENTH receive",[a["tenth"]["through"][-1]],"held")],
    }


def projection_panel(data, chart, view, x, y):
    horizontal, vertical = ((0, 2) if chart == "A" else (0, 1)) if view == "plan" else ((0, 1) if chart == "A" else (0, 2))
    sign_y = -1 if chart == "B" and view == "elevation" else 1
    items = [(label, [point(p, chart) for p in ps], style) for label, ps, style in data if ps]
    all_points = [p for _, ps, _ in items for p in ps]
    sx = [p[horizontal] for p in all_points]
    sy = [sign_y * p[vertical] for p in all_points]
    scale = min(475 / max(max(sx) - min(sx), .15), 124 / max(max(sy) - min(sy), .15), 180)
    mid_x = (min(sx) + max(sx))/2
    mid_y = (min(sy) + max(sy))/2
    project = lambda p: (x + 260 + (p[horizontal] - mid_x) * scale,
                         y + 101 - (sign_y * p[vertical] - mid_y) * scale)
    axes = "XYZ"[horizontal] + " / " + ("−" if sign_y == -1 else "+") + "XYZ"[vertical]
    parts = [rect(x, y, 522, 186, "#fffefa"), text(x + 12, y + 24, f"{chart}  /  {view}  ·  {axes}", 14, TEAL, 650)]
    labeled = [label for label, _, style in items if style != "stock"]
    for label, ps, style in items:
        coords = [project(p) for p in ps]
        color = COLORS[style]
        if len(coords) > 1:
            dash = {"trial":' stroke-dasharray="6 4"', "held":' stroke-dasharray="2 4"'}.get(style,"")
            coords_value = " ".join(f"{a:.3f},{b:.3f}" for a,b in coords)
            parts.append(f'<polyline points="{coords_value}" fill="none" stroke="{color}" stroke-width="{1.3 if style=="stock" else 2}"{dash}><title>{escape(label)}</title></polyline>')
        if style != "stock" and (len(coords) == 1 or labeled.index(label) < 9):
            px, py = coords[-1]
            parts.append(f'<circle cx="{px:.3f}" cy="{py:.3f}" r="3" fill="{color}"><title>{escape(label)}</title></circle>')
            if labeled.index(label) < 9:
                parts.append(text(px+4, py-4, labeled.index(label)+1, 10, color, 650))
    units = min(1, 88/scale)
    yy = y + 168
    parts.append(f'<path d="M{x+16} {yy}h{units*scale:.3f}" stroke="{INK}" stroke-width="2"/>')
    parts.append(text(x+23+units*scale, yy+4, f"{units:.3g} EX-TENT", 11, SOFT))
    return "".join(parts)


def short_label(s, length=52):
    return s if len(s) < length else s[:length-1] + "…"


def geometric_plate(sheet, data):
    body = text(28, 98, sheet["sub"], 14, SOFT)
    for i, (chart,view) in enumerate([("A","plan"),("B","plan"),("A","elevation"),("B","elevation")]):
        body += projection_panel(data,chart,view,28+(i%2)*542,113+(i//2)*196)
    for i, label in enumerate(dict.fromkeys(label for label, _, style in data if style!="stock")):
        if i == 9:
            break
        body += text(31+(i%3)*363, 514 + (i//3)*18,f"{i+1}. {short_label(label)}",12,SOFT)
    body += f'<a href="../index.html#sheet-{sheet["id"]}">' + text(1089,568,"Open sheet notes and source rows",13,TEAL,650,anchor="end") + "</a>"
    return svg_body(sheet["title"], sheet["summary"], body)


def state_plate(sheet):
    if sheet["id"] == "P":
        boxes = [
            ("TURN ZERO","current originating Holding and source"),
            ("APPROACH","specific proposal and separate preview"),
            ("TURN ONE","requires authorized first successor receipt"),
            ("TURN TWO","requires retained predecessor and new authority"),
            ("Exact Return","restore the entering view and source"),
            ("Withhold","retain existing Standing where support is absent"),
        ]
    elif sheet["id"] == "Q":
        boxes = [(item[0], item[1]) for item in S["screens"]]
        boxes += [("Signed COB out-read","same eligible source and prospective amount"),
                  ("Exact Return","read back entering NINTH view")]
    else:
        boxes = [(e["id"] + "  " + e["action"], e["phase"]) for e in S["events"]]
    body = text(28,98,sheet["sub"] + " · sequence diagram",14,SOFT)
    for i, (title,detail) in enumerate(boxes):
        col,row = i%3,i//3
        x,y=28+col*363,130+row*106
        body += rect(x,y,340,83,"#fffefa")
        body += text(x+13,y+25,short_label(title,38),14,TEAL,650)
        for n,line in enumerate(textwrap.wrap(detail,43)[:2]):
            body += text(x+13,y+47+n*15,line,12)
    body += f'<a href="../index.html#sheet-{sheet["id"]}">' + text(1089,568,"Open exact triggers, guards, receipts and Returns",13,TEAL,650,anchor="end") + "</a>"
    return svg_body(sheet["title"],sheet["summary"],body)


def card_plate(card):
    i = card["ordinal"]
    office = S["cards"][i]
    body = text(28,98,office["office"],14,SOFT)
    for j, (chart, face) in enumerate(card["faces"].items()):
        left = 28 + 542*j
        original = face["path"]
        source_path = original if chart == "A" else [[p[0]-3,.4-p[2],p[1]-5.02] for p in original]
        body += projection_panel([trace("FROM → TOWARD",source_path)],chart,"plan",left,113)
        body += projection_panel([trace("FROM → TOWARD",source_path)],chart,"elevation",left,309)
        body += text(left+15,519,f"{chart} · {face['native']['title']} · Rail {face['interval'][0]:.1f}→{face['interval'][1]:.1f}",13,TEAL,650)
    body += f'<a href="../index.html#card-{i}">' + text(1089,563,"Open Card frame, exact bounds, guard and both face IDs",13,TEAL,650,anchor="end") + "</a>"
    return svg_body(WORDS[i]+" · "+office["title"],office["guard"],body)


def cell_and_relation_records():
    relations = {}
    square = N["charts"]["A"]["squares"]
    assert len(square["squares"]) == 4 and len(square["relations"]) == 16
    tags = {shape["id"]: i for i,shape in enumerate(square["squares"],1)}
    rkey = lambda relation: f"SQ-{tags[relation['from']]}-{tags[relation['toward']]}"
    for chart in ("A","B"):
        for relation in N["charts"][chart]["squares"]["relations"]:
            key = rkey(relation)
            inverse = rkey(relation["inverse"])
            existing = relations.setdefault(key, {
                "id":key, "from":relation["from"], "toward":relation["toward"], "inverse":inverse,
                "identity":relation["from"] == relation["toward"],"charts":{},
                "registered":True, "raw_mount":None,
                "source": SOURCE+"lib/public_situation_machine_turn_zero/architecture/card_relationings.ex#L27-L90"})
            existing["charts"][chart] = relation["corners"]

    assert sum(r["identity"] for r in relations.values()) == 4
    extent_residual = 0
    mapping_residual = 0
    inverse_residual = 0
    for relation in relations.values():
        reciprocal = relations[relation["inverse"]]
        assert reciprocal["inverse"] == relation["id"]
        for chart, rows in relation["charts"].items():
            assert len(rows) == 4
            for row, reverse in zip(rows, reciprocal["charts"][chart], strict=True):
                assert row["from"] == reverse["toward"] and row["toward"] == reverse["from"]
                extent_residual = max(extent_residual, abs(row["extent"] - reverse["extent"]))
                inverse_residual = max(inverse_residual,row["inverse_residual"])
        for a,b in zip(relation["charts"]["A"],relation["charts"]["B"],strict=True):
            mapping_residual = max(mapping_residual,*(distance(point(a[k],"B"),b[k]) for k in ("from","toward","returned")))
    assert max(extent_residual,mapping_residual,inverse_residual) < 1e-10

    cells = []
    for card in N["cards"]:
        i = card["ordinal"]
        for chart,face in card["faces"].items():
            assert all(abs(n - i*.6 - j*.6) < 1e-10 for j,n in enumerate(face["interval"]))
            assert abs(face["total"] - 6) < 1e-10 and face["cob_course"] is None
            for relation in relations.values():
                cells.append({
                    "id":f"C{i}-{chart}-{relation['id']}",
                    "card":i,"face":face["card"],"chart":chart,"relationing":relation["id"],
                    "inverse":relation["inverse"],"geometry_registered":True,
                    "applicability":"prepared read-only lattice",
                    "ordinary_cell_occurrence":None,
                    "ordinary_coverage":"native binding cross-checked with Station 28; individual occurrence unassessed",
                    "corroborating_response": S["companion"]["atlas"],
                    "material_applicability":"inapplicable to read-only candidate audit",
                    "material_acquisition":None,
                    "note":"Combination indexes two independent native readers. The lattice does not prove a UI command exists for this combination.",
                })
    assert len({c["id"] for c in cells}) == len(cells) == 320
    return list(relations.values()),cells,{"chart_mapping_max":mapping_residual,"return_max":inverse_residual,"reverse_extent_max":extent_residual}


def numerical_controls():
    def canvas(p):
        u,v,depth = p
        return [304+37*u+14*v,174-27*v-140*depth]

    def diff(a, b):
        return [x-y for x,y in zip(a,b)]

    raw = PIXELS["native"]["head_tail"]
    samples = {}
    for chart, record in raw.items():
        origin=canvas([2,2,0])
        tail=canvas(record["tail"])
        a=distance(origin,tail)
        p=[distance(tail,canvas(s["head"])) for s in record["steps"]]
        assert abs(a-1.232135)<1e-6 and abs(p[0]-1.324398)<1e-6
        samples[chart]={"O_to_P":a,"P_to_Q_zero_half_one":p,"narrow_scale":.554,"PQ_at_narrow_scale":[x*.554 for x in p]}
    cross=N["charts"]["A"]["optical"]["toward"]
    eye=N["charts"]["A"]["optical"]["from"]
    table=TABLE["table"]["surface"]
    platform=TABLE["table"]["receiver"]["anchor"]
    the_ray=diff(cross,eye)
    return_ray=diff(table,cross)
    angle=math.degrees(math.acos(sum(a*b for a,b in zip(the_ray,return_ray))/(math.hypot(*the_ray)*math.hypot(*return_ray))))
    far_A=next(x for x in N["charts"]["A"]["optical"]["faces"] if x["name"]=="Far Glass")
    far_B=next(x for x in N["charts"]["B"]["optical"]["faces"] if x["name"]=="Far Glass")
    cross_return_at_far=[cross[0]+.025*return_ray[0],cross[1]+.025*return_ray[1],-1.025]
    glass_delta=diff(cross_return_at_far,far_A["aimed"]["point"])
    gap=far_A["offset"][1]
    assert abs(gap+.009625)<1e-12 and abs(far_B["offset"][2]-.009625)<1e-12
    return {
        "rail":[round(i*.6,1) for i in range(11)],
        "pixel":{"by_chart":samples,"signed_pose_source":"../gallery-bearings-evidence.json#/native/head_tail",
            "layout":["304+37u+14v","174−27v−140d"],
            "example_005_subpixel":{"along_projected_v":diff(canvas([0,.005,0]),canvas([0,0,0])),
                "independent_depth":diff(canvas([0,0,.005]),canvas([0,0,0]))},
            "scope":"A drawn distance in intrinsic canvas pixels. Lighting, clipping, DPI and thresholded actual screen perception require current witness."},
        "appointed_one":1.10*(1-1/math.sqrt(2)),
        "cube_edge":N["prepared_monitor"]["extent"],
        "cube_volume":N["prepared_monitor"]["extent"]**3,
        "far_glass_A_signed_up":gap,"far_glass_B_signed_z":far_B["offset"][2],
        "comparison_to_whole_reserve":.01-abs(gap),
        "cross_table_deflection_degrees":angle,"two_rays_far_glass_point_difference_A":glass_delta,
        "two_rays_far_glass_point_distance":math.hypot(*glass_delta),
        "cross_to_structural_table":distance(cross,TABLE["table"]["center"]),
        "cross_to_finished_table":distance(cross,table),
        "monitor_center_to_little_square":distance(N["monitor"]["faces"]["A"]["origin"],platform),
        "valve_collar_gap":N["charts"]["A"]["collar"]["planeSeparation"],
    }


def actuarial_data():
    relations,cells,residuals=cell_and_relation_records()
    old_p = PIXELS["pixels"]["A"][0]
    assert abs(old_p["fromOrigin"]-1.232135) < 1e-6
    assert abs(old_p["intrinsic"]-1.324398) < 1e-6
    rows=[]
    for row in S["rows"]:
        record = {**row,"scope":"Station 25 sampled public Relationings","phase":"AT REST / TURN ZERO unless named",
            "owner":"recorded Holder or independent author/recipient scoped in source",
            "cut":N["executable"],"units":"EX-TENT or explicit source role",
            "calculation":"public operands and constructors in linked source; plate text preserves compared scope",
            "precision":"native JSON full numbers; sheet display rounded",
            "direction":"A-first with signed reciprocal records","expected":row["result"],"observed":row["evidence"],
            "frame":"A/B signed chart or named local frame","inverse":row["return"],"predecessor":row["source"],
            "producer":row["source"],"trigger":row["guard"],"authority":S["print"],
            "inhibition":None if row["registered"] and row["standing"]=="BANKED" else row["guard"],
            "accountableStanding":"Station 25 documentary crosswalk; Station 28 sole integrated writer; appointed owner supplies any independent receipt"}
        rows.append(record)
    return {
        "revision":N["executable"],"scope":"Public geometry and selected executive source census; no universal count",
        "denominators":{
            "cards":10,"signed_faces":20,"rail_boundaries":11,"prepared_relationings_unique":16,
            "identities":4,"nonidentity_directed_relationings":12,"candidate_cells":320,
            "candidate_audit":{"applicable_read_only":320,"geometry_registered":320,"geometry_unregistered":0,
                "corroborating_card_response_cells":320,"fresh_card_specific_runtime_witnesses":0,"runtime_unassessed":320,"material_excluded":320},
            "occurrence_rows":{"identified":len(rows),"applicable":len(rows),
                "registered_source":sum(r["registered"] for r in rows),
                "unregistered_source_joins":sum(not r["registered"] for r in rows),
                "classifications":dict(Counter(r["standing"] for r in rows))},
            "executive_sample_rows":len(S["events"]),
            "native_civic_letters":len(N["letters"]),
            "same_glyph_I_civic_occurrences":sum(x["letter"]=="I" for x in N["letters"]),
            "literal_executor_inventory":{k:len(v) if isinstance(v,list) else v for k,v in N["inventory"].items() if k not in ("files","ordinaryJS")},
            "historical_occurrences_total":None,
            "ordinary_operations_total":None,
            "full_machine_unregistered_total":None},
        "overlaps":[
            "Twenty face records and 320 cells include two charts of each native signed relationship.",
            "320 prepared-geometry registrations and 320 unassessed runtime cells are different dimensions of the same cells.",
            "The sampled Relationing and executive rows can address the same producer or event; do not add their totals.",
            "Unmounted, withheld and banked evidence may coexist. The per-row standing is the principal observed disposition."],
        "unexamined":[
            "Whole-repository event-handler, stored history and persistence inventory beyond the named sample.",
            "Fresh exact 320-cell source-to-screen replay and occurrence attribution.",
            "Ordinary same-occurrence Letter I route from post-PINCH Monitor through installed Table, U13 and TENTH.",
            "Installed large Gallery display surface and separately claimed later TURN replays.",
            "Complete Constitutional Inscriptioning and generated-output CUBICAL sweep outside the audited producer/consumer pair.",
            "Physical source calibrations, loaded bearings and authorized release."],
        "measurements":{**numerical_controls(),"inverse_residuals":residuals},
        "entry_point_inventory":N["inventory"],"registered_relationings":relations,"rows":rows,"candidate_cells":cells,"executive_events":S["events"],
    }


def anchor(href,label):
    return f'<a href="{escape(href,quote=True)}">{escape(label)}</a>'


def table_html(head, rows):
    th="".join(f"<th scope=\"col\">{escape(h)}</th>" for h in head)
    data="".join("<tr>"+"".join(f"<td>{v}</td>" for v in row)+"</tr>" for row in rows)
    return f'<div class="scroll"><table><thead><tr>{th}</tr></thead><tbody>{data}</tbody></table></div>'


def row_html(row):
    fields=[("Source and origin",anchor(row["source"],"Exact public address")),("Original operands",escape(row["operands"])),
            ("Raw value",escape(display(row["rawValue"]))),("Producer / consumer",escape(row["consumer"])),
            ("Guard",escape(row["guard"])),("Visible effect",escape(row["result"])),
            ("Return",escape(row["return"])),("Witness / limit",escape(row["evidence"]) + (" · " + anchor(row["corroboration"],"Corroborating Return") if row.get("corroboration") else ""))]
    return f'<article id="rel-{row["id"]}"><h4>{escape(row["clause"])}</h4><p class="status">{escape(row["standing"])}</p><dl>'+"".join(f"<dt>{label}</dt><dd>{value}</dd>" for label,value in fields)+"</dl></article>"


def index_html(data):
    counts=data["denominators"]
    plates=[]
    for sheet in S["sheets"]:
        i=sheet["id"]
        related=[r for r in S["rows"] if r["sheet"]==i]
        file=f"plates/{i.lower()}.svg"
        plates.append(f'<section class="plate" id="sheet-{i}"><h2>{i} · {escape(sheet["title"])}</h2>'
                      f'<p>{escape(sheet["summary"])}</p><figure><img src="{file}" alt="{escape(sheet["sub"],quote=True)}" loading="lazy">'
                      f'<figcaption>{anchor(file,"Open signed SVG")} · {anchor("../index.html#"+sheet["legacy"],"Earlier Atlas evidence")} · {anchor("#top","Whole Machine")}</figcaption></figure>'
                      + "".join(row_html(row) for row in related)+"</section>")

    chart_cards=[]
    for card in N["cards"]:
        i=card["ordinal"]
        c=S["cards"][i]
        native=[]
        for chart,f in card["faces"].items():
            native.append([chart,escape(f["native"]["title"]),escape(f["card"]),escape(display(f["interval"])),
                           escape(display(f["path"][0])),escape(display(f["path"][-1])),
                           escape(", ".join(f["available_without_piece"])),escape(", ".join(f["available_with_piece"]))])
        previous=anchor(f"#card-{i-1}",WORDS[i-1]) if i else "Originating reference"
        following=anchor(f"#card-{i+1}",WORDS[i+1]) if i<9 else anchor("#sheet-O","Independent TENTH")
        chart_cards.append(f'<section class="card" id="card-{i}"><h3>{WORDS[i]} · {escape(c["title"])}</h3>'
                           f'<img src="cards/{i}.svg" alt="Both signed Card {WORDS[i]} paths, plan and elevation" loading="lazy">'
                           f'<p>{escape(c["office"])}. Adjoining boundaries {previous} and {following}. {anchor("#sheet-"+c["related"],"Source sheet")}.</p>'
                           + table_html(["Chart","Native title","Native face","Rail interval","FROM / entry","TOWARD / exit","Available without piece","With piece"],native)
                           + f'<p><strong>THROUGH</strong> The filed face path and current owner’s elected signed reading. <strong>Guard</strong> {escape(c["guard"])}. <strong>Refusal</strong> {escape(c["refusal"])}.</p>'
                           + f'<p><strong>Inverse</strong> Reverse the filed path in its own frame. Select the reciprocal native face at its own source address. Retain originating Standing. '
                           f'{anchor(SOURCE+"lib/public_situation_machine_turn_zero/architecture/card_motor.ex#L174-L210","Native producer")} · '
                           f'{anchor(SOURCE+"lib/public_situation_machine_turn_zero_web/components/card_motor_view.ex","Card consumer")} · {anchor("#top","Whole Machine")}</p></section>')

    relation_table=table_html(["Relationing","FROM","TOWARD","Inverse","Signed corner links"],[
        (escape(r["id"]),escape(r["from"]),escape(r["toward"]),escape(r["inverse"]),
         f'4 each, A and B · {anchor("actuarial.json","native signed coordinates")}')
        for r in data["registered_relationings"]])
    matrix=table_html(["Card","Chart","Candidate cells","Geometry","Ordinary occurrences"],[
        (anchor(f"#card-{c['ordinal']}",WORDS[c["ordinal"]]),chart, "16", "16 signed references",
         "Native response cross-checked; individual occurrence unassessed")
        for c in N["cards"] for chart in ("A","B")])
    evt=table_html(["Event","Phase","Trigger and guard","Effect","Return / refusal"],[
        (anchor(e["source"],e["id"]+" "+e["action"]),escape(e["phase"]),escape(e["trigger"]+" · "+e["guard"]),
         escape(e["effect"]),escape(e["return"])) for e in S["events"]])
    screens=[
        f'<article><h3>{escape(item["title"])}</h3><img src="{escape(item["image"],quote=True)}" '
        f'alt="{escape(item["title"] + " · selected MACHINE Letter I and signed Cage panel",quote=True)}" loading="lazy">'
        f'<p>{escape(item["scope"])}. {anchor(item["source"],"Corroborating executive witness")}.</p></article>'
        for item in S["screenCaptures"]
    ]
    for title,label,href,scope in S["screens"]:
        proof=f'<img src="{escape(href,quote=True)}" alt="{escape(label,quote=True)}" loading="lazy">' if href.endswith(".png") else ""
        screens.append(f"<article><h3>{escape(title)}</h3>{proof}<p>{anchor(href,label)}. {escape(scope)}</p></article>")
    blocked="".join(f"<li>{escape(x)}</li>" for x in data["unexamined"])
    inv=N["inventory"]
    event_inventory=table_html(["Literal browser/template name","Literal LiveView handler status"], [
        (escape(name),"Same lexical name" if name in inv["literalLiveEventNames"] else "No exact literal on this scope")
        for name in inv["literalTemplateEventNames"]])
    metrics=data["measurements"]
    metrics_text=table_html(["Comparison","Recovered value"],[
        ("Appointed ONE expression",escape(display(metrics["appointed_one"]))+" EX-TENT"),
        (".04 CUBICAL edge / volume",escape(display(metrics["cube_edge"]))+" EX-TENT / "+escape(display(metrics["cube_volume"]))+" EX-TENT cubed"),
        ("Eye-to-Cross far Glass A / B",escape(display(metrics["far_glass_A_signed_up"]))+" / "+escape(display(metrics["far_glass_B_signed_z"]))),
        ("Cross → finished Table",escape(display(metrics["cross_to_finished_table"]))+" EX-TENT"),
        ("Cap O→P and P→Q, A",escape(display(metrics["pixel"]["by_chart"]["A"]))),
        ("Independent .005 v and depth under archived pixel map",escape(display(metrics["pixel"]["example_005_subpixel"]))),
    ])
    note_items="".join(f"<li>{escape(title)}. {escape(description)}. {anchor(link,'Source')}</li>" for title,description,link in S["notes"])
    nav="".join(anchor("#sheet-"+x["id"],x["id"]+" · "+x["title"]) for x in S["sheets"])
    card_nav="".join(anchor(f"#card-{i}",name) for i,name in enumerate(WORDS))
    summary=counts["occurrence_rows"]
    return f"""<!doctype html>
<html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>CR-292 Machine Atlas · General Geometry</title><link rel="stylesheet" href="atlas.css">
<body id="top"><main><header><p class="eyebrow">CR-292 · Station 25 · AT REST YELLOW · TURN ZERO</p>
<h1>Machine Atlas · General Geometry</h1><p>Signed plan, elevation, native Card paths and source-accounted executive evidence.</p>
<p>{anchor("../index.html#pose-a","Earlier A0")} · {anchor("README.md","Text and verification")} · {anchor(S["print"],"Human PRINT")} · {anchor(S["seal"],"Served UPSTAGING")} · {anchor(S["companion"]["atlas"],"Station 28 Letter I Atlas")} · {anchor("actuarial.json","Machine-readable census")} · {anchor("actuarial.csv","CSV tables")}</p>
<nav aria-label="Whole Machine sections">{nav}</nav></header>
<section id="coverage"><h2>Coverage and remaining checks</h2><p>16 directed relations, including 4 identities, give 320 prepared Card/chart candidates. Each has a native frame reference and a separately corroborated Card-response cell. This Station 25 capture does not enumerate 320 individual ordinary occurrence histories. Consequential acquisition is outside this read-only lattice.</p>
<p>{summary["identified"]} sampled applicable cross-sheet rows, {summary["registered_source"]} registered reference/operation sources and {summary["unregistered_source_joins"]} identified source joins lacking registration. The complete Machine denominator remains open.</p>
<ul>{blocked}</ul>{relation_table}{matrix}
<h3>Independent executive source inventory</h3>
<p>{len(inv["literalLiveEventNames"])} distinct literal LiveView handler names in {inv["literalLiveClauses"]} clauses in the listed file. {len(inv["literalTemplateEventNames"])} distinct literal control event names in the ordinary template. {len(inv["ordinaryJS"]["rooming"])} Rooming and {len(inv["ordinaryJS"]["aperture"])} aperture JavaScript literal event emission names sampled independently. A lexical match supplies a routing candidate. Dynamic dispatch and runtime data binding require their own replay.</p>{event_inventory}</section>
<section id="numerical"><h2>Numerical controls</h2>{metrics_text}<p>{escape(metrics["pixel"]["scope"])} The whole .01 remains available. {anchor("README.md","Full operand and source notes")}.</p></section>
{"".join(plates)}
<section id="cards"><h2>Ordered Motor Cards</h2><nav aria-label="Card order">{card_nav}</nav>{"".join(chart_cards)}</section>
<section id="operation"><h2>Executive event sample</h2>{evt}</section>
<section id="screens"><h2>Human screen evidence</h2><div class="screen-grid">{"".join(screens)}</div></section>
<section id="letter-i"><h2>Letter I and source limits</h2><ul>{note_items}</ul><h3>Human language submitted for Constitutional Inscriptioning</h3><blockquote>{escape(S["quoted"])}</blockquote><p>Disposition pending adoption. The native I16/I27 source, separate optical I and civic occurrences remain addressable.</p></section>
<footer><p>{anchor("#top","Whole Machine")} · {anchor("native.json","Exact native capture")} · {anchor("sources.json","Public clause, operation and sheet assignments")}</p></footer>
</main></body></html>
"""


def outputs():
    data=actuarial_data()
    geometry=plan_data()
    files={}
    for sheet in S["sheets"]:
        id_=sheet["id"]
        art=geometric_plate(sheet,geometry[id_]) if id_ in geometry else state_plate(sheet)
        files[f"plates/{id_.lower()}.svg"]=art
    for card in N["cards"]:
        files[f"cards/{card['ordinal']}.svg"]=card_plate(card)
    files["index.html"]=index_html(data)
    files["actuarial.json"]=json.dumps(data,ensure_ascii=False,indent=2)+"\n"
    from io import StringIO
    out=StringIO()
    fields=["kind","id","sheet","clause","standing","source","relationing","chart","face","scope","operands",
            "rawValue","guard","result","return","evidence","registered","geometry_registered","ordinary_cell_occurrence",
            "ordinary_coverage","material_applicability","material_acquisition"]
    writer=csv.DictWriter(out,fields,extrasaction="ignore",lineterminator="\n")
    writer.writeheader()
    writer.writerows({**r,"kind":"source_relationing","rawValue":display(r["rawValue"])} for r in data["rows"])
    writer.writerows({**e,"kind":"executive_sample","clause":e["action"],"guard":e["guard"],"result":e["effect"]} for e in data["executive_events"])
    writer.writerows({**c,"kind":"candidate_cell","ordinary_cell_occurrence":"NIL","material_acquisition":"NIL"} for c in data["candidate_cells"])
    files["actuarial.csv"]=out.getvalue()
    return files,data["denominators"]


def main():
    parser=argparse.ArgumentParser()
    parser.add_argument("--check",action="store_true")
    args=parser.parse_args()
    files,denominators=outputs()
    for rel,value in files.items():
        path=ROOT/rel
        if args.check:
            assert path.read_text(encoding="utf-8")==value, f"Outdated {rel}"
        else:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(value,encoding="utf-8")
    print(f"{len(S['sheets'])} Platings · {len(N['cards'])} Cards · {denominators['candidate_cells']} unique cells · "
          f"{denominators['occurrence_rows']['identified']} cross-sheet rows · {len(S['events'])} executive samples")


if __name__ == "__main__":
    main()
