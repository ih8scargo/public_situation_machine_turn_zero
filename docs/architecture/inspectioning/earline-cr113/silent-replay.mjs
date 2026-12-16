// Silent witness. Execute the existing consumer with an in-memory Tone double.
// Run with: node --experimental-vm-modules docs/architecture/inspectioning/earline-cr113/silent-replay.mjs
import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"
import vm from "node:vm"

const onOnSource = await readFile("assets/js/at-rest-aperture.js", "utf8")
const soundingSource = await readFile("assets/js/at-rest-sounding.js", "utf8")
const context = vm.createContext({})
const notes = []
const master = []
const audio = {state:"running", addEventListener(){}, removeEventListener(){}}
let starts = 0
let startGate

class Gain {
  constructor() {
    this.gain = {
      rampTo(value) { master.push(value) },
      setValueAtTime() {},
      linearRampToValueAtTime() {}
    }
  }
  connect() { return this }
  dispose() { this.disposed = true }
}

class Oscillator {
  constructor(hz, type) {
    this.type = type
    this.startHz = hz
    this.frequency = {
      setValueAtTime: value => { this.startHz = value },
      exponentialRampToValueAtTime: value => { this.endHz = value }
    }
  }
  connect() { return this }
  start() { notes.push(this); return this }
  stop() { return this }
  dispose() { this.disposed = true }
}

const tone = {
  Gain, Oscillator, Meter: Gain,
  getContext: () => ({rawContext:audio}),
  getDestination: () => ({}),
  now: () => 0,
  start: async () => { starts++; await startGate }
}
const module = new vm.SourceTextModule(soundingSource, {context})
await module.link(specifier => {
  assert.equal(specifier, "tone")
  return new vm.SyntheticModule(Object.keys(tone), function() {
    for (const [name, value] of Object.entries(tone)) this.setExport(name, value)
  }, {context})
})
await module.evaluate()

function control() {
  return {
    listeners: {},
    addEventListener(name, callback) { this.listeners[name] = callback },
    setAttribute() {},
    click(isTrusted = true) { return this.listeners.click({isTrusted}) }
  }
}

const elements = new Map()
const root = {
  querySelector(selector) {
    if (!elements.has(selector)) elements.set(selector, control())
    return elements.get(selector)
  }
}
const sounding = new module.namespace.AtRestSounding(root, new AbortController().signal, () => {})
await root.querySelector('[data-sound="enable"]').click(false)
assert.equal(starts, 0)
assert.equal(notes.length, 0)
await root.querySelector('[data-sound="enable"]').click()
assert.equal(starts, 1)
assert.equal(notes.length, 0)

assert.match(sounding.native({ratio:0}), /ratio refuses/)
assert.match(sounding.native({ratio:1.1}), /ratio refuses/)
assert.match(sounding.native({ratio:.08}), /80–880/)
assert.equal(notes.length, 0)
assert.match(sounding.native({ratio:.8}), /440.0 → 352.0/)
const previous = notes.at(-1)
assert.equal(previous.type, "sine")
assert.match(sounding.native({ratio:.1}), /800.0 → 80.0/)
assert.equal(previous.disposed, true)
const bounded = notes.at(-1)
sounding.apply({muted:true})
assert.equal(bounded.disposed, true)
assert.match(sounding.native({ratio:.8}), /off, muted or at zero/)
sounding.apply({muted:false,level:0})
assert.match(sounding.native({ratio:.8}), /off, muted or at zero/)
sounding.apply({level:100})
assert.equal(master.at(-1), .15)

sounding.receiveScope("current")
const event = {scope:"current",kind:"Selectioning",sound:"THUMP/CLUNK",sequence:2}
const preSelection = notes.length
sounding.selection({...event,scope:"previous"})
sounding.selection(event)
sounding.selection(event)
sounding.selection({...event,sequence:1})
assert.equal(notes.length, preSelection + 1)
assert.deepEqual([notes.at(-1).startHz, notes.at(-1).endHz],[120,46])

const method = (name, after) => {
  const start = onOnSource.indexOf("  "+name+"(")
  const end = onOnSource.indexOf("\n  "+after+"(",start)
  assert.ok(start >= 0 && end > start)
  return onOnSource.slice(start,end)
}
const appliance = vm.runInNewContext("({"+method("requestOnOn","regardClosure")+
  ","+method("resetOnOn","renderArchitecture")+"})")
const replies = []
Object.assign(appliance,{
  architecture:{section:"on-on",draw(){}},
  context:{scope:"current"},
  onOnToken:"signed-fixture-token",
  sounding,
  element: name => root.querySelector(name),
  sendPreference: (event, data, done) => replies.push({event,data,done}),
  renderArchitecture(){},
  cancelOnOnDrag(){}
})

let noteCount = notes.length
appliance.requestOnOn("sound")
appliance.requestOnOn("sound")
assert.equal(replies.length, 1)
replies.shift().done({refusal:"Current source refuses Sounding."})
assert.equal(notes.length, noteCount)
assert.match(root.querySelector("on-on-sound-reading").textContent,/refuses/)

appliance.requestOnOn("sound")
const lateSource = replies.shift()
appliance.context = {scope:"replacement"}
lateSource.done({sound:{ratio:.8}})
assert.equal(notes.length, noteCount)

appliance.requestOnOn("sound")
replies.shift().done({sound:{ratio:.8}})
const live = notes.at(-1)
assert.equal(notes.length, ++noteCount)
appliance.requestOnOn("sound")
replies.shift().done({refusal:"Exact source became unavailable."})
assert.equal(live.disposed,undefined)
assert.equal(notes.length,noteCount)
appliance.requestOnOn("sound")
const lateReturn = replies.shift()
appliance.resetOnOn()
assert.equal(live.disposed,true)
lateReturn.done({sound:{ratio:.8}})
assert.equal(notes.length,noteCount)

sounding.destroy()
assert.ok(notes.every(note=>note.disposed))
let releaseEnable
startGate = new Promise(resolve => { releaseEnable = resolve })
const removed = new module.namespace.AtRestSounding(root, new AbortController().signal, () => {})
const enabling = removed.resume({isTrusted:true})
removed.destroy()
releaseEnable()
await enabling
assert.ok(removed.output)
assert.equal(notes.length,noteCount)
removed.destroy()
console.log(JSON.stringify({
  trustedEnableQuiet:true, mutedOrZeroQuiet:true, boundedComparison:[[440,352],[800,80]],
  selectionCue:[120,46], duplicateSelectionDiscarded:true, repeatedInFlightCollapsed:true,
  refusedFromIdleQuiet:true, priorPreviewPersistsOnNewRefusal:true, lateEnableBuildsNodesAfterDestroy:true,
  changedSourceReplyDiscarded:true, returnedReplyDiscarded:true, noAudioDevice:true
}))
