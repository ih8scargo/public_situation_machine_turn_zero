// Finite comparisons on the exported synthetic pair only. No reader of live Cabinet data.
import assert from "node:assert/strict"
import {readFileSync} from "node:fs"
import {createHash} from "node:crypto"

const read = name => JSON.parse(readFileSync(new URL(name, import.meta.url)))
export const source = read("witness.json")
const rail = read("../../../architecture/inspectioning/machine-atlas/third/rail-source.json")
const eps = 1e-9, end = 3*Math.PI
const add = (a,b) => a.map((x,i)=>x+b[i])
const sub = (a,b) => a.map((x,i)=>x-b[i])
const mul = (a,k) => a.map(x=>x*k)
const dot = (a,b) => a.reduce((v,x,i)=>v+x*b[i],0)
const cross = ([x,y,z],[a,b,c]) => [y*c-z*b,z*a-x*c,x*b-y*a]
const norm = a => Math.hypot(...a)
const dist = (a,b) => norm(sub(a,b))
const unit = a => {assert.ok(norm(a)>eps); return mul(a,1/norm(a))}
const mean = p => mul(p.reduce(add),1/p.length)
const basis = [[1,0,0],[0,1,0],[0,0,1]]
const local = (f,v) => f.basis.map(e=>dot(v,e))
const global = (f,v) => f.basis.map((e,i)=>mul(e,v[i])).reduce(add)
const near = (a,b) => assert.ok(dist(a,b)<eps,"signed point mismatch")
const ordered = (a,b) => {assert.equal(a.length,b.length); a.forEach((p,i)=>near(p,b[i]))}

export function proper({basis:[u,v,n]}) {
  for(const e of [u,v,n]) near(unit(e),e)
  near(cross(u,v),n)
}

// The basis arrays contain COLUMNS. There is no fitted translation.
export function align(from,to) {
  proper(from); proper(to)
  const vector = v=>global(to,local(from,v))
  const point = p=>add(to.center,vector(sub(p,from.center)))
  const inverse = q=>add(from.center,global(from,local(to,sub(q,to.center))))
  const columns=basis.map(vector)
  proper({basis:columns})
  return {point,vector,inverse,columns,translation:point([0,0,0])}
}
const origin = {center:[0,0,0],basis}
const chart = align({...origin,center:source.chart.native},{center:source.chart.table,basis:source.chart.basis})

export function face(points) {
  const [a,b]=points, u=unit(sub(b,a)), n=unit(cross(u,sub(points.at(-1),a)))
  const v=cross(n,u), center=mean(points)
  const edges=points.map((p,i)=>{
    const d=sub(points[(i+1)%points.length],p)
    const inward=cross(n,unit(d))
    assert.ok(Math.abs(dot(n,sub(p,a)))<eps && dot(inward,sub(center,p))>eps)
    return {p,inward}
  })
  return {center,basis:[u,v,n],n,edges,points}
}
const depth = (f,p)=>dot(f.n,sub(p,f.center))
const margin = (f,p)=>Math.min(...f.edges.map(e=>dot(e.inward,sub(p,e.p))))
const segment = (f,v,t)=>add(f,mul(v,t))

// Clip the edge of one convex polygon against the other's plane and bounded half-spaces.
// Coplanar overlap includes contained vertices and line crossings, including tangencies.
export function intersection(a,b) {
  const hits=[]
  const keep=p=>{
    if(margin(b,p)>=-eps && margin(a,p)>=-eps && hits.every(q=>dist(q,p)>eps)) hits.push(p)
  }
  function clip(f,g) {
    f.points.forEach((p,i)=>{
      const q=f.points[(i+1)%f.points.length], v=sub(q,p), d=depth(g,p), slope=dot(g.n,v)
      if(Math.abs(d)<eps) keep(p)
      if(Math.abs(slope)>eps) {
        const t=-d/slope
        if(t>=-eps && t<=1+eps) keep(segment(p,v,t))
      } else if(Math.abs(d)<eps) {
        for(const e of g.edges) {
          if(Math.abs(dot(e.inward,v))<eps) continue
          const t=dot(e.inward,sub(e.p,p))/dot(e.inward,v)
          if(t>=-eps && t<=1+eps) keep(segment(p,v,t))
        }
      }
    })
  }
  clip(a,b); clip(b,a)
  const parallel=norm(cross(a.n,b.n))<eps
  return {planes:parallel?(Math.abs(depth(a,b.center))<eps?"coplanar":"parallel"):"crossing",hits}
}

