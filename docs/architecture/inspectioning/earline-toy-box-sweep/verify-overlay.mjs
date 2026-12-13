import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {readFileSync} from "node:fs"

const ci = "../../constitutional-invariants/"
const registerPath = "docs/architecture/constitutional-invariants/register.json"
const read = path => JSON.parse(readFileSync(new URL(path, import.meta.url), "utf8"))
const git = (...args) => execFileSync("git", args, {encoding: "utf8"})
const pin = ({commit, path, blob}) => {
  assert.match(commit ?? "", /^[a-f0-9]{40}$/)
  assert.match(blob ?? "", /^[a-f0-9]{40}$/)
  assert.equal(git("rev-parse", commit + ":" + path).trim(), blob)
}
const registry = read(ci + "register.json")
const overlay = read("proposed-overlay.json")
const inventory = read("inventory.json")
const browser = read("browser.json")
const successor = read("successor.json")
const {dependencyClosure} = await import(new URL(ci + "engineering-round.mjs", import.meta.url))

assert.equal(overlay.baseline.path, registerPath)
pin(overlay.baseline)
pin(inventory.inheritedInventory)
assert.equal(git("rev-parse", "HEAD:" + registerPath).trim(), overlay.baseline.blob)
assert.equal(inventory.executable, overlay.baseline.commit)
assert.equal(browser.build, inventory.executable)
assert.equal(registry.records.length, 145)
assert.equal(registry.inheritanceSuccessions.at(-1).records.length, 14)
assert.equal(overlay.officeCount, overlay.proposals.length)
assert.equal(new Set(overlay.proposals.map(item => item.office)).size, overlay.officeCount)
const allIds = new Set(registry.records.map(row => row.id))
for (const item of overlay.proposals) {
  for (const field of ["relationStanding", "candidateChange", "proposedPositiveWitness",
    "proposedAdverseWitness", "migration"]) assert.ok(item[field].trim().length > 0)
  assert.ok(item.dependencies.length > 0 && item.dependencies.every(id => allIds.has(id)))
  assert.ok(item.dependencies.every(id => dependencyClosure(registry, item.dependencies).includes(id)))
  for (const source of [...item.sourceAuthority, ...item.currentEvidence]) pin(source)
}
const source = git("show", inventory.inheritedInventory.commit + ":" + inventory.inheritedInventory.path)
const names = Array.from(source.matchAll(/^## (.+) · `([a-z0-9_-]+)`\s*$/gm))
  .map(([, historicalName, id]) => [id, historicalName])
assert.deepEqual(inventory.rows.map(({id, historicalName}) => [id, historicalName]), names)
assert.equal(names.length, 86)
assert.equal(new Set(inventory.rows.map(({id}) => id)).size, 86)
const groups = new Set(inventory.rows.map(row => row.group))
assert.deepEqual(new Set(Object.keys(inventory.implementationGroups)), groups)
for (const group of Object.values(inventory.implementationGroups)) {
  assert.ok(group.storybookingOffice && group.witnessLimitsAndDependencies)
  assert.ok(group.implementationSources.length && group.witnesses.length)
  for (const item of [...group.implementationSources, ...group.witnesses]) {
    pin({commit: inventory.executable, ...item})
  }
}
for (const {recoveryStanding, anchor} of inventory.rows) {
  assert.ok(inventory.statusMeaning[recoveryStanding])
  assert.ok(source.includes(`id="${anchor}"`))
}
const served = browser.served
assert.deepEqual(served.map(test => test.viewport), [[1280, 920], [390, 844]])
assert.ok(served.every(test =>
  test.exactNinthReturnAndFocus && test.exactToyTablePedalReturn &&
  test.gaugeUnpreparedRefused && test.signedDetailsDeferredUntilElection &&
  test.sounding.gestureAuthorized && test.sounding.aloneTestSignalDb > -55 &&
  test.materialAndLocativeStandingPreserved &&
  test.adverseRenderingErrors.some(error => error.stage === "PRETEND Pedal")))
assert.equal(successor.build, "8c2b314ea5561a92af8418faed06af4f6a9ba247")
assert.equal(successor.geometry, browser.geometry)
assert.deepEqual(successor.served.map(test => test.viewport), served.map(test => test.viewport))
assert.ok(successor.served.every(test =>
  test.independentUpperOnlyPivot && test.materialAndLocativeStandingPreserved &&
  test.exactNinthReturnAndFocus && test.exactToyTablePedalReturn &&
  test.adverseRenderingErrors.some(error =>
    error.stage === "PRETEND Pedal" && error.message.includes("reading 'near'"))))
assert.equal(browser.isolated.workshop.length, 3)
assert.ok(browser.isolated.workshop.every(test => test.pocketingConfirmationHeld && test.replayedAfterReload))
assert.ok(browser.isolated.monitorTwoZeroes.every(test => test.exactReturns === 2 && test.refusedReadSubstitutions === 4))
console.log("Verified 86 inventory identities, 145 inherited CIs, 14 adopted offices, seven proposed connections and scoped browser evidence.")
