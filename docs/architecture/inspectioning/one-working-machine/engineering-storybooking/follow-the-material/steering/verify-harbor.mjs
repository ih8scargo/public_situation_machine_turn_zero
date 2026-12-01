import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"
import {dot, subtract} from "../../../../../../../assets/js/workshop/floatationing/renderer.js"
import {prepare, sources, start} from "./model.mjs"
import {enter, depart, furnishRoom, inhabit} from "./inhabit.mjs"
import {beginStringing, confirmStringing, advanceComputing, enterStringing, installComputing, navigate} from "./computation.mjs"
import {acquireFooting, composedAtRest, createInnerPocket, stageFooting} from "./restep.mjs"
import {advanceEncounter, appointAbout, appointBell, appointOutward, appointReference, beginEncounter, castCondition,
  executiveReadiness, executiveStep, finiteEncounter, harborArchitecture, harborReadback, installHarbor,
  qualifyHarborCeiling, qualifyHarborEntry} from "./harbor.mjs"

const root = new URL("../../../../../../../", import.meta.url)
const geometry = prepare(Object.fromEntries(await Promise.all(Object.entries(sources).map(async ([key, path]) =>
  [key, JSON.parse(await readFile(new URL(path, root), "utf8"))]))), {minLevel: -2})
const close = (a, b) => assert.ok(Math.abs(a - b) < 1e-9, a + " vs " + b)
const first = "rooming:pretend/01/pocketing/01"
const second = "rooming:pretend/01/pocketing/02"
const stations = [0, 24, 48, 72, 96, 120, 144]
const look = (state, pocket, ordinal) => navigate(state, geometry, pocket + "/term/" + ordinal)
const latest = state => state.harbor.records.at(-1)
const capture = (state, degrees, branch = "presence", bugs = ["presence", "ground"]) =>
  castCondition(appointAbout(appointReference(state, geometry, "transverse", 0), geometry, degrees),
    geometry, {orientation: "sideways", branch, bugs})

function complete(state, route = "crossing", revision = "selected") {
  let move = beginEncounter(state, geometry, route, revision)
  assert.equal(move.computing.operation?.kind, "harbor", move.harbor.notice)
  assert.deepEqual(move.computing.operation.path.map(item => item.index), stations)
  while (move.computing.operation) move = advanceEncounter(move, geometry)
  const record = latest(move)
  assert.equal(record.receipt, null)
  assert.equal(record.payout, null)
  assert.equal(record.actualAcquisitionDelta, 0)
  assert.deepEqual(record.path.map(item => item.point), stations.map(i => geometry.returnArc.points[i]))
  return move
}

function localFoot(state, drafts) {
  let working = beginStringing(state, geometry, "fresh")
  for (const text of drafts) working = enterStringing(working, text)
  return acquireFooting(stageFooting(working, geometry))
}

let state = furnishRoom(enter(installHarbor(composedAtRest(installComputing(inhabit(start())), geometry))), geometry)
const architecture = harborArchitecture(geometry, state)
assert.notDeepEqual(architecture.zero.frame, architecture.zero.cob)
for (const box of [architecture.aperture.here, architecture.aperture.toward]) {
  assert.deepEqual(box.span, [4, 4])
  for (const [i, point] of box.points.entries()) close(Math.hypot(...subtract(point, box.points[(i + 1) % 4])), 4)
}
assert.deepEqual(architecture.aperture.crossing.turn, ["TWO", "THREE", "FOUR"])
assert.deepEqual(architecture.aperture.crossing.reciprocal, ["FOUR", "THREE", "TWO"])
assert.notDeepEqual(architecture.purchase.surface, architecture.purchase.stand)
assert.equal(architecture.purchase.calibrated.extent, 6)

