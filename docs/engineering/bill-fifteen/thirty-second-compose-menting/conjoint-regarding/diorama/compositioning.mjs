import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {readFile} from "node:fs/promises"
import {resolve} from "node:path"
import {pathToFileURL} from "node:url"

const root = resolve(process.argv[2])
const sha = execFileSync("git",["rev-parse","HEAD"],{cwd:root,encoding:"utf8"}).trim()
assert.equal(sha,"f04d1012ec2abf51ed56e91e8b205d55ba45f9ab")
const folder = "docs/architecture/inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering"
const {appoint,choosePocket,comeAboard,fashion,pocket,prepare,sources,start,takeNeedle} =
  await import(pathToFileURL(resolve(root,folder,"model.mjs")))
const {acquireFooting,composedAtRest,createInnerPocket,inspectCeiling,stageFooting,qualifyEntry} =
  await import(pathToFileURL(resolve(root,folder,"restep.mjs")))

const docs = Object.fromEntries(await Promise.all(Object.entries(sources).map(async ([key,path])=>
  [key,JSON.parse(await readFile(resolve(root,path),"utf8"))])))
const geometry = prepare(docs,{minLevel:-2})
const atRest = composedAtRest(start(),geometry)
const original = pocket(geometry,0)
const room = appoint(choosePocket(comeAboard(atRest),original),original)

function stage(state,target,text) {
  return stageFooting(fashion(takeNeedle(state,target),text),geometry)
}

const one = acquireFooting(stage(room,original,"ROOM"))
assert.equal(one.framework.footings.length,1)
assert.match(inspectCeiling(one).framework.result.message,/at least TWO/)

const results = ["adjacent","within"].map(relation=>{
  const withTarget = createInnerPocket(one,geometry,relation)
  const target = withTarget.grounding[withTarget.view.pocket]
  const held = stage(withTarget,target,"SECOND")
  const two = acquireFooting(held)
  assert.equal(two.framework.footings.length,2)
  assert.equal(two.framework.footings[0],one.framework.footings[0])
  assert.equal(two.framework.registers,one.framework.registers)
  const [source,next] = two.framework.footings
  assert.equal(next.sourceInterval[0],source.sourceInterval[1])
  assert.equal(source.road,next.road)
  assert.notEqual(source.id,next.id)
  assert.notDeepEqual([source.pocket,source.term,source.revision],[next.pocket,next.term,next.revision])
  assert.equal(next.actualAcquired,false)
  assert.equal(next.receipt,null)
  assert.equal(two.framework.ceiling,null)
  assert.equal(two.framework.entry,null)
  const inspected = inspectCeiling(two)
  assert.equal(inspected.framework.ceiling.id,two.framework.registers.ceiling.id)
  assert.equal(inspected.framework.ceiling.arrived,false)
  assert.equal(qualifyEntry(inspected).framework.entry,null)
  return {relation, pocket:next.pocket, parent:next.parent, headPoint:next.extent.head.point,
    stations:[source.localFolding.inheritedStation,next.localFolding.inheritedStation],
    sourceIntervals:[source.sourceInterval,next.sourceInterval],
    orderedFootings:[source,next].map(({id,road,material,term,revision})=>({id,road,material,term,revision})),
    profile:two.framework.ribbon.occupiedProfile,bands:two.framework.ribbon.bands.map(b=>b.heights),
    localCeiling:two.framework.registers.ceiling, wholeClosureRise:two.framework.registers.whole.closureRise,
    entry:null,receipt:next.receipt,actualAcquired:next.actualAcquired}
})
assert.deepEqual(results[0].bands,results[1].bands)
assert.deepEqual(results[0].localCeiling,results[1].localCeiling)
console.log(JSON.stringify({sha,results},null,2))
