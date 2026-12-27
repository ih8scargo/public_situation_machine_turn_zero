"""Read the exported controls only. No replacement incidence or material writer."""

import json
import math as m
import sys
from pathlib import Path
import numpy as np

root = Path(__file__).resolve().parent
w = json.loads((root / "witness.json").read_text())
V = np.asarray
norm = np.linalg.norm


def check(p, q):
    np.testing.assert_allclose(p, q, atol=2e-11, rtol=0)


def unit(v):
    return v / norm(v)


def frame(four):
    p, q, r, s = V(four)
    u, v = q - p, s - p
    check((p + r) / 2, (q + s) / 2)
    n = unit(np.cross(u, v))
    F = V([unit(u), unit(v), n])
    check(F @ F.T, np.eye(3))
    check(np.linalg.det(F), 1)
    ctr = (p + r) / 2
    back = np.diag([1, -1, -1]) @ F
    check(np.linalg.det(back), 1)
    local = (V(four) - ctr) @ back.T
    check(ctr + local @ back, four)
    return dict(
        four=four,
        center=ctr,
        uvw=F,
        width=norm(u),
        height=norm(v),
        half_turn_rows=back,
        opposite_order=V(four)[::-1],
        local_opposite=local,
    )


T = V([[1, 0, 0], [0, 0, 1], [0, -1, 0]])
shift = V([3.0, 5.02, 0.4])
check(np.linalg.det(T), 1)
A, B = w["charts"]["A"], w["charts"]["B"]
for k in A["face"]:
    check(V(A["face"][k]) @ T.T + shift, B["face"][k])
    check((V(B["face"][k]) - shift) @ T, A["face"][k])
for t in w["surfacePair"]["transport"]:
    check(t["back"], t["point"])
    check(t["across"], V(t["local"]) * [1, -1, -1])
check(w["surfacePair"]["common"]["area"], 16)
for name, length in [("native", 0.9), ("comparison", 1.0)]:
    p, q = V(w["lawfulFoot"][name])
    check(q - p, length * V([0, 1, 1]) / m.sqrt(2))

