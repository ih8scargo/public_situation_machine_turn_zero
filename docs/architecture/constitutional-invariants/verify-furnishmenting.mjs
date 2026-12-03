import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"
import appointed from "./expectations-v4.json" with {type:"json"}
import {composePretend} from "./pretend-registration.mjs"
import {samePoint} from "./origin-registration.mjs"
import {prepare,sources,start,currentTerm} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/model.mjs"
import {originate} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/embodied-geometry.mjs"
import {authorAtCob,eligibleCobEdit,inauguralAct,installEmbodied,openEmbodied} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/embodied-use.mjs"
import {furnishTheatre,installTheatre,inauguralPassage} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/theatre.mjs"
import {installComputing,navigate,navigationStops} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/computation.mjs"
import {installAppliance} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/appliance.mjs"
import {composedAtRest} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/restep.mjs"
import {inhabit} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/inhabit.mjs"
import {collarTransfer,embodied} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/impression.mjs"

const root=new URL("../../../",import.meta.url)
const data=Object.fromEntries(await Promise.all(Object.entries(sources).map(async ([key,path])=>
  [key,JSON.parse(await readFile(new URL(path,root)))])))
const geometry=prepare(data,{minLevel:-2})
const origin=originate(geometry)
const theatre=furnishTheatre(geometry,origin)
const {stage}=theatre
const model=composePretend(geometry,origin,theatre,direction=>collarTransfer(geometry,embodied(geometry),direction,true).transfer)
assert.equal(stage.id,appointed.apron.id)
assert.equal(stage.support,appointed.apron.support)
assert.equal(stage.aperture.id,appointed.apron.aperture)
assert.equal(stage.mount,appointed.apron.mount)
assert.deepEqual(stage.seam,appointed.seam.endpoints)
assert.equal(stage.span,appointed.seam.span)
assert.deepEqual(stage.center,appointed.seam.eye)
assert.deepEqual(stage.issuance.origin,appointed.seam.issuance)
assert.equal(stage.issuance.cursorTransform,appointed.seam.resolvedCursorTransform)
assert.deepEqual(stage.eye.origin,model.snail.eye)
assert.equal(stage.eye.id,model.snail.id)
assert.deepEqual(model.table.eye,appointed.seam.fixedTableEye)
assert.deepEqual(model.nozzle.origin,appointed.seam.separateTableIssuance)
for (const vertex of model.records.find(item=>item.id===stage.id).paths[0])
  assert.ok(stage.panels.flat().some(point=>samePoint(point,vertex)))
assert.ok(stage.aperture.margins.every((margin,i)=>Math.abs(margin-[.03,.04][i])<1e-8))

const initial=installEmbodied(installTheatre(installAppliance(composedAtRest(installComputing(inhabit(start())),geometry))),false,origin)
const gesture={start:[0,-.9,0],end:[0,-1.1,0],raw:[0,40],method:"pointer"}
const pulled=openEmbodied(initial,origin,gesture)
const act=(state,command,source=theatre)=>inauguralAct(state,geometry,source,origin,command)
assert.equal(pulled.embodied.phase,"exterior")
assert.equal(authorAtCob(pulled,geometry,"ROOM"),pulled)
assert.equal(act(pulled,"step-within"),pulled)
const puffed=act(pulled,"puff-theatre")
assert.equal(puffed.embodied.phase,"theatre-puffed")
assert.deepEqual(puffed.embodied.inaugural,inauguralPassage(stage,origin,pulled.embodied.labor))
assert.equal(puffed.embodied.inaugural.actualAcquisitionDelta,0)
assert.equal(puffed.embodied.inaugural.receipt,null)
const history=[initial,pulled,puffed]
for (const command of ["step-within","puff-door","step-groundward","poof-pocket","step-table"]) history.push(act(history.at(-1),command))
assert.deepEqual(history.map(state=>state.embodied.phase),appointed.ordinary.phases)
assert.ok(history.at(-1).embodied.occasions.every(entry=>entry.actualAcquisitionDelta===0 && entry.receipt===null))
const table=history.at(-1)
assert.ok(eligibleCobEdit(table))
assert.equal(authorAtCob(table,geometry," "),table)
const term=authorAtCob(table,geometry,"ROOM")
assert.equal(currentTerm(term).text,"ROOM")
assert.equal(currentTerm(term).revision,1)
assert.equal(term.view.presentation,"Square")
assert.equal(term.held.pocket,table.view.pocket)
assert.deepEqual(term.framework,table.framework)
assert.deepEqual(term.theatre.turns,table.theatre.turns)
const navigation=navigationStops(term,geometry).find(stop=>stop.id===term.held.term)
const readback=navigate(term,geometry,navigation.id)
assert.equal(readback.towardStanding,term.towardStanding)
assert.equal(readback.framework,term.framework)

for (const [label, mutate] of [
  ["omitted Stage panel",s=>s.panels.pop()],
  ["substituted originating issuance",s=>{s.issuance.origin=[6,3,-2]}],
  ["detached Camera Eye",s=>{s.eye.origin=[3,3,-1]}],
  ["reversed signed aperture",s=>s.aperture.vertices.reverse()],
  ["non-clearing Ribbon",s=>{s.aperture.stock[1]=s.aperture.size[1]}],
]) {
  const missing=structuredClone(stage)
  mutate(missing)
  assert.equal(act(pulled,"puff-theatre",{...theatre,stage:missing}),pulled,label)
  assert.equal(act(puffed,"step-within",{...theatre,stage:missing}),puffed,label)
  console.log("Expected Furnishmenting refusal · "+label)
}
assert.equal(act({...puffed,embodied:{...puffed.embodied,inaugural:null}},"step-within").embodied.phase,"theatre-puffed")
assert.equal(act(history[6],"step-groundward"),history[6])
const incompatible={...table,theatre:{...table.theatre,turns:[]}}
assert.equal(authorAtCob(incompatible,geometry,"ROOM"),incompatible)
console.log("Furnishmenting passed · common FOUR SEAM; signed Stage and transition; direct qualified edit and passive exact NAV custody.")
