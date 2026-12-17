import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const eps = 1e-9
const add = (a, b) => a.map((x, i) => x + b[i])
const sub = (a, b) => a.map((x, i) => x - b[i])
const scale = (a, f) => a.map(x => x * f)
const dot = (a, b) => a.reduce((sum, x, i) => sum + x * b[i], 0)
const cross = ([a,b,c], [x,y,z]) => [b*z-c*y, c*x-a*z, a*y-b*x]
const norm = a => Math.hypot(...a)
const unit = a => scale(a, 1 / norm(a))
const clip = t => Math.max(0, Math.min(1, t))
const toB = ([x,y,z]) => [x + 3, z + 5.02, 0.4 - y]
const fromB = ([x,y,z]) => [x - 3, 0.4 - z, y - 5.02]
const close = (actual, expected) => assert.ok(Math.abs(actual - expected) < eps, `${actual} ≠ ${expected}`)

function segments(path) {
  let start = 0
  return path.slice(0, -1).map((from, i) => {
    const end = path[i + 1]
    const direction = sub(end, from)
    const length = norm(direction)
    const segment = {from, end, direction, length, start, index: i}
    start += length
    return segment
  }).filter(row => row.length > eps)
}

function finiteHit(corners, m, sense = 1) {
  const [a,b,,d] = corners
  const u = sub(b, a)
  const v = sub(d, a)
  const n = unit(cross(u, v))
  const signed = dot(n, m.direction)
  if (Math.abs(signed) <= eps) return {segment:m.index,status:"parallel",signed}
  const t = dot(n, sub(a, m.from)) / signed
  const point = add(m.from, scale(m.direction, t))
  const delta = sub(point, a)
  const uv = [dot(delta,u)/dot(u,u), dot(delta,v)/dot(v,v)]
  const width = norm(u)
  const height = norm(v)
  const margins = [uv[0]*width, (1-uv[0])*width, uv[1]*height, (1-uv[1])*height]
  const interval = t > eps && t <= 1+eps
  const interior = uv.every(coordinate => coordinate > eps && coordinate < 1-eps)
  const status = !interval ? "outside_interval" : !interior ? "outside_face" : signed*sense <= eps ? "opposite" : "inside"
  return {segment:m.index,status,signed,t,uv,margins,point,s:m.start+t*m.length,normal:n}
}

function receivingPair(path, wall, two, up) {
  const route = segments(path)
  const entry = route.map(row => finiteHit(wall, row))
  const exit = route.map(row => finiteHit(two, row))
  const width = ([a,b]) => norm(sub(b,a))
  const pair = Math.abs(width(wall)-width(two)) < eps &&
    entry.some(a => a.status === "inside" && exit.some(b =>
      b.status === "inside" && b.s > a.s+eps &&
      (b.segment === a.segment || b.segment > a.segment) &&
      [a.point, ...path.slice(a.segment+1,b.segment+1), b.point]
        .every(point => Math.abs(dot(up,sub(point,a.point))) < eps)))
  return {entry,exit,horizontalPair:pair}
}

function closest(segment, [a,b]) {
  const p = segment.from
  const u = segment.direction
  const v = sub(b,a)
  const w = sub(p,a)
  const uu = dot(u,u), uv = dot(u,v), vv = dot(v,v), uw = dot(u,w), vw = dot(v,w)
  const determinant = uu*vv-uv*uv
  assert.ok(uu > 0 && vv > 0)
  const pairs = [[0,clip(vw/vv)],[1,clip((vw+uv)/vv)], [clip(-uw/uu),0],[clip((uv-uw)/uu),1]]
  if (determinant > eps*uu*vv) {
    const t = (uv*vw-vv*uw)/determinant
    const q = (uu*vw-uv*uw)/determinant
    if (t >= 0 && t <= 1 && q >= 0 && q <= 1) pairs.push([t,q])
  }
  return pairs.map(([t,q]) => {
    const point = add(p,scale(u,t))
    const reference = add(a,scale(v,q))
    return {segment:segment.index,t,q,s:segment.start+t*segment.length,point,reference,distance:norm(sub(point,reference))}
  }).sort((left,right) => left.distance-right.distance)[0]
}

