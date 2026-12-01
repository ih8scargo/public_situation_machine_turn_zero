import assert from "node:assert/strict"
import {cross} from "../../../../../../../assets/js/workshop/floatationing/renderer.js"
import {readFile} from "node:fs/promises"
import {
  appoint, cameraFor, choosePocket, cob, comeAboard, currentTerm, fashion, materialScene, pick,
  pocket, prepare, present, project, reference, regard, reStep, sources, start, takeNeedle, targetsFor,
} from "./model.mjs"

const root = new URL("../../../../../../../", import.meta.url)
const entries = await Promise.all(Object.entries(sources).map(async ([key, path]) =>
  [key, JSON.parse(await readFile(new URL(path, root), "utf8"))]))
const documents = Object.fromEntries(entries)
const geometry = prepare(documents)
const near = (actual, expected) => assert.ok(Math.abs(actual - expected) < 1e-9, actual + " versus " + expected)

assert.equal(geometry.addresses.length, 24)
assert.equal(geometry.helix.length, 291)
assert.equal(geometry.pitch, 1)
assert.deepEqual(geometry.returnArc.purchases, [120, 96, 72, 48, 24, 0])
assert.deepEqual(geometry.returnArc.points[0], documents.operating.assembly.coil[144])
assert.deepEqual(geometry.returnArc.points.at(-1), documents.operating.assembly.coil[0])
for (const address of geometry.addresses) {
  const {index, phaseIndex, source, turn, ordinal, readback, helicalPoint, cylinderRadians} = address
  assert.equal(phaseIndex, 96 - ordinal * 12)
  assert.equal(source, documents.atlas.reinspection.roomings[ordinal])
  assert.ok(readback.every((value, i) => Math.abs(value - [0, 0, 1][i]) < 1e-9))
  near(cylinderRadians, index * Math.PI / 4)
  const original = documents.operating.assembly.coil[phaseIndex]
  assert.deepEqual(helicalPoint, [original[0], original[1] + turn, original[2]])
  if (index >= 8) near(address.rise - geometry.addresses[index - 8].rise, 1)
  const target = pocket(geometry, index)
  for (const size of [320, 600, 1040]) {
    const camera = cameraFor(geometry, index)
    const center = project(target.center, camera, size)
    const hit = pick(camera, [target], center.x + 4, center.y - 3, size)
    assert.equal(hit.target.key, target.key)
    assert.ok(hit.sign > 0 && hit.depth > 0 && hit.margins.every(margin => margin > 0))
    assert.equal(pick(camera, [target], 0, 0, size), null)
  }
}
assert.notDeepEqual(cameraFor(geometry, 0).forward, cameraFor(geometry, 1).forward)
assert.notEqual(geometry.addresses[0].source.angle, 45)
assert.deepEqual(documents.operating.assembly.transitions[0].displacement, [0, 1, 1])

const first = pocket(geometry, 0)
assert.deepEqual(first.center, [4.1609359488049815, 1.63, -2.0501433146141057])
assert.equal(first.distance, 1.5)
assert.equal(first.atlas, "ROOMING/01")
assert.equal(pocket(geometry, 0, {room: first.room, tail: first.limit, pocketOrdinal: 1}), null)
assert.equal(pocket(geometry, 1, {room: first.room, tail: 2, pocketOrdinal: 1}), null)
const rest = start()
assert.equal(regard(rest, geometry, 2), rest)
let state = comeAboard(rest)
state = choosePocket(state, first)
assert.equal(takeNeedle(state, first), state)
state = appoint(state, first)
state = takeNeedle(state, first)
assert.equal(takeNeedle(state, first), state)
state = fashion(fashion(state, "ROO"), "ROOM")
const held = state.held
const binding = currentTerm(state)
assert.equal(binding.material, "room-string/1")
assert.deepEqual(binding.revisions, [{revision: 1, text: "ROO"}, {revision: 2, text: "ROOM"}])
const away = reference(present(regard(state, geometry, 16), "Globular"), 2)
assert.equal(away.held, held)
assert.equal(away.towardStanding, state.towardStanding)
assert.equal(away.grounding[first.key], first)
assert.equal(away.cob.id, cob)
assert.equal(reStep(away, geometry, "relieved").lastPassage.status, "REFUSED")
assert.equal(fashion(away, "x"), away)
assert.equal(away.view.index, 16)
assert.equal(away.view.reference, 2)

