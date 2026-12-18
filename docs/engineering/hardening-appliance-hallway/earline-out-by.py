"""Run with python3 from the repository root."""

import json
import subprocess
from math import sin, cos
from math import dist, sqrt
from pathlib import Path

source = json.loads(
    Path("priv/grounding/twentieth/twentieth-c-relationings.json").read_text()
)
sections = list(source["seam"]["halfSections"])


def b(p):
    x, y, z = p
    return x + 3, z + 5.02, 0.4 - y


def a(p):
    x, y, z = p
    return x - 3, 0.4 - z, y - 5.02


voice = a((6, 2.063, -1.168))
start = sections[0]["path"][0]
assert start == [3, 2.4, -1]
r = sqrt(2)
y, z = [q - p for p, q in zip(voice, start)][1:]
for u, v in [(y, z), (z, y), (-y, -z)]:
    print(
        "A legs, D, radial excess, along, normal, signed excess, vector gap",
        u,
        v,
        dist((0, 0), (u, v)),
        dist((0, 0), (u, v)) - 1.5 * r,
        (u + v) / r,
        (v - u) / r,
        (v - u) / r - r / 2,
        dist((1, 1), (u, v)),
    )

js = """import {composeSeventeenthCQuarter as f} from './docs/architecture/inspectioning/one-working-machine/seventeenth-c-quarter.mjs';
console.log(JSON.stringify(f().arcs.towardHere))"""
arc = json.loads(subprocess.check_output(["node", "--input-type=module", "-e", js]))
c = arc["chart"]
sections += [{"path": arc["points"]}]
roots = []
s = 0
prev = start
for i, h in enumerate(sections):
    path = h["path"]
    if i == len(sections) - 1:
        assert abs(s - 2.5) < 1e-12
        s = 0
        prev = start
    assert prev == path[0]
    for j, (p, q) in enumerate(zip(path, path[1:])):
        assert dist(a(b(p)), p) < 1e-12
        length = dist(p, q)
        d = [(v - u) / length for u, v in zip(p, q)]
        k = sum((u - v) * w for u, v, w in zip(p, voice, d))
        disc = k * k + 2 - dist(p, voice) ** 2
        if disc >= 0:
            for t in (-k - sqrt(disc), -k + sqrt(disc)):
                if 0 <= t <= length:
                    hit = [u + t * w for u, w in zip(p, d)]
                    assert abs(dist(hit, voice) - r) < 1e-12
                    roots.append(s + t)
                    print("root", i, j, p, q, t / length, s + t, hit, b(hit))
        s += length
    prev = path[-1]
print("sample", s, prev, source["seam"]["totalSampleLength"])

assert len(roots) == 2 and abs(roots[0] - roots[1]) < 1e-12
assert abs(s - source["seam"]["totalSampleLength"]) < 1e-12


def point(t):
    x, y, z = c["center"]
    u, v = start[1] - y, start[2] - z
    return [x, y + u * cos(t) - v * sin(t), z + u * sin(t) + v * cos(t)]


assert (
    max(dist(point(i * c["sweep"] / 32), p) for i, p in enumerate(arc["points"]))
    < 1e-12
)
lo, hi = 0, c["sweep"]
for _ in range(60):
    mid = (lo + hi) / 2
    if dist(point(mid), voice) > r:
        lo = mid
    else:
        hi = mid
assert abs(dist(point(mid), voice) - r) < 1e-12
print(
    "circular crossing",
    mid * c["radius"],
    point(mid),
    "arc midpoint",
    point(c["sweep"] / 2),
)
print("reverse sample station", s - roots[1])

# Compare opposite signed rolls in each local frame. Basis vectors only.
for axis, across in [((1, 1, 1), (-1, 1, 0)), ((1, 1, -1), (-1, 0, -1))]:
    u = [x / r for x in across]
    w = [x / sqrt(3) for x in axis]
    v = [w[i - 2] * u[i - 1] - w[i - 1] * u[i - 2] for i in range(3)]

    def rolled(t):
        return [x * cos(t) + y * sin(t) for x, y in zip(u, v)]

    assert dist(rolled(c["sweep"]), rolled(-c["sweep"])) > 1.999999
    assert dist(rolled(2 * c["sweep"]), rolled(-2 * c["sweep"])) < 1e-12
    print("axis, +90, -90", w, v, [-x for x in v])
assert sections[:-1] == source["seam"]["halfSections"]
assert abs((z - y) / r - r / 2 - r / 16) < 1e-12
assert dist(source["direction"]["out"]["bearing"], [0, 1 / r, 1 / r]) < 1e-12
