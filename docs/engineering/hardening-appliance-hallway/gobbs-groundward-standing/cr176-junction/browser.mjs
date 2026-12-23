import assert from "node:assert/strict"
import {spawn} from "node:child_process"
import {existsSync,mkdtempSync,readFileSync,rmSync,writeFileSync,renameSync} from "node:fs"
import {join} from "node:path"
import {setTimeout as delay} from "node:timers/promises"

const scratch=process.env.GOBBS_JUNCTION_SCRATCH
const route="http://127.0.0.1:"+process.env.GOBBS_JUNCTION_PORT+"/machine/at-rest"
assert.match(route,/^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
const fixture=JSON.parse(readFileSync(join(scratch,"browser-fixture.json"),"utf8"))
const observations=[]

for(const [width,height,touch] of [[1280,920,false],[390,844,true]]) {
  const profile=mkdtempSync(join(scratch,"chromium-"))
  const chrome=spawn(process.env.GOBBS_JUNCTION_CHROMIUM??"chromium",[
    "--headless=new","--no-sandbox","--disable-background-networking","--no-first-run",
    "--use-angle=swiftshader","--enable-unsafe-swiftshader","--remote-debugging-port=0",
    "--user-data-dir="+profile,"about:blank"
  ],{stdio:"ignore"})
  try {
    const portFile=join(profile,"DevToolsActivePort")
    for(let i=0;!existsSync(portFile)&&i<100;i++) await delay(60)
    const port=readFileSync(portFile,"utf8").split("\n")[0]
    const pages=await fetch("http://127.0.0.1:"+port+"/json/list").then(r=>r.json())
    const ws=new WebSocket(pages.find(page=>page.type==="page").webSocketDebuggerUrl)
    await new Promise((ok,reject)=>{ws.addEventListener("open",ok);ws.addEventListener("error",reject)})
    const pending=new Map()
    const exceptions=[]
    let id=0
    ws.addEventListener("message",({data})=>{
      const msg=JSON.parse(data)
      if(msg.id){pending.get(msg.id)(msg);pending.delete(msg.id)}
      if(msg.method==="Runtime.exceptionThrown") exceptions.push(msg.params.exceptionDetails)
    })
    async function send(method,params={}) {
      const key=++id
      const reply=await new Promise(ok=>{pending.set(key,ok);ws.send(JSON.stringify({id:key,method,params}))})
      assert.ok(!reply.error,JSON.stringify(reply.error))
      return reply.result
    }
    async function evaluate(expression) {
      const {result,exceptionDetails}=await send("Runtime.evaluate",{expression,awaitPromise:true,returnByValue:true})
      assert.ok(!exceptionDetails,JSON.stringify(exceptionDetails))
      return result.value
    }
    async function until(expression) {
      for(let i=0;i<240;i++){
        const answer=await evaluate(expression)
        if(answer) return answer
        await delay(100)
      }
      throw new Error("Native browser condition did not settle: "+expression)
    }
    const query=s=>"document.querySelector("+JSON.stringify(s)+")"
    const app="window.liveSocket?.owner(document.querySelector('#at-rest-hook'))?.getHook(document.querySelector('#at-rest-hook'))?.appliance"
    const activate=s=>evaluate(query(s)+".click()")
    const open=async s=>{if(!await evaluate(query(s)+".open")) await activate(s+" > summary")}
    const read=()=>evaluate(`(()=>{const x=${app};return {
      turn:x.context.standing.turn,sequence:x.context.standing.sequence,
      pocket:x.context.restep.prepared?.pocket,address:x.context.restep.prepared?.address,
      draft:x.context.restep.prepared?.draft_revision,receipt:x.context.restep.acquired??null,
      selected:x.context.selected?.id,view:x.aperture.dataset.view,token:!!x.context.restep.token,
      receiver:x.context.receiver_revision
    }})()`)
    await send("Page.enable")
    await send("Runtime.enable")
    await send("Emulation.setDeviceMetricsOverride",{width,height,deviceScaleFactor:1,mobile:touch})
    if(touch) await send("Emulation.setTouchEmulationEnabled",{enabled:true,maxTouchPoints:1})
    await send("Page.navigate",{url:route})
    await until("!!document.querySelector('.phx-connected #steward-credentials')")
    await open("#steward-profile")
    await evaluate(`(()=>{
      const form=document.querySelector("#steward-credentials");
      form.querySelector("#profile_name").value=${JSON.stringify(fixture.name)};
      form.querySelector("#profile_password").value="synthetic-private-passphrase";
      form.requestSubmit(form.querySelector('[name="profile[action]"][value="return"]'));
    })()`)
    await until("!!document.querySelector('.phx-connected #steward-authenticated')")
    await until("!!"+app+"?.context?.restep?.prepared")
    assert.equal(await evaluate(query("#at-rest")+".dataset.build"),fixture.build)
    const entry=await read()
    assert.equal(entry.turn,0)
    assert.equal(entry.sequence,fixture.sequence)
    assert.equal(entry.pocket,"rooming:pretend/01/pocketing/02")
    assert.deepEqual(entry.address,[0,0])
    assert.equal(entry.receipt,null)
    assert.equal(entry.token,false)
    await open("#at-rest-things")
    await activate("#at-rest-choice-ninth-perch")
    await until(query("#at-rest-aperture")+"?.dataset.selected === 'ninth-perch'")
    const entering=await read()

    const top=await evaluate(`(()=>{
      const canvas=document.querySelector("#at-rest-canvas");
      canvas.scrollIntoView({block:"center"});
      const r=canvas.getBoundingClientRect();
      for(const dy of [.13,.1,.15,.17]) for(const dx of [.5,.45,.55,.4,.6,.35,.65]){
        const x=r.left+dx*r.width,y=r.top+dy*r.height;
        if(document.elementFromPoint(x,y)===canvas) return {x,y};
      }
      return null;
    })()`)
    assert.ok(top,"An exposed upper Monitor point exists")
    if(touch) await send("Input.dispatchTouchEvent",{type:"touchStart",touchPoints:[top]})
    else await send("Input.dispatchMouseEvent",{type:"mousePressed",button:"left",clickCount:1,...top})
    await delay(750)
    assert.equal(await evaluate("Boolean("+query("#at-rest-understage")+".open)"),false)
    assert.equal(await evaluate("Boolean("+app+".restepContact)"),false)
    if(touch) await send("Input.dispatchTouchEvent",{type:"touchEnd",touchPoints:[]})
    else await send("Input.dispatchMouseEvent",{type:"mouseReleased",button:"left",clickCount:1,...top})
    assert.deepEqual(await read(),entering)

    // The independent disclosure leaves the authored /02 prepared even while the Gauge is regarded.
    await open("#at-rest-understage")
    await activate('[data-understage="gauge"]')
    await until("!!"+query("#at-rest-furnishing-gauge"))
    const held=await read()
    assert.equal(held.pocket,entering.pocket)
    assert.equal(held.draft,entering.draft)
    assert.deepEqual(held.address,entering.address)
    const begin=await evaluate(`new Promise(resolve=>${app}.gaugeTreadmillEvent("begin",{direction:"forward"},resolve))`)
    assert.equal(begin.refusal,"Recover the signed Road or Return from the current tick.")
    assert.equal(begin.ticket,undefined)
    for(const invalid of ["geometry_revision","receiver_revision","station"]) {
      const r=await evaluate(`new Promise(resolve=>{
        const a=${app}, c=a.context, g=a.element("toy-gauge").dataset;
        const values={mode:"gauge",treadmill:"begin",direction:"forward",request:1,
          station:g.station,thing:g.thingId,source:g.source,purpose:g.purpose,
          scope:c.scope,geometry_revision:c.geometry_revision,receiver_revision:c.receiver_revision};
        values[${JSON.stringify(invalid)}]=null;
        a.hook.pushEvent("at-rest-bounded-furnishing",values,resolve);
      })`)
      assert.equal(r.refusal,"Elect the current signed Gauge station and authenticated Holding.")
      assert.equal(r.ticket,undefined)
    }

    const step=await evaluate(`new Promise(resolve=>${app}.gaugeTreadmillEvent("step",
      {ticket:"absent",drive:{distance:0,velocity:0,reverse:false}},resolve))`)
    assert.equal(step.refusal,"This Gauge requires one current effective directed tick.")
    assert.equal(step.tick,undefined)
    const end=await read()
    assert.equal(end.turn,0)
    assert.equal(end.sequence,entering.sequence)
    assert.equal(end.receipt,null)
    await activate('[data-understage="return"]')
    await until("!"+query("#at-rest-understage")+".open")
    await until(query("#at-rest-aperture")+"?.dataset.view === "+JSON.stringify(entering.view))
    const returned=await read()
    assert.deepEqual(returned,entering)
    await send("Page.reload",{ignoreCache:true})
    await until("!!document.querySelector('.phx-connected #steward-authenticated')")
    await until("!!"+app+"?.context?.restep?.prepared")
    const reload=await read()
    assert.equal(reload.pocket,entering.pocket)
    assert.deepEqual(reload.address,entering.address)
    assert.equal(reload.draft,entering.draft)
    assert.equal(reload.sequence,entering.sequence)
    assert.equal(reload.turn,0)
    assert.equal(reload.receipt,null)
    assert.deepEqual(exceptions,[])
    observations.push({
      width,height,input:touch?"touch":"pointer",turn:reload.turn,sequence:reload.sequence,
      preparedPocket:reload.pocket,address:reload.address,securedLongPress:false,
      alternateUnderstage:true,exactReturn:true,reload:true,firstRefusal:begin.refusal,missingTick:step.refusal
    })
    console.log(width+"×"+height+" · TURN 0 · Gauge begin refused · exact Return and reload")
    ws.close()
  } finally {
    chrome.kill()
    if(chrome.exitCode===null&&chrome.signalCode===null) await new Promise(done=>chrome.once("exit",done))
    rmSync(profile,{recursive:true,force:true})
  }
}
const report=join(scratch,"browser-done.json")
writeFileSync(report+".next",JSON.stringify({observations}))
renameSync(report+".next",report)
