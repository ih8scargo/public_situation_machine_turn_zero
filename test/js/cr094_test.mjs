import assert from "node:assert/strict"
import test from "node:test"
import {transverse,reference,describeRegion} from "../../assets/js/at-rest-reciprocal-wedging.js"

test("uniform seated presentation stays left to right and retains geometry across screen changes",()=>{
  const near=[[-2,-1,1],[2,-1,1],[2,1,1],[-2,1,1]]
  const story={optics:{wedging:{openings:[near]}},receiver:{native:[[0,0,0],[0,0,2],[-2,0,0],[1,1,-1]]}}
  const copy=structuredClone(story)
  for (const [width,height] of [[800,400],[390,700],[790,300]]) {
    globalThis.window={innerWidth:width+20,innerHeight:height+30}
    const view=reference(story,{getBoundingClientRect:()=>({width,height})},([x,y,z])=>({x,y,z}))
    assert.deepEqual(view.projected,[[width/2,height/2],null,null,[width,0]])
    const [a,b,c]=view.near
    assert.ok(a[0]<b[0])
    assert.equal((b[0]-a[0])/(b[1]-c[1]),2)
    assert.deepEqual(story,copy)
  }
  delete globalThis.window
  assert.equal(transverse(near,0,20),null)
  assert.equal(transverse([...near].reverse(),80,90),null)
})

test("a common Perch section need not supply ordered sight",()=>{
  const eye={perch:{area:3},passage:{area:2}}
  assert.match(describeRegion({eye,light:{perch:eye.perch,passage:null}}),/Light .*ordered passage none/)
})
