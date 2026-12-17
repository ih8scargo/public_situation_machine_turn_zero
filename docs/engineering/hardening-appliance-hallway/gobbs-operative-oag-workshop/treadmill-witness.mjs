import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"

const atRoot = path => new URL("../../../../" + path, import.meta.url)
const reducer = await readFile(atRoot("assets/js/elementary_opening.js"), "utf8")
const {treadmillStep, companionWheels} =
  await import("data:text/javascript;base64," + Buffer.from(reducer).toString("base64"))
const {course, stick} =
  JSON.parse(await readFile(atRoot("docs/visual-witnesses/cob-alongside/course-contract.json")))
const tick = 1 / 120
const begin = {distance: 0, velocity: 0, reverse: false, attached: false}
const run = (state, command, ticks) => {
  for (let i = 0; i < ticks; i++) state = treadmillStep(state, course, command, tick)
  return state
}
const close = (value, expected) => assert.ok(Math.abs(value - expected) < 1e-9)
const drive = run(begin, "working", 120)
close(drive.distance, 0.45)
close(drive.velocity, 0.9)
const coast = run(drive, "rest", 60)
const brake = run(drive, "brake", 60)
assert.ok(coast.distance > brake.distance && coast.velocity > 0)
assert.equal(brake.velocity, 0)
assert.equal(course.stations.length, 1)
const endpoint = course.stations[0]
const entering = { ...begin, distance: endpoint - 0.01, velocity: 2 }
const forwardArrival = run(entering, "strong", 1)
assert.equal(forwardArrival.distance, endpoint)
assert.equal(forwardArrival.velocity, 0)
assert.ok(forwardArrival.distance > entering.distance)
const commandWithoutArrival = run(forwardArrival, "strong", 1)
assert.deepEqual(commandWithoutArrival, forwardArrival)
const reverseStart = { ...forwardArrival, reverse: true }
const reverseDeparture = run(reverseStart, "strong", 1)
assert.ok(reverseDeparture.distance < endpoint && reverseDeparture.velocity < 0)
const lowApproach = { ...begin, reverse: true, distance: 0.01, velocity: -2 }
const reverseArrival = run(lowApproach, "strong", 1)
assert.equal(reverseArrival.distance, 0)
assert.equal(reverseArrival.velocity, 0)
const bank = course.signs.find(sign => sign.id === "banking-notice")
const sheetHeld = run({ ...drive, distance: bank.distance, attached: true }, "strong", 240)
assert.equal(sheetHeld.velocity, 0)
assert.ok(sheetHeld.distance > bank.distance && sheetHeld.distance < endpoint)
assert.equal(companionWheels(course, forwardArrival.distance, stick, 0).length, 4)
assert.deepEqual(run(begin, "working", 120), drive)

console.log(JSON.stringify({
  course: {id: course.id, stops: course.stations, bank: bank.distance},
  drive, coast, brake, forwardArrival, commandWithoutArrival, reverseDeparture, reverseArrival, sheetHeld
}, null, 2))
