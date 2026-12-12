import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {createHash} from "node:crypto"
import {readFileSync} from "node:fs"
import {fileURLToPath} from "node:url"
import {dependencyClosure} from "../../constitutional-invariants/engineering-round.mjs"

const root = new URL("../../../../", import.meta.url)
const git = (...args) => execFileSync("git",args,{cwd:fileURLToPath(root)})
const digest = value => createHash("sha256").update(value).digest("hex")
const read = name => JSON.parse(readFileSync(new URL(name,import.meta.url)))
const ledger = read("./continuity.json")
const native = read("./native.json")
const browser = read("./browser.json")
const r = JSON.parse(git("show",ledger.governing.commit+":"+ledger.governing.path))
const records = new Map(r.records.map(row => [row.id,row]))
const pin = definition => assert.equal(git("rev-parse",definition.commit+":"+definition.path).toString().trim(),definition.blob)
const near = (a,b) => assert.ok(Math.abs(a-b)<1e-10,`${a} differs from ${b}`)
const close = (a,b) => {assert.equal(a.length,b.length); a.forEach((v,i)=>near(v,b[i]))}
const toB = ([x,y,z]) => [x+3,z+5.02,.4-y]
const vectorB = ([x,y,z]) => [x,z,-y]

assert.equal(ledger.active,false)
assert.equal(records.size,145)
assert.equal(ledger.governing.revision,r.currentRevision)
assert.deepEqual(ledger.proposedNewIdentities,[])
assert.deepEqual(ledger.proposedAdoptedEdgeChanges,[])
for(const row of [...ledger.pending,...Object.values(ledger.refs)]) pin(row)
for(const row of ledger.protectedPaths) {
  pin(row)
  assert.deepEqual(readFileSync(new URL(row.path,root)),git("show",row.commit+":"+row.path))
}
const officeKeys=new Set()
for(const row of ledger.offices) {
  assert.ok(!officeKeys.has(row.key))
  officeKeys.add(row.key)
  assert.equal(row.authorizedAdoption,false)
  for(const key of [...row.authority,...row.precedent,...row.consumer]) assert.ok(ledger.refs[key])
  for(const id of row.ids) assert.ok(ledger.recordAnchors[id])
  for(const field of ["proposedInscription","positive","adverse","next"]) assert.ok(row[field].length>20)
}
for(const [id,anchor] of Object.entries(ledger.recordAnchors)) {
  const prior=records.get(id)
  assert.equal(anchor.recordSha256,digest(JSON.stringify(prior)))
  assert.equal(anchor.canonicalName,prior.canonicalName)
  assert.deepEqual(anchor.directedDependencyEdges,prior.directedDependencyEdges??[])
  assert.deepEqual(anchor.supportingThings,prior.supportingThings??[])
  assert.deepEqual(anchor.verification,prior.existingVerification??prior.verification)
}
const covered=[...new Set(ledger.offices.flatMap(row=>row.ids))].sort()
assert.deepEqual(covered,Object.keys(ledger.recordAnchors).sort())
assert.deepEqual(dependencyClosure(r,covered),ledger.conjointDependencies)

function signedHarbor(nativeRead,packet) {
  const h=nativeRead.harbor
  const p=nativeRead.phase
  assert.equal(h.positive_four.inside,true)
  near(h.positive_four.parameter,1)
  close(h.positive_four.uv,[.5,.5])
  assert.equal(h.exterior_four.inside,false)
  assert.ok(h.exterior_four.uv[0]>1 && h.inverse_residual<1e-12)
  assert.ok(h.through_stock_extent>0 && h.offset_slab_miss===true)
  close(h.reversed_interval,[1-h.interval[1],1-h.interval[0]])
  close(h.interval,[.18367346938775564,.30612244897959245])
  assert.notDeepEqual(h.survey_start,h.positive_four.point)
  assert.notDeepEqual(h.inlet_a,h.positive_four.point)
  close(h.inlet_b,toB(h.inlet_a))
  const [low,high]=h.seat_back_bounds
  close(h.blocked_a.map(p=>p[2]),[low[2],high[2]])
  near(p.pan_margin,-.15)
  assert.equal(p.opened.moving_pan_polygon,null)
  for(const phase of ["a","b"]) {
    assert.equal(p.eye[phase].hit.inside,true)
    assert.equal(p.light[phase].hit.inside,false)
    assert.ok(p.light[phase].hit.uv[1]>1)
  }
  if(!packet) return
  assert.equal((packet.regarding ?? packet.regard).available,true)
  assert.equal(packet.passage.standing,"REFUSED")
  close(packet.passage.interval,h.interval)
  near(packet.passage.extent,h.through_stock_extent)
  near(packet.passage.seat_pan_margin,-.15)
  assert.ok(packet.passage.closed_light.parameter>0)
  assert.equal(packet.passage.closed_light.inside,false)
  assert.equal(packet.passage.opened_polygon,null)
  const b=packet.chart==="B" || packet.side==="B"
  const endpoints=b?h.blocked_b:h.blocked_a
  packet.passage.signed_block.forEach((point,i)=>close(point,endpoints[i]))
}

