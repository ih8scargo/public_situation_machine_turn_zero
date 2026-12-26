import assert from "node:assert/strict"
import { execFileSync } from "node:child_process"
import { readFileSync } from "node:fs"
import { signedFive } from "../../../../assets/js/five-purchase-comparison.js"
import { crossingPose, turnAbout } from "../../../../assets/js/workshop/floatationing/aperture.js"

const filed = path => JSON.parse(readFileSync(new URL("../../../../" + path, import.meta.url)))
const previous = "79e2ad77f5c37e48571e1df1b541e106591e8e4c"
const atlas = "docs/engineering/hardening-appliance-hallway/bill-xxii-janusite-atlas/"
const earlier = JSON.parse(execFileSync("git", ["show", previous + ":" + atlas + "cr286-finite-registrations-xxvi.json"]))
const lawPath = "priv/grounding/twentieth/lawful-relationings.json"
const continuingPath = "priv/grounding/twentieth/continuing-relationings.json"
const pocketPath = "priv/grounding/twentieth/twentieth-c-relationings.json"
const correctivePath = "priv/floatationing/corrective-inspection-sources.json"
const arrivalPath = "priv/grounding/eighteenth/direct-arrival.json"
const compositionPath = "docs/architecture/inspectioning/one-working-machine/composition.json"
const stockPath = "docs/architecture/inspectioning/machine-atlas/source-world.json"
const lawful = filed(lawPath)
const continuing = filed(continuingPath)
const [pocket] = filed(pocketPath).pockets
const flat = filed(correctivePath).flat_to_gallery
const arrived = filed(arrivalPath)
const comp = filed(compositionPath)
const stock = filed(stockPath).stock
const affine = { affine: lawful.chart }
const sign = (p, chart, vector = false) => signedFive(affine, p, chart, vector)
const add = (p, q) => p.map((x, i) => x + q[i])
const sub = (p, q) => p.map((x, i) => x - q[i])
const scale = (p, n) => p.map(x => x * n)
const dot = (p, q) => p.reduce((a, n, i) => a + n * q[i], 0)
const norm = p => Math.hypot(...p)
const unit = p => scale(p, 1 / norm(p))
const cross = ([x, y, z], [a, b, c]) => [y*c-z*b, z*a-x*c, x*b-y*a]
const distance = (a, b) => norm(sub(a,b))
const radians = degrees => degrees * Math.PI / 180
const threshold = 1e-12
const near = (a, b) => assert.ok(Math.abs(a - b) < threshold, `${a} differs from ${b}`)
const close = (a, b) => near(distance(a, b), 0)
const fromChart = (p, chart, vector = false) => {
  if (chart === "A") return p
  const d = vector ? p : sub(p, lawful.chart.table)
  const coordinates = lawful.chart.basis.map(axis => dot(d, axis))
  return vector ? coordinates : add(lawful.chart.native, coordinates)
}
const xAxis = [1, 0, 0]
const up = [0, 1, 0]
const out = [0, 0, 1]
const neg = p => scale(p, -1)
const project = (values, chart) => values.map(value => sign(value, chart))

// These points are section profiles through the filed Monitor center.
// Each course keeps its own unresolved lateral address.
const sectionOrigin = arrived.monitor.origin
const [x, y, entrance] = sectionOrigin
const atDepth = z => [x, y, z]
const depth = [entrance, entrance + 0.02, entrance + 0.04]
const direct = { XT: ["actual Elevationing reference", "RE-Referenced toward actual Elevationing"],
  YT: ["resolves toward actual Elevationing", "PRETENDING Elevationing"] }
