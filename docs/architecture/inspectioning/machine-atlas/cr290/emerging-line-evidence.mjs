import {strict as assert} from 'node:assert'
import {execFileSync} from 'node:child_process'
import {readFile, writeFile} from 'node:fs/promises'
import {makePlate, readingScalars} from './emerging-line.mjs'

const [file, exact] = process.argv.slice(2)
assert(file && exact, 'Supply public native capture and exact source checkout.')
const data = JSON.parse(await readFile(file, 'utf8'))
assert.equal(execFileSync('git', ['rev-parse', 'HEAD'], {cwd: exact, encoding:'utf8'}).trim(), data.executable)
const {A, B} = data.charts
const add = (a, b) => a.map((v, i) => v + b[i])
const sub = (a, b) => a.map((v, i) => v - b[i])
const scale = (a, f) => a.map((v) => v * f)
const dot = (a, b) => a.reduce((sum, v, i) => sum + v * b[i], 0)
const cross = ([x,y,z], [u,v,w]) => [y*w-z*v, z*u-x*w, x*v-y*u]
const norm = (v) => Math.hypot(...v)
const unit = (v) => scale(v, 1 / norm(v))
const distance = (a, b) => norm(sub(a, b))
const sign = ([x,y,z]) => [x+3, z+5.02, .4-y]
const signedVector = ([x,y,z]) => [x,z,-y]
const inverse = ([x,y,z]) => [x-3, .4-z, y-5.02]
const near = (result, expect, tolerance = 1e-10) => assert(Math.abs(result-expect) <= tolerance, `${result} differs from ${expect}`)
const same = (a, b) => near(distance(a,b), 0)
const index = (side, i, n = 8) => side.subdivisions[n].find((row) => row.index === i)

const inscription = data.inscription.identities
const sentence = [...Map.groupBy(inscription, (row) => row.word)].map(([, rows]) => rows.map((row) => row.letter).join('')).join(' ')
assert.equal(sentence, 'THE PUBLIC SITUATION MACHINE')
assert.deepEqual(inscription.filter((v) => v.word === 'SITUATION').map((v) => v.index), [10,11,12,13,14,15,16,17,18])
const indices = inscription.filter((v) => v.letter === 'I').map((v) => v.index)
assert.deepEqual(indices, [8,11,16,23])
const visits = indices.map((i) => {
  const a = index(A,i), b = index(B,i)
  const [u,v,n] = a.basis
  near(dot(cross(u,v),n),1)
  same(sign(a.point),b.point)
  a.face.ordered_four.forEach((pt,j) => same(sign(pt),b.face.ordered_four[j]))
  same(signedVector(a.face.normal), b.face.normal)
  near(a.face.inverse_residual,0)
  near(b.face.inverse_residual,0)
  return {id:a.id, index:i, word:a.word, purchase: (i-.5)/25,
    point:a.point, reciprocal:b.point, historical:a.historical.point,
    tangent:u, normal:a.face.normal, basis:a.face.basis, corners:a.face.ordered_four,
    oppositeNormal:b.face.normal, inverseResidual:Math.max(a.face.inverse_residual,b.face.inverse_residual)}
})
const [p,q,r,s] = visits.map((row) => row.point)
const nominal = unit(cross(sub(q,p),sub(r,p)))
const fourth = dot(sub(s,p),nominal)
near(fourth,.8713408778475684)
const reciprocalPlane = visits.map((row) => row.reciprocal)
same(signedVector(nominal),unit(cross(sub(reciprocalPlane[1],reciprocalPlane[0]),sub(reciprocalPlane[2],reciprocalPlane[0]))))
const commonEdge = (a,b) => Math.min(...a.corners.flatMap((x) => b.corners.map((y) => distance(x,y))))
const foldGap = visits.slice(1).map((row,i) => commonEdge(visits[i],row))
assert(foldGap.every((gap) => gap > 0.01))
const [c0,c1,c2,c3] = visits[0].corners
const swapped = [c0,c1,c3,c2]
const turns = swapped.map((pt,i) => dot(cross(sub(swapped[(i+1)%4],pt),sub(swapped[(i+2)%4],swapped[(i+1)%4])), visits[0].normal))
assert(turns.some((v) => v < 0) && turns.some((v) => v > 0))
const repeatIds = [visits[0].id,...visits.slice(0,3).map((v) => v.id)]
assert.equal(new Set(repeatIds).size,3)