function lineComparison(path, line) {
  const matches = segments(path).map(row => closest(row,line))
  return {nearest:matches.toSorted((a,b)=>a.distance-b.distance)[0],contacts:matches.filter(row=>row.distance<eps)}
}

// The lower wall is an X-axis pivot about its actual common seam. These are the only
// three existing registered ordinary indices. The unchanged half-space also bounds
// every interpolated angle between the two quarter stops.
function pivotWall(wall, seam, degrees) {
  const center = scale(add(...seam),.5)
  const angle = degrees*Math.PI/180
  return wall.map(point => {
    const [x,y,z] = sub(point,center)
    return add(center,[x,y*Math.cos(angle)-z*Math.sin(angle),y*Math.sin(angle)+z*Math.cos(angle)])
  })
}

function bumpOrder(path, first, second) {
  const route = segments(path)
  const total = route.at(-1).start+route.at(-1).length
  return route.map(row=>finiteHit(first,row)).some(a => a.status === "inside" &&
    route.map(row=>finiteHit(second,row)).some(b => b.status === "inside" && b.s>a.s+eps && b.s<total-eps))
}

function hypotheticalArrival(event, appointment) {
  if (event.binding !== appointment.binding || event.replayed || !appointment.section) return null
  if (Math.sign(event.s1-event.s0) !== appointment.sense) return null
  const [segment] = segments([event.from,event.toward])
  if (!segment) return null
  const hit = finiteHit(appointment.section, segment, appointment.sense)
  const address = hit.status === "inside" ? event.s0+(event.s1-event.s0)*hit.t : NaN
  return address>eps && address<event.roadLength-eps ? {...hit,address} : null
}

const wallAt = z => [[-2,-2,z],[2,-2,z],[2,2,z],[-2,2,z]]
const control = [[0,0,-1],[0,0,2]]
assert.equal(receivingPair(control,wallAt(0),wallAt(1),[0,1,0]).horizontalPair,true)
assert.equal(receivingPair([[0,0,-1],[0,1,2]],wallAt(0),wallAt(1),[0,1,0]).horizontalPair,false)
assert.equal(receivingPair([[0,0,-1],[0,0,.2],[0,1,.5],[0,0,.8],[0,0,2]],wallAt(0),wallAt(1),[0,1,0]).horizontalPair,false)
assert.equal(receivingPair(control.toReversed(),wallAt(0),wallAt(1),[0,1,0]).horizontalPair,false)
assert.equal(receivingPair(control,wallAt(0),wallAt(1).map(p=>[p[0]*2,p[1],p[2]]),[0,1,0]).horizontalPair,false)
assert.equal(receivingPair([[3,0,-1],[3,0,2]],wallAt(0),wallAt(1),[0,1,0]).horizontalPair,false)
assert.equal(bumpOrder(control,wallAt(0),wallAt(1)),true)
assert.equal(bumpOrder(control,wallAt(1),wallAt(0)),false)
assert.equal(bumpOrder(control,wallAt(0),wallAt(2)),false)
const event = {binding:"isolated-comparison",from:[0,0,-.1],toward:[0,0,.1],s0:.9,s1:1.1,roadLength:3}
const station = {binding:event.binding,sense:1,section:wallAt(0)}
close(hypotheticalArrival(event,station).address,1)
assert.equal(hypotheticalArrival({...event,binding:"another-revision"},station),null)
assert.equal(hypotheticalArrival({...event,replayed:true},station),null)
assert.equal(hypotheticalArrival({...event,s1:.8},station),null)
assert.equal(hypotheticalArrival(event,{...station,section:null}),null)
assert.equal(hypotheticalArrival({...event,from:[2,0,-.1],toward:[2,0,.1]},station),null)

