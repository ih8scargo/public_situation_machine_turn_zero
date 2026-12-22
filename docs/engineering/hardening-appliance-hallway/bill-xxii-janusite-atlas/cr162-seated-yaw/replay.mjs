// node replay.mjs PINNED_CHECKOUT NATIVE_JSON
// Execute the pinned local camera and controller methods with a deterministic reply queue.
import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {readFileSync, writeFileSync} from "node:fs"
import {resolve} from "node:path"
import {runInNewContext} from "node:vm"
import {fileURLToPath} from "node:url"

const [checkout, nativePath] = process.argv.slice(2)
const native = JSON.parse(readFileSync(nativePath))
const revision = execFileSync("git", ["rev-parse", "HEAD"], {cwd: checkout}).toString().trim()
assert.equal(revision, native.executable)

const file = name => readFileSync(resolve(checkout, "assets/js", name), "utf8")
const apert = file("at-rest-aperture.js")
const conjoint = file("at-rest-conjoint.js")
const {pivotOrbit, rangeOrbit} = await import("data:text/javascript;base64," +
  Buffer.from(file("at-rest-orbit.js")).toString("base64"))

class Vector {
  constructor(x, y, z) { this.set(x, y, z) }
  set(x, y, z) { Object.assign(this, {x, y, z}); return this }
  toArray() { return [this.x, this.y, this.z] }
  clone() { return new Vector(...this.toArray()) }
  copy(p) { return this.set(...p.toArray()) }
  equals(p) { return this.x === p.x && this.y === p.y && this.z === p.z }
  sub(p) { return this.set(this.x - p.x, this.y - p.y, this.z - p.z) }
  add(p) { return this.set(this.x + p.x, this.y + p.y, this.z + p.z) }
  length() { return Math.hypot(this.x, this.y, this.z) }
  dot(p) { return this.x * p.x + this.y * p.y + this.z * p.z }
  cross(p) { return this.set(this.y * p.z - this.z * p.y, this.z * p.x - this.x * p.z, this.x * p.y - this.y * p.x) }
  normalize() { const n = this.length(); return this.set(this.x / n, this.y / n, this.z / n) }
}
const v = p => new Vector(...p)
const clone = view => ({...view, center: view.center.clone()})
const vector = p => v(p)
const noop = () => {}
const slice = (source, start, end) => {
  const first = source.indexOf(start)
  const last = source.indexOf(end, first + start.length)
  assert(first >= 0 && last > first, start)
  return source.slice(first, last)
}
const bindings = {THREE: {Vector3: Vector}, vector, pivotOrbit, rangeOrbit, discard: noop, fieldOfView: 44}
const viewModel = runInNewContext(
  slice(apert, "function viewModel(data)", "\nfunction snapshot(") + "\nviewModel", bindings
)
const motion = runInNewContext(`({
  ${slice(apert, "  viewFrom(eye, center)", "\n  showTheatre(")},
  ${slice(apert, "  draw() {", "    if (this.architecture?.updateEye)")}},
  ${slice(apert, "  orbit(dx, dy)", "\n  regardCard(")}
})`.replace(/\n  }\n\n  pan/g, "\n  },\n\n  pan")
    .replace(/\n  }\n\n  moveRange/g, "\n  },\n\n  moveRange")
    .replace(/\n  }\n\n  act/g, "\n  },\n\n  act")
    .replace(/\n  }\n\n  key/g, "\n  },\n\n  key"), bindings)

const methods = runInNewContext(
  slice(conjoint, "const copyView", "\nexport class") +
  "\n;({" + [
    slice(conjoint, "  captureEntry()", "\n  electWall("),
    slice(conjoint, "  synchronize(context)", "\n  disconnect("),
    slice(conjoint, "  disconnect()", "\n  reconnect("),
    slice(conjoint, "  reconnect(context)", "\n  read(action"),
    slice(conjoint, "  read(action, afterRead)", "\n  clearCircuit("),
    slice(conjoint, "  close(restoreFocus", "\n  release("),
    slice(conjoint, "  release(notify", "\n}")
  ].join(",\n") + "})", bindings
)