result = dict(
    chart=dict(rows=T, translation=shift),
    charts={},
    lesson=[],
    sole_source=w["marks"],
    scope="local geometric comparisons only",
)
for name, a in w["charts"].items():
    transform = (lambda v: V(v)) if name == "A" else (lambda v: T @ V(v) + shift)
    vec = (lambda v: V(v)) if name == "A" else (lambda v: T @ V(v))
    faces = {k: frame(f) for k, f in a["face"].items()}
    common = faces["common"]
    check(common["center"], transform([3, 1.75, -2.0875]))
    check(a["prepared"]["ordered_four"], common["four"])
    check([common["width"], common["height"]], [4, 4])
    check(norm(V(common["four"][0]) - common["four"][2]), 4 * m.sqrt(2))
    through = {}
    for i, j in [("front", "rear"), ("ninth", "ninthRear")]:
        l, r = faces[i], faces[j]
        d = r["center"] - l["center"]
        check(V(l["four"]) + d, r["four"])
        check(unit(d), vec([0, 0, 1]))
        through[i] = dict(
            to=j,
            forward=d,
            back=-d,
            outward=[-unit(d), unit(d)],
            corresponding_order_from_outside=[3, 2, 1, 0],
        )
    assert a["relay"]["opposite_face_correspondence"] is None
    assert a["square_binding"] is a["common"]["common_square_binding"] is None
    assert a["bridge"]["common_seam"] is None
    U, O = V(a["axes"]["up"]), V(a["axes"]["out"])
    Z = unit(O - U * (U @ O))
    X = np.cross(U, Z)
    check(X, a["foot_axis"])
    check(Z, vec([0, 0, 1]))
    check(U, vec([0, 1, 0]))
    check(U @ O, m.sqrt(0.5))
    check(unit(U + O) @ U, m.cos(m.pi / 8))
    basis = V([X, U, Z])
    check(basis @ basis.T, np.eye(3))
    base, cap = V(a["foot"])
    check(cap - base, (U + Z) / m.sqrt(2))
    comparisons = []
    for angle in (0, 22.5, 45):
        c, s = m.cos(m.radians(angle)), m.sin(m.radians(angle))
        bearing = c * U + s * Z
        check(norm(bearing), 1)
        for M in (1.0, 1.10):
            for fraction in (0, 0.5, 1):
                v = M * fraction * bearing
                check(basis @ v, [0, M * fraction * c, M * fraction * s])
                check(basis @ (-v), -(basis @ v))
                check(base + v - v, base)
                check(norm(v), M * fraction)
                rem = M - v @ U
                check(rem + v @ U, M)
                if angle == 45 and fraction == 1:
                    check(rem, 0.2928932188134525 if M == 1 else 0.3221825406947978)
                comparisons.append(
                    dict(
                        angle=angle,
                        M=M,
                        fraction=fraction,
                        vector=v,
                        back=-v,
                        signed_X_U_perp=basis @ v,
                        return_components=basis @ (-v),
                        named_out=O @ v,
                        up_left=rem,
                        foot_origin_control=base,
                        control_endpoint=base + v,
                        returned=base + v - v,
                    )
                )
    offices = {}
    native = a["comparison"]["elevation_offices"]
    check(a["comparison"]["comparison"]["line"]["extent"], 0)
    for office, control in a["cuts"].items():
        key = ("" if office == "near" else "down_under_") + office + "_actual"
        actual = native[key]
        assert actual["actual"] is None
        src = V(control["source"])
        check(src, actual.get("origin", actual.get("prepared_origin")))
        check(src, transform(A["origins"][office]))
        f = faces[control["reference_only"]]
        trials = {}
        for kind, test in control["cuts"].items():
            hit = test["hit"]
            ray = V(test["vector"])
            check(norm(ray), 1)
            assert (
                test["verdict"]
                == dict(
                    equal="outside",
                    center="forward",
                    outside="outside",
                    parallel="parallel",
                    backward="backward_or_on",
                )[kind]
            )
            if kind == "parallel":
                assert hit is None
                check(ray @ f["uvw"][2], 0)
                trials[kind] = dict(verdict="parallel")
                continue
            t = hit["parameter"]
            v = t * ray
            pt = V(hit["point"])
            check(pt, src + v)
            check(pt - v, src)
            check(test["back"], src)
            check(
                f["uvw"] @ (pt - f["center"]),
                [*((V(hit["uv"]) - 0.5) * [f["width"], f["height"]]), 0],
            )
            check(hit["signed"], ray @ f["uvw"][2])
            if kind == "center":
                check(hit["uv"], [0.5, 0.5])
                assert t > 1
            if kind == "equal":
                check(ray, unit(U + Z))
                assert (t <= 1) == (office == "near")
                assert not hit["inside"]
            assert hit["inside"] == all(0 <= x <= 1 for x in hit["uv"])
            trials[kind] = dict(
                verdict=test["verdict"],
                uv=hit["uv"],
                point=pt,
                unit_ray=ray,
                parameter=t,
                in_unit_interval=bool(0 < t <= 1),
                in_face=hit["inside"],
                finite_at_unit=bool(0 < t <= 1 and hit["inside"]),
                signed_normal=hit["signed"],
                direction_X_U_perp=basis @ ray,
                section_degrees=m.degrees(m.atan2(ray @ Z, ray @ U)),
                unit_up_left=1 - ray @ U,
                displacement=v,
                signed_X_U_perp=basis @ v,
                named_out=v @ O,
                back=-v,
                reverse_X_U_perp=basis @ (-v),
                reverse_named_out=-v @ O,
                returned=pt - v,
            )
        offices[key] = dict(
            source=src,
            reference_only=control["reference_only"],
            trials=trials,
            required=actual["required"],
            actual=None,
            pivot_to_owner=None,
            compatible_scale=None,
        )
    check(a["pivot"], transform([1.7, 3.6, -3]))
    assert [s["angle"] for s in a["legs"]["frames"]] == [0, 45, 90]
    for s in a["legs"]["frames"]:
        check(s["stations"][0]["raised"], a["pivot"])
        for row in s["stations"]:
            check(row["returned"], row["original"])
        check(s["half"]["separation"], 0.01)
        check(s["half"]["trial"], V(s["half"]["reference"]) + s["half"]["vector"])
    check(s["half"]["vector"], 0.005 * Z)
    check(s["endpoint_28_separation"], 1.30)
    check(
        [s[k]["distance"] for k in ("moving_slice", "fixed_slice")],
        [4.10548544355367, 2.423164253615507],
    )
    check(a["u13"]["point"], transform(a["u13"]["native"]))
    assert a["u13"]["mounted"] is None
    check(a["u13"]["native_return"], a["u13"]["native"])
    check(a["gold"]["inverse"], a["gold"]["reference"])
    check(V(a["gold"]["reference"]) + a["gold"]["offset"], a["gold"]["point"])
    material = a["material"]
    occ = material["occurrence"]
    assert all(
        occ[k] == w["marks"]["marks"][0][k] for k in ("mark", "address", "identity")
    )
    assert occ["extent"] == [0, 1] and occ["mark"] == "E"
    screen = faces["screen"]
    crossing = material["crossing"]
    for k, f in enumerate(crossing["faces"]):
        for row in f:
            check(row["signed"], transform(row["native"]))
            check(row["depth"], k)
            check(row["inverse_error"], 0)
            check(
                screen["uvw"] @ (V(row["signed"]) - screen["center"]),
                [*((V(row["uv"]) - 0.5) * 4), k],
            )
        check(crossing["screen"][k]["margin"], 0.375)
        assert crossing["screen"][k]["on_screen"] == (k == 0)
    check(
        [p["uv"] for p in crossing["faces"][0]], [p["uv"] for p in crossing["faces"][1]]
    )
    assert not any(a["detent"]["detents"].values()) and a["e"]["receipt"] is None
    turn = a["turning"]
    check(turn["signed"][::-1], turn["signed_inverse"])
    check(turn["inverse"], [turn["to"], turn["e"], turn["from"]])
    check(turn["developed_to_e"], 2 - m.sqrt(2))
    check(turn["remaining_at_zero"], m.sqrt(2))
    assert [p["read"]["meeting"] for p in a["samples"]] == [
        False,
        False,
        True,
        False,
        False,
    ]
    initial = transform(w["original"]["precedingPlane"]["center"])
    issued = transform(w["original"]["plane"]["center"])
    check(issued, screen["center"])
    assert norm(issued - initial) > 1
    result["charts"][name] = dict(
        faces=faces,
        opposites=through,
        section_rows=basis,
        comparisons=comparisons,
        offices=offices,
        ordered_E=turn["signed"],
        reverse_tangents=-V([turn["outgoing_tangent"], turn["incoming_tangent"]]),
        turn_centers=[initial, issued],
        delta=issued - initial,
        reverse=initial - issued,
        ticks_at_reference_only={},
    )
