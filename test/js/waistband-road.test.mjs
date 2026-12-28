import test from "node:test"
import assert from "node:assert/strict"
import {clothTrial, withheldRoad} from "../../assets/js/at-rest-yt-pinning.mjs"

const source = {
  section: {Lear:[3.074,1.6,-3.045], Rear:[2.926,1.6,-3.045], head:[3,1.6,-3.045], trial:[3,1.75,-3.12]},
  waistband: {
    cloth:[[2.52,1.81,-3.49],[3.48,1.81,-3.49],[3.48,2.03,-3.49],[2.52,2.03,-3.49]],
    native_center:[3,1.1,-1], zero:[0,0,0], basis:[[1,0,0],[0,1,0],[0,0,1]]
  }
}
const close = (a,b) => assert.ok(Math.abs(a-b)<1e-8, `${a} != ${b}`)

test("fixed purchases refuse the bend and BACK preserves material order",()=>{
  const before = clothTrial(source,0)
  assert.deepEqual(before.purchases,source.waistband.cloth)
  for (const ear of before.ears) {
    close(ear.archiveMiss,.210)
    close(ear.archiveGap,.445)
    close(ear.below,.060)
    close(ear.gap,.370)
  }
  close(before.rigidGap,.371838597578)
  const blocked = clothTrial(source,1,true)
  assert.equal(blocked.blocked,true)
  assert.deepEqual(blocked.purchases,before.purchases)
  assert.ok(blocked.ears.every(ear=>!ear.hit))
  assert.deepEqual(clothTrial(source,0),before)
  assert.throws(()=>clothTrial(source,1.01),RangeError)
})

test("both outward rays distinguish shortfall, first edge, interior and signed B",()=>{
  const b = {...source,waistband:{...source.waistband,zero:[3,5.02,.4],basis:[[1,0,0],[0,0,-1],[0,1,0]]}}
  for (const e of clothTrial(source,.5).ears) close(e.short,.0843451068)
  for (const e of clothTrial(source,.686143407).ears) {
    assert.equal(e.status,"EDGE")
    close(Math.abs(e.s),.48)
    close(e.v,.257474451)
  }
  const after = clothTrial(b,1)
  after.ears.forEach((e,i)=>{
    close(e.distance,.166)
    close(e.inverseError,0)
    close(e.hit[0],6+(i?-1:1)*.24)
    close(e.hit[1],1.9)
    close(e.hit[2],-1.35)
  })
})

test("withheld order separates the last qualified visit from a fresh election",()=>{
  const held = Object.freeze({last:"Visit 4/6",visit:3})
  assert.match(withheldRoad("Changed FIRST",held),/Changed FIRST.*held at Visit 4\/6.*No movement/)
  assert.match(withheldRoad("Empty"),/No qualified visit/)
  assert.doesNotMatch(withheldRoad("Empty"),/BACK at ONE/)
})
