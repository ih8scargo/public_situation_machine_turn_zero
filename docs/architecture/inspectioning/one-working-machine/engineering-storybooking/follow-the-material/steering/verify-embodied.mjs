import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"
import {prepare,sources,start,currentTerm} from "./model.mjs"
import {installAppliance} from "./appliance.mjs"
import {installComputing,beginStringing,enterStringing} from "./computation.mjs"
import {installHarbor,executiveReadiness} from "./harbor.mjs"
import {composedAtRest} from "./restep.mjs"
import {inhabit} from "./inhabit.mjs"
import {verifySource} from "./registration.mjs"
import {furnishTheatre,installTheatre} from "./theatre.mjs"
import {originate,validateOrigin,transformOrigin,pinnedLine,validatePin,pullLabor,reappointMeasure,openingTab,workingTable} from "./embodied-geometry.mjs"
import {installEmbodied,openEmbodied,inauguralAct,turnDoors,currentMaterial,bindMaterial,restandNeighbor} from "./embodied-use.mjs"

const root=new URL("../../../../../../../",import.meta.url)
const data=Object.fromEntries(await Promise.all(Object.entries(sources).map(async ([key,path])=>{
  const bytes=await readFile(new URL(path,root))
  await verifySource(key,bytes)
  return [key,JSON.parse(bytes)]
})))
const geometry=prepare(data,{minLevel:-2})
const origin=originate(geometry)
const theatre=furnishTheatre(geometry,origin)
const close=(a,b)=>assert.ok(Math.abs(a-b)<1e-8,a+" differs from "+b)
assert.equal(validateOrigin(geometry,origin),true)
assert.equal(origin.standing.id,"AI:landinging")
assert.equal(origin.seat[1],1)
assert.ok(origin.down[1]<0)
assert.equal(origin.seam.span,4)
assert.equal(origin.splits[0],4)
assert.equal(origin.monitor.origin,geometry.motor.composition.monitor.origin)
assert.equal(origin.medium.origin,origin.sacral)
assert.notEqual(origin.medium.measure,2)
close(origin.lock.point[1],1)
assert.ok(origin.zeroeth.direction[1]>0 && origin.zeroeth.direction[2]>0)
assert.equal(origin.apron.support, origin.next.id)
const mutation = (edit,expected) => {
  const copy=structuredClone(origin)
  edit(copy)
  assert.throws(()=>validateOrigin(geometry,copy),expected)
}
mutation(g=>g.next.center[1]++, /displaced center/)
mutation(g=>g.here.corners.reverse(), /ordered FOUR/)
mutation(g=>g.here.basis[0]=g.here.basis[1], /incompatible ordered basis/)
mutation(g=>g.zeroeth.from=[g.zeroeth.from[0]+1,...g.zeroeth.from.slice(1)], /detached ZEROETH/)
mutation(g=>g.standing.paths[0][0][1]++, /circular Landinging/)
mutation(g=>g.seam.projected[0][1]++, /SEAM/)
mutation(g=>g.cup[1]++, /seated and optical/)
const comparison={basis:[[0,0,-1],[0,1,0],[1,0,0]],translation:[1,2,3]}
const moved=transformOrigin(geometry,origin,comparison)
assert.equal(validateOrigin(geometry,moved,comparison),true)
assert.throws(()=>validateOrigin(geometry,moved),/displaced center/)
assert.throws(()=>validateOrigin(geometry,moved,{...comparison,basis:[[0,0,1],[0,1,0],[1,0,0]]}),/Incompatible conjoint/)
const inheritedLine=pinnedLine(origin)
const updatedLine=pinnedLine(origin,theatre.gallery[0].toward,inheritedLine)
assert.equal(validatePin(origin,updatedLine),true)
assert.deepEqual(updatedLine.from,inheritedLine.from)
assert.throws(()=>validatePin(origin,{...updatedLine,from:[...updatedLine.toward]}),/detached Line/)
const tab=openingTab()
assert.deepEqual(tab.origin,[0,-.9,0])
const apertureSource=await readFile(new URL(tab.source.split("#")[0],root),"utf8")
for(const [key,value] of Object.entries(tab.purchase).filter(([,v])=>typeof v==="number")) {
  assert.ok(apertureSource.includes('"' + key + '" => '+value))
}
const gesture={start:[0,-.9,0],end:[0,-1.21,0],raw:[0,61],method:"pointer"}
assert.equal(pullLabor(origin,{...gesture,end:[.5,-.9,0]}),null)
const pull=pullLabor(origin,gesture)
const scaled=pullLabor(origin,{...gesture,raw:[0,122],method:"touch"})
close(pull.directed,scaled.directed)
close(pull.measure.value,scaled.measure.value)
assert.equal(pull.measure.gain,null)
const amended=remeasureWitness(pull)
function remeasureWitness(record){return reappointMeasure(record,2.7)}
assert.equal(amended.measure.predecessor,pull.measure)
assert.equal(amended.start,pull.start)
assert.equal(amended.measure.value,2.7)
const seed=installTheatre(installAppliance(installHarbor(installComputing(composedAtRest(inhabit(start()),geometry)))))
let state=installEmbodied(seed,false,origin)
assert.equal(inauguralAct(state,geometry,theatre,origin,"step-within"),state)
assert.equal(state.aboard,false)
const rested=installEmbodied(seed,true,origin)
assert.equal(rested.embodied.phase,"interior")
assert.deepEqual(rested.embodied.occasions,[])
assert.equal(rested.embodied.labor,null)
state=openEmbodied(state,origin,gesture)
assert.equal(state.embodied.phase,"exterior")
assert.equal(state.aboard,false)
for(const act of ["puff-theatre","step-within"])state=inauguralAct(state,geometry,theatre,origin,act)
assert.equal(state.aboard,true)
assert.deepEqual(state.inhabitation.rooms,{})
const interior=state
for(let i=0;i<8;i++) state=turnDoors(state,1,theatre.gallery.length)
assert.equal(state.embodied.viewing,0)
assert.equal(state.embodied.occasions,interior.embodied.occasions)
for(const act of ["puff-door","step-groundward","poof-pocket","step-table"])state=inauguralAct(state,geometry,theatre,origin,act)
assert.equal(state.embodied.phase,"table")
assert.equal(state.view.pocket,"rooming:pretend/01/pocketing/01")
assert.equal(state.embodied.occasions.length,7)
assert.ok(state.embodied.occasions.every(record=>record.actualAcquisitionDelta===0 && record.receipt===null))
assert.equal(executiveReadiness(state).ready,false)
assert.equal(restandNeighbor(state,geometry,"not-a-registered-thing"),state)
const table=workingTable(geometry,theatre.gallery[0])
assert.deepEqual(table.rings.map(record=>record.diameter),[1,2,3])
close(table.seat[1]-table.datum[1],1)
close(table.camera[1]-table.datum[1],3)
close(table.radius,1.5)
close(table.bore,.32)
const taken=bindMaterial(state,beginStringing(state,geometry,"fresh"),geometry,origin)
state=enterStringing(taken,"ROOM")
const framed=currentMaterial(state,geometry,origin)
assert.equal(framed.term,currentTerm(state))
assert.equal(framed.newMaterial.id,framed.term.material)
assert.equal(framed.newMaterial.revision,framed.term.revision)
assert.equal(framed.newMaterial.toward,framed.terminal)
assert.equal(validatePin(origin,framed.nozzle),true)
assert.equal(framed.term.embodiedOrigin.pin,origin.zeroeth.id)
console.log("Embodiment passed · proper conjoint transform and refusals, original tab and normalized Pull, two PUFFINGs and one POOFING, AT REST premise, guarded Table and signed material continuity.")
