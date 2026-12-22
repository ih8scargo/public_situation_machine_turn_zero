"""Independent signed inversion of the exact JANUSITE ROOM specimen and the native retained read."""
import argparse
import json
from math import cos, dist, pi, sin, sqrt
from pathlib import Path

TOL = 1e-9
RADIUS = 0.85
ROTATION = 3 * pi
PITCH = 1.5
SPEED = sqrt((RADIUS * ROTATION) ** 2 + PITCH ** 2)


def add(a, b):
    return tuple(x + y for x, y in zip(a, b, strict=True))


def sub(a, b):
    return tuple(x - y for x, y in zip(a, b, strict=True))


def mul(v, scale):
    return tuple(x * scale for x in v)


def dot(a, b):
    return sum(x * y for x, y in zip(a, b, strict=True))


def cross(a, b):
    ax, ay, az = a
    bx, by, bz = b
    return ay * bz - az * by, az * bx - ax * bz, ax * by - ay * bx


def magnitude(v):
    return sqrt(dot(v, v))


def unit(v):
    return mul(v, 1 / magnitude(v))


def signed(p, chart):
    x, y, z = p
    return (x + 3, z + 5.02, 0.4 - y) if chart == "B" else tuple(p)


def unsigned(p, chart):
    x, y, z = p
    return (x - 3, 0.4 - z, y - 5.02) if chart == "B" else tuple(p)


def frame(t, fixture, winding=1):
    angle = winding * ROTATION * t
    radial = cos(angle), 0, sin(angle)
    unscaled = RADIUS * cos(angle), -.55 - PITCH * t, RADIUS * sin(angle)
    tangent = unit((-winding * RADIUS * ROTATION * sin(angle), -PITCH,
                    winding * RADIUS * ROTATION * cos(angle)))
    transverse = mul(cross(tangent, radial), winding)
    return add(fixture["offset"], mul(unscaled, fixture["scale"])), tangent, transverse, radial


def rail(t, edge, fixture, winding=1):
    center, _, transverse, _ = frame(t, fixture, winding)
    return add(center, mul(transverse, edge))


def invert(point, edge, fixture, chart, winding=1):
    source = unsigned(point, chart)
    offset_y = fixture["offset"][1]
    transverse_y = frame(0, fixture, winding)[2][1]
    t = (-.55 - (source[1] - offset_y - edge * transverse_y) / fixture["scale"]) / PITCH
    if not -TOL <= t <= fixture["source"]["end_address"] + TOL:
        raise ValueError("outside the selected source interval")
    if dist(source, rail(t, edge, fixture, winding)) >= TOL:
        raise ValueError("off the selected signed edge or winding")
    return t


def cut(origin, target, point, normal):
    direction = sub(target, origin)
    denom = dot(direction, normal)
    if abs(denom) < TOL:
        raise ValueError("parallel section")
    distance = dot(sub(point, origin), normal) / denom
    return add(origin, mul(direction, distance)), distance


def refused(check):
    try:
        check()
    except ValueError as error:
        return str(error)
    raise AssertionError("adverse case resolved as the selected native source")


def require_course(record, toes, guide, identity):
    if identity != record["id"]:
        raise ValueError("the elected occurrence is different")
    if [toe["id"] for toe in toes] != ["leading", "trailing"]:
        raise ValueError("two ordered Toe identities required")
    if toes[0]["address"] >= toes[1]["address"]:
        raise ValueError("Toe address order reversed")
    if not guide or guide["stitch"]:
        raise ValueError("the independently oriented guide is missing")
    return True


