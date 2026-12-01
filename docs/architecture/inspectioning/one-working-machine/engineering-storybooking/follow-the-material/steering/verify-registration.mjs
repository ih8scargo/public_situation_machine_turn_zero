import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"
import {execFileSync} from "node:child_process"
import {prepare, sources, start} from "./model.mjs"
import {enter, furnishRoom, inhabit} from "./inhabit.mjs"
import {beginStringing, enterStringing, installComputing} from "./computation.mjs"
import {composedAtRest} from "./restep.mjs"
import {installHarbor} from "./harbor.mjs"
import {applianceReading, appointFlooring, installAppliance, moveCob, registerBodilyStanding} from "./appliance.mjs"
import {bodyDefault} from "./impression.mjs"
import {buildRegister, exchangeSide, exchangeWitness, footingTable, recoveredCob, verifySource} from "./registration.mjs"

const root = new URL("../../../../../../../", import.meta.url)
const close = (x, y) => assert.ok(Math.abs(x - y) < 1e-8, x + " vs " + y)
const documents = Object.fromEntries(await Promise.all(Object.entries(sources).map(async ([key, path]) => {
  const bytes = await readFile(new URL(path, root))
  await verifySource(key, bytes)
  return [key, JSON.parse(bytes)]
})))

const displaced = JSON.parse(JSON.stringify(documents.composition))
displaced.things.find(thing => thing.id === "table").anchor[1] += 1
await assert.rejects(verifySource("composition", new TextEncoder().encode(JSON.stringify(displaced))),
  /unauthorized substitution or displacement/)
const substituted = JSON.parse(JSON.stringify(documents.composition))
substituted.things.find(thing => thing.id === "cob").paths = substituted.things.find(thing => thing.id === "ball").paths
await assert.rejects(verifySource("composition", new TextEncoder().encode(JSON.stringify(substituted))),
  /unauthorized substitution or displacement/)

const omitted = JSON.parse(JSON.stringify(documents.composition))
omitted.ledger.things = omitted.ledger.things.filter(thing => thing.id !== "AI:bridge")
assert.ok(omitted.ledger.things.length < documents.composition.ledger.things.length)
await assert.rejects(verifySource("composition", new TextEncoder().encode(JSON.stringify(omitted))),
  /unauthorized substitution or displacement/)

const had = path => execFileSync("git", ["show", recoveredCob.revision + ":" + path], {encoding: "utf8", cwd: root})
const originalCOB = had(recoveredCob.bodySource)
const originalPose = had(recoveredCob.poseSource)
for (const path of [...recoveredCob.paths, ...recoveredCob.pointer]) assert.ok(originalCOB.includes(path))
for (const color of recoveredCob.gradient) assert.ok(originalCOB.includes(color))
for (const form of [recoveredCob.globular, recoveredCob.square, recoveredCob.grasp, recoveredCob.offer]) {
  assert.ok(originalPose.includes(JSON.stringify(form)))
}
assert.equal(recoveredCob.globular.length, 4)
assert.equal(recoveredCob.square.length, 4)

const geometry = prepare(documents, {minLevel: -2})
const register = buildRegister(geometry)
assert.equal(new Set(register.map(row => row.id)).size, register.length)
for (const row of geometry.composition.ledger.things) assert.ok(register.some(record => record.id === row.id))
for (const source of geometry.composition.things) {
  const row = register.find(row => row.key === source.id)
  assert.equal(row.geometry, source.paths)
  assert.deepEqual(row.origin, source.anchor)
}
const wall = register.find(item => item.key === "bridge")
assert.ok(wall.through.some(item => item.id === "AR-20"))
assert.equal(register.find(item => item.key === "groundward-selectioning-valve").origin, geometry.operating.route.valve)
assert.equal(register.find(item => item.key === "table-purchase-five").origin, null)
assert.notEqual(register.find(item => item.key === "table-purchase-five").id, register.find(item => item.key === "regarding-five").id)

const witness = exchangeWitness(geometry)
assert.deepEqual(witness.order, ["TWO TOWARD THREE", "ONWARD", "UPSTANDING"])
assert.deepEqual(witness.incoming.path, [...geometry.operating.route.nativeRoute.slice(1, 8)].reverse())
assert.deepEqual(witness.returning.sections[0], wall.geometry[0])
assert.equal(witness.returning.fit, null)
assert.equal(witness.refusal.solid, "cb:seat")
assert.equal(witness.refusal.station, 24)
close(witness.refusal.margin, -.15)
close(witness.attachment.width, .12)
close(witness.attachment.thickness, .02)
assert.equal(witness.attachment.signedTrial.turnDegrees, -90)
assert.ok(exchangeSide(witness.incoming.path.at(-1), geometry).signed < 0)
assert.ok(exchangeSide(witness.returning.seamSample, geometry).signed > 0)

const table = footingTable(geometry)
assert.deepEqual(table.center, [6, 3.02, -2])
assert.deepEqual(table.rings.map(ring => ring.diameter), [1, 2, 3])
for (const ring of table.rings) {
  for (const [x, , z] of ring.points) close(Math.hypot(x - table.center[0], z - table.center[2]), ring.radius)
}
assert.equal(table.outerRadius, 1.5)

let state = installAppliance(installHarbor(installComputing(composedAtRest(inhabit(start()), geometry))))
state = furnishRoom(enter(state), geometry)
state = appointFlooring(state, geometry, "Inaugural Sala")
const original = state.appliance.floorings[0][0]
state = appointFlooring(state, geometry, "Groundward Sala")
assert.equal(state.appliance.floorings[0][1].previous, original)
assert.equal(state.appliance.floorings[0][1].id, "flooring:0")
assert.equal(state.inhabitation.fashionLevel, 0)
state = moveCob(state, geometry, "well")
assert.equal(applianceReading(state, geometry).phase, "Square")
assert.equal(state.held, null)
state = beginStringing(state, geometry, "well")
state = registerBodilyStanding(state, geometry, bodyDefault)
const inherited = applianceReading(state, geometry).originatingImpression[0]
assert.equal(inherited.cup.direction, "FROM behind")
assert.deepEqual(inherited.collar.reference, geometry.joints.needle.inkwell)
assert.equal(registerBodilyStanding(state, geometry, {...bodyDefault, head: 15}), state)
state = registerBodilyStanding(state, geometry, {...bodyDefault, head: 15}, true)
assert.equal(applianceReading(state, geometry).originatingImpression.at(-1).predecessor, inherited.id)
const held = state.held
const returned = moveCob(state, geometry, "here")
assert.equal(returned.held, held)
assert.equal(returned.framework, state.framework)
assert.equal(returned.appliance.exchange.receiver.pocket, held.pocket)
assert.equal(returned.appliance.exchange.receiver.room, "rooming:pretend/01")
assert.equal(returned.appliance.exchange.committed, false)
assert.equal(returned.appliance.exchange.receipt, null)
assert.equal(returned.computing.operation, null)
const value = applianceReading(returned, geometry)
assert.equal(value.phase, "Globular")
assert.equal(value.tube.pocketing, value.tube.tube)
assert.equal(value.tube.id, held.pocket)
assert.equal(enterStringing(returned, "Replace Groundward file"), returned)
if (process.argv.includes("--print")) console.log(JSON.stringify({records: register, exchange: witness, table}, null, 2))
else console.log("Registrationing passed: protected sources and refusals, historical body/Pointer, actual signed geometry, finite stock, Table, Floorings, bearing predecessor and prepared same Tube/Pocketing.")
