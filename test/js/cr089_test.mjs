import assert from "node:assert/strict"
import test from "node:test"
import {quarterReading} from "../../assets/js/at-rest-same-material.js"

test("the two /02 boundaries recover independently through both prepared FOUR sections", () => {
  for (const address of [1,2,27]) {
    const q = quarterReading({address, fraction:[(address-1)/27,address/27]},27)
    assert.ok(Math.abs(q.degrees + 16.830565983)<1e-9)
    assert.ok(Math.abs(q.cornerMiss - .002926938)<1e-9)
    assert.ok(q.inverseError < 1e-9)
    for (const branch of [q.here,q.across]) {
      assert.deepEqual(branch.contacts,["monitor"])
      assert.deepEqual(branch.faces.map(face => face.length),[4,4])
      assert.notDeepEqual(...branch.faces)
    }
    assert.notDeepEqual(q.here.faces,q.across.faces)
  }
})
test("stale count, wrong order or unreserved occurrence cannot address the prepared arc", () => {
  for (const [address,fraction] of [[1,[.5,0]],[2,[0,.5]],[1,[0,1/3]],[3,[1,1.5]]]) {
    assert.equal(quarterReading({address,fraction},2),null)
  }
})