def specimen(fixture):
    assert fixture["source"]["points"] == fixture["cob_course"]["points"]
    assert fixture["source"]["id"] == fixture["cob_course"]["source_line_id"]
    assert fixture["workshop"]["actual_cob_traversaling"] is None
    assert fixture["cob_course"]["actual_craft"] is None and fixture["acquired_index"] == 0
    errors = [dist(point, frame(i / 96, fixture)[0]) for i, point in enumerate(fixture["source"]["points"])]
    rows = []
    face = fixture["harbor"]["face"]
    u, v = sub(face[1], face[0]), sub(face[3], face[0])
    harbour_normal = unit(cross(u, v))
    identities = {record["id"] for record in fixture["letters"]}
    assert len(identities) == len(fixture["letters"])
    for record in fixture["letters"]:
        center, tangent, transverse, normal = frame(record["address"], fixture)
        for value, key in zip((center, tangent, transverse, normal),
                              ("point", "tangent", "across", "normal"), strict=True):
            errors.append(dist(value, record["carriage"][key]))
        toes = record["toes"]
        require_course(record, toes, record["loop"], record["id"])
        a, b = (toe["point"] for toe in toes)
        top = rail(record["address"], .35, fixture)
        hinge = unit(sub(b, a))
        # A half-turn about the two Toe points leaves them fixed. The centre of the
        # independent guide supplies a transverse datum and detects this otherwise free roll.
        guide = add(center, mul(transverse, .75))
        guide_samples = record["loop"]["points"][:-1]
        guide_centroid = tuple(sum(p[i] for p in guide_samples) / len(guide_samples) for i in range(3))
        errors.append(dist(guide, guide_centroid))
        guide_from_a = sub(guide, a)
        spin_guide = add(a, sub(mul(hinge, 2 * dot(hinge, guide_from_a)), guide_from_a))
        errors.extend([dist(a, record["wedge"]["hinge"]["endpoints"][0]),
                       dist(b, record["wedge"]["hinge"]["endpoints"][1]),
                       abs(dist(a, b) - record["wedge"]["width"])])
        triangle = (a, b, top)
        material_normal = unit(cross(sub(b, a), sub(top, a)))
        readings = {}
        for chart in ("A", "B"):
            eye = signed(fixture["eye"], chart)
            harbor = [signed(p, chart) for p in face]
            hu, hv = sub(harbor[1], harbor[0]), sub(harbor[3], harbor[0])
            hn = unit(cross(hu, hv))
            chart_triangle = [signed(p, chart) for p in triangle]
            mn = unit(cross(sub(chart_triangle[1], chart_triangle[0]),
                            sub(chart_triangle[2], chart_triangle[0])))
            assert dist(unsigned(harbor[0], chart), face[0]) < TOL
            errors.extend(abs(invert(signed(toe["point"], chart), -.5, fixture, chart) - toe["address"])
                          for toe in toes)
            projection = []
            for sample in chart_triangle:
                hit, t = cut(eye, sample, harbor[0], hn)
                back, _ = cut(eye, hit, chart_triangle[0], mn)
                errors.append(dist(sample, back))
                local = sub(hit, harbor[0])
                uv = dot(local, hu) / dot(hu, hu), dot(local, hv) / dot(hv, hv)
                projection.append({"point": hit, "uv": uv, "t": t,
                                   "finite_forward": t >= 0 and all(0 <= q <= 1 for q in uv)})
            readings[chart] = {"seat": signed(fixture["seat"], chart), "eye": eye,
                               "triangle": chart_triangle, "flat_plane_projection": projection}
        point = readings["A"]["flat_plane_projection"][1]["point"]
        changed, _ = cut(fixture["pivot_eye"], point, a, material_normal)
        same_ray_alternate = add(fixture["eye"], mul(sub(b, fixture["eye"]), 1.25))
        alternate, _ = cut(fixture["eye"], same_ray_alternate, face[0], harbour_normal)
        assert dist(alternate, point) < TOL
        assert not any(entry["finite_forward"] for entry in readings["A"]["flat_plane_projection"])
        rows.append({
            "id": record["id"], "letter": record["letter"], "address": record["address"],
            "toes": toes, "spacing": dist(a, b), "carriage": record["carriage"], "guide": guide,
            "flat_toes": [[toe["address"] * SPEED * fixture["scale"], -.5] for toe in toes],
            "charts": readings, "half_turn_guide_residual": dist(guide, spin_guide),
            "substituted_eye_residual": dist(b, changed),
            "same_projection_wrong_depth_offset": dist(b, same_ray_alternate),
            "negative_winding_endpoint_residual": dist(b, rail(toes[1]["address"], -.5, fixture, -1)),
            "reversed_winding": refused(lambda: invert(b, -.5, fixture, "A", -1)),
            "wrong_chart": refused(lambda: invert(signed(b, "B"), -.5, fixture, "A")),
            "missing_toe": refused(lambda: require_course(record, toes[:1], record["loop"], record["id"])),
            "swapped_toes": refused(lambda: require_course(record, toes[::-1], record["loop"], record["id"])),
            "guide_absent": refused(lambda: require_course(record, toes, None, record["id"])),
            "duplicate_or_foreign_occurrence": refused(lambda: require_course(record, toes, record["loop"],
                                                                             record["id"] + "/copy")),
        })
    assert max(errors) < TOL
    # Changing the returning COB readout does not imply an attachment or adapt the stored Letter.
    first_return, last_return = fixture["return"]["paths"][0][0], fixture["return"]["paths"][0][-1]
    return {"rows": rows, "maximum_reconstruction_residual": max(errors),
            "helix_curvature": RADIUS * ROTATION ** 2 / (SPEED ** 2 * fixture["scale"]),
            "helix_signed_torsion": PITCH * ROTATION / (SPEED ** 2 * fixture["scale"]),
            "line": fixture["source"]["id"], "source_samples": len(fixture["source"]["points"]),
            "measured_return": {"from": first_return, "toward": last_return,
                "difference_from_shared_source_start": dist(first_return, fixture["source"]["points"][0]),
                "mounted_to_specimen": None, "same_source_positions_preserved_in_comparison": True},
            "harbor_source": fixture["harbor"]["id"], "candidate_joins": fixture["crossing"],
            "guide_mounted": fixture["clearance"]["guide_and_loop_clearance"],
            "mounting": fixture["workshop"]}


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    for name in ("native", "ordinary", "output"):
        cli.add_argument(name, type=Path)
    args = cli.parse_args()
    native = json.loads(args.native.read_text())
    ordinary = json.loads(args.ordinary.read_text())
    assert native["build"] == ordinary["build"]
    result = {"build": native["build"], "specimen": specimen(native), "retained": ordinary["lanes"]}
    args.output.write_text(json.dumps(result, indent=2) + "\n")


if __name__ == "__main__":
    main()
