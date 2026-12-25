"""Run with Python 3 from the CR-266 worktree. Uses only sealed public sources."""
import json
import math
import re
import subprocess

SOURCE = "fc565d2a6c327f3475b1a4a8230a92976635ffb6"
ATLAS = "docs/architecture/inspectioning/machine-atlas"
GROUND = "priv/grounding/twentieth"
FIVE = "lib/public_situation_machine_turn_zero/architecture/at_rest_five_pocketing.ex"
EPSILON = 1e-10


def read(path):
    return subprocess.check_output(["git", "show", f"{SOURCE}:{path}"], text=True)


def load(path):
    return json.loads(read(path))


def add(a, b):
    return [x + y for x, y in zip(a, b)]


def subtract(a, b):
    return [x - y for x, y in zip(a, b)]


def scale(v, t):
    return [t * x for x in v]


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def cross(a, b):
    return [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2],
            a[0] * b[1] - a[1] * b[0]]


def close(a, b):
    return max(map(abs, subtract(a, b))) <= EPSILON


def finite(origin, direction, corners):
    """Return signed parameter and finite decision on an ordered rectangle."""
    base, right, opposite, upper = corners
    u, v = subtract(right, base), subtract(upper, base)
    assert close(add(base, add(u, v)), opposite) and abs(dot(u, v)) < EPSILON
    normal = cross(u, v)
    denominator = dot(direction, normal)
    if abs(denominator) < EPSILON:
        return {"result": "parallel"}
    t = dot(subtract(base, origin), normal) / denominator
    at = add(origin, scale(direction, t))
    local = subtract(at, base)
    uv = [dot(local, axis) / dot(axis, axis) for axis in (u, v)]
    result = "hit"
    if t < -EPSILON:
        result = "behind"
    elif any(value < -EPSILON or value > 1 + EPSILON for value in uv):
        result = "outside"
    return {"t": t, "uv": uv, "point": at, "result": result}


