import assert from "node:assert/strict"
import {readFileSync} from "node:fs"
import {resolve} from "node:path"
import {pathToFileURL} from "node:url"

const path = process.argv[2]
if (!path) throw new Error("Pass the exact compiled Gobbs checkout.")
const {default: load} = await import(pathToFileURL(resolve(path,
  "assets/manifold-service/node_modules/manifold-3d/manifold.js")))
const manifold = await load()
manifold.setup()
const {Manifold, CrossSection} = manifold
const nativeFixture = process.argv[3] ?? new URL("./native.json", import.meta.url)
const source = JSON.parse(readFileSync(nativeFixture))
const eps = 1e-9
const add = (a,b) => a.map((x,i) => x + b[i])
const sub = (a,b) => a.map((x,i) => x - b[i])
const scale = (p,k) => p.map(x => x*k)
const distance = (a,b) => Math.hypot(...sub(a,b))
const dot = (a,b) => a.reduce((sum,x,i) => sum + x*b[i],0)
const unit = p => scale(p,1/Math.hypot(...p))
const cross = (a,b) => [a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]]
const sequential = points => points.slice(1).map((point,i) => distance(point,points[i]))
const solids = []
const keep = solid => {
  if (solid instanceof Manifold) assert.equal(solid.status(),"NoError")
  solids.push(solid)
  return solid
}

function box([lo,hi]) {
  return keep(keep(Manifold.cube(sub(hi,lo))).translate(lo))
}

const volume = (a,b) => keep(a.intersect(b)).volume()

function slab(origin,direction,bounds,range = [eps,Infinity]) {
  const [min,max] = bounds
  let [from,toward] = range
  for (const [i, component] of direction.entries()) {
    if (Math.abs(component) < eps) {
      if (origin[i] < min[i] || origin[i] > max[i]) return null
      continue
    }
    const [a,b] = [(min[i]-origin[i])/component,(max[i]-origin[i])/component].sort((x,y)=>x-y)
    from = Math.max(from,a)
    toward = Math.min(toward,b)
    if (toward < from) return null
  }
  return {entry:from,exit:toward}
}

function plane(origin,direction,corners) {
  const [point,b,,d] = corners
  const horizontal = sub(b,point), vertical = sub(d,point)
  const normal = unit(cross(horizontal,vertical))
  const crossing = dot(direction,normal)
  if (Math.abs(crossing)<eps) return null
  const t = dot(sub(point,origin),normal)/crossing
  const hit = add(origin,scale(direction,t))
  const uv = [horizontal,vertical].map(axis=>dot(sub(hit,point),axis)/dot(axis,axis))
  return {t,point:hit,uv,inner:t>eps && uv.every(x=>x>eps && x<1-eps)}
}

const named = Object.fromEntries(Object.entries(source.stock).map(([id,datum])=>[id,box(datum)]))
const againstStock = solid => Object.fromEntries(Object.entries(named).map(([key,item])=>[key,volume(solid,item)]))
const cages = source.letterCages
const records = cages.slice(10,16)
const finiteCage = record => keep(Manifold.union(record.cells.map(points=>keep(Manifold.hull(points)))))
const trialCages = records.map(finiteCage)
const positiveUp = source.glass.basis[1]
const acrossSpan = source.ribbonProfile.width
const thickness = source.ribbonProfile.comparison_thickness
const one = distance(...source.glass.post)

function clipToFootprint([p,q], origin, axes, spans) {
  const direction = sub(q,p)
  let low = 0, high = 1
  for (const [i,axis] of axes.entries()) {
    const offset = dot(sub(p,origin),axis)
    const delta = dot(direction,axis)
    if (Math.abs(delta) < eps) {
      if (Math.abs(offset) > spans[i]) return null
    } else {
      const [entry,exit] = [(-spans[i]-offset)/delta, (spans[i]-offset)/delta].sort((a,b)=>a-b)
      low = Math.max(low,entry)
      high = Math.min(high,exit)
      if (high-low < eps) return null
    }
  }
  return [add(p,scale(direction,low)),add(p,scale(direction,high))]
}

