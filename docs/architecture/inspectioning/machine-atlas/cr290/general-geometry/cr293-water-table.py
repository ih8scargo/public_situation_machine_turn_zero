"""Reproduce the CR-293 Water Table section without fitting an unregistered mount."""
import argparse
import json
import math
import runpy
from pathlib import Path

ROOT = Path(__file__).resolve().parent
SOURCE = json.loads((ROOT / "cr293-water-table-native.json").read_text())["operands"]
GLASS = json.loads((ROOT / "cr293-eye-glass.json").read_text())
MODEL = GLASS["native"]
PREVIOUS = json.loads((ROOT / "groundward-six.json").read_text())
G = runpy.run_path(str(ROOT / "cr293-eye-glass.py"))
add, sub, scale, dot, unit, signed, vec, finite, depth_face, first_stock, at_receiver = (
    G[name] for name in ("add", "sub", "scale", "dot", "unit", "signed", "vec",
                         "finite", "depth_face", "first_stock", "at_receiver")
)
FIVE = [8, 3 + math.sqrt(2), -2 + math.sqrt(2)]
UP = [0, 1, 0]


def ray(start, direction, length, faces):
    segment = [start, add(start, scale(direction, length))]
    cuts = {name: finite(start, direction, corners) for name, corners in faces.items()}
    for cut in cuts.values():
        cut["segment_hit"] = cut.get("inside", False) and 0 < cut["depth"] <= length + 1e-9
    stock = first_stock(start, direction, length, MODEL["stock"])
    return {
        "segment": signed(segment), "inverse": signed(segment[::-1]),
        "unit_A": direction, "unit_B": vec(direction), "cuts": cuts,
        "first_finite_stock": stock[0] if stock else None,
        "signed_miss_at_five": at_receiver(start, direction, FIVE),
    }


