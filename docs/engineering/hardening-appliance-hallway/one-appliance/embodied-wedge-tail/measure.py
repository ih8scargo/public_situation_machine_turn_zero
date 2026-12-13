"""Measure body sections, wedges and Tail incidence from pinned records and the detached replay."""

import json
from hashlib import sha256
from math import atan2, degrees, sqrt
from pathlib import Path
import subprocess

HERE = Path(__file__).resolve().parent
BUILD = "46ba59f27e7cbfa360e59f9bb7956e0459abe55d"
VOICING = "f1e49934fd463447c69378e1d2ec27bd02956a46"
FITTING = "86a55f01656b6017e94de44efd5b4d47ce514d85"
HALL = "docs/engineering/hardening-appliance-hallway/one-appliance"
SOURCES = {}


def read(key, ref, path):
    data = subprocess.check_output(["git", "show", f"{ref}:{path}"])
    SOURCES[key] = {"commit": ref, "path": path, "sha256": sha256(data).hexdigest()}
    return json.loads(data)


def add(a, b):
    return [x + y for x, y in zip(a, b)]


def sub(a, b):
    return [x - y for x, y in zip(a, b)]


def mul(a, n):
    return [x * n for x in a]


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def cross(a, b):
    x, y, z = a
    u, v, w = b
    return [y * w - z * v, z * u - x * w, x * v - y * u]


def norm(a):
    return sqrt(dot(a, a))


def unit(a):
    return mul(a, 1 / norm(a))


def bvec(a):
    x, y, z = a
    return [x, z, -y]


def bpoint(a):
    return add(bvec(a), [3, 5.02, .4])


def point(a):
    b = bpoint(a)
    return {"A": a, "B": b, "side_YZ_A": a[1:], "plan_XZ_A": a[::2],
            "side_ZY_B": b[::-1][:2], "plan_XY_B": b[:2]}


def vector(a):
    return {"A": a, "B": bvec(a), "length": norm(a)}


def triangle(vertices):
    a, b, c = vertices
    normal = cross(sub(b, a), sub(c, a))
    return {"vertices": [point(x) for x in vertices], "area": norm(normal) / 2,
            "signed_normal": vector(unit(normal)), "base": vector(sub(c, b))}


def angle(a, b):
    return degrees(atan2(norm(cross(a, b)), dot(a, b)))


def signed_about(a, b, axis):
    u = sub(a, mul(axis, dot(a, axis)))
    v = sub(b, mul(axis, dot(b, axis)))
    return degrees(atan2(dot(axis, cross(u, v)), dot(u, v)))


def wedge(name, eye, light):
    assert norm(eye) > 0 and norm(light) > 0
    return {"source": name, "eye_direction": vector(eye), "light_direction": vector(light),
            "included_degrees": angle(eye, light),
            "A_side_about_positive_X": signed_about(eye, light, [1, 0, 0]),
            "B_side_about_positive_X": signed_about(bvec(eye), bvec(light), [1, 0, 0]),
            "A_plan_about_positive_Y": signed_about(eye, light, [0, 1, 0]),
            "B_plan_about_negative_Z": signed_about(bvec(eye), bvec(light), [0, 0, -1])}


def ray_plane(ray, center, basis):
    d, o = ray["direction_A"], ray["origin_A"]
    u, v, normal = basis
    t = dot(sub(center, o), normal) / dot(d, normal)
    p = add(o, mul(d, t))
    delta = sub(p, center)
    nearest_t = dot(sub(center, o), d) / dot(d, d)
    near = add(o, mul(d, nearest_t))
    address = [dot(delta, u), dot(delta, v)]
    return {"parameter": t, "point": point(p), "center_residual": vector(delta),
            "closest_line_distance": norm(sub(near, center)), "closest_line_parameter": nearest_t,
            "local_UV": address,
            "outside_0_30_by_0_20": abs(address[0]) > .15 or abs(address[1]) > .10}


