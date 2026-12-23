import test from "node:test"
import assert from "node:assert/strict"
import {readFileSync} from "node:fs"
import * as s from "../../assets/js/at-rest-scoop.js"

const read = path=>JSON.parse(readFileSync(new URL("../../"+path,import.meta.url)))
const {stock}=read("docs/architecture/inspectioning/machine-atlas/source-world.json")
const civic=read("priv/grounding/eighteenth/civic-registration.json")
const near=(a,b)=>assert.ok(Math.abs(a-b)<1e-9, a+" vs "+b)
const same=(p,q)=>p.forEach((x,i)=>near(x,q[i]))
const distance=(p,q)=>Math.hypot(...p.map((x,i)=>x-q[i]))

test("finite registered stock, full passive radius and Civic adverse intervals",()=>{
  for (const [key,box] of [["seat",s.pan],["seat-back",s.back],["square-axle",s.axle]])
    assert.deepEqual(stock["cb:"+key].bounds,box)
  const {point,paths}=civic.registration.cob
  assert.equal(paths.length,3)
  for (const p of paths.flat()) near(distance(point,p),s.radius)
  const line=civic.card.paths[0]
  assert.equal(line.length,35)
  const at=(i,t)=>line[i].map((x,k)=>x+(line[i+1][k]-x)*t)
  same(at(6,1.38/1.7),[4.35,0,-.88])
  for (const t of [4/9,.5,2/3]) near(s.boxDistance(at(13,t),s.pan),0)
  assert.ok(s.boxDistance(at(13,.5),s.pan)-s.radius<0)
})

test("both oriented cut rectangles, chart order, positive small gauge and narrow refusal",()=>{
  same(s.toB(s.center),[6,2.02,-2.6])
  near(s.throat,2.943950428)
  near(s.halfGap,.140901856)
  for (const [i,face] of s.cuts.entries()) {
    const c=face.corners
    near(distance(c[0],c[1]),.16)
    near(distance(c[1],c[2]),.04)
    for (const p of c) same(s.toA(s.toB(p)),p)
    same(face.nearest(s.cutPoint(.5)),[3+(i?-1:1)*s.halfGap,s.throat,-3])
  }
  near(s.halfGap-s.radius,-.049098144)
  const distanceAt=y=>s.cutDistance([3,y,-3])
  assert.equal(s.overlap(distanceAt,s.throat,2.6,3.3,.12),null)
  for (const [i,y] of s.gapContact.entries()) {
    near(distanceAt(y),s.radius)
    assert.ok(distanceAt(y+(i?1:-1)*1e-6)>s.radius)
  }
  for(let i=0;i<=1000;i++) {
    const p=s.cutPoint(i/1000)
    assert.equal(s.cutDistance(p)<=s.radius,p[1]>=s.gapContact[0]&&p[1]<=s.gapContact[1])
  }
})

test("continuous Pan minimum, protrusion adverse and detached endpoints",()=>{
  same(s.seatPoint(0),[3,.24,-2.35])
  same(s.seatPoint(1),[3,1.49,-3])
  const t=.5+s.critical/Math.PI
  const d=u=>s.boxDistance(s.seatPoint(u),s.pan)
  near(d(t),s.rimDistance)
  near(d(t)-s.radius,.023995413)
  assert.ok(d(t)-s.radius-.025<0)
  assert.ok(s.overlap(d,t,.5,1,.215).every(x=>x>.5&&x<1))
  for(let i=0;i<=1000;i++) {
    const u=i/1000, p=s.seatPoint(u)
    assert.ok(d(u)>=s.rimDistance && p[1]>=.24)
    for(const box of [s.axle,s.back]) assert.ok(s.boxDistance(p,box)>s.radius)
  }
  assert.ok(distance(s.seatPoint(1),s.cutPoint(0))>1)
})

const archive="docs/architecture/inspectioning/machine-atlas/third/conjoint/layering-zero.json"
const {pieces}=read(archive)
const piece=id=>pieces.find(p=>p.id===id)
const binding={
  revision:"7232e717c0185f251ee58904d0aefd6066d33e3a",
  source:"footing:first",
  datum:piece("footing:halfway-bearing").paths[1][0],
  contours:piece("footing:opening").paths
}

