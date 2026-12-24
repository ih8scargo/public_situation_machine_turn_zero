import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {readFileSync} from "node:fs"

const revision = "efd8c43c8096306210ddbd3fe4cd6129810e9073"
assert.equal(execFileSync("git", ["rev-parse", "HEAD"], {encoding: "utf8"}).trim(), revision)
const source = readFileSync("assets/js/at-rest-aperture.js", "utf8")
function methods(first, next) {
  const from = source.indexOf("\n  " + first)
  const until = source.indexOf("\n  " + next, from + 1)
  assert.ok(from >= 0 && until > from)
  return source.slice(from, until)
}

const compose = new Function("setTimeout", "clearTimeout",
  "return class {" + methods("openUnderstage(", "fourCrossingAction(") +
  methods("cancelRestepGesture(", "nativeAction(") + "\n}")
const decoder = readFileSync("assets/js/at-rest-decoder.js", "utf8")
const {claspReceipt, showDetent} = await import("data:text/javascript;base64," + Buffer.from(decoder).toString("base64"))

function fixture() {
  let timer
  const actions = []
  const focus = []
  const captures = new Set()
  const Subject = compose(fn => {timer = fn; return 1}, () => {timer = null})
  const app = new Subject()
  const context = {restep: {token: "isolated-lock"}, selected: {id: "projectioning-crossing"}}
  const summary = {focus: () => focus.push("summary")}
  const room = {open: false, querySelector: () => summary}
  const architecture = {open: false}
  const origin = {clone: () => ({value: 7})}
  const entering = {center: origin, azimuth: 12}
  Object.assign(app, {
    context, selected: "projectioning-crossing",
    model: {view: entering},
    canvas: {getBoundingClientRect: () => ({left: 0, top: 0, width: 600, height: 600}),
      focus: () => focus.push("canvas")},
    aperture: {dataset: {view: "perspective"}, setPointerCapture: id => captures.add(id),
      hasPointerCapture: id => captures.has(id), releasePointerCapture: id => captures.delete(id)},
    element: id => id === "understage" ? room : architecture,
    nativeAction: (action, data) => actions.push({action, ...data}),
    fourCrossingAction: () => {}, closeArchitecture: () => {}, invalidate: () => {},
    select(id, _send, done) { this.selected = id; done() }
  })
  const input = (type, y, timeStamp, x = 300, pointerId = 1) =>
    app.restepGesture({type, pointerId, button: 0, isPrimary: true, target: app.canvas,
      clientX: x, clientY: y, timeStamp})
  const hold = () => {assert.ok(timer); const callback = timer; timer = null; callback()}
  return {app, input, hold, context, actions, room, focus, captures}
}

const short = fixture()
short.input("pointerdown", 60, 0)
short.input("pointermove", 75, 60)
short.input("pointerup", 75, 90)
assert.deepEqual(short.actions, [])
assert.equal(short.app.context, short.context)
assert.equal(short.app.restepContact, null)
short.input("pointerdown", 60, 100)
short.input("pointermove", 126, 160)
assert.deepEqual(short.actions, [])
short.input("pointerup", 126, 190)
short.input("pointermove", 170, 200)
short.input("pointerup", 170, 210)
assert.deepEqual(short.actions, [{action: "restep-sweep", from: [300, 60], toward: [300, 126]}])

for (const [name, movement, end] of [
  ["opposite", [35, 300], "pointerup"], ["lateral", [100, 400], "pointerup"],
  ["cancel", [126, 300], "pointercancel"], ["lost capture", [126, 300], "lostpointercapture"]
]) {
  const f = fixture()
  f.input("pointerdown", 60, 0)
  f.input("pointermove", movement[0], 60, movement[1])
  f.input(end, movement[0], 90, movement[1])
  assert.deepEqual(f.actions, [], name)
  assert.equal(f.app.context, f.context, name)
  assert.equal(f.captures.size, 0, name)
}

