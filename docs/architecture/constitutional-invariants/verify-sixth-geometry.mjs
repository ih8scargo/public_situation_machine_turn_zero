import assert from "node:assert/strict"
import {createHash} from "node:crypto"
import {readFile} from "node:fs/promises"
import {prepare,sources} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/model.mjs"
import {originate} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/embodied-geometry.mjs"
import {furnishTheatre} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/theatre.mjs"
import {embodied,collarTransfer} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/impression.mjs"
import {verifySource} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/registration.mjs"
import {quarterProjection} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/projectioning.mjs"
import {termProjection} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/reservations.mjs"
import {inspectSixthGeometry,tunnelingReadings} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/sixth-geometry.mjs"
import {composePretend} from "./pretend-registration.mjs"

const root=new URL("../../../",import.meta.url)
const source=async (path,hash)=>{
  const bytes=await readFile(new URL(path,root))
  assert.equal(createHash("sha256").update(bytes).digest("hex"),hash,path)
  return JSON.parse(bytes)
}
const data=Object.fromEntries(await Promise.all(Object.entries(sources).map(async ([key,path])=>{
  const bytes=await readFile(new URL(path,root))
  await verifySource(key,bytes)
  return [key,JSON.parse(bytes)]
})))
const geometry=prepare(data,{minLevel:-2})
const origin=originate(geometry)
const theatre=furnishTheatre(geometry,origin)
const model=composePretend(geometry,origin,theatre,axis=>collarTransfer(geometry,embodied(geometry),axis,true).transfer)
const measured=inspectSixthGeometry(geometry,origin,theatre,model)
const {appointingGeometry:appointment}=JSON.parse(await readFile(new URL("expectations-v6.json",import.meta.url)))
assert.equal(geometry.operating.appointments.footingTurn,appointment.localFootingTurn)
assert.equal(geometry.operating.appointments.framingTurn,appointment.framingTurn)
assert.equal(geometry.operating.assembly.capacity,appointment.initialCapacity)
const near=(a,b)=>assert.ok(Math.abs(a-b)<1e-9,`${a} ≠ ${b}`)
const nearby=(a,b)=>{assert.equal(a.length,b.length);a.forEach((n,i)=>near(n,b[i]))}
const opposite=(a,b)=>nearby(a,b.map(n=>-n))

const r59=await source("docs/architecture/geometry/diagrams/toybox-movement-4.json",
  "f97ffc919596c8336c561050344781595695b33d6f18da6c0d470b8c54b5a9e1")
const historic=Object.fromEntries(r59.evidence.stands.map(record=>[record.id,record]))
const fullOrder=["XT TO XT","XT TOWARD XT","XT TOWARD YT","YT TOWARD YT","YT TOWARD XT"]
function verifyStands(stands) {
  assert.deepEqual(stands.seat,appointment.seat,"retained seated locality")
  assert.deepEqual(stands.relations,fullOrder,"full five-relation succession")
  assert.equal(stands.TWO.relation,fullOrder[2],"TWO directed relation")
  assert.equal(stands.FIVE.relation,fullOrder[4],"FIVE directed relation")
  nearby(stands.TWO.from,historic.TWO.point)
  nearby(stands.TWO.toward,historic.TWO.target)
  nearby(stands.THREE.point,historic.FIVE.target)
  nearby(stands.FOUR.point,historic.FOUR.point)
  nearby(stands.FIVE.from,historic.FIVE.point)
  nearby(stands.FIVE.through,historic.FIVE.through)
  nearby(stands.FIVE.toward,historic.FIVE.target)
  opposite(stands.TWO.direction,stands.FIVE.direction)
  assert.equal(stands.FOUR.measurementLaw,null)
}
verifyStands(measured.stands)
assert.throws(()=>verifyStands({...measured.stands,relations:[fullOrder[2],fullOrder[4]]}),/full five-relation/)
assert.throws(()=>verifyStands({...measured.stands,FIVE:measured.stands.TWO}),/FIVE directed relation/)

