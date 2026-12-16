import assert from "node:assert/strict"
import test from "node:test"
import {readFile} from "node:fs/promises"
import vm from "node:vm"
import {scoreAt, AtRestScore, OperatorClock} from "../../assets/js/at-rest-score.js"

const plan={ticks:5,level:.04,choice:{pattern:"X.x.",pulse:200},events:[
  {tick:0,frame:1,span:3,words:2,text:"word",notes:1,hz:420,ratio:[7,6],octave:0,marks:[1,4]},
  {tick:3,frame:2,span:2,words:0,text:"",notes:0,hz:null,ratio:[1,1],octave:0,marks:[1,4]}]}

test("duration, silence and accent pattern have independent periods",()=>{
  assert.equal(scoreAt(plan,1,false).text,"word")
  assert.equal(scoreAt(plan,2,false).text,"")
  assert.equal(scoreAt(plan,3,false).event.hz,null)
  assert.equal(scoreAt(plan,5,false),null)
  const step=scoreAt(plan,10005,true)
  assert.equal(step.event.frame,1)
  assert.equal(step.stroke,".")
})

test("a retired callback cannot schedule another pulse",()=>{
  const stale=Object.create(AtRestScore.prototype)
  Object.assign(stale,{plan,serial:5})
  stale.advance(4)
  assert.equal(stale.timer,undefined)
})

test("an observed material receipt alone can mark a local TURN interval",()=>{
  const clock=Object.create(OperatorClock.prototype)
  Object.assign(clock,{ms:500,reading:{textContent:""}})
  const before={scope:"A",standing:{turn:1}}
  const acquired={scope:"A",standing:{turn:2},restep:{acquired:{turn:2}}}
  clock.observe(before,{...before,restep:{token:"lock"}})
  assert.equal(clock.reading.textContent,"")
  clock.observe(before,acquired)
  assert.match(clock.reading.textContent,/TURN 2/)
  clock.observe(acquired,acquired)
  assert.doesNotMatch(clock.reading.textContent,/spacing/)
  clock.observe(acquired,{...acquired,restep:{acquired:{turn:3}},standing:{turn:3}})
  assert.match(clock.reading.textContent,/observed spacing/)
})

test("score and percussion use the existing bounded master and dispose on mute",async()=>{
  const src=await readFile("assets/js/at-rest-sounding.js","utf8")
  const Sound=vm.runInNewContext(src.slice(src.indexOf("export class")).replace("export class","class")+"\nAtRestSounding")
  const sound=Object.create(Sound.prototype)
  Object.assign(sound,{voices:new Map(),test:{disabled:true},preferences:{},render(){}})
  const plays=[]
  sound.play=(a,b,duration,gain)=>{
    const voice={dispose(){this.disposed=true}}
    sound.voices.set(voice,{dispose(){}})
    plays.push({a,b,duration,gain,voice})
    return voice
  }
  const beat=scoreAt(plan,0,true)
  sound.scorePulse(beat,.04,true,200,0)
  sound.test.disabled=false
  sound.scorePulse(beat,0,true,200,0)
  assert.equal(plays.length,0)
  sound.scorePulse(beat,.04,true,200,0)
  assert.deepEqual(plays.map(x=>x.a),[160,420])
  assert.ok(plays.reduce((v,x)=>v+x.gain*.15,0)<=.04+1e-12)
  sound.apply({muted:true})
  assert.ok(plays.every(x=>x.voice.disposed))
  assert.equal(sound.voices.size,0)
})