for direction, tick in w["ticks"].items():
    contact = tick["first"]["filed_section_comparison"]
    assert contact["distinctContacts"] == 0
    q = contact["nearest"]
    check(q["residual"], 0.7569923073808847)
    for name in ("A", "B"):
        p, c = V([q["point"], q["closest"]])
        if name == "B":
            p, c = V([p, c]) @ T.T + shift
        check(norm(p - c), q["residual"])
        check(c + (p - c), p)
        result["charts"][name]["ticks_at_reference_only"][direction] = dict(
            road=p, closest=c, road_minus_gauge=p - c, back=c - p, residual=norm(p - c)
        )
        g = tick["gauge"]
        control = g["control"]
        assert g["station_arrival"] is None and g["station_binding"] is None
        check(control["reciprocal_parameter"], 1 - control["parameter"])
        check(control["finite_parameter"], min(1, max(0, control["parameter"])))
        check(
            V(control["endpoints"][0])
            + control["finite_parameter"] * V(control["axis"]),
            control["point"],
        )
        check(g["separation"], V(g["point"]) - V(control["point"]))
        p, c = V([g["point"], control["point"]])
        if name == "B":
            p, c = V([p, c]) @ T.T + shift
        check(norm(p - c), g["distance"])
        check(c + (p - c), p)
        result["charts"][name]["ticks_at_reference_only"][direction]["after_tick"] = (
            dict(
                road=p,
                closest=c,
                road_minus_gauge=p - c,
                back=c - p,
                residual=norm(p - c),
                parameter=control["parameter"],
                clipped=control["finite_parameter"],
            )
        )
for k in ["first", "second"]:
    lo, hi = w["lesson"][k]
    result["lesson"].append(w["lesson"]["text"][lo - 1 : hi])
assert result["lesson"] == ["A precedes B", "C follows B"]
assert sum(map(len, w["lesson"]["routes"])) == 20
for route in w["lesson"]["routes"]:
    assert route[-1]["mark"] == "second"
    for row in route:
        assert row["visit"] == (
            row["decision"] in ("start", "enter", "resume", "continue")
        )
        if row["decision"] == "resume":
            assert row["resumed_at"] == route[0]["mark_identity"]
assert w["conditions"]["through"]["ground"] is True
for k in ("reverse", "empty", "stale", "touch"):
    assert w["conditions"][k]["ground"] is None
for key, office in result["charts"]["A"]["offices"].items():
    for k, t in office["trials"].items():
        if k != "parallel":
            other = result["charts"]["B"]["offices"][key]["trials"][k]
            for field in ("uv", "parameter", "signed_X_U_perp", "reverse_X_U_perp"):
                check(t[field], other[field])
            check(T @ V(t["point"]) + shift, other["point"])
path = Path(sys.argv[1]) if len(sys.argv) > 1 else root / "readings.json"
path.write_text(
    json.dumps(
        result, indent=2, sort_keys=True, default=lambda x: x.tolist(), allow_nan=False
    )
    + "\n"
)
