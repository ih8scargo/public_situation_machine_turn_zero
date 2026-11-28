import assert from "node:assert/strict"
import test from "node:test"
import {railChord, railPurchase, sweepRegarding} from "../../assets/js/workshop/floatationing/inspection.js"
import {look, scale} from "../../assets/js/workshop/floatationing/renderer.js"

const open = {section: "open"}
const eye = [0, 0, 3]
const origin = [0, 0, 0]
const blank = {surfaces: []}
const wall = {id: "stock", face: [[.6, -1, 4], [.6, 1, 4], [.6, 1, -4], [.6, -1, -4]], clip: true}
const close = (actual, expected) => assert.ok(Math.abs(actual - expected) < 1e-9)

test("the signed eye sweep admits a prefix and reports the first stock hit", () => {
  const axis = [0, 1, 0]
  const angle = Math.PI / 2
  const positive = sweepRegarding({surfaces: [wall]}, eye, origin, axis, angle)
  assert.equal(positive.obstruction.id, wall.id)
  assert.equal(positive.samples, 4)
  close(positive.eye[0], 3 * Math.sin(positive.angle))
  close(positive.attempted, positive.angle + Math.PI / 72)
  const inverse = sweepRegarding({surfaces: [wall]}, positive.eye, origin, axis, -positive.angle)
  inverse.eye.forEach((coordinate, i) => close(coordinate, eye[i]))
  assert.equal(inverse.obstruction, undefined)

  const otherWay = sweepRegarding({surfaces: [wall]}, eye, origin, axis, -angle)
  assert.equal(otherWay.angle, -angle)
  assert.equal(otherWay.obstruction, undefined)
})

test("the RAIL chord follows the rendered camera and withholds invisible or unresolved directions", () => {
  const view = {geometry: blank, width: 800, height: 800, camera: {...look(eye, origin), aspect: 1}}
  const a = [-.25, 0, 0], b = [.25, .15, 0]
  const ordinary = railChord(view, open, a, b)
  assert.ok(ordinary.direction[0] > 0 && ordinary.direction[1] < 0)
  assert.deepEqual(railChord(view, open, b, a).vector, scale(ordinary.vector, -1))
  const opposed = {...view, camera: {...look([0, 0, -3], origin), aspect: 1}}
  const reversed = railChord(opposed, open, a, b)
  assert.ok(reversed.direction[0] < 0 && reversed.direction[1] < 0)
  assert.match(railChord(view, open, origin, [0, 0, 1]).reason, /end-on/)
  assert.match(railChord(view, open, a, [9, 0, 0]).reason, /outside/)
  assert.match(railChord(view, {section: "slice"}, a, b).reason, /hidden/)
  const occluded = {...view, geometry: {surfaces: [{
    id: "wall", face: [[-1, -1, 1], [1, -1, 1], [1, 1, 1], [-1, 1, 1]],
  }]}}
  assert.match(railChord(occluded, open, a, b).reason, /hidden/)
})

test("a projected RAIL purchase returns the addressed material parameter and rejects departure from the course", () => {
  const view = {geometry: blank, width: 800, height: 800, camera: {...look(eye, origin), aspect: 1}}
  const rail = [
    {id: "start", point: [-.25, 0, 0], distance: 2, tangent: [1, 0, 0], up: [0, 1, 0]},
    {id: "end", point: [.25, 0, 1], distance: 3, tangent: [1, 0, 0], up: [0, 1, 0]},
  ]
  const chord = railChord(view, open, rail[0].point, rail[1].point)
  const midpoint = chord.points[0].map((coordinate, i) => (coordinate + chord.points[1][i]) / 2)
  const result = railPurchase(view, open, rail, 0, midpoint)
  assert.deepEqual(result.pair, ["start", "end"])
  close(result.t, .6)
  close(result.progress, 2.6)
  assert.match(railPurchase(view, open, rail, 0, [midpoint[0], midpoint[1] + 40]).reason, /left/)
})
