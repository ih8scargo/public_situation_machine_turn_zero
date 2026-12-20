import test from "node:test"
import assert from "node:assert/strict"
import {incidence,registerRoom} from "../../assets/js/at-rest-wall.js"

// Synthetic manual election. Each owner supplies their own translation,
// scale and axes. Neither an image nor a stored Holding supplies depth.
const seat = [3,1,-3]
const wall = [[1,2.4,-1],[5,2.4,-1],[5,-1.6,-1],[1,-1.6,-1]]
const layouts = [
  {chair:"0 1 0",x:"1 0 0",glass:"0 1 1.5",six:"6",width:"1",height:".6"},
  {chair:"1 1 2",x:"0 0 -1",glass:"1.75 1 2",six:"3",width:".5",height:".3"}
]
const delta = (a,b)=>a.map((x,i)=>x-b[i])
const close = (a,b)=>assert.ok(Math.abs(a-b)<1e-9, a+" differs from "+b)

for (const [index,layout] of layouts.entries()) {
  test("manual NEAR in local frame "+(index+1)+" keeps four signed addresses separate",()=>{
    const r = registerRoom({...layout,normal:"0 1 0",offset:"0 0 0",y:"0 1 0",
      right:layout.x,up:"0 1 0",unit:"m"},seat)
    // Phone screen is .01 native units behind its optical center.
    const screen = [[2.94,.9,-2.5],[3.06,.9,-2.5],[3.06,1.1,-2.5],[2.94,1.1,-2.5]].map(r.room)
    const camera = r.room([3.02,1,-2.49])
    const direction = delta(r.room([3.22,1,-1.49]),camera)
    const hit = face=>incidence(face,camera,direction)
    const near = hit(screen), glass = hit(r.edges), four = hit(wall.map(r.room))
    const lower = hit(wall.map(([x,y,z])=>r.room([x,y-1.3,z])))
    assert.equal(near.state,"behind")
    close(near.t,-.01)
    for (const h of [glass,four,lower]) assert.equal(h.state,"interior")
    close(glass.t,.99)
    close(glass.uv[0],.718)
    close(four.t,1.49)
    close(four.uv[0],.5795)
    close(four.uv[1],.35)
    close(lower.uv[1],.025)
    close(r.native(four.point)[0],3.318)
    close(r.native(glass.point)[0],3.218)
    const eye = r.room([3,1.63,-3])
    assert.equal(incidence(screen,eye,delta(four.point,eye)).state,"outside")
    assert.equal(incidence(r.edges,camera,delta(r.edges[1],r.edges[0])).state,"parallel")
    assert.equal(incidence(r.edges,camera,delta(camera,four.point)).state,"behind")
    assert.throws(()=>registerRoom({...layout,normal:"0 1 0",offset:"0 0 0",
      y:layout.x,right:layout.x,up:"0 1 0",unit:"m"},seat),/perpendicular/)
  })
}
