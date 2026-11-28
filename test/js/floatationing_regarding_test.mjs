import assert from "node:assert/strict"
import test from "node:test"
import {railChord, sweepRegarding} from "../../assets/js/workshop/floatationing/inspection.js"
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
