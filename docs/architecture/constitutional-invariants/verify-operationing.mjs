import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"
import wanted from "./expectations-v3.json" with {type:"json"}
import native from "./native-inscription.json" with {type:"json"}
import {
  appoint, choosePocket, comeAboard, fashion, pocket, prepare, regard, sources, start, takeNeedle,
} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/model.mjs"
import {
  acquireFooting, composedAtRest, createInnerPocket, inspectCeiling, qualifyEntry, stageFooting, stepFrame, witnessPassage,
} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/restep.mjs"
import {transverseRibbon} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/reciprocal.mjs"
import {registeredTableCamera} from "./origin-registration.mjs"

const root=new URL("../../../",import.meta.url)
const read=async path=>JSON.parse(await readFile(new URL(path,root)))
const data=Object.fromEntries(await Promise.all(Object.entries(sources).map(async ([key,path])=>[key,await read(path)])))
const geometry=prepare(data,{minLevel:-2})
const diagrams="docs/architecture/geometry/diagrams/"
const [opening,transforms]=await Promise.all([
  read(diagrams+"opening-slice-projection-v15-witness.json"),
  read(diagrams+"same-letter-transformations-v14-witness.json"),
])

const letters=wanted.projectioning.words.map(word=>native.letters.filter(letter=>letter.word===word).map(letter=>letter.letter).join(""))
assert.deepEqual(letters,wanted.projectioning.words)
assert.deepEqual(letters.map(word=>word.length),wanted.projectioning.allocations)
assert.deepEqual(native.letters.map(letter=>letter.index),Array.from({length:25},(_,i)=>i+1))
const [from,to]=wanted.projectioning.return
assert.deepEqual([native.letters[from-1].letter,native.letters[to-1].letter],["N","M"])
assert.equal(native.twist.purchase,from)
assert.equal(native.twist.handedness,null)
assert.equal(native.twist.angle,null)
assert.equal(opening.law.id,wanted.projectioning.sourceLaw)
assert.deepEqual(opening.law.embedding.translation,wanted.projectioning.trialTranslation)
assert.equal(opening.law.authority,"retained_native_trial_not_revised_coiling_law")
const [,reserved,issued,resolved]=opening.snapshots.map(snapshot=>snapshot.state)
assert.equal(reserved.phase,"reserved")
assert.equal(issued.phase,"through")
assert.equal(issued.progress,1)
for (const key of ["id","ROOM_hash","law_hash","source_identity","source_hash"])
  assert.equal(issued.reservation[key],resolved.resolved[0][key])
assert.deepEqual(issued.resolved,[])
assert.equal(resolved.resolved[0].resolved,true)
assert.ok(opening.inverse_witnesses.every(witness=>witness.source_point.every((n,i)=>Math.abs(n-witness.recovered[i])<1e-8)))
assert.ok(opening.measurements.intrinsic_unit_lengths.every(length=>length===wanted.projectioning.cube[1]-wanted.projectioning.cube[0]))
assert.ok(transforms.snapshots.every(snapshot=>snapshot.source_hash===transforms.source_hash && snapshot.acquired_delta===0))
assert.ok(new Set(transforms.snapshots.map(snapshot=>JSON.stringify(snapshot.camera))).size>1)
assert.equal(transforms.PUFFING_gate.actual_curvature_standing,false)

const fixed=registeredTableCamera(geometry)
assert.deepEqual(fixed.eye,wanted.reciprocal.invariantEye)
assert.deepEqual(fixed.table,wanted.reciprocal.table)
const reciprocal=transverseRibbon(geometry)
assert.deepEqual(reciprocal.zeroTowardNine,[...reciprocal.nineTowardZero].reverse())

const {appointments}=geometry.operating
assert.equal(appointments.footingTurn,wanted.motor.footingTurn)
assert.equal(appointments.framingTurn,wanted.motor.framingTurn)
const atRest=comeAboard(composedAtRest(start(),geometry))
const first=pocket(geometry,0)
const appointed=appoint(choosePocket(atRest,first),first)
const furnish=(state,target,word)=>acquireFooting(stageFooting(fashion(takeNeedle(state,target),word),geometry))
const one=furnish(appointed,first,"ROOM")
const toward=createInnerPocket(one,geometry,"within")
const two=furnish(toward,toward.grounding[toward.view.pocket],"SECOND")
const current=two.framework.registers.current
const future=two.framework.registers.next
assert.equal(two.framework.footings.length,wanted.enabling.minimumFootings)
assert.deepEqual(future.signedOffset,wanted.motor.offset)
const evidence=witnessPassage(inspectCeiling(two))
assert.equal(evidence.framework.passage.scope,wanted.enabling.passageScope)
const ready=qualifyEntry(evidence)
assert.equal(ready.framework.entry.acquired,false)
assert.equal(ready.framework.registers.current,current)
assert.equal(ready.framework.history.length,0)
const regarded=regard(ready,geometry,1)
assert.equal(regarded.framework,ready.framework)
const onward=stepFrame(ready,geometry)
assert.equal(onward.framework.registers.current.id,future.id)
assert.equal(onward.framework.history[0].registers.current,current)
assert.deepEqual(onward.framework.history[0].footings,two.framework.footings)
assert.equal(onward.framework.history[0].actualAcquisitionDelta,wanted.motor.actualAcquisitionDelta)
assert.equal(onward.framework.history[0].receipt,null)
assert.equal(onward.framework.history[0].payout,null)
assert.equal(stepFrame(onward,geometry).framework.result.status,"REFUSED")

function refuse(state,operation,label) {
  const result=operation(state,geometry)
  assert.equal(result.framework.result.status,"REFUSED",label)
  assert.equal(result.framework.registers.current,state.framework.registers.current,label)
  assert.equal(result.framework.history,state.framework.history,label)
  console.log("Expected Operationing refusal · "+label)
}
for (const flag of wanted.enabling.necessary) {
  const lost={...evidence,framework:{...evidence.framework,passage:{...evidence.framework.passage,[flag]:null}}}
  refuse(lost,qualifyEntry,"required "+flag)
}
const change=(state,edit)=>{
  const changed=structuredClone(state)
  edit(changed)
  return changed
}
for (const [label,edit] of [
  ["incompatible authored revision",s=>{Object.values(s.towardStanding)[0].terms[0].revision++}],
  ["substituted material",s=>{s.framework.footings[0].material="other"}],
  ["different prospective opening",s=>{s.framework.registers.entry.point=[0,0,0]}],
  ["earlier ceiling",s=>{s.framework.ceiling.id="past:ceiling"}],
  ["already consumed",s=>{s.framework.entry.acquired=true}],
  ["administrative confirmation",s=>{s.framework.passage={...s.framework.passage,scope:"administrative approval"}}],
]) refuse(change(ready,edit),stepFrame,label)
refuse(regard(two,geometry,1),qualifyEntry,"Regarding in place of qualification")
refuse(onward,stepFrame,"same prospective authority cannot execute again")
console.log("Four Operationing laws passed · retained v14/v15 source, native RETURN, exact PRETEND qualification, once-only succession and fixed reciprocal datum.")
