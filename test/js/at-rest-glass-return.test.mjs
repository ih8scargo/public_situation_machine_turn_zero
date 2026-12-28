import assert from "node:assert/strict"
import {test} from "node:test"
import {pinchPreview, placementPreview, renderCameraPlate} from "../../assets/js/at-rest-glass-return.mjs"

test("a self-cycle cannot replace the actual Folder and alongside remains a projected arrangement", () => {
  const data = {
    file:{id:"notes"}, ancestors:["garden"], actual_parent:{id:"garden"},
    actual_folder_office:{eligible:true}
  }
  assert.equal(placementPreview(data,"within").available,true)
  assert.equal(placementPreview(data,"alongside").available,false)
  assert.equal(placementPreview(data,"cyclic").blocked,true)
  for (const mode of [null,"within","alongside","cyclic"])
    assert.equal(placementPreview(data,mode).actual,"garden")
})

test("pinch uses the finite receiver limit, rejects a move before clipping, and withholds from its original", () => {
  const initial = {phase:"before",travel:0,limit:1.99}
  assert.match(pinchPreview(initial,"move").status,/forbidden/)
  let state = pinchPreview(pinchPreview(initial,"clip"),"pinch")
  state = pinchPreview(pinchPreview(state,"move"),"move")
  assert.equal(state.travel,1.99)
  const refused = pinchPreview(state,"move")
  assert.match(refused.status,/Screen guard/)
  assert.equal(refused.travel,1.99)
  assert.equal(pinchPreview(refused,"withhold").travel,0)
  assert.match(pinchPreview({...initial,limit:null},"clip").status,/No forward finite/)
})

test("split and zero-gap SVG preserve original source address and alter only the display strokes", () => {
  const row = {
    id:"ROOMING/01", origin:[3,6,-2], target:[5,1,0], depth:5.7,
    corner:{id:"vertex/1/2", point:[2,1,-2], cells:["square/0/0"], depth:2.4}
  }
  const plan = {chart:"A", cameras:[row],
    horse:{origin:[3,0,-3], candidate_cut:{point:[3,1.21,-3]}},
    squares:[{id:"square/0/0",number:1,boundary:[[1,0,-4],[2,0,-4],[2,1,-3],[1,1,-3]],center:[1.5,.5,-3.5]}]}
  const before = structuredClone(plan)
  const split = renderCameraPlate(plan,row.id,true)
  const zero = renderCameraPlate(plan,row.id,false)
  assert.match(split,/4 SVG px display split/)
  assert.match(zero,/zero-gap originals/)
  assert.match(split,/data-square="square\/0\/0"/)
  assert.match(zero,/vertex\/1\/2/)
  assert.deepEqual(plan,before)
})