const intervals = Object.keys(direct).flatMap(course => [0, 1].map(i => {
  const from = atDepth(depth[i])
  const toward = atDepth(depth[i + 1])
  const byChart = Object.fromEntries(["A","B"].map(chart => {
    const points = project([from, toward], chart)
    const inverse = [...points].reverse().map(p => fromChart(p, chart))
    close(inverse[0], toward)
    close(inverse[1], from)
    const offset = sub(points[1], points[0])
    near(norm(offset), 0.02)
    close(unit(offset), sign(out, chart, true))
    return [chart, { from: points[0], toward: points[1], offset, reciprocal: neg(offset), signedBasis: [xAxis, up, out].map(axis => sign(axis, chart, true)), inverse }]
  }))
  return {
    id: `${course}:${i+1}`, station: "face-originated Monitor depth comparison", status: "PRETEND axial profile",
    source: "CR-287 § TWO; CR-286 § TWO; filed Monitor facing datum",
    owner: "the source owner's continuing course when qualified", course, elevation: direct[course][i],
    neighbor: `${course === "XT" ? "YT" : "XT"}:${i+1}`,
    length: 0.02, datumOffsets: [i*.02,(i+1)*.02], faceDepths: [depth[i],depth[i+1]], byChart,
    adjoiningWithinProfile: `${course}:joint`, actualJoint: null, lateralAddress: null, spacing: null,
    remainder: "independent lateral position, owner-local joint and mount"
  }
}))
near(depth[1], stock["cb:monitor"].bounds[1][2])
const glassDepth = stock["cb:glass"].bounds.map(face => face[2])
near(glassDepth[1] - glassDepth[0], .009)
const monitorDepth = stock["cb:monitor"].bounds.map(face => face[2])
near(monitorDepth[1] - monitorDepth[0], .02)
const mount = comp.things.find(thing => thing.id === "table-bore")
const boreCenter = mount.anchor
const tableDepth = mount.paths.slice(0,2).map(path => path[0][1]).sort((a,b)=>a-b)
near(tableDepth[1] - tableDepth[0], .04)
const shaft = comp.things.find(thing => thing.id === "cob-table-through")
assert.notDeepEqual(boreCenter, atDepth(depth[1]))
const roundOpening = {
  source: compositionPath + "#table-bore",
  profile: "registered bore, compared independently of the YT joint",
  topBottom: project([[boreCenter[0], tableDepth[1], boreCenter[2]], [boreCenter[0], tableDepth[0], boreCenter[2]]], "A"),
  radius: distance([boreCenter[0],tableDepth[1],boreCenter[2]], mount.paths[0][0]),
  cobThroughSource: compositionPath + "#cob-table-through", cobThrough: shaft.paths[0]
}
near(roundOpening.radius,.32)

// Native FIVE uses an OUT vector with equal X/Y; the X component cancels.
const outward = unit([1,1,0])
const turnover = turnAbout(outward, [0,0,0], xAxis, radians(45))
const tips = [0.01, 0.02].map(extent => {
  const from = scale(outward, extent)
  const toward = scale(turnover, extent)
  const delta = sub(toward,from)
  const b = sign(delta, "B", true)
  close(fromChart(b,"B",true),delta)
  near(norm(from), extent)
  near(norm(toward), extent)
  return { extent, orderedOffsets: [from,toward], A: delta, B: b, reverseA: neg(delta), reverseB: neg(b), separation: norm(delta) }
})
const tipBearing = unit(tips[0].A)
const angle = Math.atan(Math.SQRT2-1)
near(angle, radians(22.5))
const frontBase = { eye: add(flat.origin,[0,0,-2]), forward: out, up, right: xAxis, lens: 1 }
const reciprocalBase = { eye: add(flat.origin,[0,0,2]), forward: neg(out), up, right: neg(xAxis), lens: 1 }
const aperture = { seam: { origin: flat.origin, tangent: flat.axis }, display: { normal: out } }
const monitor = { front: frontBase, reciprocal: reciprocalBase }
const front = crossingPose(aperture, monitor, 1, "front")
const reciprocal = crossingPose(aperture, monitor, 1, "reciprocal")
close(tipBearing,front.forward)
close(neg(tipBearing),reciprocal.forward)
near(dot(tipBearing, out), Math.cos(angle))
near(tips[1].A[2], .01)
near(tips[1].A[1], -.00414213562373095)

