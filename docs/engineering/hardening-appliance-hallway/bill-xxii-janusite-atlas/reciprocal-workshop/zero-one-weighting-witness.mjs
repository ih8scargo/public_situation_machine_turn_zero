import assert from "node:assert/strict"
import { execFileSync } from "node:child_process"
import { fileURLToPath } from "node:url"

const root = fileURLToPath(new URL("../../../../../", import.meta.url))
const gobbs = "29813049c1ef443017b5a762a02e11209e312f31"
const roadReturn = "f82c25498a046e55b761070ff2bb5eb1f39c30a0"
const billXVI = "e9c17c814b545384e4ae55fbd54d45a620de0997"
const centeredSource = "e72f889ab2df5d3fe1807d4980c928225f186fae"
const hallway = "docs/engineering/hardening-appliance-hallway"

function blob(commit, path) {
  return execFileSync("git", ["show", commit + ":" + path], { cwd: root, encoding: "utf8" })
}

function close(actual, expected) {
  assert.ok(Math.abs(actual - expected) < 1e-12, JSON.stringify({ actual, expected }))
}

function closeArray(actual, expected) {
  assert.equal(actual.length, expected.length)
  actual.forEach((value, index) => close(value, expected[index]))
}

function subtract(a, b) {
  return a.map((value, index) => value - b[index])
}

function dot(a, b) {
  return a.reduce((sum, value, index) => sum + value * b[index], 0)
}

function ordered([dx, dy, dz]) {
  return [dx, dy - dz, Math.SQRT2 * dz]
}

function reciprocalVector([x, y, z]) {
  return [x, z, -y]
}

function inversePoint([x, y, z]) {
  return [x - 3, .4 - z, y - 5.02]
}

function resolve(coefficients, [up, out, across]) {
  const [x, u, o] = coefficients
  return across.map((value, i) => value * x + up[i] * u + out[i] * o)
}

const eighteenth = JSON.parse(blob(gobbs, "priv/grounding/twentieth/twentieth-c-relationings.json"))
const [zero, one, second, third] = eighteenth.paths["c-cage"][0]
const mouth = zero.map((value, i) => (value + one[i] + second[i] + third[i]) / 4)
const edge = subtract(one, zero)
const oneToMouth = subtract(mouth, one)
close(Math.hypot(...edge), .3)
close(Math.hypot(...oneToMouth), Math.sqrt(.045))
closeArray(inversePoint([one[0] + 3, one[2] + 5.02, .4 - one[1]]), one)

const witness = JSON.parse(blob(roadReturn, hallway + "/gobbs-re-stepping-road-oag/verification.json"))
const workshop = JSON.parse(blob(billXVI, hallway + "/oscillationing-gauge/witness.json"))
const [up, out] = workshop.native_directions.A
closeArray(up, [0, 1, 0])
closeArray(out, [0, Math.SQRT1_2, Math.SQRT1_2])
closeArray(ordered(workshop.Eye_to_finished_Table.A_delta), [3, .39, Math.SQRT2])
assert.deepEqual(Object.values(workshop.Table_reference_arcs).map(arc => arc.r), [1, 1.5, 2])
assert.deepEqual(Object.values(workshop.Table_reference_arcs).map(arc => arc.variance), [-.5, 0, .5])

const ticks = witness.connected.readings.find(row => row.input === "pointer").gaugeTicks
const components = ticks.map((row) => {
  // Elixir's realized pose is the original segment origin plus the signed scalar displacement.
  const delta = row.roadPose.tangent.map(value => value * row.realized.displacement)
  const coefficients = ordered(delta)
  closeArray(resolve(coefficients, workshop.native_directions.A), delta)
  closeArray(resolve(coefficients, workshop.native_directions.B), reciprocalVector(delta))
  closeArray(ordered(delta.map(x => -x)), coefficients.map(x => -x))
  assert.equal(row.stationArrival, null)
  assert.equal(row.realized.stop_reached, false)
  return { direction: row.direction, delta, upDot: dot(delta, up), outDot: dot(delta, out), coefficients }
})