for(const sampled of [native.baseline,native.latest]) {
  signedHarbor(sampled)
  assert.equal(sampled.geometry,ledger.identities.geometry)
  assert.equal(sampled.successors.framing_signed,true)
  assert.deepEqual(sampled.successors.reader_address,[.03,-.02])
  assert.ok(sampled.successors.first_predecessor_held)
  assert.match(sampled.successors.door_two,/no directed receiver/)
  assert.equal(sampled.anatomy.air_course.occupiedDisplacement,null)
  assert.equal(sampled.anatomy.air_course.transmissionRatio,null)
}

const candidate=native.candidate.result
assert.equal(candidate.authority,ledger.refs.harborAuthority.commit)
assert.equal(candidate.gauge.title,"THIS ONE OSCILLATIONING AIRINESS GAUGE")
for(const face of ["A","B"]) signedHarbor(native.baseline,candidate.charts[face])

// A static refusal label cannot discharge a missing, substituted or shifted block.
for(const corruption of [
  row=>row.passage.extent=0,
  row=>row.passage.signed_block[0][2]+=0.2,
  row=>row.passage.closed_light.inside=true,
  row=>row.regarding.available=false,
  row=>row.passage.opened_polygon=[]
]) {
  const altered=structuredClone(candidate.charts.A)
  corruption(altered)
  assert.throws(()=>signedHarbor(native.baseline,altered),assert.AssertionError)
}

assert.equal(browser.baseline.results.length,3)
assert.equal(browser.now.results.length,3)
for(const row of browser.baseline.results) assert.ok(row.exactReturn && !row.jointPresent)
for(const row of browser.now.results) {
  assert.equal(row.build,ledger.identities.harborAndHornServed)
  assert.equal(row.scope,ledger.identities.geometry)
  assert.ok(row.jointPresent && row.exactReturn && row.horn?.exactReturn)
  for(const reading of [row.a,row.b]) signedHarbor(native.latest,reading)
  assert.notDeepEqual(row.horn.aRight.normal,row.horn.aLeft.normal)
  near(row.horn.aRight.degrees,90)
  near(row.horn.aLeft.degrees,-90)
  assert.equal(row.horn.bRight.mount,null)
  assert.match(row.horn.bRight.consequential,/REFUSED/)
  // The Ribbon uses its own source chart. The receiving face uses World A/B.
  assert.deepEqual(row.horn.aRight.point,row.horn.bRight.point)
  assert.notDeepEqual(toB(row.horn.aRight.point),row.horn.bRight.point)
  row.horn.aRight.receiver.forEach((point,i)=>close(toB(point),row.horn.bRight.receiver[i]))
  assert.notDeepEqual(vectorB(row.horn.aRight.normal),row.horn.bRight.normal)
  assert.deepEqual(row.blocked,[])
}
assert.match(native.horn.unqualified,/ASSENT|assenting/)
assert.match(native.horn.duplicate,/duplicate/)
assert.match(native.horn.wrong_receiver,/wrong receiving/)
console.log(`Protected ${records.size} Registry identities, ${ledger.offices.length} continuity offices, ${covered.length} anchored identities, ${ledger.conjointDependencies.length} dependencies. Exact native/ordinary Harbor positives and adverse controls passed; mixed-chart Horn gap retained.`)
