import assert from "node:assert/strict"
import {createHash} from "node:crypto"
import {readFile,writeFile} from "node:fs/promises"
import {prepare,sources} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/model.mjs"
import {originate} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/embodied-geometry.mjs"
import {furnishTheatre} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/theatre.mjs"
import {embodied,collarTransfer} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/impression.mjs"
import {verifySource} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/registration.mjs"
import {
  bodyPlacement,composePretend,foldedNinth,pretendRevision,registeredCamera,returnNinth,verifyComposition,verifyConsumer,verifyPlacement,
} from "./pretend-registration.mjs"

const nativeBytes=await readFile(new URL("native-inscription.json",import.meta.url))
assert.equal(createHash("sha256").update(nativeBytes).digest("hex"),
  "5f0f3f19de90b0e978525786f4e3d38397175811924080ffa353324e4e2949df")
const root=new URL("../../../",import.meta.url)
const data=Object.fromEntries(await Promise.all(Object.entries(sources).map(async ([key,path])=>{
  const bytes=await readFile(new URL(path,root))
  await verifySource(key,bytes)
  return [key,JSON.parse(bytes)]
})))
const g=prepare(data,{minLevel:-2})
const origin=originate(g), theatre=furnishTheatre(g,origin)
const model=composePretend(g,origin,theatre,axis=>collarTransfer(g,embodied(g),axis,true).transfer)
const table=bodyPlacement(model,g,"table")
const section=bodyPlacement(model,g,"segmentationing")
const expectNear=(a,b)=>assert.ok(Math.abs(a-b)<1e-8,a+" ≠ "+b)
const edit=(object,change)=>{const copy=structuredClone(object);change(copy);return copy}

assert.equal(model.rest.locality,"SIXTH")
assert.equal(model.place.atRest,model.rest.id)
assert.equal(model.rest.sections[0],g.operating.route.ribbon[19])
assert.equal(model.variance.source,model.rest.source)
expectNear(model.variance.developed,model.rest.developed)
assert.notEqual(model.variance.projected,model.rest.projected)
assert.deepEqual(model.snail.eye,[3,2.4,-1])
expectNear(model.snail.angle,45)
expectNear(model.snail.nativeAngle,Math.atan2(2.4,5.5)*180/Math.PI)
assert.deepEqual(model.snail.sectionReference,[3,0,-3.4])
assert.deepEqual(model.snail.nativeRear,[3,0,-6.5])
assert.deepEqual(model.table.eye,[6,6,-2])
assert.deepEqual(table.body.origin,[6,4,-2])
assert.deepEqual(section.body.origin,[3,1.63,-2.62])
assert.equal(table.body.invariantCamera,section.body.invariantCamera)
assert.deepEqual(registeredCamera(model,"snail").eye,model.seam.eye)
assert.deepEqual(registeredCamera(model,"table").eye,model.table.eye)
assert.notDeepEqual(foldedNinth(model,90),model.fold.vertices)
for(const [i,point] of returnNinth(model,90).entries()) for(const [j,n] of point.entries()) expectNear(n,model.fold.vertices[i][j])
assert.deepEqual(model.nozzle.origin,[6,3,-2])
assert.notDeepEqual(model.nozzle.origin,model.nozzle.pin.from)
expectNear(model.nozzle.bridgeGap,2.2597566240637503)
expectNear(section.material.refusal.margin,-.15)
assert.equal(section.material.receipt,null)

