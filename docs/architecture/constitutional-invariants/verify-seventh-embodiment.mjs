import assert from "node:assert/strict"
import {createHash} from "node:crypto"
import {readFile} from "node:fs/promises"
import {prepare,sources} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/model.mjs"
import {originate} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/embodied-geometry.mjs"
import {verifySource} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/registration.mjs"
import {seventhEmbodiment} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/seventh-embodiment.mjs"

const root=new URL("../../../",import.meta.url)
const expected=JSON.parse(await readFile(new URL("./seventh-embodiment-expectations.json",import.meta.url)))
const exact=async ({path,sha256})=>{
  const bytes=await readFile(new URL(path,root))
  assert.equal(createHash("sha256").update(bytes).digest("hex"),sha256,path)
  return bytes.toString("utf8")
}
const body=JSON.parse(await exact(expected.source.body))
const clauses=await exact(expected.source.mouthToStaging)
const clauseBlock=clauses.match(/const phaseText=(\[[\s\S]*?\]);/)[1]
const original=JSON.parse(clauseBlock)
assert.equal(original.length,5)
const report=await readFile(new URL("./round-seven-embodiment.md",import.meta.url),"utf8")
assert.ok(report.includes(original.join("\n")),"the five historical clauses appear in their original order and working spelling")
assert.ok(report.includes(expected.source.mouthToStaging.revision),"historical Mouth-to-Staging Git revision")

const data=Object.fromEntries(await Promise.all(Object.entries(sources).map(async ([key,path])=>{
  const bytes=await readFile(new URL(path,root))
  await verifySource(key,bytes)
  return [key,JSON.parse(bytes)]
})))
const geometry=prepare(data,{minLevel:-2})
const origin=originate(geometry)
const n=(got,want,name)=>assert.ok(Number.isFinite(got)&&Math.abs(got-want)<1e-8,name+" · "+got+" ≠ "+want)
const point=(got,want,name)=>{
  assert.equal(got?.length,want.length,name)
  want.forEach((value,i)=>n(got[i],value,name))
}
const sub=(a,b)=>a.map((v,i)=>v-b[i])
const add=(a,b)=>a.map((v,i)=>v+b[i])
const scale=(a,k)=>a.map(v=>v*k)
const dot=(a,b)=>a.reduce((sum,v,i)=>sum+v*b[i],0)
const deg=a=>a*180/Math.PI
const rad=a=>a*Math.PI/180
const yaw=([x,y,z],angle)=>{
  const c=Math.cos(rad(angle)),s=Math.sin(rad(angle))
  return [c*x+s*z,y,-s*x+c*z]
}
const inFrame=(frame,p)=>frame.basis.map(a=>dot(sub(p,frame.origin),a))

const originalMaterial={id:"fixture-term",material:"fixture-human-material",source:{id:"Human's exact source"},revision:8,
  extent:{pointer:{address:"HALF"},length:.4},lastInput:"text",embodiedOrigin:{from:origin.here.center},
  originatingImpression:[{collar:{transfer:{particularPurchase:-17,axis:[0,1,0]}}}],
  secured:{turn:"fixture-registered-turn",placement:{chart:{law:"CI-139",length:.4,developed:.44}}}}
const materialBefore=structuredClone(originalMaterial)
const inspect=opts=>seventhEmbodiment(geometry,origin,body,{term:originalMaterial,retainedTerm:originalMaterial,...opts})

