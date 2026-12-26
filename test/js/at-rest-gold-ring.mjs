import assert from "node:assert/strict"
import test from "node:test"
import {sizeMonitorRing, verifyMonitorRing} from "../../assets/js/at-rest-gold-ring.js"

const measurements = {
  worn:[20, 20.02], wornU:0.02,
  reference:[24, 25], referenceU:0.03,
  px:[96, 96], tolerance:0.2
}

test("Monitor target uses distinct measured scales and refuses clipping", () => {
  const calibration = sizeMonitorRing(measurements, [200, 160])
  assert.ok(Math.abs(calibration.target - 20.01) < 1e-12)
  assert.ok(Math.abs(calibration.sizes[0] - 96 * 20.01 / 24) < 1e-12)
  assert.ok(Math.abs(calibration.sizes[1] - 96 * 20.01 / 25) < 1e-12)
  assert.equal(sizeMonitorRing(measurements, [60, 160]).refusal,
    "The target would clip the finite Monitor area at this display size.")
  assert.match(sizeMonitorRing({...measurements, worn:[20, NaN]}, [200, 160]).refusal, /both worn/)
})

test("Both uncertainty bounds must lie inside the tolerance", () => {
  const calibration = sizeMonitorRing(measurements, [200, 160])
  assert.equal(verifyMonitorRing(calibration, [20, 20.03], [20, 20.02], 0.04).status,
    "Match within the declared tolerance")
  assert.equal(verifyMonitorRing(calibration, [20, 20.03], [20.16, 20.2], 0.04).status,
    "Inconclusive")
  assert.equal(verifyMonitorRing(calibration, [20, 20.03], [20.3, 20.31], 0.04).status,
    "Measured mismatch")
  assert.match(verifyMonitorRing(calibration, [20, NaN], [20, 20], 0.04).refusal, /two independent/)
})
