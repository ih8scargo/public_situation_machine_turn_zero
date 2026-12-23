import assert from "node:assert/strict"
import {spawn} from "node:child_process"
import {existsSync,mkdtempSync,readFileSync,rmSync,writeFileSync,renameSync} from "node:fs"
import {join} from "node:path"
import {setTimeout as delay} from "node:timers/promises"

const scratch=process.env.GOBBS_PURCHASING_SCRATCH
const route="http://127.0.0.1:"+process.env.GOBBS_PURCHASING_PORT+"/machine/at-rest"
assert.match(route,/^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
const fixture=JSON.parse(readFileSync(join(scratch,"browser-fixture.json"),"utf8"))
const results=[]
for(const [side,width,height,touch] of [["a",1280,920,false],["b",390,844,true]]) {
  const profile=mkdtempSync(join(scratch,"chromium-"))
  const chrome=spawn(process.env.GOBBS_PURCHASING_CHROMIUM??"chromium",[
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
    const press = async selector => {
      if (!touch) return activate(selector)

      const [x, y] = await evaluate(`(() => {
        const button = ${query(selector)};
        button.scrollIntoView({block: "center", behavior: "instant"});
        const bounds = button.getBoundingClientRect();
        return [bounds.left + Math.min(24, bounds.width / 2), (bounds.top + bounds.bottom) / 2];
      })()`)
      await send("Input.dispatchTouchEvent", {type:"touchStart", touchPoints:[{x, y}]})
      await send("Input.dispatchTouchEvent", {type:"touchEnd", touchPoints:[]})
    }
    const keyboard = async selector => {
      assert.equal(await evaluate(`(() => {const node = ${query(selector)}; node.focus(); return document.activeElement === node})()`), true, selector)
      await send("Input.dispatchKeyEvent", {type:"keyDown", key:"Enter", code:"Enter", windowsVirtualKeyCode:13, text:"\r", unmodifiedText:"\r"})
      await send("Input.dispatchKeyEvent", {type:"keyUp", key:"Enter", code:"Enter", windowsVirtualKeyCode:13})
    }
    const purchase = "[data-en-purchasing]"
    const reading = "[data-en-purchasing-reading]"
    const ask = '[data-docent="furnishing-ask"]'
    const enter = '[data-docent="furnishing-purchasing"]'
    const back = '[data-docent="furnishing-return"]'
    const file = '[data-docent="furnishing-file"]'
    const context = () => evaluate(`(() => {
      const x = ${app}.context
      return {turn: x.standing.turn, sequence: x.standing.sequence, acquired: x.restep.acquired}
    })()`)
    const choose = async (selector,value) => {
      await evaluate(`(() => {
        const select = ${query(selector)}
        select.value = ${JSON.stringify(value)}
        select.dispatchEvent(new Event("change", {bubbles:true}))
      })()`)
    }

    const before = await context()
    assert.equal(before.turn,1)
    await open("#at-rest-understage")
    await until("!document.querySelector('[data-docent-furnishing]').hidden")
    await (touch ? press(ask) : keyboard(ask))
    await until(`!${query(enter)}.hidden`)
    await (touch ? press(enter) : keyboard(enter))
    await until(`${query(reading)}.textContent.includes("COB OUT 0.01")`)
    const native = await evaluate(query(reading)+".textContent")
    assert.match(native,/NINTH → FIVE Purchasing Surfacing → EN-Furnishingmentings Folder · A/)
    assert.match(native,/A→B→A residual/)
    await choose("[data-en-purchasing-chart]","B")
    await until(`${query(reading)}.textContent.includes("EN-Furnishingmentings Folder · B")`)
    await choose("[data-en-purchasing-chart]","A")
    assert.equal(await evaluate(query(reading)+".textContent"),native)

    const relation = "[data-en-purchasing-relation]"
    const chooseRelation = async title => {
      const value = await evaluate(`[...${query(relation)}.options].find(option => option.text.startsWith(${JSON.stringify(title)}))?.value`)
      assert.ok(value)
      await choose(relation,value)
      await until(`${query(reading)}.textContent.includes(${JSON.stringify(title)})`)
    }
    await chooseRelation("Dandelion")
    await chooseRelation("ROOMING/")
    await chooseRelation("CUBICAL cabinet face")
    await chooseRelation("FOUR · finite purchasing face")
    const refused = await evaluate(`new Promise(resolve => {
      const appliance = ${app}
      const current = appliance.context
      appliance.hook.pushEvent("at-rest-en-furnishing", {
        source: current.selected.source, scope: current.scope,
        geometry_revision: current.geometry_revision, receiver_revision: []
      }, reply => resolve(Boolean(reply.refusal) && !reply.reading))
    })`)
    assert.equal(refused, true)
    await (touch ? press(back) : keyboard(back))
    await until(`${query(purchase)}.hidden && ${query(reading)}.textContent === ""`)
    assert.deepEqual(await context(),before)

    await (touch ? press(ask) : keyboard(ask))
    await until(`!${query(enter)}.hidden`)
    await (touch ? press(enter) : keyboard(enter))
    await until(`${query(reading)}.textContent.includes("COB OUT 0.01")`)
    await (touch ? press(file) : keyboard(file))
    await until(`${query("#at-rest-groundward-open")}.getAttribute("aria-expanded") === "true"`)
    assert.deepEqual(await context(),before)
    assert.equal(exceptions.length,0)
    results.push({side,width,height,touch,keyboard:!touch,chartReturn:true,localReturn:true,folderOpened:true,staleRefused:true,acquiredUnchanged:true})
    ws.close()
  } finally {
    const exited = new Promise(resolve => chrome.once("exit",resolve))
    chrome.kill()
    await exited
    rmSync(profile,{recursive:true,force:true})
  }
}
const target = join(scratch,"browser-done.json")
writeFileSync(target+".next",JSON.stringify(results,null,2))
renameSync(target+".next",target)
