import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {pathToFileURL} from "node:url"

const baseline = await import(pathToFileURL(process.env.PSM_CR095_SEALED_STORY))
const advancing = await import(pathToFileURL(process.env.PSM_CR095_RECIPROCAL_WEDGING))
assert.equal(execFileSync("git",["rev-parse","HEAD"],{encoding:"utf8"}).trim(),
  "768b66a03bc5a8f993a30e770358fc24ecc57b13")

const source = Object.freeze([[0,0,0],[2,0,0],[2,1,0],[0,1,0]].map(Object.freeze))
const receipt = Object.freeze({term:"synthetic unchanged source",turn:2,order:"retained",
  optics:Object.freeze({wedging:Object.freeze({openings:Object.freeze([source])})}),
  receiver:Object.freeze({native:source})})
const make = (screen, aperture) => {
  globalThis.window = {innerWidth:screen[0],innerHeight:screen[1]}
  return advancing.reference(receipt,
    {getBoundingClientRect:()=>({width:aperture[0],height:aperture[1]})},
    ([x,y])=>({x:(x-1)/2,y:y-0.5,z:0}))
}
const before = JSON.stringify(receipt)
const desktop = make([1280,920],[960,540])
const portrait = make([390,844],[350,600])
assert.deepEqual(desktop.screen,[1280,920])
assert.deepEqual(portrait.aperture,[350,600])
assert.notDeepEqual(desktop.projected,portrait.projected)
assert.equal(JSON.stringify(receipt),before)
for (const row of [desktop,portrait]) {
  const [left,right] = row.near
  assert.ok(left[0] < right[0])
  const top = row.near[2]
  assert.equal((right[0]-left[0])/(left[1]-top[1]),2)
}

const appointed = {order:["seventh","near","far","eighth"],target:[0,0,8]}
const late = {...appointed,order:["near","far","seventh","eighth"]}
assert.equal(baseline.orderedSightline({visible:appointed}),appointed)
assert.equal(baseline.orderedSightline({visible:late}),null)
assert.deepEqual(late.order,["near","far","seventh","eighth"])

process.stdout.write(JSON.stringify({
  scope:"synthetic CSS pixel reference with immutable native material; no alternate mounted aperture",
  desktop,portrait,sameSource:true,leftToRight:true,unchangedAspect:2,
  signedOrder:{appointed:appointed.order,lateReadbackRetained:late.order,lateOrdinaryStation:false}
})+"\n")
