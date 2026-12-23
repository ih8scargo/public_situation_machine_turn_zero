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
    await open("#at-rest-conjoint")
    await until(app+".conjointRegard?.chart === 'A'")
    const oag=[]
    for(const chart of ["A","B"]) {
      if(chart==="B") {
        await activate('[data-conjoint-action="B"]')
        await until(app+".conjointRegard?.chart === 'B'")
      }
      const reading=await evaluate(`(()=>{
        const a=${app}, r=a.conjointRegard.references.get(${JSON.stringify(chart)}).reading;
        const bar=r.oag_regarding.studies.find(x=>x.id==="C").evidence.bar;
        return {chart:r.chart,bar:{source:bar.source,extent:bar.extent,station:bar.station,
          posed_endpoints:bar.posed_endpoints,course:bar.course},
          fifth:r.fifth_regarding.studies.map(x=>x.id)};
      })()`)
      assert.equal(reading.chart,chart)
      assert.equal(reading.fifth.length,8)
      oag.push(reading)
    }
    await activate('[data-conjoint-action="A"]')
    await until(app+".conjointRegard?.chart === 'A'")

    await activate("#at-rest-draft-regard")
    await until("!!"+app+".ninthDraftPrior")
    const mark=()=>evaluate(`(()=>{
      const a=${app}, r=a.ninthInscription.reading();
      return {source:r.source, address:r.address, groundedOrigin:r.chaining.from,
        toward:r.chaining.toward, a:r.a, b:r.b, support:r.chaining.mountedHeadAttachment};
    })()`)
    const original=await mark()
    const markView=(await read()).view
    const screen=()=>evaluate(`(()=>{
      const a=${app}, f=a.ninthInscription, c=a.canvas;
      c.scrollIntoView({block:"center"});
      const rect=c.getBoundingClientRect(), [u,v]=f.address, [w,h]=f.spec.extent;
      const lo=Math.max(0,v-.06), hi=Math.min(1-h,v+.06);
      const moved=hi-v>v-lo?hi:lo, v0=v+h/2;
      return [v0,v0+(moved-v)].map(value=>{
        const p=f.resolve(f.near,u+w/2,value).project(a.camera);
        return {x:rect.left+(p.x+1)*rect.width/2,y:rect.top+(1-p.y)*rect.height/2};
      });
    })()`)
    const [from,toward]=await screen()
    assert.ok(await evaluate(`document.elementFromPoint(${from.x},${from.y}) === ${app}.canvas`),
      "Prepared Mark is available on the current canvas")
    if(touch) await send("Input.dispatchTouchEvent",{type:"touchStart",touchPoints:[from]})
    else await send("Input.dispatchMouseEvent",{type:"mousePressed",button:"left",buttons:1,clickCount:1,...from})
    await until("!!"+app+".ninthDrag")
    if(touch) await send("Input.dispatchTouchEvent",{type:"touchMove",touchPoints:[toward]})
    else await send("Input.dispatchMouseEvent",{type:"mouseMoved",button:"left",buttons:1,...toward})
    await until(`JSON.stringify(${app}.ninthInscription.address) !== ${JSON.stringify(JSON.stringify(original.address))}`)
    if(touch) await send("Input.dispatchTouchEvent",{type:"touchEnd",touchPoints:[]})
    else await send("Input.dispatchMouseEvent",{type:"mouseReleased",button:"left",buttons:0,clickCount:1,...toward})
    await until("!"+app+".ninthDrag")
    const moved=await mark()
    assert.notDeepEqual(moved.address,original.address)
    assert.notDeepEqual(moved.toward,original.toward)
    assert.deepEqual(moved.groundedOrigin,original.groundedOrigin)
    assert.equal(moved.support,null)
    await activate("#at-rest-draft-return")
    await until("!"+app+".ninthDraftPrior")
    assert.deepEqual(await mark(),original)
    const markReturnView=(await read()).view
    await activate('[data-conjoint-action="return"]')
    await until("!"+app+".conjointRegard?.panel.open")
    const exited=await read()
    for(const key of Object.keys(entering).filter(key=>key!=="view"))
      assert.deepEqual(exited[key],entering[key])

    await send("Page.reload",{ignoreCache:true})
    await until("!!document.querySelector('.phx-connected #steward-authenticated')")
    await until("!!"+app+"?.context?.restep?.prepared")
    const reload=await read()
    for(const key of ["pocket","address","draft","sequence","turn","receipt"])
      assert.deepEqual(reload[key],entering[key])
    assert.deepEqual(exceptions,[])
    observations.push({width,height,input:touch?"touch":"pointer",turn:reload.turn,
      sequence:reload.sequence,pocket:reload.pocket,address:reload.address,
      signedOag:oag,mark:{original,moved,exactReturn:true,
      draftEntryViewCompared:Boolean(markView&&markReturnView)},
      outerCameraExactReturn:exited.view===entering.view,reload:true})
    console.log(width+"×"+height+" · OAG A/B and held Mark pull · exact Return")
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
