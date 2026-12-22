// Run with node <this> <exact native checkout> <browser trace> <output JSON>.
import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {readFileSync, writeFileSync} from "node:fs"
import {join} from "node:path"

const [root, browserFile, output] = process.argv.slice(2)
const build = "10429fed8203683229db68378c7488942164ef42"
assert.equal(execFileSync("git", ["-C", root, "rev-parse", "HEAD"], {encoding:"utf8"}).trim(), build)
const load = name => readFileSync(join(root, "assets/js", name), "utf8")
const conjoint = load("at-rest-conjoint.js")
const aperture = load("at-rest-aperture.js")
const orbit = await import("data:text/javascript;base64," + Buffer.from(load("at-rest-orbit.js")).toString("base64"))
const slice = (source, from, to) => {
  const start = source.indexOf(from)
  const end = source.indexOf(to, start + from.length)
  assert.ok(start >= 0 && end > start, from)
  return source.slice(start, end)
}

class Vector {
  constructor(x, y, z) { Object.assign(this, {x, y, z}) }
  toArray() { return [this.x, this.y, this.z] }
  clone() { return new Vector(this.x, this.y, this.z) }
  copy(value) { Object.assign(this, value); return this }
  sub(value) { this.x -= value.x; this.y -= value.y; this.z -= value.z; return this }
  length() { return Math.hypot(this.x, this.y, this.z) }
  equals(value) { return this.toArray().every((coordinate, i) => coordinate === value.toArray()[i]) }
}

const native = Function("vector", "discard", [
  slice(conjoint, "const copyView =", "\n\nexport class"),
  "return class {",
  slice(conjoint, "  captureEntry() {", "\n  electWall()"),
  slice(conjoint, "  synchronize(context) {", "\n  clearCircuit()"),
  slice(conjoint, "  release(notify = true, restore = true) {", "\n}"),
  slice(aperture, "  viewFrom(eye, center) {", "\n  showTheatre("),
  slice(aperture, "  act(action) {", "\n  key(event)"),
  "}"
].join("\n"))(p => new Vector(...p), () => {})

const copy = p => ({...p, center: p.center.clone()})
const coordinates = p => ({...p, center: p.center.toArray()})
const difference = (a, b) => a.map((x,i) => x - b[i])
const sum = (a, b) => a.map((x,i) => x + b[i])
const radial = ({yaw, elevation, range}) => {
  const horizontal = range * Math.cos(elevation)
  return [horizontal * Math.sin(yaw), range * Math.sin(elevation), horizontal * Math.cos(yaw)]
}
const eye = view => sum(view.center.toArray(), radial(view))
const norm = Math.hypot
const near = (a, b, eps=1e-9) => norm(...difference(a,b)) < eps
const asView = view => ({center: new Vector(...view.center), yaw: view.yaw,
  elevation: view.elevation, range: view.range, zoom: view.zoom})
const describe = view => ({...coordinates(view), eye: eye(view),
  directionTowardCenter: radial(view).map(value => -value / view.range)})
const rawTrace = JSON.parse(readFileSync(browserFile, "utf8"))
const traces = (Array.isArray(rawTrace) ? rawTrace : rawTrace.traces).map(row =>
  Object.fromEntries(Object.entries(row).map(([k,v]) => [k, typeof v === "string" && v.startsWith("{") ? JSON.parse(v) : v])))

assert.deepEqual(traces.map(row => row.firstChart), ["B","A"])
for (const row of traces) {
  for (const [name, sample] of Object.entries(row)) {
    if (sample?.eye) assert.ok(near(sample.eye, eye(asView(sample))), name)
  }
  assert.deepEqual(row.filedPose.center, row.pivotedPose.center)
  assert.ok(norm(...difference(row.filedPose.eye, row.pivotedPose.eye)) > 0.01)
  assert.deepEqual(row.firstReentry, row.firstChart === "A" ? row.pivotedPose : row.filedPose)
  assert.deepEqual(row.acrossReentry, row.firstChart === "B" ? row.acrossEdited : row.acrossFiled)
  assert.deepEqual(row.repeatedFirst, row.firstReentry)
  assert.equal(row.exactFullReturn, true)
  assert.equal(row.reloadAtRest, true)
  assert.equal(row.newDetents, 0)
}