state = localFoot(state, ["RO", "ROOM"])
assert.equal(state.framework.footings.length, 1)
state = createInnerPocket(state, geometry, "adjacent")
assert.equal(state.view.pocket, second)
state = confirmStringing(beginStringing(state, geometry, "well"), geometry, "computational")
while (state.computing.operation) state = advanceComputing(state, geometry)
state = look(state, first, 1)
state = localFoot(state, ["SE", "SECOND"])
assert.equal(state.framework.footings.length, 2)
assert.deepEqual(state.framework.footings.map(item => item.pocket), [first, first])
assert.equal(state.towardStanding[second].terms[0].source.id, "fixture:local-field-note")

let blocked = executiveStep(state, geometry)
assert.equal(blocked.framework, state.framework)
assert.match(blocked.harbor.notice, /TWO particular Pocketings/)
state = appointReference(state, geometry, "transverse", 0)
const original = harborReadback(state, geometry).reference
state = appointReference(state, geometry, "longitudinal", 2)
const reappointed = harborReadback(state, geometry)
assert.equal(reappointed.reference.previous, original.id)
close(dot(reappointed.reference.orientation, original.orientation), 0)
assert.equal(reappointed.references[0], original)
assert.equal(reappointed.reference.term, original.term)
state = appointAbout(state, geometry, 30)
state = castCondition(state, geometry, {orientation: "sideways", branch: "through", bugs: ["presence", "ground"]})
assert.equal(harborReadback(state, geometry).terms.length, 0)
state = complete(state, "miss")
assert.equal(latest(state).measure.status, "non-encounter")
assert.equal(latest(state).ground, null)
assert.equal(latest(state).result.subsequent, "withheld before presence")
assert.equal(latest(state).consequence, "OTHERWISE · no condition qualification")
state = complete(state, "native")
assert.deepEqual(latest(state).visited.map(item => item.index), [0, 24])
assert.equal(latest(state).measure.status, "native refusal")
assert.equal(latest(state).measure.refusal.solid, "cb:seat")
close(latest(state).measure.refusal.margin, -.15)
assert.equal(latest(state).traversaled, null)
const departure = advanceEncounter(depart(beginEncounter(state, geometry, "crossing", "selected")), geometry)
assert.equal(latest(departure).measure.status, "incomplete")
assert.equal(latest(departure).ground, null)
assert.ok(latest(departure).bugs.every(item => !item.awake))

state = appointBell(state, geometry)
state = complete(state, "crossing", "first")
const unfulfilled = latest(state)
assert.deepEqual(unfulfilled.bugs.map(item => item.awake), [true, false])
assert.equal(unfulfilled.bell.sounded, false)
assert.equal(unfulfilled.result.value, false)
assert.equal(unfulfilled.result.subsequent, "evaluated THROUGHBY presence")
state = complete(state)
const fulfilled = latest(state)
assert.equal(fulfilled.bell.sounded, true)
assert.equal(fulfilled.result.value, true)
assert.deepEqual(fulfilled.bugs.map(item => item.awake), [true, true])
assert.equal(fulfilled.condition.window, unfulfilled.condition.window)
assert.notEqual(fulfilled.turn, unfulfilled.turn)
assert.notEqual(fulfilled.id, unfulfilled.id)
assert.equal(fulfilled.sectional.monitor.comparisonExtent, fulfilled.sectional.table.comparisonExtent)
close(fulfilled.sectional.table.comparisonExtent, Math.hypot(.27, .14))
assert.equal(fulfilled.sectional.fitted, null)
assert.equal(finiteEncounter(fulfilled.condition.window.plane, [...fulfilled.traversaled].reverse()).status, "non-encounter")
close(fulfilled.measure.fraction, .5)
close(fulfilled.upstanding.point[1] - fulfilled.upstanding.grounded[1], fulfilled.upstanding.fromZero)
assert.equal(executiveReadiness(state).ready, false)
const outward = appointOutward(state, geometry, -30)
assert.equal(outward.harbor.records, state.harbor.records)
assert.equal(outward.harbor.outward[0].publication, null)
assert.equal(outward.harbor.outward[0].engagement, null)

