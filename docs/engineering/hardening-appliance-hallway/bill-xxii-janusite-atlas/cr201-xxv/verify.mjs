import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {readFileSync} from "node:fs"
import {AtRestEmbodiedCob} from "../../../../../assets/js/at-rest-embodied-cob.js"

const path = "assets/js/at-rest-embodied-cob.js"
assert.equal(readFileSync(path,"utf8"), execFileSync("git",["show","bed48044:"+path],{encoding:"utf8"}))
const hook = Object.create(AtRestEmbodiedCob.prototype)
const commands = []
const actions = []
const status = {}
Object.assign(hook,{
  offer: (action, sweep) => actions.push([action,sweep]),
  present: () => {},
  appliance: {nativeAction: (action, data) => commands.push([action,data])},
  part: name => name === "pad" ? {
    setPointerCapture() {},
    getBoundingClientRect: () => ({left:0,top:0,width:600,height:600})
  } : status,
  clear: () => {hook.phase="available"; hook.handoff=null; hook.contact=null},
  phase:"available",
  reading:{chart:"A"}
})
const point = (y,time,id=1) => ({pointerId:id,isPrimary:id===1,button:0,clientX:300,clientY:y,timeStamp:time})
const release = (y,time) => hook.up("pointerup",point(y,time))
hook.down(point(0,0))
release(60,30)
assert.deepEqual(actions.splice(0),[["hold",undefined],["lift",undefined]])
hook.phase="lifted"
hook.down(point(10,40))
release(65,60)
assert.equal(actions.length,0)
hook.down(point(10,70))
release(10,90)
assert.deepEqual(actions.splice(0),[["tap",undefined]])
hook.phase="ready"
hook.down(point(70,100))
release(5,125)
assert.equal(actions.length,0)
hook.down(point(10,140))
hook.up("pointercancel",point(55,160))
assert.deepEqual(actions.splice(0),[["read",undefined]])
hook.phase="lifted"
hook.down(point(10,170))
hook.down(point(12,180,2))
assert.deepEqual(actions.splice(0),[["read",undefined]])
const sweep = [[300,0],[300,54]]
Object.assign(hook,{phase:"ready",handoff:"synthetic-example",crossLocked:false})
hook.sweep(sweep)
assert.equal(commands.length,0)
Object.assign(hook,{crossLocked:true,reading:{chart:"B"}})
hook.sweep(sweep)
assert.equal(commands.length,0)
hook.reading={chart:"A"}
hook.sweep(sweep)
hook.sweep(sweep)
assert.equal(commands.length,1)
assert.equal(commands[0][0],"restep-sweep")
console.log("Embodied client: continuous contact only holds and lifts; fresh tap separated; reverse, cancel, incidental second pointer, absent LOCK, reciprocal chart and repeat dispatch controlled. All native requests intercepted.")