const rollingAtZero = witness.road.rolling.filter(row => row.station === 0)
assert.equal(rollingAtZero.length, 2)
for (const row of rollingAtZero) {
  close(row.rolled, row.source_length)
  assert.equal(row.issued, 0)
  assert.equal(row.retained_path_points, 1)
  assert.equal(row.directional_inverse, true)
}
assert.notDeepEqual(rollingAtZero[0].retained_point, rollingAtZero[1].retained_point)

const file = "assets/js/elementary_opening.js"
const native = blob(gobbs, file)
assert.equal(blob("dc240e4bfe4e21a0bb9faaf75564796b52e3bd3d", file), native)
const { treadmillStep, treadmillSettings } =
  await import("data:text/javascript;base64," + Buffer.from(native).toString("base64"))

const length = ticks[0].realized.first_stop
close(ticks[1].realized.previous, length)
const course = Object.freeze({ length, stations: Object.freeze([0, length]) })
const dt = 1 / 120
const directed = ["gentle", "working", "strong"]
const candidate = weight => ({
  ...treadmillSettings,
  ...Object.fromEntries(directed.map(command => [command, treadmillSettings[command] / weight]))
})
const run = (state, settings, count, input = "working") => {
  for (let i = 0; i < count; i++) state = treadmillStep(state, course, input, dt, settings)
  return state
}
const nearEndpoint = (start, settings) => {
  const stop = start.reverse ? 0 : length
  let state = start
  for (let i = 1; i <= 600; i++) {
    state = run(state, settings, 1)
    if (state.distance === stop) {
      assert.equal(state.velocity, 0)
      assert.deepEqual(run(state, settings, 1), state)
      return i * dt
    }
  }
  throw Error("native stop not reached in the detached fixture")
}

const signed = JSON.parse(blob(centeredSource, hallway + "/gobbs-cr143-framing/bearings.json"))
const returnLines = [signed.mount.A.collar.there.line, signed.mount.B.collar.there.line]
returnLines.forEach(([from, toward]) => close(Math.hypot(...subtract(toward, from)), 6))
returnLines[1].forEach((point, index) => closeArray(inversePoint(point), returnLines[0][index]))
const returnSnapshot = JSON.stringify(returnLines)
const trials = [false, true].map((reverse, index) => {
  const entering = Object.freeze({ distance: reverse ? length : 0, velocity: 0, reverse, attached: false })
  const baseline = run(entering, treadmillSettings, 180)
  assert.deepEqual(run(entering, candidate(1), 180), baseline)
  close(run(entering, treadmillSettings, 1).distance - entering.distance, ticks[index].realized.displacement)
  const reading = [0.75, 1, 1.25].map(weight => {
    const settings = candidate(weight)
    const firstTick = run(entering, settings, 1)
    const midpoint = run(entering, settings, 180)
    assert.deepEqual(run(entering, settings, 180), midpoint)
    assert.deepEqual(run(entering, settings, 180, "rest"), entering)
    assert.equal(Math.sign(midpoint.velocity), reverse ? -1 : 1)
    const braking = run(midpoint, settings, 240, "brake")
    assert.equal(braking.velocity, 0)
    assert.equal(JSON.stringify(returnLines), returnSnapshot)
    return {
      weight, acceleration: settings.working,
      firstTravel: Math.abs(firstTick.distance - entering.distance),
      travelAfter1_5s: Math.abs(midpoint.distance - entering.distance),
      speedAfter1_5s: Math.abs(midpoint.velocity),
      scalarStopSeconds: nearEndpoint(entering, settings)
    }
  })
  for (const key of ["firstTravel", "travelAfter1_5s", "speedAfter1_5s"]) {
    assert.ok(reading[0][key] > reading[1][key] && reading[1][key] > reading[2][key])
  }
  return { direction: reverse ? "reverse" : "forward", reading }
})

console.log(JSON.stringify({ zero, one, mouth, edge, oneToMouth, components, rollingAtZero, returnLines, trials }, null, 2))
