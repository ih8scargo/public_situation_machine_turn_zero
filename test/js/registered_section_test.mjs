import assert from "node:assert/strict"
import test from "node:test"
import {sectionPlane} from "../../docs/architecture/inspectioning/one-working-machine/registered-section.mjs"

test("the signed cut retains both original endpoint orders across approach and reversal", () => {
  const start = Object.freeze([0, 0, 4])
  const end = Object.freeze([8, 4, 0])
  const split = [3, 1.5, 2.5]

  const down = sectionPlane("x", 3, "negative")
  const up = sectionPlane("x", 3, "positive")
  assert.deepEqual(down.segment(start, end), [start, split])
  assert.deepEqual(down.segment(end, start), [split, start])
  assert.deepEqual(up.segment(start, end), [split, end])
  assert.deepEqual(up.segment(end, start), [end, split])
  assert.equal(up.segment(start, [1, 0, 0]), null)
  assert.equal(down.segment([6, 1, 3], end), null)
})

test("the World cut preserves authored face data and refuses a substituted axis", () => {
  const face = Object.freeze([
    Object.freeze([0, 0, 0]), Object.freeze([4, 0, 0]),
    Object.freeze([4, 4, 0]), Object.freeze([0, 4, 0]),
  ])
  const cut = sectionPlane("y", 2, "positive")
  const clipped = cut.face(face)
  assert.deepEqual(clipped, [[4,2,0],face[2],face[3],[0,2,0]])
  assert.notDeepEqual(sectionPlane("x", 2, "positive").face(face), clipped)
  assert.equal(sectionPlane("z", 1, "positive").face(face).length, 0)
  assert.equal(sectionPlane("z", 0, "negative").face(face), face)
  assert.equal(sectionPlane("seat", 2, "positive"), null)
  assert.equal(sectionPlane("x", NaN, "positive"), null)
})
