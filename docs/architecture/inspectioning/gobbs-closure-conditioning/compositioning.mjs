import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {readFile} from "node:fs/promises"
import {resolve} from "node:path"
import {pathToFileURL} from "node:url"

const checkout = resolve(process.argv[2] ?? ".")
const sha = execFileSync("git", ["rev-parse", "HEAD"], {cwd: checkout, encoding: "utf8"}).trim()
const steering = "docs/architecture/inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering"
const load = name => import(pathToFileURL(resolve(checkout, steering, name)))
const {appoint, choosePocket, comeAboard, fashion, pocket, prepare, sources, start, takeNeedle} =
  await load("model.mjs")
const {acquireFooting, composedAtRest, createInnerPocket, inspectCeiling, qualifyEntry, stageFooting,
  stepFrame, witnessPassage} = await load("restep.mjs")
const {revisionOf} = await load("closure.mjs")
const documents = Object.fromEntries(await Promise.all(Object.entries(sources).map(async ([key, path]) =>
  [key, JSON.parse(await readFile(resolve(checkout, path), "utf8"))])))
const geometry = prepare(documents, {minLevel: -2})
const atRest = composedAtRest(start(), geometry)
const original = pocket(geometry, 0)
const room = appoint(choosePocket(comeAboard(atRest), original), original)

function insert(state, target, text) {
  return acquireFooting(stageFooting(fashion(takeNeedle(state, target), text), geometry))
}

function selected(state) {
  return state.grounding[state.view.pocket]
}

function readFooting(footing) {
  const {id, road, pocket, parent, sourceInterval, extent, localFolding, receipt} = footing
  return {id, road, pocket, parent, sourceInterval, head: extent.head.point,
    station: localFolding.inheritedStation, receipt}
}

const one = insert(room, original, "ROOM")
const initialRefusal = inspectCeiling(one).framework.result.message
assert.match(initialRefusal, /at least TWO/)

const arrangements = ["adjacent", "within"].map(relation => {
  const appointed = createInnerPocket(one, geometry, relation)
  const pair = insert(appointed, selected(appointed), "SECOND")
  const [first, second] = pair.framework.footings
  assert.equal(first, one.framework.footings[0])
  assert.equal(second.road, first.road)
  assert.equal(second.sourceInterval[0], first.sourceInterval[1])
  assert.equal(second.receipt, null)
  assert.equal(pair.framework.registers, one.framework.registers)
  const inspected = inspectCeiling(pair)
  assert.equal(inspected.framework.ceiling.arrived, false)
  const actualEntry = qualifyEntry(inspected)
  assert.equal(actualEntry.framework.entry, null)
  assert.equal(stepFrame(actualEntry, geometry).framework.frameIndex, 0)

  // The inherited passage fixture gives a stale-state control with all three PRETEND slots populated.
  const prepared = qualifyEntry(witnessPassage(inspected))
  assert.ok(prepared.framework.entry)
  const nested = createInnerPocket(prepared, geometry, "within")
  const three = insert(nested, selected(nested), "THIRD")
  const [retainedOne, retainedTwo, third] = three.framework.footings
  assert.equal(retainedOne, first)
  assert.equal(retainedTwo, second)
  assert.equal(third.parent, second.pocket)
  assert.equal(third.road, second.road)
  assert.equal(third.sourceInterval[0], second.sourceInterval[1])
  assert.equal(three.framework.ribbon.sweep.firstRefusal, null)
  assert.notEqual(revisionOf(three), revisionOf(prepared))
  for (const slot of ["ceiling", "passage", "entry"]) assert.equal(three.framework[slot], null)
  const stale = {...three, framework: {...three.framework,
    ceiling: prepared.framework.ceiling, passage: prepared.framework.passage}}
  assert.equal(qualifyEntry(stale).framework.entry, null)

  return {relation, footings: [first, second].map(readFooting), profile: pair.framework.ribbon.occupiedProfile,
    foldedBands: pair.framework.ribbon.bands.map(band => band.heights), localCeiling: inspected.framework.registers.ceiling,
    wholeClosure: prepared.framework.entry.closure.measured, actualEntry: actualEntry.framework.entry,
    third: readFooting(third), priorReferenceHeld: true, staleEntryRefused: true, receipt: null}
})
assert.deepEqual(arrangements[0].localCeiling, arrangements[1].localCeiling)
assert.deepEqual(arrangements[0].foldedBands, arrangements[1].foldedBands)
console.log(JSON.stringify({sha, initialRefusal, arrangements}, null, 2))
