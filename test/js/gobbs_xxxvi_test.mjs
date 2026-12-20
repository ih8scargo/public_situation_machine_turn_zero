import test from "node:test"
import assert from "node:assert/strict"
import {parkedBearing, recoverBearing, claspReceipt, showDetent} from "../../assets/js/at-rest-decoder.js"

const prepared={draft_revision:"file1",address:[0,0],pocket:"one",plane:{center:[1,2,3]},reservation:{interval:[1,2]}}
const before={scope:"one",geometry_revision:"g",generation:2,receiver_revision:["local",4,5,"ninth"],
  standing:{identity:"recognized",holding:true,turn:4},restep:{prepared,token:"lock",isolated:true}}
const params={action:"restep-sweep",token:"lock",face:"A"}
const next={...before,generation:3,receiver_revision:["local",5,6,"ninth"],
  standing:{...before.standing,turn:5},restep:{isolated:true,acquired:{...prepared,turn:5}}}

test("Park belongs to this signed context and source alone",()=>{
  const arch={source:{},focus:"gallery",stage:1,aspect:"eye",side:"B"}
  const parked=parkedBearing(before,arch)
  arch.stage=6
  for (const other of [null,next,{...before,scope:"peer"},{...before,generation:3}])
    assert.equal(recoverBearing(parked,other,arch),false)
  assert.equal(recoverBearing(parked,before,{...arch,source:{}}),false)
  assert.equal(arch.stage,6)
  assert.ok(recoverBearing(parked,before,arch))
  assert.equal(arch.stage,1)
})

test("Only one detent for duplicate delivery of the matching elected receipt",()=>{
  const reads=[]
  const el={dataset:{},set textContent(text){reads.push(text)}}
  for(let i=0;i<3;i++) showDetent(el,claspReceipt(before,params,{context:next},next))
  assert.deepEqual(reads,["PRETEND · synthetic receipt · CLICK · RE-STANDING COB · TURN 4 → 5 · one"])
})

test("No detent for a refusal, lock alone, stale source, peer or skipped TURN",()=>{
  for(const changed of [{action:"material-lock"},{action:"material-regard"},{token:"old"},{face:"B"}])
    assert.equal(claspReceipt(before,{...params,...changed},{context:next},next),null)
  assert.equal(claspReceipt(before,params,{context:next,refusal:"held"},next),null)
  assert.equal(claspReceipt(before,params,{context:next},before),null)
  for(const replacement of [{scope:"peer"},{generation:4},{geometry_revision:"next"},{receiver_revision:["peer"]},
    {standing:{...next.standing,turn:6}},{restep:{token:"held"}},...[
      {turn:4},{draft_revision:"file2"},{address:[0,1]},{pocket:"two"},{reservation:{}},{plane:{}}
    ].map(change=>({restep:{acquired:{...next.restep.acquired,...change}}}))]) {
    const context={...next,...replacement}
    assert.equal(claspReceipt(before,params,{context},context),null)
  }
})

test("Finite glass cone retains a sliver of /02 even though both centers pass below stock",async()=>{
  const {readFile}=await import("node:fs/promises")
  const read=async path=>JSON.parse(await readFile(new URL("../../"+path,import.meta.url),"utf8"))
  const {eye,stock}=await read("docs/architecture/inspectioning/machine-atlas/source-world.json")
  const {registration,wedgings}=await read("priv/grounding/eighteenth/civic-registration.json")
  assert.equal(registration.cob.registeredAddress,"eighteenth:configuration/here/9")
  const glass=stock["cb:glass"].bounds
  const [rear]=stock["cb:monitor"].bounds
  const lerp=(a,b,t)=>a.map((x,i)=>x+t*(b[i]-x))
  const edges=p=>p.map((a,i)=>[a,p[(i+1)%p.length]])
  for (const [i,margin] of [[1,-.145885811],[2,-.169406375]]) {
    let polygon=wedgings[i].opening.slice(0,4)
    const target=lerp(polygon[0],polygon[2],.5)
    const hit=lerp(eye,target,(rear[2]-eye[2])/(target[2]-eye[2]))
    assert.ok(Math.abs(hit[1]-rear[1]-margin)<1e-9)
    assert.ok(polygon.every(p=>p[2]>glass[0][2] && glass[0][2]>eye[2]))
    // Lift the four front glass edges to half-spaces through S.
    for (const axis of [0,1]) for (const side of [0,1]) {
      const distance=p=>(1-2*side)*((p[axis]-eye[axis])*(glass[0][2]-eye[2])-
        (glass[side][axis]-eye[axis])*(p[2]-eye[2]))
      const clipped=[]
      for (const [a,b] of edges(polygon)) {
        const u=distance(a),v=distance(b)
        if (u>=0) clipped.push(a)
        if ((u<0)!==(v<0)) clipped.push(lerp(a,b,u/(u-v)))
      }
      polygon=clipped
    }
    if (i===2) assert.deepEqual(polygon,[])
    else {
      // Each filed Opening is vertical. Integrate y against signed run along its sill.
      const area=Math.abs(edges(polygon).reduce((sum,[a,b])=>sum+
        Math.sign(b[0]-a[0])*Math.hypot(b[0]-a[0],b[2]-a[2])*(a[1]+b[1])/2,0))
      assert.ok(Math.abs(area-.109474123)<1e-9)
    }
  }
})

test("A stale accepted pocket or changed isolation cannot announce a receipt",()=>{
  for (const restep of [{...next.restep,isolated:false},{...next.restep,token:"again"},
    {...next.restep,acquired:{...next.restep.acquired,pocket:"other"}}]) {
    assert.equal(claspReceipt(before,params,{context:next},{...next,restep}),null)
  }
  assert.equal(claspReceipt(before,params,{context:next},null),null)
})