const axis = [mean([source.gallery[0],source.gallery[48]])[0],source.gallery[0][1],source.gallery[0][2]]
const r=source.gallery[0][0]-axis[0], k=(source.gallery.at(-1)[1]-axis[1])/end
export function helix(theta) {
  const c=Math.cos(theta),s=Math.sin(theta)
  const radial=[c,0,s], axial=k*theta
  const point=add(axis,[r*c,axial,r*s])
  return {theta,radial,axial,point,tangent:unit([-r*s,k,r*c])}
}

// Solve n·(p(theta)-center)=0 on the full analytic domain. Partition at
// every derivative zero, then bisect each monotone interval. No chord fitting.
export function roots(f) {
  const [x,y,z]=f.n, amp=r*Math.hypot(x,z)
  const splits=[0,end]
  if(amp>0 && Math.abs(k*y)<=amp) {
    const phi=Math.atan2(-x,z), offset=Math.acos(-k*y/amp)
    for(const sign of [-1,1]) {
      for(let t=phi+sign*offset-2*Math.PI;t<end;t+=2*Math.PI) if(t>0) splits.push(t)
    }
  }
  splits.sort((a,b)=>a-b)
  const d=t=>depth(f,helix(t).point)
  const values=splits.filter(t=>Math.abs(d(t))<eps)
  for(let i=1;i<splits.length;i++) {
    let lo=splits[i-1],hi=splits[i]
    if(d(lo)*d(hi)>=0) continue
    const negative=d(lo)<0
    for(let j=0;j<60;j++) {
      const mid=(lo+hi)/2
      if((d(mid)<0)===negative) lo=mid
      else hi=mid
    }
    values.push((hi+lo)/2)
  }
  return values.sort((a,b)=>a-b).filter((t,i,a)=>!i || t-a[i-1]>eps).map(t=>{
    const h=helix(t), m=margin(f,h.point), slope=dot(f.n,h.tangent)
    return {...h,margin:m,depth:depth(f,h.point),slope,
      direction:Math.abs(slope)<eps?"tangent":slope>0?"minus to plus":"plus to minus",
      finite:m>=-eps}
  })
}

function panels(d) {
  const entries = {reliable:d.reliable,screen:d.screen,seventh:d.seventh,mouth:d.mouth,
    upper:d.squares[0],lower:d.squares[1],...d.triangles,back0:d.seat[0],back1:d.seat[1]}
  for(const c of d.cages) for(const end of ["entry","exit"]) entries[c.id+"/"+end]=c[end]
  return entries
}
const frameInfo=f=>({center:f.center,basis:f.basis})
const axial=[0,1,0]
function compare(p,q) {
  const a=face(p), b=face(q), delta=sub(b.center,a.center)
  const radius=sub(a.center,axis); radius[1]=0
  const radial=norm(radius)>eps?unit(radius):null
  const twist=(x,y)=>({cos:dot(x,y),cross:cross(x,y),signedY:dot(cross(x,y),axial)})
  return {a:frameInfo(a),b:frameInfo(b),delta, axialY:delta[1],
    radial:radial&&dot(delta,radial),circumferential:radial&&dot(delta,cross(radial,axial)),
    normal:twist(a.n,b.n),edge:twist(a.basis[0],b.basis[0]),
    bDepths:q.map(x=>depth(a,x)),...intersection(a,b)}
}