def read_section():
    table = SOURCE["table"]["A"]
    finish = table["finished"]
    floor, _, next_floor, _ = SOURCE["framing"]["offices"]
    ground = MODEL["medium"]["groundward"]
    glass = MODEL["stock"]["cb:glass"]["bounds"]
    monitor = MODEL["stock"]["cb:monitor"]["bounds"]
    axial = SOURCE["axial"]["ray"]
    table_normal = table["normal"]
    faces = {"Glass_low_Z": depth_face(glass, glass[0][2]),
             "Glass_high_Z": depth_face(glass, glass[1][2]),
             "Monitor_near": depth_face(monitor, monitor[0][2]),
             "prepared_floor": floor["a"]["corners"]}
    planar = sub(FIVE, ground)
    h = math.hypot(planar[0], planar[2])
    azimuth = math.degrees(math.atan2(planar[0], planar[2]))
    heading = unit([planar[0], 0, planar[2]])
    bearing = unit(add(heading, UP))
    aim = unit(planar)
    # Hold the planar azimuth fixed and solve backward from FIVE to Y=0.
    required_origin = sub(FIVE, scale(bearing, FIVE[1] / bearing[1]))
    adjusted = ray(required_origin, bearing, FIVE[1] / bearing[1], faces)
    pretend = ray(ground, bearing, h / math.hypot(bearing[0], bearing[2]), faces)
    direct = ray(ground, aim, math.hypot(*planar), faces)
    pointer = {}
    for key in ("outComparison", "reciprocalComparison"):
        start, end = PREVIOUS["pointing"][key]
        axis = sub(end, start)
        pointer[key] = ray(start, unit(axis), math.hypot(*axis), faces)
    optical = {}
    for name, leg in {
        "Eye_Bar": MODEL["body"]["A"]["eyeBar"]["direction"],
        "Seat_to_Monitor": unit(sub(MODEL["monitor"]["faces"]["A"]["origin"], MODEL["medium"]["seat"])),
        "illumination": MODEL["rays"]["light"]["direction"],
    }.items():
        base = {"Eye_Bar": MODEL["body"]["A"]["eye"]["origin"],
                "Seat_to_Monitor": MODEL["medium"]["seat"],
                "illumination": MODEL["rays"]["light"]["origin"]}[name]
        optical[name] = ray(base, leg, 12, faces)
    eye, sacral = MODEL["body"]["A"]["eye"]["origin"], MODEL["medium"]["sacral"]
    mirror = {}
    for label, z in (("Glass_low_Z", glass[0][2]), ("Glass_high_Z", glass[1][2])):
        image = [sacral[0], sacral[1], 2*z - sacral[2]]
        hit = finite(eye, unit(sub(image, eye)), faces[label])
        hit["below_finite_edge"] = glass[0][1] - hit["point"]["A"][0][1]
        mirror[label] = hit
    reference_cuts = ray(axial[0], unit(sub(axial[1], axial[0])), math.dist(*axial), faces)
    envelope = SOURCE["civic_cob"]
    radius = math.dist(envelope["point"], envelope["paths"][0][0])
    assert abs(radius - .19) < 1e-12
    bottom = envelope["point"][1] - radius
    wall = SOURCE["fixed_wall"]["points"]
    assert all(abs(dot(sub(q, finish), table_normal) + 3.02) < 1e-12 for q in floor["a"]["corners"])
    assert all(abs(dot(sub(q, floor["a"]["center"]), floor["a"]["normal"])) < 1e-12 for q in (wall[0], wall[-1]))
    delta = sub(next_floor["a"]["center"], floor["a"]["center"])
    zero = {
        "owner": None, "same_Cartridge": None, "material": None, "antecedent": None,
        "authored_mount": None, "line": None, "installed_tip": None, "Hand_receiver": None,
        "common_Purchasing_Point": None, "whole_COB_minimum_ground_clearance": None,
        "transport_into_directed_Wheel": None, "eligible_squeeze": None, "consequential_turn": None,
    }
    return {
        "units": "EX-TENT and degrees in signed native charts",
        "water_table": SOURCE["table"],
        "landinging_frames": {"current": floor, "approaching": next_floor,
                             "displacement_A": delta, "displacement_B": vec(delta),
                             "inverse_A": scale(delta, -1), "inverse_B": scale(vec(delta), -1)},
        "reference_geometry": {
            "filed_finished_to_structural_signed_Y": table["structural"][1] - finish[1],
            "finished_to_prepared_floor_signed_Y": floor["a"]["center"][1] - finish[1],
            "fixed_rear_wall_lower_edge": signed([wall[0], wall[-1]]),
            "wall_supporting_plane_normal_A": SOURCE["fixed_wall"]["normal"],
            "wall_supporting_plane_normal_B": vec(SOURCE["fixed_wall"]["normal"]),
            "groundward_HERE": signed([ground]),
            "bore_axis_and_signed_trial": reference_cuts,
            "installed_mount": SOURCE["nozzle"],
            "static_civic_globe": {"center": signed([envelope["point"]]), "native_radius": radius,
                                   "groundward_floor_clearance": bottom,
                                   "approaching_floor_signed_clearance": bottom - next_floor["a"]["center"][1],
                                   "scope": "Static civic measuring globe, no mounted travel evidence"},
        },
        "direction_controls": {"target_FIVE": signed([FIVE]), "ground_azimuth_degrees": azimuth,
            "ground_to_five_elevation_degrees": math.degrees(math.atan2(planar[1], h)),
            "fixed_source_45": pretend, "fixed_azimuth_45_required_origin": signed([required_origin]),
            "required_origin_from_ground_A": sub(required_origin, ground), "shifted_source_45": adjusted,
            "direct_to_FIVE": direct, "prepared_pointer": pointer, "optics": optical,
            "exact_Eye_mirror_to_Sacral": mirror,
            "prepared_HALFs": GLASS["computed"]["optics"]["first_touch_halves"],
            "physical_gaze": None, "owner_local_Wheel_at_Issuing": None},
        "unresolved": zero,
    }