const signedPoint = ([x, y, z]) => [x + 3, z + 5.02, .4 - y]
const signedVector = ([x, y, z]) => [x, z, -y]
const inverse = ([x, y, z]) => [x - 3, .4 - z, y - 5.02]
const delta = (a, b) => v(a).sub(v(b)).toArray()
const distance = (a, b) => Math.hypot(...delta(a, b))
const near = (a, b) => assert(Math.abs(a - b) < 1e-10, `${a} != ${b}`)
const node = () => ({open: false, hidden: false, textContent: "", dataset: {}, replaceChildren: noop,
  isConnected: true, focus: noop})
const makeContext = (owner, source = "registered-ninth") => ({
  owner, geometry_revision: "fixed-geometry", receiver_revision: "fixed-receiver",
  selected: {id: "ninth-perch", source}, motorTurn: 0, debit: null
})
const serialized = view => JSON.stringify({...view, center: view.center.toArray()})

function harness(owner) {
  const model = viewModel(native.view_source)
  const {initial} = model
  const requests = []
  let focusReturns = 0
  const camera = {
    position: v([0, 0, 0]), lookAt(target) { this.target = target.clone() },
    updateMatrixWorld: noop, updateProjectionMatrix: noop
  }
  const app = {
    ...motion, model, camera, context: makeContext(owner), root: {dataset: {build: revision}},
    canvas: {clientWidth: 619, clientHeight: 620}, aperture: {dataset: {}},
    renderer: true, scene: {add: noop}, invalidate: noop, updateSelection: noop,
    restoreBearing: () => false,
    sendPreference(_event, payload, reply) {
      if (payload.action === "return") return reply({})
      requests.push({payload, reply})
    }
  }
  const state = {
    ...methods, appliance: app, references: new Map(),
    summary: {...node(), focus() { focusReturns++ }},
    panel: {...node(), open: true},
    group: {removeFromParent: noop, add: noop}, geometry: {clear: noop},
    tupleship: {suspend: noop, clear: noop, panel: node()},
    controls: noop, releaseStory: noop, restoreIndex: noop, restoreCageView: noop,
    draw: noop, clearCircuit: noop, clearLocalities: noop, readLocalities: noop,
    clearSupport: noop, showWall: noop, closePurchase: noop
  }
  for (const name of ("storyStatus indexStatus circuit circuitReferences sacralFiling localities " +
    "inscriptionsOverlay agentDrafts zeros zeroUpper zeroLower zeroExtent zeroSupport bodyOffset " +
    "panReading rayLineReading opticalOrigins fashioningReading stringPanel stringStatus stringPointer " +
    "needlePanel needleStations needleStatus history historyStatus inscription measures status computering offices held").split(" ")) {
    state[name] = node()
  }

  function finish(chart, request = requests.shift(), extra = {}) {
    assert(request, "The controller issued a request")
    const {from, toward} = native.optical.reciprocal_eye
    request.reply({reading: {chart, regarding: {reciprocal_from: from, reciprocal_toward: toward}},
      token: "synthetic-read", reference: chart, ...extra})
  }

  function switchTo(chart) { state.read(chart); finish(chart) }
  function key(name) { app.key({key: name, preventDefault: noop}) }
  function pose() {
    app.draw()
    const C = camera.position.toArray()
    const T = camera.target.toArray()
    const d = v(T).sub(v(C)).normalize().toArray()
    return {chart: state.chart ?? null, client_view_A: {
      camera: C, target: T, bearing: d, yaw: model.view.yaw, elevation: model.view.elevation,
      range: model.view.range, zoom: model.view.zoom
    }, re_expressed_B: {camera: signedPoint(C), target: signedPoint(T), bearing: signedVector(d)}}
  }
  return {state, app, model, initial, requests, finish, switchTo, key, pose,
    current: () => serialized(model.view), focusReturns: () => focusReturns}
}

