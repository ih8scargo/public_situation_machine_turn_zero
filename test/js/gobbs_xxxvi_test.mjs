import test from "node:test"
import assert from "node:assert/strict"
import {parkedBearing, recoverBearing, claspReceipt, showDetent} from "../../assets/js/at-rest-decoder.js"

const prepared={draft_revision:"file1",address:[0,0],pocket:"one",plane:{center:[1,2,3]},reservation:{interval:[1,2]}}
const before={scope:"one",geometry_revision:"g",generation:2,receiver_revision:["local",4,5,"ninth"],
  standing:{identity:"recognized",holding:true,turn:4},restep:{prepared,token:"lock",isolated:true}}
const params={action:"restep-sweep",token:"lock",face:"A"}
const next={...before,generation:3,receiver_revision:["local",5,6,"ninth"],
  standing:{...before.standing,turn:5},restep:{isolated:true,acquired:{...prepared,turn:5}}}

test("Park belongs to this signed context and source alone",()=>{
  const arch={source:{},focus:"gallery",stage:1,aspect:"eye",side:"B"}
  const parked=parkedBearing(before,arch)
  arch.stage=6
  for (const other of [null,next,{...before,scope:"peer"},{...before,generation:3}])
    assert.equal(recoverBearing(parked,other,arch),false)
  assert.equal(recoverBearing(parked,before,{...arch,source:{}}),false)
  assert.equal(arch.stage,6)
  assert.ok(recoverBearing(parked,before,arch))
  assert.equal(arch.stage,1)
})

test("Only one detent for duplicate delivery of the matching elected receipt",()=>{
  const reads=[]
  const el={dataset:{},set textContent(text){reads.push(text)}}
  for(let i=0;i<3;i++) showDetent(el,claspReceipt(before,params,{context:next},next))
  assert.deepEqual(reads,["PRETEND · synthetic receipt · CLICK · RE-STANDING COB · TURN 4 → 5 · one"])
})

test("No detent for a refusal, lock alone, stale source, peer or skipped TURN",()=>{
  for(const changed of [{action:"material-lock"},{action:"material-regard"},{token:"old"},{face:"B"}])
    assert.equal(claspReceipt(before,{...params,...changed},{context:next},next),null)
  assert.equal(claspReceipt(before,params,{context:next,refusal:"held"},next),null)
  assert.equal(claspReceipt(before,params,{context:next},before),null)
  for(const replacement of [{scope:"peer"},{generation:4},{geometry_revision:"next"},{receiver_revision:["peer"]},
    {standing:{...next.standing,turn:6}},{restep:{token:"held"}},...[
      {turn:4},{draft_revision:"file2"},{address:[0,1]},{pocket:"two"},{reservation:{}},{plane:{}}
    ].map(change=>({restep:{acquired:{...next.restep.acquired,...change}}}))]) {
    const context={...next,...replacement}
    assert.equal(claspReceipt(before,params,{context},context),null)
  }
})
