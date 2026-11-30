import assert from "node:assert/strict"
import {readFileSync} from "node:fs"
import {assemble, distance, scenes, sources, valveSection} from "./assembly.js"

const data = Object.fromEntries(Object.entries(sources).map(([key,path])=>[
  key,JSON.parse(readFileSync(new URL(path,import.meta.url))),
]))
const original = JSON.stringify(data)
const result = assemble(data)
const byId = new Map(result.items.map(item=>[item.id,item]))
assert.equal(byId.size,result.items.length)
assert.equal(result.frozen,data.world.frozen)
assert.equal(result.world,data.world.world)
assert.equal(data.joints.frozen,result.frozen)
assert.equal(data.perch.frozenPose,result.frozen)
assert.equal(JSON.stringify(data),original)

for (const item of result.items) {
  assert.ok(item.views.every(view=>view in scenes),item.id)
  for (const point of [item.anchor,...item.paths.flat()]) {
    assert.ok(point?.length===3 && point.every(Number.isFinite),item.id)
  }
  if (item.status==="YELLOW") assert.ok(item.next && item.paths.some(path=>path.length>=2),item.id)
  const body=readFileSync(new URL(item.source,import.meta.url))
  assert.ok(body.length,item.source)
}
const coil=byId.get("road").paths[0]
assert.equal(coil.length,145)
for (const [i,n] of [24,48].entries()) assert.ok(distance(result.footingPoints[i],coil[n])<1e-12)
assert.deepEqual(result.phases,[24,36,48].map(index=>coil[index]))
assert.equal(data.coil.coilingInvariants.footingOffsetTurn,.125)
assert.equal(data.coil.coilingInvariants.framingOffsetTurn,.25)
assert.deepEqual(result.displaySeam,[[2.1,1.65,-1.035],[3.9,1.65,-1.035]])
assert.notEqual(result.displaySeam[0][1],data.joints.stock["cb:monitor"][0][1])
assert.equal(byId.get("cage-office").paths.length,0)
assert.deepEqual(byId.get("cage-office").anchor,byId.get("staging-door").anchor)
assert.notDeepEqual(byId.get("cage-office").anchor,byId.get("cage").anchor)
assert.deepEqual(byId.get("harbor").anchor,[3.42,1.55,-2.18])
assert.equal(byId.get("pan-refusal").status,"REFUSED")
assert.equal(byId.get("plane-miss").status,"REFUSED")
assert.ok(data.joints.axle.crossing[0]>data.joints.stock["cb:square-axle"][1][0])
assert.ok(Math.abs(data.joints.axle.panOverlap[1][1]-data.joints.axle.panOverlap[0][1]-.025)<1e-12)
const checkValve = fraction => valveSection(fraction,result.valve.width,result.valve.cube).margin
assert.ok(checkValve(0)<0 && checkValve(.5)<0 && checkValve(1)>0)
assert.ok(Math.abs(checkValve(11/12))<1e-12)
assert.ok(Math.abs(checkValve(1)-data.joints.axle.clearance)<1e-12)
assert.equal(data.perch.computering.preview.receipt,null)
console.log(`Verified ${byId.size} localities, inherited points and margins, finite refusals and frozen pose.`)
