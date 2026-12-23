import assert from "node:assert/strict"
import {spawn} from "node:child_process"
import {existsSync,mkdtempSync,readFileSync,rmSync,writeFileSync,renameSync} from "node:fs"
import {join} from "node:path"
import {setTimeout as delay} from "node:timers/promises"

const scratch=process.env.GOBBS_CENTER_SCRATCH
const route="http://127.0.0.1:"+process.env.GOBBS_CENTER_PORT+"/machine/at-rest"
assert.match(route,/^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
const fixture=JSON.parse(readFileSync(join(scratch,"browser-fixture.json"),"utf8"))
const results=[]
for(const [side,width,height,touch] of [["a",1280,920,false],["b",390,844,true]]) {
  const profile=mkdtempSync(join(scratch,"chromium-"))
  const chrome=spawn(process.env.GOBBS_CENTER_CHROMIUM??"chromium",[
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
    if(await evaluate(app+"?.context?.selected?.id")!=="ninth-perch")
      await activate("#at-rest-choice-ninth-perch")
    await until(app+"?.context?.selected?.id === 'ninth-perch'")

    const press = async selector => {
      await evaluate(query(selector)+'.scrollIntoView({block:"center",inline:"center"})')
      const point=await until(`(()=>{
        const button=${query(selector)};
        const r=button.getBoundingClientRect();
        const point={x:r.left+r.width/2,y:r.top+r.height/2};
        return r.width>0 && r.height>0 &&
          button.contains(document.elementFromPoint(point.x,point.y)) && point;
      })()`)
      if(touch) {
        await send("Input.dispatchTouchEvent",{type:"touchStart",touchPoints:[point]})
        await send("Input.dispatchTouchEvent",{type:"touchEnd",touchPoints:[]})
      } else {
        await send("Input.dispatchMouseEvent",{type:"mousePressed",...point,button:"left",clickCount:1})
        await send("Input.dispatchMouseEvent",{type:"mouseReleased",...point,button:"left",clickCount:1})
      }
    }
    const openHarbor = async () => {
      await open("#at-rest-understage")
      await open("[data-en-harbor]")
      await open("[data-en-exchange]")
      await evaluate(`${query("[data-en-ex-invitation]")}.value = ${JSON.stringify(fixture.hailing[side].invitation)}`)
    }
    const witness = async chart => {
      await evaluate(`(() => {
        const select = ${query("[data-en-harbor-chart]")};
        select.value = ${JSON.stringify(chart)};
        select.dispatchEvent(new Event("change", {bubbles: true}));
      })()`)
      await openHarbor()
      await activate('[data-docent="furnishing-ex-metadata"]')
      await until(`!${query('[data-docent="furnishing-ex-stage-center"]')}.hidden`)
      const beforeStage=await read()
      await press('[data-docent="furnishing-ex-stage-center"]')
      const staged = await until(`(() => {
        const result = ${query("[data-en-ex-result]")}.textContent;
        if (!result) return null;
        const row = JSON.parse(result);
        return row.office === "RE-SEATING FOR STAGING" && row.chart === ${JSON.stringify(chart)} ? row : null;
      })()`)
      assert.equal(staged.registration,fixture.hailing[side].registration)
      assert.equal(staged.acquisition,null)
      assert.equal(staged.turn,1)
      assert.deepEqual(staged.bar.toward,staged.center.point)
      const afterStage=await read()
      assert.deepEqual(afterStage,beforeStage)
      assert.notEqual(staged.supplying_here.grounding,staged.receiving_here.grounding)
      return staged
    }
    const before = await read()
    const a = await witness("A")
    const b = await witness("B")
    assert.ok(a.center.native.every((n,k)=>Math.abs(n-b.center.native[k])<1e-12))
    assert.equal(a.path.receipt,b.path.receipt)
    const after = await read()
    assert.equal(after.sequence,before.sequence)
    assert.deepEqual(after.receipt,before.receipt)
    await send("Page.reload",{ignoreCache:true})
    await until("!!document.querySelector('.phx-connected #steward-authenticated')")
    await until(app+"?.context?.standing?.turn === 1")
    await open("#at-rest-things")
    if(await evaluate(app+"?.context?.selected?.id")!=="ninth-perch")
      await activate("#at-rest-choice-ninth-perch")
    await until(app+"?.context?.selected?.id === 'ninth-perch'")
    assert.deepEqual(await witness("A"),a)
    assert.deepEqual(await witness("B"),b)
    assert.deepEqual(exceptions,[])
    results.push({side, chart_stages:[a,b], viewport:[width,height], touch, exact_reload:true, sequence:after.sequence})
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
console.log("Both authenticated owners staged at their own Hailing CENTER in both charts and reloaded the exact result.")