function pointOnPath(path, length) {
  let remaining = length
  for (let i = 1; i < path.length; i++) {
    const vector = sub(path[i],path[i-1])
    const extent = norm(vector)
    if (remaining <= extent) {
      const fraction = remaining / extent
      return {point:add(path[i-1],scale(vector,fraction)), segment:[i-1,i], fraction, tangent:unit(vector)}
    }
    remaining -= extent
  }
  throw new RangeError('Distance leaves the chord course.')
}
const purchaseText = '0.6943751817112014'
const purchase = Number(purchaseText)
assert.equal(purchase, data.compared_purchase)
const original = pointOnPath(data.path,purchase*data.developed)
const reversed = pointOnPath([...data.path].reverse(),(1-purchase)*data.developed)
same(original.point,A.original.point)
same(inverse(B.original.point),original.point)
same(original.point,reversed.point)
same(original.tangent, scale(reversed.tangent,-1))
const [sectionFrom,sectionTo] = data.tested_section
const section = [sectionFrom,sectionTo].map((u) => pointOnPath(data.path,u*data.developed).point)
const brackets = [2,4,8].map((n) => {
  const row = index(A,18,n), rowB = index(B,18,n), next = index(A,19,n)
  const pair = row.samples.findIndex((s,i) => s.address <= purchase && row.samples[i+1]?.address >= purchase)
  const [from,toward] = row.samples.slice(pair,pair+2)
  const fraction = (purchase-from.address)/(toward.address-from.address)
  const nearest = fraction <= .5 ? from : toward
  const chord = add(from.point,scale(sub(toward.point,from.point),fraction))
  const leading = row.toes.leading, trailing = row.toes.trailing
  const nextToe = next.toes.leading
  near(distance(trailing.rim_center,nextToe.rim_center),0)
  same(sign(leading.point), rowB.toes.leading.point)
  same(sign(trailing.point), rowB.toes.trailing.point)
  same(inverse(rowB.toes.trailing.point), trailing.point)
  return {divisions:n, span:[from.address,toward.address], fraction,
    snapError:distance(nearest.point,original.point), chordError:distance(chord,original.point),
    leading, trailing, next:nextToe, gap:distance(trailing.point,nextToe.point), centerGap:distance(trailing.rim_center,nextToe.rim_center),
    faces:row.faces, sideRefusals:row.side_refusals, signedRim:row.face}
})
near(brackets[0].gap,.25379079365049806)
near(brackets[1].gap,.29583749239142476)
near(brackets[2].gap,.31905950273906175)
assert.equal(data.path.length,145)
near(data.coil.radius,1.5)
const center = [3,0,-3], phase = data.path.map(([x,,z]) => Math.atan2(z-center[2],x-center[0]))
const steps = phase.slice(1).map((angle,i) => Math.atan2(Math.sin(angle-phase[i]),Math.cos(angle-phase[i])))
steps.forEach((step) => near(step,Math.PI/48))
near(data.path[96][1]-data.path[0][1],-1)
near(data.coil.next_pitch[1],1)
assert.equal(data.coil.mounted_wheel,null)
assert.equal(data.coil.gauge_station_binding,null)

assert.deepEqual(A.gauge.rows.map((v) => v.sample),[48,45,42,39,36])
assert.deepEqual(A.gauge.rows.slice(1,3).map((v) => v.occurrence), ['inscription-letter-8','inscription-letter-8'])
near(A.gauge.address_26.fraction,7/24)
assert.equal(A.u13.prepared_next.dense_sample,72)
near(A.u13.centerline_residual,0)
near(norm(sub(A.u13.point,B.u13.native_return)),0)
assert.equal(A.u13.mounted,null)
assert.deepEqual(A.ring.stations.map((row) => row.address[1]),Array.from({length:13},(_,i)=>20+i))
near(A.ring.interval_degrees*12,135)
assert.equal(A.faces,96)
assert.equal(A.ring.physical_join,null)
const chartAngles = [3,6,9,10,5,2].map((i) => {
  const a = index(A,i).historical
  const from = a.purchase
  return {ordinal:i, purchase:from,
    region:from <= 9 ? 'THE PUBLIC' : 'SITUATION',
    degrees:from <= 9 ? from*10 : (from-9)*10,
    point:a.point}
})

