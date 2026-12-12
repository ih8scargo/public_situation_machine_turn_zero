import assert from "node:assert/strict"
import {execFileSync, spawnSync} from "node:child_process"
import {mkdtempSync, readFileSync, rmSync, writeFileSync} from "node:fs"
import {tmpdir} from "node:os"
import {join} from "node:path"
import test from "node:test"
import {dependencyClosure, registerReadback} from "../../docs/architecture/constitutional-invariants/engineering-round.mjs"

const directory = "docs/architecture/constitutional-invariants"
const source = JSON.parse(readFileSync(directory + "/register.json"))
const proposal = JSON.parse(readFileSync(directory + "/earline-retreading-2026-12-12/proposed-inheritance.json"))
const baseline = "ed022d8fb2aca38362112f00965df7c17d71f17c"

test("adopted inheritance retains the exact affected scope and dependency closure", () => {
  const {affectedInvariants, dependencyClosure: expected} = proposal.inheritanceReadback
  assert.deepEqual(dependencyClosure(source, affectedInvariants), expected)
  assert.equal(expected.length, 137)
  assert.equal(source.records.length, 145)
  assert.throws(() => dependencyClosure(source, ["CI-999"]), /Unregistered CI dependency/)
  assert.throws(() => dependencyClosure(source, ["CI-001", "CI-001"]), /Repeated affected/)
  assert.throws(() => registerReadback("HEAD"), /full Git commit/)
  assert.equal(registerReadback(baseline).blob, proposal.currentRegister.blob)
})

test("a Correspondencing change requires a round Return on the actual event range", t => {
  const repo = execFileSync("git", ["rev-parse", "--show-toplevel"], {encoding: "utf8"}).trim()
  const cwd = mkdtempSync(join(tmpdir(), "invariants-no-return-"))
  t.after(() => rmSync(cwd, {recursive: true, force: true}))
  const git = (...args) => execFileSync("git", args, {cwd, encoding: "utf8", stdio: ["ignore", "pipe", "pipe"]}).trim()
  git("clone", "--shared", "--quiet", repo, ".")
  git("config", "user.name", "Invariants receipt fixture")
  git("config", "user.email", "invariants-fixture@example.invalid")
  const base = git("rev-parse", "HEAD")
  writeFileSync(join(cwd, "docs/correspondencing/unfiled-engineering-round.md"), "# Synthetic Correspondencing handoff\n")
  git("add", "docs/correspondencing/unfiled-engineering-round.md")
  git("commit", "-qm", "Create a synthetic unfiled handoff")
  const verifier = join(repo, directory, "engineering-round.mjs")
  const check = (...args) => spawnSync(process.execPath, [verifier, "range", ...args], {cwd, encoding: "utf8"})
  const tip = git("rev-parse", "HEAD")
  assert.match(check(base, tip).stderr, /including Correspondencing, requires an Invariants Return/)
  assert.match(check("HEAD", tip).stderr, /Use a full Git commit/)
})
