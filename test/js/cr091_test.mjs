import assert from "node:assert/strict"
import test from "node:test"
import {storyPath, receiptLabel, centeredPassage, orderedSightline} from "../../assets/js/at-rest-storybooking.js"

test("only a received acquired derivative offers a visit reference", () => {
  const ordinary = {text:"A", digest:"TERM", id:"receipt"}
  assert.doesNotMatch(receiptLabel(ordinary), /visit\//)
  assert.match(receiptLabel({...ordinary,course:{}}), /visit\/receipt$/)
})

test("the finite visitor station keeps the signed click order and stays absent on refusal", () => {
  const eye = {native:["eye","center"]}
  const story = {optics:{rays:{eye},receiver_center:"B center"}}
  assert.deepEqual(storyPath(story),{native:["center"],points:["B center"]})
  story.seventh={carried:["one","two"]}
  story.signed=["B one","B two"]
  eye.visible={order:["seventh","near","far","eighth"],native:["eye","cut"],target:"B cut"}
  assert.deepEqual(storyPath(story),{
    native:["center","cut","one","two"],points:["B center","B cut","B one","B two"]
  })
})

test("a late SEVENTH stays readable without a green station, even with a zero inverse", () => {
  const late = {order:["near","far","seventh","eighth"],inverse:0,target:"late",native:["eye","late"]}
  const eye = {native:["eye","center"],visible:late}
  const story = {optics:{rays:{eye},receiver_center:"signed"}}
  assert.equal(orderedSightline(eye),null)
  assert.deepEqual(storyPath(story),{native:["center"],points:["signed"]})
  assert.equal(eye.visible,late)
  const clear = (...hits) => centeredPassage({through_perch:true,openings:hits.map(parameter=>({parameter}))})
  assert.ok(clear(.25,.5,.75))
  assert.equal(clear(.5,.25,.75),false)
  assert.equal(clear(.25,.75,.5),false)
  assert.equal(clear(.25,.25,.75),false)
})
