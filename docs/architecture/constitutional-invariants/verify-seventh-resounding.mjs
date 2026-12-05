import assert from "node:assert/strict"
import {readFileSync} from "node:fs"
import {termProjection} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/reservations.mjs"
import {resoundingComparison} from "./seventh-resounding-pretend.mjs"

const wanted = JSON.parse(readFileSync(new URL("./expectations-v7.json",import.meta.url))).resounding
const owner = {human:"fixture-human-from-here",tupleShip:"fixture-tuple-ship-a"}
const recipient = {human:"fixture-human-from-there",tupleShip:"fixture-tuple-ship-b"}
const outsider = {human:"fixture-human-elsewhere",tupleShip:"fixture-tuple-ship-c"}
const fixtures = [
  {...owner,configuration:"A:local-plane",aperture:{id:"A:four-wide",origin:wanted.receivingApertures[0],axes:[[1,0,0],[0,1,0],[0,0,1]]}},
  {...recipient,configuration:"B:opposed-plane",aperture:{id:"B:four-wide",origin:wanted.receivingApertures[1],axes:[[-1,0,0],[0,1,0],[0,0,-1]]}},
  {...outsider,configuration:"C:uninvited",aperture:{id:"C:four-wide",origin:[0,0,0],axes:[[1,0,0],[0,1,0],[0,0,1]]}},
]
const authored = {
  id:"fixture-term",material:"fixture:material/ROOM",source:{id:"fixture:owner-text"},revision:2,text:"ROOM",
  extent:{head:{point:[.5,1,0]},interimTail:{point:[2.5,1,0]},length:2},
}
const placement = termProjection(authored,{key:"fixture:owner-private-pocket",road:"fixture:private-road"},[.06,.01])
const address = {source:"fixture:owner-text",material:"fixture:material/ROOM",revision:2,turn:"fixture:secured-turn/01"}
const privateStanding = {...address,word:"ROOM",rooming:"fixture:other-private-room-register",projection:placement}
const own = resoundingComparison(fixtures,[{owner:owner.tupleShip,standing:privateStanding}])
const requested = {address,originatingShip:owner.tupleShip,office:wanted.access}

assert.deepEqual(own.privateStanding(owner),privateStanding)
assert.equal(own.privateStanding(recipient),undefined)
assert.throws(()=>own.privateStanding({...recipient,tupleShip:owner.tupleShip}),/unregistered fixture identity/)
assert.throws(()=>own.regard(recipient,requested),/no voluntary RE-SOUNDING/)
assert.throws(()=>own.appoint({by:recipient,toward:owner,address,office:"RE-SOUNDING"}),/different secured source/)
assert.throws(()=>own.appoint({by:owner,toward:recipient,address,office:"retaining privately"}),/express RE-SOUNDING/)

const offer = own.appoint({by:owner,toward:recipient,address,office:"RE-SOUNDING"})
assert.throws(()=>own.assent(outsider,offer),/no voluntary RE-SOUNDING/)
assert.throws(()=>own.regard(recipient,{...requested,offer}),/require receiving ASSENT/)
own.assent(recipient,offer)
assert.throws(()=>own.regard(outsider,{...requested,offer}),/no voluntary RE-SOUNDING/)
for (const office of wanted.prohibited)
  assert.throws(()=>own.regard(recipient,{...requested,offer,office}),/Regarding only/)
for (const [field,substitute] of Object.entries({source:"unrelated",material:"other",revision:3,turn:"rewritten"}))
  assert.throws(()=>own.regard(recipient,{...requested,offer,address:{...address,[field]:substitute}}),/exact announced Standing/)

const origin = own.regard(owner,requested)
const receiving = own.regard(recipient,{...requested,offer})
assert.deepEqual(origin.address,address)
assert.deepEqual(receiving.address,address)
assert.equal(receiving.word,"ROOM")
assert.notEqual(receiving.aperture,origin.aperture)
assert.notEqual(receiving.configuration,origin.configuration)
assert.notEqual(receiving.tupleShip,origin.tupleShip)
assert.equal(receiving.receipt,null)
assert.equal(receiving.acquisitions,0)
assert.ok(!("rooming" in receiving) && !("projection" in receiving))
const clean = p => p.map(coordinate=>coordinate===0 ? 0 : coordinate)
const near = (a,b) => a.forEach((value,i)=>assert.ok(Math.abs(value-b[i])<1e-9))
for (const [i,sample] of receiving.samples.entries()) {
  const a = origin.samples[i]
  assert.equal(sample.q,a.q)
  assert.deepEqual(sample.world,a.world)
  near(sample.reciprocal,sample.world)
  near(a.reciprocal,a.world)
  near(sample.flat,[(3-sample.world[0])/4,sample.world[1]/4])
  near(a.flat,[sample.world[0]/4,sample.world[1]/4])
}
assert.deepEqual(origin.samples.at(0).world,[.5,1,0])
assert.deepEqual(origin.samples.at(-1).world,[2.5,1,0])
near(clean(origin.samples[2].world),[1.5,Math.SQRT2,0])
assert.deepEqual(own.privateStanding(owner),privateStanding)
assert.equal(own.privateStanding(recipient),undefined)
console.log("Seventh bounded RE-SOUNDING · express appointment, receiving ASSENT, two signed apertures, exact one material, privacy and authority refusals passed")
