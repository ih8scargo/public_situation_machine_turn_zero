import assert from "node:assert/strict"
import {readFileSync} from "node:fs"

const root = new URL("../../../../", import.meta.url)
const read = path => readFileSync(new URL(path, root), "utf8")
const json = path => JSON.parse(read(path))
const add = (a, b) => a.map((value, index) => value + b[index])
const subtract = (a, b) => a.map((value, index) => value - b[index])
const scale = (a, factor) => a.map(value => value * factor)
const dot = (a, b) => a.reduce((sum, value, index) => sum + value * b[index], 0)
const cross = ([x, y, z], [u, v, w]) => [y*w-z*v, z*u-x*w, x*v-y*u]
const norm = a => Math.hypot(...a)
const unit = a => scale(a, 1 / norm(a))
const near = (actual, expected) => assert.ok(Math.abs(actual - expected) < 1e-10, `${actual} vs ${expected}`)
const samePoint = (actual, expected) => near(norm(subtract(actual, expected)), 0)
const radians = degrees => degrees * Math.PI / 180

const surveyed = json("priv/grounding/twentieth/lawful-relationings.json")
const continued = json("priv/grounding/twentieth/continuing-relationings.json")
const twentieth = json("priv/grounding/twentieth/twentieth-c-relationings.json")
const {hips} = json("priv/grounding/eighteenth/civic-registration.json").registration
const {assembly, route} = json("docs/architecture/inspectioning/one-working-machine/operating-witness.json")
const seatSource = read("lib/public_situation_machine_turn_zero/architecture/seat_equalization.ex")
const [, cushionJson] = seatSource.match(/"cushionTrial" => (\[\[.*?\]\])/)
const [[left, bottom, far], [right, top, nearSide]] = JSON.parse(cushionJson)
const [needleBase, needleTip] = twentieth.tongue.needle.shaft
const sacral = surveyed.pivot
const foot = surveyed.groundward
const up = [0, 1, 0]
const across = [1, 0, 0]
const supportPins = [hips.left, hips.right, sacral]
const cushionFace = [[left, top, far], [right, top, far], [right, top, nearSide], [left, top, nearSide]]
const line = subtract(sacral, foot)
const t = (top - foot[1]) / line[1]
const center = add(foot, scale(line, t))
const axis = unit(subtract(route.valve, center))
const earlier = route.ribbon.find(section => section.id === "Mixing · ONWARD")
const flap = route.ribbon.find(section => section.id === "Groundward Selectioning Valve")
const valve = earlier.vertices.map((point, index) => {
  const next = flap.vertices[index]
  return add(point, scale(subtract(next, point), (route.valve[1] - point[1]) / (next[1] - point[1])))
})

function project(point, planePoint, normal, direction) {
  const incidence = dot(direction, normal)
  assert.ok(Math.abs(incidence) > 1e-12, "Projection axis is parallel to the plane")
  return add(point, scale(direction, dot(subtract(planePoint, point), normal) / incidence))
}

function edgeMeasurements(face, center, axis) {
  const [first, second, third] = face
  const normal = unit(cross(subtract(second, first), subtract(third, first)))
  const incidence = dot(axis, normal)
  assert.ok(Math.abs(incidence) > 1e-12, "No bounded oblique section at parallel incidence")
  return face.map((from, index) => {
    const toward = face[(index + 1) % face.length]
    const inward = unit(cross(normal, subtract(toward, from)))
    const distance = dot(subtract(center, from), inward)
    const factor = Math.hypot(1, dot(axis, inward) / incidence)
    return {distance, factor}
  })
}
const radius = Math.min(...[...edgeMeasurements(cushionFace, center, axis),
  ...edgeMeasurements(valve, route.valve, axis)].map(({distance, factor}) => distance / factor)) / 2
assert.ok(radius > 0)
const margins = (face, center, axis) =>
  edgeMeasurements(face, center, axis).map(({distance, factor}) => distance - radius * factor)
const triangle = supportPins.map(point => project(point, cushionFace[0], up, up))
const before = margins(triangle, center, axis)
const expectedMargins = [0.107568009, -0.029790189, -0.031351016]
expectedMargins.forEach((expected, index) =>
  assert.ok(Math.abs(before[index] - expected) < 5e-10))

function rotate(vector, axis, degrees) {
  const turn = radians(degrees)
  return add(add(scale(vector, Math.cos(turn)), scale(cross(axis, vector), Math.sin(turn))),
    scale(axis, dot(axis, vector) * (1 - Math.cos(turn))))
}

// A shared-center comparison uses the existing body-axis readings as controls.
// The source leaves their actual mounting and the second carried pivot locus open.
const {upper, lower} = continued.pivot
const first = vector => rotate(vector, upper.axis, upper.step)
const second = vector => rotate(vector, lower.axis, lower.step)
const ordered = vector => first(second(vector))
const reversed = vector => second(first(vector))
const undo = vector => rotate(rotate(vector, upper.axis, -upper.step), lower.axis, -lower.step)
const aroundSacral = (point, turn) => add(sacral, turn(subtract(point, sacral)))
const centroid = scale(triangle.reduce(add), 1 / triangle.length)
assert.ok(margins(triangle, centroid, axis).every(margin => margin > 0))
const phases = [first, ordered].map(turn => {
  const carry = point => aroundSacral(point, turn)
  const movedCenter = carry(center)
  const normal = turn(up)
  const carriedPins = supportPins.map(carry)
  const carried = carriedPins.map(point => project(point, carry(cushionFace[0]), normal, normal))
  const worldVertical = carriedPins.map(point => project(point, carry(cushionFace[0]), normal, up))
  const finite = margins(carried, movedCenter, turn(axis))
  finite.forEach((distance, index) => near(distance, before[index]))
  assert.ok(margins(carried, carry(centroid), turn(axis)).every(margin => margin > 0))
  return {center: movedCenter, normal, axis: turn(axis), supportMargins: finite,
    worldVerticalMargins: margins(worldVertical, movedCenter, turn(axis))}
})
assert.ok(phases[0].worldVerticalMargins.every(margin => margin > 0))
assert.ok(phases[1].worldVerticalMargins.some(margin => margin < 0))

