import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {readFileSync} from "node:fs"
import {registerDoors, position} from "../../../../../assets/js/at-rest-gallery-plan.mjs"

const executable = "66787957a5f35f53b36a12e4a1e55c931e649f7a"
const archive = "e4131b805e4a64642c4e7734697cf418113f96ee"
const bodyPath = "docs/architecture/inspectioning/machine-atlas/third/human/body-witness.json"
const galleryPath = "assets/js/at-rest-gallery-plan.mjs"
const registrationPath = "priv/grounding/eighteenth/responsive-registration.json"
const show = (revision, path) => execFileSync("git", ["show", revision + ":" + path], {encoding: "utf8"})
assert.equal(readFileSync(galleryPath, "utf8"), show(executable, galleryPath))

const {doors, pointer, cylinder} = JSON.parse(show(executable, registrationPath))
const things = new Map(doors.map(door => [door.id, {id: door.id, registration: door}]))
const rows = registerDoors(things)
const near = (a, b, tolerance = 1e-10) => assert.ok(Math.abs(a - b) < tolerance, [a,b].join(" vs "))
const delta = (a, b) => a.map((v, i) => b[i] - v)
const mag = vector => Math.hypot(...vector)
const unit = vector => vector.map(value => value / mag(vector))
const dot = (a, b) => a.reduce((sum, v, i) => sum + v * b[i], 0)

const gallery = rows.map((row, i) => {
  const {id, first, threshold} = row.door.registration
  const radius = Math.hypot(threshold[0] - 3, threshold[2] + 3)
  const approach = mag(delta(first, threshold))
  near(row.regular, i * 45)
  near(position(row, 1).angle, row.survey)
  near(radius, 3)
  near(approach, 1.5)
  return {id, regular: row.regular, survey: row.survey, departure: row.survey - row.regular, radius, approach}
})
assert.equal(registerDoors(new Map([...things].slice(1))), null)

const direction = delta(pointer.from, pointer.point)
const pointerLength = mag(direction)
near(pointerLength, 0.5)
assert.deepEqual(pointer.point.map((v, i) => v - direction[i]), pointer.from)
const bends = [0,45,90,135,180].map(degrees => {
  const radians = degrees * Math.PI / 180
  const finger = [0, 0, 1]
  const half = [Math.sin(radians) / 2, 0, Math.cos(radians) / 2]
  const endpoint = finger.map((v, i) => v + half[i])
  const chord = mag(endpoint)
  near(chord, Math.sqrt(1.25 + Math.cos(radians)))
  const reversed = endpoint.map((v, i) => v - half[i] - finger[i])
  near(mag(reversed), 0)
  return {degrees, chord, inverseResidual: mag(reversed)}
})

const body = JSON.parse(show(archive, bodyPath))
const arms = ["L", "R"].map(side => {
  const points = ["shoulder", "elbow", "wrist", "fingers"].map(joint => body.landmarks[side + joint])
  const reciprocal = ["shoulder", "elbow", "wrist", "fingers"].map(joint => body.reciprocalLandmarks[side + joint])
  for (const [i, [x,y,z]] of points.entries()) {
    const [rx,ry,rz] = reciprocal[i]
    near(rx, 6-x); near(ry, y); near(rz, -6-z)
    near(mag(delta([x,y,z], [6-rx,ry,-6-rz])), 0)
  }
  const segments = points.slice(1).map((point, i) => mag(delta(points[i], point)))
  const developed = segments.reduce((sum, length) => sum + length, 0)
  const forearm = unit(delta(points[1], points[2]))
  const filed = unit(delta(points[2], points[3]))
  const wristBend = Math.acos(dot(forearm,filed)) * 180 / Math.PI
  assert.ok(developed < 1)
  return {side, wrist: points[2], reciprocalWrist:reciprocal[2], forearm,filed,wristBend,segments,developed,
    direct: mag(delta(points[0],points[3])), shortOfComputationalOne: 1-developed}
})

const aperture = show(executable, "assets/js/at-rest-aperture.js")
const first = aperture.indexOf("  cancelRestepGesture() {")
const last = aperture.indexOf("  nativeAction(", first)
assert.ok(first >= 0 && last > first)
const Gesture = Function("return class {\n" + aperture.slice(first,last) + "\n}")()
const result = (events, configure = () => {}) => {
  const gesture = new Gesture()
  const calls = []
  const capture = new Set()
  gesture.context = {restep:{token:"fixture-only"}}
  gesture.canvas = {getBoundingClientRect: () => ({left:0,top:0,width:600,height:600})}
  gesture.aperture = {dataset:{view:"fixture"},hasPointerCapture: id => capture.has(id),
    setPointerCapture: id => capture.add(id),releasePointerCapture: id => capture.delete(id)}
  gesture.nativeAction = (name, payload) => calls.push({name,payload})
  configure(gesture)
  try {
    for (const [index, [type, y, id=1, change]] of events.entries()) {
      change?.(gesture)
      gesture.restepGesture({type,pointerId:id,isPrimary:id===1,button:0,target:gesture.canvas,
        clientX:300,clientY:y,timeStamp: 10 + index * 20})
    }
    return calls
  } finally { gesture.cancelRestepGesture() }
}
const down = ["pointerdown",60]
const up = y => ["pointerup",y]
const rebind = ["pointerup",110,1,gesture => {gesture.context={restep:{token:"replacement"}}}]
const tests = {
  liftOnly:[down,up(60)],
  reverse:[down,up(15)],
  cancel:[down,["pointercancel",85],up(110)],
  replacedContext:[down,rebind],
  incidentalSecond:[down,["pointerdown",65,2],up(110)],
  freshTapThenSweep:[down,up(60),down,up(60),down,up(110)],
  continuousSweep:[down,up(110)]
}
const dispatches = Object.fromEntries(Object.entries(tests).map(([name,events])=>[name,result(events).length]))
dispatches.onOn = result(tests.continuousSweep,g => {g.onOnDrag={pair:true}}).length
assert.deepEqual(dispatches,{liftOnly:0,reverse:0,cancel:0,replacedContext:0,incidentalSecond:0,freshTapThenSweep:1,continuousSweep:1,onOn:0})
console.log(JSON.stringify({executable,archive,gallery,regularArc:3*Math.PI/4,
  regularChord:6*Math.sin(Math.PI/8),pointer,direction,pointerLength,bends,arms,
  distinctCylinder:{id:cylinder.id,installed:cylinder.installed,first:cylinder.first,threshold:cylinder.threshold},
  dispatches,scope:"Native Gallery functions and isolated exact client handler with intercepted dispatch. Synthetic archival body arithmetic. No network request or native TURN."},null,2))
