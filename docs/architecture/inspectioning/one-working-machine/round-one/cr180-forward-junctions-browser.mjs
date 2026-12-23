import assert from "node:assert/strict"
import {spawn} from "node:child_process"
import {existsSync,mkdtempSync,readFileSync,rmSync,writeFileSync,renameSync} from "node:fs"
import {join} from "node:path"
import {setTimeout as delay} from "node:timers/promises"

const scratch=process.env.GOBBS_JUNCTION_SCRATCH
const route="http://127.0.0.1:"+process.env.GOBBS_JUNCTION_PORT+"/machine"
assert.match(route,/^http:\/\/127\.0\.0\.1:\d+\/machine$/)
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
    await send("Page.enable")
    await send("Runtime.enable")
    await send("Emulation.setDeviceMetricsOverride",{width,height,deviceScaleFactor:1,mobile:touch})
    if(touch) await send("Emulation.setTouchEmulationEnabled",{enabled:true,maxTouchPoints:1})
    const chart=touch?"B":"A"
    const cardsRoute=new URL(touch?"/machine/tf":"/machine",route).href
    await send("Page.navigate",{url:cardsRoute})
    await until("window.liveSocket?.isConnected()")
    if(await evaluate("document.querySelector('#civic-instrument')?.dataset.standing === 'arrival'")) {
      await evaluate("document.querySelector('#civic-glass').focus()")
      await send("Input.dispatchKeyEvent",{type:"keyDown",key:"Enter",code:"Enter",windowsVirtualKeyCode:13})
      await send("Input.dispatchKeyEvent",{type:"keyUp",key:"Enter",code:"Enter",windowsVirtualKeyCode:13})
    }
    await until("document.querySelectorAll('#card-motor .card-strip button').length === 10")
    async function select(index) {
      const selector="#card-elect-"+index
      const target=await evaluate(`(()=>{
        const e=document.querySelector(${JSON.stringify(selector)});
        e.scrollIntoView({block:"center"}); const r=e.getBoundingClientRect();
        return {x:r.left+r.width/2,y:r.top+r.height/2};
      })()`)
      if(touch) {
        await send("Input.dispatchTouchEvent",{type:"touchStart",touchPoints:[target]})
        await send("Input.dispatchTouchEvent",{type:"touchEnd",touchPoints:[]})
      } else {
        await send("Input.dispatchMouseEvent",{type:"mousePressed",button:"left",clickCount:1,...target})
        await send("Input.dispatchMouseEvent",{type:"mouseReleased",button:"left",clickCount:1,...target})
      }
      return await until(`(()=>{
        const g=document.querySelector("#card-motor-geometry");
        if(g?.dataset.ordinal!==${JSON.stringify(String(index))}||
          !document.querySelector(${JSON.stringify(selector)})?.matches('[aria-pressed="true"]'))return null;
        return {card:g.dataset.face,ordinal:Number(g.dataset.ordinal),
          chart:g.dataset.side,authority:g.dataset.authority,bearing:g.dataset.bearing,center:g.dataset.regardingCenter};
      })()`)
    }
    const initial=await select(0)
    const forward=[initial]
    for(let index=1;index<=9;index++) forward.push(await select(index))
    const reverse=[]
    for(let index=9;index>=0;index--) reverse.push(await select(index))
    assert.deepEqual(reverse.map(x=>x.card),forward.map(x=>x.card).reverse())
    assert.deepEqual(reverse.at(-1),initial)
    assert.ok(forward.every(x=>x.chart===chart))
    assert.ok(forward.every(x=>x.authority==="HELD"))
    await send("Page.reload",{ignoreCache:true})
    await until("document.querySelectorAll('#card-motor .card-strip button').length === 10 && window.liveSocket?.isConnected()")
    const restored=await evaluate(`(()=>{
      const g=document.querySelector("#card-motor-geometry");
      return g?{id:g.dataset.face,authority:g.dataset.authority,ordinal:Number(g.dataset.ordinal)}:null;
    })()`)
    const recovered=restored ?? await select(0)
    assert.equal(recovered.id ?? recovered.card,initial.card)
    observations.push({width,height,input:touch?"touch":"pointer",chart,forward,reverse,
      initialCardRestored:true,reload:{passive:restored,requiredReelection:restored===null,recovered}})
    console.log(width+"×"+height+" · Card "+chart+" forward and reverse · original Card restored")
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
