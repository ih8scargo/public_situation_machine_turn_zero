import {readFileSync,writeFileSync} from "node:fs"
import assert from "node:assert/strict"
import {coordinates} from "../../../../assets/js/conjoint-regard.js"
const here=f=>new URL(f,import.meta.url)
const read=f=>JSON.parse(readFileSync(here(f)))
const [fresh,back]=read("readback.json")
const [retained,returning]=read("witness.json")
const source=read("../gobbs-cr135/witness.json")
const rail=read("../../../../"+source.a.rail.source).samples
const sub=(a,b)=>a.map((x,i)=>x-b[i])
const dot=(a,b)=>a.reduce((s,x,i)=>s+x*b[i],0)
const norm=a=>Math.hypot(...a)
const unit=a=>a.map(x=>x/norm(a))
const cross=([x,y,z],[u,v,w])=>[y*w-z*v,z*u-x*w,x*v-y*u]
function frame([p,q,,r]){
  const edges=[sub(q,p),sub(r,p)]
  const normal=unit(cross(...edges))
  return {origin:p,edges,normal}
}
function inspect(face){
  const {origin,normal}=frame(face)
  const crossings=[]
  for(let i=1;i<rail.length;i++){
    const a=rail[i-1].point,v=sub(rail[i].point,a)
    const den=dot(v,normal)
    if(Math.abs(den)<1e-9) continue
    const t=dot(sub(origin,a),normal)/den
    if(t<=0||t>1) continue
    const p=a.map((x,j)=>x+t*v[j]),uv=coordinates(face,p)
    crossings.push({end:rail[i].id,t,uv,inside:uv.every(u=>u>1e-9 && u<1-1e-9)})
  }
  return crossings
}
const hits=ps=>ps.filter(p=>p.inside)
const close=(a,b)=>assert.ok(norm(sub(a,b))<1e-9)
const plate=x=>x.display.current
assert.deepEqual(plate(fresh).tunnel.invariant,plate(retained).tunnel.invariant)
assert.deepEqual(plate(back).tunnel.invariant,plate(returning).tunnel.invariant)
assert.deepEqual(plate(fresh).buttoning.vertices,plate(retained).buttoning.vertices)
assert.equal(plate(fresh).tunnel.opened,2)
assert.equal(plate(retained).tunnel.opened,1)
assert.deepEqual(source.a.screen,retained.screen)
for(const [local,other] of [[fresh,back],[retained,returning]]){
  assert.equal(plate(local).paired.twist.applied,false)
  assert.equal(plate(local).paired.letter_phase,null)
  for(const key of ["screen","seventh"]){
    local[key].forEach(([x,y,z],i)=>close([x+3,z+5.02,.4-y],other[key][i]))
  }
  for(const side of [local,other]){
    const p=plate(side)
    assert.equal(p.buttoning.opened,1)
    assert.equal(p.buttoning.second_xt_fit,null)
    assert.equal(p.cloth.points.length,4)
    assert.ok(p.cloth.inverse<1e-9)
    assert.ok(p.buttoning.cap.every(q=>q.margin<0 && Math.abs(q.depth)>1e-9))
    assert.ok(Math.abs(side.through.area-local.through.area)<1e-9)
    assert.ok(side.through.inverse<1e-9)
  }
}
const arms={}
for(const which of ["a","b"]){
  const owner=source[which]
  const faces=owner.cages.flatMap(c=>[c.entry,c.exit])
  const trials=faces.flatMap(inspect)
  const {XT,YT}=owner.triangles
  const triangle=([p,q,r])=>frame([p,q,null,r])
  arms[which]={turn:owner.turn,chart:owner.chart,first:frame(faces[0]),upper:frame(owner.squares[0]),
    XT:triangle(XT),YT:triangle(YT),caps:faces.length,extended:trials.length,finite:hits(trials).length}
}
const compare=({screen,seventh,display,through})=>{
  const {buttoning:o,paired:s}=display.current
  const {origin,normal,edges}=frame(screen)
  const levels=s.receiving.cloth.vertices.map(p=>dot(sub(p,origin),normal))
  return {wall:inspect(o.vertices),screen:inspect(screen),seventh:inspect(seventh),
    cup:s.origin.cup,collar:s.receiving.collar,clothSignedOffsets:levels,
    wallPlaneDepths:o.vertices.map(p=>dot(sub(p,origin),normal)),
    fraction:through.area/norm(cross(...edges))}
}
const evidence={rail:source.a.rail.source,upper:inspect(source.a.squares[0]),arms,
  newAperture:compare(fresh),retained:compare(retained)}
// Try the three independent orders against their actual signed producers.
// No tolerance is used to turn a boundary sample into an interior hit.
for(const [local,other] of [[fresh,back],[retained,returning]]){
  for(const d of [local,other]){
    const {buttoning:o,paired:s,tunnel,clip}=plate(d)
    const [u,v,n]=o.axes
    const expected=frame(o.vertices)
    close(unit(expected.edges[0]),u)
    close(unit(expected.edges[1]),v)
    close(expected.normal,n)
    close(frame(o.vertices.toReversed()).normal,n.map(x=>-x))
    assert.deepEqual(tunnel.screen,d.screen)
    assert.equal(clip.selected_ray,null)
    assert.equal(d.display.stations.filter(t=>t.gallery!==null).length,9)
    assert.equal(d.display.gauge_station_binding,null)
    for(const stock of [s.origin,s.receiving]){
      const [edge]=stock.cloth.edges
      close(unit(edge),stock.tangent)
      assert.ok(Math.abs(norm(edge)-s.length)<1e-9)
      assert.ok(dot(unit(edge).map(x=>-x),stock.tangent)<0)
      close(frame(stock.cloth.vertices).normal,stock.cloth.normal)
    }
    for(const face of [s.cage.from,s.cage.toward]){
      const f=frame(face.vertices)
      close(f.normal,face.normal)
      assert.ok(Math.abs(dot(f.edges[0],f.edges[1]))<1e-9)
      assert.ok(dot(unit(cross(f.edges[1],f.edges[0])),face.normal)<0)
    }
    close(s.twist.trials.positive_midpoint,s.twist.trials.negative_midpoint.map(x=>-x))
    assert.equal(s.twist.hand,null)
  }
}
assert.equal(arms.a.finite,0)
assert.equal(arms.b.finite,0)
for(const d of [evidence.newAperture,evidence.retained]){
  assert.deepEqual(hits(d.wall),[])
  assert.deepEqual(hits(d.screen).map(h=>h.end),[rail[58].id])
  assert.deepEqual(hits(d.seventh).map(h=>h.end),[rail[79].id])
  assert.ok(Math.max(...d.clothSignedOffsets)-Math.min(...d.clothSignedOffsets)<1e-9)
  assert.ok(Math.max(...d.clothSignedOffsets)<0)
}
writeFileSync(here("evidence.json"),JSON.stringify(evidence,null,2)+"\n")
