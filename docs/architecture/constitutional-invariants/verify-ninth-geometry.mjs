import assert from "node:assert/strict"
import {createHash} from "node:crypto"
import {readFile, writeFile} from "node:fs/promises"
import {prepare, sources} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/model.mjs"
import {originate} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/embodied-geometry.mjs"
import {furnishTheatre} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/theatre.mjs"
import {verifySource} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/registration.mjs"
import {ninthGeometry} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/ninth-geometry.mjs"

const root = new URL("../../../", import.meta.url)
const expected = JSON.parse(await readFile(new URL("./ninth-geometry-expectations.json", import.meta.url)))
const eighth = JSON.parse(await readFile(new URL("./eighth-geometry-expectations.json", import.meta.url)))
const frozen = {...eighth.sourceSHA256, ...expected.additionalSourceSHA256, ...expected.authority}
const sourceBytes = new Map(await Promise.all(Object.entries(frozen).map(async ([path, sha]) => {
  const bytes = await readFile(new URL(path, root))
  assert.equal(createHash("sha256").update(bytes).digest("hex"), sha, path)
  return [path, bytes]
})))
const data = Object.fromEntries(await Promise.all(Object.entries(sources).map(async ([key, path]) => {
  const bytes = sourceBytes.get(path) ?? await readFile(new URL(path, root))
  await verifySource(key, bytes)
  return [key, JSON.parse(bytes)]
})))
const geometry = prepare(data, {minLevel: -2})
const origin = originate(geometry)
const theatre = furnishTheatre(geometry, origin)
const witness = ninthGeometry(geometry, origin, theatre)
const measurement = (actual, want, label) => assert.ok(Number.isFinite(actual) && Math.abs(actual-want)<1e-9,
  label + " · " + actual + " instead of " + want)
const point = (actual, want, label) => {
  assert.equal(actual?.length, want.length, label)
  want.forEach((number, i) => measurement(actual[i], number, label + " coordinate " + i))
}
const path = (actual, want, label) => {
  assert.equal(actual?.length, want.length, label)
  want.forEach((position, i) => point(actual[i], position, label + " address " + i))
}
const stock = id => data.composition.things.find(entry => entry.id === id)
const expectAddress = (actual, want) => {
  assert.equal(actual?.id, want.id, "Retained directed station identity")
  point(actual.point, want.point, want.id)
}
const delta = (a,b) => a.map((value,i) => value-b[i])
const dot = (a,b) => a.reduce((sum,value,i) => sum+value*b[i],0)

function dimensions({measures, platform}) {
  const {cross, crossing, table} = measures
  for (const key of ["cross", "crossing", "table"]) {
    const current = measures[key]
    const record = expected[key]
    assert.equal(current.id, record.id, key + " identity")
    measurement(current.width, record.width, key + " extent")
    point(current.center, record.center, key + " independent center")
    for (const axis of current.basis) measurement(Math.hypot(...axis),1,key+" unit axis")
  }
  measurement(dot(cross.basis[2], table.basis[2]), 0, "TWO and Table retain perpendicular normals")
  assert.deepEqual(table.basis, expected.table.basis, "Table handed basis")
  path(table.path, stock("table").paths[0], "Retained Table perimeter")
  point(table.surface, expected.table.surface, "Separate top support plane")
  assert.deepEqual(measures.centered, expected.references.centered, "Bilateral domain intervals")
  assert.deepEqual(measures.intervals, expected.references.halfIntervals, "Two distinct HALF differences")
  measurement(measures.total, expected.references.eachSide, "Each-side availability")

  assert.equal(platform.id, expected.platform.id, "Independent little platform")
  point(platform.anchor, expected.platform.anchor, "Unshifted little platform")
  point(platform.span, expected.platform.span, "Little platform footprint")
  path(platform.path, stock("table-receiver").paths[0], "Inherited platform stock")
  assert.equal(platform.crossReference.id, cross.id, "Little platform registers FROM the TWO")
  point(platform.crossReference.relativeOrigin, expected.platform.crossDisplacement, "Signed little platform address FROM TWO")
  point(platform.up.toward, expected.platform.up, "Little platform comparison retains UP ONE")
  point(platform.up.from, table.center, "UP office begins at the datum")
  point(platform.slide.axis, table.basis[0], "Sliding uses signed Table axis")
  measurement(platform.support.boreMargin, expected.platform.boreMargin, "Finite bore margin")
  measurement(platform.support.rimMargin, expected.platform.rimMargin, "Finite rim margin")
  assert.equal(platform.support.supported, true, "Known top footprint admitted")
  assert.equal(platform.support.fitted, false, "Unsupported physical fit assertion")
  assert.equal(platform.support.installedMount, null, "Keep independent mount unresolved")
}

