import assert from "node:assert/strict"
import test from "node:test"
import {regardPinching} from "../../assets/js/pinching-workshop.js"
import {signedFive} from "../../assets/js/five-purchase-comparison.js"

const line = (id, from, toward) => ({id, from, toward, parameter:[0, 1]})
const source = {
  center:[0, 0, 0],
  affine:{native:[1, 2, 3], table:[4, 5, 6], basis:[[1, 0, 0], [0, 0, -1], [0, 1, 0]]},
  workshop:{
    lines:[line("X", [0, 0, 0], [1, 0, 0]), line("Y", [0, 1, 1], [1, 1, 2])],
    central_axis:[0, 0, 1], relative_axis:[1, 0, 0], relative_pivot:[0, 0, 0]
  }
}
const settings = {first:.25, second:.5, central:35, knuckle:-20, order:"ordered"}

test("the two filed points and PITTONING/Knuckle settings vary independently", () => {
  const shown = regardPinching(source, settings)
  assert.deepEqual(shown.readings[0].original, [.25, 0, 0])
  assert.deepEqual(shown.readings[1].original, [.5, 1, 1.5])
  for (const [key, unchanged] of [["first", 1], ["second", 0], ["knuckle", 0]]) {
    const changed = regardPinching(source, {...settings, [key]: .75})
    assert.deepEqual(changed.readings[unchanged], shown.readings[unchanged])
    assert.notDeepEqual(changed.readings[1 - unchanged].transformed, shown.readings[1 - unchanged].transformed)
  }
  const central = regardPinching(source, {...settings, central:-10})
  assert.notDeepEqual(central.from, shown.from)
  assert.notDeepEqual(central.toward, shown.toward)
  assert.ok(Math.abs(central.chord - shown.chord) < 1e-12)
  const reverse = regardPinching(source, {...settings, order:"reverse"})
  assert.deepEqual(reverse.from, shown.from)
  assert.notDeepEqual(reverse.toward, shown.toward)
  assert.ok(shown.orderGap > .01)
  assert.ok(reverse.inverseResidual < 1e-12 && shown.inverseResidual < 1e-12)
  const from = signedFive(source, shown.from, "B")
  const toward = signedFive(source, shown.toward, "B")
  const vector = signedFive(source, shown.displacement, "B", true)
  assert.ok(Math.max(...vector.map((value, index) => Math.abs(value - (toward[index] - from[index])))) < 1e-12)
})

test("coincident points have no direction and malformed line instructions refuse safely", () => {
  const coincident = structuredClone(source)
  coincident.workshop.lines[1] = line("Z", [0, 0, 0], [0, 1, 0])
  const zero = regardPinching(coincident, {...settings, first:0, second:0})
  assert.equal(zero.direction, null)
  assert.equal(zero.chord, 0)
  for (const invalid of [{first:1.1}, {second:NaN}, {central:Infinity}, {order:"roundabout"}]) {
    assert.ok(regardPinching(source, {...settings,...invalid}).refusal)
  }
  const invalidAxis = structuredClone(source)
  invalidAxis.workshop.relative_axis = [0, 0, 0]
  assert.ok(regardPinching(invalidAxis, settings).refusal)
  const badLine = structuredClone(source)
  badLine.workshop.lines[1].id = badLine.workshop.lines[0].id
  assert.ok(regardPinching(badLine, settings).refusal)
})