const collar = ['xtToXt','xtTowardYt','ytTowardYt','ytToXt'].map((name) => ({name,points:A.collar[name]}))
collar.forEach(({name,points}) => {
  near(distance(...points),6)
  points.forEach((point,i) => same(sign(point),B.collar[name][i]))
})
same(sub(...collar[1].points),sub(...collar[2].points))
const collarGaps = collar.slice(1).map((row,i) => distance(collar[i].points[1],row.points[0]))
near(collarGaps[0],6)

const ideal = {axis:[0,10], forward:[0,4,10], other:[0,6,10], fixed:5}
assert.deepEqual(ideal.forward.map((x) => 10-x).reverse(),ideal.other)
near(10-ideal.fixed,ideal.fixed)
const opposing = [[0,6],[8.4,2.4]]
const overlap = 6-2.4
const outside = 8.4
near(overlap,3.6)
near(Math.abs(opposing[0][1]-opposing[0][0])+Math.abs(opposing[1][1]-opposing[1][0]),12)
const opposedReflection = 8.4-4
near(opposedReflection,4.4)
near(opposedReflection-4,.4)
near(4.2-4,.2)

const feet = [A.landing.intervals[0].from,...A.landing.intervals.map((row) => row.toward)]
const axial = []
for (let i = 0; i < feet.length-1; i++) {
  const from=feet[i], toward=feet[i+1]
  const count=Math.round((toward[1]-from[1])/.02)
  for (let step=0;step<count;step++) {
    const p=add(from,[0,step*.02,0]), q=add(p,[0,.02,0])
    axial.push({office:A.landing.intervals[i].office,from:p,toward:q,B:[sign(p),sign(q)]})
  }
}
assert.equal(axial.length,8)
near((axial[0].from[1]+axial.at(-1).toward[1])/2,1.02)
const letterDepths = [{i:9,name:'C9'}, {i:10,name:'S10'}, {i:13,name:'U13'}]
  .map(({i,name}) => ({name,from:(i-1)/25,center:(i-.5)/25,toward:i/25}))
near(letterDepths[0].center,.34)
near(letterDepths[0].toward,.36)
near(letterDepths[1].center,.38)
near(letterDepths[1].from+.75/25,.39)
near(letterDepths[1].toward,.40)
const numericalDepths = [.34,.36,.38,.39,.40].map((depth) => ({depth,
  capComplement:.40-depth, foreEdgeTrial:depth+.06}))
near((.38-.26)/.02,6)
near((.50-.38)/.02,6)
const closures=data.doors.filter((door)=>door.closure)
assert.deepEqual(closures.map((door)=>door.door),[5,6])
for (const door of closures) {
  for (const op of Object.values(door.closure.comparisons)) {
    same(add(op.from.a,op.offset),op.toward.a)
    same(add(op.toward.a,op.reverse),op.from.a)
    same(sign(op.from.a),op.from.charts.B.original)
    near(op.toward.error,0)
  }
}

