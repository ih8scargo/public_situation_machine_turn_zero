import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"
import {
  addressAt, appoint, cameraFor, choosePocket, comeAboard, currentTerm, fashion, pick, pocket,
  prepare, project, reference, regard, reregard, sources, start, takeNeedle,
} from "./model.mjs"
import {innerRibbon, profile, sourceLength} from "./footing-geometry.mjs"
import {
  acquireFooting, compareNextStock, composedAtRest, createInnerPocket, inspectCeiling,
  qualifyEntry, stageFooting, stepFrame, witnessPassage,
} from "./restep.mjs"

const root = new URL("../../../../../../../", import.meta.url)
const entries = await Promise.all(Object.entries(sources).map(async ([key, path]) =>
  [key, JSON.parse(await readFile(new URL(path, root), "utf8"))]))
const documents = Object.fromEntries(entries)
const geometry = prepare(documents, {minLevel: -2})
const close = (actual, expected, tolerance = 1e-9) => assert.ok(Math.abs(actual - expected) < tolerance, actual + " vs. " + expected)
const authority = witness => {
  assert.equal(witness.actualAcquired, false)
  assert.equal(witness.actualAcquisitionDelta, 0)
  assert.equal(witness.receipt, null)
  assert.equal(witness.payout, null)
}

assert.deepEqual(geometry.levels, [-2, -1, 0, 1, 2])
assert.equal(geometry.addresses.length, 40)
for (const level of geometry.levels) {
  assert.equal(geometry.addresses.filter(address => address.turn === level).length, 8)
  for (let ordinal = 0; ordinal < 8; ordinal++) {
    const address = addressAt(geometry, level * 8 + ordinal)
    close(address.helicalPoint[1], level + ordinal / 8 - 1)
    const target = pocket(geometry, address.index)
    const camera = cameraFor(geometry, address.index)
    for (const size of [320, 600, 1040]) {
      const pixel = project(target.center, camera, size)
      assert.equal(pick(camera, [target], pixel.x + 4, pixel.y - 3, size).target.key, target.key)
    }
  }
}
assert.equal(addressAt(geometry, -8).support, "periodic PRETEND continuation")
assert.equal(addressAt(geometry, -4).sourceSample, 144)
assert.deepEqual(addressAt(geometry, -4).helicalPoint, documents.operating.assembly.coil[144])
assert.equal(addressAt(geometry, -4).support, "native sample")
assert.equal(addressAt(geometry, 0).key, "rooming:pretend/01")
assert.equal(addressAt(geometry, 8).key, "rooming:pretend/09")
assert.deepEqual([1, 2, 3].map(n => sourceLength(n).toFixed(6)), ["5.721096", "6.729213", "7.296457"])

const atRest = composedAtRest(start(), geometry)
const initial = atRest.framework.registers
assert.equal(initial.capacity, 2)
assert.deepEqual(initial.sourceSlots.map(slot => slot.station), [12, 24])
assert.equal(atRest.framework.footings.length, 0)
assert.deepEqual(atRest.towardStanding, {})
assert.deepEqual(atRest.grounding, {})
assert.equal(initial.standing.circle.length, 8)
assert.deepEqual(initial.standing.center, [3, 0, -3])
assert.deepEqual(initial.here.dimensions, [4, 4])
assert.deepEqual(initial.next.signedOffset, [0, 1, 1])
assert.equal(initial.next.signedTurn, -90)
assert.deepEqual(initial.whole.inauguralApproach, [[3, 0, 0], [3, 3, 0]])
assert.equal(initial.whole.closureRise, 6)
assert.equal(initial.ceiling.arrived, false)
assert.notEqual(initial.ceiling.id, initial.entry.id)
assert.notDeepEqual(initial.ceiling.normal, initial.entry.normal)
assert.equal(atRest.framework.entry, null)
assert.ok(atRest.framework.material.leftGap > 0 && atRest.framework.material.rightGap > 0)
assert.equal(atRest.framework.material.compact.reservation.source_identity, "doorway:letter-R")
assert.equal(atRest.framework.material.compact.resolvedWouldHit, true)
assert.equal(atRest.framework.material.earlierClosure.finalTail, null)
assert.equal(stepFrame(atRest, geometry).framework.result.status, "REFUSED")