function assertBody({body,collar,illumination,reach,mainProjectioning,snailHouseEye,tableCamera},hip=0) {
  point(body.seat,expected.seat,"fixed Seat")
  point(body.sacral,expected.sacral,"originating purchase moved")
  point(body.hipInSacralChart,expected.hipInSacralChart,"conjoint hip frame")
  point(body.hips.left,add(expected.sacral,yaw(sub(expected.leftHip,expected.sacral),hip)),"independent left hip displacement")
  point(body.hips.right,add(expected.sacral,yaw(sub(expected.rightHip,expected.sacral),hip)),"independent right hip displacement")
  point(body.hipCenter,add(expected.sacral,yaw(sub(expected.hipCenter,expected.sacral),hip)),"conjoint hip center")
  n(Math.hypot(...sub(body.hips.left,body.hips.right)),expected.hipSpacing,"conjoint hip spacing")
  n(dot(sub(body.head.bar[1],body.head.bar[0]),body.head.forward),0,"Head forward axis perpendicular to ear bar")
  n(Math.hypot(...body.head.forward),1,"unit Head axis")
  point(body.regarding.origin,body.head.eye,"embodied Regarding issues from exact Eye")
  assert.notDeepEqual(body.regarding.origin,tableCamera.eye,"external Camera substituted for Human Eye")
  point(collar.origin,expected.sacral,"detached Collar")
  point(collar.toward,expected.clothCenter,"source Cloth incidence")
  collar.cloth.purchases.forEach((p,i)=>point(p,expected.cloth[i],"exact Cloth purchase"))
  const delta=sub(expected.clothCenter,expected.sacral)
  n(collar.parameter,Math.hypot(...delta),"finite Collar comparison extent")
  point(add(collar.origin,scale(collar.direction,collar.parameter)),collar.toward,"actual signed Collar line")
  n(collar.incidence,delta[2]/Math.hypot(...delta),"signed Cloth incidence")
  n(reach.perpendicular.signedDot,0,"independent perpendicular reference planes")
  point(reach.pointing.from,expected.pointingFrom,"pointing origin")
  point(reach.pointing.toward,expected.pointingToward,"pointing limit")
  n(reach.pointing.extent,expected.pointingExtent,"native pointing extent")
  assert.deepEqual(reach.pointing.reciprocal,[reach.pointing.toward,reach.pointing.from])
  point(reach.voice.origin,expected.voicingOrigin,"floating input origin")
  point(reach.inkwell.origin,expected.inkwell,"Inkwell locality")
  point(reach.floor.origin,expected.galleryFloor,"signed Gallery Floor")
  point(reach.door.origin,expected.registeredDoorPlane,"signed door plane")
  point(reach.receivingCage.origin,expected.receivingCage,"distinct receiving Cage")
  n(reach.needle.extent,expected.quillingNeedleExtent,"Needle course distinct from Pointing")
  point(mainProjectioning.origin,expected.fixedMainProjectioning,"Main Projectioning")
  point(snailHouseEye.origin,expected.fixedSnailHouseEye,"Snail House Eye")
  point(tableCamera.eye,expected.fixedTableCamera,"Table Camera")
  point(illumination.reciprocalOrigin,expected.inauguralShoulderOrigin,"exact illumination reciprocal")
  const [x,y,z]=illumination.aperture.basis.map(axis=>dot(illumination.direction,axis))
  n(deg(Math.atan2(x,z)),expected.inheritedIlluminationAzimuth,"additional unappointed angular rotation")
  n(deg(Math.atan2(y,Math.hypot(x,z))),expected.inauguralIlluminationElevation,"appointed 45° elevation")
  n(illumination.cubicElevation,expected.cubicElevation,"independent CUBICAL diagonal")
  assert.equal(reach.material.source,originalMaterial.source.id,"authored material replaced")
  assert.equal(reach.material.revision,originalMaterial.revision,"authored revision replaced")
  assert.deepEqual(collar.retained.placement,originalMaterial.secured.placement,"particular DEFORMATIONING reset")
  assert.equal(collar.retained.turn,originalMaterial.secured.turn,"retained TURN")
}

const rest=inspect()
assertBody(rest)
point(rest.body.head.center,expected.neutralHead,"AT REST Head")
point(rest.body.regarding.direction,expected.neutralRegarding,"AT REST Human Regarding")
rest.body.head.bar.forEach((p,i)=>point(p,expected.neutralEarBar[i],"AT REST ear bar"))
for (const [hip,head] of [[10,-15],[-10,15]]) {
  const placed=inspect({hip,head})
  const headOnly=inspect({head})
  assertBody(placed,hip)
  assertBody(headOnly)
  assert.notDeepEqual(placed.body.regarding.direction,rest.body.regarding.direction)
  assert.deepEqual(placed.illumination,rest.illumination,"Head or seated pose alone cannot move the light")
  assert.deepEqual(headOnly.body.hips,rest.body.hips,"Head leaves both hips fixed")
  assert.deepEqual(headOnly.body.sacral,rest.body.sacral,"Head leaves sacral PITTONING fixed")
  assert.notDeepEqual(headOnly.body.regarding.direction,headOnly.reach.pointing.direction)
  assert.deepEqual(placed.collar.retained,rest.collar.retained,"Regarding retains exact earlier material")
}
const aperture=inspect({apertureTurn:12})
assertBody(aperture)
assert.notDeepEqual(aperture.illumination.origin,rest.illumination.origin)
point(aperture.illumination.aperture.origin,expected.twelveDegreeApertureOrigin,"source aperture pose")
point(inFrame(aperture.illumination.aperture,aperture.illumination.origin),rest.illumination.localPosition,"aperture-relative lamp origin")
point(aperture.illumination.localDirection,rest.illumination.localDirection,"aperture-relative bearing")
assert.deepEqual(aperture.collar.retained,rest.collar.retained)
assert.deepEqual(originalMaterial,materialBefore)
assert.equal(aperture.receipt,null)
assert.equal(aperture.actualAcquisitionDelta,0)

const specimens=[
  ["independently moved left hip", value=>{value.body.hips.left[0]+=.1}, /independent left hip/],
  ["moved originating purchase", value=>{value.body.sacral=[0,0,0]}, /originating purchase moved/],
  ["detached Collar", value=>{value.collar.origin=[3.1,1.1,-3.175]}, /detached Collar/],
  ["unappointed extra rotation", value=>{value.illumination.direction=yaw(value.illumination.direction,45)}, /additional unappointed angular/],
  ["floating Voicing Boxing origin", value=>{value.reach.voice.origin=[0,0,0]}, /floating input/],
  ["disconnected perpendicular planes", value=>{value.reach.perpendicular.signedDot=1}, /perpendicular/],
  ["Machine-supplied material", value=>{value.reach.material.source="unrelated"}, /authored material replaced/],
  ["Camera substituted for Eye", value=>{value.body.regarding.origin=value.tableCamera.eye}, /embodied Regarding/],
]
for (const [name,alter,reason] of specimens) {
  const specimen=structuredClone(rest)
  alter(specimen)
  assert.throws(()=>assertBody(specimen),reason,name)
  console.log("Expected Seventh embodied refusal · "+name)
}
console.log("Seventh signed embodiment · source-bound conjoint hips, independent Head and illumination, aperture inheritance, Collar incidence and HERE reach passed.")