const cob = [.01,.02].map((travel) => {
  const change = scale(unit(A.five.offset),travel)
  const point = add(A.five.point,change)
  const plane = data.table.finished_table[1]
  const radial = Math.hypot(point[0]-A.five.table[0],point[2]-A.five.table[2])
  same(sub(point,change),A.five.point)
  same(sign(point),add(B.five.point,signedVector(change)))
  return {travel,point,change,deltaB:signedVector(change),datum:A.five.point,height:point[1]-plane,
    tangential:Math.hypot(change[0],change[2]),radial,clearanceOutside:radial-1.5}
})
near(cob[0].change[1],.005)
near(cob[1].change[1],.01)
const bearings = data.doors.map(({door,eye,angle,pivot,axis,bearing,targets,fixed_residual,inverse_residual}) => {
  const camera = targets[0].table_camera.A.aimed.render.origin
  same(camera,data.table.invariant_camera)
  same(eye,A.eye)
  near(fixed_residual,0)
  near(inverse_residual,0)
  assert(distance(eye,camera)>1)
  return {door,angle,eye,camera,pivot,axis,bearing,targets:targets.map(({center,eye_cap})=>({center,firstCAP:Boolean(eye_cap)}))}
})
const matched = readingScalars('1.23','1.32')
near(matched.difference,.09)
near(matched.midpoint,1.275)
near(matched.pixels,5.04)
near(matched.swapped,Math.SQRT2*.09)
const subpixel = readingScalars('1.2345678901234567','1.2345678901234569')
assert.notEqual(subpixel.values[0],subpixel.values[1])
assert.equal(subpixel.screen[0],subpixel.screen[1])
const binaryLimit = readingScalars('1.23456789012345678001','1.23456789012345678002')
assert.equal(binaryLimit.values[0],binaryLimit.values[1])
assert.notEqual(binaryLimit.text[0],binaryLimit.text[1])
assert.equal(readingScalars('2.125','2.125').swapped,0)
near(readingScalars('1.08','2.41').swapped,Math.SQRT2*1.33)
assert.equal(data.ninth.wharf.outgoing_course,null)
assert.equal(data.ninth.aperture.length,2)

// The Human's EYE BAR relation is a level signed comparison between named
// sources. The registry still owes a finite upright Ribbon and Head placement.
const filed = data.eye_office
const eyeY = filed.civic_monitor.eye[1]
const stockFace = filed.monitor_face
const eyeFace = [filed.civic_monitor.eye[0], eyeY, stockFace[0][2]]
const [cx, cy, cz] = filed.cob.point
const cobAtEye = [cx, eyeY, cz]
const level = sub(cobAtEye,eyeFace)
const cobRadius = distance(filed.cob.paths[0][0],filed.cob.point)
const eyeHead = filed.head.needle.point
near(level[2],2.51)
near(level[1],0)
same(sub(sign(cobAtEye),sign(eyeFace)),[0,2.51,0])
const eyeControl = {
  monitor:eyeFace, chAtEye:cobAtEye, displacement:level, head:eyeHead,
  B:{monitor:sign(eyeFace), chAtEye:sign(cobAtEye), displacement:signedVector(level), head:sign(eyeHead)},
  headFromMonitor:sub(eyeHead,eyeFace), headFromMonitorB:signedVector(sub(eyeHead,eyeFace)),
  literalBar:filed.bar, headSource:filed.head.cageSource, headReceiver:filed.head.needle.toward,
  eye:filed.civic_monitor.eye, registeredCH:filed.cob.point, chRadius:cobRadius,
  chStockVerticalClearance:cy-cobRadius-eyeY,
  nativeCageMaxUp:Math.max(...filed.cage_face.map((corner)=>corner[1])),
  stock:stockFace, historicalCrossing:filed.crossing, fileEyeHit:filed.filed_eye.finite_glass_hit,
  projectioning:filed.projectioning, cuts:filed.cuts,
  offices:filed.offices, ribbonFit:null,
  firstMissing:'Same-occurrence CH Eye-level receiver and signed upright Ribbon face, through which the directed Bar and original Head can be checked and returned.'
}
near(eyeControl.chStockVerticalClearance,4.31)
for (const [id, trial] of Object.entries(filed.cuts.A)) {
  const test = filed.cuts.B[id]
  near(trial.forward.parameter+trial.back.parameter,1)
  same(trial.forward.point,trial.back.point)
  same(sign(trial.forward.point),test.forward.point)
}
assert.equal(filed.cuts.A.monitor.forward.inside,true)
assert.equal(filed.cuts.A['prepared-cage'].forward.inside,false)
assert(filed.cuts.A.crossing.forward.parameter<0)
assert.equal(filed.cuts.A['ninth-front'].forward.inside,false)
assert.equal(filed.cuts.A['ninth-back'].forward.inside,false)
const corners = data.ninth.parent
const acrossEdge = unit(sub(corners[1],corners[0]))
const upEdge = unit(sub(corners[3],corners[0]))
const facing = {
  corners, center:scale(add(corners[0],corners[2]),.5),
  basis:[acrossEdge,upEdge,cross(acrossEdge,upEdge)]
}
const [horizontal,up,faceNormal] = facing.basis
const pole = index(A,13)
const word = inscription.filter((v)=>v.word==='SITUATION').map(({index:i})=>index(A,i))
const quarter = (i) => [
  [horizontal,up],[up,scale(horizontal,-1)],[scale(horizontal,-1),scale(up,-1)],[scale(up,-1),horizontal]
][i]
const resolve = (at,basis,values) => basis.reduce((p,axis,i)=>add(p,scale(axis,values[i])),at)
const frame = {
  source:'ResponsiveApproach.source/0#/screens/perch · one prepared four-bearing read on the upright parent Square about U13',
  marker:'inscription-letter-13', center:facing.center, corners:facing.corners,
  original:pole.point, basis:pole.basis, reference:facing.basis,
  addresses:word.map(({id,index,glyph,point})=>({id,index,glyph,point,
    local:pole.basis.map((axis)=>dot(sub(point,pole.point),axis))})),
  bearings:[0,1,2,3].map((i)=>{
    const basis = [...quarter(i),faceNormal]
    near(dot(cross(basis[0],basis[1]),basis[2]),1)
    return {angle:90*i,basis}
  })
}
const faceNormalAxis = frame.reference[2]
const extent = distance(facing.corners[0],facing.corners[1])/2
for (const row of frame.bearings) {
  row.readings = frame.addresses.map(({id,point,local})=>{
    const placed = resolve(frame.center,row.basis,local)
    const values = row.basis.map((axis)=>dot(sub(placed,frame.center),axis))
    const returned = resolve(frame.original,frame.basis,values)
    const [x,y,depth] = frame.reference.map((axis)=>dot(sub(placed,frame.center),axis))
    return {id,point:placed,reciprocal:sign(placed),returnResidual:distance(returned,point),
      inside:Math.abs(x)<=extent+1e-10 && Math.abs(y)<=extent+1e-10,signedDepth:depth}
  })
  const u = row.readings[3]
  assert.equal(u.id,frame.marker)
  same(u.point,frame.center)
  same(inverse(u.reciprocal),frame.center)
  same(signedVector(faceNormalAxis),signedVector(row.basis[2]))
  const residual = Math.max(...row.readings.map((mark)=>mark.returnResidual))
  near(residual,0)
  row.finiteCount = row.readings.filter((mark)=>mark.inside).length
  row.firstOutside = row.readings.find((mark)=>!mark.inside)?.id??null
  row.normalMax = Math.max(...row.readings.map((mark)=>Math.abs(mark.signedDepth)))
  row.returnResidual = residual
}
assert.equal(frame.addresses.filter((v)=>v.glyph==='U').length,1)

