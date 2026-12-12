import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {createHash} from "node:crypto"
import {mkdtempSync, readFileSync, rmSync} from "node:fs"
import {join} from "node:path"
import {pathToFileURL} from "node:url"

const directory = "docs/architecture/constitutional-invariants"
const registerPath = directory + "/register.json"
const successionPath = directory + "/restoration-2026-12-12/authority-succession.json"
const exactEntry = "580e0cc7bf594ef5afab0d8baa9d450a03b6133a"
const openingPath = directory + "/rounds/inheritance-gate-restoration/entry.json"
const openingReturn = openingPath.replace(/entry\.json$/, "return.json")
const inheritancePrior = "ed022d8fb2aca38362112f00965df7c17d71f17c"
const assurancePrior = "38c930f53ef2bd72d7fc86ee7577fe62048afa96"
const earlineCommit = "553bfb9a9672a6f0412311213ce7e50f9d52a599"
const crosswalkPath = directory + "/earline-retreading-2026-12-12/proposed-inheritance.json"
const archivedGate = "5b83d0aa985d6df972bfc109fb86b81a57c10ee1"
const inheritedCheckpoint = "885e34efa6288e259414961ed10263298ea3e01a"
const revision = "constitutional-invariants/2026-12-12.1"
const hallway = "docs/engineering/hardening-appliance-hallway/check.mjs"
const lanes = ["hosted", "independent", "local", "ordinary", "protected-archive"]
const roundPath = /^docs\/architecture\/constitutional-invariants\/rounds\/[a-z0-9-]+\/(entry|return)\.json$/

const shell = (program, args, options = {}) =>
  execFileSync(program, args, {encoding: "utf8", stdio: ["ignore", "pipe", "pipe"], ...options})
const git = (...args) => shell("git", args)
const root = git("rev-parse", "--show-toplevel").trim()
const blob = (ref, path) => git("show", ref + ":" + path)
const object = (ref, path) => JSON.parse(blob(ref, path))
const current = path => JSON.parse(readFileSync(join(root, path), "utf8"))
const hash = value => createHash("sha256").update(value).digest("hex")
const exists = value => typeof value === "string" && value.trim().length > 0
const paths = (base, head) => git("diff", "--name-only", "-z", base, head, "--").split("\0").filter(Boolean).sort()
const keys = value => Object.keys(value ?? {}).sort()
const exact = value => {
  assert.match(value ?? "", /^[a-f0-9]{40}$/, "Use a full Git commit")
  assert.equal(git("rev-parse", "--verify", value + "^{commit}").trim(), value)
  return value
}
const ancestry = (base, head) => git("merge-base", "--is-ancestor", exact(base), exact(head))
const head = () => git("rev-parse", "HEAD").trim()
const workingPaths = () => [
  ...git("diff", "--name-only", "-z", "HEAD", "--").split("\0").filter(Boolean),
  ...git("ls-files", "--others", "--exclude-standard", "-z").split("\0").filter(Boolean)
]


export function dependencyClosure(register, affected) {
  assert.ok(Array.isArray(affected) && affected.length > 0, "Declare the affected CI identities")
  assert.equal(new Set(affected).size, affected.length, "Repeated affected CI identity")
  const byId = new Map(register.records.map(item => [item.id, item]))
  const additions = ["Five", "Six", "Seven", "Eight", "Nine"]
    .map(round => register["round" + round + "Coverage"].authorizedDependencyAdditions)
  const remaining = [...affected]
  const inherited = new Set()
  while (remaining.length) {
    const id = remaining.pop()
    const record = byId.get(id)
    assert.ok(record, "Unregistered CI dependency " + id)
    if (inherited.has(id)) continue
    inherited.add(id)
    remaining.push(...record.supportingThings, ...additions.flatMap(rows => rows[id] ?? []))
  }
  return [...inherited].sort()
}

export function registerReadback(commit) {
  const ref = exact(commit)
  const bytes = blob(ref, registerPath)
  return {
    commit: ref,
    blob: git("rev-parse", ref + ":" + registerPath).trim(),
    revision: JSON.parse(bytes).currentRevision ?? "originating-relationings/13"
  }
}

