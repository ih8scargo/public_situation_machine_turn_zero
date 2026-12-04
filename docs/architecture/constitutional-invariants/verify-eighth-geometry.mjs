import assert from "node:assert/strict"
import {createHash} from "node:crypto"
import {readFile} from "node:fs/promises"
import {prepare,sources} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/model.mjs"
import {originate} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/embodied-geometry.mjs"
import {furnishTheatre} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/theatre.mjs"
import {verifySource} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/registration.mjs"
import {eighthGeometry,eighthParticular} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/eighth-geometry.mjs"

const root=new URL("../../../",import.meta.url)
const expect=JSON.parse(await readFile(new URL("./eighth-geometry-expectations.json",import.meta.url)))
const original=new Map(await Promise.all(Object.entries(expect.sourceSHA256).map(async([path,sha])=>{
  const bytes=await readFile(new URL(path,root))
  assert.equal(createHash("sha256").update(bytes).digest("hex"),sha,path)
  return [path,JSON.parse(bytes)]
})))
const read=async ([key,path])=>{
  if (original.has(path)) return [key,original.get(path)]
  const bytes=await readFile(new URL(path,root))
  await verifySource(key,bytes)
  return [key,JSON.parse(bytes)]
}
const data=Object.fromEntries(await Promise.all(Object.entries(sources).map(read)))
const geometry=prepare(data,{minLevel:-2})
const origin=originate(geometry)
const registered=eighthGeometry(geometry,origin,furnishTheatre(geometry,origin))
const chair=data.composition.things.find(thing=>thing.id===expect.sourceThing.id)
const appointed=expect.frameAuthority
const n=(got,want,name)=>assert.ok(Number.isFinite(got)&&Math.abs(got-want)<1e-9,name+" · "+got+" ≠ "+want)
const point=(got,want,name)=>{
  assert.equal(got?.length,want.length,name)
  want.forEach((value,i)=>n(got[i],value,name))
}
const subtract=(a,b)=>a.map((v,i)=>v-b[i])
const add=(a,b)=>a.map((v,i)=>v+b[i])
const dot=(a,b)=>a.reduce((sum,v,i)=>sum+v*b[i],0)
const norm=vector=>Math.hypot(...vector)
const by=(point,k)=>point.map(value=>value*k)

