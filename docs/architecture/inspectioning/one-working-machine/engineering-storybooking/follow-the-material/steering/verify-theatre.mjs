import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"
import {prepare, sources} from "./model.mjs"
import {installAppliance} from "./appliance.mjs"
import {composedAtRest} from "./restep.mjs"
import {beginStringing, installComputing} from "./computation.mjs"
import {installHarbor} from "./harbor.mjs"
import {buildRegister, verifySource} from "./registration.mjs"
import {enter, inhabit} from "./inhabit.mjs"
import {start} from "./model.mjs"
import {approachPoint, bodyOffsets, furnishTheatre, installTheatre, navSquare, openTheatre,
  openingSquare, prepareApproach, recordSquare, registeredOffset, selectDoor, standWithin,
  theatreRegisters} from "./theatre.mjs"

const root = new URL("../../../../../../../", import.meta.url)
const records = Object.fromEntries(await Promise.all(Object.entries(sources).map(async ([id, path]) => {
  const bytes = await readFile(new URL(path, root))
  await verifySource(id, bytes)
  return [id, JSON.parse(bytes.toString())]
})))
const geometry = prepare(records, {minLevel: -2})
const theatre = furnishTheatre(geometry)
const initial = installTheatre(installAppliance(installHarbor(installComputing(composedAtRest(inhabit(start()), geometry)))))
const check = (a, b) => assert.ok(Math.abs(a - b) < 1e-8, a + " differs from " + b)
for (const pull of [{dx: 0, dy: -45}, {dx: 45, dy: 20}, {dx: 37,dy: 40},{dx: 0, dy: 50, cancel: true}]) {
  assert.equal(openTheatre(initial, theatre, pull), initial)
}
let state = openTheatre(initial, theatre, {dx: 0, dy: 45})
assert.equal(state.theatre.opened.actualAcquisitionDelta, 0)
assert.equal(state.aboard, false)
assert.deepEqual(state.inhabitation.rooms, {})
assert.equal(state.theatre.groundward, null)
assert.equal(state.theatre.opened.here, theatre.corners)
assert.equal(theatre.gallery.length, 8)
for (const [index, door] of theatre.gallery.entries()) {
  assert.equal(door.origin, records.atlas.reinspection.roomings[index].edge)
  assert.equal(door.toward, records.atlas.reinspection.roomings[index].first)
}
assert.notEqual(theatre.gallery[0].origin, theatre.gallery[1].origin)
assert.equal(theatre.gallery[0].table.mount, null)
for (const f of [0, .25, .75, 1]) {
  const square = openingSquare(theatre, f)
  for (let i = 0; i < 4; i++) {
    check(Math.hypot(...square[i].map((n, j) => n - square[(i+1)%4][j])), 4)
    if (f === 1) square[i].forEach((value, j) => check(value, theatre.corners[i][j]))
  }
}
assert.deepEqual(theatre.bellows.map(section => section.angle), [0, 12, 24, 36])
for (const section of theatre.bellows) {
  const [from, to] = section.vertices
  check(Math.hypot(...from.map((value, i) => to[i]-value)), .62)
}
state = enter(state)
const wrong = prepareApproach(selectDoor(state, geometry, theatre.gallery[4]), geometry, theatre, "room")
assert.equal(standWithin(wrong, geometry), wrong)
const selected = selectDoor(state, geometry, theatre.gallery[0])
const preview = prepareApproach(selected, geometry, theatre, "room")
assert.deepEqual(preview.inhabitation.rooms, {})
assert.equal(preview.theatre.turns.length, 0)
const approval = preview.theatre.approval
assert.deepEqual(approachPoint(approval, theatre, 0), approval.from)
approachPoint(approval, theatre, 1).forEach((value, i) => check(value, approval.toward[i]))
assert.equal(approval.samples.length, 4)
assert.equal(approval.samples.every(row => row.authority === "Presentationing only"), true)
state = standWithin(preview, geometry)
assert.equal(state.theatre.turns.length, 1)
assert.equal(state.theatre.turns[0].authority, "one Human-appointed discrete TURN")
assert.equal(state.inhabitation.rooms[state.theatre.choice.room].actualAcquisitionDelta, 0)
assert.equal(standWithin(state, geometry), state)
assert.equal(beginStringing(state, geometry, "well").held, null)
assert.ok(beginStringing(state, geometry, "fresh").held)
const originalSources = [...buildRegister(geometry), ...theatreRegisters(geometry, theatre)]
const get = id => originalSources.find(row => row.key === id)
const neutral = bodyOffsets(geometry, {hip:0, head:0})
const tilted = bodyOffsets(geometry, {hip:5, head:12})
assert.equal(neutral.ears.length, 2)
check(registeredOffset(get("groundward-zero"), get("world-zero"), neutral).distance, 1)
assert.deepEqual(registeredOffset(get("represented-monitor"), get("gallery-door"), neutral).displacement,
  [0,0,-.03499999999999992])
assert.equal(registeredOffset(get("bridge"), get("fold"), neutral).status, "Incompatible charts")
assert.notDeepEqual(tilted.ears, neutral.ears)
assert.notDeepEqual(tilted.intersection.point, neutral.intersection.point)
assert.deepEqual(neutral.frames["seated-one"], tilted.frames["seated-one"])
assert.equal(theatre.fit.nativeRefusal.solid, "cb:seat")
check(theatre.fit.interval, 2.259756624)
assert.equal(theatre.fit.unmounted, true)
assert.equal(theatre.fit.geometry.hereFrame.basis[2][2], 1)
const corrupted = structuredClone(records.operating)
corrupted.datum.ear[0][0] += 1
await assert.rejects(verifySource("operating", new TextEncoder().encode(JSON.stringify(corrupted))),
  /unauthorized substitution or displacement/)
const furnished = recordSquare(state, {...state, framework: {...state.framework, frameIndex: 1}}, theatre)
assert.equal(furnished.theatre.rail.length, 1)
const visiting = navSquare(furnished, furnished.theatre.rail[0].id)
assert.equal(visiting.framework, furnished.framework)
assert.equal(visiting.towardStanding, furnished.towardStanding)
console.log("Theatre passed: directional Pull, native eight-edge Gallery, rigid opening, discrete-TURN guard, lawful fresh/existing provenance, compatible charts and pivot, finite return and NAV-STEP custody.")
