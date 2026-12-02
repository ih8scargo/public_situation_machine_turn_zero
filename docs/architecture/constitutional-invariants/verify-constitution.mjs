import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"
import {prepare,sources} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/model.mjs"
import {
  originate,pinnedLine,returnOrigin,transformOrigin,validateOrigin,validatePin,workingTable,
} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/embodied-geometry.mjs"
import {furnishTheatre} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/theatre.mjs"
import {verifySource} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/registration.mjs"
import {
  expectation,originChart,requireOriginUse,revision,verifyCameraUse,verifyCeiling,verifyCircle,
} from "./origin-registration.mjs"

const root=new URL("../../../",import.meta.url)
const data=Object.fromEntries(await Promise.all(Object.entries(sources).map(async ([key,path])=>{
  const bytes=await readFile(new URL(path,root))
  await verifySource(key,bytes)
  return [key,JSON.parse(bytes)]
})))
const geometry=prepare(data,{minLevel:-2})
const origin=originate(geometry)
const theatre=furnishTheatre(geometry,origin)
assert.equal(theatre.corners,origin.here.corners)
assert.equal(theatre.next,origin.next.corners)
assert.equal(expectation.circle.diameter,8)
const measured = (paths, center) => paths.flat().map(point =>
  Math.hypot(...point.map((coordinate,index)=>coordinate-center[index])))
assert.ok(measured(origin.standing.paths,origin.standing.center).every(value=>Math.abs(value-4)<1e-9))
assert.ok(measured(origin.standing.native.paths,origin.standing.native.center).every(value=>Math.abs(value-1.5)<1e-9))
assert.equal(origin.standing.mount,null)
assert.throws(()=>verifyCircle({...origin.standing,paths:origin.standing.native.paths},"ordinary renderer"),
  /CI-001.*THIS ONE STANDINGING LANDINGING FROM HERE.*diameter 8 \/ radius 4.*historical.*radius 1.5.*axle foot/)
const mounting={basis:[[0,0,-1],[0,1,0],[1,0,0]],translation:[1,2,3]}
const transformed=transformOrigin(geometry,origin,mounting)
assert.equal(returnOrigin(geometry,transformed,mounting,origin),origin)
assert.deepEqual(transformed.medium.origin,transformed.sacral)
assert.deepEqual(transformed.seam.native,origin.seam.native)
assert.deepEqual(transformed.standing.native,origin.standing.native)
const change=(record,modify)=>{const copy=structuredClone(record);modify(copy);return copy}
assert.throws(()=>validateOrigin(geometry,change(origin,record=>record.next.center[0]++)),/displaced center/)
assert.throws(()=>validateOrigin(geometry,change(origin,record=>record.here.basis.reverse())),/incompatible ordered basis/)
assert.throws(()=>validateOrigin(geometry,change(origin,record=>record.here.corners=record.sourceCorners.here)),/ordered FOUR/)
assert.throws(()=>validateOrigin(geometry,change(transformed,record=>record.medium.origin=origin.medium.origin),mounting),
  /required dependent seating measure/)
assert.throws(()=>validateOrigin(geometry,change(transformed,record=>delete record.floor),mounting), /required dependent/)
assert.throws(()=>validateOrigin(geometry,change(transformed,record=>record.chart="detached"),mounting),/incompatible chart/)
assert.throws(()=>requireOriginUse({...theatre.originUse,receiverChart:"detached"},theatre.originUse,"ordinary picker"),/incompatible chart/)
assert.throws(()=>validatePin(origin,{...pinnedLine(origin),from:origin.next.center}),/detached Line PINNING/)
assert.equal(origin.references.bodily.reflection.from,"collar")
assert.equal(origin.references.bodily.reflection.toward,"cup")
assert.equal(origin.references.bodily.reflection.installedCoupling,null)
const ceiling=origin.references.ceiling
verifyCeiling(ceiling,"ordinary Camera cradle")
assert.throws(()=>verifyCeiling({...ceiling,eye:[0,8,0]},"ordinary Camera cradle"),/CI-031.*arbitrary Camera/)
assert.throws(()=>verifyCeiling({...ceiling,orderedReferences:[[0,8],[8,0]]},"ordinary Camera cradle"),/CI-031.*ordered/)
const table=workingTable(geometry,theatre.gallery[0])
assert.deepEqual(table.nativeCamera,[6,6,-2])
const use={id:table.cameraOffice,nativeEye:table.nativeCamera,adapter:table.cameraAdapter,
  revision,chart:originChart,cameraRole:"native-table"}
verifyCameraUse({eye:table.camera},use,"ordinary renderer")
assert.throws(()=>verifyCameraUse({eye:table.camera.map((n,i)=>i===1?n+.5:n)},use,"ordinary renderer"), /CI-034.*relocated/)
assert.throws(()=>verifyCameraUse({eye:table.camera},{...use,id:"unrelated"},"ordinary renderer"),/CI-034.*replaced/)
console.log("CI numerics passed · actual Theatre adapter, seven origin/line refusals, constitutional and historical circle dimensions, fixed Camera offices and reciprocal originating boundary.")
