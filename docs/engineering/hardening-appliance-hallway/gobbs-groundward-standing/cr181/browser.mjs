import assert from "node:assert/strict"
import {spawn} from "node:child_process"
import {existsSync,mkdtempSync,readFileSync,rmSync,writeFileSync,renameSync} from "node:fs"
import {join} from "node:path"
import {setTimeout as delay} from "node:timers/promises"

const scratch=process.env.GOBBS_HAIL_SCRATCH
const route="http://127.0.0.1:"+process.env.GOBBS_HAIL_PORT+"/machine/at-rest"
assert.match(route,/^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
const fixture=JSON.parse(readFileSync(join(scratch,"browser-fixture.json"),"utf8"))
const [width,height,touch]=[1280,920,false]
{
  const profile=mkdtempSync(join(scratch,"chromium-"))
  const chrome=spawn(process.env.GOBBS_HAIL_CHROMIUM??"chromium",[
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
    await until(app+"?.context?.standing?.turn === 0")
    assert.equal(await evaluate(query("#at-rest")+".dataset.build"),fixture.build)
    await open("#at-rest-things")
    await activate("#at-rest-choice-ninth-perch")
    await until(app+"?.context?.selected?.id === 'ninth-perch'")
    const ask = (action, fields={}) => evaluate(`new Promise(resolve=>{
      const a=${app};
      a.sendPreference("at-rest-harbor-exchange",{
        action:${JSON.stringify(action)},purpose:"harbor-regard",source:a.context.selected.source,
        invitation:${JSON.stringify(fixture.invitation)},...${JSON.stringify(fields)}
      },resolve)
    })`)

    const entered=await read()
    const stale=await ask("respond",{answer:"receive-hailing",ticket:"stale"})
    assert.ok(stale.refusal)
    const offer=await ask("metadata")
    assert.ok(offer.ticket,JSON.stringify(offer).slice(0,200))
    assert.equal(offer.review.projected_hailing.registration,fixture.projected.registration)
    assert.deepEqual(offer.review.projected_hailing,fixture.projected)
    assert.equal(offer.review.projected_hailing.toward.regarding_from,"own TWO")
    const prepared=offer.marble.charts.B.installed_join
    assert.equal(prepared.registration,fixture.projected.registration)
    const accepted=await ask("respond",{ticket:offer.ticket,answer:"receive-hailing"})
    assert.ok(accepted.hailingReceived,JSON.stringify(accepted).slice(0,200))
    const receipt=accepted.receipt
    assert.deepEqual(receipt.projected_hailing,offer.review.projected_hailing)
    assert.deepEqual(receipt.optical_approach.finite_following.screen,receipt.receiving.screen)
    assert.equal(receipt.optical_approach.finite_following.common_forward_point,null)
    assert.notDeepEqual(receipt.optical_approach.approaching.ray.origin,receipt.optical_approach.approaching.light.origin)
    const latter=await ask("metadata")
    assert.deepEqual(latter.receipt,receipt)

    await send("Page.reload",{ignoreCache:true})
    await until("!!document.querySelector('.phx-connected #steward-authenticated')")
    await until(app+"?.context?.standing?.turn === 0")
    await open("#at-rest-things")
    await activate("#at-rest-choice-ninth-perch")
    await until(app+"?.context?.selected?.id === 'ninth-perch'")
    const after=await ask("metadata")
    assert.deepEqual(after.receipt,receipt)
    const exited=await read()
    assert.equal(exited.sequence,entered.sequence)
    assert.equal(exited.turn,entered.turn)
    assert.deepEqual(exceptions,[])
    const done=join(scratch,"browser-done.json")
    writeFileSync(done+".next",JSON.stringify({
      receipt,after_reload:true,stale_ticket_refused:true,
      sequence:exited.sequence,turn:exited.turn,exact_projected_receipt:true
    }),{mode:0o600})
    renameSync(done+".next",done)
    console.log("The authenticated recipient elected Hailing and reloaded the exact projected registration and finite Screen reading.")
    ws.close()
  } finally {
    chrome.kill()
    if(chrome.exitCode===null&&chrome.signalCode===null) await new Promise(done=>chrome.once("exit",done))
    rmSync(profile,{recursive:true,force:true})
  }
}
