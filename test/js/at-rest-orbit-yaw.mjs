import assert from "node:assert/strict"
import test from "node:test"
import {comparePivots, orbitOffset, pivotOrbit} from "../../assets/js/at-rest-orbit.js"

const near = (a, b) => a.forEach((coordinate, i) => assert.ok(Math.abs(coordinate - b[i]) < 1e-12))
const length = vector => Math.hypot(...vector)

test("the seated-look and target-orbit comparisons use identical angles about different pivots", () => {
  const view = {center: [6, 3.02, -2], yaw: Math.atan2(1, 3), elevation: -.25, range: 3.4, zoom: 1.2}
  const switched = {...view}
  pivotOrbit(switched, 42, 11, 850, 490)
  const {starting, orbit, fixedEye, yawAxis, elevationAxis} = comparePivots(view, switched)

  assert.deepEqual(orbit.target, view.center)
  assert.deepEqual(fixedEye.eye, starting.eye)
  assert.notDeepEqual(orbit.eye, starting.eye)
  assert.notDeepEqual(fixedEye.target, view.center)
  near(orbit.direction, fixedEye.direction)
  near(orbit.eye, view.center.map((coordinate, i) => coordinate + orbitOffset(switched)[i]))
  near(yawAxis, [0, 1, 0])
  assert.ok(Math.abs(length(elevationAxis) - 1) < 1e-12)
  assert.equal(orbit.range, fixedEye.range)
  assert.equal(orbit.zoom, fixedEye.zoom)
  assert.ok(Math.abs(length(fixedEye.direction) - 1) < 1e-12)
  // The input pose remains the same when providing an observational read.
  assert.deepEqual(view.center, [6, 3.02, -2])
  assert.equal(view.elevation, -.25)
})