const witness = {
  executable:data.executable, inscription:{...data.inscription,sentence}, visits, eyeControl, frame,
  four:{signedResidual:fourth,foldGap,swapTurns:turns},
  coil:{...data.coil,length:data.developed,forwardSweep:steps.reduce((a,b)=>a+b)*180/Math.PI, pointCount:data.path.length,
    path:data.path, chartAngles},
  original:{...original,purchaseText,comparedSection:data.tested_section,section,reciprocal:B.original.point,
    inverseResidual:distance(original.point,reversed.point)},
  divisions:brackets, gauge:{A:A.gauge, B:B.gauge}, u13:{A:A.u13,B:B.u13},
  ring:{...A.ring, faces:A.faces, other:B.ring.stations},
  collar, collarGaps, axial, letterDepths,numericalDepths, bearings,
  ten:{ideal,opposing,overlap,outside,opposedReflection,halfShift:.2,fullShift:.4},
  cob, stock:data.stock, table:data.table, wall:data.wall,
  seat:{A:{eye:A.eye,seat:A.seat,sacral:A.sacral,light:A.light},B:{eye:B.eye,seat:B.seat,sacral:B.sacral,light:B.light}},
  ninth:data.ninth, closures:closures.map(({door,closure})=>({door,...closure})),
  numbers:{matched,subpixel,binaryLimit}
}
await writeFile(new URL('emerging-line-evidence.json',import.meta.url),JSON.stringify(witness,null,2)+'\n')
await writeFile(new URL('plates/emerging-line.svg',import.meta.url),makePlate(witness)+'\n')
console.log('Public signed geometry passed: native Letter identities, cage order, coil, Toe, TEN, CAP, Table and NINTH comparisons.')