function cageBoundariesAtCappedDepth(own, height, origin, axes, spans) {
  const mesh = own.getMesh()
  const point = index => Array.from(mesh.vertProperties.slice(index*mesh.numProp,index*mesh.numProp+3))
  const output = []
  for (let index=0;index<mesh.triVerts.length;index+=3) {
    const triangle = Array.from(mesh.triVerts.slice(index,index+3),point)
    const section = []
    for (const [i,a] of triangle.entries()) {
      const b = triangle[(i+1)%3]
      if ((a[1] <= height && b[1] > height) || (b[1] <= height && a[1] > height)) {
        section.push(add(a,scale(sub(b,a),(height-a[1])/(b[1]-a[1]))))
      }
    }
    if (section.length!==2) continue
    const within = clipToFootprint(section,origin,axes,spans)
    if (within) {
      const normal = unit(cross(sub(triangle[1],triangle[0]),sub(triangle[2],triangle[0])))
      output.push({span:within,outwardNormal:normal,signedDotAlongUp:normal[1]})
    }
  }
  return output
}

function distanceToBox(point,[min,max]) {
  return Math.hypot(...point.map((coordinate,i)=>Math.max(min[i]-coordinate,coordinate-max[i],0)))
}

function fixedPivot(point, origin, axis, radians) {
  const local = sub(point,origin)
  return add(origin,add(add(scale(local,Math.cos(radians)),scale(cross(axis,local),Math.sin(radians))),
    scale(axis,dot(axis,local)*(1-Math.cos(radians)))))
}

// Section at world Y by exchanging the native vertical coordinate for the slice axis.
const sliceBasis = [1,0,0,0, 0,0,1,0, 0,-1,0,0, 0,0,0,1]
function postTrial(record,index) {
  const a = record.glassLeadingToe
  const raw = record.glassAcross
  const along = unit(sub(raw,scale(positiveUp,dot(positiveUp,raw))))
  const depth = cross(positiveUp,along)
  const footprint = [[-1,-1],[1,-1],[1,1],[-1,1]].map(([i,j]) =>
    add(a,add(scale(along,i*acrossSpan/2),scale(depth,j*thickness/2))))
  const ownCage = trialCages[index]
  const ownByHeight = keep(ownCage.transform(sliceBasis))
  const cap = keep(new CrossSection([footprint.map(([x,,z])=>[x,-z])]))
  const cut = y => keep(cap.intersect(keep(ownByHeight.slice(y)))).area()
  const section = stroke => keep(Manifold.hull([
    ...footprint, ...footprint.map(p=>add(p,scale(positiveUp,stroke)))
  ]))
  const full = section(one)
  const fullOverlap = keep(full.intersect(ownCage))
  assert.ok(fullOverlap.volume() > eps)
  const occupied = fullOverlap.boundingBox()
  const lastDistance = occupied.max[1] - a[1]
  const firstDistance = occupied.min[1] - a[1]

  function measurement(stroke) {
    const end = add(a,scale(positiveUp,stroke))
    const solid = section(stroke)
    const own = keep(solid.intersect(ownCage))
    const bounds = own.boundingBox()
    const limits = solid.boundingBox()
    const clearances = Object.entries(source.stock).map(([id,[min,max]])=>({
      id,
      guaranteedAABBSeparation: Math.hypot(...min.map((low,i)=>
        Math.max(low-limits.max[i],limits.min[i]-max[i],0)))
    })).sort((u,v)=>u.guaranteedAABBSeparation-v.guaranteedAABBSeparation)
    const terminal = cut(end[1])
    return {
      stroke,endpoint:end,volume:solid.volume(), protectedOverlap:againstStock(solid),
      closestProtectedByBounds:clearances[0],
      sweptOwnCage:own.volume(), terminalOwnCageArea:terminal,
      signedAxialMarginPastOwnCage:stroke-lastDistance,
      firstOccupiedAlongRise:bounds.min[1]-a[1],
      lastOccupiedAlongRise:bounds.max[1]-a[1],
      finiteEyeSegmentToGlass:
        slab(source.optics.eye.origin,sub(end,source.optics.eye.origin),source.stock["cb:glass"],[eps,1])
    }
  }
  const half = measurement(one/2)
  return {origin:a,footprint,startOwnCageArea:cut(a[1]),firstOccupiedOne:firstDistance,
    lastOccupiedOne:lastDistance,one:measurement(one),half,
    halfCageBoundaryInsideCap:cageBoundariesAtCappedDepth(ownCage,half.endpoint[1],
      half.endpoint,[along,depth],[acrossSpan/2,thickness/2])}
}

