import assert from "node:assert/strict"
import test from "node:test"
import {storyPath, receiptLabel} from "../../assets/js/at-rest-storybooking.js"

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
  eye.visible={native:["eye","cut"],target:"B cut"}
  assert.deepEqual(storyPath(story),{
    native:["center","cut","one","two"],points:["B center","B cut","B one","B two"]
  })
})
