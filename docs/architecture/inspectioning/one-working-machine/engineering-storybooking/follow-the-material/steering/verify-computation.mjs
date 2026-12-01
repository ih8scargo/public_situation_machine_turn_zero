import assert from "node:assert/strict"
import {createHash} from "node:crypto"
import {readFile} from "node:fs/promises"
import {currentTerm, prepare, sources, start, targetRegistration} from "./model.mjs"
import {appointLevel, depart, enter, furnishRoom, inhabit} from "./inhabit.mjs"
import {fixture} from "./impression.mjs"
import {composedAtRest} from "./restep.mjs"
import {transverseRibbon} from "./reciprocal.mjs"
import {advanceComputing, appointWindow, beginStringing, confirmStringing, enterStringing, evaluateWindow,
  extentReading, fashionFrom, installComputing, navigate, navigationStops, pivotWedging, reading,
  reappointReceiver, regardWell, shiftExtent, windowAtView} from "./computation.mjs"

const root = new URL("../../../../../../../", import.meta.url)
const geometry = prepare(Object.fromEntries(await Promise.all(Object.entries(sources).map(async ([name, path]) =>
  [name, JSON.parse(await readFile(new URL(path, root), "utf8"))]))), {minLevel: -2})
const close = (a, b, tolerance = 1e-9) => assert.ok(Math.abs(a - b) < tolerance, a + " vs. " + b)
const distance = (a, b) => Math.hypot(...a.map((x, i) => x - b[i]))
const rooms = state => Object.keys(state.inhabitation.rooms)
const zero = "rooming:pretend/01"
const higher = "rooming:pretend/17"
const noAcquisition = ({actualAcquisitionDelta, receipt, payout}) => {
  assert.equal(actualAcquisitionDelta, 0)
  assert.equal(receipt, null)
  assert.equal(payout, null)
}
function finish(state) {
  const stations = state.computing.operation.path
  assert.deepEqual(stations.map(item => item.index), [0, 24, 48, 72, 96, 120, 144])
  for (const [station, item] of stations.entries()) {
    assert.equal(state.computing.operation.station, station)
    assert.deepEqual(item.point, geometry.returnArc.points[item.index])
    state = advanceComputing(state, geometry)
  }
  assert.equal(state.computing.operation, null)
  assert.equal(state.view.presentation, "Globular")
  noAcquisition(state.computing.last)
  return state
}
const atRest = installComputing(composedAtRest(inhabit(start()), geometry))
assert.deepEqual(rooms(atRest), [])
assert.deepEqual(navigationStops(atRest, geometry).map(stop => stop.id), ["next:" + zero])
assert.equal(beginStringing(atRest, geometry, "fresh"), atRest)

const tooSoon = furnishRoom(fashionFrom(enter(atRest), geometry, 2), geometry)
assert.deepEqual(rooms(tooSoon), [])
assert.equal(currentTerm(beginStringing(tooSoon, geometry, "well")), null)
const ground = furnishRoom(fashionFrom(tooSoon, geometry, 0), geometry)
const skip = furnishRoom(fashionFrom(ground, geometry, 2), geometry)
assert.deepEqual(rooms(skip), [zero, higher])
assert.deepEqual(navigationStops(skip, geometry).map(stop => stop.id), [higher, "next:rooming:pretend/18"])

let state = navigate(fashionFrom(skip, geometry, 0), geometry, zero)
state = beginStringing(state, geometry, "fresh")
assert.equal(state.view.presentation, "Square")
assert.equal(confirmStringing(state, geometry, "computational").computing.operation, null)
assert.equal(currentTerm(state).fashioning.receivingRoom, zero)
state = enterStringing(state, "AMBER", "text")
state = enterStringing(state, "AMBER THREAD", "simulated voice transcript")
const original = currentTerm(state)
assert.deepEqual(original.revisions.map(entry => entry.text), ["AMBER", "AMBER THREAD"])
assert.equal(original.lastInput, "simulated voice transcript")
assert.equal(state.computing.operation, null)

state = fashionFrom(state, geometry, 2)
assert.equal(currentTerm(state), original)
assert.equal(state.inhabitation.fashionLevel, 2)
assert.equal(confirmStringing(state, geometry, "computational").computing.operation, null)
assert.equal(currentTerm(depart(state)), original)
state = enter(depart(state))
state = navigate(fashionFrom(state, geometry, 0), geometry, original.id)
assert.equal(currentTerm(state), original)
state = finish(confirmStringing(state, geometry, "native"))
assert.equal(state.computing.last.status, "refused")
assert.equal(state.computing.last.native.solid, "cb:seat")
close(state.computing.last.native.margin, -.15)
assert.equal(currentTerm(state), original)

const abandoned = advanceComputing(depart(confirmStringing(state, geometry, "computational")), geometry)
assert.equal(abandoned.computing.last.status, "refused")
assert.equal(currentTerm(abandoned), original)
noAcquisition(abandoned.computing.last)
const reappointed = reappointReceiver(appointLevel(state, geometry, 2))
assert.equal(currentTerm(reappointed).fashioning.receivingRoom, higher)
assert.deepEqual(currentTerm(reappointed).predecessorReceiving, [original.fashioning])
assert.equal(currentTerm(reappointed).revisions, original.revisions)
state = finish(confirmStringing(reappointed, geometry, "computational"))
const staged = reading(state, geometry)
assert.equal(state.computing.last.status, "staged")
assert.equal(currentTerm(state), null)
assert.equal(staged.term.staging.here.id, higher)
assert.equal(staged.term.staging.next.term, original.id)
assert.notEqual(staged.term.staging.next.id, staged.term.staging.here.id)
assert.equal(state.framework, atRest.framework)
noAcquisition(staged.term)

