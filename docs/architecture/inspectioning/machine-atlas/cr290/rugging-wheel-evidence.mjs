import {strict as assert} from 'node:assert'
import {execFileSync} from 'node:child_process'
import {readFile, writeFile} from 'node:fs/promises'
import {ruggingPlate} from './rugging-wheel.mjs'

const [file, exact] = process.argv.slice(2)
assert(file && exact, 'Supply native capture and exact checkout.')
const raw = JSON.parse(await readFile(file,'utf8'))
assert.equal(execFileSync('git',['rev-parse','HEAD'],{cwd:exact,encoding:'utf8'}).trim(),raw.executable)
const add = (a,b) => a.map((x,i)=>x+b[i])
const sub = (a,b) => a.map((x,i)=>x-b[i])
const scale = (a,f) => a.map((x)=>x*f)
const norm = (a) => Math.hypot(...a)
const dot = (a,b) => a.reduce((sum,v,i)=>sum+v*b[i],0)
const sign = ([x,y,z]) => [x+3,z+5.02,.4-y]
const inverse = ([x,y,z]) => [x-3,.4-z,y-5.02]
const vector = ([x,y,z]) => [x,z,-y]
const near = (a,b) => assert(Math.abs(a-b)<1e-10,`${a} differs from ${b}`)
const same = (a,b) => near(norm(sub(a,b)),0)
const midpoint = (a,b) => scale(add(a,b),.5)
const pairs = (list) => list.slice(0,-1).map((p,i)=>[p,list[i+1]])
const pointsBounds = (pts) => [0,1,2].map((i)=>[Math.min(...pts.map((p)=>p[i])),Math.max(...pts.map((p)=>p[i]))])

const G=raw.ground.center, S=raw.seat, P=raw.sacral, E=raw.eye
same(G,raw.body.foot)
same(raw.body.axial_comparison[1],S)
const middles=pairs(raw.ground.boundary).map(([a,b])=>midpoint(a,b))
const corners=raw.ground.boundary.slice(0,4)
middles.forEach((p)=>near(norm(sub(p,G)),2))
corners.forEach((p)=>near(norm(sub(p,G)),2*Math.SQRT2))
assert.equal(raw.rugging.initial.radius,1.15)
near(raw.land_circle.radius,1.5)
same(raw.land_circle.center,G)
assert.equal(raw.rugging.initial.circle_identity,raw.rugging.seated.circle_identity)
assert.equal(raw.rugging.initial.field_available,false)
assert.equal(raw.rugging.open.field_available,true)
assert.equal(raw.rugging.seated.seating_available,true)
assert.deepEqual(raw.rugging.fixed_before,raw.rugging.fixed_after)
assert.deepEqual(raw.rugging.restore,raw.rugging.seated)
const opening = {
  ...raw.rugging,
  floorClearance: raw.rugging.aperture.center[1]-raw.rugging.aperture.half_size-raw.rugging.open.floor_y,
  direction: [0,0,1],
  groundToOpening:[raw.rugging.initial.ground_start,[0,raw.rugging.open.floor_y,raw.rugging.open.near]],
  fieldContinuation:[[0,raw.rugging.open.floor_y,raw.rugging.open.near],[0,raw.rugging.open.floor_y,raw.rugging.open.far]]
}
near(opening.floorClearance,.85)
const upright = {center:[P[0],P[1],raw.working_seam[0][2]],radius:norm(sub(...raw.working_seam))/2}
const raise = ([x,y,z])=>add(upright.center,[x-G[0],-(z-G[2]),y-G[1]])
const lower = ([x,y,z])=>add(G,[x-upright.center[0],z-upright.center[2],upright.center[1]-y])
near(upright.radius,2)
same(upright.center,[3,1.1,-1])
same(raise(G),upright.center)
middles.forEach((p)=>same(lower(raise(p)),p))
raw.fore.forward.forEach((p)=>assert(norm(sub(p,G))<.09))
const desk = raw.computer.down_under.paths.flat()
const cabinet = {
  point:raw.computer.a.real_pretend.point.native, b:raw.computer.b.real_pretend.point.signed,
  atNine:raw.computer.a.pretend_pretend.point.native, boundaries:pointsBounds(desk),
  radiusMax: Math.max(...desk.map(([x,,z])=>Math.hypot(x-G[0],z-G[2])))
}
assert(cabinet.boundaries[1][0] > 0)
assert(cabinet.radiusMax < 1.15)
same(sign(cabinet.point),cabinet.b)

