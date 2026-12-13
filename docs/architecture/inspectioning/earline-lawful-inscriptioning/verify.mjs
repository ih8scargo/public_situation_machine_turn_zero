import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {readFileSync} from "node:fs"

const read = name => JSON.parse(readFileSync(new URL(name, import.meta.url), "utf8"))
const git = (...args) => execFileSync("git", args, {encoding: "utf8"}).trimEnd()
const inventory = read("inventory.json")
const geometry = read("native-evidence.json")
const first = read("witness.json")
const successor = read("successor.json")
const pin = ({commit, path, blob}) => assert.equal(git("rev-parse", commit + ":" + path), blob)

pin(inventory.historicalSource)
pin(inventory.priorInventory)
pin(inventory.separateClipperProposal.historicalSource)
pin(inventory.separateClipperProposal.currentPurpose)
for (const group of Object.values(inventory.courses)) {
  for (const source of [...group.existingImplementation, ...group.existingTestSources]) pin(source)
}
const source = git("show", inventory.historicalSource.commit + ":" + inventory.historicalSource.path)
const exactNames = Array.from(source.matchAll(/^## (.+) · `([a-z0-9_-]+)`\s*$/gm))
  .map(([, name, id]) => [id, name])
assert.equal(exactNames.length, 86)
assert.deepEqual(inventory.rows.map(({id, name}) => [id, name]), exactNames)
assert.equal(new Set(exactNames.map(([id]) => id)).size, 86)
for (const row of inventory.rows) {
  assert.ok(inventory.courses[row.currentSourceCourse])
  assert.ok(row.originalIntention && row.humanOperationProposal)
  assert.ok(source.includes(`id="${row.historicalAnchor}"`))
}
assert.equal(inventory.rows.find(row => row.id === "pedal").standing.startsWith("Withdrawn"), true)
assert.ok(inventory.separateClipperProposal.office.startsWith("Join independently authored Strings"))

assert.deepEqual(geometry.here.a, [3, 2.4, -3])
assert.deepEqual(geometry.rail_chart.a, [3, 3, -3])
assert.deepEqual(geometry.seam_middle.a, [3, 2.4, -1])
assert.deepEqual(geometry.seam_endpoints.map(item => item.a), [[1, 2.4, -1], [5, 2.4, -1]])
for (const record of [geometry.here, geometry.rail_chart, geometry.seam_middle, ...geometry.seam_endpoints]) {
  assert.ok(record.inverse_residual < 1e-12)
}
assert.ok(Math.abs(geometry.rail_to_here - 0.6) < 1e-12)
assert.ok(Math.abs(geometry.rail_to_seam - Math.sqrt(4.36)) < 1e-12)
assert.equal(geometry.here_to_seam, 2)
assert.equal(geometry.cages, 25)
assert.deepEqual(geometry.examples.map(item => item.interval), [[0, .04], [.68, .72], [.72, .76]])
assert.ok(geometry.examples.every(item => Math.abs(item.handedness - 1) < 1e-12 &&
  Math.abs(item.transverse_dot) < 1e-12))

assert.equal(first.build, inventory.initialExecutable)
assert.equal(successor.build, inventory.successorExecutable)
assert.equal(first.geometry, successor.geometry)
for (const {served} of [first, successor]) {
  assert.deepEqual(served.map(item => item.viewport), [[1280, 920], [390, 844]])
  assert.ok(served.every(item => item.oneAperture && item.exactNinthReturn &&
    item.exactToyBoxReturn && item.upperOnlyPivotLowerOriginRetained &&
    item.signedDetailsOnElection && item.ordinaryRailOrdinal === "THREE" &&
    !item.held.rememberVisible && !item.held.recoverVisible && !item.pageErrors))
}
assert.ok(successor.served.every(item => item.anonymousPairedPurchaseVisible === false))

const supplement = "6bf0080caaad095a635e1ba100b6ec396f874b02:docs/correspondencing/earline-here-here-there-there-addendum-2026-12-13.md"
const humanSentence = git("show", supplement).split("\n").find(line => line.startsWith("> "))
assert.ok(humanSentence)
assert.ok(readFileSync(new URL("prepositionings.md", import.meta.url), "utf8").includes(humanSentence))
const atlas = read("invariant-localities.json")
pin(atlas.registry)
const registry = JSON.parse(git("show", atlas.registry.commit + ":" + atlas.registry.path))
assert.equal(atlas.registry.revision, registry.currentRevision)
assert.equal(atlas.rows.length, 145)
assert.deepEqual(atlas.rows.map(({id, name}) => [id, name]),
  registry.records.map(row => [row.id, row.canonicalName]))
const assigned = Object.values(atlas.localities).flatMap(locality => locality.invariantIds)
assert.equal(new Set(assigned).size, 145)
assert.deepEqual([...assigned].sort(), atlas.rows.map(row => row.id))
for (const row of atlas.rows) {
  assert.ok(atlas.localities[row.operativeLocality].invariantIds.includes(row.id))
  assert.ok(row.candidateQuietInscription && row.placementCondition && row.registryEntry)
}
const adoptedOffices = registry.inheritanceSuccessions.at(-1).records
assert.equal(atlas.adoptedOffices.length, 14)
assert.deepEqual(atlas.adoptedOffices.map(row => [row.name, row.inheritedCI]),
  adoptedOffices.map(row => [row.office, row.inheritedCI]))
assert.ok(atlas.adoptedOffices.every(row => atlas.localities[row.operativeLocality]))
const actualElevation = Math.atan2(Math.SQRT1_2, 1) * 180 / Math.PI
assert.ok(Math.abs(actualElevation - 35.264389683) < 1e-9)
assert.ok(Math.abs(actualElevation - 45 - (-9.735610317)) < 1e-9)
console.log("Verified 86 inherited offices, exact Human text, 145 invariant and 14 adopted office localities, native reciprocal controls, and both served witnesses.")
