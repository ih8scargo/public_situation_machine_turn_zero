import assert from "node:assert/strict"
import {spawn} from "node:child_process"
import {existsSync,mkdtempSync,readFileSync,rmSync,writeFileSync,renameSync} from "node:fs"
import {join} from "node:path"
import {setTimeout as delay} from "node:timers/promises"

const scratch=process.env.GOBBS_DIRECTIONS_SCRATCH
const route="http://127.0.0.1:"+process.env.GOBBS_DIRECTIONS_PORT+"/machine/at-rest"
assert.match(route,/^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
const fixture=JSON.parse(readFileSync(join(scratch,"browser-fixture.json"),"utf8"))
const results=[]
for(const [side,other,width,height,touch] of [["a","b",1280,920,false],["b","a",390,844,true]]) {
  const profile=mkdtempSync(join(scratch,"chromium-"))
  const chrome=spawn(process.env.GOBBS_DIRECTIONS_CHROMIUM??"chromium",[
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
    await signIn()
    await until(app+"?.context?.standing?.turn === 1")
    assert.equal(await evaluate(query("#at-rest")+".dataset.build"),fixture.build)
    await open("#at-rest-things")
    await activate("#at-rest-choice-ninth-perch")
    await until(app+"?.context?.selected?.id === 'ninth-perch'")
    const opened = async () => {
      await until("!!"+query('[data-en-conditioning]'))
      await open('[data-en-conditioning]')
      await evaluate(`(()=>{
        const field=${query('[data-en-conditioning-pupil]')};
        field.value=${JSON.stringify(fixture[other])};
        field.dispatchEvent(new Event("input",{bubbles:true}));
      })()`)
    }
    const select = async (direction, chart) => {
      await evaluate(`(()=>{
        const field=${query('[data-en-conditioning-motor-direction]')};
        field.value=${JSON.stringify(direction)};
        field.dispatchEvent(new Event("input",{bubbles:true}));
      })()`)
      await activate(`[data-docent="furnishing-conditioning-six-${chart.toLowerCase()}"]`)
      const selection = await until(`(()=>{
        const data=${query('[data-en-conditioning-result]')}.textContent;
        if (!data) return null;
        const read=JSON.parse(data).motor;
        return read?.chart===${JSON.stringify(chart)} && read?.direction===${JSON.stringify(direction)} ? read : null;
      })()`)
      assert.ok(selection.resolution.law,JSON.stringify(selection).slice(0,300))
      assert.equal(selection.relation,fixture.tuple_ships.id)
      const ownDirection=side==="a" ? direction : direction==="outward" ? "inward" : "outward"
      assert.equal(selection.resolution.occurrence.receipt,fixture.tuple_ships[ownDirection].receipt)
      return selection
    }
    const both = async () => {
      const read = {}
      for (const direction of ["inward","outward"]) {
        const a=await select(direction,"A")
        const b=await select(direction,"B")
        assert.equal(a.card.id,"eighteenth:configuration/here/6")
        assert.equal(b.card.id,"eighteenth:configuration/across/6")
        assert.ok(Math.abs(a.resolution.law.hit.parameter+b.resolution.law.hit.parameter-1)<1e-12)
        read[direction]=[a,b]
      }
      assert.notEqual(read.inward[0].resolution.occurrence.receipt,read.outward[0].resolution.occurrence.receipt)
      return read
    }
    await opened()
    const selected = await both()
    const before = await read()
    await send("Page.reload",{ignoreCache:true})
    await until("!!document.querySelector('.phx-connected #steward-authenticated')")
    await until(app+"?.context?.standing?.turn === 1")
    await open("#at-rest-things")
    await activate("#at-rest-choice-ninth-perch")
    await until(app+"?.context?.selected?.id === 'ninth-perch'")
    await opened()
    assert.deepEqual(await both(),selected)
    const after=await read()
    assert.equal(after.sequence,before.sequence)
    assert.deepEqual(after.receipt,before.receipt)
    assert.deepEqual(exceptions,[])
    results.push({side, viewport:[width,height], exact_reload:true, faces:selected.inward.map(face=>face.card.id), directions:Object.keys(selected), sequence:after.sequence})
    ws.close()
  } finally {
    chrome.kill()
    if(chrome.exitCode===null&&chrome.signalCode===null) await new Promise(done=>chrome.once("exit",done))
    rmSync(profile,{recursive:true,force:true})
  }
}
const done=join(scratch,"browser-done.json")
writeFileSync(done+".next",JSON.stringify({results}),{mode:0o600})
renameSync(done+".next",done)
console.log("Both authenticated owners selected and reloaded outgoing and approaching SIX in both charts.")
