import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {readFileSync, writeFileSync} from "node:fs"

const prior = "20ac3882a56f51274ea9259bd360e5cdac40c013"
const gallery = "6cd808784d50df7940621e59e2bdb1e48b063f5f"
const junction = "6013332ed5144dd78393527532f4a4f411764567"
const bill = "621953e4adc7a9d8f26f24c6fc0bf655521ef706"
const five = "689d131317b598d255daec239464ac915d81090b"
const hall = "docs/engineering/hardening-appliance-hallway"
const atlas = "docs/architecture/inspectioning/one-working-machine"
const sources = {
  optics:[prior,hall+"/earline-head-cr176/evidence.json"],
  gallery:[gallery,hall+"/earline-head-cr175/evidence.json"],
  junction:[junction,hall+"/gobbs-groundward-standing/cr176-junction/evidence.json"],
  firstFiled:[junction,hall+"/gobbs-groundward-standing/cr174-yt-evidence.json"],
  station:[bill,atlas+"/round-one/cr171.json"],
  five:[five,atlas+"/round-one/cr176-five-readback.json"],
  stock:[junction,"docs/architecture/inspectioning/machine-atlas/source-world.json"],
  motor:[junction,"priv/grounding/eighteenth/configurationings.json"],
  relations:[junction,"priv/grounding/twentieth/lawful-relationings.json"],
}
const read = ([revision,path]) => JSON.parse(execFileSync("git",["show",revision+":"+path],{encoding:"utf8"}))
const near = (a,b) => assert.ok(Math.abs(a-b)<1e-9,`${a} != ${b}`)
const across = ([x,y,z]) => [x+3,z+5.02,.4-y]
const inverse = ([x,y,z]) => [x-3,.4-z,y-5.02]
const delta = (a,b) => b.map((x,i)=>x-a[i])

// Reversible display construction in chart A. Depth is preserved separately from UV.
function surfacing(origin, mode, u, v, h) {
  const [x,y,z] = origin
  return mode === "up" ? [x+u,y+v,z+4-h] : [x+u,y+h,z+v]
}
function recover(origin, mode, [X,Y,Z]) {
  const [x,y,z] = origin
  return mode === "up" ? [X-x,Y-y,z+4-Z] : [X-x,Z-z,Y-y]
}
const origin=[0,3.02,-5]
for (const mode of ["flat","up"]) {
  for (const [u,v] of [[0,0],[6,4],[1.25,2.75]]) {
    for (const h of [0,.25,.5]) {
      recover(origin,mode,surfacing(origin,mode,u,v,h)).forEach((x,i)=>near(x,[u,v,h][i]))
    }
  }
}
assert.deepEqual(surfacing(origin,"flat",6,4,0),[6,3.02,-1])
assert.deepEqual(surfacing(origin,"up",6,4,0),[6,7.02,-1])

const optical=read(sources.optics)
const frozen=read(sources.gallery)
const verified=read(sources.junction)
const filed=read(sources.firstFiled).chain.steps[0]
const station=read(sources.station).station
const readback=read(sources.five)
const stock=read(sources.stock)
const filing=read(sources.motor)
const relations=read(sources.relations)
const door7=frozen.gallery.find(row=>row.address==="ROOMING/07")
const sight=optical.slices.find(slice=>slice.angle===36)
near(sight.openingT,.797912844)
near(sight.sectionT,1)
assert.equal(sight.blocked,true)
assert.equal(verified.fullStandingEqual,true)
assert.deepEqual(verified.before,verified.after)
assert.equal(verified.sourceComparisons.currentMaterial,null)
assert.equal(verified.sourceComparisons.registeredHelicalGaugeBinding,null)
near(verified.prepared.reservation.developed,3.592112571238583)
assert.equal(filed.receipt.turn,1)
assert.equal(filed.account.issued,1)
assert.deepEqual(verified.prepared.address,filed.receipt.savedRooming.address)
assert.equal(verified.prepared.pocket,filed.receipt.savedRooming.receiver)
assert.equal(verified.prepared.head.draftRevision,filed.head.authoredRevision)
const nativeFrom=verified.readOnlyApproach.locative.successor.through
across(nativeFrom.from).forEach((x,i)=>near(x,nativeFrom.fromB[i]))
across(nativeFrom.toward).forEach((x,i)=>near(x,nativeFrom.towardB[i]))
const fivePoint=readback.five
assert.ok(fivePoint.candidatePlaneCoordinates.every(value=>value>1))
assert.ok(fivePoint.candidatePlaneSignedDistance>0)
assert.equal(fivePoint.measuredReceiverPoints,null)
const offsets=frozen.lattice.offsets_A
const start=offsets[0].before
const next=offsets.find(row=>row.station===8).after
near(start[0],next[0]); near(start[2],next[2]); near(next[1]-start[1],1)

