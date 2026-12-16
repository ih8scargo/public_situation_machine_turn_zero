import test from "node:test"
import assert from "node:assert/strict"
import {describeOwn} from "../../assets/js/at-rest-directed-harbor.js"

test("a missing election, unavailable section and empty ordered region remain distinct",()=>{
  assert.match(describeOwn({}),/No particular/)
  const selected={particular:"x"}
  assert.match(describeOwn({selected}),/No qualified acquired section/)
  const h={selected,direction:"YT",offices:{eye:null,light:null}}
  assert.match(describeOwn(h),/Ray empty · independent Light empty/)
  h.offices.eye={area:1.25}
  assert.match(describeOwn(h),/Ray 1.250000 · independent Light empty/)
})

import {describeInquiry} from "../../assets/js/at-rest-directed-harbor.js"

test("the COB distinguishes custody and received material from a possible appointment",()=>{
  const inquiry={particular:{extent:null},holding:"personal",rooming:"frame",address:[0,1],term:"r1",pocket:"p",received_here:0,draft_only:false}
  assert.match(describeInquiry({inquiry}),/separate appointment/)
  const current=describeInquiry({inquiry:{...inquiry,particular:{extent:[3,10],recorded_outcomes:{returned:1}},received_here:1,draft_only:true},selected:{}})
  assert.match(current,/ROOMING · 1/)
  assert.match(current,/Marks 3–10.*returned 1/)
  assert.match(current,/draft-only appointment/)
  assert.match(current,/licensing are undetermined/)
})
