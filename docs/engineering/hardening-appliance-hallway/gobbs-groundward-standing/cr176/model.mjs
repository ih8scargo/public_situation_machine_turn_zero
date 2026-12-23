import assert from "node:assert/strict"
import {readFileSync} from "node:fs"
import {incidence} from "../../../../../assets/js/at-rest-bars.js"
import {createFountainGeometry, fountainGaugeGeometry} from "../../../../architecture/inspectioning/one-working-machine/fountain-geometry.mjs"

const json = path => JSON.parse(readFileSync(new URL(path, import.meta.url), "utf8"))
const gallery = json("../cr175/evidence.json")
const file = json("../../../../../priv/grounding/twentieth/twentieth-c-relationings.json")
const native = json("../../gobbs-transverse-glass/evidence/native.json")
const bars = json("../cr173-bars-evidence.json")
const lightLine = bars.lanterns[0].a.split("\n").findLast(line=>line.startsWith("Native direction "))
const lightDirection = lightLine.slice("Native direction ".length).split(", ").map(Number)
assert.equal(lightDirection.length,3)
assert.ok(lightDirection.every(Number.isFinite))
const inherited = json("../cr174-yt-evidence.json")
const tolerance = 1e-8
const add = (a, b) => a.map((x, i) => x + b[i])
const sub = (a, b) => a.map((x, i) => x - b[i])
const scale = (v, n) => v.map(x => x * n)
const norm = v => Math.hypot(...v)
const dot = (a, b) => a.reduce((total, x, i) => total + x * b[i], 0)
const close = (a, b) => norm(sub(a, b)) < tolerance
const rotateX = ([x,y,z], angle) => [x, y*Math.cos(angle)-z*Math.sin(angle), y*Math.sin(angle)+z*Math.cos(angle)]
const mean = (a, b) => scale(add(a,b),.5)
const projected = file.bellows.map((slice, i) => {
  const [eye, target] = slice.sight
  const direction = sub(target, eye)
  const planeZ = slice.opening[0][2]
  const t = (planeZ - eye[2]) / direction[2]
  const openingPoint = add(eye, scale(direction, t))
  const geometric = incidence({origin:eye, direction}, slice.section, 1)
  const obstruction = slice.nativeOcclusion && {id:slice.occlusions[0].id, t, point:openingPoint}
  const centre = mean(slice.section[0], slice.section[2])
  assert.equal(geometric,"HIT")
  assert.ok(close(target, centre))
  assert.ok(Math.abs(t - [1.012722646,.924669404,.853687789,.797912844][i]) < tolerance)
  if (obstruction) assert.ok(close(slice.nativeOcclusion, openingPoint) && t < 1)
  else assert.ok(t > 1)
  const commonPost = [3.9, centre[1], -1.035]
  const lateral = slice.basis[0]
  const edgeMargin = norm(sub(slice.section[1], slice.section[0])) / 2 - Math.abs(dot(sub(commonPost, centre), lateral))
  assert.ok(Math.abs(edgeMargin + .590) < tolerance)
  return {angle:slice.angle, eye, target, corners:slice.section.slice(0,4), opening:slice.opening.slice(0,4),
    sectionHit:{t:1, uv:[.5,.5]}, openingPlaneT:t, obstruction, edgeMargin, commonPost,
    light:{origin:gallery.light, direction:lightDirection,
      section:incidence({origin:gallery.light,direction:lightDirection},slice.section),
      qualified:false, firstObstruction:null}}
})

const [one, two, exhaustion] = inherited.chain.steps
for (const [index, step] of [one,two].entries()) {
  assert.equal(step.receipt.turn,index+1)
  assert.equal(step.account.issued,1)
  assert.equal(step.head.comparisonReceipt,step.tail.headComparison)
  assert.deepEqual(step.roomRevisions,[2,3,4])
}
assert.deepEqual(two.accountBefore,one.account)
assert.deepEqual(exhaustion.account,two.account)
assert.deepEqual(one.receipt.firstXt.origin,two.receipt.firstXt.origin)
const audit = Object.freeze({
  occurrence:"CR-176/PRETEND/1", owner:"seated synthetic Tuple Ship", nativeSource:inherited.served,
  turn:two.receipt.turn, receipt:two.account.receipt, string:two.account.remaining,
  marks:two.receipt.authoredMarks, originalFrom:one.receipt.firstXt.origin.zeroToOne,
  pin:two.pin, sequence:inherited.chain.connected.rows.at(-1).sequence
})
const localOffer = Object.freeze({
  source:"CR-176/PRETEND/HAILING/1", owner:audit.owner, occurrence:audit.occurrence,
  door:"ROOMING/07", bug:"ROOMING/07/T", receiver:"Purchasing Surfacing / Sounding Cup",
  cupCandidates:gallery.cupping
})
const eligible = gallery.lattice.find(node=>node.address===localOffer.bug)
assert.equal(eligible.eye,"HIT")
assert.equal(eligible.evidencedLight,false)
const offers = {
  relevant:localOffer,
  stale:{...localOffer, occurrence:"earlier synthetic occurrence"},
  foreign:{...localOffer, owner:"other synthetic Tuple Ship"},
  withdrawn:{...localOffer, withdrawn:true}
}
const parts = [...gallery.plan.map(row => ({id:row.id, label:row.id, coordinates:row.centerA})),
  {id:"SEATED/HERE",label:"Signed seated HERE",coordinates:gallery.seat}]

