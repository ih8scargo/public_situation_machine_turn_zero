import assert from "node:assert/strict"
import {createHash} from "node:crypto"
import {readFileSync} from "node:fs"
import {spawn, spawnSync} from "node:child_process"
import {once} from "node:events"
import {createInterface} from "node:readline"
import {fileURLToPath} from "node:url"
import {expectation, revision} from "./origin-registration.mjs"

const directory = "docs/architecture/constitutional-invariants/"
const atlas = "docs/architecture/inspectioning/one-working-machine/"
const steering = atlas + "engineering-storybooking/follow-the-material/steering/"
const cwd = fileURLToPath(new URL("../../../", import.meta.url))
const originalAudit = "f1d27a773471343bde78ad93faa342ae1ee287ec"
const originalExpectation = "1fdf152a8668f1a959206d2a98631b84a5e0ec9b0bd5660fe86169ccaa700afc"
const read = path => readFileSync(new URL(path,import.meta.url))
const json = path => JSON.parse(read(path))

function run(program, args, options = {}) {
  const result = spawnSync(program,args,{cwd,encoding:"utf8",...options})
  if (result.error) throw result.error
  return result
}
function git(...args) {
  const result = run("git",args)
  assert.equal(result.status,0,result.stderr)
  return result.stdout
}
const digest = input => createHash("sha256").update(input).digest("hex")
const round = json("round.json")
const mode = process.argv[2] ?? "preflight"
const requestedBase = process.argv[3] ?? round.governingMachineCheckpoint

function preflight() {
  assert.ok(["preflight","local","browser","postflight"].includes(mode),"Choose the applicable Constructioning gate")
  assert.match(requestedBase,/^[a-f0-9]{40}$/,"an exact governing Machine checkpoint is required")
  assert.equal(requestedBase,round.governingMachineCheckpoint,"the pre-Round declaration must identify the actual governing Machine checkpoint")
  git("merge-base","--is-ancestor",requestedBase,"HEAD")
  assert.equal(round.appointedRegister,revision,"the accepted register revision must be declared")
  assert.match(round.appointment,/^[a-f0-9]{64}$/,"pinned Human authority required")
  assert.equal(expectation.predecessor,originalAudit,"appointing predecessor must be retained")
  const expectations = read("expectations.json")
  const prior = run("git",["show",requestedBase+":"+directory+"expectations.json"])
  if (prior.status === 0) {
    assert.equal(digest(expectations),digest(prior.stdout),"independent expectation changed without a separately appointed authority integration")
    for (const path of [directory+"constructioning-gate.mjs",directory+"browser-constitution.mjs",
      directory+"verify-constitution.mjs",".github/workflows/constitutional-gate.yml"]) {
      assert.equal(git("diff","--name-only",requestedBase,"--",path),"","protected assurance mechanism changed: "+path)
    }
  } else {
    assert.equal(requestedBase,originalAudit,"missing prior independent expectation")
    assert.equal(digest(expectations),originalExpectation,"bootstrap independent Human expectation changed")
    assert.equal(round.appointment,expectation.appointment,"bootstrap Human appointment mismatch")
  }
  const recorded = JSON.parse(git("show",originalAudit+":"+directory+"register.json"))
  const invariant = new Map(recorded.records.map(item=>[item.id,item]))
  const frontier = [...round.affectedInvariants]
  assert.ok(frontier.length > 0,"affected CI identities required")
  const closure = new Set()
  while (frontier.length) {
    const id = frontier.pop()
    const item = invariant.get(id)
    assert.ok(item,"unregistered originating dependency "+id)
    if (closure.has(id)) continue
    closure.add(id)
    frontier.push(...item.supportingThings)
  }
  assert.deepEqual([...closure].sort(),round.dependencyClosure,"missing inherited dependency closure")
  const movements = new Set(JSON.parse(git("show",originalAudit+":"+directory+"movements.json")).movements.map(item=>item.id))
  assert.ok(round.movementLaws.length && round.movementLaws.every(id=>movements.has(id)),"unaccounted architectural movement")
  for (const key of ["earlierIdentities","consumingRoutes","fitments"]) assert.ok(round[key].length,"missing "+key)
  assert.ok(round.scope.trim() && Array.isArray(round.departures) && round.departures.length === 0,
    "declared departure requires separately registered Human Appointmenting")
  for (const test of ["preflight","numerical","ordinary-desktop-touch","consumer-mutations","inherited-material","postflight"]) {
    assert.ok(round.verification.includes(test),"mandatory witness removed: "+test)
  }
  for (const when of ["before","after"]) {
    const [file,anchor] = round.circumambulationing[when].split("#")
    const heading = when === "before" ? "Pre-Round Circumambulationing" : "Post-Round Circumambulationing"
    assert.ok(anchor && read(file).includes(heading),"missing "+heading)
  }
  const paths = [...git("diff","--name-only",requestedBase,"--").split("\n"),
    ...git("ls-files","--others","--exclude-standard").split("\n")].filter(Boolean)
  assert.ok(paths.every(path=>round.allowedPaths.some(rule=>rule.endsWith("/") ? path.startsWith(rule) : path===rule)),
    "changed path outside declared round: "+paths.filter(path=>!round.allowedPaths.some(rule=>rule.endsWith("/") ? path.startsWith(rule) : path===rule)).join(", "))
  console.log("Constructioning preflight passed · "+round.id+" · "+closure.size+" originating dependencies")
}
function check(path) {
  const result = run(process.execPath,[path],{stdio:"inherit"})
  assert.equal(result.status,0,"applicable check failed: "+path)
}
async function browserChecks() {
  const server = spawn("python3",[steering+"serve.py","--port","0"],{cwd,stdio:["ignore","pipe","ignore"]})
  try {
    const lines = createInterface({input:server.stdout})
    const [line] = await Promise.race([once(lines,"line"),once(server,"exit").then(([code])=>{
      throw Error("ordinary browser server exited "+code)
    })])
    const url = line.split(" at ").at(-1)
    assert.match(url,/^http:\/\/127\.0\.0\.1:\d+\/$/)
    process.env.STEERING_URL=url
    check(directory+"browser-constitution.mjs")
    check(steering+"browser-embodied.mjs")
  } finally {
    server.kill()
  }
}

preflight()
if (mode === "local" || mode === "postflight") {
  for (const path of [directory+"verify-constitution.mjs",steering+"verify-embodied.mjs",
    steering+"verify-harbor.mjs",atlas+"verify-architecture.mjs",atlas+"verify-architecture-refusals.mjs"]) check(path)
}
if (mode === "browser" || mode === "postflight") await browserChecks()