for(const [change,refusal] of [
  [copy=>{copy.rest.locality="SEVENTH"},/CI-001\/127.*SIXTH locality/],
  [copy=>{copy.rest.points=copy.variance.points},/CI-001\/127.*AT REST/],
  [copy=>{copy.variance.source="other"},/CI-129.*same identity/],
  [copy=>{copy.variance.motion="unaccounted"},/CI-129.*signed purchase/],
  [copy=>{copy.snail.eye[1]+=.5},/CI-031\/130.*SEAM midpoint/],
  [copy=>{copy.snail.ordering.reverse()},/CI-031\/130.*ordered/],
  [copy=>{copy.snail.sectionReference=copy.snail.nativeRear},/CI-131.*signed 45/],
  [copy=>{copy.nozzle.origin=copy.nozzle.pin.from},/CI-034\/134.*Table-center/],
  [copy=>{copy.records.find(r=>r.id==="cage-bore").paths[0][1][0]+=.4},/CI-135\/136.*Cage/],
  [copy=>{copy.records.find(r=>r.id==="issuing-cursor").paths[0].reverse()},/CI-135\/136.*cursor/],
  [copy=>{copy.fold.motion="other"},/CI-042\/045.*Fold DOWN/],
]) assert.throws(()=>verifyComposition(edit(model,change)),refusal)
for(const [change,refusal] of [
  [copy=>{copy.body.origin=table.body.origin},/CI-130\/132.*JANUSITE section/],
  [copy=>{copy.body.invariantCamera="transient"},/CI-130\/132.*Table Camera/],
  [copy=>{copy.material.incoming.purchase=[0,0,0]},/CI-133\/134.*INTO/],
  [copy=>{copy.material.outgoing.from=[0,0,0]},/CI-133\/134.*FROM COB/],
  [copy=>{copy.material.held.id="duplicate"},/CI-133\/134.*same String/],
]) assert.throws(()=>verifyPlacement(model,edit(section,change)),refusal)
assert.throws(()=>verifyConsumer(model,section,{...registeredCamera(model,"snail"),eye:[3,3,-1]},"snail","renderer"),
  /CI-130.*substituted/)

