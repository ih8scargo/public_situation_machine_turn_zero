import * as m from '../../docs/architecture/inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/model.mjs'
import * as f from '../../docs/architecture/inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/restep.mjs'
import {readFileSync} from 'node:fs'
const docs=Object.fromEntries(Object.entries(m.sources).map(([key,p])=>[key,JSON.parse(readFileSync(p))]))
const g=m.prepare(docs,{minLevel:-2})
const a=f.composedAtRest(m.start(),g)
const p=m.pocket(g,0)
const start=m.appoint(m.choosePocket(m.comeAboard(a),p),p)
const add=(x,t,text)=>f.acquireFooting(f.stageFooting(m.fashion(m.takeNeedle(x,t),text),g))
const one=add(start,p,'ROOM')
function make(mode){
 const x=f.createInnerPocket(one,g,mode)
 const two=add(x,x.grounding[x.view.pocket],'SECOND')
 const ready=f.qualifyEntry(f.witnessPassage(f.inspectCeiling(two)))
 const next=f.stepFrame(ready,g)
 return {two,ready,next}
}
import test from "node:test"
import assert from "node:assert/strict"

for (const mode of ["within","adjacent"]) test("two ordered occurrences · "+mode,()=>{
  const {two,ready,next}=make(mode)
  const [a,b]=ready.framework.footings
  assert.notEqual(a.term,b.term)
  assert.equal(a.material===b.material,mode==="within")
  assert.equal(ready.grounding[b.pocket][mode==="within"?"parent":"adjacentTo"],a.pocket)
  assert.deepEqual([a,b].map(x=>x.localFolding.inheritedStation),[12,24])
  assert.equal(next.framework.frameIndex,1)
  const acquired=next.framework.history[0]
  assert.equal(acquired.toward,next.framework.registers.current.id)
  assert.equal(acquired.actualAcquired,false)
  assert.equal(acquired.receipt,null)
  assert.deepEqual(acquired.footings,[a,b])
  const foreign = structuredClone(ready)
  foreign.grounding[b.pocket][mode === "within" ? "parent" : "adjacentTo"] = "other"
  assert.equal(f.stepFrame(foreign,g).framework.frameIndex,0)
  for (const x of [one,two]) assert.equal(f.stepFrame(x,g).framework.frameIndex,0)
  for (const mutate of [
    v=>v.footings.reverse(),
    v=>v.footings[1].parent="other",
    v=>v.footings[0].revision++,
    v=>v.footings[1].material="other",
    v=>v.footings[1].localFolding.inheritedStation=12,
    v=>v.footings[1].extent.interimTail.point[0]++,
    v=>v.footings[0].receipt={},
    v=>v.registers.sourceSlots.reverse(),
    v=>v.registers.ceiling.corners[0][0]++,
    v=>v.registers.next.frame.origin[1]++,
    v=>v.entry=make(mode==="within"?"adjacent":"within").ready.framework.entry,
    v=>v.passage.confirmed=false
  ]) {
    const altered=structuredClone(ready)
    mutate(altered.framework)
    assert.equal(f.stepFrame(altered,g).framework.frameIndex,0)
  }
})
