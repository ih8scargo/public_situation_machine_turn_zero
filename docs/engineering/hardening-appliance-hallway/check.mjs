import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {readFileSync} from "node:fs"

const hallway = "docs/engineering/hardening-appliance-hallway"
const register = "docs/engineering/bill-fifteen/thirty-second-compose-menting/constructioning-continuity"
const registerRevision = "f99d1aad0be2154a1a13b295d3d1047adbadd65e"
const requirementsRevision = "93caf75ecd1dca6981ed7a83b95364f9d067280c"
const requirements = "docs/engineering/bill-fourteen/thirtieth-pinning"
const sourceTrees = ["lib", "assets", "priv", "config", "scripts", "test", "mix.exs", "mix.lock"]
const input = (path) => readFileSync(path, "utf8")
const git = (...args) => execFileSync("git", args, {encoding: "utf8", stdio: ["ignore", "pipe", "pipe"]})
const blob = (revision, path) => git("show", `${revision}:${path}`)
const ids = (value) => [...value.matchAll(/^\| \*\*(AC-\d+) ·/gm)].map((match) => match[1])
const changed = (base, head, ...paths) =>
  git("diff", "--name-only", "-z", base, head, "--", ...paths).split("\0").filter(Boolean)
const sourceChanges = (base, head) => changed(base, head, ...sourceTrees)
const present = (value) => typeof value === "string" && value.trim().length > 0
const connectedTypes = new Set(["ordinary-connected", "shell-connected", "workshop-connected"])
const dispositions = new Set(["continuing", "restored", "displaced", "unresolved"])

function commit(value) {
  assert.match(value ?? "", /^[0-9a-f]{40}$/, "Use the full exact Git commit")
  assert.equal(git("rev-parse", "--verify", `${value}^{commit}`).trim(), value, "Expected an exact commit")
  return value
}

function source(ref) {
  assert.ok(ref && present(ref.path), "An exact repository source path is required")
  git("cat-file", "-e", `${commit(ref.commit)}:${ref.path}`)
}

function ancestor(before, after, reason) {
  try {
    git("merge-base", "--is-ancestor", before, after)
  } catch {
    assert.fail(reason)
  }
}

