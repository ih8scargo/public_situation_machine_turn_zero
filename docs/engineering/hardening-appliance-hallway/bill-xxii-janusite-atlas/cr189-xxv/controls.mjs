import assert from "node:assert/strict"
import {resolve} from "node:path"
import {pathToFileURL} from "node:url"

const checkout = process.argv[2] ?? process.cwd()
const {claspReceipt, parkedBearing, recoverBearing, showDetent} =
  await import(pathToFileURL(resolve(checkout, "assets/js/at-rest-decoder.js")))

const prepared = {draft_revision: "synthetic-term", pocket: "one", address: [0, 0],
  plane: {corners: [[0, 0], [1, 0], [1, 1], [0, 1]]}, reservation: {extent: 1}}
const before = {scope: "synthetic-holding", geometry_revision: "frame", generation: 10,
  receiver_revision: ["synthetic-holding", 1, 3], standing: {turn: 0, holding: "personal"},
  restep: {token: "synthetic-election", prepared, isolated: true}}
const next = {scope: before.scope, geometry_revision: before.geometry_revision, generation: 11,
  receiver_revision: ["synthetic-holding", 2, 4], standing: {turn: 1, holding: "personal"},
  restep: {acquired: {...prepared, turn: 1}, isolated: true}}
const sweep = {action: "restep-sweep", token: before.restep.token, face: "A"}
const event = claspReceipt(before, sweep, {context: next}, next)
assert.equal(event.turn, 1)
assert.match(event.text, /CLICK.*TURN 0 → 1/)
const reject = (params, update, accepted = next) =>
  assert.equal(claspReceipt(before, params, update, accepted), null)
reject({...sweep, action: "navigate"}, {context: next})
reject({...sweep, action: "restep-stomp"}, {context: next})
reject({...sweep, token: "stale"}, {context: next})
reject({...sweep, face: "B"}, {context: next})
reject(sweep, {context: next, refusal: "held"})
reject(sweep, {context: next}, before)
for (const edit of [
  value => value.scope = "peer",
  value => value.generation = before.generation,
  value => value.standing.turn = 27,
  value => value.restep.acquired.address = [1, 0],
  value => value.restep.acquired.plane.corners.reverse(),
  value => value.restep.acquired.reservation.extent = 2,
  value => value.restep.acquired.draft_revision = "prior-source"
]) {
  const altered = structuredClone(next)
  edit(altered)
  reject(sweep, {context: altered}, altered)
}
const output = {dataset: {}, textContent: ""}
showDetent(output, event)
showDetent(output, {...event, text: "repeat"})
showDetent(output, {...event, turn: 0, text: "prior"})
assert.equal(output.textContent, event.text)
const gallery = {focus: "gallery", source: "native-gallery", stage: 3, receiverIndex: 4, aspect: "plan", side: "B"}
const park = parkedBearing(before, gallery)
const moved = {...gallery, stage: 2, side: "A"}
assert.ok(recoverBearing(park, before, moved))
assert.deepEqual(moved, gallery)
assert.equal(recoverBearing(park, next, moved), false)
console.log(JSON.stringify({decoder_controls: 13, duplicate_suppressed: true,
  same_context_normal_return: true, stale_bearing_refused: true, material_writes: 0}))
