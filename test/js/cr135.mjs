import {test} from "node:test"
import assert from "node:assert/strict"
import {calculate,face,helix,intersection,roots,source,validate} from "../../docs/engineering/hardening-appliance-hallway/gobbs-cr135/witness.mjs"

test("independent material, handedness and current source survive reciprocal reading",()=>{
  validate(source)
  for(const alter of [
    x=>{x.b=structuredClone(x.a)},
    x=>{x.b.cages.reverse()},
    x=>{x.b.cages[0].entry.reverse()},
    x=>{x.b.road.receivingFrame.basis[2]=x.b.road.receivingFrame.basis[2].map(n=>-n)},
    x=>{x.b.road.receivingFrame.center[0]++},
    x=>{x.a.phase.carried++},
    x=>{x.b.term=x.a.term},
    x=>{x.a.order.reverse()},
    x=>{x.a.rail.revision="stale"},
    x=>{x.gallery.push(x.gallery.shift())},
    x=>{delete x.b.presented}
  ]) {
    const updated=structuredClone(source)
    alter(updated)
    assert.throws(()=>validate(updated))
  }
})

test("ordered finite polygons retain coplanar overlap, transverse cut and separated boundaries",()=>{
  const a=face([[0,0,0],[2,0,0],[2,2,0],[0,2,0]])
  const shifted=(dx,dz)=>face(a.points.map(([x,y])=>[x+dx,y,dz]))
  assert.equal(intersection(a,shifted(1,0)).hits.length,4)
  assert.equal(intersection(a,shifted(0,1)).hits.length,0)
  assert.equal(intersection(a,shifted(3,0)).hits.length,0)
  assert.equal(intersection(a,face([[1,-1,-1],[1,3,-1],[1,3,1],[1,-1,1]])).hits.length,2)
})

test("analytic roots include grazing contact and distinguish a finite miss",()=>{
  const [x,y,z]=helix(Math.PI).point
  const panel=dz=>face([[x,y-1,z-1+dz],[x,y+1,z-1+dz],[x,y+1,z+1+dz],[x,y-1,z+1+dz]])
  const first=roots(panel(0))[0]
  assert.ok(first.finite && first.direction==="tangent")
  assert.ok(Math.abs(first.theta-Math.PI)<1e-9)
  assert.ok(roots(panel(3)).every(h=>!h.finite))
})

test("two proper candidates preserve the purchase but fail simultaneous cap and Rail registration",()=>{
  const d=calculate()
  assert.equal(d.registration,null)
  assert.ok(d.purchaseConstraint.lowerBound>0 && d.purchaseConstraint.reversedBound>0)
  assert.ok(Math.abs(d.originalRail.distance-10.295435881981879)<1e-9)
  assert.ok(d.here.maxCapError<1e-9 && d.two.maxCapError>1)
  assert.equal(d.here.pairs.screen.hits.length,2)
  assert.equal(d.two.pairs.screen.planes,"coplanar")
  for(const t of [d.here,d.two]) {
    assert.ok(t.commonLineErrors.every(e=>e<1e-9))
    assert.ok(t.planesCrossed>0 && t.finiteCaps===0 && t.bestCapMargin<0)
    assert.ok(t.railEnd.distance>0 && t.railEnd.atVII.margin<0)
    assert.ok(t.blockerAtEndpointOnly.gap<1e-9 && t.blockerAtEndpointOnly.purchaseError>1)
    for(const panel of Object.values(t.sections)) {
      assert.ok(panel.crossings.every(c=>Math.abs(c.depth)<1e-9))
    }
  }
})