const rootPocket = pocket(geometry, 0)
const begin = (state, target, text) => fashion(takeNeedle(state, target), text)
const state = appoint(choosePocket(comeAboard(atRest), rootPocket), rootPocket)
const staged = stageFooting(begin(state, rootPocket, "ROOM"), geometry)
assert.equal(staged.framework.footings.length, 0)
assert.equal(staged.framework.trial.footing.localFolding.inheritedStation, 12)
const revisedAfterPreview = fashion(staged, "ROO")
assert.equal(acquireFooting(revisedAfterPreview).framework.result.status, "REFUSED")

const one = acquireFooting(staged)
assert.equal(one.framework.footings.length, 1)
assert.equal(one.framework.registers, initial)
assert.match(inspectCeiling(one).framework.result.message, /at least TWO/)
assert.match(stepFrame(one, geometry).framework.result.message, /minimum TWO/)
const firstFoot = one.framework.footings[0]
assert.deepEqual(firstFoot.continuity.marks, ["r1", "o1", "o2", "m1"])
assert.equal(firstFoot.continuity.chair, "rooming:pretend/01/chair/1")
assert.equal(firstFoot.material, "room-string/1")
assert.deepEqual(firstFoot.extent.head.point, rootPocket.center)
close(firstFoot.extent.interimTail.distance, 1.5 + Math.hypot(.18, .14))
assert.equal(firstFoot.extent.pointer.exactReference, firstFoot.extent.id)
assert.equal(one.framework.ribbon.feed.incidence.admitted, true)
close(one.framework.ribbon.feed.margins[0], .01)
close(one.framework.ribbon.feed.margins[1], .05)
assert.deepEqual(one.framework.ribbon.occupiedProfile, profile)
authority(firstFoot)

function selectNext(state, mode) {
  const appointed = createInnerPocket(state, geometry, mode)
  return [appointed, appointed.grounding[appointed.view.pocket]]
}
function addFooting(state, mode, words) {
  const [appointed, target] = selectNext(state, mode)
  return acquireFooting(stageFooting(begin(appointed, target, words), geometry))
}
const sideMinimum = addFooting(one, "adjacent", "SECOND")
assert.equal(sideMinimum.framework.footings.length, 2)
assert.equal(sideMinimum.framework.footings[1].pocket, "rooming:pretend/01/pocketing/02")
assert.equal(sideMinimum.framework.footings[1].parent, null)
assert.equal(sideMinimum.framework.registers, initial)
assert.deepEqual(sideMinimum.framework.ribbon.bands.map(band => band.heights), [[.10, 1.55], [1.55, 2.275]])

const two = addFooting(one, "within", "SECOND")
const [original, nested] = two.framework.footings
assert.equal(two.framework.footings.length, 2)
assert.equal(two.framework.frameIndex, 0)
assert.equal(two.framework.registers, initial)
assert.equal(two.framework.ceiling, null)
assert.equal(two.framework.passage, null)
assert.equal(two.framework.entry, null)
assert.deepEqual(two.framework.history, [])
assert.equal(original, firstFoot)
assert.equal(nested.parent, rootPocket.key)
assert.equal(nested.extent.head.point, rootPocket.center)
assert.deepEqual(nested.localFolding, {from: 1, toward: 2, phaseOffsetDegrees: -45, inheritedStation: 24})
assert.match(stepFrame(two, geometry).framework.result.message, /entry condition is unsatisfied/)
const ceiling = inspectCeiling(two)
assert.equal(ceiling.framework.ceiling.id, initial.ceiling.id)
assert.equal(ceiling.framework.ceiling.arrived, false)
assert.equal(qualifyEntry(ceiling).framework.result.status, "REFUSED")
const prepareEntry = state => qualifyEntry(witnessPassage(inspectCeiling(state)))
const ready = prepareEntry(two)
assert.equal(ready.framework.entry.id, initial.entry.id)
assert.equal(ready.framework.entry.acquired, false)
assert.equal(ready.framework.frameIndex, 0)
assert.equal(ready.framework.history.length, 0)
const short = stepFrame(ready, geometry)
assert.equal(short.framework.frameIndex, 1)
assert.equal(short.framework.registers.capacity, 2)
assert.deepEqual(short.framework.registers.sourceSlots.map(slot => slot.station), [36, 48])
assert.equal(short.framework.registers.current.frame, initial.next.frame)
assert.equal(short.framework.registers.next.frame, documents.operating.assembly.frames[2])
assert.equal(short.framework.history[0].footings, two.framework.footings)
assert.equal(short.framework.footings.length, 0)
assert.equal(short.framework.entry, null)
assert.equal(short.cob.ready, true)
authority(short.framework.history[0])

