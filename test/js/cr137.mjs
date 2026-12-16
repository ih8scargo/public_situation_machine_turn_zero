import test from "node:test"
import assert from "node:assert/strict"
import {readFileSync} from "node:fs"
import {plate} from "../../assets/js/reciprocal-bearings.js"

const source = JSON.parse(readFileSync(new URL("../../docs/engineering/hardening-appliance-hallway/gobbs-cr137/bearings.json", import.meta.url)))
test("bearing selection changes the signed line while preserving source arrays",()=>{
  const d = structuredClone(source)
  const a = plate(d,144)
  const b = plate({...d,line:"pretend"},144)
  assert.match(a,/ACTUAL/)
  assert.match(b,/PRETEND/)
  for (const image of [a,b]) {
    assert.match(image,/TWO line/)
    assert.match(image,/Crossing → RE-STEPPING Wall/)
    assert.match(image,/YELLOW/)
    assert.doesNotMatch(image,/NaN|undefined|Infinity/)
  }
  assert.notEqual(plate(d,12),plate(d,24))
  assert.deepEqual(source,d)
})
test("an unelected section never borrows a cap from another occurrence",()=>{
  const rim = source.mouth[0].slice(0,4)
  assert.match(plate(source,0,source.here,{cap:rim,seventh:source.four.crossing}),/#884b98/)
  assert.doesNotMatch(plate(source,0,source.here,{state:"prospective"}),/#884b98/)
})