const [low,high]=raw.stock['cb:seat'].bounds
const orbit = [0,90,180,270,360].map((degrees)=>{
  const theta=degrees*Math.PI/180
  const displacement=sub(P,S)
  const [x,y,z]=displacement
  const point=add(S,[x*Math.cos(theta)+z*Math.sin(theta),y,-x*Math.sin(theta)+z*Math.cos(theta)])
  const aimed=[Math.sin(theta),0,Math.cos(theta)]
  const inStock=([x,y,z])=>x>=low[0]&&x<=high[0]&&y>=low[1]&&y<=high[1]+1e-10&&z>=low[2]&&z<=high[2]
  return {degrees,point,b:sign(point),eye:E,aimed,counter:[0,0,1],onPan:inStock(point),backClearance:point[2]-raw.stock['cb:seat-back'].bounds[1][2]}
})
orbit.forEach((visit)=>{
  near(Math.hypot(visit.point[0]-S[0],visit.point[2]-S[2]),.175)
  same(E,visit.eye); same(visit.point,inverse(visit.b))
  assert(visit.onPan && visit.backClearance>=.165-1e-10)
})
same(orbit[0].point,orbit.at(-1).point)
const revolve = (point, cornerTurns) => {
  const theta=cornerTurns*Math.PI/2
  const [x,y,z]=sub(point,G)
  return add(G,[x*Math.cos(theta)+z*Math.sin(theta),y,-x*Math.sin(theta)+z*Math.cos(theta)])
}
const squareOrbit = [0,1,2,3].map(turns=>{
  const after = corners.map((p)=>revolve(p,turns))
  const returned = after.map((p)=>revolve(p,-turns))
  after.forEach((p,i)=>same(p,corners[(i+turns)%4]))
  returned.forEach((p,i)=>same(p,corners[i]))
  return {degrees:90*turns,corners:after,chartB:after.map(sign),returnResidual:Math.max(...returned.map((p,i)=>norm(sub(p,corners[i]))))}
})

same(raw.body.chord[0],raw.table.structural_table)
same(raw.body.chord[1],raw.cob.point)
near(raw.cob.point[1]-raw.table.structural_table[1],1)
near(raw.cob.point[1]-raw.table.finished_table[1],.98)

const face=raw.wall.face
const opposite=[face.corners[1],face.corners[0],face.corners[3],face.corners[2]]
const oppBasis=[scale(face.basis[0],-1),face.basis[1],scale(face.basis[2],-1)]
const resolve=(c,b,q)=>b.reduce((p,ax,i)=>add(p,scale(ax,q[i])),c)
const flip=([u,v,n])=>[-u,v,-n]
near(face.extent,.9)
for (const p of face.corners) {
  const local=face.basis.map((axis)=>dot(sub(p,face.center),axis))
  same(resolve(face.center,oppBasis,flip(local)),p)
  same(flip(flip(local)),local)
  same(inverse(sign(p)),p)
}
const oldWall = raw.wall
const wall={...oldWall,opposite,oppBasis,centerB:sign(face.center),normalB:vector(face.basis[2])}

const [lo,hi]=raw.eight
const z=raw.partitions.primary_Z
near(hi[0]-lo[0],8)
near(z-lo[2],4)
near(hi[2]-z,4)
const planar = ([s,t])=>[8-s,4-t]
const localFour=[[0,0],[4,0],[4,4],[0,4]]
const otherFour=localFour.map(planar)
otherFour.forEach((p,i)=>same(planar(p),localFour[i]))
same(planar([4,2]),[4,2])
const half = {from:[lo[0],lo[1],lo[2]],other:[lo[0],lo[1],z],seam:z,localFour,otherFour,center:[4,2]}

const [a,,c]=raw.ninth.flat.corners
const flatCenter=midpoint(a,c)
const candidateRadius=Math.min(Math.abs(c[0]-a[0]),Math.abs(c[1]-a[1]))/2
const hub=raw.wheel.endpoints[0]
const hubProjection=[hub[0],hub[1],flatCenter[2]]
const frontX=Math.min(...raw.ninth.aperture[0].map((p)=>p[0]))
const wheel = {
  ...raw.wheel,flatCenter,candidateRadius,hubProjection,
  axis:sub(raw.wheel.endpoints[1],hub),
  gapToOpening:frontX-flatCenter[0]-candidateRadius,
  candidateReceiverDelta:sub(flatCenter,hubProjection),
  uprightMaxY:upright.center[1]+upright.radius,
  uprightClip:Math.min(...raw.ninth.parent.map((p)=>p[1]))-(upright.center[1]-upright.radius),
  uprightToFlatGap:Math.min(...raw.ninth.flat.corners.map((p)=>p[1]))-(upright.center[1]+upright.radius)
}
near(candidateRadius,.37)
const widthRadius=Math.abs(c[0]-a[0])/2
wheel.widthFit={radius:widthRadius,overrun:widthRadius-candidateRadius,
  fraction:2*Math.asin(candidateRadius/widthRadius)/Math.PI,
  edgeX:[-1,1].map((side)=>flatCenter[0]+side*Math.sqrt(widthRadius**2-candidateRadius**2))}
