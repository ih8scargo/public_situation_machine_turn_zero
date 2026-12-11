import assert from "node:assert/strict"
import {execFileSync, spawnSync} from "node:child_process"
import {mkdirSync, mkdtempSync, rmSync, writeFileSync} from "node:fs"
import {tmpdir} from "node:os"
import {dirname, join} from "node:path"
import {fileURLToPath} from "node:url"
import test from "node:test"

const repo = execFileSync("git", ["rev-parse", "--show-toplevel"], {encoding: "utf8"}).trim()
const checker = fileURLToPath(new URL("./check.mjs", import.meta.url))
const register = "docs/engineering/bill-fifteen/thirty-second-compose-menting/constructioning-continuity"
const hallway = "docs/engineering/hardening-appliance-hallway"

test("the Hallway protects entry ordering and exact connected appliance coverage", (t) => {
  const cwd = mkdtempSync(join(tmpdir(), "psm-hallway-check-"))
  t.after(() => rmSync(cwd, {force: true, recursive: true}))
  const git = (...args) => execFileSync("git", args, {cwd, encoding: "utf8", stdio: ["ignore", "pipe", "pipe"]}).trim()
  git("clone", "--no-checkout", "--shared", repo, ".")
  git("config", "user.email", "hallway-test@example.invalid")
  git("config", "user.name", "Hallway structural fixture")
  git("read-tree", "HEAD")
  git("checkout", "HEAD", "--", register)
  const put = (path, value) => {
    mkdirSync(dirname(join(cwd, path)), {recursive: true})
    writeFileSync(join(cwd, path), typeof value === "string" ? value : JSON.stringify(value, null, 2) + "\n")
    git("add", "--", path)
  }
  const checkpoint = (message) => {
    git("commit", "--no-verify", "-qm", message)
    return git("rev-parse", "HEAD")
  }
  const check = (...args) => spawnSync(process.execPath, [checker, ...args], {cwd, encoding: "utf8"})
  const refuses = (result, reason) => {
    assert.equal(result.status, 1, result.stdout)
    assert.match(result.stderr, reason)
  }
  const harness = "test/browser/hallway-fixture.mjs"
  put(harness, "// Structural fixture only\n")
  const base = checkpoint("Local structural fixture antecedent")
  const entryPath = `${hallway}/entries/fixture.json`
  const returnPath = `${hallway}/returns/fixture.json`
  const evidence = {commit: base, path: harness}
  const route = "/machine/at-rest"
  const profile = "ordinary-fixture"
  const entry = {
    authority: evidence, office: "Structural fixture", antecedent: base,
    entrance: {kind: "ordinary-connected", route, profile},
    fitments: [{id: "AC-02", producers: [harness], consumers: [harness], affordmenting: "Hold and Return", plan: "carry"}]
  }
  put(entryPath, entry)
  const entryRevision = checkpoint("File the fixture entry")
  assert.equal(check("entry", entryPath).status, 0)
  assert.equal(check("range", base, entryRevision).status, 0, "Entry alone can be filed")
  put("assets/hallway-fixture.js", "// Synthetic candidate change\n")
  const candidate = checkpoint("Prepare a synthetic candidate")
  refuses(check("range", base, candidate), /needs a committed Hallway Return/)
  const record = {
    entry: {commit: entryRevision, path: entryPath}, candidate, standing: "ready",
    fitments: [{id: "AC-02", disposition: "continuing", account: "Keep the original office"}],
    witnesses: [{
      kind: "ordinary-connected", result: "passed", served: candidate, route, profile, check: harness,
      evidence, covers: ["AC-02"], encompassing: true, account: "Synthetic structural witness"
    }]
  }

  for (const [label, change, error] of [
    ["unit evidence", (data) => {data.witnesses[0].kind = "unit"}, /needs connected coverage/],
    ["detached evidence", (data) => {data.witnesses[0].kind = "workshop-connected"}, /Use the declared consumer/],
    ["stale executable", (data) => {data.witnesses[0].served = base}, /Served build differs/],
    ["undisclosed displacement", (data) => {data.fitments[0].disposition = "displaced"}, /absent from the prior entry/],
    ["missing encompassing replay", (data) => {data.witnesses[0].encompassing = false}, /needs an encompassing/],
    ["wrong entrance", (data) => {data.witnesses[0].route = "/machine/diorama-at-rest"}, /route differs/],
    ["late entry", (data) => {data.entry.commit = candidate}, /before making appliance changes/],
    ["held release", (data) => {data.standing = "held"}, /records a held appliance release/]
  ]) {
    const variant = structuredClone(record)
    change(variant)
    put(returnPath, variant)
    const head = checkpoint(label)
    refuses(check("range", base, head), error)
    if (label === "held release") assert.equal(check("return", returnPath).status, 0, "Held findings remain publishable")
  }

  put(returnPath, record)
  const ready = checkpoint("Record the connected and encompassing fixture coverage")
  const passed = check("range", base, ready)
  assert.equal(passed.status, 0, passed.stderr)
  assert.match(passed.stdout, /Return structurally complete · ready/)
  put("assets/hallway-fixture.js", "// Source changed after the witness\n")
  const changed = checkpoint("Move the executable past the witness")
  refuses(check("range", base, changed), /source changed after/)

  const historical = git("show", `HEAD:${register}/register.md`)
  put(`${register}/register.md`, historical.replace(/^\| \*\*AC-02 ·.*\n/m, ""))
  refuses(check(), /Missing inherited AC-02/)
})