const here = lawful.squares.find(row=>row.id==="constitutional:HERE")
const unitSeam = unit(sub(earlier.source.orderedFour[1], earlier.source.orderedFour[3]))
const pivots = [
  { role:"flat comparison", origin: flat.origin, axis: flat.axis, source: correctivePath + "#/flat_to_gallery" },
  { role:"Groundward axial Handle", origin: lawful.groundward, axis:up, source: lawPath+"#/groundward and AtRestGalleryHandle.axial_sweep" },
  { role:"Sacral gimbal", origin: lawful.pivot, axis:continuing.pivot.lower.axis, source: continuingPath+"#/pivot/lower" },
  { role:"reliable Diagonal B", origin:earlier.source.orderedFour[3], axis:unitSeam, source:lawPath+"#/diagonal" }
]
assert.equal(new Set(pivots.map(row=>row.origin.join())).size,4)
let inverseMaximum = 0
let centerMotion = 0
for(const chart of ["A","B"]) {
  for(let index=-360; index<=360; index++) {
    const degrees=index/4
    const g=pivots[1]
    const origin=sign(g.origin,chart)
    const axis=sign(g.axis,chart,true)
    const center=sign(here.center,chart)
    const posed=turnAbout(center,origin,axis,radians(degrees))
    const recovered=turnAbout(posed,origin,axis,radians(-degrees))
    inverseMaximum=Math.max(inverseMaximum,distance(recovered,center))
    centerMotion=Math.max(centerMotion,distance(posed,center))
    near(norm(cross(sub(posed,origin),axis)),.9125)
    close(turnAbout(origin,origin,axis,radians(degrees)),origin)
    near(distance(posed,origin),distance(center,origin))
  }
}
assert.ok(centerMotion > 1 && inverseMaximum < threshold)
const [left, crease, raised] = earlier.bendingableA.after
const chord = sub(raised,left)
const footOnChord = add(left,scale(chord,dot(sub(crease,left),chord)/dot(chord,chord)))
const chordMiss = distance(crease,footOnChord)
near(chordMiss, Math.sqrt(3)-1)
near(distance(left,crease),Math.sqrt(8))
near(distance(crease,raised),Math.sqrt(8))
assert.equal(earlier.vertices.length,25)
assert.equal(earlier.crease.vertices.length,5)
assert.equal(earlier.edges.length,40)
assert.equal(earlier.cells.length,16)
assert.equal(earlier.cells.filter(cell=>cell.seam).length,4)
assert.deepEqual(earlier.source.exactReturn,earlier.source.orderedFour)

// +90° about the explicitly reversed Flat axis produces UP from the +Z profile.
// This sign check leaves actual YT issuing locality and mounting unbound.
const joint=atDepth(depth[1])
const proposed=atDepth(depth[2])
const upwardAxis=neg(xAxis)
const lifted=turnAbout(proposed,joint,upwardAxis,radians(90))
const down=turnAbout(proposed,joint,xAxis,radians(90))
close(lifted,add(joint,[0,.02,0]))
close(down,add(joint,[0,-.02,0]))
const liftCharts=Object.fromEntries(["A","B"].map(chart=>{
  const origin=sign(joint,chart)
  const before=sign(proposed,chart)
  const axis=sign(upwardAxis,chart,true)
  const after=turnAbout(before,origin,axis,radians(90))
  const returned=turnAbout(after,origin,axis,radians(-90))
  close(after,sign(lifted,chart))
  close(returned,before)
  near(norm(sub(after,origin)),.02)
  return [chart,{ origin, before, axis, after, returned, beforeDirection:sign(out,chart,true), afterDirection:sign(up,chart,true) }]
}))

