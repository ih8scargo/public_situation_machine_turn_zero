import assert from "node:assert/strict"
import {readFileSync} from "node:fs"
import {apparatus, around, distance, doorBearing, halfExtent, yaw} from "./frames.js"
import {valveSection} from "../conjoint/assembly.js"

const json=path=>JSON.parse(readFileSync(new URL(path,import.meta.url)))
const body=json("./body-witness.json"), world=json("../../source-world.json")
const joint=json("../joints-witness.json"), perch=json("../perch-plates/measurements.json")
const standing=json("../standing-witness.json")
const [zero,foot,seat]=world.fixed.zero_one
const near=(a,b)=>assert.ok(distance(a,b)<1e-11,`${a} != ${b}`)

const initial=apparatus(body,seat,"A",0,0,0)
const turned=apparatus(body,seat,"A",55,0,0)
const regarding=apparatus(body,seat,"A",55,-35,40)
for(const model of [initial,turned,regarding]) {
  near(model.seatedOrigin,seat)
  near(model.seatedUp,[0,1,0])
  assert.equal(model.consequentialActionPerformed,false)
  assert.equal(model.measuredTranslation,null)
}
for(const [key,p] of Object.entries(initial.landmarks)) {
  near(around(turned.landmarks[key],seat,v=>yaw(v,-55)),p)
  assert.ok(Math.abs(turned.landmarks[key][1]-p[1])<1e-11)
}
for(const key of ["neck","hip","chest","Lshoulder","Rshoulder","Lfingers","Rfingers","Lankle"]) {
  near(regarding.landmarks[key],turned.landmarks[key])
}
assert.ok(distance(regarding.ray,turned.ray)>.2)
assert.ok(distance(regarding.landmarks.eye,turned.landmarks.eye)>.01)
assert.ok(Math.abs(distance(regarding.landmarks.eye,regarding.landmarks.neck)-
                   distance(turned.landmarks.eye,turned.landmarks.neck))<1e-11)
assert.equal(distance(zero,foot),1)
assert.equal(distance(foot,seat),1)
const b=apparatus(body,seat,"B",0,0,0)
for(const [key,p] of Object.entries(body.reciprocalLandmarks)) near(b.landmarks[key],p)
near(b.seatedOrigin,seat)
assert.equal(doorBearing(joint.eye,initial.ray,joint.exchange.door.origin),1)
assert.equal(doorBearing(joint.eye,b.ray,joint.exchange.door.origin),-1)
assert.equal(doorBearing(joint.eye,initial.ray,joint.mix.course[4]),0)
const h=halfExtent(standing.fourTrial,perch.bearings.priorBridge.toward,joint.stock["cb:monitor"],joint.axle.portal)
near(h.gap,[-1.5,-1])
near(h.bands[0],[-4.5,-4])
near(h.bands[1],[-1,-.5])
assert.ok(Math.abs(h.closestZ-1.37)<1e-11)
assert.ok(Math.abs(joint.axle.panOverlap[1][1]-joint.axle.panOverlap[0][1]-.025)<1e-11)
assert.ok(Math.abs(valveSection(1).margin-.025)<1e-11)
assert.ok(Math.abs(valveSection(11/12).margin)<1e-11)
assert.equal(world.frozen,joint.frozen)
console.log("Human frame, signed reciprocals, finite Valve controls and retained witness checks passed.")
