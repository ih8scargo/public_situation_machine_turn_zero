"""Sign the Cobb reference, finite Keyboard comparisons and two private approaches."""

import argparse
import json
from math import dist
from pathlib import Path
from runpy import run_path

geometry = run_path(str(Path(__file__).with_name("groundward-gallery-cr164-xxv.py")))
add, sub, times, dot, unit, cross, to_b, direction_b, reverse_b, ray_face = (
    geometry[name] for name in ("add", "sub", "times", "dot", "unit", "cross", "to_b",
                                "direction_b", "reverse_b", "ray_face")
)


def read_reach(native):
    civic = native["cob"]
    point = civic["point"]
    out = unit(civic["bearing"])
    up = (0, 1, 0)
    across = cross(up, out)
    peer = native["chart"]
    table = native["table"]
    ring = native["fixed"]
    origins = {
        "Groundward CENTER": ring["groundward"],
        "Seated Human": ring["seat"],
        "Seated Eye": ring["eye"],
        "Older medium ZERO": ring["zero"],
        "Structural Table center": table["center"],
        "Working ROOMING/02 threshold": native["survey"]["origin"],
    }
    extent = {}
    for name, origin in origins.items():
        delta = sub(point, origin)
        components = [dot(delta, axis) for axis in (across, up, out)]
        from_b = sub(to_b(point), to_b(origin))
        assert all(abs(value - dot(from_b, direction_b(axis))) < 1e-10
                   for axis, value in zip((across, up, out), components))
        assert abs(dot(sub(origin, point), out) + components[2]) < 1e-10
        extent[name] = dict(A=dict(origin=origin, target=point), B=dict(origin=to_b(origin), target=to_b(point)),
                            across=components[0], up=components[1], out=components[2],
                            toward_here_out=-components[2], chord=dist(origin, point))

    low, high = (min, max)
    sampled = [vertex for path in civic["paths"] for vertex in path]
    low, high = low(sampled, key=lambda p: dot(sub(p, point), out)), high(sampled, key=lambda p: dot(sub(p, point), out))
    assert 0 < dot(sub(high, point), out) < .25
    alternative = unit(native["directions"]["out"])
    return dict(reference={key: value for key, value in civic.items() if key != "paths"},
                native_axes=[across, up, out], reciprocal_axes=[direction_b(v) for v in (across, up, out)],
                directional_extents=extent, separately_signed_slant_out=alternative,
                ground_slant_projection=dot(sub(point, ring["groundward"]), alternative),
                A_stock_sample_axis_endpoints=[low, high], B_stock_sample_axis_endpoints=[to_b(low), to_b(high)],
                ground_sample_out_interval=[dot(sub(p, ring["groundward"]), out) for p in (low, high)],
                local_pointer=dict(A=native["pointer"]["A"], B=native["pointer"]["B"],
                                   from_survey=native["survey"]),
                native_card_COB_at_table=table["cob"], plate_up_from_its_stock=table["cob_up"],
                exact_mount=None, occupied_extremity=None, developed_COB_passage=None,
                signed_groundward_comparison=peer["A"]["wedge"],
                carried_A_B_registered_level={side: peer[side]["gallery"] for side in ("A", "B")})


def weighted(values, weights):
    return tuple(sum(w * value[axis] for value, w in zip(values, weights)) for axis in range(3))


def bezier(c, t):
    s = 1 - t
    p = weighted(c, (s**3, 3*s*s*t, 3*s*t*t, t**3))
    drift = weighted([sub(b, a) for a, b in zip(c, c[1:])], (s*s, 2*s*t, t*t))
    return p, unit(drift)


def norm(v):
    return dist(v, (0, 0, 0))


def face_coordinates(point, vertices):
    a, b, _, d = vertices
    ab, ad = sub(b, a), sub(d, a)
    u, v = [dot(sub(point, a), axis) / dot(axis, axis) for axis in (ab, ad)]
    margin = min(u * norm(ab), (1 - u) * norm(ab), v * norm(ad), (1 - v) * norm(ad))
    return dict(uv=[u, v], margin=margin)


def ray_z_curve(controls, slate):
    z = slate[0][2]
    lo, hi = 0., 1.
    assert controls[0][2] < z < controls[-1][2]
    for _ in range(54):
        mid = (lo + hi) / 2
        if bezier(controls, mid)[0][2] < z:
            lo = mid
        else:
            hi = mid
    t = (lo + hi) / 2
    p, bearing = bezier(controls, t)
    axis = unit(cross(sub(slate[1], slate[0]), sub(slate[3], slate[0])))
    return dict(point=p, parameter=t, direction=bearing, signed_incidence=dot(bearing, axis),
                **face_coordinates(p, slate))