const held = fixture()
held.input("pointerdown", 60, 0)
held.hold()
assert.equal(held.app.restepContact.held, true)
assert.equal(held.room.open, true)
assert.deepEqual(Object.keys(held.app.understagePrior).sort(), ["focus", "selected", "view"])
held.input("pointermove", 140, 680)
held.input("pointerup", 140, 700)
assert.deepEqual(held.actions, [])
assert.equal(held.app.context, held.context)
held.app.model.view = {azimuth: 92}
held.app.selected = "gallery-floor"
held.app.understageAction("return")
assert.equal(held.app.model.view.azimuth, 12)
assert.equal(held.app.selected, "projectioning-crossing")
assert.equal(held.focus.at(-1), "canvas")
assert.equal(held.room.open, false)
assert.equal(held.app.context.restep.token, "isolated-lock")
held.input("pointerdown", 60, 800)
held.input("pointerup", 126, 865)
assert.equal(held.actions.length, 1)

const stale = fixture()
stale.input("pointerdown", 60, 0)
stale.hold()
const current = {...stale.context, restep: {token: null}, receiver_revision: ["new-owner", 2, 4]}
stale.app.context = current
stale.input("pointerup", 130, 700)
stale.app.understageAction("return")
assert.equal(stale.app.context, current)
assert.equal(stale.app.context.restep.token, null)
assert.deepEqual(stale.actions, [])

const replaced = fixture()
replaced.input("pointerdown", 60, 0)
replaced.app.context = {...replaced.context}
replaced.input("pointerup", 126, 90)
assert.deepEqual(replaced.actions, [])

const offer = {draft_revision: "synthetic-term", address: [0, 0], pocket: "synthetic-/02",
  plane: {corners: [[1, 0, 0], [0, 0, 0], [0, 1, 0], [1, 1, 0]]}, reservation: {interval: [0, 0.449]}}
const before = {scope: "synthetic-scope", geometry_revision: "test-geometry", generation: 2,
  receiver_revision: ["synthetic-holding", 4, 7], standing: {turn: 1, holding: "synthetic-holding"},
  restep: {token: "isolated-lock", isolated: true, prepared: offer}}
const next = {...before, generation: 3, receiver_revision: ["synthetic-holding", 5, 8],
  standing: {...before.standing, turn: 2},
  restep: {token: null, isolated: true, acquired: {...offer, turn: 2}}}
const command = {action: "restep-sweep", token: before.restep.token, face: "A"}
assert.equal(claspReceipt(before, command, {}, next), null)
const qualifiedDisplay = claspReceipt(before, command, {context: next}, next)
assert.equal(qualifiedDisplay.turn, 2)
assert.equal(claspReceipt(before, {...command, face: "B"}, {context: next}, next), null)
assert.equal(claspReceipt(before, command, {context: next, refusal: "stale"}, next), null)
const reordered = {...next, restep: {...next.restep, acquired: {...next.restep.acquired,
  plane: {corners: [...offer.plane.corners].reverse()}}}}
assert.equal(claspReceipt(before, command, {context: reordered}, reordered), null)
const foreign = {...next, receiver_revision: ["foreign-holding", 5, 8]}
assert.equal(claspReceipt(before, command, {context: foreign}, foreign), null)
let displayWrites = 0
const display = {dataset: {}, set textContent(_text) {displayWrites++}}
showDetent(display, qualifiedDisplay)
showDetent(display, qualifiedDisplay)
assert.equal(displayWrites, 1)

console.log(JSON.stringify({
  candidate: revision, scope: "exact client methods with injected input, timing, view and transport observation",
  short_release_dispatches: 0, short_release_retains_local_token: true,
  above_screen_travel_gate_pointermove_dispatches: 0, pointerup_dispatches: 1,
  duplicate_pointerup_dispatches: 0, opposite_lateral_and_cancel_dispatches: 0,
  changed_context_dispatches: 0, drag_after_understage_opens_dispatches: 0,
  valid_local_context_retry_dispatches: 1, understage_restores: ["view", "selection", "focus"],
  stale_return_restores_old_lock: false, stale_return_server_refusal_witnessed: false,
  missing_reply_emits_detent: false, reply_reorders_corners_refused: true,
  foreign_reply_refused: true, duplicate_display_writes: 1
}, null, 2))
