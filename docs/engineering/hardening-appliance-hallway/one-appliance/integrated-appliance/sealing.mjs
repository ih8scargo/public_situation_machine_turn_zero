import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {writeFileSync} from "node:fs"

const executable = "3e6096bb5a6f28c104342c34e4809456c4594b80"
const reciprocalReturn = "11643b9aa1a506ec9bdd71df797140e2bce7ad56"
const addendum = "37c049fd798ce9bf1016d5070f3accc5de9d3247"
const archived = (revision, path) => execFileSync("git", ["show", revision + ":" + path], {encoding: "utf8"})
const source = (path, revision = executable) => JSON.parse(archived(revision, path))
const coordinates = "docs/architecture/inspectioning/"
const chart = source("priv/grounding/twentieth/lawful-relationings.json").chart
const rail = source(coordinates + "machine-atlas/third/rail-source.json")
const placed = source(coordinates + "one-working-machine/operating-witness.json")
const stage = source("docs/engineering/hardening-appliance-hallway/view-b-remainders/staging.json", reciprocalReturn)
const register = source("docs/architecture/constitutional-invariants/register.json")
const entries = new Map(register.records.map(row => [row.id, row]))
const subtract = (p, q) => p.map((value, index) => value - q[index])
const dot = (p, q) => p.reduce((sum, value, index) => sum + value * q[index], 0)
const tolerance = 1e-9
const close = (actual, expected) => assert.ok(Math.abs(actual - expected) <= tolerance, `${actual} differs from ${expected}`)
const vector = (actual, expected) => {
  assert.equal(actual.length, expected.length)
  actual.forEach((value, index) => close(value, expected[index]))
}
const worldB = point => chart.table.map((origin, index) =>
  origin + dot(chart.basis.map(axis => axis[index]), subtract(point, chart.native)))
const worldA = point => chart.native.map((origin, index) =>
  origin + dot(chart.basis[index], subtract(point, chart.table)))
const railToGallery = ([x, y, z]) => [z + .4, y + 1.31, -x - 2.62]

assert.equal(entries.get("CI-085").authority.status, "ESTABLISHED")
for (const id of ["CI-086", "CI-091", "CI-135", "CI-136", "CI-139"]) {
  assert.ok(entries.get(id).supportingThings.includes("CI-085"), id)
}
assert.equal(rail.samples.length, 169)
assert.equal(placed.assembly.coil.length, 145)
for (const sample of rail.samples) {
  vector(railToGallery(sample.source), sample.point)
  vector(worldA(worldB(sample.point)), sample.point)
}
const seat = placed.datum.seat
const sampleRows = [24, 96].map(index => {
  const sample = rail.samples[index]
  assert.equal(sample.id, "flick-to-approach-v2/" + String(index).padStart(3, "0"))
  return {
    id: sample.id,
    pointA: sample.point,
    pointB: worldB(sample.point),
    seatDeltaA: subtract(sample.point, seat),
    seatDeltaB: subtract(worldB(sample.point), worldB(seat)),
    developed: sample.distance
  }
})
assert.throws(() => vector(railToGallery([-rail.samples[96].source[0], ...rail.samples[96].source.slice(1)]), rail.samples[96].point))
assert.throws(() => vector(worldA(worldB(sampleRows[0].pointA).map((value, i) => i === 2 ? -value : value)), sampleRows[0].pointA))

const {chord, developed, station} = stage
const residual = developed - chord
const fraction = Math.abs(station) / 5
const allocated = fraction * residual
const remaining = residual - allocated
const resolved = chord + allocated
close(stage.seven.available, residual)
close(stage.seven.particular, allocated)
close(stage.seven.remaining, remaining)
close(stage.seven.three.projected, resolved)
close(stage.seven.four.return, resolved)
close(stage.seven.four.developed - remaining, resolved)
assert.throws(() => close(developed + remaining, resolved))

const pd = archived(executable, "lib/public_situation_machine_turn_zero/architecture/inscription_resolution.ex")
const groups = [...pd.matchAll(/\{"(THE|PUBLIC|SITUATION|MACHINE)", (\d+)\}/g)].slice(0, 4)
assert.deepEqual(groups.map(group => [group[1], Number(group[2])]), [["THE", 0], ["PUBLIC", 3], ["SITUATION", 9], ["MACHINE", 18]])
const letters = groups.map(group => group[1]).join("")
assert.equal(letters.length, 25)
assert.equal(letters.slice(17, 19), "NM")
assert.match(pd, /"angle" => nil,\s*"handedness" => nil/)

const evidence = {
  authority: addendum,
  executable,
  reciprocalReturn,
  rail: {sourceRevision: rail.revision, seat, samples: sampleRows},
  reciprocal: {station, chord, developed, residual, allocated, remaining, resolved},
  sourceInscription: {letters, boundary: 18 / 25},
  contrary: ["reflected Rail source", "wrong reciprocal inverse", "wrong SEVENTH remainder sign"],
  integratedQualification: {
    standing: "INCOMPLETE",
    required: [
      "Exact ordered 26-to-25 extent correspondence on the current Bar",
      "Finite occupied N18–M19 opening and clear forward Projectioning Line",
      "Signed moving half-twist and bend for the approaching Tuple Ship",
      "Consistent finite Cage-to-Gallery mapping and ordinary reversible consumer tied to the exact candidate"
    ]
  }
}
const output = process.argv.slice(2).find(argument => argument !== "--require-integrated")
if (output) writeFileSync(output, JSON.stringify(evidence, null, 2) + "\n")
else process.stdout.write(JSON.stringify(evidence, null, 2) + "\n")
if (process.argv.includes("--require-integrated") && evidence.integratedQualification.standing !== "PASSED") process.exitCode = 1