const testDiagonal = [1,0,1]
const reoriented = turnAbout(testDiagonal,[0,0,0],upwardAxis,radians(90))
const screenRight = xAxis
const screenUp = up
const screenProjection = [dot(reoriented,screenRight),dot(reoriented,screenUp)]
near(norm(testDiagonal),Math.SQRT2)
near(norm(reoriented),Math.SQRT2)
near(Math.hypot(...screenProjection),Math.SQRT2)
near(dot(reoriented,out),0)
near(norm(sub(lifted,joint)),.02)
close(fromChart(sign(reoriented,"B",true),"B",true),reoriented)
const longer = add(reoriented,scale(out,1))
near(Math.hypot(dot(longer,screenRight),dot(longer,screenUp)),Math.SQRT2)
near(norm(longer),Math.sqrt(3))

const pocketOffset = add(neg(pocket.basis[0]),neg(pocket.basis[1]))
near(norm(pocketOffset),Math.SQRT2)
const pocketEnd=add(pocket.center,pocketOffset)
const pocketTransverse = Math.hypot(dot(pocketOffset,screenRight),dot(pocketOffset,screenUp))
assert.ok(Math.abs(dot(pocketOffset,out))>0.7)
assert.ok(pocketTransverse < Math.SQRT2)
const nativePocket = { source:pocketPath+"#/pockets/0", elevationPlaneNormal:pocket.basis[2],
  A:{ from:pocket.center, toward:pocketEnd, offset:pocketOffset },
  B:{ from:sign(pocket.center,"B"), toward:sign(pocketEnd,"B"), offset:sign(pocketOffset,"B",true) },
  faceOnLength:pocketTransverse, fullLength:norm(pocketOffset), dotWithFrontNormal:dot(pocketOffset,out) }
close(fromChart(nativePocket.B.toward,"B"),pocketEnd)

const registration = {
  scope:"CR-287 A-first detached references on the sealed CR-285 executable",
  source:{ executable:"12d1792574e6f1b92dbde1c5b0dee2c713b4da48", lawful:lawPath, monitor:arrivalPath+"#/monitor", stock:stockPath, inheritedLattice:previous+":"+atlas+"cr286-finite-registrations-xxvi.json" },
  section:{ intervals, stock:{ glassDepth, monitorDepth, tableDepth }, shift:{ A:[0,0,.01],B:sign([0,0,.01],"B",true) }, actualSideSpacing:null },
  tips:{ comparisons:tips, direction:{A:tipBearing,B:sign(tipBearing,"B",true)}, frontOpticalDirection:front.forward, reciprocalOpticalDirection:reciprocal.forward, filedFlatNormal:out, pitchedOpticalNormal:front.normal, angleDegrees:angle*180/Math.PI },
  pivots:pivots.map(p=>({...p, reciprocal:{ origin:sign(p.origin,"B"),axis:sign(p.axis,"B",true) }, coupled:null})),
  center:{ localInvariant:here.center, maximumCenterMotion:centerMotion, sampledAngles:721, inverseMaximum, fold:{ twoLegs:[left,crease,raised], footOnChord, chordMiss, exactFour:earlier.source.exactReturn, registrationSource:earlier.source.address } },
  YT:{ profileIssue:joint, liftCharts, contraryPositiveFlatAxis:down, nativeIssue:null, actualMaterialLift:null },
  rootTwo:{ units:"unit-CUBICAL comparison EX-TENT", start:joint, flatEnd:add(joint,testDiagonal), raisedEnd:add(joint,reoriented), A:reoriented,B:sign(reoriented,"B",true), projectedComponents:screenProjection, secondSpatialLengthAtSameScreen: norm(longer), actualLineLength:null, nativePocketComparison:nativePocket },
  openings:{ registeredTable:roundOpening, sameAsYT:null },
  groundward:{ ground:lawful.groundward, seat:lawful.seat, sacral:lawful.pivot, twelve:null }
}
process.stdout.write(JSON.stringify(registration,null,2)+"\n")
