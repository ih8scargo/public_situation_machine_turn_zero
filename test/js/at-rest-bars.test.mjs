import test from "node:test"
import assert from "node:assert/strict"
import {readFileSync} from "node:fs"
import {registerDoors} from "../../assets/js/at-rest-gallery-plan.mjs"
import {lantern,across,inverse,vectorB,incidence} from "../../assets/js/at-rest-bars.js"

const data=JSON.parse(readFileSync(new URL("../../priv/grounding/eighteenth/responsive-registration.json",import.meta.url)))
const rows=registerDoors(new Map(data.doors.map(door=>[door.id,{id:door.id,registration:door}])))
const table=[6,3,-2]
const bugs=rows.map(row=>lantern(row,table,[3,2.4,-1]))
const delta=(a,b)=>a.map((x,i)=>x-b[i])
const near=(a,b)=>assert.ok(Math.abs(a-b)<1e-8)
const same=(a,b)=>delta(a,b).forEach(x=>near(x,0))

test("eight permanent source addresses, survey deltas and two distinct rings",()=>{
  assert.equal(new Set(bugs.map(b=>b.id)).size,8)
  same(bugs[0].T,[6,6,1])
  same(bugs[6].T,[9,6,-2])
  same(bugs[0].W,[3,6,2])
  near(data.table.point[1],3.02)
  const offsets=[0,-12.724356,-10.234803,-5.599339,15.172915,28.909184,18.239401,10.905022]
  bugs.forEach(({T,W,surveyOffset},i)=>{
    assert.ok(Math.abs(surveyOffset-offsets[i])<1e-6)
    same(delta(W,T),[-3,0,1])
    near(Math.hypot(...delta(T,table)),3*Math.SQRT2)
    near(Math.hypot(...delta(T,bugs[(i+1)%8].T)),2.296100594)
    near(Math.hypot(...delta(T,bugs[(i+4)%8].T)),6)
    for(const head of [T,W]) {
      same(inverse(across(head)),head)
      for(const from of [[3,1.63,-3],[3,3.63,-1]]) {
        same(delta(across(head),across(from)),vectorB(delta(head,from)))
        same(vectorB(delta(from,head)),vectorB(delta(head,from)).map(x=>-x))
      }
    }
  })
})

test("finite HIT, outside, reverse, short, parallel and unbound surfaces",()=>{
  const face=[[1,1,-1],[5,1,-1],[5,5,-1],[1,5,-1]]
  const eye={origin:[3,1.63,-3],direction:[0,0,1]}
  assert.equal(incidence(eye,face),"HIT")
  assert.equal(incidence({origin:across(eye.origin),direction:vectorB(eye.direction)},face.map(across)),"HIT")
  assert.equal(incidence(eye,face,1),"MISS")
  assert.equal(incidence({...eye,origin:[6,1.63,-3]},face),"MISS")
  assert.equal(incidence({...eye,direction:[0,0,-1]},face),"MISS")
  assert.equal(incidence({...eye,direction:[1,0,0]},face),"parallel")
  assert.equal(incidence(eye,null),"unbound")
})
