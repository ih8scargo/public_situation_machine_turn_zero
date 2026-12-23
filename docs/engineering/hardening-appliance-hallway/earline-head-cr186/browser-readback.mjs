import assert from "node:assert/strict"
import {spawn} from "node:child_process"
import {existsSync,mkdtempSync,readFileSync,rmSync,writeFileSync,renameSync} from "node:fs"
import {join} from "node:path"
import {setTimeout as delay} from "node:timers/promises"

const scratch=process.env.GOBBS_CONTINUING_SCRATCH
const route="http://127.0.0.1:"+process.env.GOBBS_CONTINUING_PORT+"/machine/at-rest"
assert.match(route,/^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
const fixture=JSON.parse(readFileSync(join(scratch,"browser-fixture.json"),"utf8"))
const results=[]
const ownerScopes=[]

for(const [side,other,width,height,touch] of [["a","b",1280,920,false],["b","a",390,844,true]]) {
  const profile=mkdtempSync(join(scratch,"chromium-"))
  const chrome=spawn(process.env.GOBBS_CONTINUING_CHROMIUM??"chromium",[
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
        form.querySelector("#profile_name").value=${JSON.stringify(fixture[side].name)};
        form.querySelector("#profile_password").value="synthetic-private-passphrase";
        form.requestSubmit(form.querySelector('[name="profile[action]"][value="return"]'));
      })()`)
      await until("!!document.querySelector('.phx-connected #steward-authenticated')")
    }
    await signIn()
    await until(app+"?.context?.standing?.turn === "+fixture[side].turn)
    assert.equal(await evaluate(query("#at-rest")+".dataset.build"),fixture.build)
    await open("#at-rest-things")
    if(await evaluate(app+"?.context?.selected?.id")!=="ninth-perch")
      await activate("#at-rest-choice-ninth-perch")
    await until(app+"?.context?.selected?.id === 'ninth-perch'")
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
    const courseRoot="[data-ninth-course]"
    const chartRead=(ordinal,chart)=>until(`(()=>{
      const read=JSON.parse(${query(courseRoot)}?.dataset.reading||"null");
      return read?.ordinal===${ordinal} && read.chart===${JSON.stringify(chart)} && read
    })()`)
    const choose=async(ordinal,chart)=>{
      await evaluate(`(()=>{const select=${query("#ninth-course-card")};
        select.value=${JSON.stringify(String(ordinal))};
        select.dispatchEvent(new Event("change",{bubbles:true}))})()`)
      return chartRead(ordinal,chart)
    }
    const compact=read=>({ordinal:read.ordinal,chart:read.chart,
      card:read.card,returnTo:read.native_return_to})
    const barRead=async(card,chart)=>{
      const instrument=await until(`(()=>{
        const data=${query("#at-rest-originating-bar")}?.dataset.instrument;
        if(!data)return null;
        const instrument=JSON.parse(data);
        return instrument.face===${JSON.stringify(card)} &&
          instrument.chart===${JSON.stringify(chart)} && instrument;
      })()`)
      assert.equal(instrument.turn,fixture[side].turn)
      assert.ok(instrument.two.acquired_pin)
      const before=await read()
      await gesture("#at-rest-regard-bar-1")
      const result=await until(`(()=>{
        const data=${query("#at-rest-bar-regarding")}?.dataset.reading;
        if(!data)return null;
        const result=JSON.parse(data);
        return result.curve?.station===1 && result;
      })()`)
      assert.equal(result.curve.degrees,9)
      assert.deepEqual(result.toward,instrument.five.point)
      assert.deepEqual(result.eye,instrument.two.eye)
      const after=await read()
      for(const key of ["view","receipt","turn","sequence"])
        assert.deepEqual(after[key],before[key])
      ownerScopes.push({side,scope:instrument.owner_scope})
      return {bar_source:instrument.bar.working.source, chart,
        acquired_pin:instrument.two.acquired_pin, camera_held:true, station:result.curve.station}
    }
    const motorCourse=async()=>{
      await gesture("#ninth-course-open")
      await until(`Boolean(${query(courseRoot)}?.dataset.reading)`)
      const a=compact(await choose(6,"A"))
      a.regarding=await barRead(a.card,"A")
      await gesture("#ninth-course-reciprocal")
      const b=compact(await chartRead(6,"B"))
      b.regarding=await barRead(b.card,"B")
      await gesture("#ninth-course-reciprocal")
      const returned=compact(await chartRead(6,"A"))
      returned.regarding=await barRead(returned.card,"A")
      assert.deepEqual(returned,a)
      assert.equal(a.returnTo,b.card)
      assert.equal(b.returnTo,a.card)
      await gesture("#ninth-course-return")
      return [a,b]
    }
    const hailing = () => evaluate(`new Promise(resolve=>{
      const appliance=${app};
      appliance.sendPreference("at-rest-harbor-exchange",{
        action:"metadata",purpose:"harbor-regard",source:appliance.context.selected.source,
        invitation:${JSON.stringify(fixture[side].invitation)}
      },resolve)
    })`)
    const entered=await read()
    const initial=await hailing()
    assert.equal(initial.receipt?.registration,fixture[side].registration)
    assert.equal(initial.receipt.issuing.turn,fixture[side].issuer_turn)
    assert.equal(initial.receipt.receiving.turn,fixture[side].turn)
    assert.equal((await read()).view,entered.view)
    const local=initial.receipt.projected_hailing.charts
    assert.deepEqual(initial.receipt.prepared_screen.receiver.origin,local.B.own_two)
    assert.equal(initial.receipt.optical_approach.finite_following.common_forward_point,null)
    const course=await motorCourse()
    assert.deepEqual((await hailing()).receipt,initial.receipt)
    await send("Page.reload",{ignoreCache:true})
    await until("!!document.querySelector('.phx-connected #steward-authenticated')")
    await until(app+"?.context?.standing?.turn === "+fixture[side].turn)
    await open("#at-rest-things")
    if(await evaluate(app+"?.context?.selected?.id")!=="ninth-perch")
      await activate("#at-rest-choice-ninth-perch")
    await until(app+"?.context?.selected?.id === 'ninth-perch'")
    assert.deepEqual((await hailing()).receipt,initial.receipt)
    assert.deepEqual(await motorCourse(),course)
    assert.deepEqual((await hailing()).receipt,initial.receipt)
    const after=await read()
    for(const field of ["turn","sequence","receipt","selected"])
      assert.deepEqual(after[field],entered[field])
    assert.deepEqual(exceptions,[])
    results.push({side,viewport:[width,height],touch,exact_reload:true,
      exact_hailing_before_after:true, chart_course:["A","B","A"],
      selected_faces:course, camera_steady_during_hailing:true,turn:after.turn,sequence:after.sequence})
    ws.close()
  } finally {
    chrome.kill()
    if(chrome.exitCode===null&&chrome.signalCode===null) await new Promise(done=>chrome.once("exit",done))
    rmSync(profile,{recursive:true,force:true})
  }
}
assert.ok(ownerScopes.every(({scope})=>typeof scope==="string" && scope.length>0))
assert.notEqual(ownerScopes.find(entry=>entry.side==="a").scope,ownerScopes.find(entry=>entry.side==="b").scope)
const done=join(scratch,"browser-done.json")
writeFileSync(done+".next",JSON.stringify({results, independent_bar_owner_scopes:true}),{mode:0o600})
renameSync(done+".next",done)
console.log("Desktop and touch retained their own signed TWO and current addressed Hailing across SIX A–B–A and reload.")
