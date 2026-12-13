import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {readFileSync} from "node:fs"

const here = new URL("./", import.meta.url)
const read = path => JSON.parse(readFileSync(new URL(path, here), "utf8"))
const git = (...args) => execFileSync("git", args, {encoding:"utf8"}).trim()
const candidate = read("candidate.json")
const native = read("native.json")
const browser = read("browser.json")
const results = read("test-results.json")
const governance = "docs/architecture/constitutional-invariants/"
const baseline = candidate.buildReturn
const executable = candidate.executable

function checkPin({commit,path,blob}) {
  assert.match(commit, /^[a-f0-9]{40}$/)
  assert.equal(git("rev-parse",commit+":"+path),blob)
}

assert.equal(candidate.active,false)
assert.deepEqual(candidate.newIdentities,[])
assert.deepEqual(candidate.newDependencyEdges,[])
for (const pin of [candidate.authority,candidate.adopted,candidate.predecessor,candidate.bill.final]) checkPin(pin)
assert.equal(git("rev-parse","HEAD:"+candidate.adopted.path),candidate.adopted.blob)
assert.equal(git("rev-parse",executable+":"+candidate.adopted.path),candidate.adopted.blob)
for (const file of [
  governance+"constructioning-gate.mjs",
  governance+"engineering-round.mjs",
  governance+"expectations-v3.json",
  governance+"expectations-v10.json",
  governance+"expectations-v11.json",
  ".github/workflows/constitutional-gate.yml",
  "docs/engineering/hardening-appliance-hallway/check.mjs"
]) assert.equal(git("rev-parse","HEAD:"+file),git("rev-parse",baseline+":"+file))

const register = JSON.parse(git("show",baseline+":"+candidate.adopted.path))
assert.equal(register.currentRevision,"constitutional-invariants/2026-12-12.1")
assert.equal(register.records.length,145)
assert.equal(register.inheritanceSuccessions[0].records.length,14)
const named = new Map(register.records.map(record=>[record.id,record.canonicalName]))
const prior = JSON.parse(git("show",candidate.predecessor.commit+":"+candidate.predecessor.path))
assert.equal(candidate.inheritedOffices.length,12)
assert.deepEqual(candidate.inheritedOffices,prior.offices.map(({key,ids})=>({key,ids})))
for (const row of candidate.proposed) {
  for (const source of row.sources) checkPin(source)
  for (const {id,name} of row.anchors) assert.equal(named.get(id),name)
  assert.ok(row.contrary.length >= 3)
}

function near(actual, expected) {
  assert.ok(Math.abs(actual-expected)<1e-11)
}

function checkSigned(data) {
  assert.equal(data.executable,executable)
  assert.equal(data.synthetic_only,true)
  assert.deepEqual(data.storybooking.letters,[" ","É"," ","α"," "])
  assert.equal(data.storybooking.receipt,null)
  assert.equal(data.storybooking.writes_acquisition,false)
  assert.ok(data.storybooking.guards.includes("loser-readback"))
  assert.deepEqual(data.motor.elected,[0,1,3,6])
  assert.deepEqual(data.motor.turn_indices,[1,2])
  assert.equal(data.motor.original_piece_and_track_exact,true)
  assert.equal(data.motor.track_tail_scope,"YT far Wall")
  assert.equal(data.motor.first_furnished_tail.actualPinning,null)
  assert.equal(data.motor.held_older_during_draft,true)
  const [a,b] = [data.tamping.A,data.tamping.B]
  for (const [station,choice] of [[a,[0,.513044102343151,.858362248151041]],[b,[0,.858362248151041,-.513044102343151]]]) {
    const {square,away} = station
    assert.deepEqual(square.held_here,away.held_here)
    assert.equal(away.regarding.crossing.inside,true)
    assert.equal(away.projectioning.crossing.inside,false)
    assert.equal(away.independent_camera.inside_aperture,false)
    assert.equal(away.independent_camera.material,"joints-witness.json#/seam/string/4")
    assert.equal(away.joint,null)
    near(away.interval.extent,1)
    near(away.inverse_residual,0)
    away.axis.forEach((n,i)=>near(n,choice[i]))
  }
  assert.equal(data.helical.prepared_stations,17)
  assert.equal(data.helical.wheel,null)
  near(data.helical.a_step.up[1],.125)
  near(data.helical.b_step.up[2],-.125)
  const law = data.projectioning
  assert.equal(law.catalogue.letters.length,25)
  assert.deepEqual(law.catalogue.letters.slice(17,19).map(r=>[r.glyph,...r.interval]),[["N",.68,.72],["M",.72,.76]])
  assert.equal(law.opening.signed_open_faces,null)
  assert.equal(law.half_turn.receiving_assent,null)
  assert.equal(law.correspondence.ordered_signed_measure,null)
  assert.equal(law.reversed_order_refused,true)
  assert.equal(law.altered_interior_not_in_catalogue_scope,true)
  assert.equal(law.integrated_refusals.length,4)
}