def plating(data):
    survey = GLASS["computed"]["survey"]["rooms"]
    cells = MODEL["fold"]["A"]["cells"]
    drawing = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1100 610" role="img"',
               ' aria-labelledby="title desc"><title id="title">CR-293 mounting reference and signed survey</title>',
               '<desc id="desc">Two survey plans, ordered constitutional corner, and a longitudinal mounting section with the reference stock, floor and failed installation left open.</desc>',
               '<rect width="1100" height="610" fill="#fcfaf4"/>',
               '<g font-family="sans-serif" fill="#263337" font-size="15">',
               '<text x="30" y="40" font-size="24">CR-293 · Water Table and directed references</text>']

    def label(x, y, message):
        drawing.append(f'<text x="{x}" y="{y}">{message}</text>')

    def line(a, b, color, width=1.5):
        vertices = " ".join(f"{x:.3f},{y:.3f}" for x, y in (a, b))
        drawing.append(f'<polyline points="{vertices}" fill="none" stroke="{color}" stroke-width="{width}"/>')

    for chart, offset in (("A", 172), ("B", 512)):
        label(offset - 137, 80, f"{chart} plan · 16 original centerlines · zero gap")
        project = (lambda q: (offset + (q[0]-3)*34, 206-q[2]*24)) if chart == "A" else (
            lambda q: (offset + (q[0]-6)*34, 313-q[1]*24))
        for row, native in zip(survey, MODEL["rooms"]):
            line(*map(project, row["camera"][chart]), "#237789")
            table = native["table_reading"]["render"]
            ends = signed([table["origin"], table["target"]])[chart]
            line(*map(project, ends), "#9c6527")

    label(720, 80, "16 ordered CUBICAL squares")
    for cell in cells:
        x = 730 + 58*cell["column"]
        y = 315 - 52*cell["row"]
        drawing.append(f'<rect x="{x}" y="{y}" width="58" height="52" fill="none" stroke="#68777d"/>')
        label(x + 11, y + 30, f'{cell["column"]}/{cell["row"]}')
    label(730, 392, "vertex/1/3 · four adjacent faces")
    line((788, 211), (779, 220), "#a3473e", 3)
    line((779, 220), (788, 229), "#a3473e", 3)
    line((788, 229), (797, 220), "#a3473e", 3)
    line((797, 220), (788, 211), "#a3473e", 3)

    label(32, 380, "A longitudinal Z/Y · prepared framing and native stock")
    project = lambda q: (80 + (q[2] + 5)*88, 562-q[1]*25)
    line(project([0, 0, -5]), project([0, 0, 1]), "#526449", 2)
    line(project([0, 6, -5]), project([0, 6, 1]), "#526449", 2)
    for elevation in (2.98, 3.02):
        line(project([6, elevation, -3.5]), project([6, elevation, -.5]), "#9c6527", 2)
    line(*map(project, SOURCE["axial"]["ray"]), "#924344", 2)
    line(*map(project, data["direction_controls"]["fixed_source_45"]["segment"]["A"]), "#237789", 2)
    for z in (-1.034, -1.025):
        line(project([0, 1.75, z]), project([0, 3.05, z]), "#696486", 2)
    label(610, 422, "Approaching floor +6.000")
    label(610, 461, "Bore comparison · finite segment stops at Y 3.020")
    label(610, 487, "Glass stock · Y 1.750–3.050")
    label(610, 514, "Blue · detached 45° UP trial")
    label(610, 562, "HERE floor · directed Line and mounted tip NIL")
    drawing.append("</g></svg>\n")
    return "\n".join(drawing)


def main():
    cli = argparse.ArgumentParser()
    cli.add_argument("--check", action="store_true")
    args = cli.parse_args()
    data = read_section()
    output = {"json": json.dumps(data, indent=2, sort_keys=True) + "\n", "svg": plating(data)}
    for extension, content in output.items():
        destination = ROOT / f"cr293-water-table.{extension}"
        if args.check:
            assert destination.read_text() == content, destination
        else:
            destination.write_text(content)


if __name__ == "__main__":
    main()
