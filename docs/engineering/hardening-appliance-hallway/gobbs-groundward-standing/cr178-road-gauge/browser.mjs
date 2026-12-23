import assert from "node:assert/strict"
import {spawn} from "node:child_process"
import {existsSync,mkdtempSync,readFileSync,rmSync,writeFileSync,renameSync} from "node:fs"
import {join} from "node:path"
import {setTimeout as delay} from "node:timers/promises"

const scratch=process.env.GOBBS_ROAD_SCRATCH
const route="http://127.0.0.1:"+process.env.GOBBS_ROAD_PORT+"/machine/at-rest"
assert.match(route,/^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
const fixture=JSON.parse(readFileSync(join(scratch,"browser-fixture.json"),"utf8"))
const [width,height,touch]=[1280,920,false]
{
  const profile=mkdtempSync(join(scratch,"chromium-"))
  const chrome=spawn(process.env.GOBBS_ROAD_CHROMIUM??"chromium",[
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
    const signIn = async () => {
      await until("!!document.querySelector('.phx-connected #steward-credentials')")
      await open("#steward-profile")
      await evaluate(`(()=>{
        const form=document.querySelector("#steward-credentials");
        form.querySelector("#profile_name").value=${JSON.stringify(fixture.name)};
        form.querySelector("#profile_password").value="synthetic-private-passphrase";
        form.requestSubmit(form.querySelector('[name="profile[action]"][value="return"]'));
      })()`)
      await until("!!document.querySelector('.phx-connected #steward-authenticated')")
    }
    await signIn()
    await until("!!"+app+"?.context?.restep?.prepared")
    assert.equal(await evaluate(query("#at-rest")+".dataset.build"),fixture.build)
    const entry=await read()
    assert.equal(entry.turn,0)
    assert.equal(entry.sequence,fixture.sequence)
    assert.equal(entry.pocket,"rooming:pretend/01/pocketing/02")
    assert.deepEqual(entry.address,[0,0])
    assert.equal(entry.receipt,null)
    assert.equal(entry.token,false)
    const write = (name,payload) => {
      const path=join(scratch,name)
      writeFileSync(path+".next",JSON.stringify(payload),{mode:0o600})
      renameSync(path+".next",path)
    }
    const gauge = async () => {
      await open("#at-rest-understage")
      await activate('[data-understage="gauge"]')
      await until("!!"+query("#at-rest-furnishing-gauge"))
    }
    const ask = (mode,input={}) =>
      evaluate(`new Promise(resolve=>${app}.gaugeTreadmillEvent(${JSON.stringify(mode)},${JSON.stringify(input)},resolve))`)

    await gauge()
    const early = await ask("begin",{direction:"forward"})
    assert.equal(early.refusal,"Recover the signed Road or Return from the current tick.")
    assert.equal(early.ticket,undefined)
    write("browser-before.json",early)
    const readyPath=join(scratch,"road-ready.json")
    for(let i=0; !existsSync(readyPath)&&i<600; i++) await delay(300)
    const ready=JSON.parse(readFileSync(readyPath,"utf8"))

    // Sign back into the same profile after native filing renewed its credential.
    await send("Page.navigate",{url:route})
    await signIn()
    await until(app+"?.context?.standing?.turn === 1")
    const acquired=await read()
    assert.equal(acquired.sequence,ready.sequence)
    await gauge()
    const {ticket,course,refusal}=await ask("begin",{direction:"forward"})
    assert.ok(ticket,refusal)
    assert.equal(course.source.holding,"personal")
    assert.equal(course.source.turn,ready.turn)
    assert.equal(course.source.road_revision,ready.roadRevision)
    assert.ok((await ask("begin",{direction:"forward"})).refusal)
    const acceleration=course.settings.working
    const elapsed=course.tick_seconds
    const drive={distance:course.drive.distance+acceleration*elapsed*elapsed/2,
      velocity:acceleration*elapsed,reverse:false}
    assert.ok((await ask("step",{ticket,drive:course.drive})).refusal)
    assert.ok((await ask("step",{ticket:"foreign",drive})).refusal)
    const stale = await evaluate(`new Promise(resolve=>{
      const a=${app}, c=a.context, g=a.element("toy-gauge").dataset;
      a.hook.pushEvent("at-rest-bounded-furnishing",{
        mode:"gauge",treadmill:"step",request:1,station:g.station,thing:g.thingId,
        source:g.source,purpose:g.purpose,scope:c.scope,geometry_revision:c.geometry_revision,
        receiver_revision:[],ticket:${JSON.stringify(ticket)},drive:${JSON.stringify(drive)}
      },resolve)
    })`)
    assert.match(stale.refusal,/current signed Gauge station/)
    const issued=await ask("step",{ticket,drive})
    assert.ok(issued.tick,JSON.stringify(issued))
    const {tick}=issued
    assert.equal(tick.tick_id,course.tick_id)
    assert.equal(tick.station_arrival,null)
    assert.equal(tick.realized.current,drive.distance)
    assert.ok(tick.road_point.on_segment && tick.road_point.inverse_residual<1e-12)
    assert.deepEqual((await ask("read",{ticket})).tick,tick)
    assert.ok((await ask("step",{ticket,drive})).refusal)
    assert.equal((await ask("return",{ticket})).returned,true)
    assert.ok((await ask("step",{ticket,drive})).refusal)
    await activate('[data-understage="return"]')
    await until("!"+query("#at-rest-understage")+".open")
    await send("Page.reload",{ignoreCache:true})
    await until("!!document.querySelector('.phx-connected #steward-authenticated')")
    await until(app+"?.context?.standing?.turn === 1")
    const fin=await read()
    assert.equal(fin.sequence,acquired.sequence)
    assert.deepEqual(fin.receipt,acquired.receipt)
    assert.deepEqual(exceptions,[])
    write("browser-after.json",{ticketIssued:true,exactReadback:true,returned:true,
      scrubRefused:true,foreignTicketRefused:true,staleReceiverRefused:true,duplicateRefused:true,
      reload:{turn:fin.turn,sequence:fin.sequence},tick})
    console.log("TURN 0 Gauge refused; TURN 1 Gauge issued one directed tick and returned.")
    ws.close()
  } finally {
    chrome.kill()
    if(chrome.exitCode===null&&chrome.signalCode===null) await new Promise(done=>chrome.once("exit",done))
    rmSync(profile,{recursive:true,force:true})
  }
}