function checkHarbor({exactReturn,charts}) {
  assert.equal(exactReturn,true)
  assert.deepEqual(charts.map(chart=>chart.chart),["A","B"])
  for (const chart of charts) {
    const {passage,regarding} = chart
    assert.equal(regarding.available,true)
    near(regarding.finite_four.forward_parameter,1)
    near(regarding.finite_four.exterior_uv[0],1.0625)
    near(passage.interval[0],.183673469387756)
    near(passage.interval[1],.306122448979592)
    near(passage.extent,.066900187981948)
    near(passage.seat_pan_margin,-.15)
    assert.equal(passage.standing,"REFUSED")
    assert.equal(passage.closed_light.inside,false)
    assert.equal(passage.opened_polygon,null)
  }
}

checkSigned(native)
assert.equal(browser.executable,executable)
assert.equal(results.mixPrecommit.tests,557)
assert.equal(results.mixPrecommit.failures,0)
assert.equal(results.focusedExUnit.tests,26)
assert.equal(browser.live.length,3)
assert.equal(browser.historical.length,3)
for (const row of browser.live) {
  assert.equal(row.exactReturn,true)
  assert.equal(row.canvas,1)
  assert.equal(row.iaStatus,404)
  assert.equal(row.workshopStatus,404)
  assert.deepEqual(row.rows.map(c=>c.ordinal),[0,1,2,3,4,5,6,7,8,9])
  assert.equal(row.refusals.length,8)
  assert.deepEqual(new Set(row.forwarded),new Set(["at-rest-context","at-rest-encompassing-read"]))
}
for (const row of browser.historical) {
  assert.equal(row.ia01,"independently complete")
  assert.equal(row.ia02,"bounded incoming request with evidence initially incomplete")
  assert.equal(row.ia03,"independently complete")
  assert.equal(row.staleTabRefused,true)
  assert.equal(row.externalRefused,true)
}
assert.equal(browser.isolatedOrdinary.sensory.length,3)
for (const row of browser.isolatedOrdinary.sensory) {
  assert.equal(row.turn,0)
  assert.equal(row.paperToThree,true)
  assert.equal(row.threeToPaper,true)
  assert.equal(row.paperReturn,true)
  assert.equal(row.zeroDepth[2],0)
  assert.match(row.expectedToneComparison,/0\.968085.*426\.0 Hz/)
  assert.equal(row.tamping.exactReturn,true)
  assert.equal(row.onwardRefused,true)
}
assert.equal(browser.isolatedOrdinary.roundabout.length,3)
for (const row of browser.isolatedOrdinary.roundabout) {
  assert.equal(row.geometry,candidate.geometry)
  assert.equal(row.exactReturnA,true)
  assert.equal(row.exactReturnB,true)
  checkHarbor(row.harbor)
  assert.equal(row.horn.exactReturn,true)
  assert.match(row.projectioningRefusal,/Integrated Projectioning HELD/)
}
const [helical] = browser.isolatedOrdinary.helical
assert.equal(helical.exactReturn,true)
assert.equal(helical.connectedReconnect,true)
assert.equal(helical.serviceRestart,false)
assert.equal(helical.first.door,helical.successor.door)
assert.equal(helical.first.occasion,helical.successor.predecessor)
assert.notEqual(helical.first.pocket,helical.successor.source)
assert.equal(helical.successor.materialReceipt,null)

const contrary = [
  [native,checkSigned,row=>{row.tamping.B.away.projectioning.crossing.inside=true}],
  [native,checkSigned,row=>{row.motor.original_piece_and_track_exact=false}],
  [native,checkSigned,row=>{row.projectioning.half_turn.receiving_assent=true}],
  [browser.isolatedOrdinary.roundabout[0].harbor,checkHarbor,row=>{row.charts[1].passage.interval[0]=0}],
  [browser.isolatedOrdinary.roundabout[0].harbor,checkHarbor,row=>{row.charts[0].regarding.available=false}]
]
for (const [source,verify,mutate] of contrary) {
  const sample = structuredClone(source)
  mutate(sample)
  assert.throws(()=>verify(sample),assert.AssertionError)
}
console.log("145 inherited CI, 14 adopted offices, 12 continuity offices. Signed readbacks, protected source identity, IA scope, exact Return and five deliberate evidence mutations passed.")
