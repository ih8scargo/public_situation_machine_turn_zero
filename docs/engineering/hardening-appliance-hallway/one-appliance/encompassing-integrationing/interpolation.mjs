import assert from "node:assert/strict"
import {sevenAt} from "../../../../architecture/inspectioning/one-working-machine/seventeenth-d-material.mjs"

const witness = []
for (let i = 0; i <= 1024; i++) {
  const a = sevenAt(i / 1024)
  assert.equal(a.installedMotion, null)
  assert.ok(a.chordEdges.every(n => n > 0 && n <= 4 + 1e-12))
  assert.ok(a.rigidEdges.every(n => Math.abs(n - 4) < 1e-12))
  if (i % 256 === 0) witness.push({fraction: a.fraction, chordEdges: a.chordEdges, rigidEdges: a.rigidEdges})
}
assert.throws(() => sevenAt(-1e-9), RangeError)
assert.throws(() => sevenAt(1 + 1e-9), RangeError)
assert.deepEqual(sevenAt(0), sevenAt(0))
console.log(JSON.stringify({boundaries: [0, 1], sampleCount: 1025, witness, outsideRefused: true}, null, 2))
