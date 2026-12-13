import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {readFileSync, writeFileSync} from "node:fs"

const executable = "31ed0c90e4cab4352eebc813abe646a7154f5aad"
const directory = "../../constitutional-invariants/"
const register = JSON.parse(readFileSync(new URL(directory + "register.json", import.meta.url)))
const {dependencyClosure} = await import(new URL(directory + "engineering-round.mjs", import.meta.url))
const path = "docs/architecture/constitutional-invariants/register.json"
const git = (...args) => execFileSync("git", args, {encoding: "utf8"}).trim()
const blob = git("rev-parse", executable + ":" + path)
assert.equal(git("rev-parse", "HEAD:" + path), blob)
const ids = register.records.map(row => row.id)
const index = new Map(register.records.map(row => [row.id, row]))
const set = values => [...new Set(values)].sort()
const inheritedAdditions = ["Five", "Six", "Seven", "Eight", "Nine"]
  .map(round => register["round" + round + "Coverage"].authorizedDependencyAdditions)

const direct = new Map(register.records.map(row => [row.id,
  set([...row.supportingThings, ...inheritedAdditions.flatMap(additions => additions[row.id] ?? [])])
]))
for (const [id, edges] of direct) assert.ok(edges.every(target => index.has(target)), id)
const closures = new Map(ids.map(id => [id, dependencyClosure(register, [id])]))
const cycleMembership = []
const visited = new Set()
for (const id of ids) {
  if (visited.has(id)) continue
  const component = closures.get(id).filter(other => closures.get(other).includes(id))
  component.forEach(member => visited.add(member))
  if (component.length > 1 || direct.get(id).includes(id)) cycleMembership.push(component)
}
const openGroups = {
  seatedOrigin: ["CI-001", "CI-002", "CI-003", "CI-005", "CI-006", "CI-011", "CI-012", "CI-014"],
  custody: ["CI-093", "CI-094", "CI-095", "CI-096", "CI-097", "CI-098", "CI-118"],
  gallery: ["CI-039", "CI-040", "CI-052", "CI-055", "CI-056", "CI-057", "CI-058", "CI-059", "CI-060", "CI-062"],
  material: ["CI-025", "CI-050", "CI-051", "CI-070", "CI-072", "CI-082", "CI-088", "CI-107", "CI-132", "CI-133", "CI-139"],
  regarding: ["CI-032", "CI-033", "CI-038", "CI-089", "CI-105", "CI-118", "CI-124", "CI-125"]
}
const inherited = register.inheritanceSuccessions.at(-1)
const mappedOffices = inherited.records.map(row => ({
  office: row.office, inheritedCI: row.inheritedCI, disposition: row.disposition,
  dependencies: row.directRegisterDependencies, nativeProducer: row.nativeProducer, consumer: row.consumer
}))
for (const office of mappedOffices) assert.ok(office.dependencies.every(id => index.has(id)), office.office)
assert.equal(ids.length, 145)
assert.equal(mappedOffices.length, 14)

const rows = register.records.map(row => ({
  id: row.id, name: row.canonicalName, support: direct.get(row.id),
  closure: closures.get(row.id).length, registration: row.dispositions?.registration ?? null,
  executableConsumption: row.dispositions?.executableConsumption ?? null, legacyState: row.state ?? null
}))
const countBy = field => Object.fromEntries(set(rows.map(row => row[field])).map(value =>
  [value, rows.filter(row => row[field] === value).length]))
const result = {
  executable, revision: register.currentRevision, blob,
  counts: {
    canonicalRecords: ids.length, adoptedOffices: mappedOffices.length,
    canonicalSupportEdges: register.records.reduce((n, row) => n + new Set(row.supportingThings).size, 0),
    effectiveSupportEdges: [...direct.values()].reduce((n, edge) => n + edge.length, 0),
    distinctClosureSizes: set([...closures.values()].map(closure => closure.length)).sort((a, b) => a - b),
    explicitSelfEdges: [...direct].filter(([id, edges]) => edges.includes(id)).length,
    cyclicComponents: cycleMembership.length,
    largestCyclicComponent: Math.max(0, ...cycleMembership.map(component => component.length)),
    statusRegistration: countBy("registration"),
    statusExecutableConsumption: countBy("executableConsumption"), legacyState: countBy("legacyState")
  },
  dependencyGroups: Object.fromEntries(Object.entries(openGroups).map(([name, roots]) =>
    [name, {roots, closure: dependencyClosure(register, roots)}])),
  cyclicComponents: cycleMembership, adoptedOffices: mappedOffices, records: rows
}
const encoded = JSON.stringify(result, null, 2) + "\n"
const location = new URL("registry.json", import.meta.url)
if (process.argv.includes("--check")) assert.equal(readFileSync(location, "utf8"), encoded)
else writeFileSync(location, encoded)
console.log(JSON.stringify(result.counts, null, 2))