function conduit({handoff}) {
  for (const name of ["departure","bend","approach","receiver"])
    expectAddress(handoff[name === "receiver" ? "receiving" : name], expected.handoff[name])
  point(handoff.incoming, expected.handoff.incoming, "Incoming directed tangent")
  point(handoff.outgoing, expected.handoff.outgoing, "Outgoing directed tangent")
  point(handoff.bend.axis, expected.handoff.bend.axis, "Signed articulated bend")
  measurement(handoff.bend.degrees, 90, "Addressed bend angle in degrees")
  assert.equal(handoff.bend.radius,null,"A mounted radius requires independent evidence")
  const tube = data.motor.composition.tube
  const nativeSegment = tube.course.slice(tube.course.findIndex(row => row.id === expected.handoff.receiver.id))
  assert.equal(handoff.id,tube.id,"Same native Pocketing–Tube identity")
  assert.equal(handoff.room.nativeTube,tube.id,"Inhabited ROOMING conduit")
  assert.equal(handoff.room.law,data.room.law.id,"Retained ROOMING law")
  assert.equal(handoff.room.occupiedTransform,null,"No solved occupied Room/Tube transformation")
  assert.deepEqual(handoff.ordered.map(row=>row.id),nativeSegment.map(row=>row.id).reverse(),"Retained named course in reverse")
  path(handoff.path,nativeSegment.map(row=>row.point).reverse(),"Entire signed handoff course")
  path(handoff.sameCourseForward.map(row=>row.point),nativeSegment.map(row=>row.point),"Reciprocal course without substituted stations")
  assert.deepEqual(handoff.receiving.frame,tube.receiver,"Exact signed receiving frame")
  point(handoff.receiving.direction,tube.receiver.axes[2].map(value=>-value),"Receive from Tan direction")
  point(handoff.profile,expected.handoff.profile,"Native material profile")
  measurement(handoff.developed,expected.handoff.developed,"Sampled Table-to-Tube course measure")
  point(handoff.upOneOutByOne.displacement,[0,1,1],"Inherited UP ONE THROUGHBY OUT BY ONE")

  assert.equal(handoff.fit,null,"Unsigned installed qualification remains open")
  assert.equal(handoff.acquired,false,"PRETEND is nonexecutive")
  assert.equal(handoff.receipt,null,"Comparison has no acquisition receipt")
  const {closedCubical, wrongReceiver, pan} = handoff.refusals
  assert.equal(closedCubical.solid,"AI:pp-computer")
  assert.equal(closedCubical.admitted,false,"Open annulus does not remove the closed CUBICAL")
  measurement(closedCubical.boreMargin,0.2576314872321206,"Bore-profile margin")
  measurement(closedCubical.insideDepth,0.20,"Penetration in closed CUBICAL")
  assert.equal(wrongReceiver.id,"AI:seam")
  measurement(wrongReceiver.gap,expected.handoff.wrongReceiverGap,"Gap to actual narrow receiver")
  assert.equal(wrongReceiver.admitted,false,"Wrong receiver stays refused")
  const comparison = handoff.comparativeBend
  assert.equal(comparison.radius,0.10,"Older named radius remains bounded to comparator")
  point(comparison.incoming,[0,1,0],"Earlier bend entered UP")
  point(comparison.outgoing,[0,0,1],"Earlier bend departed OUT")
  assert.equal(comparison.fitted,false,"Earlier quarter arc has no installed fit")
  point(comparison.path.at(-1),wrongReceiver.aim,"Earlier quarter arc uses the same missed pickup")
  assert.equal(pan.station,24)
  assert.equal(pan.solid,"cb:seat")
  measurement(pan.margin,expected.handoff.panMargin,"Native Pan refused margin")
  assert.equal(pan.admitted,false)
}