state = appointWindow(state, geometry, "shoulder")
const shoulder = windowAtView(state, geometry)
assert.equal(shoulder.evaluation, null)
assert.deepEqual(shoulder.plane, {id: staged.target.key + "/registered-plane", ...targetRegistration(staged.target)})
assert.deepEqual(shoulder.material.head, staged.term.extent.head.point)
assert.deepEqual(shoulder.material.tail, staged.term.extent.interimTail.point)
assert.equal(shoulder.receiver, higher)
assert.equal(shoulder.antecedent.revision, shoulder.revision)
state = appointWindow(state, geometry, "sideways")
const sideways = windowAtView(state, geometry)
assert.equal(sideways.predecessor, shoulder.id)
assert.equal(sideways.room, zero)
assert.equal(sideways.pocket, staged.target.key)
assert.equal(sideways.revision, 2)
assert.deepEqual(sideways.bow.corners, shoulder.bow.corners)
assert.notDeepEqual(sideways.bow.lateral, shoulder.bow.lateral)
assert.deepEqual(sideways.bow.reciprocal, [...sideways.bow.points].reverse())
assert.equal(sideways.bow.fittedGesture, null)
geometry.motor.composition.closure.bow.slice(1).forEach((point, i) => {
  close(distance(point, geometry.motor.composition.closure.bow[i]), distance(sideways.bow.points[i], sideways.bow.points[i + 1]))
  close(distance(point, geometry.motor.composition.closure.bow[i]), distance(shoulder.bow.points[i], shoulder.bow.points[i + 1]))
})
const reverse = pivotWedging(state, -32)
assert.equal(reading(reverse, geometry).bearing, "TOWARD FROM")
assert.equal(windowAtView(reverse, geometry), sideways)
assert.deepEqual(reading(reverse, geometry).source, staged.source)
state = finish(evaluateWindow(reverse, geometry, "earlier"))
assert.equal(windowAtView(state, geometry).evaluation.awake, false)
assert.equal(state.computing.last.status, "unfulfilled")
state = finish(evaluateWindow(state, geometry, "selected"))
assert.equal(windowAtView(state, geometry).evaluation.awake, true)
assert.equal(state.computing.last.status, "fulfilled")
assert.equal(state.computing.windows[0].evaluation, null)
assert.equal(state.framework, atRest.framework)

const revertedBearing = pivotWedging(state, 25)
assert.equal(reading(revertedBearing, geometry).bearing, "TOWARD TOWARD")
assert.deepEqual(reading(revertedBearing, geometry).file, staged.file)
const fixtureFile = await readFile(new URL("./local-field-note.txt", import.meta.url))
assert.equal(createHash("sha256").update(fixtureFile).digest("hex"), fixture.revision)
state = regardWell(revertedBearing)
assert.equal(reading(state, geometry).source, fixture)
assert.equal(currentTerm(state), null)
state = beginStringing(state, geometry, "well")
const draw = currentTerm(state)
const seam = transverseRibbon(geometry)
assert.equal(draw.source, fixture)
assert.equal(draw.text, "")
assert.deepEqual(draw.draw.from, seam.groundCenter)
assert.deepEqual(draw.draw.through, seam.center)
assert.deepEqual(draw.draw.order, ["TWO TOWARD THREE", "ONWARD", "UPSTANDING"])
assert.equal(draw.draw.fittedOutlet, null)
assert.equal(draw.staging, undefined)
assert.equal(state.computing.operation, null)
assert.equal(enterStringing(state, "replacement"), state)

let extentState = shiftExtent(state, -1)
for (const [i, display] of [4, 6, 8].entries()) {
  const report = extentReading(extentState, geometry)
  assert.equal(report.extent, display)
  assert.equal(report.fixedSix, 6)
  assert.equal(report.interpolationLaw, null)
  assert.equal(report.sampleCount, 25)
  assert.equal(report.frame, "steeling-xy-v1")
  assert.equal(report.id, "gauge-" + display + "-x")
  close(report.signedRadiusDifference, (i - 1) / 2)
  const r = 1 + i / 2
  geometry.cubical.reference_comparisons[i].candidate.points.forEach(([x, y, z], j) => {
    const angle = j * Math.PI / 48
    close(x, 15); close(y, r * Math.sin(angle)); close(z, r * Math.cos(angle))
  })
  assert.equal(currentTerm(extentState), draw)
  assert.equal(extentState.inhabitation, state.inhabitation)
  assert.equal(extentState.framework, state.framework)
  extentState = shiftExtent(extentState, 1)
}
state = finish(confirmStringing(state, geometry, "computational"))
assert.equal(reading(state, geometry).term.source, fixture)
assert.equal(reading(state, geometry).term.staging.here.id, higher)
assert.deepEqual(await readFile(new URL("./local-field-note.txt", import.meta.url)), fixtureFile)
console.log("COMPUTATIONING passed: sparse ROOMING, retained revision and receiver, native refusal, seven registered stations, exact reciprocal Bow, conditional Bug, SEAM source custody and A04 FOUR/SIX/EIGHT.")
