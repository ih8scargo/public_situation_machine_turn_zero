import assert from "node:assert/strict"
import {spawn} from "node:child_process"
import {mkdtemp, rm} from "node:fs/promises"
import {tmpdir} from "node:os"
import {join} from "node:path"
import {once} from "node:events"
import {setTimeout as pause} from "node:timers/promises"

assert(process.env.BROWSER_BIN, "Set BROWSER_BIN to a Chromium executable")
const profile = await mkdtemp(join(tmpdir(),"convergence-inspectioning-"))
const browser = spawn(process.env.BROWSER_BIN,[
  "--headless=new","--no-sandbox","--remote-debugging-port=0",`--user-data-dir=${profile}`,"about:blank"
],{stdio:["ignore","ignore","pipe"]})
const exited = once(browser,"exit")
let socket
try {
  const port = await Promise.race([
    new Promise(resolve=>{
      let error=""
      browser.stderr.on("data",data=>{
        error+=data
        const match=error.match(/DevTools listening on ws:\/\/127\.0\.0\.1:(\d+)/)
        if(match)resolve(match[1])
      })
    }),
    pause(6000).then(()=>{throw Error("No DevTools port")})
  ])
  const base=`http://127.0.0.1:${port}`
  const target=(await (await fetch(base+"/json/list")).json()).find(item=>item.type==="page" && item.url==="about:blank")
  assert.ok(target)
  socket=new WebSocket(target.webSocketDebuggerUrl)
  await once(socket,"open")
  let id=0
  const pending=new Map()
  const exceptions=[]
  socket.addEventListener("message",e=>{
    const r=JSON.parse(e.data)
    if(r.method==="Runtime.exceptionThrown")exceptions.push(r.params.exceptionDetails.exception?.description ?? r.params.exceptionDetails.text)
    if(pending.has(r.id)){
      const {resolve,reject}=pending.get(r.id)
      pending.delete(r.id)
      if(r.error)reject(r.error)
      else resolve(r.result)
    }
  })
  const call=(method,params={})=>new Promise((resolve,reject)=>{
    pending.set(++id,{resolve,reject});socket.send(JSON.stringify({id,method,params}))
  })
  const evaluate=async expression=>{
    const r=await call("Runtime.evaluate",{expression,returnByValue:true})
    assert.equal(r.exceptionDetails,undefined)
    return r.result.value
  }
  await call("Runtime.enable")
  await call("Page.enable")
  await call("Emulation.setDeviceMetricsOverride",{width:1360,height:940,deviceScaleFactor:1,mobile:false})
  const navigate = async url => assert.equal((await call("Page.navigate",{url})).errorText,undefined)
  const wait = async expression => {
    for(let i=0;i<100;i++){
      if(await evaluate(expression))return
      await pause(100)
    }
    throw Error("Timed out awaiting " + expression)
  }
  await navigate(process.env.CONVERGENCE_VIEWER ?? new URL("./viewer.html",import.meta.url).href)
  await wait("typeof convergenceWitness === 'function' && Number(document.querySelector('#canvas').dataset.draws) > 1")
  const witness=()=>evaluate("convergenceWitness()")
  const initial=await witness()
  const raw=await evaluate("document.querySelector('#source').textContent")
  assert.equal(await evaluate("document.querySelectorAll('#tabs button').length"),8)
  const click=id=>evaluate(`document.getElementById(${JSON.stringify(id)}).click()`)
  const card=async id=>evaluate(`(()=>{const x=document.querySelector('#card');x.value=${JSON.stringify(id)};x.dispatchEvent(new Event('change'));return document.querySelector('#numbers').textContent})()`)
  const tab=i=>evaluate(`document.querySelectorAll('#tabs button')[${i}].click()`)
  for(let i=0;i<8;i++){await tab(i);assert.equal((await witness()).scene,i)}
  await evaluate("document.querySelector('#layer-eight').click()")
  assert.ok(!(await witness()).layers.includes("eight"))
  await click("fit")
  const camera=(await witness()).camera
  const [x,y]=await evaluate("(()=>{const r=document.querySelector('#canvas').getBoundingClientRect();return [Math.round(r.x+r.width/2),Math.round(r.y+r.height/2)]})()")
  await call("Input.dispatchMouseEvent",{type:"mouseWheel",x,y,deltaX:0,deltaY:-110})
  await wait(`convergenceWitness().camera.scale !== ${camera.scale}`)
  await call("Input.dispatchMouseEvent",{type:"mousePressed",x,y,button:"left",buttons:1,clickCount:1})
  await call("Input.dispatchMouseEvent",{type:"mouseMoved",x:x+50,y:y+14,button:"left",buttons:1})
  await wait(`convergenceWitness().camera.az !== ${camera.az}`)
  await call("Input.dispatchMouseEvent",{type:"mouseReleased",x:x+50,y:y+14,button:"left",clickCount:1})
  const center=(await witness()).camera.center
  await evaluate("document.querySelector('#canvas').dispatchEvent(new KeyboardEvent('keydown',{key:'ArrowLeft',shiftKey:true}))")
  assert.notDeepEqual((await witness()).camera.center,center)
  await click("select")
  assert.deepEqual((await witness()).selection,{address:"room-ribbon:1/63",confirmed:false})
  await click("confirm")
  assert.equal((await witness()).selection.confirmed,true)
  assert.match(await card("room"),/staging_for_standing/)
  assert.match(await card("chair"),/BLOCKED protected_acquisition/)
  assert.match(await card("stale"),/inherited_projection_binding_changed/)
  await tab(5)
  assert.ok((await witness()).layers.includes("along"))
  await tab(6)
  for(const expected of [3,1,2]){await click("lantern");assert.equal((await witness()).lanterns,expected)}
  await click("home")
  assert.deepEqual(await witness(),initial)
  assert.equal(await evaluate("document.querySelector('#source').textContent"),raw)
  assert.equal(initial.receipt,null)
  assert.equal(initial.payout,0);assert.equal(initial.acquired,0)
  console.log("Detached Chromium passed eight states, visibility, fit, pointer orbit, zoom, keyboard pan, selection/confirmation, ROOM/CHAIR/stale readback, Lanterning, exact Return and frozen source.")

  if(process.env.CONVERGENCE_DIORAMA){
    await navigate(process.env.CONVERGENCE_DIORAMA)
    await wait("document.querySelector('#diorama-at-rest')?.dataset.ready === 'true'")
    const read = () => evaluate("JSON.parse(document.querySelector('#diorama-at-rest').dataset.apertureRecord)")
    const guard = () => evaluate(`(() => {
      const h=document.querySelector('#diorama-at-rest'), r=JSON.parse(h.dataset.apertureRecord);
      const story=JSON.parse(document.querySelector('#diorama-record-text').textContent).storybooking;
      return {world:h.dataset.worldDigest, frozen:h.dataset.frozenPoseDigest, rest:h.dataset.restDigest,
        footings:r.lanterning.Footings, revision:story.revision, purchase:story.purchase, hold:story.hold, sealed:story.sealed}
    })()`)
    const fixed=await guard()
    assert.equal((await read()).lanterning.count,1)
    for(const expected of [2,3,1]){
      await click("diorama-lanterns")
      await wait(`JSON.parse(document.querySelector('#diorama-at-rest').dataset.apertureRecord).lanterning.count === ${expected}`)
      assert.deepEqual(await guard(),fixed)
    }
    console.log("Standing Diorama Lanterning · ONE → TWO → THREE → ONE. World, rigid SIX, frozen pose, acquired Footings and exposed Storybooking state invariant. No new payout field asserted.")
  }
  assert.deepEqual(exceptions,[])
} finally {
  socket?.close()
  browser.kill()
  await exited
  await rm(profile,{recursive:true,force:true,maxRetries:3})
}