function verifyRegister() {
  const historical = blob(registerRevision, `${register}/register.md`)
  const current = input(`${register}/register.md`)
  const canonical = ids(historical)
  const currentIds = ids(current)
  assert.equal(canonical.length, 54)
  assert.equal(new Set(currentIds).size, currentIds.length, "Repeated AC identifier")
  for (const id of canonical) assert.ok(currentIds.includes(id), `Missing inherited ${id}`)

  const enrolledRows = new Set(current.split("\n").filter((line) => line.startsWith("| **AC-")))
  for (const line of historical.split("\n").filter((row) => row.startsWith("| **AC-"))) {
    assert.ok(enrolledRows.has(line), "Preserve the inherited AC row and append the approved successor record")
  }

  const docket = input(`${register}/sources.md`)
  const historicDocket = blob(registerRevision, `${register}/sources.md`)
  const docketRows = (value) => value.split("\n").filter((line) => line.startsWith("| <a id="))
  const currentDocketRows = new Set(docketRows(docket))
  for (const row of docketRows(historicDocket)) {
    assert.ok(currentDocketRows.has(row), "Preserve the original docket row and append the later authority")
  }
  for (const [, anchor] of current.matchAll(/\]\(sources\.md#([a-z]+\d+)\)/g)) {
    assert.ok(docket.includes(`id="${anchor}"`), `Missing docket reference ${anchor}`)
  }

  const inherited = blob(requirementsRevision, `${requirements}/requirements.csv`)
  assert.equal([...inherited.matchAll(/^"?(VWR|APL|HU)-[A-Z]?\d+"?,/gm)].length, 69)
  assert.equal([...blob(requirementsRevision, `${requirements}/witnesses.md`).matchAll(/^\| \d{2} · /gm)].length, 16)
  const invariants = JSON.parse(blob(registerRevision, "docs/architecture/constitutional-invariants/register.json"))
  assert.equal(invariants.records.length, 145)
  console.log(`Register OK · ${currentIds.length} AC IDs · 69 requirements · 16 witnesses · 145 protected invariants`)
  return new Set(currentIds)
}

function verifyEntry(entry, known) {
  assert.ok(present(entry.office), "State the appointed Constructioning office")
  const base = commit(entry.antecedent)
  source(entry.authority)
  assert.ok(connectedTypes.has(entry.entrance?.kind) && present(entry.entrance.route) &&
    /^\/machine(?:\/|$)/.test(entry.entrance.route) && present(entry.entrance.profile), "Declare the appliance route and launch profile")
  assert.ok(Array.isArray(entry.fitments) && entry.fitments.length, "Declare the affected Register entries")
  const affected = new Set()
  for (const fitment of entry.fitments) {
    assert.ok(known.has(fitment.id) && !affected.has(fitment.id), `Unknown or repeated AC ID: ${fitment.id}`)
    affected.add(fitment.id)
    for (const side of ["producers", "consumers"]) {
      assert.ok(fitment[side]?.length, `${fitment.id}: identify inherited ${side}`)
      for (const path of fitment[side]) source({commit: base, path})
    }
    assert.ok(present(fitment.affordmenting), `${fitment.id}: identify the inherited affordmenting`)
    assert.ok(["carry", "displace", "replace"].includes(fitment.plan), `${fitment.id}: name the plan`)
    if (fitment.plan !== "carry") {
      source(fitment.reappointing)
      assert.ok(present(fitment.successor), `${fitment.id}: identify the successor protection`)
    }
  }
  return affected
}

function verifyReturn(path, head, known, release) {
  const record = JSON.parse(blob(head, path))
  const entryRevision = commit(record.entry.commit)
  assert.ok(record.entry.path.startsWith(`${hallway}/entries/`) && record.entry.path.endsWith(".json"),
    "Use a committed Hallway entry")
  const entry = JSON.parse(blob(entryRevision, record.entry.path))
  const affected = verifyEntry(entry, known)
  const candidate = commit(record.candidate)
  ancestor(entry.antecedent, entryRevision, "The entry must descend from its exact antecedent")
  assert.equal(sourceChanges(entry.antecedent, entryRevision).length, 0, "File the entry before making appliance changes")
  assert.notEqual(entryRevision, candidate, "The entry must precede the candidate")
  ancestor(entryRevision, candidate, "Candidate ancestry omits the prior entry")
  ancestor(candidate, head, "The Return must descend from the executable it qualifies")
  assert.equal(sourceChanges(candidate, head).length, 0, "Appliance source changed after the witnessed candidate")
  assert.ok(["held", "ready"].includes(record.standing), "Name the held or ready Standing")
  if (release) assert.equal(record.standing, "ready", "The Return records a held appliance release")

  const reported = new Set()
  for (const fitment of record.fitments) {
    assert.ok(affected.has(fitment.id) && !reported.has(fitment.id), `Unexpected or repeated Return ID ${fitment.id}`)
    reported.add(fitment.id)
    assert.ok(dispositions.has(fitment.disposition) && present(fitment.account), `${fitment.id}: state its disposition and account`)
    const plan = entry.fitments.find(({id}) => id === fitment.id).plan
    assert.ok(fitment.disposition !== "displaced" || plan !== "carry", `${fitment.id}: displacement was absent from the prior entry`)
    if (record.standing === "ready") assert.notEqual(fitment.disposition, "unresolved", `${fitment.id} remains unresolved`)
  }
  assert.deepEqual(reported, affected, "Return must account for every affected entry")

  const covered = new Set()
  let encompassing = false
  for (const witness of record.witnesses) {
    assert.ok(["passed", "failed", "unexecuted"].includes(witness.result), "State the actual witness result")
    assert.ok(present(witness.account), "Record the witness scope, failure or refusal")
    if (witness.result !== "unexecuted") source(witness.evidence)
    const connected = connectedTypes.has(witness.kind)
    if (connected && record.standing === "ready") {
      assert.notEqual(witness.result, "failed", "A failed connected witness leaves its Return held")
    }
    if (!connected || witness.result !== "passed") continue
    assert.equal(witness.kind, entry.entrance.kind, "Use the declared consumer, including an ordinary entrance for ordinary release")
    assert.equal(witness.route, entry.entrance.route, "Witness route differs from the declared appliance entrance")
    assert.equal(witness.profile, entry.entrance.profile, "Witness launch profile differs from the entry")
    assert.equal(witness.served, candidate, "Served build differs from the declared candidate")
    assert.ok(witness.check?.startsWith("test/browser/"), "Name the actual connected browser check")
    source({commit: candidate, path: witness.check})
    for (const id of witness.covers) {
      assert.ok(affected.has(id), `Unexpected witness coverage ${id}`)
      covered.add(id)
    }
    encompassing ||= witness.encompassing === true
  }
  if (record.standing === "ready") {
    assert.deepEqual(covered, affected, "A ready Return needs connected coverage of every affected ID")
    assert.ok(encompassing, "A ready Return needs an encompassing actual-appliance witness")
  }
  console.log(`Return structurally complete · ${record.standing} · ${candidate} · ${entry.entrance.profile}`)
}

try {
  const known = verifyRegister()
  const [mode = "register", first, second] = process.argv.slice(2)
  if (mode === "entry") verifyEntry(JSON.parse(input(first)), known)
  else if (mode === "return") verifyReturn(first, commit(git("rev-parse", "HEAD").trim()), known, false)
  else if (mode === "range") {
    const base = commit(first)
    const head = commit(second)
    if (sourceChanges(base, head).length) {
      const returns = changed(base, head, `${hallway}/returns`).filter((path) => path.endsWith(".json"))
      assert.ok(returns.length, "An appliance change needs a committed Hallway Return")
      for (const path of returns) verifyReturn(path, head, known, true)
    }
  } else assert.equal(mode, "register", "Use register, entry FILE, return PATH or range BASE HEAD")
} catch (error) {
  console.error(`Hardening Appliance Hallway: ${error.message}`)
  process.exitCode = 1
}
