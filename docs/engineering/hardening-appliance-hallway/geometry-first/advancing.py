"""Join EIGHT source-addressed corners to earlier optical controls for the proposed election."""
from copy import deepcopy
import importlib.util
import json
import math
from pathlib import Path
import sys

here = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("signed_measure", here.parent / "oscillationing-gauge" / "measure.py")
source = importlib.util.module_from_spec(spec)
spec.loader.exec_module(source)

APPOINTED = {"1", "3", "6"}
CORNERS = ("lower-left", "lower-right", "upper-right", "upper-left")


def advancing(previous, office, address, revision, expected, known):
    # A native EIGHT census address can still be read from nested framing. Only this entrance office is gated.
    frame = previous["frame"]
    corner = office == "exterior-entrance"
    if revision != expected or address not in known or (corner and frame != "EIGHT"):
        return {"refused": True, "current": previous}
    return {"source": address, "revision": revision, "frame": frame, "entry": deepcopy(previous)}


def read(native):
    prior = json.loads((here.parent / "oscillationing-gauge" / "witness.json").read_text())
    front, back, eighth = prior["actual_opening_sections"]
    sections = [front, back, eighth]
    eye = native["optics"]["eye"]["a"]
    light = native["optics"]["light"]["a"]
    cob = native["rail"]["original"]
    receiver = source.frame(native["pocket"]["footprint"])
    low, high = native["world"]["eight"]
    z = high[2]
    # Reader-local +u is -A X. The tested source face stands at the same depth as EIGHT on the existing upper receiver.
    native_corners = [[high[0], low[1], z], [low[0], low[1], z], [low[0], high[1], z], [high[0], high[1], z]]
    ordered_cells = ["EIGHT/7/0/7", "EIGHT/0/0/7", "EIGHT/0/7/7", "EIGHT/7/7/7"]
    assert set(ordered_cells) <= {entry["id"] for entry in native["addresses"]}

    current = {"here": "ZERO", "bearing": None, "frame": "EIGHT", "held_native_eye": eye,
               "cob": cob, "turn": 0, "offset": [0, -24]}
    exact_rev = "fixture/accepted-source"
    corner_results = []
    for i, (name, point, cell, row) in enumerate(zip(CORNERS, native_corners, ordered_cells, prior["corners"])):
        assert row["corner"] == name
        key = cell + "/face/Z/1"
        endpoint = row["front_back_eighth"][-1]["point"]["A"]
        assert abs(endpoint[2] - z) < source.EPS
        # Test, then preserve, the registered differences between native boundary and comparison ray.
        exact_outer_ray = [source.hit(s, eye, point) for s in sections]
        assert not all(p.get("forward") and p.get("interior") for p in exact_outer_ray)
        optical_ray = [source.hit(s, eye, endpoint) for s in sections]
        assert all(p["forward"] and p["interior"] for p in optical_ray)
        view_back = source.add(endpoint, source.unit(source.sub(endpoint, eye)))
        reverse = [source.hit(s, view_back, eye) for s in reversed(sections)]
        assert all(p["forward"] and p["interior"] for p in reverse)
        for hit, rev in zip(optical_ray, reversed(reverse)):
            assert math.dist(hit["point"]["A"], rev["point"]["A"]) < source.EPS
        through = source.hit(receiver, eye, endpoint)
        assert not (through.get("forward") and through.get("interior"))
        different_light = source.hit(receiver, light, endpoint)
        flat_out = row["flat_out"]["A"][0]
        flat_in = row["flat_in"]["A"][0]
        assert abs(source.dot(flat_out, [0,0,1])) < source.EPS

        accepted = advancing(current, "exterior-entrance", key, exact_rev, exact_rev, [key])
        assert accepted["entry"] == current
        assert advancing({**current, "frame":"SIX"}, "exterior-entrance", key, exact_rev, exact_rev, [key])["refused"]
        assert advancing({**current, "frame":"FOUR"}, "exterior-entrance", key, exact_rev, exact_rev, [key])["refused"]
        assert advancing(current, "exterior-entrance", key, "stale", exact_rev, [key])["refused"]
        assert advancing(current, "exterior-entrance", key, exact_rev, exact_rev, [])["refused"]
        nested = {**current, "frame":"SIX"}
        assert advancing(nested, "census-address", key, exact_rev, exact_rev, [key])["entry"] == nested
        restored = json.loads(json.dumps(accepted["entry"]))
        assert restored == current
        corner_results.append({"corner":name, "order":i+1, "native_face":key,"boundary_vertex":source.pair(point),
            "EIGHT_face_outward_normal":source.axes([[0,0,1]]),"Flat_outward":row["flat_out"],
            "Flat_inward":row["flat_in"],"outward_COB_origin":source.pair(cob),
            "outward_COB_Flat_ray_against_EIGHT":source.hit(eighth,cob,source.add(cob,flat_out)),
            "Eye_origin":source.pair(eye),"independent_Light_origin":source.pair(light),
            "literal_outer_corner_ray":exact_outer_ray, "bounded_optical_endpoint":source.pair(endpoint),
            "optical_relation":source.directed(eye,endpoint,native["axes"]["up"],native["axes"]["out"],native["axes"]["across"]),
            "optical_forward":optical_ray,"optical_reverse":reverse,
            "Eye_to_optical_endpoint_against_prepared_SEVENTH":through,
            "Light_to_optical_endpoint_against_prepared_SEVENTH":different_light,
            "registered_material_Slice":None,"proposed_gate":{"EIGHT":"eligible", "SIX":"refused", "FOUR":"refused"},
            "model_exact_return":restored == current, "flat_vectors_sum":source.add(flat_out,flat_in)})

    targets = []
    for card in sorted(APPOINTED):
        row = native["cards"][card]
        id_ = {"1":"seat", "3":"table", "6":"six"}[card]
        item = native["advance_sources"][id_]
        assert item["origin"] == row["origin"]
        accepted = {
            frame: advancing({**current, "frame":frame}, "thing", id_, exact_rev, exact_rev, native["advance_sources"])
            for frame in ("EIGHT","SIX","FOUR")
        }
        assert all(e["entry"] == {**current, "frame":frame} for frame,e in accepted.items())
        relation = source.directed(eye,item["origin"],native["axes"]["up"],native["axes"]["out"],native["axes"]["across"])
        assert relation["extent"] > native["half"]
        targets.append({"card":card,"name":row["title"],"source":item,"held_Eye_to_Thing":relation,
                        "proposed_candidate_lookup":{frame:"available" for frame in accepted},
                        "connected_Half_witness":id_ in ("seat","table")})
    return {"corners":corner_results,"Thing_targets":targets, "optical_half":native["half"],
            "unproved_installed_coupling":True,
            "method":"Exact native +Z EIGHT boundary addresses linked by ordinal to the earlier bounded optical controls. Separate proposed EIGHT-only event policy. No physical Slice assigned."}


print(json.dumps(read(json.load(sys.stdin)),indent=2,sort_keys=True))
