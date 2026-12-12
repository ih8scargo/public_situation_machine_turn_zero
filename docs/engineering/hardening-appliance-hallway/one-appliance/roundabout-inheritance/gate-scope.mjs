import assert from "node:assert/strict"
import {spawnSync} from "node:child_process"
import {mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync} from "node:fs"
import {tmpdir} from "node:os"
import {join} from "node:path"

const baseline = "a7013d4217988a146c8712b2249cb013986a843b"
const round = "d327e600748a973a2bc04e70837431d4db496e67"
const earline = "27ef012bb66181ec1409034faaea7bb6c62fe06a"
const ci = "docs/architecture/constitutional-invariants"
const prototype = ci + "/rounds/bill-sixteen-roundabout-inheritance/entry.json"
const probe = ci + "/rounds/bill-gate-scope-fixture"
const fixture = probe + "/comparison.json"
const root = process.cwd()
const sandbox = mkdtempSync(join(tmpdir(), "bill-roundabout-gate."))
const tree = join(sandbox, "source")
const audit = "docs/architecture/inspectioning/earline-inherited-offices"
const gate = ci + "/engineering-round.mjs"

function run(program, args, cwd = tree) {
  const result = spawnSync(program, args, {cwd, encoding: "utf8"})
  if (result.error) throw result.error
  return result
}

function checked(program, args, cwd) {
  const result = run(program, args, cwd)
  assert.equal(result.status, 0, result.stderr || result.stdout)
  return result.stdout.trim()
}

const git = (...args) => checked("git", args)
const write = (file, data) => writeFileSync(join(tree, file), JSON.stringify(data, null, 2) + "\n")
const read = file => JSON.parse(readFileSync(join(tree, file), "utf8"))
const verify = (...args) => run(process.execPath, args)
const commit = message => {
  git("add", "--all")
  git("-c", "user.name=Disposable Verification", "-c", "user.email=fixture@example.invalid", "commit", "--quiet", "-m", message)
  return git("rev-parse", "HEAD")
}

try {
  checked("git", ["clone", "--quiet", "--shared", "--no-checkout", root, tree], root)
  git("checkout", "--quiet", "--detach", baseline)
  assert.equal(verify(gate, "range", "7d90d27a9cff7e50c7de2f1f71a8db3950d051fe", baseline).status, 0)

  const entry = JSON.parse(git("show", round + ":" + prototype))
  entry.id = "bill-gate-scope-fixture"
  entry.scope = "Disposable documentation-only scope comparison"
  entry.permittedPaths = [probe + "/entry.json", probe + "/return.json", fixture]
  mkdirSync(join(tree, probe), {recursive: true})
  write(probe + "/entry.json", entry)
  const declaration = commit("Declare local documentation scope comparison")
  write(fixture, {negativeControl: true, requiredSeatBackBlock: true, observedSeatBackBlock: null})
  const candidate = commit("Use an intentionally contradictory measurement packet")
  const receipt = {
    entry: {path: probe + "/entry.json", commit: declaration}, candidate,
    changedPaths: git("diff", "--name-only", baseline, candidate).split("\n"),
    executable: entry.executable, register: {...entry.register, commit: candidate}, dependencyClosure: entry.dependencyClosure,
    dispositions: Object.fromEntries(entry.affectedInvariants.map(id => [id, {standing:"preserved", account:"Disposable negative packet only"}])),
    witnesses: Object.fromEntries(Object.keys(entry.witnesses).map(lane => [lane, {
      result: lane === "local" ? "passed" : "unexecuted", account: "Intentional controlled metadata comparison",
      ...(lane === "local" ? {evidence: {path: fixture, commit: candidate}} : {})
    }])),
    holds: entry.holds
  }
  write(probe + "/return.json", receipt)
  const filed = commit("Compare structural receipt independently of packet semantics")
  const structural = verify(gate, "range", baseline, filed)
  assert.equal(structural.status, 0, structural.stderr)
  receipt.witnesses.local.evidence.path += ".missing"
  write(probe + "/return.json", receipt)
  const missing = commit("Refuse missing cited file")
  const citation = verify(gate, "receipt", probe + "/return.json", missing)
  assert.notEqual(citation.status, 0)
  assert.match(citation.stderr, /comparison\.json\.missing/)

  git("checkout", "--quiet", "--detach", earline)
  const positive = verify(audit + "/verify.mjs")
  assert.equal(positive.status, 0, positive.stderr)
  const native = read(audit + "/native.json")
  native.candidate.result.charts.A.passage.interval[0] += .2
  write(audit + "/native.json", native)
  const semantic = verify(audit + "/verify.mjs")
  assert.notEqual(semantic.status, 0)
  assert.match(semantic.stderr, /differs from/)
  console.log(JSON.stringify({baseline, earline, adoptedRange: "passed", scopedCitationPresent: "passed",
    missingCitation: "refused", contradictoryMeasurementWithinCitedPacket: "outside structural check",
    earlineSemanticControl: "passed", shiftedHarborBlockByPointTwo: "refused by Earline candidate verifier",
    conclusion: "The structural Gate and the proposed semantic verifier enforce different contracts. No integrated acceptance or adopted Gate defect follows from the documentary scope comparison."}, null, 2))
} finally {
  rmSync(sandbox, {recursive: true, force: true})
}
