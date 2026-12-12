import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {createHash} from "node:crypto"
import {readFileSync} from "node:fs"
import {fileURLToPath} from "node:url"

import {dependencyClosure} from "../../constitutional-invariants/engineering-round.mjs"

const root = fileURLToPath(new URL("../../../../", import.meta.url))
const git = (...args) => execFileSync("git", args, {cwd: root})
const rev = (...args) => git("rev-parse", ...args).toString().trim()
const data = name => JSON.parse(readFileSync(new URL(name, import.meta.url)))
const sha = value => createHash("sha256").update(value).digest("hex")
const p = data("./overlay.json")
const base = p.adopted
const baseline = JSON.parse(git("show", base.commit + ":" + base.path))
const proposal = JSON.parse(git("show", p.pendingPredecessor.commit + ":" + p.pendingPredecessor.path))
const pending = proposal.constitutionalEnrichments["helical-next"]
const round = data("../../constitutional-invariants/rounds/earline-registry-catchup/entry.json")
const checked = data("./witness.json").builds
const live = data("./browser.json")
const records = new Map(baseline.records.map(row => [row.id, row]))
const phase = "at-rest-stage-one-read"

assert.equal(sha(git("show", base.commit + ":" + base.path)), base.sha256)
assert.equal(baseline.currentRevision, base.revision)
assert.equal(records.size, base.identities)
assert.equal(proposal.revision, p.pendingPredecessor.revision)
assert.equal(Object.keys(pending.records).length, p.pendingPredecessor.retainedRecords)
assert.equal(p.active, false)
assert.equal(p.pendingPredecessor.active, false)
for (const prohibited of ["newIdentities","removedIdentities","newDirectedEdges",
  "removedDirectedEdges","proposedAuthorityOrExpectationActivation"]) assert.deepEqual(p[prohibited], [])

const pinned = [...p.protectedFiles, ...Object.values(p.sources)]
for (const source of pinned) {
  assert.match(source.commit, /^[a-f0-9]{40}$/)
  assert.equal(rev(source.commit + ":" + source.path), source.blob)
}
for (const source of p.protectedFiles) {
  assert.equal(rev("HEAD:" + source.path), source.blob)
  assert.deepEqual(readFileSync(new URL(source.path, "file://" + root)).toString(),
    git("show", source.commit + ":" + source.path).toString())
}
const pastExpectationFiles = git("ls-tree", "-r", "--name-only", base.commit, "--",
  "docs/architecture/constitutional-invariants").toString().trim().split("\n")
  .filter(path => /\/expectations(?:-v\d+)?\.json$/.test(path)).sort()
assert.deepEqual(p.protectedFiles.map(file => file.path)
  .filter(path => /\/expectations(?:-v\d+)?\.json$/.test(path)).sort(), pastExpectationFiles)

const active = new Set(), expectations = new Set(), entryKeys = new Set()
for (const row of p.entries) {
  assert.ok(!entryKeys.has(row.key))
  entryKeys.add(row.key)
  assert.equal(row.runtimeAuthorization, false)
  for (const key of row.expectationKeys) {
    assert.match(key, /^candidate\/standing-build\//)
    assert.ok(!expectations.has(key))
    expectations.add(key)
  }
  for (const id of row.records) {
    assert.ok(records.has(id) && round.affectedInvariants.includes(id))
    active.add(id)
  }
  for (const key of [...row.authority, ...row.evidence]) assert.ok(p.sources[key])
  for (const field of ["proposedInscription","positive","refusal","nextQualification"]) assert.ok(row[field].length > 25)
  for (const path of Object.values(row.comparisonEvidence).flat()) readFileSync(new URL(path, "file://" + root))
}

assert.deepEqual([...active].sort(), Object.keys(p.recordAnchors).sort())
for (const id of active) {
  const original = records.get(id)
  const anchor = p.recordAnchors[id]
  assert.equal(anchor.canonicalName, original.canonicalName)
  assert.equal(anchor.recordDigest, sha(JSON.stringify(original)))
  assert.deepEqual(anchor.retainedSupportingThings, original.supportingThings ?? [])
  assert.deepEqual(anchor.retainedDirectedEdges, original.directedDependencyEdges ?? [])
  assert.deepEqual(anchor.retainedVerification, original.existingVerification ?? original.verification)
  assert.deepEqual(anchor.pendingHelicalKeys, pending.records[id]?.expectationKeys ?? [])
}
assert.deepEqual(dependencyClosure(baseline, [...active]), p.exactOverlayClosure)
assert.deepEqual(dependencyClosure(baseline, round.affectedInvariants), round.dependencyClosure)

for (const input of checked) {
  assert.equal(input.geometry, p.currentExecutable.geometry)
  assert.equal(input.sample_count, 145)
  assert.ok(input.sample_max_inverse < 1e-12)
  assert.ok(input.eye.inside && input.eye.parameter > 0 && !input.light.inside && input.light.parameter > 0)
  assert.ok(input.phase.comparison_survives)
}
const current = checked.at(-1)
const successor = current.confirmed_same_room_successor
assert.ok(checked.slice(0,-1).every(row => row.confirmed_same_room_successor === null))
assert.equal(current.build, p.currentExecutable.commit)
assert.equal(successor.readback.pocket, successor.readback.successor_source)
assert.equal(successor.readback.first, successor.exact_predecessor)
assert.equal(successor.readback.framing_receipts[successor.readback.pocket], false)
assert.notDeepEqual(successor.readback.seatback_receivers[successor.readback.pocket].address,
  successor.authorized_locative_address)
assert.equal(successor.material_receipt, null)
assert.equal(successor.readback.authored_turn, null)
assert.equal(current.helical.native_prepared_count, 17)
assert.ok(current.helical.max_inverse < 1e-12)
assert.equal(current.helical.opening.mounted_boundary, null)
assert.equal(live.evidence.length, 3)
for (const row of live.evidence) {
  assert.equal(row.build, p.currentExecutable.commit)
  assert.equal(row.enter.geometry, p.currentExecutable.geometry)
  assert.equal(row.enter.standing.turn, 0)
  assert.equal(row.phaseRefusal, "unappointed_profile")
  assert.ok(row.exactReturn && row.sent.includes(phase) && row.blocked.length === 0)
}
console.log(`Protected ${base.identities} identities; ${p.entries.length} candidate entries anchor ${active.size} records in ${p.exactOverlayClosure.length} dependencies.`)