def finite_clearance(peer, base):
    own = base["native"]["planes"]
    slate = own["slate"]
    controls = peer["leaves"]["issuing"]["controls"]
    p, _, _, q = controls
    chord = [p, add(p, times(sub(q, p), 1/3)), add(p, times(sub(q, p), 2/3)), q]
    shape = []
    for f in (0, .25, .5, .75, 1):
        candidate = [add(a, times(sub(b, a), f)) for a, b in zip(chord, controls)]
        shape.append(dict(curve_fraction=f, **ray_z_curve(candidate, slate)))
    curved, straight = shape[-1], shape[0]
    contrast = curved["margin"] - straight["margin"]
    assert abs(contrast - .124742787565559) < 1e-10
    assert abs(curved["signed_incidence"] - .698369323890899) < 1e-10
    assert abs(straight["signed_incidence"] - .766754659763792) < 1e-10

    centerline = [
        dict(t=t, curve=bezier(controls, t)[0], chord=add(p, times(sub(q, p), t)))
        for t in (0, .25, .5, .75, curved["parameter"], 1)
    ]
    for row in centerline:
        row["outward_separation_same_parameter"] = row["curve"][2] - row["chord"][2]
    assert abs(curved["point"][2] - straight["point"][2]) < 1e-10
    b_slate = [to_b(point) for point in slate]
    assert abs(face_coordinates(to_b(curved["point"]), b_slate)["margin"] - curved["margin"]) < 1e-10
    assert abs(face_coordinates(to_b(straight["point"]), b_slate)["margin"] - straight["margin"]) < 1e-10
    count = 128
    sampled = [bezier(controls, i/count)[0] for i in range(count+1)]
    length = sum(dist(a, b) for a, b in zip(sampled, sampled[1:]))
    stations = peer["leaves"]["issuing"]["A"]
    rails = []
    for i in range(4):
        rail = [station["corners"][i] for station in stations]
        cuts = [ray_face(a, b, slate) for a, b in zip(rail, rail[1:])]
        finite_interval = [cut for cut in cuts if cut and 0 <= cut["parameter"] <= 1]
        assert len(finite_interval) == 1
        cut = finite_interval[0]
        rails.append(dict(index=i, cut=cut, **face_coordinates(cut["point"], slate)))
    assert [rail["index"] for rail in rails if rail["margin"] < 0] == [1, 2]
    return dict(matched_centerline=centerline, finite_slate=slate, curved=curved, chord=straight,
                signed_margin_improvement=contrast, compared_to_one_eighth=contrast-.125,
                center_cut_OUT_difference=curved["point"][2] - straight["point"][2],
                curvature_comparisons=shape, developed_centerline_128_chords=length,
                endpoint_chord=dist(p,q), four_sampled_rails=rails,
                seat_back_finite_scope="separately verified on the sealed Gobbs base",
                trial_slit_minimum=peer["slit"]["minimum_root_margin"],
                mounted_transfer=None)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for key in ("native", "peer", "base", "hailing", "sealed", "groundward", "persisted", "output"):
        parser.add_argument(key, type=Path)
    args = parser.parse_args()
    native, peer, base, hailing, sealed, groundward, persisted = (
        json.loads(getattr(args, key).read_text())
        for key in ("native", "peer", "base", "hailing", "sealed", "groundward", "persisted")
    )
    assert native["build"] == sealed["build"]
    assert hailing["build"] == "e229f5940ce180282b3c71204cc2d5abdc7ad4f0"
    assert all(hailing["controls"].values())
    assert persisted["build"] == sealed["build"] and persisted["bothReceiptsRecovered"]
    assert persisted["materialUnchanged"] and persisted["bothReadFromOwnProfiles"]
    assert persisted["outwardA"] == hailing["shared"]["A"]["outward"]
    assert persisted["outwardB"] == hailing["shared"]["B"]["outward"]
    assert abs(persisted["area"] - hailing["shared"]["A"]["area"]) < 1e-10
    assert hailing["local"]["A"]["term"] == hailing["received"]["B"]["term"]
    assert hailing["local"]["B"]["term"] == hailing["received"]["A"]["term"]
    assert hailing["shared"]["A"]["outward"] == hailing["shared"]["B"]["inward"]
    assert hailing["shared"]["A"]["inward"] == hailing["shared"]["B"]["outward"]
    evidence = dict(
        corrective="28b7ee3cbc36a21b0a03bb81f0d9549bcc3436cb",
        inscription=["THIS ONE STEWARDLY CO-CAPTAIN CO-BOBBINING THING",
                     "STANDING UP FROM HERE", "FOR BE-HOLDING", "A ROUND ABOUT", "AROUND ABOUT FROM HERE."],
        sealed_executable=native["build"], native_gallery_seal="49f52f94eb436fd78af469b7065ecb4fcd606fae",
        reach=read_reach(native), matched_finite_sections=finite_clearance(peer, base),
        paired_ordinary_approaches=hailing, independently_recovered_after_reload=persisted,
        sealed_ordinary_replay=sealed["retained"],
        prior_controls=dict(seat_back=groundward["finite"]["seat_back"], both_lily=groundward["finite"]["lily"],
                            offset_controls=groundward["offsets"], mounted_pair_inferred=False,
                            actual_COB_to_both_seated_receivers=None))
    args.output.write_text(json.dumps(evidence, ensure_ascii=False, indent=2) + "\n")


if __name__ == "__main__":
    main()