function geometryAssertions(value) {
  const {frames,floors,origins,commonOnward,body,thing,bellows,ancestry,seamAddress}=value
  for(const frame of ["outer","inner"]) {
    const actual=frames[frame], expected=appointed[frame]
    assert.equal(actual.id,expected.id,"independent reference identity")
    point(actual.center,expected.center,"source reference center")
    n(actual.width,expected.width,"source reference width")
    for(let index=0;index<4;index++) n(norm(subtract(actual.corners[(index+1)%4],actual.corners[index])),expected.width,"source square edge")
    point(actual.sharedOrigin,appointed.commonTable,"Table ancestry")
    assert.equal(actual.corners.length,4)
  }
  assert.ok(Math.abs(dot(frames.outer.basis[2],frames.inner.basis[2]))<1,"centered comparison is not an asserted coplanar mount")
  point(origins.common.center,appointed.commonTable,"common native Table datum")
  point(origins.tableCamera,appointed.tableCamera,"fixed Table Camera")
  point(origins.seam.center,appointed.inner.center,"exact working SEAM")
  assert.deepEqual(origins.tableRingDiameters,appointed.tableRings,"constitutional divisions")
  for(const [i,ring] of origins.tableRings.entries()) for(const p of ring) {
    n(Math.hypot(p[0]-appointed.commonTable[0],p[2]-appointed.commonTable[2]),appointed.tableRings[i]/2,"native Table ring radius")
    n(p[1],3.02,"Table skin")
  }
  point(floors.here.center,appointed.HEREFloor,"retained HERE Floor")
  point(floors.here.tableAddress,appointed.HEREFloorTableAddress,"signed HERE Floor FROM Table")
  point(floors.little.center,appointed.littleFloor,"retained little Floor")
  point(floors.little.tableAddress,appointed.littleFloorTableAddress,"signed little Floor FROM Table")
  assert.deepEqual(floors.little.path,data.joints.exchange.floor.points)
  n(dot(floors.here.basis[2],floors.little.basis[2]),-1,"opposed parallel Floor normals")
  for(const floor of [floors.here,floors.little])
    n(dot(floor.basis[2],frames.inner.basis[2]),0,"Floor to SEAM perpendicular")
  point(commonOnward.from,expect.COMMON_ONWARD.from,"COMMON ONWARD keeps embodied Eye")
  point(commonOnward.toward,expect.COMMON_ONWARD.toward,"COMMON ONWARD Gallery Door")
  point(commonOnward.direction,expect.COMMON_ONWARD.direction,"COMMON ONWARD signed direction")
  point(body.seat,expect.body.seat,"retained Seat")
  point(body.sacral,expect.body.sacral,"retained sacral purchase")
  point(body.eyes.main,expect.body.mainProjectioning,"separate Main Projecting-er")
  point(body.eyes.pretend,expect.body.pretendProjectioning,"separate Pretend Projectioning-er")
  point(body.eyes.snail,appointed.inner.center,"separate Snail House Eye")
  assert.equal(origins.pan.station,expect.heldNative.panStation)
  n(origins.pan.margin,expect.heldNative.panMargin,"Pan refusal")
  assert.equal(origins.pan.solid,"cb:seat")
  assert.equal(origins.littleFooting.station,expect.heldNative.firstFootingStation)
  assert.deepEqual(thing.paths,chair.paths,"unchanged asymmetric World form")
  assert.equal(thing.paths[0].length,expect.sourceThing.pointCount)
  assert.deepEqual(thing.orientation,[[1,0,0],[0,1,0],[0,0,1]],"retained source orientation")
  assert.equal(thing.source,expect.sourceThing.source)
  assert.equal(thing.revision,expect.sourceThing.revision)
  point(thing.anchor,expect.sourceThing.anchor,"original source locality")
  point(thing.center,expect.sourceThing.center,"unaltered source selection center")
  point(thing.support.datum,expect.sourceThing.GroundwardDatum,"Groundward locality")
  point(thing.support.local,expect.sourceThing.GroundwardAddress,"signed Groundward readback")
  assert.deepEqual(bellows.map(section=>section.angle),expect.slices.bellowsAngles)
  assert.deepEqual(value.bellowsCamera.sectionAngles,expect.slices.bellowsAngles)
  point(value.bellowsCamera.aperture,expect.COMMON_ONWARD.toward,"Bellows inherited aperture register")
  assert.equal(value.bellowsCamera.eye,null,"no installed Bellows Camera Eye recovered")
  assert.equal(value.bellowsCamera.mount,null,"no installed Bellows Camera mount recovered")
  bellows.forEach((section,i)=>{
    const angle=expect.slices.bellowsAngles[i]*Math.PI/180
    const radius=expect.slices.bellowsRadius
    point(section.center,add(expect.COMMON_ONWARD.toward,[radius*(1-Math.cos(angle)),0,radius*Math.sin(angle)]),"derived native Bellows center")
    n(norm(subtract(section.vertices[1],section.vertices[0])),expect.slices.bellowsWidth,"finite Bellows source")
  })
  assert.deepEqual(ancestry.letterAllocation,expect.slices.letterAllocation)
  assert.deepEqual(ancestry.return.letters.map(letter=>[letter.index,letter.letter]),expect.slices.returnLetters)
  assert.equal(ancestry.return.twist.angle,expect.slices.preciseOpticalTwist,"physical optical twist remains unresolved")
  assert.equal(ancestry.return.twist.purchase,18)
  assert.equal(seamAddress.index,expect.slices.SEAM.segmentIndex)
  n(seamAddress.chartZ,expect.slices.SEAM.z,"native monitor midplane")
  point(seamAddress.point,expect.slices.SEAM.point,"recovered native crossing address")
  for(const measure of ["prefix","remaining","total"])
    n(seamAddress[measure],expect.slices.SEAM[measure],"native seam "+measure)
  n(seamAddress.prefix+seamAddress.remaining,seamAddress.total,"one complete source curve")
}