const [appointed, deeper] = selectNext(ready, "within")
const held = stageFooting(begin(appointed, deeper, "THIRD"), geometry)
assert.equal(deeper.parent, nested.pocket)
assert.equal(deeper.depth, 2)
const heldTerm = currentTerm(held)
const away = reference(regard(regard(held, geometry, 1), geometry, -12), 2, geometry)
assert.equal(away.framework, held.framework)
assert.equal(away.grounding, held.grounding)
assert.equal(away.towardStanding, held.towardStanding)
assert.equal(currentTerm(away), heldTerm)
assert.equal(away.view.index, -12)
assert.equal(away.view.reference, 2)
assert.equal(acquireFooting(away).framework.result.status, "REFUSED")
const returnToNested = reregard(away, geometry, deeper.key)
assert.equal(returnToNested.view.index, 0)
assert.equal(currentTerm(returnToNested).extent, heldTerm.extent)
assert.equal(currentTerm(returnToNested).extent.pointer, heldTerm.extent.pointer)
const three = acquireFooting(returnToNested)
assert.equal(three.framework.footings.length, 3)
assert.equal(three.framework.entry, null)
assert.equal(three.framework.registers.next.bearing, initial.next.bearing)
assert.notDeepEqual(three.framework.ribbon.bands.find(band => band.id === firstFoot.id).heights,
  two.framework.ribbon.bands.find(band => band.id === firstFoot.id).heights)
assert.equal(three.framework.footings[2].localFolding.inheritedStation, null)
const four = addFooting(three, "adjacent", "FOURTH")
const side = four.grounding[four.framework.footings[3].pocket]
assert.equal(side.adjacentTo, rootPocket.key)
assert.equal(side.parent, undefined)
assert.notEqual(side.key, deeper.key)
close(side.distance, firstFoot.extent.interimTail.distance + 1.5)
const five = addFooting(four, "within", "FIFTH")
assert.equal(five.framework.footings.length, 5)
assert.equal(five.framework.frameIndex, 0)
assert.equal(five.framework.registers, initial)
assert.equal(five.framework.registers.next.bearing, initial.next.bearing)
assert.equal(five.framework.footings[4].outerRoomingLevel, 0)
assert.equal(five.framework.footings[4].localFolding.toward, 5)
for (const [i, band] of five.framework.ribbon.bands.entries()) {
  const footing = five.framework.footings.at(-1 - i)
  close(Math.hypot(.75 * (band.angle[1] - band.angle[0]), band.heights[1] - band.heights[0]), footing.length)
  assert.deepEqual(band.sourceInterval, footing.sourceInterval)
  assert.equal(band.id, footing.id)
  assert.ok(band.heights[1] < 3)
  assert.ok(band.curvatureRadius > .75)
  if (i > 0) {
    const previous = five.framework.ribbon.bands[i - 1]
    const currentSection = band.sections[0]
    const previousSection = previous.sections.at(-1)
    previousSection.point.forEach((coordinate, axis) => close(coordinate, currentSection.point[axis]))
    previousSection.corners.forEach((corner, index) => corner.forEach((coordinate, axis) =>
      close(coordinate, currentSection.corners[index][axis])))
  }
}
const [across, vertical, depth] = five.framework.ribbon.containment
assert.ok(across[0] >= -2 && across[1] <= 2)
assert.ok(vertical[0] >= 0 && vertical[1] <= 4)
assert.ok(depth[0] >= 0 && depth[1] <= 4)
assert.notEqual(five.framework.ribbon.bands.at(-1).curvatureRadius, one.framework.ribbon.bands[0].curvatureRadius)
close(five.framework.ribbon.overpass.clearance, .034656, .000001)
assert.equal(five.framework.ribbon.supply.actualAvailableLength, null)
const halfway = innerRibbon(five.framework.footings, initial, .5)
assert.equal(halfway.bands.length, 5)
assert.equal(halfway.bands.find(band => band.id === firstFoot.id).length, firstFoot.length)
assert.equal(halfway.bands[0].length, five.framework.footings.at(-1).length / 2)
close(halfway.supply.deployedLength + halfway.supply.remainingAtFeed, halfway.supply.trialLength)
assert.notDeepEqual(halfway.bands.find(band => band.id === firstFoot.id).heights,
  five.framework.ribbon.bands.find(band => band.id === firstFoot.id).heights)