const bTrace = traces[0]
const aTrace = traces[1]
const start = asView(aTrace.filedPose)
const bFiled = asView(bTrace.filedPose)
const reportVector = () => ({textContent:"", hidden:false, open:false, dataset:{},
  replaceChildren(){}, setAttribute(){}, querySelector(){return reportVector()}, querySelectorAll(){return []}})

function harness(owner) {
  const scope = {owner, geometry_revision: "same-geometry", receiver_revision: "same-receiver",
    selected:{id:"ninth-perch", source:"signed-ninth"}}
  const original = copy(start)
  const context = new native()
  const calls = []
  Object.assign(context, {
    panel: reportVector(), circuit: reportVector(), localities:reportVector(),
    group:{parent:true, removeFromParent(){}, add(){}}, references:new Map(),
    geometry:{clear(){}}, tupleship:{layer:{}, panel:reportVector(), suspend(){}, clear(){}},
    controls(){}, draw(){}, clearCircuit(){}, clearLocalities(){}, releaseStory(){},
    restoreIndex(){}, restoreCageView(){}, readLocalities(){}, closePurchase(){},
    clearSupport(){}, showWall(){}, appliance:{
      context:scope, scene:{}, root:{dataset:{build}}, model:{view:copy(original), initial:copy(original)},
      aperture:{dataset:{renderer:"three"}}, renderer:{}, updateSelection(){}, invalidate(){},
      restoreBearing(){return false}, viewFrom:native.prototype.viewFrom,
      sendPreference(_event, message, callback){calls.push({message, callback})}
    }
  })
  for (const key of ["storyStatus","indexStatus","circuitReferences","sacralFiling",
    "inscriptionsOverlay","agentDrafts","zeros","zeroUpper","zeroLower","zeroExtent",
    "zeroSupport","bodyOffset","panReading","rayLineReading","seatPan","opticalOrigins",
    "fashioningReading","stringPanel","stringStatus","stringPointer","needlePanel",
    "needleStations","needleStatus","history","historyStatus","inscription","measures",
    "status","computering","offices","held"]) context[key] = reportVector()
  context.panel.open = true
  return {
    context,
    edit(dx,dy){orbit.pivotOrbit(context.appliance.model.view,dx,dy,700,800)},
    request(chart){context.read(chart); return calls.at(-1)},
    reply(call, chart, options={}){
      call.callback({reading:{chart, regarding:{reciprocal_from:eye(bFiled), reciprocal_toward:bFiled.center.toArray()}},
        token:"local-comparison", reference:chart, ...options})
    },
    current(){return describe(context.appliance.model.view)},
    start:describe(original),
    calls
  }
}

const open = (fixture, chart) => {
  const request = fixture.request(chart)
  assert.equal(request.message.action, chart)
  fixture.reply(request, chart)
  return fixture.current()
}

const baseline = {}
for (const first of ["B","A"]) {
  const h = harness(first)
  open(h, "A")
  const other = first === "A" ? "B" : "A"
  const filed = open(h,first)
  h.edit(24,9)
  const edited = h.current()
  const otherFiled = open(h, other)
  h.edit(-11,24)
  const otherEdited = h.current()
  const again = open(h, first)
  assert.deepEqual(again, first === "A" ? edited : filed)
  const otherAgain = open(h, other)
  assert.deepEqual(otherAgain, other === "A" ? otherEdited : otherFiled)
  const homeView = native.prototype.act.call(h.context.appliance, "return")
  assert.deepEqual(h.current(), h.start)
  assert.equal(homeView, undefined)
  const viewAtHome = h.current()
  h.context.release()
  assert.deepEqual(h.current(), h.start)
  assert.equal(h.context.chart, null)
  assert.equal(h.context.entry, null)
  baseline[first] = {filed, edited, otherFiled, otherEdited, again, otherAgain, viewAtHome,
    returned:h.current(), requests:h.calls.map(record => record.message.action)}
}