function viewing({optics}) {
  const {seam,eyes,outbearing} = optics
  point(seam.from,expected.seam.from,"Exact transverse SEAM first endpoint")
  point(seam.toward,expected.seam.toward,"Exact transverse SEAM last endpoint")
  point(seam.midpoint,expected.seam.center,"Exact transverse SEAM midpoint")
  assert.equal(seam.office,"THREE working SEAM","Working office independent of span")
  for (const [name,position] of Object.entries(expected.eye)) point(eyes[name].point,position,"Independent " + name + " optical office")
  point(eyes.snail.point,expected.seam.center,"Snail Eye at exact SEAM center")
  point(eyes.table.offset,[0,3,0],"Table Camera THREE UP FROM Table datum")
  assert.equal(eyes.bellows.mount,null,"Bellows Camera mount unresolved")
  assert.equal(eyes.bellows.eye,null,"No substitute Eye for Bellows sections")
  assert.equal(eyes.bellows.sections.length,4,"Inherited signed successive Bellows sections")
  assert.equal(new Set(Object.values(eyes).map(eye=>eye.id)).size,8,"Eight independent regarding office identities")
  measurement(eyes.pointing.extent,.5,"Inherited at-rest Pointing, not material or Gauge length")
  path([eyes.light.from,eyes.light.toward],stock("illumination-ray").paths[0],"Independent Light Ray")
  path(outbearing.path,expected.outbearing.lowerDown,"Native lower signed −45°")
  assert.equal(outbearing.signedElevation,-45)
  path([outbearing.lowerUpOut.from,outbearing.lowerUpOut.toward],expected.outbearing.lowerUp,"Inherited lower signed +45°")
  assert.equal(outbearing.lowerUpOut.elevation,45)
  path(outbearing.perch.path,expected.outbearing.upper,"Distinct proposed upper NINTH sightline")
  assert.equal(outbearing.perch.elevation,-45)
  point(outbearing.perch.forcedSlate.atY8,expected.outbearing.forcedSlate,"Forced old Slate negative")
  assert.equal(outbearing.perch.forcedSlate.admitted,false)
  assert.equal(outbearing.perch.mountedOpening,null)
  assert.equal(optics.installedOpticalTransfer,null)
}

function dimensionalReadback({gauge,measures,turning,road,registered}) {
  const expectedGauge = expected.gauge
  const {references} = gauge
  assert.deepEqual(references.map(ref=>ref.bearing),expectedGauge.bearings,"A04 ordered bearings")
  assert.deepEqual(references.map(ref=>ref.radius),expectedGauge.radii,"A04 separate radii")
  assert.deepEqual(references.map(ref=>ref.variance),expectedGauge.variance,"A04 signed variances")
  assert.deepEqual(gauge.matchedMeasures,[1,1.5,2],"Table/square comparison dimensions")
  assert.equal(gauge.referenceBearing,6,"SIX reference retained")
  assert.equal(gauge.threshold,null,"Unappointed Gauge threshold")
  assert.equal(gauge.particular.radialTransferLaw,null,"Unappointed mechanical DEFORMATIONING")
  assert.equal(gauge.particular.mountTransform,null,"No mechanical correspondence proved by a matching radius")
  point(gauge.fixed.center,expected.table.center,"THREE comparison retains fixed Table center")
  const angles = Array.from({length:expectedGauge.sampleCount},(_, index) => index)
  assert.deepEqual(gauge.reading.addresses,angles,"Angular addresses shared THROUGH FOUR")
  for (const [index,sample] of references.entries()) {
    assert.equal(sample.plane,expectedGauge.sourcePlane,"Source chart preserved with computed overlay")
    const radius = expectedGauge.radii[index]
    const raw = angles.map(i => [15,radius*Math.sin(i*Math.PI/48),radius*Math.cos(i*Math.PI/48)])
    path(sample.points,raw,"Retained A04 angular samples")
    path(sample.overlay,raw.map(([,v,u])=>[6+u,3.02,-2-v]),"Signed Table comparison overlay")
  }

  assert.equal(turning.footing.id,"Little ROUNDING Footing /12")
  measurement(turning.footing.fraction,1/8,"Footing eighth office")
  measurement(turning.footing.signedDegrees,-45,"Retained demonstrated eighth")
  measurement(turning.framing.fraction,1/4,"Framing quarter office")
  measurement(turning.framing.signedDegrees,-90,"Retained separate Framinging office")
  measurement(turning.workingAperture.fashioningMeasure,1.5,"Table Fashioning measure")
  assert.deepEqual(turning.correspondence.map(office=>office.office),["SIXTH","SEVENTH"],"Different constitutional eighth scopes")
  assert.equal(turning.commonAxis,null,"No shared axis assumed")
  assert.equal(turning.signedAssignment,null,"No complementary signed assignment assumed")
  assert.equal(turning.developedLength,null,"No length inferred from angular fraction")
  assert.equal(road.bearing,"XT TOWARD YT","R05 current signed bearing")
  assert.equal(road.frame,expected.crossing.id,"FOUR Crossing frame")
  const upperLeft = [-2,2,0]
  const lowerRight = [2,-2,0]
  const frame = measures.crossing
  for (const [position,coordinate] of [[road.from,upperLeft],[road.toward,lowerRight]])
    point(frame.basis.map(axis=>dot(delta(position,expected.crossing.center),axis)),coordinate,"Ordered independent R05 endpoints")
  measurement(road.length,Math.sqrt(32),"FOUR Diagonal B length")
  measurement(road.historicalSixTrial,Math.sqrt(72),"Earlier SIX trial length")
  assert.deepEqual(road.index,[0,1],"Ordered material index")
  point(road.interval,[0,Math.sqrt(32)],"Separate source measure")
  assert.equal(road.unit,"extent")
  assert.equal(road.developedLength,null)
  assert.equal(road.projectedExtent,null)
  assert.equal(road.continuation,null,"R20 omission of automatic YT TOWARD YT continuation")
  assert.deepEqual(registered.map(row=>row.id),["AR-03","AR-04","AR-05","AR-06","AR-07","AR-08","AR-17"],"Continuing directed AR sources")
}