const marks = ["PARTICULAR","FROM","FOUR","SIX","EIGHT","UNSOURCED"]
export function gauge(part, slice, pair, reverse, pivot) {
  const base = fountainGaugeGeometry(0,12)
  const regard = fountainGaugeGeometry(pivot,12)
  const from = part.coordinates
  const sources = {
    PARTICULAR:{point:from, view:from}, FROM:{point:slice.eye, view:slice.eye}, UNSOURCED:null
  }
  for (const [i,name] of ["FOUR","SIX","EIGHT"].entries()) {
    sources[name] = {point:base.station.readings[i].toward, view:regard.station.readings[i].toward}
  }
  const ordered = reverse ? [...pair].reverse() : pair
  const [left,right] = ordered.map(name => sources[name])
  const delta = left && right && sub(right.point,left.point)
  return {part:part.id, address:base.station.address, pivot, pair:ordered,
    marks:sources, registeredDatum:base.fixed.center, pivotOrigin:base.center,
    components:delta ? {across:delta[0],up:delta[1],out:-delta[2]} : null,
    missing:delta ? null : "UNSOURCED has no signed 3-D point or depth operand.",
    chart:"A · +X ACROSS / +Y UP / −Z OUT",
    radial:regard.station.readings.map(({delta})=>delta)}
}

export function pull(lock, station) {
  const reference = native.lockings.find(row => row.signed.A.lock===lock && row.signed.A.station===0).signed.A
  const degrees = 45 * station / 5
  const path = reference.approaching.map(point => add(reference.held,rotateX(sub(point,reference.held),degrees*Math.PI/180)))
  const developed = path.slice(1).reduce((total,p,i)=>total+norm(sub(p,path[i])),0)
  const chord = norm(sub(path.at(-1),path[0]))
  const fraction = Math.abs(station)/5
  const entered = (developed-chord)*fraction
  const actual = native.lockings.find(row => row.signed.A.lock===lock && row.signed.A.station===station)?.signed.A
  if (actual) {
    assert.ok(path.every((p,i)=>close(p,actual.approaching[i])))
    assert.ok(Math.abs(developed-actual.road.source_length)<tolerance)
  }
  // This road projection does not supply the independent acquired carried fraction.
  return {lock,station,degrees,held:reference.held,path,fraction,developed,chord,entered,
    comparisonRatio:chord/(chord+entered),actualCarriedFraction:null, sourceRevision:reference.revision,
    source:"TransverseRegarding.locked_curve/4 · archived signed A lockings",
    comparisonPitch:"inverse length ratio", selectionSound:null, pairedTone:null, bell:null}
}

export function station() {
  return {audit, seat:gallery.seat, camera:gallery.tableCamera, plan:gallery.plan, parts,
    localSettings:["Blank","Intervening I","Intervening II","Open"],
    peerOwner:"receiving synthetic Tuple Ship", peerSetting:1, marks,
    angles:projected.map(row=>row.angle), localRoute:"/machine/at-rest/pretend/cr176",
    held:["fitted Gauge/Airiness response", "qualified RE-SOUNDING", "paired closure Tone", "Observationing Class Bell"],
    history:[
      {term:"ZERO", turn:0, balance:2, display:"Prepared /02 [0,0]"},
      {term:"ONE", turn:1, balance:one.account.remaining, receipt:one.account.receipt, display:"Head then matching Tail · same signed A/B"},
      {term:"TWO", turn:2, balance:two.account.remaining, receipt:two.account.receipt, display:"Head then matching Tail · same signed A/B"}
    ],
    approach:{localities:["ZERO","TWELVE"], opportunities:["ZERO","ONE","TWO"], mapping:null},
    threeSixNine:{three:"bodily THREE",six:"RE-STEPPING Framing SIX",nine:"NINE encompassing both",
      from:gallery.seat, reference:fountainGaugeGeometry().fixed.center,
      away:[1,0,0], originalOut:fountainGaugeGeometry().fixed.center[0]-gallery.seat[0],
      displacedOut:fountainGaugeGeometry().fixed.center[0]-gallery.seat[0]-1, qualified:false}
  }
}

export function read(query) {
  const part = parts.find(p=>p.id===query.target)
  const slice = projected[query.slice]
  const offer = offers[query.hailing]
  const allowed = part && slice && query.owner==="local" && query.setting > 0
  const anchored = offer?.door===part?.id && query.setting>=2
  let disposition = "quiet"
  if (offer) {
    if (offer.withdrawn) disposition = "withdrawn"
    else if (offer.owner!==audit.owner) disposition = "foreign"
    else if (offer.occurrence!==audit.occurrence) disposition = "stale"
    else if (!allowed || !anchored) disposition = "unavailable for current Regard"
    else disposition = "relevant"
  }

  const model = allowed && createFountainGeometry({
    observed:{id:part.id, resource:{source:part.id, revision:audit.occurrence}}, slice:query.slice
  })
  if (model) {
    assert.equal(model.bellows.current.angle,slice.angle)
    assert.equal(model.bellows.current.material.id,part.id)
  }
  return {
    occurrence:audit.occurrence, source:allowed ? part : null,
    view:!query.target ? "ordinary sight · quiet" : !allowed ? "unavailable" : query.see && query.setting>=2 ? "Projectioning FOR PRETENDING" : "ordinary sight",
    steering:query.owner==="local"
      ? {owner:audit.owner, requested:query.setting, effective:query.setting}
      : {owner:"receiving synthetic Tuple Ship", requested:query.setting, effective:Math.min(query.setting,1)},
    sight:allowed ? slice : null,
    projected:allowed && query.see && query.setting>=2 ? slice.target : null,
    gauge:allowed && query.see && query.setting>=2 ? gauge(part,slice,query.pair,query.reverse,query.pivot) : null,
    hailing: disposition==="relevant" ? {
      disposition,...localOffer, eligible, actualLight:null, observationingBell:null, actualReceipt:null
    } : {disposition},
    curve:allowed ? pull(query.lock,query.station) : null
  }
}
