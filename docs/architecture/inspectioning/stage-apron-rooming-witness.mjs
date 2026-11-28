// Read-only comparison of the standing model and the existing Coming Aboard fold.
import assert from "node:assert/strict"
import {compose} from "../../../assets/js/workshop/coming_aboard_composition.js"
import {framingWitness} from "../../../assets/js/workshop/floatationing/aperture.js"
import {add, cross, dot, scale, subtract, unit} from "../../../assets/js/workshop/floatationing/renderer.js"

const url = process.argv[2] ?? "http://127.0.0.1:4192/workshop/diorama-at-rest"
const response = await fetch(url)
assert.equal(response.status, 200)
const page = await response.text()
const decode = text => text.replace(/&(quot|amp|lt|gt|#39|#34);/g,
  (_, code) => ({quot: '"', amp: '&', lt: '<', gt: '>', '#39': "'", '#34': '"'})[code])
function payload(name) {
  const value = page.match(new RegExp(`data-${name}="([^"]*)"`))
  assert.ok(value, name)
  return JSON.parse(decode(value[1]))
}

const world = payload("world")
const comparison = payload("comparisons")
const framing = framingWitness(world, comparison)
const seat = world.fixed.zero_one[2]
const zero = world.fixed.zero_one[0]
const eye = world.cab.eye
const table = [6, 3, -2]
const up = [0, 1, 0]
const seatTable = subtract(table, seat)
const horizontal = unit([seatTable[0], 0, seatTable[2]])
const planeNormal = unit(cross(horizontal, up))
const sailZ = -3.49
const directionToZero = subtract(zero, eye)
const sailParameterOnEyeToZero = (sailZ - eye[2]) / directionToZero[2]
const fold = Array.from({length: 5}, (_, i) => {
  const t = i / 4
  const stock = compose([1, 1, t])
  return {t, tip: stock.flap[1], hinge: stock.diagonal,
    invariantLineTip: stock.line.at(-1)}
})
assert.ok(fold.every(record => Math.abs(record.tip[0] + record.tip[1] - 1) < 1e-12))
assert.ok(fold.slice(1).every((row, i) => row.tip[2] < fold[i].tip[2]))
assert.ok(fold.every(row => Math.abs(Math.hypot(...subtract(row.tip, [.5, .5, 0])) - Math.SQRT1_2) < 1e-12))
const midpoint = scale(add(...world.eight.bounds), .5)
const width = subtract(world.eight.bounds[1], world.eight.bounds[0])
const divisions = width.map(d => [d / 2, d / 2])
const pan = world.stock.find(record => record.id === "cb:seat")
const surveyedPanTop = Math.max(...pan.faces.flat().map(point => point[1]))
const seatLock = {
  candidatePlaneAtSeat: {origin: seat, normal: [0, -1, 0]},
  surveyedPanTop, retainedGroundY: world.coordinates.ground_y,
  idealDownFromTwo: {toSeat: eye[1] - seat[1], toPanTop: eye[1] - surveyedPanTop,
    toGround: eye[1] - world.coordinates.ground_y},
  qualifyingNote: "Seat-level hypothesis using horizontal orientation for comparison. Digital LOCK and physical mounting are unproved."
}
const chart = {
  seat, eye, zero, table, seatToTable: seatTable,
  verticalSurveyPlaneThroughSeatAndTable: {normal: planeNormal, origin: seat},
  normalDotEyeOffset: dot(planeNormal, subtract(eye, seat)),
  signedInPlaneForward: {zero: dot(horizontal, directionToZero),
    aperture: world.cab.aperture.z.map(z => dot(horizontal, [0, 0, z - eye[2]])),
    sail: dot(horizontal, [0, 0, sailZ - eye[2]])},
  sailParameterOnEyeToZero, eyeToZeroLineOnSailPlane: add(eye, scale(directionToZero, sailParameterOnEyeToZero))
}
console.log(JSON.stringify({
  scope: "Repository specimens and the served World. Fold values are in drawing units. No mounted Stage Apron or consequential turn.",
  worldDigest: world.digest, rigidSixDigest: world.six.digest, frozenPoseDigest: comparison.frozen_pose.digest,
  counts: {rail: world.rail.samples.length, letters: world.bunting.curvature.letters.length,
    eighthFacets: world.facets.length, eightAddresses: world.eight.address_count},
  eight: {bounds: world.eight.bounds, midpoint, divisions},
  six: {bounds: world.six.bounds, extents: subtract(world.six.bounds[1], world.six.bounds[0])},
  fold, standing: chart, seatLock,
  framing: {origin: framing.one, end: framing.end, normal: framing.normal, out: framing.out,
    signedDegrees: framing.signedDegrees, extent: framing.extent, acquiredFootings: framing.acquiredFootings,
    ceiling: framing.ceiling, eligibility: framing.eligibility}
}, null, 2))