const pending = harness("pending-owner")
open(pending, "A")
const preRequest = pending.current()
const request = pending.request("B")
pending.edit(7,13)
const movedPending = pending.current()
pending.reply(request, "B")
assert.deepEqual(pending.current(), movedPending)
assert.equal(pending.context.chart, "B")
const afterPendingReturn = open(pending, "A")
assert.deepEqual(afterPendingReturn, preRequest)
const late = pending.request("B")
pending.context.release()
pending.reply(late, "B")
assert.equal(pending.context.chart, null)
assert.deepEqual(pending.current(),pending.start)

const stale = harness("earlier-owner")
open(stale, "A")
const staleRequest = stale.request("B")
stale.edit(-20, 10)
const afterEdit = stale.current()
stale.context.appliance.context = {...stale.context.appliance.context, receiver_revision:"new-receiver"}
stale.reply(staleRequest, "B")
assert.equal(stale.context.chart, null)
assert.equal(stale.context.entry, null)
assert.deepEqual(stale.current(), afterEdit)
assert.match(stale.context.status.textContent,/signed source changed/)

// Candidate only. Any save is inspection-local, associated with its owner, exact frame and epoch.
const scopeKey = ({owner, chartSource, receiver, geometry, build, epoch}) =>
  JSON.stringify([owner, chartSource, receiver, geometry, build, epoch])
function inspectionViews(entry, scope) {
  const views = new Map()
  const key = scopeKey(scope)
  let valid = true
  let active = null
  return {
    enter(chart, context) {
      active = valid && key === scopeKey(context) ? chart : null
    },
    save(chart, context, view, requested=false) {
      if (valid && active === chart && key === scopeKey(context) && !requested)
        views.set(chart, copy(view))
    },
    read(chart, context, fallback) {
      const saved = valid && key === scopeKey(context) && views.get(chart)
      return copy(saved || fallback)
    },
    clear(){views.clear(); active = null},
    close(){valid = false; views.clear(); active = null; return copy(entry)}
  }
}
const scope = {owner:"B-profile", chartSource:"NINTH", receiver:"r1", geometry:"g1", build, epoch:1}
const candidate = inspectionViews(start,scope)
const editedA = asView(aTrace.pivotedPose)
const editedB = asView(bTrace.pivotedPose)
candidate.enter("A",scope)
candidate.save("A",scope,editedA)
candidate.enter("B",scope)
candidate.save("B",scope,editedB)
candidate.save("A",scope,start)
candidate.save("B",scope,start,true)
candidate.save("B",{...scope,owner:"other"},start)
const retainedA = candidate.read("A", scope, start)
const retainedB = candidate.read("B", scope, bFiled)
assert.deepEqual(describe(retainedA),describe(editedA))
assert.deepEqual(describe(retainedB),describe(editedB))
const staleScope = {}
for (const [field, value] of Object.entries({owner:"other", receiver:"r2", chartSource:"other", geometry:"g2", build:"other", epoch:2})) {
  const got = candidate.read("B", {...scope,[field]:value}, bFiled)
  assert.deepEqual(describe(got),describe(bFiled))
  staleScope[field] = describe(got)
}
candidate.clear()
assert.deepEqual(describe(candidate.read("B",scope,bFiled)),describe(bFiled))
assert.deepEqual(describe(candidate.close()),describe(start))
candidate.save("B",scope,editedB)
assert.deepEqual(describe(candidate.read("B",scope,bFiled)),describe(bFiled))

