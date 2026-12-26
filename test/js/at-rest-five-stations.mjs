import assert from "node:assert/strict"
import {readFileSync} from "node:fs"
import test from "node:test"

import {arcPair, compareArcStations, distance} from "../../docs/architecture/inspectioning/one-working-machine/model.mjs"
import {fountainGaugeGeometry} from "../../docs/architecture/inspectioning/one-working-machine/fountain-geometry.mjs"

const load = path => JSON.parse(readFileSync(new URL(`../../${path}`, import.meta.url)))
const world = load("docs/architecture/inspectioning/machine-atlas/source-world.json")
const register = load("docs/architecture/inspectioning/one-working-machine/register.json")

test("the Motor source retains bounds and all five addresses in either direction", () => {
  const course = arcPair({world}, register)
  const order = [24, 25, 26, 27, 28]
  assert.deepEqual(course.stations, [24, 28])
  assert.deepEqual(course.rows.map(row => row.station), order)
  assert.equal(course.maximum.station, 26)
  assert.deepEqual(course.rows.map(row => Number(row.signedUp.toFixed(4))), [0, 0.0375, 0.05, 0.0375, 0])
  const reference = course.rows.map(row => ({station: row.station, point: row.reference})).reverse()
  const trial = course.rows.map(row => ({station: row.station, point: row.particular})).reverse()
  const back = compareArcStations(reference, trial, course.stations, -1)
  assert.deepEqual(back.rows.map(row => row.station), order.toReversed())
  assert.deepEqual(back.maximum, course.maximum)

  const cases = [
    trial.slice(1),
    trial.toReversed(),
    [trial[0], trial[0], ...trial.slice(2)],
    trial.with(1, {...trial[1], station: 29}),
    trial.with(2, {...trial[2], point: [1, NaN, 0]}),
  ]
  for (const samples of cases) {
    const refused = compareArcStations(reference, samples, course.stations, -1)
    assert.ok(refused.refusal)
    assert.equal(refused.maximum, null)
  }
  assert.ok(arcPair({world}, {...register, deformationTrial: undefined}).refusal)
})

test("the filed OAG uses an unchanged center and preserves radius through the 90° comparison", () => {
  for (const address of [3, 6, 9]) {
    const flat = fountainGaugeGeometry(0, address)
    const raised = fountainGaugeGeometry(90, address)
    const returned = fountainGaugeGeometry(0, address)
    assert.deepEqual(raised.center, flat.center)
    assert.deepEqual(raised.axis, flat.axis)
    assert.equal(raised.station.angle, flat.station.angle)
    assert.ok(Math.abs(distance(raised.center, raised.station.reference) - 1.5) < 1e-9)
    assert.notDeepEqual(raised.station.reference, flat.station.reference)
    assert.deepEqual(returned, flat)
  }
})
