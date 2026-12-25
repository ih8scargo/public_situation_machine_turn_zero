import {test} from "node:test"
import assert from "node:assert/strict"
import {poseFive, signedFive} from "../../assets/js/five-purchase-comparison.js"

const source = {
  center:[0,0,0], corners:[[0,-1,0],[2,-1,0],[2,1,0],[0,1,0]],
  basis:{normal:[0,0,1],u:[1,0,0],v:[0,1,0]},
  points:[{point:[1,0,0]},{point:[1,1,0]}],
  affine:{native:[0,0,0],table:[3,5.02,.4],basis:[[1,0,0],[0,0,-1],[0,1,0]]}
}

test("independent local settings hold the center, carry the relative pivot and reverse exactly", () => {
  const central = poseFive(source,35,-20,"central")
  const knuckle = poseFive(source,35,-20,"knuckle")
  const ordered = poseFive(source,35,-20,"ordered")
  const reverse = poseFive(source,35,-20,"reverse")
  assert.equal(central.q2,0)
  assert.equal(knuckle.q1,0)
  assert.deepEqual(ordered.relativePivot,central.relativePivot)
  assert.deepEqual(knuckle.points[0],source.points[0].point)
  assert.deepEqual(ordered.center,source.center)
  assert.notDeepEqual(ordered.points[1],central.points[1])
  assert.notDeepEqual(ordered.points,reverse.points)
  assert.ok(ordered.gapFromOtherOrder > 0)
  assert.ok(ordered.inverseResidual < 1e-12)
  assert.ok(reverse.inverseResidual < 1e-12)
  assert.ok(Math.abs(ordered.chord - 1) < 1e-12)
  assert.deepEqual(poseFive(source,0,0,"original").corners,source.corners)
})

test("points and vectors have separate signed mapping and invalid comparisons refuse", () => {
  assert.deepEqual(signedFive(source,[1,0,0],"B"),[4,5.02,.4])
  assert.deepEqual(signedFive(source,[0,1,0],"B",true),[0,0,-1])
  assert.throws(() => signedFive(source,[0,1,0],"C"),RangeError)
  assert.match(poseFive(source,181,0,"central").refusal,/angles/)
  assert.match(poseFive(source,0,NaN,"knuckle").refusal,/angles/)
  assert.match(poseFive(source,0,0,"different").refusal,/order/)
})
