import test from "node:test"
import assert from "node:assert/strict"
import {advance,reference,wristPanel} from "../../assets/js/at-rest-wrist.mjs"

const road=[[0,0,0],[.04,0,0],[.04,0,0],[.04,.46,0],[0,.46,0]].map(point=>({point}))
const near=(a,b)=>assert.ok(Math.abs(a-b)<1e-10)

test("reference changes preserve the original hundredths",()=>{
  for(const spacing of [.01,.02,.007]) {
    for(const d of [0,.25,.5,1]) {
      const r=reference(d,25,spacing)
      near(r.local,d-.25)
      near(r.interval*spacing,d-.25)
      near(r.back,d)
    }
  }
  assert.throws(()=>reference(0,25,0))
})

test("parked tick, remainder, signed crossings through a repeated bend and BACK",()=>{
  const first=advance(road,null,"forward",1)
  near(first.distance,.00003125)
  assert.deepEqual(first.crossings,[])
  const next=advance(road,first,"forward",59)
  near(next.distance,.1125)
  near(next.inverse,next.distance)
  assert.equal(next.leg,3)
  near(next.pose[1],.0725)
  assert.deepEqual(next.crossings,Array.from({length:11},(_,i)=>i+1))
  const end=advance(road,next,"forward",120)
  near(end.distance,.54)
  near(end.velocity,0)
  const reverse=advance(road,end,"reverse",1)
  near(end.distance-reverse.distance,.00003125)
  const back=advance(road,reverse,"reverse",120)
  near(back.distance,.54-.45*121**2/120**2)
  assert.equal(back.crossings[0],53)
  assert.equal(advance(road,back,"reverse",120).distance,0)
})

test("release, brake and immediate stop have independent consequences",()=>{
  const s=advance(road,null,"forward",60)
  const coast=advance(road,s,"rest",60)
  const brake=advance(road,s,"brake",60)
  const stop=advance(road,s,"stop",1)
  assert.ok(coast.distance>brake.distance && brake.distance>stop.distance)
  assert.equal(stop.distance,s.distance)
  assert.equal(stop.velocity,0)
  assert.throws(()=>advance([],null,"forward",1))
  assert.throws(()=>advance(road,s,"forward",121))
})

test("the Wrist keeps I3 through a pending conflict and fails closed on lost order",()=>{
  const controls=new Map()
  const tag=()=>({get valueAsNumber(){return Number(this.value)},append(){},setAttribute(){},addEventListener(){},replaceChildren(){},dataset:{},style:{},validity:{valid:true}})
  const button=(label,act)=>controls.set(label,act)
  const panel=wristPanel({tag,button,labeled:tag,select:options=>({value:options[0][0]}),check:accept=>accept()})
  const marks={binding:"binding",wrist:{pocket:"one"},road:{registration:"road",visits:road},
    forward:[1,3].map(address=>({address,identity:"distinct-"+address,mark:"I"}))}
  const packet={file:{election:"first",marks},nav:{material_turn:0},chart:"A"}
  const saved={binding:"binding",chart:"A",originName:"table",origin:[0,0,0],pointer:[1,0,0],last:"Visit 2/6",amount:3,units:"feet"}
  const refresh=()=>panel.update(packet,saved,{cloth:[[0,0,0],[1,0,0]],five:[3,1.1,-1]})
  refresh()
  assert.match(panel.read.textContent,/No Wrist election/)
  controls.get("Hold I at address 3")()
  controls.get("Stage displacement")()
  controls.get("Hold I at address 1")()
  controls.get("Resolve placement")()
  controls.get("Resolve placement")()
  assert.match(panel.read.textContent,/distinct-3.*Visit 2.*TABLE 3 feet.*Pending/)
  panel.interrupt("Disconnected")
  refresh()
  assert.match(panel.read.textContent,/Historical/)
  panel.verified()
  refresh()
  assert.match(panel.read.textContent,/Held.*distinct-3.*Pending/)
  packet.file.marks=null
  refresh()
  assert.match(panel.read.textContent,/Historical.*Pending/)
  controls.get("Withdraw trial")()
  assert.equal(panel.pending,false)
  packet.file.marks=marks
  packet.file.election="second"
  panel.verified()
  refresh()
  assert.match(panel.read.textContent,/Historical/)
})

test("reverse and forward brake stop by signed travel even at final zero velocity",()=>{
  for(const sign of [-1,1]) {
    const before={distance:.5-sign*.00001,velocity:sign*.0075}
    const result=advance(road,before,"brake",1,[.5])
    assert.equal(result.distance,.5)
    assert.equal(result.velocity,0)
    assert.deepEqual(result.crossings,[50])
  }
})

test("one increment divides across the bend and inverts in reverse order",()=>{
  const path=[[0,0,0],[.5,0,0],[.5,.5,0]].map(point=>({point}))
  const a=advance(path,null,"forward",120)
  const b=advance(path,a,"forward",6)
  const c=advance(path,b,"forward",1)
  assert.deepEqual(c.spans.map(s=>s.leg),[1,2])
  near(c.spans[0].amount,.003875)
  near(c.spans[1].amount,.00403125)
  const d=advance(path,{distance:c.distance,velocity:-c.velocity},"forward",1)
  assert.deepEqual(d.spans.map(s=>s.leg),[2,1])
  near(d.distance,b.distance)
})
