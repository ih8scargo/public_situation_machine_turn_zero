import test from "node:test"
import assert from "node:assert/strict"
import {registerRoom,incidence,sweep,enclosure} from "../../assets/js/at-rest-wall.js"

const layout = {chair:"1 1 2",normal:"0 1 0",offset:"0 .1 0",glass:"1.5 1.415 2",
  right:"0 0 -1",up:"0 1 0",x:"0 0 -1",y:"0 1 0",width:"1",height:".4",unit:"m",six:"3"}
const face = [[1,2.4,-1],[5,2.4,-1],[5,-1.6,-1],[1,-1.6,-1]]
const seat = [3,1,-3], eye = [3,1.63,-3]
const near = (a,b)=>assert.ok(Math.abs(a-b)<1e-9)
test("Chair foot, signed offset, common Eye translation and inverse",()=>{
  const r = registerRoom(layout,seat)
  near(r.distance,-.5)
  assert.equal(r.inside,false)
  assert.deepEqual(r.foot,[1.5,1,2])
  near(r.seatOffset,.1)
  near(r.room(eye)[1],1.415)
  for (const p of [seat,eye,...face]) r.native(r.room(p)).forEach((x,i)=>near(x,p[i]))
  assert.equal(registerRoom({...layout,height:"1"},seat).inside,true)
  for(const change of [{six:"0"},{unit:""},{width:"-1"},{normal:"0 0 0"},{up:layout.right},
      {x:layout.y},{glass:"3 4"},{chair:"1 Infinity 2"}])
    assert.throws(()=>registerRoom({...layout,...change},seat))
})
test("finite forward, outside, edge, away, parallel and zero rays remain distinct",()=>{
  for (const [ray,state] of [[[0,0,1],"interior"],[[2,0,1],"outside"],[[1,0,1],"boundary"],
    [[0,0,-1],"behind"],[[0,1,0],"parallel"],[[0,0,0],"zero direction"]])
    assert.equal(incidence(face,eye,ray).state,state)
})
test("closed Wall sweep recovers the same address from distinct finite origins in both charts",()=>{
  const packet={wall:{extent:4,poses:[],rays:{eye:{origin:eye,direction:[0,0,1]},light:{origin:[3,3.63,-1],direction:[0,0,1]}},faces:{reliable_four:face,monitor_near:face,monitor_far:face},
    crossing:{corners:face},reciprocal:{origin:[3,5.02,.4],axes:[[1,0,0],[0,0,-1],[0,1,0]]},
    axes:{across:[1,0,0],up:[0,1,0],out:[0,Math.SQRT1_2,Math.SQRT1_2]},
    table:[6,3,-2],body:{seat},table_poses:{current:{}},circuits:{A:{legs:[]}}},
    reference:{charts:{A:{eye:{origin:eye},origin:[4,2,-4],camera:[6,6,-2],cup_reference:{monitor:face}}}}}
  for (const origin of ["eye","camera","pocket"]) for(let i=0;i<=16;i++) for(let j=0;j<=16;j++) {
    const r=sweep(packet,{origin,u:i/4,v:j/4},layout)
    for (const hit of [r.chosen,r.signedHit]) {
      near(hit.uv[0],i/16)
      near(hit.uv[1],j/16)
      near(hit.t,1)
    }
    r.room.recovered.forEach((x,k)=>near(x,r.target[k]))
  }
  const read=(u,v)=>sweep(packet,{origin:"eye",u,v},layout)
  assert.equal(read(2,.77).room.glass.state,"interior")
  assert.equal(read(0,4).room.glass.state,"outside")
  assert.throws(()=>read(4.001,0))
})

test("a smaller Glass can be coplanar and enclosed, displaced or partly outside",()=>{
  const center = [[2,1,-1],[4,1,-1],[4,2,-1],[2,2,-1]]
  assert.ok(enclosure(face,center).enclosed)
  const offset = enclosure(face,center.map(([x,y,z])=>[x,y,z-.1]))
  assert.ok(offset.within && !offset.enclosed)
  assert.equal(enclosure(face,center.map(([x,y,z])=>[x,y+1,z])).enclosed,false)
  assert.ok(enclosure(face,face).enclosed)
})
