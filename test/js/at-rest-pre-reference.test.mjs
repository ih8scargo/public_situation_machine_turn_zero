import assert from "node:assert/strict"
import {test} from "node:test"
import {comparePreReference} from "../../assets/js/at-rest-pre-reference.mjs"

const tail = [.0375, -.020, 0]
const course = {
  tail, folded_tail:[2.0375, 1.98, .001],
  samples: [0, .5, 1].map(fraction => {
    const head = [.075, -.025 + fraction * (.025 - .075 * 7 / 23), 0]
    return {head, folded_head:[2 + head[0], 2 + head[1], .005 + fraction / 100]}
  })
}
const near = (actual, expected, tolerance = 1e-9) => assert.ok(Math.abs(actual - expected) < tolerance)

test("the original native gap shrinks while its flat display gap grows, with exact reverse order", () => {
  const forward = [0, 1, 2].map(index => comparePreReference(course,{index}))
  near(forward[0].originTailPixels, 1.232135, 0.000001)
  near(forward[0].gapPixels, 1.324398, 0.000001)
  near(forward[2].gapPixels, 1.350093, 0.000001)
  assert.ok(forward[2].gapPixels > forward[0].gapPixels)
  for (const row of forward) near(row.directError, 0)
  assert.deepEqual(comparePreReference(course,{index:4}).head, forward[0].head)
  assert.deepEqual(comparePreReference(course,{index:3}).head, forward[1].head)
})

test("a display edge never supplies the intended point, and a singular map supplies no inverse", () => {
  const a = comparePreReference(course,{index:2, limit:true})
  assert.equal(a.visible.face, "right")
  assert.ok(a.remaining[0] > 0)
  assert.ok(a.cumulativeError > 0.01)
  assert.ok(a.wrongOrder > 0.001)
  near(a.directError, 0)
  const b = comparePreReference(course,{index:2, limit:true, view:"reciprocal"})
  assert.equal(b.visible.face, "left")
  assert.deepEqual(a.head,b.head)
  const folded = comparePreReference(course,{index:2, view:"folded", zoom:2})
  near(folded.directError,0)
  assert.equal(folded.returned[2],course.samples[2].folded_head[2])
  const collapsed = comparePreReference(course,{zoom:0})
  assert.equal(collapsed.bearing,null)
  assert.equal(collapsed.returned,null)
})