function verifyAuthority(authority) {
  const text = blob(exact(authority.commit), authority.path)
  assert.ok(exists(authority.section) &&
    text.split("\n").some(line => /^#+ /.test(line) && line.replace(/^#+ /, "") === authority.section),
  "Human source heading missing")
  assert.equal(hash(text), authority.sha256, "Human authority digest differs")
}

function protectedPath(path) {
  if (path === ".github/workflows/constitutional-gate.yml" || path === "mix.exs" || path === hallway) return true
  if (!path.startsWith(directory + "/")) return false
  const name = path.slice(directory.length + 1)
  return /^(?:register\.json|round\.json|gate\.md|constructioning-gate\.mjs|engineering-round\.mjs|expectations.*\.json|authority-.*\.json|.+-protection-register\.json|.+-changed-sources\.json|verify-.+|browser-.+|.+-conformity\.mjs|.+-registration\.mjs)$/.test(name) ||
    name === "restoration-2026-12-12/authority-succession.json"
}

function verifyInheritance() {
  const predecessor = object(inheritancePrior, registerPath)
  const proposal = object(earlineCommit, crosswalkPath)
  const receipt = current(successionPath)
  const entry = object(exactEntry, openingPath)
  verifyAuthority(receipt.authority)
  assert.deepEqual(receipt.authority, entry.authority, "Use the exact Human issuance for the restoration")
  assert.deepEqual(receipt.authorizedAssuranceEdits, entry.permittedPaths)
  assert.equal(receipt.predecessor, proposal.gatePinnedRound)
  assert.equal(receipt.successor, revision)
  assert.deepEqual(receipt.inheritedRegister, proposal.currentRegister)
  assert.deepEqual(receipt.historicalGate, {commit: archivedGate, path: directory + "/constructioning-gate.mjs", governingBase: inheritedCheckpoint})
  const prior = receipt.assurancePredecessor
  assert.equal(prior.commit, assurancePrior)
  assert.equal(prior.gateBlob, git("rev-parse", assurancePrior + ":" + directory + "/constructioning-gate.mjs").trim())
  assert.equal(prior.workflowBlob, git("rev-parse", assurancePrior + ":.github/workflows/constitutional-gate.yml").trim())
  assert.equal(hash(blob(inheritancePrior, registerPath)), proposal.registerSHA256)
  assert.equal(readFileSync(join(root, crosswalkPath), "utf8"), blob(earlineCommit, crosswalkPath))
  const {currentRevision, inheritanceSuccessions, ...inherited} = current(registerPath)
  assert.deepEqual(inherited, predecessor, "Inherited protected Invariants changed")
  assert.equal(currentRevision, revision)
  assert.deepEqual(inheritanceSuccessions, [{
    revision,
    priorRegister: proposal.currentRegister,
    protectedGateRound: proposal.gatePinnedRound,
    humanAuthority: receipt.authority,
    authorizedCrosswalk: {
      commit: earlineCommit, path: crosswalkPath, blob: git("rev-parse", earlineCommit + ":" + crosswalkPath).trim()
    },
    newCIIds: proposal.newCIIds,
    affectedInvariants: proposal.inheritanceReadback.affectedInvariants,
    dependencyClosure: proposal.inheritanceReadback.dependencyClosure,
    records: proposal.records
  }], "Authorized inheritance differs from Earline's exact scope")
  assert.deepEqual(dependencyClosure(predecessor, entry.affectedInvariants), entry.dependencyClosure)
  for (const [id, record] of proposal.records.entries()) {
    for (const source of [...record.humanAuthority, ...record.evidence]) {
      assert.equal(git("rev-parse", exact(source.commit) + ":" + source.path).trim(), source.blob,
        "Inheritance source differs at office " + (id + 1))
    }
  }
  const edited = [
    ...git("diff", "--name-only", "-z", assurancePrior, "--").split("\0").filter(Boolean),
    ...workingPaths()
  ]
  const unauthorized = edited.filter(path => protectedPath(path) && !entry.permittedPaths.includes(path))
  assert.deepEqual(unauthorized, [], "Protected assurance edits require a separately adopted Human succession")
  console.log("Constitutional Invariants · " + predecessor.records.length + " inherited records · " +
    proposal.records.length + " adopted offices · " + entry.dependencyClosure.length + " closed dependencies")
}

export function verifyEntry(path, commit = head()) {
  assert.match(path, roundPath, "Use a committed Engineering round entry")
  assert.ok(path.endsWith("/entry.json"))
  const entry = object(exact(commit), path)
  assert.equal(path, directory + "/rounds/" + entry.id + "/entry.json")
  assert.ok(exists(entry.agent) && exists(entry.scope), "Name the Engineering author and scope")
  ancestry(entry.baseline, commit)
  if (commit !== head()) ancestry(commit, head())
  verifyAuthority(entry.authority)
  assert.ok(exists(entry.executable.profile), "Declare the actual executable or read-only witness profile")
  ancestry(entry.executable.commit, entry.baseline)
  ancestry(entry.register.commit, entry.baseline)
  assert.deepEqual(entry.register, registerReadback(entry.register.commit))
  assert.equal(entry.register.blob, registerReadback(entry.baseline).blob, "Read the current register at the actual round baseline")
  assert.deepEqual(entry.dependencyClosure, dependencyClosure(object(entry.register.commit, registerPath), entry.affectedInvariants))
  assert.deepEqual(keys(entry.witnesses), lanes)
  assert.ok(Object.values(entry.witnesses).every(exists), "Scope every applicable Verification lane")
  assert.ok(entry.permittedPaths.includes(path) && entry.permittedPaths.includes(path.replace("entry.json", "return.json")))
  assert.ok(entry.permittedPaths.every(file => exists(file) && !file.startsWith("/") &&
    !file.split("/").includes("..") && !file.endsWith("/")), "Declare exact permitted paths")
  assert.equal(new Set(entry.permittedPaths).size, entry.permittedPaths.length, "Repeated path in round declaration")
  assert.ok(Array.isArray(entry.holds) && entry.holds.every(exists), "Declare the remaining holds")
  if (entry.scope === "Appliance Constructioning") {
    assert.match(entry.hallwayEntry ?? "", /^docs\/engineering\/hardening-appliance-hallway\/entries\/.+\.json$/)
    blob(commit, entry.hallwayEntry)
  }
  return entry
}

export function verifyRoundReturn(path, commit = head()) {
  assert.match(path, roundPath)
  assert.ok(path.endsWith("/return.json"))
  const record = object(exact(commit), path)
  const expectedEntry = path.replace("return.json", "entry.json")
  assert.equal(record.entry.path, expectedEntry)
  ancestry(record.entry.commit, record.candidate)
  ancestry(record.candidate, commit)
  const entry = verifyEntry(expectedEntry, record.entry.commit)
  assert.equal(blob(record.entry.commit, expectedEntry), blob(commit, expectedEntry), "Pre-round entry changed after its declaration")
  const inception = [expectedEntry, ...(entry.hallwayEntry ? [entry.hallwayEntry] : [])].sort()
  assert.deepEqual(paths(entry.baseline, record.entry.commit), inception, "Entry must precede scoped work")
  const changed = paths(entry.baseline, record.candidate)
  assert.deepEqual(record.changedPaths, changed, "Return omits scoped candidate changes")
  const roundPaths = paths(entry.baseline, commit)
  assert.ok(roundPaths.every(file => entry.permittedPaths.includes(file)), "Round changed an undeclared path")
  assert.ok(paths(record.candidate, commit).every(file =>
    file.startsWith("docs/") && /\.(md|json)$/.test(file) && !protectedPath(file)),
  "Operative source changed after the candidate was witnessed")
  assert.equal(record.executable.profile, entry.executable.profile)
  ancestry(record.executable.commit, record.candidate)
  if (entry.scope !== "Appliance Constructioning")
    assert.deepEqual(record.executable, entry.executable, "Read-only profile changed its declared witness")
  assert.deepEqual(record.register, registerReadback(record.candidate))
  assert.deepEqual(record.dependencyClosure, entry.dependencyClosure)
  assert.deepEqual(record.dependencyClosure,
    dependencyClosure(object(record.candidate, registerPath), entry.affectedInvariants))
  assert.deepEqual(keys(record.dispositions), [...entry.affectedInvariants].sort(), "Account for each affected CI")
  for (const row of Object.values(record.dispositions)) {
    assert.ok(["preserved", "integrated", "held"].includes(row.standing) && exists(row.account))
  }
  assert.deepEqual(keys(record.witnesses), lanes)
  for (const witness of Object.values(record.witnesses)) {
    assert.ok(["passed", "failed", "unexecuted", "inapplicable"].includes(witness.result) && exists(witness.account))
    if (["passed", "failed"].includes(witness.result)) {
      ancestry(witness.evidence.commit, commit)
      blob(witness.evidence.commit, witness.evidence.path)
    }
  }
  assert.deepEqual(record.holds, entry.holds, "Release gates require a separate appointment")
  if (entry.hallwayEntry) {
    assert.match(record.hallwayReturn ?? "", /^docs\/engineering\/hardening-appliance-hallway\/returns\/.+\.json$/)
    const hallwayRecord = object(commit, record.hallwayReturn)
    assert.equal(hallwayRecord.entry.path, entry.hallwayEntry)
    assert.equal(hallwayRecord.candidate, record.executable.commit)
  }
  return roundPaths
}

export function verifyRange(base, tip) {
  ancestry(base, tip)
  const changed = paths(base, tip)
  if (!changed.length) return
  const returns = changed.filter(path => roundPath.test(path) && path.endsWith("/return.json"))
  assert.ok(returns.length, "Every Engineering round, including Correspondencing, requires an Invariants Return")
  const covered = new Set(returns.flatMap(path => {
    const filedAt = git("log", "-1", "--format=%H", tip, "--", path).trim()
    return verifyRoundReturn(path, filedAt)
  }))
  assert.deepEqual(changed.filter(path => !covered.has(path)), [], "Changes outside a declared Engineering round")
  const initialAdoption = returns.includes(openingReturn) && !paths(assurancePrior, base).includes(successionPath)
  const authorized = initialAdoption ? object(exactEntry, openingPath).permittedPaths : []
  assert.deepEqual(changed.filter(path => protectedPath(path) && !authorized.includes(path)), [],
    "Changed protected assurance requires independent Human succession")
}

function currentEntryPath() {
  return git("log", "-1", "--diff-filter=A", "--format=", "--name-only", "HEAD", "--",
    ":(glob)" + directory + "/rounds/*/entry.json").trim()
}

function entryReadback(entryPath, explicitCommit) {
  const commit = explicitCommit ?? git("log", "-1", "--diff-filter=A", "--format=%H",
    "HEAD", "--", entryPath).trim()
  const entry = verifyEntry(entryPath, commit)
  const inception = [entryPath, ...(entry.hallwayEntry ? [entry.hallwayEntry] : [])].sort()
  assert.deepEqual(paths(entry.baseline, commit), inception, "Entry must precede scoped work")
  return {entry, commit}
}

function localReadback(entryPath) {
  const {entry, commit} = entryReadback(entryPath)
  const returnPath = entryPath.replace("entry.json", "return.json")
  const filedAt = git("log", "-1", "--diff-filter=A", "--format=%H", "HEAD", "--", returnPath).trim()
  if (filedAt) {
    verifyRoundReturn(returnPath, head())
    assert.deepEqual(workingPaths(), [], "File the next pre-round entry before changing a closed round")
  } else {
    const changed = new Set([...paths(commit, head()), ...workingPaths()])
    assert.deepEqual([...changed].filter(path => !entry.permittedPaths.includes(path)), [],
      "Work lies outside the active pre-round declaration")
  }
}

function historicGate(mode, workspace, env) {
  const scratch = join(workspace, "thirteenth")
  shell("git", ["clone", "--quiet", "--shared", "--no-checkout", root, scratch])
  shell("git", ["switch", "--quiet", "--detach", archivedGate], {cwd: scratch})
  shell(process.execPath, [directory + "/constructioning-gate.mjs", mode, inheritedCheckpoint],
    {cwd: scratch, env, stdio: "inherit"})
}

export function activeGate([mode = "preflight", file, tip] = process.argv.slice(2)) {
  if (mode === "readback") return console.log(JSON.stringify(registerReadback(file ?? head()), null, 2))
  verifyInheritance()
  if (mode === "range" || mode === "release") {
    const candidate = tip ?? head()
    verifyRange(file, candidate)
    if (mode === "release") shell(process.execPath, [hallway, "range", file, candidate], {cwd: root, stdio: "inherit"})
    return
  }
  if (mode === "preflight") {
    const {entry} = entryReadback(file ?? currentEntryPath(), tip)
    console.log("Pre-round Invariants readback passed · " + entry.agent + " · " + entry.dependencyClosure.length + " dependencies")
    return
  }
  if (mode === "receipt" || mode === "postflight") {
    verifyRoundReturn(file ?? openingReturn, tip ?? head())
    console.log("Post-round Invariants readback passed")
    if (mode === "receipt") return
  } else {
    assert.equal(mode, "local", "Choose readback, preflight, local, receipt, postflight or range for the appointed round")
    localReadback(file ?? process.env.PSM_ENGINEERING_ROUND_ENTRY ?? currentEntryPath())
  }
  // Historical browser and numerical lanes create nested detached checkouts.
  // Keep their scratch space on the repository filesystem rather than the host tmpfs.
  const gitDirectory = git("rev-parse", "--absolute-git-dir").trim()
  const workspace = mkdtempSync(join(gitDirectory, "invariants-verification-"))
  const env = {...process.env, TMPDIR: workspace}
  try {
    historicGate(mode, workspace, env)
    shell(process.execPath, [hallway], {cwd: root, env, stdio: "inherit"})
    shell(process.execPath, [directory + "/eighteenth-conformity.mjs", mode], {cwd: root, env, stdio: "inherit"})
  } finally {
    rmSync(workspace, {recursive: true, force: true})
  }
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) activeGate()