const actual = {}
for (const first of ["A", "B"]) {
  const h = harness(`baseline-${first}`)
  const initial = h.current()
  const another = first === "A" ? "B" : "A"
  h.switchTo(first)
  const firstBefore = h.pose()
  h.key(first === "A" ? "ArrowLeft" : "ArrowRight")
  const yawOnly = h.pose()
  h.key(first === "A" ? "ArrowUp" : "ArrowDown")
  h.key(first === "A" ? "+" : "PageUp")
  const firstEdited = h.pose()
  h.switchTo(another)
  const anotherBefore = h.pose()
  h.key(another === "A" ? "ArrowLeft" : "ArrowRight")
  h.key(another === "A" ? "ArrowUp" : "ArrowDown")
  const anotherEdited = h.pose()
  h.switchTo(first)
  const firstBack = h.pose()
  h.switchTo(another)
  const anotherBack = h.pose()
  // A preserves the last A edit; B reconstructs the filed pose.
  assert.deepEqual(firstBack.client_view_A, (first === "A" ? firstEdited : firstBefore).client_view_A)
  assert.deepEqual(anotherBack.client_view_A, (another === "A" ? anotherEdited : anotherBefore).client_view_A)
  h.state.close(true)
  assert.equal(h.current(), initial)
  assert.equal(h.focusReturns(), 1)
  assert.equal(h.app.context.motorTurn, 0)
  assert.equal(h.app.context.debit, null)
  const reload = harness(`baseline-${first}`)
  assert.equal(reload.current(), initial)
  actual[first] = {firstBefore, yawOnly, firstEdited, anotherBefore, anotherEdited, firstBack, anotherBack,
    returnExact: true, focusReturnCalled: true, modelReloadExact: true}
}
const untouched = harness("untouched")
untouched.switchTo("B")
const filedB = untouched.pose()
untouched.switchTo("A")
untouched.switchTo("B")
assert.deepEqual(untouched.pose(), filedB)

const pending = harness("pending")
pending.switchTo("A")
const pendingA = pending.pose()
pending.state.read("B")
pending.key("ArrowLeft")
const pendingEdited = pending.pose()
pending.finish("B")
const pendingB = pending.pose()
assert.deepEqual(pendingB.client_view_A, pendingEdited.client_view_A)
pending.switchTo("A")
assert.deepEqual(pending.pose().client_view_A, pendingA.client_view_A)
pending.state.read("B")
const staleReply = pending.requests.shift()
pending.app.context = makeContext("pending", "new-source")
pending.state.synchronize(pending.app.context)
const afterInvalidation = pending.current()
pending.finish("B", staleReply)
assert.equal(pending.current(), afterInvalidation)
assert.equal(pending.state.chart, null)

const reconnect = harness("reconnect")
reconnect.switchTo("B")
reconnect.key("ArrowRight")
const reconnectEdit = reconnect.pose()
reconnect.state.disconnect()
reconnect.state.reconnect(reconnect.app.context)
reconnect.finish("A")
reconnect.finish("B")
assert.deepEqual(reconnect.pose(), reconnectEdit)
reconnect.key("Home")
assert.equal(reconnect.current(), serialized(reconnect.initial))
assert.equal(reconnect.state.chart, "B") // Camera Home alone leaves the chart elected.

function candidate(owner) {
  const h = harness(owner)
  const saved = new Map()
  let source = h.app.context
  h.begin = chart => {
    if (source !== h.app.context) {
      saved.clear()
      source = h.app.context
    }
    const previous = h.state.chart
    h.state.read(chart)
    const filed = harness("canonical-candidate")
    filed.switchTo(chart)
    return () => {
      if (source === h.app.context && previous) saved.set(previous, clone(h.model.view))
      h.finish(chart)
      if (source === h.app.context && h.state.chart === chart) {
        h.model.view = clone(saved.get(chart) || filed.model.view)
      }
      return h.pose()
    }
  }
  h.enter = chart => h.begin(chart)()
  h.return = () => { h.state.close(); saved.clear() }
  h.reset = () => { h.return(); h.key("Home") }
  return h
}

const proposed = {}
for (const first of ["B", "A"]) {
  const h = candidate(`candidate-${first}`)
  const original = h.current()
  const another = first === "A" ? "B" : "A"
  h.enter(first)
  h.key("ArrowLeft")
  const firstEdit = h.pose()
  h.enter(another)
  h.key("ArrowUp")
  const anotherEdit = h.pose()
  assert.deepEqual(h.enter(first), firstEdit)
  assert.deepEqual(h.enter(another), anotherEdit)
  h.return()
  assert.equal(h.current(), original)
  const own = candidate(`other-${first}`)
  assert.notDeepEqual(own.enter(another), anotherEdit)
  h.state.panel.open = true
  const freshB = h.enter("B")
  assert.deepEqual(freshB, filedB)
  h.key("ArrowRight")
  h.reset()
  assert.equal(h.current(), original)
  h.state.panel.open = true
  assert.deepEqual(h.enter("B"), freshB)
  proposed[first] = {firstEdit, anotherEdit, bothRestored: true, otherOwnerIndependent: true, resetCleared: true, fullReturnExact: true}
}

