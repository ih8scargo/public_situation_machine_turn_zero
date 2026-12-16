import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {readFileSync} from "node:fs"

const root = new URL("../../../../", import.meta.url)
const path = "docs/engineering/hardening-appliance-hallway/"
const archived = (commit, file) => JSON.parse(execFileSync("git", ["show", `${commit}:${path}${file}`],
  {cwd: root, encoding: "utf8"}))
const json = file => JSON.parse(readFileSync(new URL(file, root), "utf8"))
const add = (a, b) => a.map((x, i) => x + b[i])
const sub = (a, b) => a.map((x, i) => x - b[i])
const scale = (a, s) => a.map(x => x * s)
const dot = (a, b) => a.reduce((total, x, i) => total + x * b[i], 0)
const cross = ([x, y, z], [u, v, w]) => [y*w-z*v, z*u-x*w, x*v-y*u]
const norm = a => Math.hypot(...a)
const unit = a => scale(a, 1 / norm(a))
const near = (a, b) => assert.ok(Math.abs(a - b) < 1e-10, `${a} vs ${b}`)
const same = (a, b) => near(norm(sub(a, b)), 0)

const {chart} = json("priv/grounding/twentieth/lawful-relationings.json")
const fromBasis = (v, basis) => basis.map((_, i) =>
  basis.reduce((sum, axis, component) => sum + axis[i] * v[component], 0))
const toBasis = (v, basis) => basis.map(axis => dot(v, axis))
const directionB = v => fromBasis(v, chart.basis)
const pointB = p => add(chart.table, directionB(sub(p, chart.native)))
const pointA = p => add(chart.native, toBasis(sub(p, chart.table), chart.basis))

const screens = archived("4239eb7ab350f246c68757b7e92d20fa59e62211",
  "bill-nineteenth-cr056/screens-witness.json")
const twist = archived("6167f51d339917d943bf7f4957f1006118cec5b9",
  "bill-eighteenth-yellow-deconfliction/second-xt-correspondencing.json")
const [first, next] = screens.continuity.chronology
const {eyeA, directionA, successorCorners} = screens.continuity.incidence
const {center, corners, basis: [xt, yt, normal]} = twist.plane_a
assert.deepEqual(corners, successorCorners)
same(next.terminal, first.terminal)
same(next.terminal, center)
assert.deepEqual(next.predecessor.tail, first.terminal)
assert.equal(next.predecessor.turn, first.turn)
assert.equal(next.predecessor.material, first.material)
assert.deepEqual(next.authoredFile, first.authoredFile)
assert.notEqual(first.draft, next.draft)
assert.notEqual(first.road.registration, next.road.registration)
assert.equal(first.compiledMarks.count, 23)
assert.equal(next.compiledMarks.count, 50)
assert.equal(first.compiledMarks.markDerivedExtent, null)
assert.equal(next.compiledMarks.markDerivedExtent, null)
assert.deepEqual(first.road.interval, next.road.interval)
same(cross(xt, yt), normal)
near(dot(xt, yt), 0)

// The centered vertical signed line is stable in the /02 historical witness,
// while the facing basis turns. This comparison does not assign a mounted shaft.
same(first.basis[1], next.basis[1])
const frameTurn = Math.atan2(dot(cross(first.basis[0], next.basis[0]), yt),
  dot(first.basis[0], next.basis[0])) * 180 / Math.PI
near(frameTurn, next.bearing - first.bearing)
const carry = (v, source, receiver) => fromBasis(toBasis(v, source), receiver)
const centeredOffsets = [-2, 0, 2].map(station => scale(yt, station))
for (const offset of centeredOffsets) {
  const moved = carry(offset, first.basis, next.basis)
  same(moved, offset)
  same(carry(moved, next.basis, first.basis), offset)
}

const cornersB = corners.map(pointB)
const inverseResidual = Math.max(...cornersB.map((p, i) => norm(sub(pointA(p), corners[i]))))
near(inverseResidual, 0)
cornersB.forEach((p, i) => same(p, twist.corners_b[i]))

function finiteHit(origin, direction, face) {
  const [first, second, , last] = face
  const u = sub(second, first)
  const v = sub(last, first)
  const normal = unit(cross(u, v))
  const signed = dot(direction, normal)
  assert.ok(Math.abs(signed) > 1e-12)
  const parameter = dot(sub(first, origin), normal) / signed
  const point = add(origin, scale(direction, parameter))
  const local = sub(point, first)
  const uv = [dot(local, u) / dot(u, u), dot(local, v) / dot(v, v)]
  return {signed, parameter, uv, point, forwards: parameter >= 0,
    inside: uv.every(c => c >= -1e-10 && c <= 1 + 1e-10)}
}
const hitA = finiteHit(eyeA, directionA, corners)
const hitB = finiteHit(pointB(eyeA), directionB(directionA), cornersB)
same(hitA.point, next.terminal)
same(pointA(hitB.point), hitA.point)
near(hitA.signed, hitB.signed)
near(hitA.parameter, hitB.parameter)
assert.ok(hitA.forwards && hitA.inside && hitB.forwards && hitB.inside)
const back = finiteHit(eyeA, scale(directionA, -1), corners)
assert.ok(back.inside && !back.forwards)
const shifted = add(eyeA, scale(xt, 2.25))
const outside = finiteHit(shifted, directionA, corners)
const outsideB = finiteHit(pointB(shifted), directionB(directionA), cornersB)
assert.ok(outside.forwards && outsideB.forwards && !outside.inside && !outsideB.inside)
outside.uv.forEach((x, i) => near(x, outsideB.uv[i]))

// Compare identities from the public isolated receipt. No production selection
// or material operation is part of this replay.
const key = ({pocket, address, file, draft, turn, road}) => [pocket, address, file, draft, turn, road]
const filing = {pocket: next.pocket, address: next.address, file: next.authoredFile,
  draft: next.draft, turn: next.turn, road: next.road.registration}
assert.notDeepEqual(key({...filing, pocket: first.pocket.replace(/\/02$/, "/01")}), key(filing))
assert.notDeepEqual(key({...filing, turn: first.turn}), key(filing))
assert.notDeepEqual(key({...filing, address: [0.25, 0]}), key(filing))
assert.notDeepEqual(key({...filing, draft: first.draft}), key(filing))
assert.notDeepEqual(key({...filing, road: first.road.registration}), key(filing))

const chartWidths = [norm(sub(corners[1], corners[0])), norm(sub(corners[3], corners[0]))]
chartWidths.forEach(width => near(width, 4))
const [zero, foot, seat] = json("docs/architecture/inspectioning/machine-atlas/source-world.json").fixed.zero_one
near(norm(sub(foot, zero)), 1)
near(norm(sub(seat, foot)), 1)
const reservation = screens.continuity.custody[0].seventh
near(reservation.four.developed - reservation.three.reliable, reservation.available)
near(reservation.four.developed - reservation.remaining, reservation.four.return)
assert.equal(screens.continuity.fittedSegmentPinning, null)
console.log(JSON.stringify({centerA: center, centerB: pointB(center), chartWidths,
  inverseResidual, xtToXtA: xt, xtTowardYtA: yt, xtTowardYtB: directionB(yt), frameTurn,
  zero, foot, seat, forward: hitA, reverse: back, outside,
  reservation: {available: reservation.available, remaining: reservation.remaining},
  roadInterval: next.road.interval, distinctMarkCounts: [first.compiledMarks.count, next.compiledMarks.count]}, null, 2))