near(widthRadius,.85)
near(wheel.widthFit.overrun,.48)
near(wheel.gapToOpening,.60)
near(wheel.uprightClip,1.30)
near(wheel.uprightToFlatGap,.44)
assert.equal(wheel.mount,null)
assert.equal(wheel.signed_ribbon_to_column,null)
assert.equal(raw.cards.length,10)
assert.equal(new Set(raw.cards.flatMap((card)=>Object.values(card.charts))).size,20)
assert.equal(raw.doors.length,8)
raw.doors.forEach((door)=>{
  same(door.eye,E)
  same(door.camera,raw.table.invariant_camera)
  near(door.inverse,0)
})
const bank=raw.bank.rows[1]
near(bank.up[0],-.03228780701204363)
near(dot(bank.up,bank.tangent),0)
assert(raw.bank.rows[0].up[0]!==bank.up[0])
const inputStops = {keyboard_source:null, tick:null, inverse:null, firstMissing:'Bind the actual authoring control and its accepted semantic edit to the released backward airplane tick under the same TERM.'}
const courses = ['XT first','XT second','YT first','YT second'].map((office,i)=>{
  const before= i%2===0 ? -1.01 : -.99
  const from=[3,2.4,before], toward=[3,2.4,before+.02]
  near(norm(sub(toward,from)),.02)
  return {office,from,toward,b:[sign(from),sign(toward)]}
})
const prior = JSON.parse(await readFile(new URL('emerging-line-evidence.json',import.meta.url),'utf8'))
const bodyEyeMonitor=[E[0],E[1],-1]
const eyeSetback = sub(E,bodyEyeMonitor)
const fromStock = prior.eyeControl.monitor
const eyeRim = prior.eyeControl.literalBar.endpoints.map(([x])=>[x,E[1],E[2]])
const head = prior.eyeControl.head
const axis = sub(eyeRim[1],eyeRim[0])
const t = dot(sub(head,eyeRim[0]),axis)/dot(axis,axis)
const lineFoot=add(eyeRim[0],scale(axis,t))
const endFoot=add(eyeRim[0],scale(axis,Math.max(0,Math.min(1,t))))
const eye={
  nominal:bodyEyeMonitor,stock:fromStock,eye:E,setback:eyeSetback,stockSetback:sub(E,fromStock),
  bSetback:vector(eyeSetback),rim:eyeRim,head,lineMiss:norm(sub(head,lineFoot)),finiteMiss:norm(sub(head,endFoot)),
  olderCHProjection:prior.eyeControl.displacement,closestPoint:endFoot
}
near(norm(eye.setback),2)
near(norm(eye.stockSetback),1.99)
near(eye.finiteMiss,1.1381654258095766)
same(eye.bSetback,[0,-2,0])
const foreDepth=raw.fore.forward[0][2]-G[2]
const foreRoots=[-1,1].map((side)=>G[0]+side*Math.sqrt(4-foreDepth**2))
const wheelClip=[-1,1].map((side)=>upright.center[0]+side*Math.sqrt(upright.radius**2-(.4-upright.center[1])**2))
assert(foreRoots[0]<raw.fore.forward[0][0] && foreRoots[1]>raw.fore.forward[1][0])
near(wheelClip[0],1.12650060048048)
const data={executable:raw.executable,ground:raw.ground,S,P,E,worldZero:raw.world_zero,stock:raw.stock,
  opening,landCircle:raw.land_circle,middles,corners,upright,fore:raw.fore,six:raw.six,cabinet,
  bodied:raw.body,cob:raw.cob,table:raw.table,orbit,squareOrbit,wall,half,wheel,ninth:raw.ninth,bank:raw.bank,
  doors:raw.doors,cards:raw.cards,courses,inputStops,eye,foreRoots,wheelClip,
  fixed:raw.zeroeth}
await writeFile(new URL('rugging-wheel-evidence.json',import.meta.url),JSON.stringify(data,null,2)+'\n')
await writeFile(new URL('plates/rugging-wheel.svg',import.meta.url),ruggingPlate(data)+'\n')
console.log('Signed Rugging, fixed FROM, four Seat trials, reciprocal Wall, floor halves, Wheel preview and banked OFF-AXIS checks passed.')
