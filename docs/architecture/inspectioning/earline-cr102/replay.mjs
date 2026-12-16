import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {resolve} from "node:path"
import {pathToFileURL} from "node:url"

const head=execFileSync("git",["rev-parse","HEAD"],{encoding:"utf8"}).trim()
const {SameMaterial}=await import(pathToFileURL(resolve("assets/js/at-rest-same-material.js")))
const binding={token:"fixture-token",reservation:{extent:1}}

function specimen() {
  const parts=new Map()
  const part=key=>{
    if (!parts.has(key)) parts.set(key,{})
    return parts.get(key)
  }
  Object.assign(part("address"),{reportValidity:()=>true,valueAsNumber:1})
  const input={draws:0,refreshes:0,respond:null}
  const presenter=Object.create(SameMaterial.prototype)
  Object.assign(presenter,{
    host:{arcSource:{occasion:1,packet:{chart:"A"}},occasion:1,withdrawArc(){},
      appliance:{sendPreference(_event,_request,reply){input.respond=reply}}},
    binding,part,controls(){input.refreshes++},draw(){input.draws++},
    mount:{wedge:{seam:[],waist_seam:[],monitor:[],here:[]},counts:[[13,0,16],[26,0,32],[39,0,48]]}
  })
  presenter.bind()
  return {presenter,part,input}
}

const preparedRetained={binding,occurrence:{address:1,fraction:[0,1],mark:"R"},chart:"A",staging:{},
  directed:{office:"retained-tunnel",prepared:0.5,phase:0,
    fashioning:[{seventh_first:false,finite:null}],center:{position:"coincident"},
    road:{position:"endpoint"},pointer:null}}
const invalid=specimen()
invalid.input.respond({course:{...preparedRetained,directed:"unavailable"}})
assert.equal(invalid.input.draws,0)
assert.equal(invalid.input.refreshes,2)
assert.equal(invalid.presenter.reading,undefined)
assert.match(invalid.part("course-status").textContent,/SEVENTH phase unavailable/)
const refused=specimen()
refused.input.respond({course:{...preparedRetained,binding:{...binding,token:"obsolete"}}})
assert.equal(refused.input.draws,0)
assert.match(refused.part("course-status").textContent,/signed occurrence has changed/)
const late=specimen()
late.presenter.host.occasion=2
late.input.respond({course:preparedRetained})
assert.equal(late.input.draws,0)
assert.equal(late.presenter.reading,undefined)
const valid=specimen()
valid.input.respond({course:preparedRetained})
assert.equal(valid.input.draws,1)
assert.equal(valid.input.refreshes,2)
assert.match(valid.part("course-status").textContent,/prepared fraction 0.5 · carried SEVENTH 0/)
process.stdout.write(JSON.stringify({head, scope:"isolated actual presenter, synthetic callback data",
  unavailable:{draws:invalid.input.draws,refreshed:true},obsoleteTokenRefused:true,
  supersededOccasionDiscarded:true,valid:{draws:valid.input.draws,prepared:0.5,carried:0}})+"\n")