const candidatePending = candidate("candidate-pending")
candidatePending.enter("A")
const complete = candidatePending.begin("B")
candidatePending.key("ArrowLeft")
const retainedOutgoing = candidatePending.pose()
assert.deepEqual(complete(), filedB)
assert.deepEqual(candidatePending.enter("A"), retainedOutgoing)

const body = native.eyes.A[0].eye.origin
const sourceRay = native.eyes.A[0].eye.direction
const yaw = 12 * Math.PI / 180
const pitch = 8 * Math.PI / 180
const signedLook = [-Math.sin(yaw) * Math.cos(pitch), Math.sin(pitch), Math.cos(yaw) * Math.cos(pitch)]
const fixedLook = {eye: body, before: sourceRay, after: signedLook,
  targetAtTwo: v(body).add(v(signedLook).set(...signedLook.map(x => 2 * x))).toArray(),
  axes: {yaw: [0, -1, 0], pitch: [-Math.cos(yaw), 0, -Math.sin(yaw)]},
  B: {eye: signedPoint(body), before: signedVector(sourceRay), after: signedVector(signedLook)}}
const pitchForward = v(fixedLook.axes.pitch).cross(v([-Math.sin(yaw), 0, Math.cos(yaw)]))
near(pitchForward.y, 1)
const bodySwing = {travel: distance(body, native.eyes.A[1].eye.origin), pivot: native.eyes.A[1].sacral}
const orbitBefore = actual.B.firstBefore
const orbitAfter = actual.B.yawOnly
near(orbitAfter.client_view_A.range, orbitBefore.client_view_A.range)
assert.deepEqual(orbitAfter.client_view_A.target, orbitBefore.client_view_A.target)
const orbitTravel = distance(orbitBefore.client_view_A.camera, orbitAfter.client_view_A.camera)
near(orbitTravel, 2 * orbitBefore.client_view_A.range * Math.cos(orbitBefore.client_view_A.elevation) *
  Math.sin(Math.abs(orbitAfter.client_view_A.yaw - orbitBefore.client_view_A.yaw) / 2))
near(distance(inverse(orbitAfter.re_expressed_B.camera), orbitAfter.client_view_A.camera), 0)

const artifactDir = fileURLToPath(new URL(".", import.meta.url))
delete native.view_source
const evidence = {revision, native, fixedLook, bodySwing, orbitTravel, actual, filedB,
  pending: {pendingA, pendingEdited, pendingB, returnsOldA: true, invalidatedLateReplyIgnored: true},
  reconnect: {sameInspectionPosePreserved: true, homeRestoredInauguralCamera: true, homeLeavesChartElected: true},
  candidate: {scope: "detached same-inspection comparison", proposed,
    pendingPolicy: "Movement before the accepted reply belongs to the outgoing view. The incoming view restores only on acceptance.", retainedOutgoing}}
writeFileSync(resolve(artifactDir, "evidence.json"), JSON.stringify(evidence, null, 2) + "\n")

// Equal-scale views of the same physical geometry. Signed B chart is a proper coordinate change.
const svg = [
  '<svg xmlns="http://www.w3.org/2000/svg" width="1140" height="613" viewBox="0 0 1140 613" role="img" aria-labelledby="title desc">',
  '<title id="title">Fixed seated Eye and reciprocal camera orbit</title>',
  '<desc id="desc">Two signed plans show seated Look rotating around one Eye, and a filed reciprocal camera orbiting the same target from two distinct positions. Fixed Table diameter and SEAM are shown in both.</desc>',
  '<rect width="1140" height="613" fill="#f6f5ee"/>',
  '<style>text{font:15px sans-serif;fill:#172c31}.headline{font-weight:700;font-size:28px}.panel{font-weight:700;font-size:19px}.small{font-size:13px}.point{font-size:13px;font-weight:650;paint-order:stroke;stroke:#fcfcf8;stroke-width:4;stroke-linejoin:round}</style>',
  '<defs><marker id="ray" markerWidth="8" markerHeight="8" refX="6" refY="4" orient="auto"><path d="M1 1 L6 4 L1 7" fill="none" stroke="#08757b" stroke-width="1.2"/></marker></defs>'
]
const text = (x, y, words, cls = "point") =>
  svg.push(`<text x="${x}" y="${y}" class="${cls}">${words}</text>`)