for (const check of [dimensions,conduit,viewing,dimensionalReadback]) check(witness)

const withSlide = amount => ninthGeometry(geometry,origin,theatre,{slide:amount}).platform
const outward = withSlide(.5)
const inward = withSlide(-.5)
point(outward.anchor,[7.25,3.02,-2],"Signed +HALF supported slide")
point(outward.original,expected.platform.anchor,"Slide retains original platform source")
point(outward.slide.inverse,[-.5,0,0],"Signed slide undo")
assert.equal(outward.support.supported,true)
assert.equal(inward.support.supported,false)
measurement(inward.support.boreMargin,-.195,"Signed −HALF refuses through bore")
assert.equal(withSlide(.7).support.supported,false,"Outer rim crossing refuses")
assert.throws(()=>withSlide(Infinity),/finite signed platform slide/)

const deliberate = [
  [dimensions, sample=>{delete sample.platform}, /platform|undefined/],
  [dimensions, sample=>{sample.measures.cross=sample.measures.crossing}, /cross identity/],
  [dimensions, sample=>{sample.platform.slide.axis=[0,0,1]}, /Sliding uses signed Table axis/],
  [dimensions, sample=>{sample.platform.support.fitted=true}, /physical fit/],
  [conduit, sample=>{sample.handoff.receiving={...sample.optics.eyes.snail}}, /retained directed station identity/i],
  [conduit, sample=>{sample.handoff.bend.radius=.10}, /mounted radius/],
  [conduit, sample=>{sample.handoff.refusals.closedCubical.admitted=true}, /closed CUBICAL/],
  [conduit, sample=>{sample.handoff.refusals.pan.margin=.15}, /Pan refused margin/],
  [viewing, sample=>{sample.optics.eyes.snail.point=sample.optics.eyes.table.point}, /Snail Eye/],
  [viewing, sample=>{sample.optics.outbearing.perch.path=sample.optics.outbearing.path}, /proposed upper NINTH/],
  [dimensionalReadback, sample=>{sample.gauge.threshold=.5}, /Gauge threshold/],
  [dimensionalReadback, sample=>{sample.gauge.references[0].variance=.5}, /signed variances/],
  [dimensionalReadback, sample=>{sample.turning.footing.fraction=.25}, /Footing eighth office/],
  [dimensionalReadback, sample=>{sample.road.from=sample.road.toward}, /Ordered independent R05 endpoints/],
  [dimensionalReadback, sample=>{sample.road.interval=[0,1]}, /Separate source measure/],
  [dimensionalReadback, sample=>{sample.road.continuation="YT TOWARD YT"}, /automatic YT TOWARD YT/],
]
for (const [check, change, pattern] of deliberate) {
  const unauthorized = structuredClone(witness)
  change(unauthorized)
  assert.throws(()=>check(unauthorized),pattern)
}

const substitutedPerch = structuredClone(data.perch)
substitutedPerch.perchTrial.ray.from = substitutedPerch.bearings.seatToZero.from
await assert.rejects(verifySource("perch",new TextEncoder().encode(JSON.stringify(substitutedPerch))),
  /unauthorized substitution or displacement/)

const output = JSON.stringify(witness,null,2)+"\n"
const location = new URL("./ninth-geometry-witness.json",import.meta.url)
if (process.argv.includes("--write")) await writeFile(location,output)
else assert.equal(await readFile(location,"utf8"),output,"Published readback consumes the measured conjoint geometry")
console.log("Ninth conjoint geometry passed with " + (deliberate.length+1) + " deliberate refusals and three signed platform specimens.")