const {build,receiver:r,ticks} = JSON.parse(await readFile(process.argv[2],"utf8"))
const native = JSON.parse(await readFile(process.argv[4],"utf8"))
const chord = [r.here,r.two]
const pivotCases = [-45,0,45].map(degrees => {
  const wall = pivotWall(r.wall.corners,r.seam,degrees)
  const original = native.find(record => record.pivot === degrees)
  assert.ok(wall.every((point,i)=>norm(sub(point,original.pivot_lower[i]))<eps))
  const maxUp = Math.max(...wall.map(p=>p[1]))
  const wallTop = maxUp
  close(wallTop,1.10)
  const line = receivingPair(chord,wall,r.receiver.corners,[0,1,0])
  const road = receivingPair(r.road,wall,r.receiver.corners,[0,1,0])
  assert.equal(line.horizontalPair,false)
  assert.equal(road.horizontalPair,false)
  return {degrees,wall,wallTop,line,road}
})
const privateSection = r.reciprocal.transportedSectionB.map(({from,toward,interval}) => ({
  interval, native: [fromB(from),fromB(toward)],
  byPivot: pivotCases.map(({degrees,wall}) => ({degrees, ...receivingPair([fromB(from),fromB(toward)],wall,r.receiver.corners,[0,1,0])}))
}))
assert.equal(privateSection.length,4)
assert.ok(privateSection.every(row=>row.byPivot.every(pose=>!pose.horizontalPair)))
const purchase = receivingPair(r.reciprocal.purchaseB.map(fromB),pivotCases[1].wall,r.receiver.corners,[0,1,0])
assert.equal(purchase.horizontalPair,false)
const longhouse = JSON.parse(await readFile(new URL("../../../architecture/inspectioning/one-working-machine/operating-witness.json",import.meta.url),"utf8")).route.longhouse
const galleryCorners = [[-1,-1],[1,-1],[1,1],[-1,1]].map(([u,v])=>
  add(longhouse,[.45*u,.45*v/Math.SQRT2,.45*v/Math.SQRT2]))
const gallery = {corners:galleryCorners, floor:Math.min(...galleryCorners.map(p=>p[1])),
  roadCeiling:Math.max(...r.road.map(p=>p[1])),
  line:receivingPair(chord,galleryCorners,r.receiver.corners,[0,1,0]),
  road:receivingPair(r.road,galleryCorners,r.receiver.corners,[0,1,0])}
assert.ok(gallery.roadCeiling<gallery.floor)
assert.equal(gallery.road.horizontalPair,false)
const neutral = pivotCases[1].line
close(neutral.entry[0].t,.9596860707086176)
close(neutral.entry[0].uv[0],1.111111111111111)
close(neutral.entry[0].uv[1],1.1325)
close(neutral.exit[0].t,1)
const floor = Math.min(...r.road.map(p=>p[1]))
close(floor-1.10,.53)
const [a,,,d] = r.receiver.corners
const ceilingV = (1.10-a[1])/(d[1]-a[1])
close(ceilingV,.3675)
const differences = r.road.map((p,i)=>norm(sub(fromB(r.signedRoadB[i]),p)))
const residual = Math.max(...differences)
assert.ok(residual<eps)
assert.ok(r.receiver.corners.every((p,i)=>norm(sub(toB(p),r.signedReceiverB.corners[i]))<eps))
const medium = lineComparison(r.road,r.sequence[0].directed_reference)
const little = lineComparison(r.road,r.sequence[1].directed_reference)
const bar = lineComparison(r.road,r.bar)
const gauge = lineComparison(r.road,r.gauge)
close(bar.nearest.distance,1.319541335667773)
close(gauge.nearest.distance,.7569923073808847)
assert.equal(bar.contacts.length,0)
assert.equal(gauge.contacts.length,0)
assert.ok(medium.contacts.length>0 && medium.contacts.every(row=>row.s<eps && row.q<eps))
assert.ok(little.contacts.length>0 && little.contacts.every(row=>Math.abs(row.s-r.roadDeveloped)<eps && row.q<eps))
const acquiredTicks = ticks.map(tick=>{
  const delta = tick.realized.displacement
  assert.equal(Math.sign(delta),tick.direction === "forward" ? 1 : -1)
  close(Math.abs(delta),.00003125)
  const path = [tick.roadPose.origin,tick.realizedPose.origin]
  const comparison = lineComparison(path,tick.gaugePose.section)
  assert.equal(comparison.contacts.length,0)
  assert.equal(tick.arrival,null)
  return {...tick,comparison}
})
await writeFile(process.argv[3],JSON.stringify({applicationTree:build,controls:"15 isolated numerical controls passed",receiver:r,
  pivotCases,halfspace:{roadFloor:floor,wallCeiling:1.10,minClearance:floor-1.10,receiverVUpperExclusive:ceilingV,inverseResidual:residual},
  medium,little,bar,gauge,privateSection,purchase,gallery,acquiredTicks},null,2)+"\n")