const {native, table, basis} = surveyed.chart
const vectorB = vector => basis.map((_, index) =>
  basis.reduce((sum, axis, component) => sum + axis[index] * vector[component], 0))
const pointB = point => add(table, vectorB(subtract(point, native)))
const pointA = point => add(native, basis.map(axis => dot(axis, subtract(point, table))))
margins(triangle.map(pointB), pointB(center), vectorB(axis)).forEach((margin, index) =>
  near(margin, before[index]))
samePoint(pointA(pointB(aroundSacral(center, ordered))), aroundSacral(center, ordered))

const orderResidual = norm(subtract(aroundSacral(center, ordered), aroundSacral(center, reversed)))
assert.ok(orderResidual > 0.05)
const residual = Math.max(...[...triangle, center, route.valve].map(point =>
  norm(subtract(point, aroundSacral(aroundSacral(point, ordered), undo)))))
near(residual, 0)
samePoint(undo(ordered(axis)), axis)

const section = route.ribbon.at(-1)
const tableOffset = subtract(section.point, route.table.center)
const sectionOffsets = section.vertices.map(point => subtract(point, section.point))
const halfThicknesses = sectionOffsets.map(offset => dot(offset, section.up))
const acrossOffsets = sectionOffsets.map(offset => dot(offset, across))
halfThicknesses.forEach(offset => near(Math.abs(offset), .01))
acrossOffsets.forEach(offset => near(offset, 0))
samePoint(subtract(route.cobAtTable, section.point), up)
for (const key of ["point", "normal", "width", "up", "vertices"]) {
  assert.deepEqual(assembly.ribbon[48][key], route.ribbon[0][key])
}
near(tableOffset[0], .90)
const pitch = subtract(assembly.coil[0], assembly.coil[96])
samePoint(pitch, up)

const planOffset = [left - needleBase[0], 0, nearSide - needleBase[2]]
const [x, , z] = planOffset
const thickness = top - bottom
near(x / thickness, 2)
near(-z / thickness, 7)
near(norm(planOffset), thickness * Math.sqrt(53))
const bearing = Math.atan2(-x, -z) * 180 / Math.PI
assert.ok(bearing >= -27 && bearing <= 9 && bearing < -9)
const diagonal = [-z + x, -z - x]
const normalized = diagonal.map(span => span / Math.sqrt(2))
near(norm(normalized), norm(planOffset))
const shaftSpan = norm(subtract(needleTip, needleBase))
near(route.valve[1] - needleBase[1], -.01)
near(twentieth.tongue.pan.margin, -.15)
const valveOffset = subtract(route.valve, needleBase)
near(diagonal[1] - valveOffset[0], .01 + .01)
near(valveOffset[2], -diagonal[0])
assert.deepEqual([13 + 3, 2 * 13 + 6, 3 * 13 + 9], [16, 32, 48])

const footing = continued.foot
const [axleFrom, axleTo] = twentieth.tongue.axle
const axleDelta = subtract(axleTo, axleFrom)
samePoint(rotate(footing.delta, across, footing.phase), axleDelta)
const stations = [0, .5, 1].map(s => {
  const a = add(footing.native, scale(footing.delta, s))
  const b = add(axleFrom, rotate(subtract(a, footing.native), across, footing.phase))
  samePoint(b, add(axleFrom, scale(axleDelta, s)))
  samePoint(a, add(footing.native, rotate(subtract(b, axleFrom), across, -footing.phase)))
  return {s, footing: a, axle: b}
})

const bar = json("priv/grounding/eighteenth/configurationings.json").things.bar.paths[0]
const seamOrigin = twentieth.seam.halfSections[0].path[0]
const barPoint = add(bar[0], [0, sacral[1] - seamOrigin[1], 0])
const tablePivot = json("priv/grounding/eighteenth/responsive-registration.json").table.point
const barGap = norm(cross(subtract(sacral, barPoint), across))
const tableGap = norm(cross(subtract(sacral, tablePivot), across))
assert.ok(barGap > 2 && tableGap > 2)
const tableCarriedAxis = rotate(lower.axis, across, 90)

const sections = [...assembly.ribbon, ...route.ribbon.slice(1)]
assert.equal(sections.length, 85)
let limitingCorner = {advance: Infinity}
for (const [index, from] of sections.slice(0, -1).entries()) {
  const to = sections[index + 1]
  for (const [corner, vertex] of from.vertices.entries()) {
    const delta = subtract(to.vertices[corner], vertex)
    const advance = Math.min(dot(delta, from.normal), dot(delta, to.normal))
    if (advance < limitingCorner.advance) limitingCorner = {from: from.id, to: to.id, corner, advance}
  }
}
near(limitingCorner.advance, -.54)
assert.equal(limitingCorner.from, "Mixing · UPSTANDING")
assert.equal(limitingCorner.to, "RAIL coupling approach")

console.log(JSON.stringify({t, center, radius, before, phases, orderResidual, residual,
  tableOffset, halfThicknesses, acrossOffsets, pitch, shaftSpan, planOffset, bearing,
  barPoint, barGap, tablePivot, tableGap, tableCarriedAxis, limitingCorner,
  exactAcrossAtMinus16: (-z) * Math.tan(radians(16)), diagonal, normalized, valveOffset, stations}, null, 2))