const decisions={
  "seventh-variance":["Apply the source Cup–Collar trial to the retained /000–/006 span about /000", "Keeps anchored source, signed section measure and an exact inverse while showing variance", "Measure actual material law and loaded Collar rotation"],
  "flooring-zero":["Use native Gallery Floor origin as provisional named locality", "One retained signed floor and a measurable offset FROM the Groundward foot", "Appoint or recover the issuing point and mounted Groundward relation"],
  "bar":["Use lower native +X comparison and preserve raised alternative", "Lower trial has the measured Seat-back extent and its ground projection supplies the 45° section", "Recover the signed bar-to-hinge linkage and loaded support"],
  "nine:fold":["Use the FOUR SEAM as fixed through-purchase for the 0–90° NINE plane trial", "Makes the same-edge signed inverse available without moving the fixed Seat, NEXT or Camera", "Measure mounted stock, clearance and true fold interval"],
  "apron":["Attach a receiving four-extent panel at the same SEAM using retained NEXT in-plane direction", "Keeps distinct HERE and NEXT, their perpendicular relation and actual finite common edge", "Recover signed attachment from the previous detached Apron witness"],
  "snail-house:ceiling-camera":["Retain projected native SEAM midpoint; move reference into the bar-foot section by +3.1 Z", "45° rise in the adapted chart with bounded continuity to the actually registered FOUR SEAM", "Confirm actual rear-reference transform, optical orientation and bodily offset"],
  "issuing-cursor":["Use historical near XT lead point and the signed FOUR extent", "Keeps geometrical WHERE separate from the caret and Table-center origin", "Verify the occupied transfer to Table and the first Cage section"],
  "wedging":["Use the exact Door ONE first point, incoming approach and Door edge", "Retains registered ROOMING/WEDGING source selection without new occupancy", "Measure the finite supported wall and clearance over the COB"],
}
const inventory=model.records.map(({id,name,mode,anchor,basis,purchase,depends,source,fitment})=>{
  const record={id,name,disposition:mode,anchor,basis,purchase,depends,source,fitment,revision:pretendRevision,
    chart:"World; detached sources remain separately named",verification:"verify-pretend.mjs plus complete Inspectioning"};
  if (mode==="provisional") {
    const [choice,reason,correction]=decisions[id] ??
      ["Use the native ordered inscription sample through the unit-metric Cage receiver frame",
       "Preserve the exact letter path, its two sectional edges and ORDINAL correspondence",
       "Measure separate mounted Cage transfer, finite stock and physically admissible N-to-M twist"]
    Object.assign(record,{date:"2026-12-01",choice,reason,correction,particularization:"only expressly approved scoped reversible PRETEND; preserve invariant authority"})
  }
  return record
})
inventory.push(...[
  ["complete-cob","Shared articulated Globular and Square COB","derived",table.body.origin,["complete-janusite","AI:table-camera"],"Table UP ONE and source-body points. Particular placement uses the section center, never authored endpoint plus Y."],
  ["complete-janusite","Particular JANUSITE Segmentationing","authoritative",section.through.center,["ribbon-course"],"Native /000 signed section. Comparisons hold no actual receipt."],
  ["complete-pointing","Pointing-able Thing","derived",section.pointing.from,["complete-cob","complete-janusite"],"Body-relative direction and current registered sample."],
  ["complete-incoming","String INTO COB","provisional",table.material.incoming.from,["table:issuing-nozzle","complete-cob"],"Body-relative custody, provisional center-to-body connector. Joint needs loaded section evidence."],
  ["complete-held","String WITHIN COB","derived",table.body.origin,["complete-cob"],"One exact identity/revision/Head/Tail and separate held Time."],
  ["complete-outgoing","String FROM COB INTO JANUSITE","provisional",table.material.outgoing.from,["complete-cob","complete-janusite","ribbon-course"],"Native developing course with provisional body-to-section join. Pan refused."],
  ["complete-active-extent","Exact Head and Tail","derived",table.material.activeExtent[0],["complete-held"],"Active authorized authored coordinates when available, otherwise pinned material specimen."],
].map(([id,name,disposition,anchor,depends,fitment])=>({id,name,disposition,anchor,depends,fitment,
  chart:"World · second corrective PRETEND section",source:"bodyPlacement and native Motor/Operating witnesses",
  basis:section.through.frame,purchase:table.body.origin, revision:pretendRevision,
  verification:"verify-pretend.mjs and actual consumer browser gate",
  ...(disposition==="provisional" ? {date:"2026-12-01",choice:"finite comparison connector",reason:"show causal Body correspondence against actual native course",
    correction:"measure signed physical section at both identified purchases before fitted claim",particularization:"comparison only; no new authored revision or receipt"} : {})
})))
const absent=[
  {id:"installed-ceiling-optics",why:"The native rear edge and SEAM center rise at 23.574706°, so a 45° installed common chart needs measured offset or approved datum",needed:"identified corresponding rear and SEAM points and an independent calibration axis"},
  {id:"ordinarily-qualified-physical-theatre-entry",why:"Stage Apron is a reversible section comparison with uncleared light and material stock",needed:"signed hinged fixed and moving supports, receiver and demonstrated stock clearance"},
  {id:"fitted-table-to-tube",why:"Native bridge gap 2.259756624 and Pan interval refusal −0.15 still prevent fitted through passage",needed:"an actual joined receiving alignment and independently clear swept stock"},
  {id:"manufactured-cob-janusite-receiving-join",why:"Body-to-String and native section connectors prove custody and comparison geometry. Computation has no measured load or physical receiving path.",needed:"two finite signed body interfaces and actual occupied material profile"},
  {id:"constitutive-seventh-law",why:"The bounded Cup–Collar trial preserves developed length. Actual constitutive deformation after load has not been measured.",needed:"signed fitted purchase geometry, load response, and exact reciprocal material correspondence"},
  {id:"exact-installed-flooring-zero",why:"Native floor frame and eccentric foot retain distinct coordinates and no measured issuing correspondence",needed:"the appointed FLOORING ZERO anchor and signed support tying it to the SIXTH rim"},
  {id:"first-character-physical-transfer",why:"Near issuing cursor and invariant Table center use separate supported source charts",needed:"common signed adapter and finite receiving throat from origin through body and the Cage"},
]
const inventoryFile=new URL("./complete-inventory.json",import.meta.url)
const inventoryBytes=JSON.stringify({revision:pretendRevision, checkpoint:"d56e75a2ca4cc4c9f365345055cd023e2435a9d5",
  records:inventory,absent:{disposition:"precisely unregistered fitted or constitutive office",records:absent}},null,2)+"\n"
if (process.argv.includes("--write-inventory")) await writeFile(inventoryFile,inventoryBytes)
else assert.equal(await readFile(inventoryFile,"utf8"),inventoryBytes,"structured inventory diverges from exact registered pose")
console.log(inventory.length+" registered PRETEND Things, "+absent.length+" precise unregistered fitments, 17 independent numerical refusals.")