const {human,cob,translation,inverse,tableReceiver}=measured.upOne
assert.deepEqual(human,{from:appointment.ground,toward:appointment.seat,up:[0,1,0]})
assert.deepEqual(cob.from,appointment.table)
assert.deepEqual(cob.toward,appointment.cob)
assert.deepEqual(cob.up,human.up)
assert.deepEqual(translation,[3,3,1])
assert.deepEqual(inverse,[-3,-3,-1])
for (const end of ["from","toward"]) {
  nearby(human[end].map((n,i)=>n+translation[i]),cob[end])
  nearby(cob[end].map((n,i)=>n+inverse[i]),human[end])
}
nearby(tableReceiver.from,[6.9,3.03,-2])
nearby(tableReceiver.toward,[6.9,4.03,-2])

const {fold,support}=measured
function verifyFold(fold,support) {
  assert.deepEqual(fold.eye,appointment.eyeAndStringOrigin,"common Eye")
  assert.deepEqual(fold.seam.eye,fold.eye)
  assert.deepEqual(fold.seam.endpoints,[[1,2.4,-1],[5,2.4,-1]])
  for (const [i,a] of fold.here.corners.entries()) {
    const b=fold.here.corners[(i+1)%4]
    near(Math.hypot(...a.map((n,j)=>n-b[j])),appointment.hereExtents[i%2])
  }
  assert.equal(fold.pan.angle,-15)
  assert.deepEqual(fold.pan.stock.bounds,[[2.65,1.04,-3.35],[3.35,1.1,-2.65]])
  nearby(fold.pan.signedPlaneRange,[-0.7814218749803477,-0.23723602210421219])
  assert.ok(fold.pan.separated,"ideal Square and finite stock box")
  assert.equal(fold.table.angle,-45)
  assert.deepEqual(fold.table.center,appointment.table)
  assert.equal(fold.table.radius,1.5)
  nearby(fold.table.slices.map(x=>x.height),[2.98,3,3.02])
  nearby(fold.table.slices.map(x=>x.margin),[.02099143229508571,.024789552339760323,.028594826219896508])
  near(fold.table.radialSeparationAcrossThickness,.02099143229508571)
  assert.equal(fold.native.station,appointment.protectedPan.station,"native occupied station")
  assert.equal(fold.native.solid,appointment.protectedPan.body)
  assert.deepEqual(fold.native.hit,[3.18,1.04,-3.02])
  near(fold.native.margin,appointment.protectedPan.signedMargin)
  assert.deepEqual(support.lower.endpoints,[[1,1.75,-3.4],[5,1.75,-3.4]],"support has its own origin")
  assert.deepEqual(support.upper.endpoints,[[1,2.1,-3.4],[5,2.1,-3.4]])
  nearby(support.deltaToEye,[0,.65,2.4])
  assert.equal(support.mount,null)
  assert.equal(support.swing.degrees,45)
  assert.deepEqual(support.swing.bar,support.lower.endpoints)
  assert.notDeepEqual(support.swing.bar,fold.seam.endpoints)
}
verifyFold(fold,support)
assert.throws(()=>verifyFold({...fold,eye:support.lower.center},support),/common Eye/)
assert.throws(()=>verifyFold(fold,{...support,lower:{endpoints:fold.seam.endpoints}}),/support has its own origin/)
assert.throws(()=>verifyFold({...fold,native:{...fold.native,margin:.02}},support),/≠/)

const {passage}=measured
function verifyPassage(passage) {
  assert.deepEqual(passage.bridge.from,[3,.65,-2.5])
  assert.deepEqual(passage.bridge.toward,appointment.bridge,"Bridge terminal")
  nearby(passage.bridge.delta,[0,1,1])
  assert.deepEqual(passage.tube.receiver.origin,appointment.cage,"Cage datum")
  near(passage.separation,2.2597566240637503)
  assert.equal(passage.tube.id,"renewal:pocketing/interval-R")
  assert.deepEqual(passage.tube.offices.map(x=>x.name),[
    "Projectioning Crossing","Gallery Floor","Gallery Door","CUBICAL Letter Cage","Mixing Chamber",
    "ONWARD","UPSTANDING","RAIL","LONGHOUSE","Table",
  ],"ordered receiving offices")
  assert.ok(passage.tube.sections.every(x=>x.vertices.length===4),"finite source sections")
  const rail=passage.tube.offices.find(x=>x.name==="RAIL")
  assert.deepEqual(rail.sections.map(x=>x.id),Array.from({length:7},(_,i)=>"flick-to-approach-v2/00"+i))
  const table=passage.tube.offices.at(-1)
  nearby(table.from.point,[6.6,3.03,-2])
  nearby(table.tail.point,[6.9,3.03,-2])
  assert.equal(passage.tube.actualCourseAuthorized,false)
  assert.equal(passage.tube.receipt,null)
}
verifyPassage(passage)
assert.throws(()=>verifyPassage({...passage,bridge:{...passage.bridge,toward:passage.tube.receiver.origin}}),/Bridge terminal/)
assert.throws(()=>verifyPassage({...passage,tube:{...passage.tube,
  offices:passage.tube.offices.filter(x=>x.name!=="Gallery Door")}}),/ordered receiving offices/)

