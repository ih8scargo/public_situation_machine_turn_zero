import * as m from './docs/architecture/inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/model.mjs'
import * as f from './docs/architecture/inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/restep.mjs'
import {readFileSync} from 'node:fs'
const docs=Object.fromEntries(Object.entries(m.sources).map(([key,p])=>[key,JSON.parse(readFileSync(p))]))
const g=m.prepare(docs,{minLevel:-2})
import {fashionPair,qualifiedStep} from "./docs/engineering/hardening-appliance-hallway/gobbs-cr143-framing/plates.mjs"
import assert from 'node:assert/strict'
const output = {}
for (const mode of ['adjacent', 'within']) {
  const {one,two,ready}=fashionPair(g,mode,'ROOM','SECOND')
  const [a,b]=ready.framework.footings
  const follow=m.reregard(one,g,a.pocket)
  assert.deepEqual(follow.framework,one.framework)
  assert.deepEqual(follow.towardStanding,one.towardStanding)
  assert.equal(a.material===b.material,mode==='within')
  assert.notEqual(a.term,b.term)
  const next=qualifiedStep(ready,g)
  const h=next.framework.history[0]
  assert.equal(next.framework.frameIndex,1)
  assert.deepEqual(h.footings,[a,b])
  assert.equal(h.receipt,null)
  assert.equal(h.actualAcquired,false)
  assert.deepEqual([one,two,ready,next].map(s=>s.cob.id),Array(4).fill(m.cob))
  const altered={}
  for (const [k,change] of Object.entries({
    cob:s=>s.cob.id='foreign',
    parent:s=>s.framework.footings[1].parent='foreign',
    tip:s=>s.framework.footings[1].extent.interimTail.point[0]++,
    pending:s=>s.framework.passage.pendingUnbuttoning=null,
    reverse:s=>s.framework.footings.reverse(),
    unconfirmed:s=>s.framework.passage.confirmed=false
  })) {
    const x=structuredClone(ready)
    change(x)
    altered[k]={filed:f.stepFrame(x,g).framework.frameIndex,qualified:qualifiedStep(x,g).framework.frameIndex}
    assert.equal(altered[k].qualified,0)
  }
  output[mode]={altered,footings:h.footings,from:h.from,toward:h.toward,actual:h.actualAcquired,receipt:h.receipt,
    stages:[one,follow,two,ready,next].map(s=>({cob:s.cob,count:s.framework.footings.length,
      frame:s.framework.frameIndex,pending:s.framework.passage?.pendingUnbuttoning??null})),
    recorded:h.passage.pendingUnbuttoning}
}
console.log(JSON.stringify(output,null,2))
