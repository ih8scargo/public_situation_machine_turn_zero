import assert from "node:assert/strict"
import test from "node:test"
import {observeCelestial} from "../../assets/celestial-service/celestial-engine.js"

test("celestial worker reads the elected UTC horizon deterministically", () => {
  const observer = {latitude: 0, longitude: 0, utc: "2025-03-20T12:00"}
  const positions = observeCelestial(observer)
  assert.deepEqual(positions, observeCelestial(observer))
  assert.equal(positions.length, 10)
  const sun = positions.find(({body}) => body === "Sun")
  assert.ok(sun.altitude > 85 && sun.altitude <= 90)
  assert.ok(observeCelestial({...observer, utc: "2025-03-20T00:00"})[0].altitude < -85)
  assert.ok(positions.every(({azimuth}) => azimuth >= 0 && azimuth < 360))
})

test("celestial worker refuses missing or normalized coordinates and timestamps", () => {
  const observer = {latitude: 12, longitude: 20, utc: "2025-01-01T00:00"}
  for (const patch of [
    {latitude: null}, {latitude: 91}, {longitude: 181}, {longitude: NaN},
    {utc: "2025-02-31T00:00"}, {utc: "2025-01-01T00:00-05:00"}, {utc: "2200-01-01T00:00"}
  ]) assert.throws(() => observeCelestial({...observer, ...patch}), RangeError)
})
