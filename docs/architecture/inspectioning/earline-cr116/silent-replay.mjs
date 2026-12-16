// Silent witness. Execute the existing consumer with an in-memory Tone double.
// Run with: node --experimental-vm-modules docs/architecture/inspectioning/earline-cr116/silent-replay.mjs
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


const measurement = {ratio:.95,hz:360,level:.04,endpoint:342,station:3,secure:null}
assert.match(sounding.native({...measurement,ratio:1}), /unavailable/)
assert.match(sounding.native({...measurement,hz:80}), /unavailable/)
assert.match(sounding.native({...measurement,level:.11}), /unavailable/)
assert.equal(notes.length,0)
assert.match(sounding.native(measurement),/360 → 342.000/)
const low = notes.at(-1)
assert.match(sounding.native({...measurement,hz:440,endpoint:418}), /440 → 418.000/)
assert.equal(low.disposed,true)
const voice = notes.at(-1)
sounding.apply({muted:true})
assert.equal(voice.disposed,true)
assert.match(sounding.native(measurement), /muted/)
sounding.apply({muted:false,level:100})
assert.equal(master.at(-1),.15)
const noTone = notes.length
assert.match(sounding.native({...measurement,level:0}), /zero/)
assert.equal(notes.length,noTone)

sounding.receiveScope("current")
const event = {scope:"current",kind:"Selectioning",sound:"THUMP/CLUNK",sequence:2}
sounding.selection({...event,scope:"previous"})
sounding.selection(event)
sounding.selection(event)
sounding.selection({...event,sequence:1})
assert.equal(notes.length,noTone+1)
assert.deepEqual([notes.at(-1).startHz,notes.at(-1).endHz],[120,46])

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
  model:{view:{}},
  onOnToken:"isolated-signed-fixture",
  sounding,
  element: name => root.querySelector(name),
  sendPreference: (event, data, done) => replies.push({event,data,done}),
  renderArchitecture(){},
  cancelOnOnDrag(){}
})

appliance.requestOnOn("sound")
appliance.requestOnOn("sound")
assert.equal(replies.length,1)
replies.shift().done({sound:measurement})
assert.match(root.querySelector("on-on-sound-reading").textContent,/360 → 342.000000 Hz/)
assert.match(root.querySelector("on-on-sound-reading").textContent,/Secure purchase pending/)
const prior = notes.at(-1)
appliance.requestOnOn("sound")
assert.equal(prior.disposed,true)
replies.shift().done({refusal:"Current source refuses Sounding."})
assert.match(root.querySelector("on-on-sound-reading").textContent,/refuses/)
let noteCount = notes.length
appliance.requestOnOn("sound")
const stale = replies.shift()
appliance.context = {scope:"replacement"}
stale.done({sound:measurement})
assert.equal(notes.length,noteCount)
appliance.requestOnOn("sound")
replies.shift().done({sound:measurement})
const returning = notes.at(-1)
appliance.requestOnOn("sound")
const held = replies.shift()
appliance.requestOnOn("return")
assert.equal(returning.disposed,true)
held.done({sound:measurement})
assert.equal(notes.length,++noteCount)
replies.shift().done({returned:true})
assert.equal(sounding.output,null)

for (const end of ["destroy","release"]) {
  let enabled
  startGate = new Promise(resolve => { enabled = resolve })
  const removed = new module.namespace.AtRestSounding(root,new AbortController().signal,()=>{})
  const pending = removed.resume({isTrusted:true})
  removed[end]()
  enabled()
  await pending
  assert.equal(removed.output,null)
  assert.equal(removed.meter,null)
  assert.equal(notes.length,noteCount)
}
sounding.destroy()
assert.ok(notes.every(note=>note.disposed))
console.log(JSON.stringify({
  trustedEnableQuiet:true, mutedOrZeroQuiet:true, boundedProfiles:[[360,342],[440,418]],
  noSilentRetuning:true, duplicateSelectionDiscarded:true, repeatedInFlightCollapsed:true,
  replacedOrRefusedPreviewDisposed:true, staleSourceIgnored:true, returnCancelsQueuedReply:true,
  lateEnableQuietAfterReturnAndDestroy:true, noAudioDevice:true
}))