def run():
    anatomy = read("provisional anatomy", BUILD, "docs/architecture/inspectioning/machine-atlas/third/human/body-witness.json")
    world = read("native Pan", BUILD, "docs/architecture/inspectioning/machine-atlas/source-world.json")
    voicing = read("historical rays plus directed body and Table bounds", VOICING, HALL + "/central-ray/voicing-regarding.json")
    optics = read("fixed Camera comparisons", VOICING, HALL + "/central-ray/results.json")["optics"]
    fit = read("earlier PITTONING comparators", FITTING, HALL + "/conjoint-fitting/fittings.json")
    native = json.loads((HERE / "native.json").read_bytes())
    assert native["exe"] == BUILD
    landmarks = anatomy["landmarks"]
    pose = native["charts"]["A"]["pose"]
    lower, upper = world["stock"]["cb:seat"]["bounds"]
    pan_front = [3, upper[1], upper[2]]
    pan_back = [3, upper[1], lower[2]]
    sacral = add(pan_front, mul(sub(pan_back, pan_front), .75))
    assert norm(sub(sacral, pose["sacral"])) < 1e-12
    unyawed = [sacral, landmarks["Lhip"], landmarks["Rhip"]]
    neutral = [sacral, pose["hips"]["left"], pose["hips"]["right"]]
    axis_a = [0, 1, 0]

    prior = native["previous_plane"]["basis"]
    receiver = native["next_plane"]["basis"]
    actual = native["actual_receipt"]["headTail"]
    target = native["appointed_succession"]["origin"]
    tail = actual["tail"]["point"]
    file_edge = native["file_tail"]["center"]
    extension = native["extension"]["line"]
    prepared = native["charts"]["A"]["prepared"]

    table_test = ray_plane(optics["Table Camera to String /4"], target, receiver)
    bellows_test = ray_plane(optics["VANISHING /5 toward Bellows"], target, receiver)
    assert table_test["outside_0_30_by_0_20"] and bellows_test["outside_0_30_by_0_20"]
    assert norm(sub(tail, target)) < 1e-12 and norm(sub(file_edge, target)) > 1
    assert norm(sub(extension[1], prepared["target"])) < 1e-12
    assert native["terminal"]["mounted_terminal"] is None
    assert native["consumed_material_course"]["actualPinning"] is None
    assert native["consumed_material_course"]["receipt"] is None

    signed_purchase = signed_about(prior[0], receiver[0], axis_a)
    assert abs(signed_purchase - native["re_step_purchase"]["charts"]["A"]["signedDegrees"]) < 1e-12
    historic = voicing["optics"]["historical"]
    fixed = voicing["optics"]["ordinary_fixed"]
    body_angles = {
        "apex_to_eye_elevation": degrees(atan2(voicing["comparisons"]["mouth_to_eye"]["A"][1], .043)),
        "chest_to_eye_elevation": degrees(atan2(.20, .04)),
        "seat_to_table_elevation": degrees(atan2(2.02, sqrt(10))),
        "seat_to_table_XZ_azimuth_from_positive_Z": degrees(atan2(3, 1)),
        "fan_axis_to_prepared_optical_normal": angle(
            triangle(unyawed)["signed_normal"]["A"],
            unit(cross(prepared["eye"]["direction"], prepared["projection"]["direction"])),
        ),
    }
    wedges = [
        wedge("historical seated Eye and over-shoulder Light", historic["eye"]["A"], historic["illumination"]["A"]),
        wedge("ordinary fixed pair", fixed["eye"]["A"], fixed["light"]["A"]),
        wedge("prepared Pocketing directed finite pair", prepared["eye"]["direction"], prepared["projection"]["direction"]),
    ]
    return {
        "build": BUILD, "sources": SOURCES, "landmarks": {
            name: point(landmarks[name]) for name in ("chest", "neck", "mouth", "eye", "Lhip", "Rhip")
        },
        "body": {
            "seat": point(pose["seat"]), "pan_bounds": [point(lower), point(upper)], "pan_dimensions": vector(sub(upper, lower)),
            "pinning": point(sacral), "contact_patches": {name: [point(x) for x in patch] for name, patch in anatomy["contactPatches"].items()},
            "fan_archived": triangle(unyawed), "fan_native_neutral": triangle(neutral),
            "fan_native_thirds": [triangle(x["vertices"][:3]) for x in pose["hipSections"]],
            "registered_voice_path": [point(landmarks["mouth"]), point(landmarks["neck"]), point([3, 1.81, -3.69])],
            "ordered_pivot": vector(pose["axis"]), "angles_deg": body_angles,
        },
        "angular_account": {"wedges": wedges, "historical_gap": historic["in_world"]["distance"],
                            "historical_X_gap_at_apparent_crossing": historic["in_side_view"]["lateral_gap_A_X"],
                            "purchase_about_A_positive_Y": signed_purchase,
                            "road_tail_to_receiver_buying_angle": actual["receiving"]["signedTailPurchase"],
                            "tail_preceding_bend": actual["tail"]["precedingBendDegrees"]},
        "receiver": {"prepared_and_appended_in_detached_scope": point(target), "extension": [point(x) for x in extension],
                     "extension_vector": vector(sub(extension[1], extension[0])),
                     "extension_prepared_residual": norm(sub(extension[1], prepared["target"])),
                     "body_offset": voicing["comparisons"]["mouth_to_eye"], "seat_to_table": voicing["comparisons"]["seat_to_table"]},
        "tail": {"directed_receipt_tail": point(tail), "terminal_to_receiver": vector(sub(target, tail)),
                 "file_reservation_to_receiver": vector(sub(target, file_edge)),
                 "archive_table_camera_at_receiver_plane": table_test,
                 "archive_bellows_at_receiver_plane": bellows_test,
                 "historical_bellows_separate_fit": fit["pittoning"]["tail_to_prepared_bellows"],
                 "actual_pinning": native["consumed_material_course"]["actualPinning"],
                 "same_occasion_camera": None},
    }


if __name__ == "__main__":
    print(json.dumps(run(), indent=2))