function comparisonAssertions(value,held,variation,address=[0,0]) {
  const {frames,original,moved,region,reach,ray,light,slices,thing,wedging,reciprocal}=value
  const actualMoved=held==="outer" ? "inner" : "outer"
  assert.equal(value.held,held,"retained frame election")
  assert.equal(moved,actualMoved,"only the other frame is particularized")
  assert.deepEqual(frames[held],registered.frames[held],"held frame must stay exact")
  assert.deepEqual(original,registered.frames,"exact AT REST references")
  point(frames[moved].center,add(appointed[moved].center,[0,0,variation]),"signed particular reference")
  n(frames[moved].width,appointed[moved].width,"no unexplained scale change")
  assert.deepEqual(frames[moved].basis,original[moved].basis,"retained ordered basis")
  assert.deepEqual(wedging.nested,appointed.centered,"signed centered ONE extent intervals")
  n(wedging.span,appointed.neutralSignedSpan+(held==="outer" ? variation : -variation),"signed separation")
  for(const [index,section] of wedging.sections.entries()) {
    n(section.fraction,index/3,"ordered interpolation")
    for(const [corner,pointAt] of section.corners.entries())
      point(pointAt,add(frames.outer.corners[corner],by(subtract(frames.inner.corners[corner],frames.outer.corners[corner]),index/3)),
        "same indexed carried corner")
  }
  assert.deepEqual(thing.paths,chair.paths,"Groundward material must stay unchanged")
  assert.deepEqual(thing.support,registered.thing.support,"Groundward address retained")
  assert.deepEqual(region.address,address,"exact Human-selected region")
  point(region.world,add(expect.sourceThing.center,[address[0]*.285,address[1]*.21,0]),"source region independent from pointing view")
  assert.equal(region.source,expect.sourceThing.source,"selected material identity")
  assert.equal(reach.target,region.id,"same appointed reach target")
  assert.equal(ray.target,region.id,"same appointed ray target")
  point(reach.from,expect.body.pointingPurchase,"retained Pointing purchase")
  point(ray.from,expect.body.eye,"embodied Eye, not a Camera")
  point(reach.toward,region.world,"reach and region alignment")
  point(ray.toward,region.world,"ray and region alignment")
  point(reach.offset,expect.body.pointingRayOffset,"noninvented signed optical offset")
  n(norm(subtract(reach.finiteToward,reach.from)),expect.body.finiteReach,"registered finite reach")
  n(dot(reach.direction,ray.direction)<1 ? 1 : 0,1,"differentiated reach and ray")
  assert.deepEqual(light,registered.light,"separate retained ray of light")
  assert.equal(slices.length,expect.slices.sliceEdgeIntervals.length)
  for(const [i,slice] of slices.entries()) {
    assert.equal(slice.source,expect.sourceThing.source,"slice source address")
    assert.equal(slice.revision,expect.sourceThing.revision,"slice source revision")
    const piece=slice.pieces[0]
    const [start,end]=expect.slices.sliceEdgeIntervals[i]
    assert.deepEqual([piece.start,piece.end],[start,end],"slice boundary")
    assert.deepEqual(piece.world,chair.paths[0].slice(start,end+1),"actual slice geometry")
    assert.deepEqual(slice.world,[piece.world],"presented slice is the addressed source")
    piece.world.forEach((source,j)=>point(piece.recovered[j],source,"exact slice inverse"))
    if (i) assert.deepEqual(slices[i-1].path.at(-1),slice.path[0],"same boundary on adjoining samples")
  }
  assert.deepEqual(reciprocal.path,chair.paths,"reciprocal resolved material without reflection")
  assert.deepEqual(reciprocal.signedOrder,slices.map(slice=>slice.id).reverse(),"reciprocal directed address order")
  assert.equal(reciprocal.sourceRotation,expect.heldNative.extraMaterialRotation,"unappointed extra turn")
  assert.equal(value.actualAcquisitionDelta,expect.heldNative.acquisitionDelta)
  assert.equal(value.receipt,expect.heldNative.receipt)
}

geometryAssertions(registered)
const compare=(held,variation,selection)=>eighthParticular(registered,{held,variation,selection})
for(const held of ["outer","inner"]) for(const variation of [-1,0,1])
  comparisonAssertions(compare(held,variation,[.4,-.3]),held,variation,[.4,-.3])
const returned=compare("inner",0)
assert.deepEqual(returned.frames,registered.frames,"exact Return of both FRAMEs")
assert.deepEqual(compare("outer",0).frames,registered.frames,"either election returns exactly")
for(const options of [{held:"both"},{variation:2},{selection:[1.01,0]},{selection:[0,NaN]}]) {
  assert.throws(()=>eighthParticular(registered,options),/unregistered frame/)
}

const tested=compare("outer",1)
const specimens=[
  ["moved held reference",copy=>copy.frames.outer.center[0]+=.2,/held frame/],
  ["substituted reference center",copy=>copy.frames.inner.center[2]+=.2,/signed particular reference/],
  ["unexplained scale",copy=>copy.frames.inner.width=3,/scale change/],
  ["simultaneous frame displacement",copy=>{copy.frames.inner.center[2]+=.2;copy.frames.outer.center[2]-=.2},/held frame/],
  ["dragged source",copy=>copy.thing.paths[0][1][2]+=.2,/Groundward material/],
  ["different selected reach",copy=>copy.reach.toward=[0,0,0],/reach and region/],
  ["substituted Camera",copy=>copy.ray.from=appointed.tableCamera,/embodied Eye/],
  ["unrelated projection",copy=>copy.slices[0].source="separate-illustration",/slice source/],
  ["lost slice boundary",copy=>copy.slices[1].pieces[0].start=0,/slice boundary/],
  ["unappointed material rotation",copy=>copy.reciprocal.sourceRotation=180,/extra turn/],
]
for(const [name,altered,refusal] of specimens) {
  const copy=structuredClone(tested)
  altered(copy)
  assert.throws(()=>comparisonAssertions(copy,"outer",1),refusal,name)
  console.log("Expected Eighth geometry refusal · "+name)
}
console.log("Eighth signed comparisons · exact TWO and FOUR, either held, independent Groundward, shared source region, Bellows slices and directed return passed.")
