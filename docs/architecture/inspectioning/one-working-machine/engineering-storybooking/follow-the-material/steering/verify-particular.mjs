import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"
import {appoint, choosePocket, currentTerm, fashion, pocket, prepare, regard, reregard, sources, start, takeNeedle} from "./model.mjs"
import {appointLevel, depart, enter, furnishRoom, inhabit, opportunity} from "./inhabit.mjs"
import {appointLantern, awakeFor, traverseLantern} from "./closure.mjs"
import {furnishMark, gatherStringing, panAtRest, relinquishLine} from "./deformation.mjs"
import {transverseRibbon, gaugeReadback} from "./reciprocal.mjs"
import {registerImpression, recordedImpression} from "./impression.mjs"
import {acquireFooting, composedAtRest, createInnerPocket, inspectCeiling, qualifyEntry, stageFooting, stepFrame, witnessPassage} from "./restep.mjs"
import {standingReferences} from "./prospective.mjs"

const root = new URL("../../../../../../../", import.meta.url)
const data = Object.fromEntries(await Promise.all(Object.entries(sources).map(async ([key, path]) =>
  [key, JSON.parse(await readFile(new URL(path, root), "utf8"))])))
const geometry = prepare(data, {minLevel: -2})
const close = (value, target, tolerance = 1e-9) => assert.ok(Math.abs(value - target) < tolerance, value + " vs. " + target)
const distance = (a, b) => Math.hypot(...a.map((value, i) => value - b[i]))

const rest = composedAtRest(inhabit(start()), geometry)
assert.equal(opportunity(rest, geometry).address.key, "rooming:pretend/01")
assert.deepEqual(rest.inhabitation.rooms, {})
const aboard = enter(rest)
const early = furnishRoom(appointLevel(aboard, geometry, 2), geometry)
assert.deepEqual(early.inhabitation.rooms, {})
assert.match(early.inhabitation.notice, /LEVEL ZERO first/)
const ground = furnishRoom(appointLevel(early, geometry, 0), geometry)
const firstRoom = ground.inhabitation.rooms["rooming:pretend/01"]
assert.deepEqual(firstRoom.grounding.worldZero, [3, 0, -2])
assert.equal(firstRoom.pittoning.degrees, -90)
close(firstRoom.pittoning.margin, .24)
assert.equal(firstRoom.actualAcquired, false)
const skip = furnishRoom(appointLevel(ground, geometry, 2), geometry)
assert.deepEqual(Object.values(skip.inhabitation.rooms).map(room => room.level), [0, 2])
assert.equal(skip.view.index, 16)
const another = furnishRoom(appointLevel(skip, geometry, 0), geometry)
assert.equal(another.view.index, 1)
assert.equal(another.inhabitation.rooms["rooming:pretend/01"], firstRoom)
assert.equal(opportunity(another, geometry).address.index, 2)
let full = another
for (let i = 2; i < 8; i++) full = furnishRoom(full, geometry)
assert.equal(opportunity(full, geometry).address, null)
assert.equal(furnishRoom(full, geometry).inhabitation.fashionLevel, 0)

const source = pocket(geometry, 0)
const p = appoint(choosePocket(regard(ground, geometry, 0), source), source)
const heldSource = takeNeedle(appointLevel({...skip, view: p.view, grounding: p.grounding}, geometry, 2), source)
assert.deepEqual(currentTerm(heldSource).fashioning,
  {level: 2, receivingRoom: "rooming:pretend/17", originRoom: "rooming:pretend/01"})
const settings = {hip: 10, head: 15, aim: -1, plane: 17.25, source: "string"}
const authored = registerImpression(fashion(heldSource, "R"), geometry, settings)
const original = recordedImpression(authored)
assert.equal(original.fashioning.level, 2)
assert.equal(authored.inhabitation.rooms[firstRoom.id], firstRoom)
const away = regard(authored, geometry, 8)
assert.deepEqual(currentTerm(away).fashioning, original.fashioning)
assert.equal(away.inhabitation.fashionLevel, 2)
assert.equal(away.towardStanding, authored.towardStanding)
const recovered = reregard(away, geometry, source.key)
assert.equal(recordedImpression(recovered), original)
const absent = depart(recovered)
assert.equal(absent.held, recovered.held)
assert.equal(absent.framework, recovered.framework)
assert.equal(absent.towardStanding, recovered.towardStanding)
assert.equal(fashion(absent, "RO"), absent)
assert.match(stepFrame(absent, geometry).framework.result.message, /appointed office/)
assert.equal(currentTerm(enter(absent)), currentTerm(recovered))

const aperture = transverseRibbon(geometry)
assert.equal(aperture.degrees, 45)
assert.deepEqual(aperture.axis, [1, 0, 0])
assert.equal(distance(...aperture.bar), 4)
assert.equal(distance(aperture.swing[0], aperture.swing[1]), 4)
assert.deepEqual(aperture.nineTowardZero, [...aperture.zeroTowardNine].reverse())
assert.deepEqual(aperture.vertical, [0, 2.4, 0])
assert.deepEqual(aperture.bar.map(point => point[0]), [1, 5])

