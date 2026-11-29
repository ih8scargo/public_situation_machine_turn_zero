import assert from "node:assert/strict"
import test from "node:test"
import worldRecord from "../../docs/architecture/inspectioning/machine-atlas/source-world.json" with {type: "json"}
import {axleComparison, framingSources} from "../../assets/js/workshop/floatationing/round_zero.js"

const world = {stock: Object.entries(worldRecord.stock).map(([id, {bounds, revision}]) => ({
  id, hash: revision, faces: [bounds],
}))}

test("the axle candidate intersects its upper rear edge, with portal clearance and a separate solid-pan refusal", () => {
  const before = structuredClone(world)
  const joint = axleComparison(world)
  assert.deepEqual(joint.contactedEdge, [3, .94, -3.06])
  assert.ok(joint.edgeEnds[0][0] < joint.contactedEdge[0] && joint.contactedEdge[0] < joint.edgeEnds[1][0])
  assert.ok(Math.abs(joint.margin - .025) < 1e-12)
  assert.ok(joint.panContact)
  assert.ok(joint.planeOnly[0] > joint.edgeEnds[1][0])
  const piece = framingSources(world).find(record => record.id === "axle-edge")
  assert.equal(piece.candidateFaces.length, 4)
  assert.deepEqual(piece.reverse[0].points, [joint.after, joint.room, joint.edge, joint.incoming])
  assert.deepEqual(world, before)
})

test("Framing keeps the rhythm, aperture slices, body and pivot comparisons distinct", () => {
  const records = framingSources(world)
  const record = id => records.find(piece => piece.id === id)
  assert.equal(new Set(records.map(piece => piece.id)).size, records.length)
  assert.deepEqual(record("extent-rhythm").stages.map(stage => stage.extent), [3, 1.5, 3, 1.5, 3, 1.5])
  assert.equal(record("yt-axle").slices.length, 4)
  assert.equal(record("body").pose.length, 19)
  assert.notDeepEqual(record("gimbal").orders[0], record("gimbal").orders[1])
})