export function validate(w) {
  assert.ok(w.a.term!==w.b.term)
  for(const [i,d] of [w.a,w.b].entries()) {
    assert.equal(d.chart,["A","B"][i])
    assert.equal(d.turn,1-i)
    assert.deepEqual(d.order,Array.from({length:d.extent},(_,j)=>j+1))
    const f=d.road.receivingFrame
    proper(f)
    near(f.center,w.shared.origin)
    near(unit(sub(d.screen[1],d.screen[0])),f.basis[0])
    near(unit(sub(d.screen[3],d.screen[0])),f.basis[1])
    const sign=i?chart.point:p=>p
    ordered(d.screen.map(sign),d.presented.screen)
    ordered(d.seventh.map(sign),d.presented.section)
    near(sign(d.here),d.presented.here)
    assert.equal(d.rail.revision,rail.revision)
    assert.equal(d.rail.count,rail.samples.length)
    near(d.rail.destination.point,rail.samples.at(-1).point)
    for(const [id,vertices] of Object.entries(panels(d))) ordered(vertices,panels(i?source.b:source.a)[id])
  }
  // These are pinned public synthetic data, never a live authorization check.
  assert.equal(createHash("sha256").update(JSON.stringify(w)).digest("hex"),"810ffa2290d5377f2d55e47b66265cd58ab8f7ab0e776d38166dd49eba205645")
}

function endpoint(d,map) {
  const row=rail.samples.at(-1)
  assert.equal(row.id,d.rail.destination.id)
  const destination=map.point(d.rail.destination.point)
  const last=helix(end)
  const displacement=sub(destination,last.point)
  const localRail=rail.samples.map(s=>map.point(s.point))
  const endFace=face(d.seventh.map(map.point))
  const path=localRail.map(p=>({depth:depth(endFace,p),margin:margin(endFace,p)}))
  const intersections=[]
  for(let i=1;i<path.length;i++) {
    const left=path[i-1].depth, right=path[i].depth
    if(left*right>0 || left===right) continue
    const t=left/(left-right)
    const p=segment(localRail[i-1],sub(localRail[i],localRail[i-1]),t)
    intersections.push({before:rail.samples[i-1].id,after:rail.samples[i].id,t,p,margin:margin(endFace,p)})
  }
  return {id:row.id,destination,displacement,distance:norm(displacement),
    direction:unit(displacement),tangent:map.vector(row.tangent),terminal:last.point,
    terminalTangent:last.tangent,tangentDot:dot(last.tangent,map.vector(row.tangent)),
    atVII:path.at(-1),railSegmentsAtVII:intersections,
    receivingAddress:null,entry:null,support:null,exit:null}
}

function trial(map) {
  const ap=panels(source.a), bp=panels(source.b)
  const pairs={}, sections={}, reciprocal=[]
  for(const [id,raw] of Object.entries(bp)) {
    const aa=ap[id], bb=raw.map(map.point)
    ordered(bb.map(map.inverse),raw)
    const pair=compare(aa,bb)
    pairs[id]=pair
    // Independently reverse the order in the visiting chart. A point and
    // a displacement must take different paths through the change of basis.
    const back=compare(raw.map(chart.point),aa.map(map.inverse).map(chart.point))
    const reversePoint=p=>chart.point(map.inverse(p))
    const reverseVector=v=>sub(reversePoint(v),reversePoint([0,0,0]))
    near(back.delta,mul(reverseVector(pair.delta),-1))
    near(back.normal.cross,mul(reverseVector(pair.normal.cross),-1))
    near(back.edge.cross,mul(reverseVector(pair.edge.cross),-1))
    assert.equal(back.planes,pair.planes)
    assert.equal(back.hits.length,pair.hits.length)
    for(const p of pair.hits) assert.ok(back.hits.some(q=>dist(q,reversePoint(p))<eps))
    reciprocal.push({id,delta:back.delta,normal:back.normal.cross,edge:back.edge.cross})
    const f=face(bb), crossings=roots(f)
    const depths=Array.from({length:13},(_,i)=>{
      const p=helix(i*Math.PI/4).point
      return [depth(f,p),margin(f,p)]
    })
    sections[id]={crossings,depths}
  }
  const railEnd=endpoint(source.b,map)
  const translated=sub(railEnd.terminal,railEnd.destination)
  const count=filter=>Object.entries(sections).filter(([name])=>filter(name)).flatMap(([,s])=>s.crossings)
  const caps=count(name=>name.startsWith("inscription"))
  const here=source.b.road.path[0]
  return {columns:map.columns,translation:map.translation,
    hereDelta:sub(map.point(here),source.a.road.path[0]),groundDelta:sub(map.point(source.b.ground),source.a.ground),
    commonLineErrors:source.shared.boundary.map(p=>dist(p,map.point(p))),
    maxCapError:Math.max(...Object.keys(bp).filter(id=>id.startsWith("inscription"))
      .flatMap(id=>bp[id].map((p,i)=>dist(map.point(p),ap[id][i])))),
    planesCrossed:caps.length,finiteCaps:caps.filter(c=>c.finite).length,
    bestCapMargin:caps.length?Math.max(...caps.map(c=>c.margin)):null,
    blockerAtEndpointOnly:{translation:translated,gap:dist(add(railEnd.destination,translated),railEnd.terminal),
      purchaseError:dist(add(map.point(source.shared.origin),translated),source.shared.origin)},
    pairs,sections,reciprocal,railEnd}
}

