import assert from "node:assert/strict"
import {spawn} from "node:child_process"
import {existsSync,mkdtempSync,readFileSync,rmSync,writeFileSync,renameSync} from "node:fs"
import {join} from "node:path"
import {setTimeout as delay} from "node:timers/promises"

const scratch=process.env.GOBBS_SIX_SCRATCH
const route="http://127.0.0.1:"+process.env.GOBBS_SIX_PORT+"/machine/at-rest"
assert.match(route,/^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
const fixture=JSON.parse(readFileSync(join(scratch,"browser-fixture.json"),"utf8"))
const results=[]
for(const [side,other,width,height,touch] of [["a","b",1280,920,false],["b","a",390,844,true]]) {
  const profile=mkdtempSync(join(scratch,"chromium-"))
  const chrome=spawn(process.env.GOBBS_SIX_CHROMIUM??"chromium",[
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
    const panel = "#at-rest-conjoint"
    const motor = "[data-four-motor]"
    const card = "[data-four-card]"
    const chart = expected => until(query(panel)+".dataset.chart === "+JSON.stringify(expected))
    const gesture = async selector => {
      await until("!!"+query(selector)+" && !"+query(selector)+".disabled")
      await evaluate(query(selector)+'.scrollIntoView({block:"center",inline:"center"})')
      const point = await until(`(()=>{const element=${query(selector)};
        const box=element.getBoundingClientRect();
        const point={x:box.left+box.width/2,y:box.top+box.height/2};
        return box.width>0 && box.height>0 && element.contains(document.elementFromPoint(point.x,point.y)) && point})()`)
      if(touch) {
        await send("Input.dispatchTouchEvent",{type:"touchStart",touchPoints:[point]})
        await send("Input.dispatchTouchEvent",{type:"touchEnd",touchPoints:[]})
      } else {
        await send("Input.dispatchMouseEvent",{type:"mousePressed",...point,button:"left",clickCount:1})
        await send("Input.dispatchMouseEvent",{type:"mouseReleased",...point,button:"left",clickCount:1})
      }
    }
    const choose = async ordinal => {
      await evaluate(`(()=>{const select=${query(card)};select.value=${JSON.stringify(String(ordinal))};
        select.dispatchEvent(new Event("change",{bubbles:true}))})()`)
      const reading = await until(`(()=>{const text=${query(motor)}?.textContent;
        return text?.startsWith("Card ${ordinal} ·") && text})()`)
      assert.match(reading,/A face.*B face/s)
      return reading
    }
    const motorCourse = async () => {
      await open(panel)
      await chart("A")
      await open("[data-conjoint-tupleship]")
      await activate('[data-tuple-action="four-points"]')
      await open("[data-tuple-four-points] details:has([data-four-card])")
      await until(query(card)+".options.length === 10")
      const forward=[], reverse=[]
      for(let ordinal=0;ordinal<=9;ordinal++) forward.push(await choose(ordinal))
      for(let ordinal=9;ordinal>=0;ordinal--) reverse.push(await choose(ordinal))
      assert.deepEqual(reverse.toReversed(),forward)
      const here = await choose(6)
      assert.match(here,/predecessor 5 · successor 7/)
      for(const [action, side] of [["B","B"],["A","A"]]) {
        await gesture(`[data-conjoint-action="${action}"]`)
        await chart(side)
        await open("[data-conjoint-tupleship]")
        if(!await evaluate(query("[data-tuple-four-points]")+".open"))
          await activate('[data-tuple-action="four-points"]')
        await open("[data-tuple-four-points] details:has([data-four-card])")
        await until(query(card)+".options.length === 10")
        const reading=await choose(6)
        assert.match(reading,/predecessor 5 · successor 7/)
        if(side==="A") assert.equal(reading,here)
      }
      return {here,forward:Array.from({length:10},(_,i)=>i),reverse:Array.from({length:10},(_,i)=>9-i)}
    }
    const opened = async () => {
      await until("!!"+query('[data-en-conditioning]'))
      await open("#at-rest-understage")
      await open('[data-en-conditioning]')
      await evaluate(`(()=>{
        const field=${query('[data-en-conditioning-pupil]')};
        field.value=${JSON.stringify(fixture[other])};
        field.dispatchEvent(new Event("input",{bubbles:true}));
      })()`)
    }
    const select = async chart => {
      await gesture(`[data-docent="furnishing-conditioning-six-${chart.toLowerCase()}"]`)
      const selection = await until(`(()=>{
        const data=${query('[data-en-conditioning-result]')}.textContent;
        if (!data) return null;
        const read=JSON.parse(data).motor;
        return read?.chart===${JSON.stringify(chart)} ? read : null;
      })()`)
      assert.ok(selection.resolution.law, JSON.stringify(selection).slice(0,300))
      assert.equal(selection.relation,fixture.tuple_ships.id)
      assert.equal(selection.resolution.occurrence.receipt,
        fixture.tuple_ships[side==="a"?"inward":"outward"].receipt)
      return selection
    }
    await opened()
    const a = await select("A")
    const b = await select("B")
    assert.equal(a.card.id,"eighteenth:configuration/here/6")
    assert.equal(b.card.id,"eighteenth:configuration/across/6")
    assert.ok(Math.abs(a.resolution.law.hit.parameter + b.resolution.law.hit.parameter-1)<1e-12)
    assert.deepEqual(await select("A"),a)
    const before = await read()
    const course = await motorCourse()
    assert.deepEqual(await select("B"),b)
    assert.deepEqual(await select("A"),a)
    await send("Page.reload",{ignoreCache:true})
    await until("!!document.querySelector('.phx-connected #steward-authenticated')")
    await until(app+"?.context?.standing?.turn === 1")
    await open("#at-rest-things")
    if(await evaluate(app+"?.context?.selected?.id")!=="ninth-perch")
      await activate("#at-rest-choice-ninth-perch")
    await until(app+"?.context?.selected?.id === 'ninth-perch'")
    await opened()
    assert.deepEqual(await select("A"),a)
    assert.deepEqual(await select("B"),b)
    assert.deepEqual(await select("A"),a)
    assert.deepEqual(await motorCourse(),course)
    const after=await read()
    for(const field of ["turn","sequence","receipt","selected"])
      assert.deepEqual(after[field],before[field])
    assert.equal(after.sequence,before.sequence)
    assert.deepEqual(after.receipt,before.receipt)
    assert.deepEqual(exceptions,[])
    results.push({side, viewport:[width,height], exact_reload:true, motor_chart_course:["A","B","A"], signed_panel_course:course, touch, faces:[a.card.id,b.card.id], sequence:after.sequence})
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
console.log("Both authenticated owners selected and reloaded both native SIX faces.")