const nodes=station.course.map((point,index)=>{
  const A=point,B=station.full_vii_B.path[index]
  across(A).forEach((x,i)=>near(x,B[i]))
  inverse(B).forEach((x,i)=>near(x,A[i]))
  return {id:`cb:EIGHT-region-7/${24+index}`,index:24+index,A,B}
})
const segments=nodes.slice(0,-1).map((a,i)=>{
  const b=nodes[i+1], d=delta(a.A,b.A), length=Math.hypot(...d)
  near(length,station.intervals[i].length)
  const reverse=delta(b.A,a.A)
  reverse.forEach((x,j)=>near(x,-d[j]))
  return {from:a.id,toward:b.id,A:d,B:delta(a.B,b.B),length}
})
assert.deepEqual(nodes.map(n=>n.index).reverse(),[27,26,25,24])
assert.ok(station.blocked24.nativeStation24.margin<0)
const catalog=new Map(filing.configuration.map(card=>[card.id,card]))
const proof=new Map(relations.cards.map(card=>[card.id,card]))
assert.equal(catalog.size,20)
const cards=filing.configuration.map(card=>{
  const signed=proof.get(card.id)
  assert.ok(signed)
  assert.deepEqual(signed.source,card.source)
  assert.equal(signed.reciprocal,card.returnTo)
  assert.equal(catalog.get(card.returnTo).returnTo,card.id)
  assert.equal(catalog.get(card.returnTo).ordinal,card.ordinal)
  const chart=card.course==="here"?"A":"B"
  const previous=card.ordinal===0?null:filing.configuration.find(c=>c.course===card.course&&c.ordinal===card.ordinal-1).id
  assert.equal(previous,signed.previous)
  return {id:card.id,ordinal:card.ordinal,chart,register:card.register,
    source:card.source,office:card.office,object:card.object,
    entering:card.boundary[0],succeeding:card.boundary[1],
    pathFrom:card.paths[0][0],pathToward:card.paths[0].at(-1),previous,reciprocal:card.returnTo,
    viiStationJoin:null,receiver:null}
})
const byLocality=Object.groupBy(cards,card=>card.register)
assert.equal(Object.keys(byLocality).length,10)
for (const [address,faces] of Object.entries(byLocality)) {
  assert.deepEqual(faces.map(card=>card.chart).sort(),["A","B"])
  for (const card of faces) assert.equal(catalog.get(card.id).register,address)
}
const resolveFace=(id, chart, locality)=>byLocality[locality]?.find(card=>card.id===id&&card.chart===chart)
for (const card of cards) {
  assert.equal(resolveFace(card.id,card.chart,card.register),card)
  assert.equal(resolveFace(card.id,card.chart==="A"?"B":"A",card.register),undefined)
  assert.equal(resolveFace(card.reciprocal,card.chart,card.register),undefined)
  assert.equal(resolveFace(card.id,card.chart,"cb:EIGHT-region-7/24"),undefined)
}
assert.equal(cards.some(card=>card.register==="cb:EIGHT-region-7/24"),false)

const model={
  sources,origin,extents:[6,4],billboardOrigin:[0,3.02,-1],markTable:[
    {id:"SIX/FIRST",u:1.25,v:1.25},{id:"FOUR/02",u:4.25,v:.75},
    {id:"FOUR/03",u:5.25,v:1.5},{id:"FOUR/04",u:4.75,v:2.75},
    {id:"FOUR/05",u:3.75,v:3.5},{id:"FOUR/06",u:2.5,v:3.1},
    {id:"FOUR/07",u:2.25,v:2.75},{id:"FOUR/08",u:.75,v:3.4},
  ],
  gallery:frozen.gallery.map(({address,survey_deg,regular_deg,door_A})=>({address,survey_deg,regular_deg,door_A})),
  stock:{seat:frozen.references_A.seat,tableCamera:frozen.references_A.table_eye,
    fixedPost:stock.fixed.post,monitor:stock.stock["cb:monitor"].bounds},
  optical:{address:door7.address,door:door7.door_A,angle:sight.angle,eye:sight.eye,hit:sight.monitor,
    target:sight.target,monitorT:sight.openingT,sectionT:sight.sectionT},
  coil:{from:start,to:next,addresses:[0,2,4,6,8]},
  five:{uv:fivePoint.candidatePlaneCoordinates,distance:fivePoint.candidatePlaneSignedDistance,
    measuredPoints:null,installedReceiver:null},
  junction:{build:verified.build,address:verified.prepared.address,
    road:verified.prepared.reservation.developed,turn:verified.before.turn,sequence:verified.before.sequence,
    revision:verified.before.revision,marks:verified.prepared.mark_count,receipt:verified.before.receipt,
    refusal:verified.firstRefusal,gauge:verified.nativeGaugeStation.station,arrival:verified.nativeGaugeArrival,
    locative:{fromA:nativeFrom.from,towardA:nativeFrom.toward,fromB:nativeFrom.fromB,towardB:nativeFrom.towardB},
    separateFirstFiling:{turn:filed.receipt.turn,issue:filed.account.issued,before:filed.sequenceBefore,
      after:filed.sequenceAfter,pinning:filed.receipt.pinning}},
  station:{nodes,segments,law:station.full_vii_A.law,panRefusal:station.blocked24.nativeStation24},
  cards,registers:Object.keys(byLocality),
}
const json=JSON.stringify(model,null,2)
const htmlFile=new URL("./seated-encounter.html",import.meta.url)
const dataFile=new URL("./evidence.json",import.meta.url)
const html=readFileSync(htmlFile,"utf8")
const rendered=html
  .replace(/(<script id="model" type="application\/json">)[\s\S]*?(<\/script>)/,
    (_,start,end)=>start+"\n"+json+"\n"+end)
  .replace(/(<script id="frame">)[\s\S]*?(<\/script>)/,
    (_,start,end)=>start+"\n"+surfacing+"\n"+recover+"\n"+end)
assert.ok(rendered.includes('"billboardOrigin"')&&rendered.includes("function recover"))
if(process.argv.includes("--write")){
  writeFileSync(htmlFile,rendered)
  writeFileSync(dataFile,json+"\n")
}else{
  assert.equal(html,rendered)
  assert.equal(readFileSync(dataFile,"utf8"),json+"\n")
}
console.log("SIX by FOUR inverse, VII A/B and reverse walk, twenty Motor faces, ten reciprocal registers, native refusal preserved.")
