import assert from 'node:assert/strict'
import fs from 'node:fs'
import {decoder} from './ring-xxvi.mjs'
const D=JSON.parse(fs.readFileSync(new URL('ring-xxvi.json',import.meta.url)))
const snapshot=JSON.stringify(D)
for(const owner of ['alpha','beta']){
  const m=decoder(D),other=owner==='alpha'?'beta':'alpha'
  m.move('owner',owner)
  assert(!m.move('dial',2))
  m.move('park')
  for(let i=0;i<8;i++){
    m.move('dial',i)
    for(let n=0;n<6;n++){
      assert(m.move('bearing',n))
      const whole=m.plate()
      assert(!/NaN|Infinity/.test(whole))
      m.move('focus');assert.notEqual(whole,m.plate());m.move('focus')
    }
  }
  m.move('dial',1);m.move('probe');m.move('keep')
  const saved=m.read()
  m.move('dial',0);m.move('bearing',0);m.move('focus')
  assert(m.move('return'));assert.deepEqual(saved,m.read())
  for(const k of ['phase','receiver']){
    const q=D.rooms[owner][k].file
    const rev=q.revision
    q.revision+='-changed';assert(!m.move('return'));q.revision=rev
  }
  m.move('owner',other);assert(!m.move('return'))
  m.move('owner',owner);m.move('decline');assert(!m.move('return'))
  const e=m.fixture(owner),ok=m.mock(e),log=[],receive=m.observer(e,q=>log.push(q))
  for(const change of [{kind:'idle'},{kind:'park'},{kind:'decline'},{kind:'regard'},{kind:'reclasp'},
    {kind:'refusal'},{kind:'motor'},{pending:true},{replayed:true},{authorized:false},{locked:false},
    {paired:false},{elected:false},{after:e.before+2},{identity:'changed'},{cob:'new'},
    {occurrence:m.fixture(other)},{occurrence:{...e,revision:'stale'}},{occurrence:{...e,sequence:18}}])
    assert(!receive({...ok,...change}))
  assert.equal(log.length,0)
  assert(receive(ok));assert(!receive(structuredClone(ok)));assert(!receive({...ok,replayed:true}))
  assert.equal(log.length,1)
}
assert.equal(JSON.stringify(D),snapshot)
console.log('Two owners, 192 drawings, retained point, foreign and stale refusals, mock readout once per fixture')
