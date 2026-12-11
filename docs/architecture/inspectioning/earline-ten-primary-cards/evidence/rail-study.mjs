import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"
import {resolve} from "node:path"
import {pathToFileURL} from "node:url"

const checkout = resolve(process.argv[2])
const atlas = "docs/architecture/inspectioning/one-working-machine"
const load = path => import(pathToFileURL(resolve(checkout, path)).href)
const {boundaries, cages, compareRail, defaultElection, railElection} =
  await load(`${atlas}/seventeenth-e-rail.mjs`)
const {captureThingReturn} = await load(`${atlas}/thing-navigation.mjs`)
const {configuration} = JSON.parse(await readFile(
  resolve(checkout, "priv/grounding/eighteenth/configurationings.json"), "utf8"))

assert.equal(configuration.length, 20)
assert.deepEqual(boundaries, Array.from({length: 11}, (_, index) => index))
const cards = cages.map(({id, from, toward}, ordinal) => {
  const faces = ["here", "across"].map(course => {
    const row = configuration.find(entry => entry.ordinal === ordinal && entry.course === course)
    assert.equal(row?.source.entry, id)
    return row
  })
  assert.equal(faces[0].returnTo, faces[1].id)
  assert.equal(faces[1].returnTo, faces[0].id)
  const election = {...defaultElection, card: ordinal, perch: ordinal, opened: false, gathered: ordinal}
  const a = compareRail(election)
  const b = compareRail(railElection(election, "course", "across"))
  const back = compareRail(railElection(election, "turn"))
  assert.equal(a.card.id, id)
  assert.equal(b.card.id, id)
  assert.equal(back.card.id, id)
  assert.equal(a.state.face, b.state.face)
  assert.equal(back.state.course, a.state.course)
  assert.notDeepEqual(a.out.here.selected[0], back.out.here.selected[0])
  assert.notDeepEqual(a.out.here.selected[0], b.out.reciprocal.selected[0])
  assert.deepEqual(a.authority, b.authority)
  assert.deepEqual(a.authority, back.authority)
  assert.ok(a.out.roundTrip < 1e-12)
  assert.ok(back.out.roundTrip < 1e-12)
  assert.equal(a.authority.canWrite, false)
  assert.equal(a.authority.receipt, null)
  return {id, span: [from, toward], viewA: faces[0].id, viewB: faces[1].id,
    aWorldAnchor: a.out.present.origin, bWorldAnchor: b.out.present.reciprocal[0],
    maxInverseResidual: Math.max(a.out.roundTrip, back.out.roundTrip)}
})

const cardFive = {...defaultElection, card: 5, course: "across", face: "back", perch: 5,
  sheet: 15, gathered: 5, opened: false}
const oldReturn = railElection(cardFive, "return")
assert.equal(oldReturn.card, 0)
assert.notDeepEqual(oldReturn, cardFive)
const sample = {election: cardFive, heldReference: "rail-line/4",
  previousRegard: "rail-line/6", state: {zoom: 1.25, focus: "opening"}}
const localReturn = captureThingReturn(sample)
assert.deepEqual(localReturn, sample)
assert.notEqual(localReturn.election, sample.election)

const atSix = compareRail({...defaultElection, card: 6})
assert.ok(atSix.bow.sampleLength > atSix.bow.chord)
console.log(JSON.stringify({
  scope: "Detached Seventeenth E analytic and source registration, not installed Card behavior",
  cards,
  bow: {developed: atSix.bow.sampleLength, chord: atSix.bow.chord, loaded: atSix.bow.loaded},
  historicalReturn: {entered: cardFive.card, returned: oldReturn.card,
    retainedGathered: oldReturn.gathered, exactEntrant: false},
  navigationReturn: {capturedLocalContextExactly: true, persistedAcrossReentry: false}
}, null, 2))
