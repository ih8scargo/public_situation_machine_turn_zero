// Run from the executable root with node --experimental-vm-modules.
import assert from "node:assert/strict"
import { readFile } from "node:fs/promises"
import { SourceTextModule, SyntheticModule } from "node:vm"

async function readModule(name, link = () => assert.fail("Unexpected dependency")) {
  const source = await readFile("assets/js/" + name + ".js", "utf8")
  const module = new SourceTextModule(source)
  await module.link(link)
  await module.evaluate()
  return module.namespace
}

const { claspReceipt, showDetent, parkedBearing, recoverBearing } =
  await readModule("at-rest-decoder")
const { scoreAt } = await readModule("at-rest-score")

// The reply shape below exercises the native decoder in isolation. The ExUnit-side
// replay separately witnesses persisted authored material and its actual guard.
const scope = "signed synthetic decoder case"
const held = {draft_revision: "term", pocket: "two", address: [0, 0],
  plane: {center: [1, 2, 3]}, reservation: {id: "exact"}}
const before = {scope, standing: {holding: "personal", turn: 1}, receiver_revision: [scope, "r1", 12],
  geometry_revision: 4, generation: 8, restep: {isolated: true, prepared: held, token: "elected"}}
const next = {...before, generation: 9, standing: {...before.standing, turn: 2},
  receiver_revision: [scope, "r2", 13], restep: {isolated: true, acquired: {...held, turn: 2}}}
const params = {action: "restep-sweep", token: "elected", face: "A"}
const reply = {context: next}
const event = claspReceipt(before, params, reply, next)
assert.match(event.text, /PRETEND.*CLICK.*TURN 1 → 2/)
const output = {dataset: {}, textContent: ""}
showDetent(output, event)
const shown = output.textContent
output.textContent = ""
showDetent(output, event)
assert.equal(output.textContent, "")

const refusalCases = [
  [{...params, action: "nav-step"}, reply, next],
  [{...params, action: "rereference"}, reply, next],
  [{...params, action: "cancel"}, reply, next],
  [{...params, face: "B"}, reply, next],
  [{...params, token: "stale"}, reply, next],
  [params, {...reply, refusal: "denied"}, next],
  [params, reply, before],
  [params, {context: {...next, scope: "other owner"}}, next],
  [params, {context: {...next, generation: 10}}, next],
  [params, {context: {...next, restep: {...next.restep,
    acquired: {...next.restep.acquired, draft_revision: "other term"}}}}, next],
  [params, {context: {...next, restep: {...next.restep,
    acquired: {...next.restep.acquired, reservation: {id: "other"}}}}}, next]
]
for (const [command, returned, current] of refusalCases) {
  assert.equal(claspReceipt(before, command, returned, current), null)
}
assert.equal(claspReceipt(next, params, reply, next), null)

const view = {focus: "gallery", source: "same", stage: 3, aspect: "approach", side: "B", receiverIndex: 2}
const saved = {...view}
const park = parkedBearing(before, view)
assert.equal(recoverBearing(park, before, {...view, source: "other"}), false)
assert.equal(recoverBearing(park, next, view), false)
view.side = "A"
assert.equal(recoverBearing(park, before, view), true)
assert.deepEqual(view, saved)

const plan = {ticks: 2, choice: {pattern: "X."}, events: [
  {tick: 0, span: 2, words: 1, notes: 1, hz: 220, text: "source"}
]}
assert.equal(scoreAt(plan, 1, false).text, "")
assert.equal(scoreAt(plan, 2, false), null)
assert.equal(scoreAt(plan, 10, true).local, 0)

// Stub the audio backend and fail on any allocation. Execute the actual
// disabled/muted, zero-output, refused-comparison and selection guards.
const audioExports = ["Gain", "Meter", "Oscillator", "getContext", "getDestination", "now", "start"]
const audio = new SyntheticModule(audioExports, function () {
  for (const name of audioExports) this.setExport(name, () => assert.fail("Quiet control used " + name))
})
const { AtRestSounding } = await readModule("at-rest-sounding", name => {
  assert.equal(name, "tone")
  return audio
})
const sound = Object.create(AtRestSounding.prototype)
Object.assign(sound, {test: {disabled: true}, voices: new Map(), selectionScope: scope, selectionSequence: 7})
assert.match(sound.native({ratio: .5, hz: 440, level: .05}), /off, muted or at zero/)
assert.match(sound.native({ratio: 1, hz: 440, level: .05}), /unavailable/)
sound.scorePulse(scoreAt(plan, 0, false), .05, true, 200, 0)
sound.selection({kind: "Selectioning", sound: "THUMP/CLUNK", scope: "other", sequence: 8})
sound.selection({kind: "Selectioning", sound: "THUMP/CLUNK", scope, sequence: 7})
assert.equal(sound.selectionSequence, 7)
sound.test.disabled = false
sound.scorePulse(scoreAt(plan, 0, false), 0, true, 200, 0)
assert.match(sound.native({ratio: .5, hz: 440, level: 0}), /off, muted or at zero/)

console.log("CR-189 quiet controls: " + refusalCases.length +
  " refusal cases, once-only display, local view return, quiet Tone and score")
console.log(shown)