const baseline = panAtRest(geometry)
close(baseline.pan.minimumSeparatingMargin, -.15)
assert.equal(baseline.native.index, 24)
const onward = furnishMark(recovered, geometry)
const onwardData = onward.deformation.steps[0]
assert.equal(onwardData.mark, "R")
assert.equal(onwardData.bend, "ONWARD")
assert.equal(onward.deformation.impression, original)
const rewritten = furnishMark(fashion(onward, "AO"), geometry)
assert.equal(rewritten.deformation, onward.deformation)
const upstanding = furnishMark(fashion(onward, "RO"), geometry)
const second = upstanding.deformation.steps[1]
assert.equal(second.mark, "O")
assert.equal(second.bend, "UPSTANDING")
assert.equal(upstanding.deformation.steps[0], onwardData)
assert.equal(second.ribbon.find(section => section.id === onwardData.correspondence),
  onwardData.ribbon.find(section => section.id === onwardData.correspondence))
assert.equal(second.prospective.id, "restep-frame/2")
close(onwardData.pan.minimumSeparatingMargin, -.14552784156552945)
close(second.pan.minimumSeparatingMargin, onwardData.pan.minimumSeparatingMargin)
close(upstanding.deformation.totalFurnished, .05521839393876604)
assert.ok(onwardData.passage.orientation < 0 && second.passage.orientation < 0)
assert.ok(Number.isFinite(second.gallery.orientation))
assert.equal(second.ledger.secured, 0)
assert.equal(second.ledger.resolvedRoadOccupation, null)
close(baseline.length + upstanding.deformation.totalFurnished,
  second.ledger.occupied + upstanding.deformation.outstanding + upstanding.deformation.gathered)
assert.equal(second.receipt, null)
assert.equal(second.payout, null)
const gathered = gatherStringing(upstanding)
if (upstanding.deformation.outstanding > 0) {
  assert.equal(gathered.deformation.outstanding, 0)
  close(gathered.deformation.gathered, upstanding.deformation.outstanding)
}
assert.equal(relinquishLine(upstanding).held, null)
assert.equal(currentTerm(upstanding).status, "held")
const gauge = gaugeReadback(geometry)
assert.deepEqual(gauge.candidates.map(variant => variant.signedRadiusDifference), [-.5, 0, .5])
assert.equal(gauge.operativeLaw, null)

const fold = (state, text) => acquireFooting(stageFooting(
  fashion(takeNeedle(state, state.grounding[state.view.pocket]), text), geometry))
const one = fold(p, "ROOM")
const two = fold(createInnerPocket(one, geometry, "within"), "SECOND")
assert.equal(two.framework.footings.length, 2)
assert.match(inspectCeiling(two).framework.result.message, /stand awake/)
let ready = appointLantern(two, "ceiling")
assert.equal(ready.framework.lanterns.ceiling[0].awake, null)
assert.match(traverseLantern(appointLantern(ready, "entry"), "entry").lanternNotice, /withheld/)
ready = traverseLantern(ready, "ceiling")
assert.equal(ready.framework.frameIndex, 0)
assert.ok(ready.framework.lanterns.ceiling[0].traversal.stations.length > 2)
ready = inspectCeiling(ready)
assert.ok(awakeFor(ready, "ceiling"))
ready = traverseLantern(appointLantern(ready, "entry"), "entry")
assert.equal(ready.framework.frameIndex, 0)
assert.ok(ready.framework.lanterns.entry[0].consequence.available)
ready = qualifyEntry(witnessPassage(ready))
assert.equal(ready.framework.entry.closure.measured, 6)
assert.equal(ready.framework.entry.acquired, false)
const A = stepFrame(ready, geometry)
assert.equal(A.framework.history[0].entry.closure.measured, 6)
assert.equal(standingReferences(A.framework.registers).zero.id, ready.framework.registers.next.id)
let more = fold(createInnerPocket(ready, geometry, "within"), "THIRD")
assert.equal(more.framework.footings.length, 3)
assert.equal(awakeFor(more, "ceiling"), false)
assert.equal(more.framework.lanterns.ceiling[0].awake, ready.framework.lanterns.ceiling[0].awake)
more = fold(createInnerPocket(more, geometry, "adjacent"), "FOURTH")
more = fold(createInnerPocket(more, geometry, "within"), "FIFTH")
const a = inspectCeiling(traverseLantern(appointLantern(more, "ceiling"), "ceiling"))
const b = qualifyEntry(witnessPassage(traverseLantern(appointLantern(a, "entry"), "entry")))
const B = stepFrame(b, geometry)
assert.equal(B.framework.history[0].footings.length, 5)
assert.equal(B.framework.history[0].entry.closure.measured, A.framework.history[0].entry.closure.measured)
assert.equal(B.framework.history[0].receipt, null)
assert.equal(B.framework.history[0].payout, null)
console.log("Particular DEFORMATIONING passed: level-relative ROOMING and custody, reciprocal Ribbon, cumulative bends, signed Pan and supply, separate Lantern conditions and explicit SIX closure.")
console.log(JSON.stringify({baseline: baseline.length, stages: [onwardData, second].map(value => ({
  bend: value.bend, pan: value.pan.minimumSeparatingMargin, ledger: value.ledger,
  tube: value.passage.orientation, tubeBounds: value.passage.transverseExtent, firstRefusal: value.pan.refusals[0],
}))}))
