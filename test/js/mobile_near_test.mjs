import test from "node:test"
import assert from "node:assert/strict"
import {gestureBearing,incidence,registerRoom} from "../../assets/js/at-rest-wall.js"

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

import {roundabout,mobile,closestCourse} from "../../assets/js/at-rest-wall.js"
const w = {faces:{reliable_four:wall},screen:[3,.4,-1],body:{seat},
  reciprocal:{origin:[3,3.02,3],axes:[[1,0,0],[0,0,-1],[0,1,0]]},
  axes:{across:[1,0,0],up:[0,1,0],out:[0,0,1]},
  here:wall,staging:wall,crossing:{corners:wall},poses:[],
  rays:{eye:{origin:[3,1.63,-3]},light:{origin:[3,3.63,-1]}}}
const polar = (angle,elevation=0,depth=2)=>roundabout(w,{aim:"polar",angle:String(angle),
  elevation:String(elevation),depth:String(depth)})
test("signed Screen sweep closes both orders without changing Eye or Light",()=>{
  for(let n=-360;n<=360;n++) {
    const a = polar(n), b = polar(n+360)
    for(let i=0;i<3;i++){
      close(a.target[i],b.target[i])
      close(a.target[i],a.back[i])
    }
    close(Math.hypot(...delta(a.target,w.screen)),2)
  }
  close(polar(90).target[0],5)
  close(polar(-90).target[0],1)
  close(polar(17,90).target[1],2.4)
  assert.throws(()=>polar(0,91))
  assert.throws(()=>polar(0,0,0))
  assert.throws(()=>roundabout(w,{aim:"address"},w.screen))
  assert.throws(()=>roundabout(w,{aim:"pin"}))
  assert.throws(()=>roundabout({...w,screen:seat},{aim:"point",point:"3 0 1"}))
})
test("same ray can cross Net with no acquired COB. A qualified pin is reference only",()=>{
  const input = {...layouts[0],unit:"m",offset:"0 0 0",normal:"0 1 0",y:"0 1 0",
    right:"1 0 0",up:"0 1 0",viewer:"0 1 0",optical:"0 1 .51",
    phone:"0 1 .5",phoneX:"1 0 0",phoneY:"0 1 0",phoneW:".2",phoneH:".3",
    net:"0 1 1",netX:"1 0 0",netY:"0 1 0",netW:"1",netH:"1",aim:"pin",mobile:"catch"}
  const pin = [3,1,-1], registered = {...w,cob:{pin}}
  assert.match(mobile(w,input,pin).verdict,/Refused/)
  assert.match(mobile(registered,input,pin).verdict,/CATCH held/)
  assert.match(mobile(registered,{...input,net:"1 1 1"},pin).verdict,/outside/)
  assert.match(mobile(registered,{...input,viewer:"2 1 0"},pin).verdict,/Eye/)
  assert.match(mobile(registered,input,[3,1,0]).verdict,/changed/)
  assert.throws(()=>mobile(w,{...input,optical:"0 1 2"},pin))
})

test("finite Tunnel segments keep the closest forward point and refuse a backward extension",()=>{
  const gap=points=>closestCourse([0,0,0],[0,0,1],points)
  const cross=gap([[1,0,3],[-1,0,3]])
  close(cross.gap,0)
  close(cross.s,.5)
  close(cross.t,3)
  close(gap([[1,0,-2],[-1,0,-2]]).gap,2)
  close(gap([[1,0,-3],[1,0,4]]).gap,1)
  close(gap([[1,0,2],[1,0,2]]).gap,1)
})

test("near parallel targets remain elected independently of remote face instability",()=>{
  const remote = wall.map(([x,y,z])=>[x,y,z-1])
  for(const angle of ["89.99999","90.00001","90"]){
    const r=roundabout({...w,faces:{...w.faces,remote}},
      {aim:"polar",angle,elevation:"0",depth:"3"})
    close(Math.hypot(...delta(r.target,w.screen)),3)
    assert.match(r.hits.find(h=>h.name==="remote").state,angle==="90"?/parallel/:/indeterminate/)
  }
})

test("Monitor DOWN follows the phone frame and refuses ambiguous depth",()=>{
  const plane = z=>[[-1,-1,z],[1,-1,z],[1,1,z],[-1,1,z]]
  const eye=[0,0,0], target=[0,0,3], glass=plane(2)
  const compare = phone=>gestureBearing(eye,target,glass,phone)
  for (const [indices,label,sign] of [
    [[0,1,2,3],"phone DOWN",-1],[[2,3,0,1],"phone UP",1]
  ]) {
    const result=compare(indices.map(i=>plane(1)[i]))
    assert.equal(result.direction,label)
    close(result.down[1],sign*.5)
    close(result.up[1],-sign*.5)
    assert.deepEqual(result.monitor,result.phone)
  }
  assert.match(compare([1,2,3,0].map(i=>plane(1)[i])).direction,/lateral/)
  for (const depth of [-1,0,2,2.5]) assert.ok(compare(plane(depth)).reason)
  assert.ok(gestureBearing(eye,[4,0,3],glass,plane(1)).reason)
})
