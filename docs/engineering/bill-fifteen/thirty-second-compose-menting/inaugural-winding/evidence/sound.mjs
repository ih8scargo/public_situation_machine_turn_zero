import assert from "node:assert/strict"
import {resolve} from "node:path"
import {pathToFileURL} from "node:url"

const checkout = process.argv[2]
const {AtRestSounding} = await import(pathToFileURL(resolve(checkout,"assets/js/at-rest-sounding.js")))
const pulses = []
const state = {play: (...args) => pulses.push(args)}
const report = []
for (const [id,kind,sound] of [
  ["A","Selectioning","THUMP/CLUNK"],
  ["A","Selectioning","THUMP/CLUNK"],
  ["B","Selectioning","THUMP/CLUNK"],
  ["A","Selectioning","THUMP/CLUNK"],
  ["C","refusal","THUMP/CLUNK"],
  ["D","Selectioning","Class Bell"],
  ["E","canceled","THUMP/CLUNK"]
]) {
  const before = pulses.length
  AtRestSounding.prototype.selection.call(state,{id,kind,sound})
  report.push({id,kind,sound,playCalls:pulses.length-before})
}
assert.deepEqual(report.map(row=>row.playCalls),[1,0,1,1,0,0,0])
console.log(JSON.stringify({
  scope:"Exact consumer method with a call counter. A,B,A injects a delayed old Selectioning ID; no acoustic check or evidence that the native server normally reissues it.",
  report,pulses
},null,2))