function fullProject(face,receiver) {
  const origin = source.optics.eye.origin
  return face.map(corner => plane(origin, sub(corner,origin), receiver))
}

const positions = records.map(r=>r.from.origin)
const max = source.optics.maxReciprocal
const ray = (from,toward) => sub(toward,from)
const obstructions = (origin,direction,extent) => Object.fromEntries(Object.entries(source.stock)
  .map(([id,datum])=>[id,slab(origin,direction,datum,extent)]).filter(([,entry])=>entry))

try {
  const left = postTrial(records[0],0)
  const right = postTrial(records.at(-1),5)
  const u = trialCages[2]
  const pivots = [right.origin,right.half.endpoint]
  const screen = ["cb:glass","cb:monitor"].map(id => ({
    id, bounds:source.stock[id], normalTowardHere:[0,0,-1], normalTowardOverAcross:[0,0,1],
    signedUpIncidence:dot(positiveUp,[0,0,-1]),
    retainedOriginDistance:distanceToBox(right.origin,source.stock[id]),
    terminalPurchaseDistance:distanceToBox(right.half.endpoint,source.stock[id])
  }))
  const halfPoints = [...right.footprint,...right.footprint.map(p=>add(p,scale(positiveUp,one/2)))]
  const pivotReach = pivots.map(pivot=>Math.max(...halfPoints.map(q=>distance(pivot,q))))
  const scans = []
  for (let degrees=-45;degrees<=45;degrees++) {
    const angle = degrees*Math.PI/180
    const pivoted = keep(Manifold.hull(halfPoints.map(q=>
      fixedPivot(q,right.origin,source.bar.nativeAxis,angle))))
    scans.push({
      degrees, ownCage:volume(pivoted,trialCages[5]), heldU:volume(pivoted,trialCages[2]),
      protectedOverlap:againstStock(pivoted)
    })
  }
  assert.ok(screen.every(row => row.retainedOriginDistance>pivotReach[0] &&
    row.terminalPurchaseDistance>pivotReach[1] && row.signedUpIncidence===0))
  assert.ok(right.halfCageBoundaryInsideCap.length>0)
  assert.ok(scans.every(sample=>Object.values(sample.protectedOverlap).every(value=>value<eps)))
  const nested = volume(u,u)
  const sweep = source.optics.pivot.map(sample=>({
    degrees:sample.degrees,
    eyeOrigin:sample.eye.origin,
    glass:slab(sample.eye.origin,sample.eye.direction,source.stock["cb:glass"]),
    monitor:slab(sample.eye.origin,sample.eye.direction,source.stock["cb:monitor"])
  }))
  const barTargetSweep = source.bar.stations.map(sample=>({
    station:sample.station,
    angle:sample.degrees,
    projectedGrip:sample.grip,
    carriesPastOriginalBar:sample.grip[0]<source.bar.endpoints[0][0]-eps ||
      sample.grip[0]>source.bar.endpoints[1][0]+eps,
    eyeTowardGrip:obstructions(source.optics.eye.origin,ray(source.optics.eye.origin,sample.grip),[eps,1])
  }))
  const midpointUA = scale(add(positions[2],positions[3]),.5)
  const hinge = source.tables.hinge.origin
  const hereFour = source.tables.flatHere, towardFour = source.tables.flatMonitor
  const thereFour = source.tables.outComparison
  const angles = [hinge, add(hinge,thereFour.basis[1])]
  const light = source.optics.light
  const gauge = source.gauge.signedReferences
  const signedGaugeDelta = sub(gauge[1],gauge[0])
  const barOverlay = () => cages.slice(18).map(row=>({
    source:row.id, letter:row.letter,
    toe:row.glassLeadingToe, projection:row.bar.finitePoint,
    barParameter:row.bar.station, residual:row.bar.residual
  }))

  const seven = barOverlay()
  const halfSeven = barOverlay()
  assert.deepEqual(seven,halfSeven)
  assert.equal(seven.map(x=>x.letter).join(""),"MACHINE")
  assert.ok(seven.every(x=>x.residual>eps))
  assert.ok(sweep.every(x=>!x.glass))
  assert.ok(Math.abs(left.one.volume-acrossSpan*thickness) < eps)
  assert.ok(Math.abs(right.one.volume-acrossSpan*thickness) < eps)
  assert.ok(nested > eps)
  for (const issue of [left,right]) {
    for (const trial of [issue.one,issue.half]) {
      assert.ok(Object.values(trial.protectedOverlap).every(value=>value<eps))
      assert.ok(trial.sweptOwnCage>eps)
    }
  }
  assert.ok(left.half.terminalOwnCageArea<eps)
  assert.ok(right.half.terminalOwnCageArea>eps)
  assert.equal(source.noMaterialAcquired,true)
  console.log(JSON.stringify({
    executable:source.executable,
    cageTrial:{
      indices:records.map(r=>r.index), sourceLeadingCenterSpacing:sequential(positions),
      centerChordBetweenI:distance(positions[0],positions[5]),
      interveningDevelopedLength:records.slice(0,5).reduce((n,r)=>n+r.developed,0),
      midpointUA, distanceMidpointToUMidGlyph:distance(midpointUA,records[2].glyph.point),
      ringCellsI11:records[0].cells.length,
      heldU13Volume:u.volume(), identicalNestedUCoincidence:nested,
      UATPairOverlaps:[volume(trialCages[2],trialCages[3]),volume(trialCages[3],trialCages[4])],
      T12ToU13Overlap:volume(trialCages[1],trialCages[2]),
      posts:{width:acrossSpan,comparisonThickness:thickness,extent:one,I11:left,I16:right}
    },
    optics:{
      sampledBodySweep:sweep, addressedBarAim:barTargetSweep, independentLight:slab(light.origin,light.direction,source.stock["cb:glass"]),
      nativeMaxGripToHere:{from:max.from,toward:max.toward,
        stock:obstructions(max.from,ray(max.from,max.toward),[eps,1])},
      signed135:source.purchaseTrial,
      trial135Glass:slab(source.bar.heldHere,source.purchaseTrial.directionAt135,source.stock["cb:glass"])
    },
    tableEyeComparison:{
      heldHere:source.bar.heldHere, retainedHere:hereFour.center,
      retainedMonitor:towardFour.center, fullOutTrial:thereFour.center,
      signedVerticalQuarterDirection:angles,
      eyeOnFlatHere:fullProject(hereFour.corners,source.tables.authoredThere.corners),
      eyeOnFlatMonitor:fullProject(towardFour.corners,source.tables.authoredThere.corners),
      eyeOnRaisedTrial:fullProject(thereFour.corners,source.tables.liftedThere.corners)
    },
    gauge:{signedDelta:signedGaugeDelta, stock:obstructions(gauge[0],signedGaugeDelta,[eps,1]),
      hypotheticalRadii:[1,1.5,2].map(radius=>({radius,arc135:radius*3*Math.PI/4}))},
    retainedI16:{
      screen,
      pivotReachAtOriginAndTerminal:pivotReach,
      axialFirstScreenContact:null,
      finiteScreenReachForAnyFixedPivot:false,
      heldSourceAxis:source.bar.nativeAxis,
      sampledAngleScope:[-45,45],
      sampledAngles:scans.length,
      samples:scans.filter(entry=>[-45,-9,-1,0,1,9,45].includes(entry.degrees)),
      clearOwnCageSampleAngles:scans.filter(row=>row.ownCage<eps).map(row=>row.degrees)
    },
    machineOverlay:{one:seven,half:halfSeven,changedCoupling:false}
  },null,2))
} finally {
  for (const solid of solids.reverse()) solid.delete()
}