for (const station of five.framework.ribbon.sweep.stations) {
  close(station.deployedLength + station.remainingAtFeed, five.framework.ribbon.supply.trialLength)
  assert.equal(station.overlap, false)
}
const probe = compareNextStock(five)
assert.equal(probe.framework.result.status, "REFUSED")
assert.equal(probe.framework.probe.overpass.overlap, true)
close(probe.framework.probe.overpass.clearance, -.002676, .000001)
assert.equal(probe.framework.probe.sweep.firstRefusal.progress, 15 / 16)
assert.equal(probe.framework.probe.sweep.firstRefusal.first.id, firstFoot.id)
assert.equal(probe.framework.probe.sweep.firstRefusal.second.id, firstFoot.id)
assert.equal(probe.framework.ribbon, five.framework.ribbon)
assert.equal(probe.towardStanding, five.towardStanding)
const [candidate, sixth] = selectNext(five, "within")
const blocked = stageFooting(begin(candidate, sixth, "SIXTH"), geometry)
assert.equal(blocked.framework.result.status, "REFUSED")
assert.equal(acquireFooting(blocked).framework.ribbon, five.framework.ribbon)
assert.equal(blocked.framework.registers, initial)
const long = stepFrame(prepareEntry(probe), geometry)
assert.equal(long.framework.frameIndex, short.framework.frameIndex)
assert.equal(long.framework.registers.current.frame, short.framework.registers.current.frame)
assert.equal(long.framework.history[0].footings.length, 5)
assert.notEqual(long.framework.history[0].deformation, short.framework.history[0].deformation)
assert.equal(long.framework.history[0].footings[0], short.framework.history[0].footings[0])
assert.equal(long.framework.history[0].footings[1], short.framework.history[0].footings[1])
authority(long.framework.history[0])
assert.equal(long.towardStanding[rootPocket.key].terms[0].receipt, null)
const framingFile = new URL("priv/grounding/twenty-fifth/closing-framing.json", root)
if (process.argv.some(value => ["--closing-record", "--verify-closing-record"].includes(value))) {
  const acquired = short.framework.history[0]
  const closure = acquired.entry.closure
  const record = {
    source: "follow-the-material/steering/verify-restep.mjs",
    from: acquired.from,
    toward: acquired.toward,
    next: short.framework.registers.current.id,
    closure: {source: closure.source, floor: closure.from, ceiling: closure.toward, extent: closure.measured},
    footings: acquired.footings.map(footing => ({id: footing.id, station: footing.localFolding.inheritedStation})),
    exit: acquired.passage.scope,
    entry: acquired.entry.id,
    actualAcquired: acquired.actualAcquired,
    receipt: acquired.receipt,
  }
  if (process.argv.includes("--closing-record")) {
    console.log(JSON.stringify(record, null, 2))
  } else {
    assert.deepEqual(JSON.parse(await readFile(framingFile, "utf8")), record)
    console.log("Closing framing PRETEND · minimum TWO, inspected ceiling, qualified entry and exact successor.")
  }
} else {
console.log("RE-STEPPING passed: AT REST, signed levels and 120 picks, exact held extent, distinct A/B transitions, conserved sampled source lengths, finite sixth-stock refusal and nil receipts.")
 }
