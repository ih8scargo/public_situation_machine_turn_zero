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
