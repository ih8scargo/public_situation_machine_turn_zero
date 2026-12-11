import assert from "node:assert/strict"
import "./registration.js"
import {atAngle, chartPoint, elect, frameFor, length, minus, opening, move, sphereClearance} from "./model.mjs"

const native = globalThis.docentNative
const near = (value, expected) => assert.ok(Math.abs(value - expected) < 1e-10,
  `${value} differs from ${expected}`)

assert.equal(native.cards.length, 10)
assert.equal(new Set(native.cards.flatMap(card => [card.a.id, card.b.id])).size, 20)
for (const {native_half: [from, toward]} of native.cards) near(length(minus(toward, from)), .5)

const comparisons = [1, 3, 6].map(card => {
  const frame = frameFor(native, card)
  const meeting = atAngle(frame, 0).point
  const opposite = atAngle(frame, 180).point
  near(length(minus(meeting, opposite)), 1)

  const bearings = [-180, -45, 0, 45, 180].map(angle => {
    const {point, tangent} = atAngle(frame, angle)
    const b = chartPoint(point, native.chart, "B")
    const returned = chartPoint(b, native.chart, "B", true)
    const inverseResidual = length(minus(returned, point))
    near(length(minus(point, frame.center)), .5)
    near(length(tangent), 1)
    near(inverseResidual, 0)
    return {angle, a: point, b, inverseResidual}
  })

  for (const sign of [-1, 1]) {
    const held = {...opening(), card, held: true}
    const released = move(move(move(held, sign * 45), sign * 180), 0)
    near(released.directed, 0)
    near(released.developed, Math.PI)
  }
  return {card, center: frame.center, meeting, opposite, bearings}
})

const [seat] = comparisons
const eyeMargin = length(minus(seat.meeting, native.seated_eye)) - native.globe.radius
const axleMargin = sphereClearance(seat.opposite, native.globe.radius, native.geometry.seat.shapes[2].points)
near(eyeMargin, -.06)
near(axleMargin, -.19)

const prior = move({...opening(), card: 3, side: "B", held: true}, -45)
const next = elect(native, prior, 1)
assert.deepEqual(next.preceding, {
  card: 3,
  side: "B",
  angle: -45,
  source: native.cards[3].b.id,
  center: frameFor(native, 3).center,
  point: atAngle(frameFor(native, 3), -45).point,
  directed: prior.directed,
  developed: prior.developed
})

console.log(JSON.stringify({
  operandBuild: native.build,
  filedCardPairs: native.cards.length,
  comparisons,
  seatEyeMargin: eyeMargin,
  seatAxleMargin: axleMargin,
  roundTripDeveloped: Math.PI,
  retainedPrecedingRegard: next.preceding
}, null, 2))