const local = castCondition(state, geometry, {orientation: "shoulder", branch: "presence", bugs: ["presence"], purpose: "local"})
const observed = complete(local)
assert.equal(latest(observed).bugs[0].awake, true)
assert.equal(latest(observed).condition.purpose, "local")
assert.match(executiveReadiness(observed).blocker, /TWO particular Pocketings/)

const alternative = castCondition(state, geometry, {orientation: "shoulder", branch: "or", bugs: ["branch"]})
const alternativeResult = latest(complete(alternative, "miss"))
assert.equal(alternativeResult.result.value, true)
assert.equal(alternativeResult.measure.status, "non-encounter")
const combined = castCondition(state, geometry, {orientation: "shoulder", branch: "and", bugs: ["presence", "ground", "branch"]})
const combinedResult = latest(complete(combined, "crossing", "first"))
assert.equal(combinedResult.result.value, false)
assert.deepEqual(combinedResult.bugs.map(item => item.awake), [true, false, false])
assert.equal(combinedResult.condition.previous, fulfilled.condition.id)

state = capture(look(state, second, 1), -30)
assert.match(executiveReadiness(state).blocker, /Evaluate the appointed presence/)
assert.equal(executiveStep(state, geometry).framework, state.framework)
state = complete(state, "miss")
assert.match(executiveReadiness(state).blocker, /has not occurred/)
const native = complete(state, "native")
assert.match(executiveReadiness(native).blocker, /refused before the encounter/)
state = complete(state)
assert.deepEqual(latest(state).bugs.map(item => item.awake), [true, false])
assert.notEqual(latest(state).condition.about.degrees, fulfilled.condition.about.degrees)
assert.equal(latest(state).ground.advanced, false)
close(latest(state).sectional.table.comparisonExtent, .14)
assert.match(executiveReadiness(state).blocker, /ceiling/)
const mismatched = appointReference(state, geometry, "transverse", 1)
assert.match(executiveReadiness(mismatched).blocker, /ABOUT-bearing has changed/)
const altered = beginStringing(look(state, first, 2), geometry, "fresh")
const edited = confirmStringing(enterStringing(altered, "THIRD"), geometry, "computational")
let changed = edited
while (changed.computing.operation) changed = advanceComputing(changed, geometry)
assert.match(executiveReadiness(changed).blocker, /material revision has changed/)
assert.deepEqual(changed.harbor.records, state.harbor.records)

state = qualifyHarborCeiling(state)
assert.match(executiveReadiness(state).blocker, /prospective entry/)
state = qualifyHarborEntry(state)
assert.equal(executiveReadiness(state).ready, true)
assert.equal(state.framework.frameIndex, 0)
assert.equal(state.framework.entry.closure.measured, 6)
assert.equal(state.framework.passage.evidence.length, 2)
assert.match(state.framework.passage.scope, /evaluated/)
const staleGreen = appointReference(state, geometry, "transverse", 2)
assert.equal(executiveReadiness(staleGreen).ready, false)
assert.equal(executiveStep(staleGreen, geometry).framework, state.framework)
const stepped = executiveStep(state, geometry)
assert.equal(stepped.framework.frameIndex, 1)
assert.equal(stepped.framework.registers.capacity, 2)
assert.equal(stepped.framework.history.at(-1).toward, stepped.framework.registers.current.id)
assert.equal(stepped.framework.history.at(-1).receipt, null)
assert.equal(stepped.towardStanding, state.towardStanding)
assert.equal(stepped.harbor.records, state.harbor.records)
assert.equal(harborReadback(stepped, geometry).terms.at(-1), latest(state))
assert.equal(executiveReadiness(stepped).ready, false)
assert.equal(executiveStep(stepped, geometry).framework.frameIndex, 1)
console.log("Harbor passed: signed corners and ABOUT, both ZERO references, finite encounter/miss/refusal, governed branches, Bugs and Bell, retained TERMs, eight executive gates and explicit whole-SIX succession.")
