import assert from "node:assert/strict"
import {createHash} from "node:crypto"
import {readFile} from "node:fs/promises"
import expected from "./seventh-lanterning-expectations.json" with {type:"json"}
import prior from "./expectations-v6.json" with {type:"json"}
import registry from "../../../priv/floatationing/lanterning.json" with {type:"json"}
import {lanterningAppointment} from "../../../assets/js/workshop/floatationing/lanterning.js"
import {prepare,sources} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/model.mjs"
import {frameRegisters,foldCandidate,sourceLength} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/footing-geometry.mjs"
import {nextLocalFootingSource} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/sixth-ordinary.mjs"
import {footingTable} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/registration.mjs"

const sha=async url=>createHash("sha256").update(await readFile(url)).digest("hex")
assert.equal(await sha(new URL(expected.authority.source,import.meta.url)),expected.authority.sha256)
const root=new URL("../../../",import.meta.url)
assert.equal(await sha(new URL(sources.operating,root)),expected.fold.nativeOperatingSha256)
assert.equal(await sha(new URL("../geometry/footings-accretion-folding.md",import.meta.url)),expected.fold.historicalFoldSha256)

const measuredRegistry=(source)=>{
  assert.equal(source.inaugural,expected.inaugural,"inaugural appointmenting")
  assert.equal(source.footingLights,expected.footingLights,"two-light constitution")
  assert.deepEqual(Object.keys(source.options),Object.keys(expected.inscriptions),"voluntary appointments")
  for (const [count,inscription] of Object.entries(expected.inscriptions)) {
    const reading=lanterningAppointment(source,Number(count))
    assert.equal(reading.inscription,inscription,"Footholding association")
  }
  assert.equal(lanterningAppointment(source,2).shoe,expected.mediumShoe,"medium Shoe")
  assert.equal(lanterningAppointment(source,0),null)
  assert.equal(lanterningAppointment(source,4),null)
}
measuredRegistry(registry)
assert.throws(()=>measuredRegistry({...registry,inaugural:1}),/inaugural appointmenting/)
assert.throws(()=>measuredRegistry({...registry,options:{...registry.options,1:{...registry.options[1],inscription:registry.options[3].inscription}}}),/Footholding association/)
assert.throws(()=>measuredRegistry({...registry,footingLights:1}),/two-light constitution/)

const geometry=prepare(Object.fromEntries(await Promise.all(Object.entries(sources).map(async ([key,path])=>
  [key,JSON.parse(await readFile(new URL(path,root),"utf8"))]))))
const registers=frameRegisters(geometry,0)
const frame=expected.originalFrame
const close=(value,reference,message)=>assert.ok(Math.abs(value-reference)<1e-9,message)
const closePoint=(value,reference,message)=>value.forEach((coordinate,index)=>close(coordinate,reference[index],message))

function verifyFrame(candidate,operating) {
  assert.equal(candidate.current.id,frame.id)
  closePoint(candidate.current.frame.origin,frame.origin,"Framinging displacement")
  closePoint(candidate.aperture.center,frame.center,"common center displacement")
  assert.deepEqual(candidate.aperture.normal,frame.normal)
  assert.deepEqual(candidate.sourceSlots.map(slot=>slot.station),frame.nativeStations)
  assert.equal(candidate.capacity,frame.initialCapacity)
  assert.equal(operating.appointments.footingTurn,frame.localTurn)
  assert.equal(operating.appointments.framingTurn,frame.framingTurn)
  assert.deepEqual(operating.datum.worldZero,frame.groundward,"Ground displacement")
}
verifyFrame(registers,geometry.operating)

const table=footingTable(geometry)
function verifyTableReference(table) {
  assert.deepEqual(table.datum,prior.appointingGeometry.table,"retained Table center")
  closePoint(table.center,[6,3.02,-2],"retained represented supported face")
  assert.deepEqual(table.rings.map(ring=>ring.diameter),[1,2,3],"ordered geometrical divisions")
  assert.deepEqual(table.datum.map((coordinate,index)=>coordinate-frame.groundward[index]),[3,3,0],"signed ZERO to the retained Table datum")
  assert.ok(table.authority.includes("no predicate or threshold"),"geometrical divisions confer no predicate")
}
verifyTableReference(table)
assert.throws(()=>verifyTableReference({...table,authority:"automatic threshold"}),/confer no predicate/)
assert.throws(()=>verifyFrame({...registers,aperture:{...registers.aperture,center:[...frame.origin]}},geometry.operating),/common center displacement/)
assert.throws(()=>verifyFrame({...registers,current:{...registers.current,frame:{...registers.current.frame,origin:[0,0,0]}}},geometry.operating),/Framinging displacement/)
assert.throws(()=>verifyFrame(registers,{...geometry.operating,datum:{worldZero:[0,1,0]}}),/Ground displacement/)

