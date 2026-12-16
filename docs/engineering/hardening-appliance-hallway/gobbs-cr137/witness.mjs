// Re-read the authorized synthetic pair only. No live Cabinet or identity lookup.
import assert from "node:assert/strict"
import {readFileSync,writeFileSync} from "node:fs"
import {createHash} from "node:crypto"
import {pathToFileURL} from "node:url"
import {align,calculate,face,source} from "../gobbs-cr135/witness.mjs"

const file = name=>new URL(name,import.meta.url)
export const stock = JSON.parse(readFileSync(file("bearings.json")))
const eps=1e-9
const sub=(a,b)=>a.map((v,i)=>v-b[i])
const add=(a,b)=>a.map((v,i)=>v+b[i])
const scale=(v,s)=>v.map(x=>s*x)
const dot=(a,b)=>a.reduce((s,v,i)=>s+v*b[i],0)
const length=a=>Math.hypot(...a)
const unit=a=>scale(a,1/length(a))
const near=(p,q)=>assert.ok(length(sub(p,q))<eps)
const angle=(a,b)=>Math.acos(dot(unit(a),unit(b)))*180/Math.PI
const identity=[[1,0,0],[0,1,0],[0,0,1]]
const B = align({center:source.chart.native,basis:identity},{center:source.chart.table,basis:source.chart.basis})
const measure=(p,q)=>{
  const v=sub(q,p), [x,y,z]=v
  return {from:p,toward:q,vector:v,length:length(v),run:Math.hypot(x,z),
    elevation:Math.atan2(y,Math.hypot(x,z))*180/Math.PI,azimuth:Math.atan2(z,x)*180/Math.PI}
}