def main():
    lawful = load(f"{GROUND}/lawful-relationings.json")
    threshold = load(f"{GROUND}/twentieth-c-relationings.json")
    world = load(f"{ATLAS}/source-world.json")
    body = load(f"{ATLAS}/third/human/body-witness.json")
    posed = load("priv/grounding/eighteenth/civic-registration.json")["registration"]
    commissioning = load("priv/floatationing/commissioning-90544.json")
    chart = lawful["chart"]
    basis = chart["basis"]
    assert close(cross(*basis[:2]), basis[2])
    assert all(abs(dot(axis, axis) - 1) < EPSILON for axis in basis)

    def rotate(v):
        return [dot(row, v) for row in zip(*basis)]

    def point(p):
        return add(chart["table"], rotate(subtract(p, chart["native"])))

    def inverse(p):
        offset = subtract(p, chart["table"])
        return add(chart["native"], [dot(axis, offset) for axis in basis])

    zero, foot, seat = world["fixed"]["zero_one"]
    assert close(seat, lawful["seat"]) and close(foot, lawful["groundward"])
    joints = {"post": (zero, foot), "Seat": (foot, seat),
              "sacral": (seat, lawful["pivot"]),
              "Cup": (lawful["pivot"], threshold["tongue"]["cup"]["center"]),
              "posed-Eye": (seat, posed["mediumEye"])}
    assert close(seat, posed["seat"]) and close(lawful["pivot"], posed["sacral"])
    marks = body["landmarks"]
    parents = {"hip": seat, "chest": marks["hip"], "back": marks["hip"],
               "neck": marks["chest"], "head": marks["neck"], "eye": marks["head"],
               "mouth": marks["head"], "Lseat": seat, "Rseat": seat}
    for side in ("L", "R"):
        for child, parent in (("hip", "hip"), ("ear", "head"), ("eye", "head"),
                              ("shoulder", "chest"), ("elbow", side + "shoulder"),
                              ("wrist", side + "elbow"), ("fingers", side + "wrist"),
                              ("knee", side + "hip"), ("ankle", side + "knee"),
                              ("toe", side + "ankle")):
            parents[side + child] = marks[parent]
    joints.update({name: (parent, marks[name]) for name, parent in parents.items()})
    offsets = {}
    for name, (parent, target) in joints.items():
        delta = subtract(target, parent)
        b_delta = subtract(point(target), point(parent))
        returned = inverse(add(point(parent), b_delta))
        assert close(rotate(delta), b_delta) and close(returned, target)
        offsets[name] = {"parent": parent, "A": delta, "B": b_delta,
                         "return_error": max(map(abs, subtract(returned, target)))}
    assert not close(marks["eye"], posed["mediumEye"])

    panes = {name: threshold["paths"][f"c-pane-{name}"][0][:4] for name in ("near", "far")}
    low, high = world["stock"]["cb:monitor"]["bounds"]
    panes["monitor"] = [[low[0], low[1], low[2]], [high[0], low[1], low[2]],
                        [high[0], high[1], low[2]], [low[0], high[1], low[2]]]
    ray_results = {}
    for name in ("human-bearing", "main-projection"):
        start, tip = lawful["piece"]["fittings"][name][0]
        vector = subtract(tip, start)
        faces = {}
        for label, corners in panes.items():
            a = finite(start, vector, corners)
            b = finite(point(start), rotate(vector), list(map(point, corners)))
            assert a["result"] == b["result"]
            assert abs(a["t"] - b["t"]) < EPSILON and close(a["point"], inverse(b["point"]))
            faces[label] = {"A": a, "B": b}
        ray_results[name] = {"seat_to_origin": subtract(start, seat), "A": vector,
                             "B": rotate(vector), "faces": faces}
    assert ray_results["human-bearing"]["faces"]["near"]["A"]["result"] == "outside"
    assert ray_results["main-projection"]["faces"]["near"]["A"]["result"] == "behind"

    beam = next(beam for beam in commissioning["lighting"]["beams"]
                if beam["id"] == "LIGHT/forward-side/retained")
    ray = beam["rays"][0]
    start = ray["origin"]
    vector = subtract(ray["target"], start)
    retained = {"source": beam["id"] + "/0", "seat_to_origin": subtract(start, seat),
                "vector_A": vector, "vector_B": rotate(vector)}
    for label, evidence in (("near", "Glass"), ("monitor", "first_opaque")):
        face = panes[label]
        cut = finite(start, vector, face)
        reciprocal = finite(point(start), rotate(vector), list(map(point, face)))
        assert cut["result"] == reciprocal["result"] == "hit"
        assert abs(cut["t"] - ray[evidence]["t"]) < EPSILON
        assert close(cut["point"], ray[evidence]["point"])
        assert close(cut["point"], inverse(reciprocal["point"]))
        retained[label] = cut
    assert retained["near"]["t"] < retained["monitor"]["t"] and ray["receives"] is False

    near, far = (panes[key][0][2] for key in ("near", "far"))
    middle = (near + far) / 2
    halves = [middle - near, far - middle]
    assert close(halves, [0.0045, 0.0045])
    up, right = [0, 1, 0], [1, 0, 0]
    turned = scale(add(up, right), math.sqrt(0.5))
    approach = [0, 0, 1]
    tangent_angle = math.degrees(math.acos(dot(approach, up)))
    bend = math.degrees(math.acos(dot(up, turned)))
    assert abs(tangent_angle - 90) < EPSILON and abs(bend - 45) < EPSILON
    assert abs(dot(rotate(approach), rotate(up))) < EPSILON

    # Read the four exact native normalized Square records in source order.
    data = re.findall(r'\{"([GF]-(?:IN|OUT))", "(?:Groundward|Fieldside)", "(?:INLET|OUTLET)", '
                      r'"([GF]-(?:IN|OUT))", (-?0\.5), (-?0\.5), (-?1)\}', read(FIVE))
    assert len(data) == 4
    squares = {key: (pair, [float(x), 0, float(z)], int(direction))
               for key, pair, x, z, direction in data}
    courses = {}
    for entrance in ("G-IN", "F-IN"):
        exit_id, start, sign = squares[entrance]
        _, end, end_sign = squares[exit_id]
        assert sign == end_sign and subtract(end, start) == [0, 0, sign]
        center = scale(add(start, end), 0.5)
        direction = [0, 0, sign]
        x, _, z = end
        corners = [[x - 0.5, -0.5, z], [x + 0.5, -0.5, z],
                   [x + 0.5, 0.5, z], [x - 0.5, 0.5, z]]
        if sign < 0:
            corners.reverse()
        for transform in (list, rotate):
            face = list(map(transform, corners))
            positive = finite(transform(start), transform(direction), face)
            assert positive["result"] == "hit" and abs(positive["t"] - 1) < EPSILON
            assert finite(transform(add(start, [0, 0.6, 0])), transform(direction), face)["result"] == "outside"
            assert finite(transform(start), transform(scale(direction, -1)), face)["result"] == "behind"
            assert finite(transform(start), transform([1, 0, 0]), face)["result"] == "parallel"
        courses[entrance] = {"exit": exit_id, "A": subtract(end, start),
                             "B": rotate(subtract(end, start)), "lane_midpoint": center}
    locked = scale(add(courses["G-IN"]["lane_midpoint"], courses["F-IN"]["lane_midpoint"]), 0.5)
    assert close(locked, [0, 0, 0]) and close(rotate(locked), locked)

    axis = load(f"{GROUND}/continuing-relationings.json")["pivot"]["lower"]["axis"]
    print(json.dumps({"source": SOURCE, "unit": "World model extents",
                      "offsets": offsets, "filed_fitting_rays": ray_results,
                      "retained_90544_light": retained,
                      "historical_glass": {"near": near, "mid": middle, "far": far, "halves": halves,
                                           "approach_tangent_deg": tangent_angle,
                                           "bend_about_normal_deg": -bend},
                      "gimbal_axis_A": axis,
                      "gimbal_axis_B": rotate(axis),
                      "five_normalized": {"courses": courses, "locked_center": locked}},
                     indent=2))


if __name__ == "__main__":
    main()
