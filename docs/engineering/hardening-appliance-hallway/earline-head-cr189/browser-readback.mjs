import assert from "node:assert/strict"
import {spawn} from "node:child_process"
import {existsSync,mkdtempSync,readFileSync,rmSync,writeFileSync,renameSync} from "node:fs"
import {join} from "node:path"
import {setTimeout as delay} from "node:timers/promises"

const scratch=process.env.EARLINE_CR189_SCRATCH
const route="http://127.0.0.1:"+process.env.EARLINE_CR189_PORT+"/machine/at-rest"
assert.match(route,/^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
const fixture=JSON.parse(readFileSync(join(scratch,"browser-fixture.json"),"utf8"))
const results=[]
for(const [side,width,height,touch] of [["a",1280,920,false],["b",390,844,true]]) {
  const profile=mkdtempSync(join(scratch,"chromium-"))
  const chrome=spawn(process.env.EARLINE_CR189_CHROMIUM??"chromium",[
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
    await send("Page.addScriptToEvaluateOnNewDocument", {source: `
      window.earlineSoundEvents = [];
      for (const type of [window.OscillatorNode, window.AudioBufferSourceNode]) {
        if (!type) continue;
        const start = type.prototype.start;
        type.prototype.start = function(...args) {
          window.earlineSoundEvents.push(type.name);
          return start.apply(this, args);
        };
      }
    `})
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

    const chooser = "#ninth-course"
    const packet = `JSON.parse(${query(chooser)}.dataset.reading || "null")`
    const before = await read()
    async function press(selector) {
      if (!touch) {
        await evaluate(`(() => {
          const element = ${query(selector)};
          element.scrollIntoView({block:"center"});
          element.focus();
        })()`)
        assert.equal(await evaluate(`document.activeElement === ${query(selector)}`), true)
        await send("Input.dispatchKeyEvent", {type:"rawKeyDown", key:" ", code:"Space", windowsVirtualKeyCode:32})
        await send("Input.dispatchKeyEvent", {type:"keyUp", key:" ", code:"Space", windowsVirtualKeyCode:32})
      } else {
        const [x,y] = await evaluate(`(() => {
          const element = ${query(selector)};
          element.scrollIntoView({block:"center",behavior:"instant"});
          const rect = element.getBoundingClientRect();
          return [rect.x+rect.width/2,rect.y+rect.height/2];
        })()`)
        await send("Input.dispatchTouchEvent", {type:"touchStart", touchPoints:[{x,y}]})
        await send("Input.dispatchTouchEvent", {type:"touchEnd", touchPoints:[]})
      }
    }
    const at = (chart, ordinal) => until(`(() => {
      const row = ${packet};
      return row?.chart === "${chart}" && row.ordinal === ${ordinal} && row.line ? row : null;
    })()`)
    await press("#ninth-course-open")
    await until(`${packet}?.ordinal === 9`)
    await open("#ninth-course-line")
    await press("#ninth-course-follow")
    const start = await at("A",9)
    assert.ok(start.line.source_line)
    assert.deepEqual(start.line.source_line.segmentationings, {first:0,last:9,count:10})
    assert.equal(start.line.source_line.turn, 1)
    assert.ok(start.line.source_line.inverse_residual < 1e-9)
    assert.equal(start.line.station, null)
    const visited = []
    async function visit(chart, ordinals) {
      const option = "#ninth-course-card"
      for (const ordinal of ordinals) {
        const current = await evaluate(packet)
        if (current.ordinal !== ordinal) {
          await evaluate(`(() => {
            const select = ${query(option)};
            select.value = "${ordinal}";
            select.dispatchEvent(new Event("change", {bubbles:true}));
          })()`)
        }
        const row = await at(chart,ordinal)
        const line = row.line
        assert.deepEqual(line.source_line.exact_return,start.line.source_line.exact_return)
        assert.deepEqual(line.source_line.native,start.line.source_line.native)
        assert.equal(line.station,null)
        visited.push({chart, ordinal, address:line.toward.id, next:line.next?.id ?? null})
      }
    }
    const descending = [9,8,7,6,5,4,3,2,1,0]
    await visit("A",descending)
    await press("#ninth-course-reciprocal")
    await at("B",0)
    await visit("B",[...descending].reverse())
    await press("#ninth-course-reciprocal")
    const returnToA = await at("A",9)
    assert.deepEqual(returnToA.line.source_line,start.line.source_line)
    await press("#ninth-course-return")
    assert.deepEqual(await read(),before)
    const beforeReload = await evaluate("window.earlineSoundEvents")
    await send("Page.reload", {ignoreCache:true})
    await until("!!document.querySelector('.phx-connected #steward-authenticated')")
    await until(app+"?.context?.standing?.turn === 1")
    await open("#at-rest-things")
    await activate("#at-rest-choice-ninth-perch")
    await until(app+"?.context?.selected?.id === 'ninth-perch'")
    assert.deepEqual(await read(),before)
    await press("#ninth-course-open")
    await until(`${packet}?.ordinal === 9`)
    await open("#ninth-course-line")
    await press("#ninth-course-follow")
    const reloaded = await at("A",9)
    assert.deepEqual(reloaded.line.source_line,start.line.source_line)
    assert.deepEqual(exceptions,[])
    const afterReload = await evaluate("window.earlineSoundEvents")
    assert.deepEqual(beforeReload,[])
    assert.deepEqual(afterReload,[])
    results.push({side,touch,keyboard:!touch,visited, exact_return:true, exact_reload:true, audio_starts:0})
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