// Signed intersections of finite *segments*, separate from the analytic helix ledger.
function cut(f,{from,vector}) {
  const denominator=dot(f.n,vector), depth=dot(f.n,sub(f.center,from))
  if(Math.abs(denominator)<eps) return {parallel:true,coplanar:Math.abs(depth)<eps,hit:null}
  const t=depth/denominator, p=add(from,scale(vector,t))
  const margin=Math.min(...f.edges.map(e=>dot(e.inward,sub(p,e.p))))
  return {t,p,margin,hit:t>=-eps && t<=1+eps && margin>=-eps}
}
function faces(s) {
  const caps = s.cages.flatMap(c=>["entry","exit"].map(end=>[c.id+"/"+end,c[end]]))
  return {here:s.reliable,screen:s.screen,seventh:s.seventh,mouth:s.mouth,
    ...s.triangles,upper:s.squares[0],lower:s.squares[1],...Object.fromEntries(caps)}
}
function inspect(s,lines) {
  const registration=align(face(s.reliable),face(stock.here))
  assert.deepEqual(registration.columns,identity)
  near(registration.translation,[0,0,0])
  near(s.triangles.XT[0],stock.pan)
  near(s.triangles.XT[1],stock.sacral)
  near(s.cob,stock.cob[0].at(-1))
  for(const [i,c] of s.cages.entries()) {
    assert.equal(c.id,"inscription-letter-"+(i+1))
    near(c.interval,[i/25,(i+1)/25])
  }
  const sections={}
  for(const [name,points] of Object.entries(faces(s))) {
    const f=face(points.map(registration.point))
    for(const p of points) near(B.inverse(B.point(p)),p)
    const reversed=face([...f.points].reverse())
    near(f.center,reversed.center)
    near(f.n,scale(reversed.n,-1))
    const signed=face(f.points.map(B.point))
    near(B.vector(f.n),signed.n)
    const row={center:f.center,normal:f.n}
    for(const [key,l] of Object.entries(lines)) {
      const h=cut(f,l)
      const reverse=cut(f,measure(l.toward,l.from))
      const chart=cut(signed,measure(B.point(l.from),B.point(l.toward)))
      assert.equal(h.hit,reverse.hit)
      assert.equal(h.hit,chart.hit)
      if(h.p) {
        near(h.p,reverse.p)
        near(h.p,B.inverse(chart.p))
      }
      row[key]=h
    }
    sections[name]=row
  }
  return {turn:s.turn,phase:s.phase,extent:s.extent,sections}
}
function ledger(bytes) {
  const sha256=createHash("sha256").update(bytes).digest("hex")
  assert.equal(sha256,"2b65b9e3cdc9aca359acdf206aae58f63ff06ed51c410c16e107fb321a2e6e81")
  const {generators,optics}=JSON.parse(bytes)
  assert.equal(generators.length,8)
  assert.equal(optics.length,8)
  assert.ok(generators.every(g=>g.interval==="beyond"))
  assert.ok(optics.every(o=>!o.hit.inside))
  return {sha256,intervalMisses:generators.length,uvMisses:optics.length}
}
export function verify(bytes) {
  const d=stock, old=calculate()
  assert.deepEqual(d.gallery,source.gallery)
  assert.equal(d.rail.length,169)
  assert.deepEqual(d.arc,source.snail.samples.map(s=>s.point))
  assert.notEqual(source.a.term,source.b.term)
  assert.deepEqual([source.a.turn,source.b.turn],[1,0])
  const actual=measure(d.gallery[144],d.rail[168])
  const pretend=measure([.5,0,-6.5],[.5,8,1.5])
  for(const [k,l] of Object.entries({actual,pretend})) {
    near(l.from,d[k].from)
    near(l.toward,d[k].toward)
    near(l.vector,d[k].vector)
    near([l.length,l.elevation,l.azimuth],[d[k].extent,d[k].elevation,d[k].azimuth])
    near(B.vector(l.vector),sub(B.point(l.toward),B.point(l.from)))
    near([l.length],[length(B.vector(l.vector))])
    for(const target of ["crossing","wall"]) {
      const h=cut(face(d.four[target]),l)
      near(h.p,d.four[k][target].point)
      assert.equal(h.hit,false)
    }
  }
  assert.ok(d.four.xt_depth<0 && Math.max(...d.four.wall_depths)<0)
  const planes=face(d.four.wall)
  const rims=d.table.map((path,i)=>path.map((p,j)=>{
    const h=cut(planes,measure(d.four.center,p))
    const ref=d.four.rims[i][j]
    near(h.p,ref.point)
    assert.equal(h.margin>0,ref.inside)
    return {t:h.t,margin:h.margin}
  }))
  const lines={actual,pretend}
  const signed={A:inspect(source.a,lines),B:inspect(source.b,lines)}
  const first=old.here.sections["inscription-letter-1/entry"].crossings[0]
  near([first.margin],[-2.542797168])
  const caps=Object.fromEntries(["here","two"].map(k=>{
    const c=old[k]
    assert.equal(c.finiteCaps,0)
    assert.equal(c.planesCrossed,k==="here"?157:143)
    return [k,{crossings:c.planesCrossed,finite:c.finiteCaps,best:c.bestCapMargin,gap:c.railEnd.distance}]
  }))
  const a=actual.vector, b=pretend.vector, axis=unit([1,1,1])
  const rolled=sub(scale(axis,2*dot(axis,a)),a)
  const angles={spatial:angle(a,b),elevation:pretend.elevation-actual.elevation,
    azimuth:pretend.azimuth-actual.azimuth,extent:pretend.length-actual.length,
    afterTerminalRoll:angle(rolled,b),overAcrossToOut:angle([-1,1,0],b)}
  return {lines,angles,signed,rims,caps,lowerBound:old.purchaseConstraint.lowerBound,
    j06:ledger(bytes),mount:source.mounted,receivingRail:d.receiving_rail}
}
if(process.argv[1] && import.meta.url===pathToFileURL(process.argv[1]).href) {
  if(process.argv[3]) assert.deepEqual(JSON.parse(readFileSync(process.argv[3])),source)
  const result=verify(readFileSync(process.argv[2]))
  writeFileSync(file("witness.json"),JSON.stringify(result,null,2)+"\n")
  console.log(result.angles,result.caps)
  for(const [office,s] of Object.entries(result.signed)) for(const line of ["actual","pretend"])
    console.log(office,line,Object.keys(s.sections).filter(k=>s.sections[k][line].hit))
}