state = choosePocket(regard(away, geometry, 0), first)
assert.equal(currentTerm(state), binding)
assert.equal(fashion(state, "x"), state)
state = present(state, "Square")
const native = reStep(state, geometry, "native")
assert.match(native.lastPassage.message, /cb:seat · station 24/)
assert.equal(currentTerm(native), binding)
const incomplete = prepare({...documents, room: {...documents.room,
  resolved_material: documents.room.resolved_material.slice(0, 3)}})
assert.equal(reStep(state, incomplete, "relieved").lastPassage.status, "REFUSED")
const unsourcedTube = structuredClone(documents.motor)
unsourcedTube.composition.tube.carrier.pop()
assert.equal(reStep(state, {...geometry, motor: unsourcedTube}, "relieved").lastPassage.status, "REFUSED")
assert.equal(reStep(fashion(state, "OTHER"), geometry, "relieved").lastPassage.status, "REFUSED")
const standing = reStep(native, geometry, "relieved")
assert.equal(standing.lastPassage.status, "PRETEND")
assert.equal(standing.pose, "THREE · STANDING · Pretendinging FOR REAL")
assert.equal(standing.held, null)
assert.equal(standing.cob.id, cob)
assert.equal(standing.cob.ready, true)
assert.equal(standing.cob.course, "room:six-arc")
assert.equal(standing.cob.side, "HERE ALONGSIDE")
const term = standing.towardStanding[first.key].terms[0]
assert.equal(term.id, binding.id)
assert.equal(term.revision, binding.revision)
assert.equal(term.deformation.continuation, "rooming:pretend/01/chair/1")
assert.equal(term.deformation.road, first.road)
assert.equal(term.deformation.acquired, false)
assert.equal(term.deformation.receipt, null)
assert.equal(term.deformation.payout, null)
assert.deepEqual(term.deformation.letters.map(letter => letter.id), ["r1", "o1", "o2", "m1"])
assert.deepEqual(term.deformation.letters.map(letter => letter.receiver),
  ["doorway:letter-R", "doorway:letter-O1", "doorway:letter-O2", "doorway:letter-M"])
assert.ok(term.deformation.letters.every(letter => letter.stages.map(stage => stage.phase).join("/") === "reserved/through/review"))
const source = materialScene(geometry).source
assert.deepEqual(source.rail.from, [3, 0, -2])
assert.deepEqual(source.rail.toward, [3, 0, -3])
assert.equal(source.tube.course.length, 35)
assert.equal(source.tube.carrier.length, 35)
assert.deepEqual(source.wall.points, documents.joints.exchange.longhouse.points)
for (const [u, v, n] of [source.wall.galleryBasis, source.wall.reStepBasis]) {
  cross(u, v).forEach((component, index) => near(component, n[index]))
}
assert.deepEqual(source.wall.galleryBasis[2].map(value => -value), source.wall.reStepBasis[2])
assert.deepEqual(source.effectiveAperture.nativeCab, [1.8, 1.5])
assert.deepEqual(source.effectiveAperture.local, [4, 4])

const later = targetsFor(standing, geometry)[1]
near(later.distance, 3 + Math.hypot(.18, .14))
assert.equal(later.ordinal, 2)
assert.equal(later.road, first.road)
assert.notEqual(later.key, first.key)
const newTerm = takeNeedle(standing, first)
assert.equal(currentTerm(newTerm).number, 2)
assert.equal(newTerm.held.pocket, first.key)
assert.equal(newTerm.towardStanding[first.key].terms[0], term)
assert.equal(newTerm.grounding[first.key], first)
console.log("Steering verification passed: 24 signed addresses, 72 scaled picks, exact held TERM, ordered v15 stages, refusal witnesses and retained PRETEND Standing.")