const line = (points, color, width, dash = "", marker = false) =>
  svg.push(`<polyline points="${points.map(pair => pair.map(v => v.toFixed(2)).join(",")).join(" ")}" fill="none" stroke="${color}" stroke-width="${width}" stroke-linecap="round"${dash ? ` stroke-dasharray="${dash}"` : ""}${marker ? ' marker-end="url(#ray)"' : ""}/>`)
const dot = ([x, y], color, r = 4.2) =>
  svg.push(`<circle cx="${x}" cy="${y}" r="${r}" fill="${color}"/>`)
text(27, 43, "Seated Look and reciprocal camera orbit", "headline")
text(28, 72, "The same fixed references, signed twice. The camera paths shown are external views of the seated locality.", "small")
for (const [i, chart] of ["A", "B"].entries()) {
  const left = 26 + 553 * i
  const transform = chart === "A" ? p => p : signedPoint
  const depth = chart === "A" ? 2 : 1
  const eye = transform(fixedLook.eye)
  const origin = [left + 228, 448]
  const pr = p => [origin[0] + 61 * (p[0] - eye[0]), origin[1] - 61 * (p[depth] - eye[depth])]
  const plane = p => pr(transform(p))
  svg.push(`<rect x="${left}" y="100" width="535" height="405" fill="#fcfcf8" stroke="#cbd7cd" rx="12"/>`)
  text(left + 17, 132, `Signed chart ${chart}`, "panel")
  text(left + 17, 156, chart === "A" ? "+X right, +Z up · Elevation is +Y" : "+X′ right, +Y′ up · Elevation is −Z′", "small")

  const table = native.diameter[chart]
  line([pr(table.from), pr(table.toward)], "#967035", 5)
  const tableMid = pr(table.from).map((x, j) => (x + pr(table.toward)[j]) / 2)
  text(tableMid[0] - 27, tableMid[1] + 24, "Table THREE")
  line(native.seam.map(plane), "#9a9b7a", 3)
  const seam = plane(native.seam[0])
  text(seam[0] - 8, seam[1] - 15, "Working SEAM")

  const before = orbitBefore.client_view_A
  const after = orbitAfter.client_view_A
  line([plane(before.camera), origin], "#7e59a5", 1.6, "4 4")
  line([plane(after.camera), origin], "#7e59a5", 1.6)
  const arc = Array.from({length: 21}, (_, j) => {
    const current = before.yaw + (after.yaw - before.yaw) * j / 20
    const horizontal = before.range * Math.cos(before.elevation)
    return plane([before.target[0] + horizontal * Math.sin(current), before.camera[1],
      before.target[2] + horizontal * Math.cos(current)])
  })
  line(arc, "#7e59a5", 3)
  dot(plane(before.camera), "#7e59a5")
  dot(plane(after.camera), "#7e59a5")
  const c0 = plane(before.camera)
  const c1 = plane(after.camera)
  text(c0[0] + 10, c0[1] - 12, "Filed camera")
  text(c1[0] - 115, c1[1] + 23, "Camera after yaw")

  line([origin, plane(v(fixedLook.eye).add(v([0, 0, 2])).toArray())], "#08757b", 1.5, "4 4")
  line([origin, plane(fixedLook.targetAtTwo)], "#08757b", 2.7, "", true)
  dot(origin, "#08757b", 6)
  text(origin[0] + 10, origin[1] + 29, "Fixed Eye / B orbit target")
  text(origin[0] - 124, origin[1] - 92, "Seated Look")
  line([[left + 22, 480], [left + 83, 480]], "#172c31", 1.2)
  text(left + 91, 484, "1 EX-TENT", "small")
}
text(28, 547, "Seated Look · 12° yaw and 8° elevation · Eye travel 0.000000 EX-TENT", "small")
text(28, 572, "Actual reciprocal yaw · 0.321750554 → 0.078137554 rad · Camera travel 1.152702575 EX-TENTS", "small")
text(28, 596, "Native Sacral PRETEND · a separate +12° body rotation moves Eye 0.036584962 EX-TENT", "small")
svg.push("</svg>")
writeFileSync(resolve(artifactDir, "pivots.svg"), svg.join("\n") + "\n")