const orbitAfter = copy(bFiled)
orbit.pivotOrbit(orbitAfter,24,19,700,800)
const fixedEye = copy(orbitAfter)
fixedEye.center.copy(new Vector(...difference(eye(bFiled),radial(fixedEye))))
assert.ok(near(eye(fixedEye),eye(bFiled)))
assert.ok(norm(...difference(eye(orbitAfter),eye(bFiled))) > 0.01)
assert.ok(near(orbitAfter.center.toArray(),bFiled.center.toArray()))
assert.equal(orbitAfter.range,bFiled.range)
assert.equal(orbitAfter.zoom,bFiled.zoom)

const det = ([u,v,w]) => u[0]*(v[1]*w[2]-v[2]*w[1]) - u[1]*(v[0]*w[2]-v[2]*w[0]) + u[2]*(v[0]*w[1]-v[1]*w[0])
const chart = ([x,y,z]) => [x,z,-y]
const pointB = ([x,y,z]) => [x+3,z+5.02,0.40-y]
const pointA = ([x,y,z]) => [x-3,0.40-z,y-5.02]
for (const record of traces)
  for (const posture of Object.values(record))
    if (posture?.eye)
      assert.ok(near(posture.eye,pointA(pointB(posture.eye))))
const sourceFrame = [[1,0,0],[0,1,0],[0,0,1]]
assert.equal(det(sourceFrame.map(chart)),1)
assert.equal(det([[-1,0,0],...[sourceFrame[1],sourceFrame[2]]]),-1)

const zoomProbe = harness("optics-control")
open(zoomProbe, "A")
open(zoomProbe, "B")
const sizeStart = zoomProbe.current()
const sizeApp = zoomProbe.context.appliance
sizeApp.moveRange = factor => orbit.rangeOrbit(sizeApp.model.view, factor, 100)
native.prototype.act.call(sizeApp,"magnify")
const magnified = zoomProbe.current()
assert.deepEqual(magnified.eye,sizeStart.eye)
assert.equal(magnified.zoom,1.2)
native.prototype.act.call(sizeApp,"toward")
const nearer = zoomProbe.current()
assert.equal(nearer.range,magnified.range*0.84)
assert.deepEqual(nearer.center,magnified.center)
const elevationAxis = [-Math.cos(bFiled.yaw),0,Math.sin(bFiled.yaw)]

const data = {
  build, traces, baseline,
  bWorldChart: Object.fromEntries(["filedPose","pivotedPose","firstReentry","home"].map(name => {
    const sample = bTrace[name]
    return [name,{eye:pointB(sample.eye),target:pointB(sample.center),
      direction:chart(difference(sample.center,sample.eye)).map(x=>x/sample.range),
      range:sample.range,zoom:sample.zoom}]
  })),
  pending:{preRequest,movedPending,afterPendingReturn,lateReplyIgnored:true,staleSourceIgnored:true},
  pivot:{sameStart:describe(bFiled), targetFixed:describe(orbitAfter), eyeFixedComparison:describe(fixedEye),
    targetFixedEyeTravel:norm(...difference(eye(orbitAfter),eye(bFiled))),
    eyeFixedTargetTravel:norm(...difference(fixedEye.center.toArray(),bFiled.center.toArray())),
    axes:{upNativeA:[0,1,0], upSignedB:chart([0,1,0]),
      elevationA:elevationAxis,elevationB:chart(elevationAxis)},
    rangeAndZoom:{sizeStart,magnified,nearer}},
  handedness:{source:det(sourceFrame), signedChart:det(sourceFrame.map(chart)), reflected:-1},
  candidate:{retainedA:describe(retainedA),retainedB:describe(retainedB), staleScope,homeClears:true,
    exactExit:describe(start), savedOnlyWhenActive:true, carriedAcrossReload:false, governsRuntime:false}
}
writeFileSync(output, JSON.stringify(data,null,2)+"\n")
