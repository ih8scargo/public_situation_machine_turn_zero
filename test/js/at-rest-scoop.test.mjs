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
