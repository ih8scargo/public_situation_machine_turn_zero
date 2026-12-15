"""Recompute fixture incidences from the pinned signed endpoints and native receiver."""
from pathlib import Path
import json
import math
import subprocess
import sys


def read(ref, path):
    return json.loads(subprocess.check_output(["git", "show", f"{ref}:{path}"]))


fitment = read("a7a1911ae5539c30d716bbf5dfd34d72f1ee0009",
               "docs/engineering/hardening-appliance-hallway/bill-eighteenth-cr008/evidence.json")
loom = read("7c6bfd600bc55bdc71ed0876b1c325594d32da9a",
            "docs/engineering/hardening-appliance-hallway/gobbs-cr006-semantical-loom/verification.json")
bounds = loom["signedDesktop02Operands"]["readingA"]["receiver"]["corners"]
axes = fitment["axesA"]
first_line = fitment["upThenOut"]["binding"]["prepared"]["line"]


def sub(a, b):
    return [x-y for x, y in zip(a, b, strict=True)]


def add(a, b):
    return [x+y for x, y in zip(a, b, strict=True)]


def scale(s, point):
    return [s*x for x in point]


def dot(a, b):
    return sum(x*y for x, y in zip(a, b, strict=True))


def cross(a, b):
    x, y, z = a
    u, v, w = b
    return [y*w-z*v, z*u-x*w, x*v-y*u]


def incidence(line):
    x, y = line
    base, right, _, top = bounds
    u, v = sub(right, base), sub(top, base)
    normal = cross(u, v)
    direction = sub(y, x)
    t = dot(normal, sub(base, x))/dot(normal, direction)
    offset = sub(add(x, scale(t, direction)), base)
    uv = [dot(offset, a)/dot(a, a) for a in [u, v]]
    return {"t": t, "uv": uv, "finite_hit": -1e-12 <= t <= 1+1e-12 and
            all(-1e-12 <= value <= 1+1e-12 for value in uv)}


result = {"source": "CR-008 isolated signed Road comparator", "original": incidence(first_line), "order": {}}
for name in ["upThenOut", "outThenUp"]:
    line = first_line
    witnessed = []
    for (action, amount), ground in zip(fitment[name]["order"], fitment[name]["steps"], strict=True):
        line = [add(point, scale(amount, axes[action])) for point in line]
        for computed, published in zip(line, ground["lineA"], strict=True):
            assert math.dist(computed, published) < 1e-12
        readback = incidence(line)
        assert abs(readback["t"] - ground["A"]["t"]) < 1e-12
        assert readback["finite_hit"] == (ground["A"]["in_closed_segment"] and ground["A"]["in_finite_receiver"])
        witnessed.append({"operation": action, "fixture_value": amount, "readback": readback})
    result["order"][name] = {"intermediate": witnessed, "final": line}

assert result["order"]["upThenOut"]["intermediate"][0]["readback"]["finite_hit"]
assert not result["order"]["outThenUp"]["intermediate"][0]["readback"]["finite_hit"]
result["finalMaxPointDifference"] = max(math.dist(a, b) for a, b in zip(
    result["order"]["upThenOut"]["final"], result["order"]["outThenUp"]["final"], strict=True))
assert result["finalMaxPointDifference"] < 1e-12
Path(sys.argv[1]).write_text(json.dumps(result, indent=2) + "\n")