const footings=[]
for (let ordinal=1;ordinal<=6;ordinal++) {
  const length=sourceLength(ordinal)
  const from=footings.at(-1)?.sourceInterval[1] ?? 0
  footings.push({id:"comparison/"+ordinal,length,sourceInterval:[from,from+length],framing:{id:frame.id}})
}
const state={framework:{registers,frameIndex:0},embodied:{localSuccessions:footings.slice(0,2),seventhLanterning:1}}
assert.equal(nextLocalFootingSource({...state,embodied:{...state.embodied,localSuccessions:footings.slice(0,1)}},geometry).station,24)
assert.equal(nextLocalFootingSource(state,geometry),null,"no third signed station furnished in the first native Framinging")

// This isolated substitute is a selection-law control. It grants no operative station or fit.
const assembly=geometry.operating.assembly
const example=assembly.footings.find(record=>record.station===24)
const extraSource={...example,station:25,section:"comparison:test-only/third"}
const trialAssembly={...assembly,footings:[...assembly.footings,extraSource],transitions:[
  {...assembly.transitions[0],footingStations:[...frame.nativeStations,extraSource.station]},...assembly.transitions.slice(1)]}
const trialGeometry={...geometry,operating:{...geometry.operating,assembly:trialAssembly}}
function preserveSource(selector) {
  for (const seventhLanterning of [1,2,3])
    assert.equal(selector({...state,embodied:{...state.embodied,seventhLanterning}},trialGeometry),
      extraSource,"count cannot limit a separately registered source")
}
preserveSource(nextLocalFootingSource)
assert.throws(()=>preserveSource((current,source)=>current.embodied.localSuccessions.length>=current.embodied.seventhLanterning ? null :
  nextLocalFootingSource(current,source)),/count cannot limit/)

const third=foldCandidate(footings.slice(0,3),registers)
function verifyThird(candidate) {
  assert.equal(candidate.occupiedProfile.width,expected.fold.profile[0],"unchanged finite width")
  assert.equal(candidate.occupiedProfile.thickness,expected.fold.profile[1],"unchanged finite thickness")
  closePoint(candidate.feed.incidence.point,frame.center,"through common center")
  closePoint(candidate.feed.margins,expected.fold.feedMargins,"signed finite feed")
  close(candidate.feed.incidence.depth,expected.fold.commonCenterDepth,"native lead")
  assert.equal(candidate.feed.incidence.sign,1)
  assert.equal(candidate.feed.admitted,true)
  assert.equal(candidate.physicalJoin,null)
  assert.deepEqual(candidate.bands.map(band=>band.id),["comparison/3","comparison/2","comparison/1"],"retained material IDs")
  for (const [index,band] of candidate.bands.entries()) {
    const footing=footings[2-index]
    assert.deepEqual(band.sourceInterval,footing.sourceInterval,"stable ordered material interval")
    assert.equal(band.length,footing.length)
    const next=candidate.bands[index+1]
    if (next) {
      closePoint(band.sections.at(-1).point,next.sections[0].point,"connected strip centerline")
      for (const [corner,point] of band.sections.at(-1).corners.entries())
        closePoint(point,next.sections[0].corners[corner],"connected finite section")
      assert.ok(band.heights[0]<next.heights[0],"newest nearest floor")
    }
  }
  close(candidate.bands[0].length,expected.fold.thirdComparativeSourceLength,"third source length")
  close(candidate.overpass.clearance,expected.fold.thirdComparativeClearance,"third sampled axial clearance")
  assert.equal(candidate.sweep.firstRefusal,null)
  close(candidate.supply.deployedLength,footings[2].sourceInterval[1],"no disappearance")
}
verifyThird(third)
assert.throws(()=>verifyThird({...third,occupiedProfile:{...third.occupiedProfile,thickness:.01}}),/unchanged finite thickness/)
assert.throws(()=>verifyThird({...third,bands:third.bands.slice(0,2)}),/retained material IDs/)
assert.throws(()=>verifyThird({...third,supply:{...third.supply,deployedLength:0}}),/no disappearance/)

const refusal=expected.fold.firstSampledOccupiedRefusal
const terminal=foldCandidate(footings.slice(0,refusal.fold),registers).sweep.firstRefusal
assert.equal(foldCandidate(footings.slice(0,refusal.fold-1),registers).sweep.firstRefusal,null)
assert.ok(terminal?.overlap,"finite stock refusal remains")
close(terminal.progress,refusal.progress,"first refused occupied sample")
close(terminal.clearance,refusal.signedClearance,"signed occupied overlap")
assert.equal(state.embodied.localSuccessions.length,2,"bounded trial leaves Standing unchanged")
console.log("Seventh Lanterning and finite further fold passed · TWO, correct inscriptions, independent source custody, common feed, explicit sixth trial overlap and count-cap refusals.")
