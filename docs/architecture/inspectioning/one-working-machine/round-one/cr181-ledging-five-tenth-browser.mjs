import assert from "node:assert/strict"
import {spawn} from "node:child_process"
import {existsSync,mkdtempSync,readFileSync,rmSync,writeFileSync,renameSync} from "node:fs"
import {join} from "node:path"
import {setTimeout as delay} from "node:timers/promises"

const scratch=process.env.GOBBS_TUPLES_SCRATCH
const route="http://127.0.0.1:"+process.env.GOBBS_TUPLES_PORT+"/machine/at-rest"
assert.match(route,/^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
const fixture=JSON.parse(readFileSync(join(scratch,"browser-fixture.json"),"utf8"))
const results=[]
for(const [side,width,height,touch] of [["b",1280,920,false]]) {
  const profile=mkdtempSync(join(scratch,"chromium-"))
  const chrome=spawn(process.env.GOBBS_TUPLES_CHROMIUM??"chromium",[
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
        form.querySelector("#profile_name").value=${JSON.stringify(fixture[side])};
        form.querySelector("#profile_password").value="synthetic-private-passphrase";
        form.requestSubmit(form.querySelector('[name="profile[action]"][value="return"]'));
      })()`)
      await until("!!document.querySelector('.phx-connected #steward-authenticated')")
    }
    const selectNinth = async () => {
      await until("!!document.querySelector('.phx-connected #steward-authenticated')")
      await until(app+"?.context?.standing")
      assert.equal(await evaluate(query("#at-rest")+".dataset.build"),fixture.build)
      await open("#at-rest-things")
      await activate("#at-rest-choice-ninth-perch")
      await until(app+"?.context?.selected?.id === 'ninth-perch'")
    }
    const metadata = () => evaluate(`new Promise(resolve=>{
      const a=${app};
      a.sendPreference("at-rest-harbor-exchange",{
        action:"metadata",purpose:"harbor-regard",source:a.context.selected.source,
        invitation:${JSON.stringify(fixture.invitation)}
      },resolve)
    })`)
    await signIn()
    await selectNinth()
    const before = await read()
    const preview = await metadata()
    assert.equal(preview.marble?.receiving_chart,"B",preview.refusal)
    for(const chart of Object.values(preview.marble.charts)) {
      assert.equal(chart.installed_join,null)
      assert.equal(chart.stations.length,17)
    }
    assert.equal(preview.receipt,null)
    assert.deepEqual(await read(),before)
    writeFileSync(join(scratch,"pre-done"),"ok",{mode:0o600})
    for(let i=0;!existsSync(join(scratch,"may-respond"))&&i<200;i++) await delay(100)
    assert.ok(existsSync(join(scratch,"may-respond")))
    const elected = await evaluate(`new Promise(resolve=>{
      const a=${app};
      a.sendPreference("at-rest-harbor-exchange",{
        action:"respond",purpose:"harbor-regard",source:a.context.selected.source,
        invitation:${JSON.stringify(fixture.invitation)},ticket:${JSON.stringify(preview.ticket)},
        answer:"receive-hailing"
      },resolve)
    })`)
    assert.ok(elected.receipt,elected.refusal)
    writeFileSync(join(scratch,"respond-done"),"ok",{mode:0o600})
    for(let i=0;!existsSync(join(scratch,"post-ready"))&&i<200;i++) await delay(100)
    assert.ok(existsSync(join(scratch,"post-ready")))
    const after = await metadata()
    assert.equal(after.receipt?.optical_approach?.finite_following,null,after.refusal)
    assert.deepEqual(after.receipt,elected.receipt)
    assert.equal(after.marble,undefined)
    assert.equal(after.receipt.finite_receiving.common_forward_light,false)
    await send("Page.reload")
    await selectNinth()
    const reload = await metadata()
    assert.deepEqual(reload.receipt,after.receipt)
    assert.equal(reload.marble,undefined)
    const fromReload = await read()
    assert.equal(fromReload.turn,before.turn)
    assert.equal(fromReload.sequence,before.sequence)
    assert.deepEqual(fromReload.receipt,before.receipt)
    assert.equal(exceptions.length,0)
    results.push({
      receiver:"separate authorized synthetic B",
      input:"desktop connected NINTH",
      chartStations:[17,17],
      preReceiptInstalledJoins:[null,null],
      receiverTurnBefore:before.turn,
      receiverTurnAfter:fromReload.turn,
      receiverSequenceBefore:before.sequence,
      receiverSequenceAfter:fromReload.sequence,
      sameReceiptOnReload:true,
      postReceiptMarbleAbsent:true,
      postReceiptFollowing:null
    })
    ws.close()
  } finally {
    chrome.kill()
    for(let i=0;chrome.exitCode===null&&chrome.signalCode===null&&i<50;i++) await delay(50)
    rmSync(profile,{recursive:true,force:true,maxRetries:5,retryDelay:50})
  }
}
const output=join(scratch,"browser-result.json")
writeFileSync(output+".tmp",JSON.stringify(results[0],null,2)+"\n",{mode:0o600})
renameSync(output+".tmp",output)