// Independent comparison against archived ordered edges. A reciprocal view
// cannot be silently substituted for the A source or change the face winding.
function checkSource({revision,source,datum,contours}) {
  assert.equal(revision,binding.revision)
  assert.equal(source,"footing:first")
  assert.deepEqual(datum,s.center)
  assert.equal(contours.length,2)
  contours.forEach((path,i)=>{
    assert.equal(path.length,5)
    path.forEach((p,k)=>{
      assert.equal(p.length,3)
      same(p,s.cuts[i].corners[k%4])
    })
  })
}

test("archived edges and all 180 finite stock faces bind to the same transferred A source",async()=>{
  const {execFileSync}=await import("node:child_process")
  checkSource({...binding,revision:execFileSync("git",["hash-object",archive],{encoding:"utf8"}).trim()})
  const faces=piece(binding.source).faces
  assert.equal(faces.length,180)
  const winding=[[0,3,2,1],[4,5,6,7],[0,1,5,4],[1,2,6,5],[2,3,7,6],[3,0,4,7]]
  for (let i=1;i<31;i++) {
    const v=[...s.section(i).corners,...s.section(i+1).corners]
    winding.forEach((ids,j)=>ids.forEach((k,n)=>same(faces[6*(i-1)+j][n],v[k])))
  }
  const [a,b]=binding.contours
  for(const change of [{revision:"stale"},{source:"footing:blocked"},{datum:null},
    {contours:[a.slice(1),b]},{contours:[b,a]},{contours:[a.map(s.toB),b.map(s.toB)]}])
    assert.throws(()=>checkSource({...binding,...change}))
})

test("no other retained cell can precede or extend the centered contact interval",()=>{
  const faces=piece("footing:first").faces
  for (let i=0;i<30;i++) {
    const vertices=faces.slice(6*i,6*i+6).flat()
    if (i!==0 && i!==29) {
      const gaps=[0,2].map(k=>{
        const values=vertices.map(p=>p[k]-s.center[k])
        return Math.max(0,Math.min(...values),-Math.max(...values))
      })
      assert.ok(Math.hypot(...gaps)>s.radius)
      continue
    }
    // Supporting planes at entry and exit separate each complete adjacent
    // cell (even its convex hull) from all earlier and later sphere centers.
    for (const [j,y] of s.gapContact.entries()) {
      const p=[3,y,-3]
      const q=s.cuts[i===0?0:1].nearest(p)
      near(distance(q,p),s.radius)
      assert.ok(j===0?q[1]>y:q[1]<y)
      for (const v of vertices)
        assert.ok(q.reduce((sum,x,k)=>sum+(x-p[k])*(v[k]-x),0)>=-1e-12)
    }
  }
})

test("XXVI A28 detached comparison keeps Cushion and upright fixed",()=>{
  // 05707ba8 · cr173-scoop.json · cushion.cushionTrial. No mounted input.
  const cushion=[[2.66,1.1,-3.34],[3.34,1.28,-2.66]]
  const angle=Math.atan2(.44,.34)
  const right=a=>[3-.78*Math.cos(a),.84+.78*Math.sin(a),-3]
  const front=s.seatPoint(.5+angle/Math.PI)
  near(s.boxDistance(front,cushion)-s.radius,-.096057551)
  near(s.boxDistance(right(angle),cushion)-s.radius,.033942449)
  const upright=piece("footing:upright").faces.flat()
  const bounds=[Math.min,Math.max].map(fn=>[0,1,2].map(i=>fn(...upright.map(p=>p[i]))))
  const end=right(Math.PI/2)
  same(end,[3,1.62,-3])
  same(s.toB(end),[6,2.02,-1.22])
  near(s.boxDistance(end,bounds)-s.radius,.01)
  near(end[1]-s.radius-cushion[1][1],.15)
  assert.ok(end[1]<s.gapContact[0])
})
