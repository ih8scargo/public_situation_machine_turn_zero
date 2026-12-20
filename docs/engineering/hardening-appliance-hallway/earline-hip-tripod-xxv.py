"""From native root with Python 3, NumPy and Node supporting JSON imports."""
import json
import subprocess
from pathlib import Path
import numpy as np

base = Path("docs/architecture/inspectioning")
rest = json.loads((base / "gobs-bill-fourteen-seat/witness.json").read_text())["rest"]
op = json.loads((base / "one-working-machine/operating-witness.json").read_text())["datum"]
a = np.array
length = np.linalg.norm


def same(x, y):
    np.testing.assert_allclose(x, y, atol=1e-10, rtol=0)


def triangle(p):
    u, v = p[1:] - p[0]
    return [length(u), length(v), length(u-v), length(np.cross(u, v))/2]


frames = [a([rest["hips"]["left"][k], rest["hips"]["right"][k], rest["sacrum"][k]])
          for k in "AB"]
rotation = a([[1, 0, 0], [0, 0, 1], [0, -1, 0]])
same(np.linalg.det(rotation), 1)
same(frames[0] @ rotation.T + [3, 5.02, .4], frames[1])
same(triangle(frames[0]), triangle(frames[1]))
same(rest["seat"]["A"], op["seat"])
same(a(op["contact"])-frames[0][2], [0, 0, .085])
same(a(op["sacral"])-op["contact"], [0, .08, 0])
print("chord, side lengths, area", triangle(frames[0]))
print("overhead area", triangle(frames[0]*[1, 0, 1])[-1])
assert rest["mountedBinding"] is rest["mountedSupport"] is op["headZero"] is None

js = """
import {composeSeventeenthPurchase as f, evaluateSeventeenthPocketing as e}
from './docs/architecture/inspectioning/one-working-machine/seventeenth-purchase.mjs'
import assert from 'node:assert/strict'
const m=f(), q={u:.25,v:-.125}, sample=e(q)
const readings=m.footings.map(({id})=>['steady','xt','yt'].map(mode=>{
  const r=f({footing:id,mode})
  assert.deepEqual(r.body,m.body)
  assert.equal(r.lanterning.physicalRoll,0)
  assert.equal(r.lanterning.mount,false)
  return r.lanterning
}))
for(const change of [{u:.49},{half:[.06,.06]},{sourceId:m.crossing.id},{sourceRevision:'stale'}])
  assert.equal(e({...q,...change}).ok,false)
console.log(JSON.stringify([m.hereHere,m.crossing,m.optics.eye.point,m.reliable.pairs,readings,sample]))
"""
two, four, eye, axes, readings, sample = json.loads(subprocess.check_output(
    ["node", "--input-type=module", "-e", js]))
print("Eye minus operating Head", a(eye)-op["head"])
same(a(eye)-op["head"], [0, .03, .045])
for steady, xt, yt in readings:
    distance = length(a(eye)-two["center"])
    def angles(point):
        return np.degrees(np.arctan2(a(axes) @ (a(point)-two["center"]), distance))
    same(angles(two["center"]), [0, 0])
    same(steady["visible"], two["center"])
    pair = angles(steady["selected"]["contact"])
    same(pair, [xt["apparentValue"], yt["apparentValue"]])
    for axis, value, reading in zip(axes, pair, [xt, yt]):
        same(a(two["center"]) + a(axis)*distance*np.tan(np.radians(value)), reading["visible"])
    corners = a([angles(p) for p in steady["selected"]["platform"]])
    print(steady["selected"]["id"], pair, corners.min(0), corners.max(0))

assert sample["ok"] and not sample["physicalCarrierQualified"]
assert sample["receipt"] is None and not sample["acquired"]
assert (sample["sourceId"], sample["sourceRevision"], sample["receivingId"]) == (
    two["id"], two["revision"], four["id"])


def local(frame, points):
    basis = a(frame["basis"])
    same(np.linalg.det(basis), 1)
    return (a(points)-frame["center"]) @ basis.T


for frame, width in [(two, 2), (four, 4)]:
    same(local(frame, frame["corners"]), a([[-1,-1,0],[1,-1,0],[1,1,0],[-1,1,0]])*width/2)
uv = local(two, sample["sourceFootprint"])
same(uv.mean(0), [.25, -.125, 0])
out = local(four, sample["receivingFootprint"])
same(uv, out)
same(out @ a(two["basis"]) + two["center"], sample["sourceFootprint"])
for wrong in [out[::-1], out*2, out*[-1,1,1], out[:, [1,0,2]]]:
    assert not np.allclose(uv, wrong)
print("native reservation", sample["sourcePoint"], sample["receivingPoint"], sample["margin"])

# Compare the receiving frame with the ordered native Stage Apron, including its hinge.
screens = json.loads(Path("priv/grounding/eighteenth/responsive-registration.json").read_text())["screens"]
same(four["corners"], screens["apron"])
same(screens["hinge"], four["corners"][2:][::-1])
assert screens["mounted"] is None
for turn in [np.pi/4, np.pi/2]:
    c, s = np.cos(turn), np.sin(turn)
    rot = a([[c,-s,0],[s,c,0],[0,0,1]])
    corner = a([1.,1.,0.])
    same(length(rot @ corner), np.sqrt(2))
    same(rot.T @ rot @ corner, corner)
    print("local corner", np.degrees(turn), rot @ corner)
