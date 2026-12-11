import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"
import {resolve} from "node:path"
import {pathToFileURL} from "node:url"

const checkout = resolve(process.argv[2])
const stem = resolve(checkout,"docs/architecture/inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering")
const load = name => import(pathToFileURL(resolve(stem,name)))
const {appoint,choosePocket,comeAboard,fashion,pocket,prepare,sources,start,takeNeedle} = await load("model.mjs")
const {acquireFooting,composedAtRest,createInnerPocket,inspectCeiling,stageFooting,qualifyEntry} = await load("restep.mjs")
const {world,innerRibbon} = await load("footing-geometry.mjs")

const docs = Object.fromEntries(await Promise.all(Object.entries(sources).map(async ([key,path])=>
  [key,JSON.parse(await readFile(resolve(checkout,path),"utf8"))])))
const geometry = prepare(docs,{minLevel:-2})
const named = pocket(geometry,0)
const aboard = comeAboard(composedAtRest(start(),geometry))
const room = appoint(choosePocket(aboard,named),named)
const acquire = (state,target,text) => acquireFooting(stageFooting(fashion(takeNeedle(state,target),text),geometry))
const first = acquire(room,named,"ROOM")
const nested = createInnerPocket(first,geometry,"within")
const second = acquire(nested,nested.grounding[nested.view.pocket],"SECOND")
const {registers,footings} = second.framework
const frame = registers.current.frame
const prior = innerRibbon(footings,registers,0)
const final = second.framework.ribbon
const {aperture} = registers
const placed = point=>world(frame,point)
const localPoint = (right,up) => aperture.center.map((x,i)=>x+right*aperture.right[i]+up*aperture.up[i])
const priorBand = prior.bands[0]
const latestBand = final.bands[0]

assert.equal(footings.length,2)
assert.equal(footings[0],first.framework.footings[0])
assert.equal(footings[1].parent,footings[0].pocket)
assert.equal(footings[0].sourceInterval[1],footings[1].sourceInterval[0])
assert.equal(priorBand.length,final.bands[1].length)
assert.ok(latestBand.heights[0]<final.bands[1].heights[0])
assert.equal(final.sweep.firstRefusal,null)
assert.ok(final.overpass.clearance>0)
assert.equal(qualifyEntry(inspectCeiling(second)).framework.entry,null)

const fold = {
  source:"R12 · composed-at-rest one continuous occupied strip",
  frame:registers.current.id,
  floor:frame.groundFace,
  aperture:{...aperture,points:[[1,-1],[1,1],[-1,1],[-1,-1]]
    .map(([right,up])=>localPoint(right*aperture.halfSpans[0],up*aperture.halfSpans[1]))},
  lead:final.feed.lead.map(placed),
  feed:final.feed.incidence,
  profile:final.occupiedProfile,
  bands:final.bands.map((band,i)=>({
    id:band.id, source:footings.find(f=>f.id===band.id).material,
    parent:footings.find(f=>f.id===band.id).parent,
    sourceInterval:band.sourceInterval, heights:band.heights, length:band.length,
    centerline:band.sections.map(section=>placed(section.point)),
    edges:[0,1,2,3].map(corner=>band.sections.map(section=>placed(section.corners[corner]))),
    latest:i===0
  })),
  leadChord:final.supply.leadChordMeasure,
  minimumFinalOverpass:final.overpass.clearance,
  sampledProgress:final.sweep.stations.length,
  materialJoin:null,
  receipt:null
}

const live = JSON.parse(await readFile(process.argv[3],"utf8"))
console.log(JSON.stringify({...live,fold}))