export function calculate() {
  validate(source)
  const {a,b,gallery,snail}=source
  const same=align(b.road.fromFrame,a.road.fromFrame)
  const receive=align(b.road.receivingFrame,a.road.receivingFrame)
  const nativeRadius=snail.samples[0].point[0]
  const pitch=(snail.samples.at(-1).point[1]-snail.samples[0].point[1])/end
  assert.ok(Math.abs(k-pitch)<eps && r!==nativeRadius)
  const steps=gallery.length-1
  assert.equal(steps+1,snail.samples.length)
  const residuals=gallery.map((p,i)=>{
    const t=end*i/steps,h=helix(t)
    const n=snail.samples[i]
    near(n.point,[nativeRadius*Math.cos(t),snail.samples[0].point[1]+pitch*t,nativeRadius*Math.sin(t)])
    near(n.radial,h.radial)
    near(n.tangent,unit([-nativeRadius*Math.sin(t),pitch,nativeRadius*Math.cos(t)]))
    near(p,h.point)
    near(chart.inverse(chart.point(p)),p)
    return dist(p,h.point)
  })
  const control=endpoint(a,align(origin,origin))
  const transformed=sub(chart.point(control.destination),chart.point(control.terminal))
  near(transformed,chart.vector(control.displacement))
  assert.ok(Math.abs(norm(transformed)-control.distance)<eps)
  rail.samples.forEach(({id,source:[x,y,z],point},i)=>{
    assert.equal(id,"flick-to-approach-v2/"+String(i).padStart(3,"0"))
    near([z+0.4,y+1.31,-x-2.62],point)
    near(chart.inverse(chart.point(point)),point)
  })
  const stations=Array.from({length:13},(_,i)=>{
    const h=helix(i*Math.PI/4)
    return {...h,index:i*steps/12,expressed:chart.point(h.point),nativeAddress:snail.samples[i*steps/12].address,
      placedLength:h.theta*Math.hypot(r,k),materialAssignment:null}
  })
  const here=trial(same),two=trial(receive)
  // A rigid registration preserving the ordered finite purchase fixes its
  // midpoint and the directed line. Rotation about it cannot change height or radius.
  const [start,finish]=source.shared.boundary
  const upright=unit(sub(start,finish))
  const cylindrical=p=>{
    const v=sub(p,source.shared.origin),height=dot(upright,v)
    return {height,radius:norm(sub(v,mul(upright,height)))}
  }
  const terminal=cylindrical(control.terminal), destination=cylindrical(here.railEnd.destination)
  const lowerBound=Math.hypot(terminal.height-destination.height,terminal.radius-destination.radius)
  const reversedBound=Math.hypot(terminal.height+destination.height,terminal.radius-destination.radius)
  const actualCaps=Object.entries(panels(a)).filter(([name])=>name.startsWith("inscription"))
  const aRoots=actualCaps.flatMap(([,vertices])=>roots(face(vertices)))
  assert.equal(aRoots.length,here.planesCrossed)
  assert.ok(aRoots.every(hit=>hit.margin<0))
  return {purchaseConstraint:{upright,terminal,destination,lowerBound,reversedBound},
    issuerCaps:{crossings:aRoots.length,finite:aRoots.filter(c=>c.finite).length},
    scope:"Synthetic comparison only",axis,r,k,end,nativeRadius,pitch,
    maxPlacedResidual:Math.max(...residuals),stations,originalRail:control,
    expressed:{gap:transformed,distance:norm(transformed),columns:chart.columns,translation:chart.translation},
    here,two,registration:null,acquisition:null}
}
