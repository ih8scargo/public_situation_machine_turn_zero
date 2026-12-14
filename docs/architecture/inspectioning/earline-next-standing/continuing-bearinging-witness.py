"""Replay the published historical Weaver and current signed Eye receipts."""
import json
import math
import subprocess


def source(commit, path):
    return json.loads(subprocess.check_output(["git", "show", f"{commit}:{path}"]))


def same(left, right):
    gap = math.dist(left, right)
    assert gap < 1e-12, (left, right, gap)
    return gap


woven = source(
    "829f2b0c081369fdc9a30dec46e0dbf24bc50f3f",
    "docs/visual-witnesses/snail-weave/two-woven-turns.json",
)["state"]
first, following = woven["turns"]
start = first["cubical"]["frame"]
successor = following["cubical"]["frame"]
assert first["addresses"][1] == following["addresses"][0]
assert first["material"] == following["material"]
assert first["id"] != following["id"]
x, y, z = start["point"]
same([-z, y - .25, x], successor["point"])
for axis in ("radial", "tangent", "binormal"):
    x, y, z = start[axis]
    same([-z, y, x], successor[axis])

receipt = source(
    "97ad5fdae95c31c3a9f27b4bd3a296366c7e95f6",
    "docs/engineering/hardening-appliance-hallway/gobbs-recommissioned-readying/verification.json",
)["isolated"]["evidence"][0]["optical"]
for face in ("A", "B"):
    side = receipt[face]
    cut = side["incidence"]
    assert cut["inside"] and cut["parameter"] > 0
    same(cut["uv"], [.5, .5])
    hit = [origin + cut["parameter"] * step for origin, step in zip(side["eye"], side["direction"])]
    print(f"{face}: Eye-to-finite-Tail residual {same(hit, side['tail']):.3g}")

for field in ("eye", "tail"):
    x, y, z = receipt["A"][field]
    same([x + 3, z + 5.02, .4 - y], receipt["B"][field])

print("Woven shared departure, proper signed basis carry and reciprocal finite Eye incidence verified.")
