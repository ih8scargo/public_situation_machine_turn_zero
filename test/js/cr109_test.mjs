import test from "node:test"
import assert from "node:assert/strict"
import {traceLabel,receiptLines} from "../../assets/js/at-rest-directed-harbor.js"

test("finite UV and directed depth describe different constraints",()=>{
  const hit={parameter:-0.125,inside:true,uv:[0.25,0.5]}
  assert.match(traceLabel({hit,interval:"beyond"},[2,10]),/^before .*inside.*depth 1\.00000$/)
  assert.equal(traceLabel({position:"parallel"},[2,10]),"parallel")
  assert.match(traceLabel({hit:{...hit,parameter:1},interval:"endpoint",near_edge:true},[2,10]),/^endpoint .*edge.*depth 10\.00000$/)
})

test("only the side with a measured separation reports a gap",()=>{
  const side={turn:0,phase:{office:"prepared"},traces:[{position:"parallel"}]}
  const r={bounds:[2,10],purchase:{kind:"line"},inverse:0,issuing:side,receiving:side}
  assert.doesNotMatch(receiptLines(r),/depth units/)
  r.receiving_gap={side:"after",distance:2,depth:12}
  assert.match(receiptLines(r),/B · receiving[^]*2\.0000000 depth units after the selected span/)
})