const fixture={
  id:"r59-term",material:"exact-material",revision:3,text:"ONE recursive line",
  source:{id:"original-source"},extent:{head:{point:[0,0,0]},interimTail:{point:[4,0,0]},length:4},
  embodiedOrigin:{from:origin.here.center,pin:origin.zeroeth.id},
}
const target={key:"exact-pocket",road:"retained-road",turn:0}
const projection=termProjection(fixture,target,[.06,.01])
const tunnel=tunnelingReadings(projection,fixture,target)
assert.equal(tunnel.chart,projection.chart)
assert.equal(tunnel.material,fixture.material)
assert.equal(tunnel.source,fixture.source.id)
assert.equal(tunnel.revision,fixture.revision)
assert.equal(tunnel.purchase,fixture.embodiedOrigin.from)
assert.equal(tunnel.purchaseReference,fixture.embodiedOrigin.pin)
assert.deepEqual(tunnel.relations,fullOrder)
assert.equal(tunnel.TWO.start,projection.head)
assert.equal(tunnel.TWO.end,projection.tail)
assert.equal(tunnel.FIVE.start,projection.tail)
assert.equal(tunnel.FIVE.end,projection.head)
assert.equal(tunnel.terminal,projection.tail)
opposite(tunnel.TWO.direction,tunnel.FIVE.direction)
const scopes=["vanishing","returning","returning","returning","vanishing"]
for (const [i,reverse] of tunnel.FIVE.samples.entries()) {
  const forward=tunnel.TWO.samples.at(-1-i)
  near(reverse.q+forward.q,1)
  near(reverse.sourceQ,forward.sourceQ)
  nearby(reverse.curved,forward.curved)
  nearby(reverse.radial,forward.radial)
  opposite(reverse.tangent,forward.tangent)
  opposite(reverse.binormal,forward.binormal)
  assert.equal(reverse.phase,scopes[i])
}
const verifyBend=reading=>nearby(reading.bend.point,[2,.8284271247461901,0])
verifyBend(tunnel)
const turnedChart=quarterProjection(projection.head.point,projection.tail.point,[0,Math.SQRT1_2,Math.SQRT1_2])
assert.throws(()=>verifyBend(tunnelingReadings({...projection,chart:turnedChart},fixture,target)),/≠/)
const forwardMiddle=tunnel.TWO.samples[2].radial
const returnMiddle=tunnel.FIVE.samples[2].radial
near(Math.atan2(Math.hypot(...forwardMiddle.map((n,i)=>n-returnMiddle[i])),
  forwardMiddle.reduce((sum,n,i)=>sum+n*returnMiddle[i],0))*180/Math.PI,appointment.additionalRotationDegrees)
assert.throws(()=>tunnelingReadings({...projection,material:"other"},fixture,target),/changed material/)
assert.throws(()=>tunnelingReadings({...projection,head:projection.tail},fixture,target),/directed addresses/)
assert.throws(()=>tunnelingReadings(projection,fixture,{...target,key:"unrelated"}),/Pocketing/)

const inventory=await source("docs/architecture/constitutional-invariants/complete-inventory.json",
  "29a41d1fe513d7dd09780ad223a4d4f780c5b2e4ec84d001aa549e0b398e314a")
assert.deepEqual(inventory.absent.records.map(x=>x.id),[
  "installed-ceiling-optics","ordinarily-qualified-physical-theatre-entry","fitted-table-to-tube",
  "manufactured-cob-janusite-receiving-join","constitutive-seventh-law","exact-installed-flooring-zero",
  "first-character-physical-transfer",
])
console.log("Sixth geometry verified · source-bound TWO/FIVE, UP ONE, two ideal Fold readings, bar and native passage refusals")
