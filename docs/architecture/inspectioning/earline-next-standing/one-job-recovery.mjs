import assert from "node:assert/strict"
import {writeFile, readFile} from "node:fs/promises"
const {chromium}=await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const browser=await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,args:[
  "--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]})
const result=[]
try{
  for(const [port,build] of [[14764,"cd260779fb16940173cfbdb7a62874ecf84a407d"]]){
    const page=await browser.newPage({viewport:{width:1280,height:920},reducedMotion:"reduce"})
    let drop, sockets=0, navigations=0
    page.on("framenavigated",frame=>{if(frame===page.mainFrame())navigations++})
    const actions=[]
    await page.routeWebSocket("**/live/websocket*",socket=>{
      sockets++
      const server=socket.connectToServer()
      if(sockets===1)drop=()=>socket.close({code:1012,reason:"private restart control"})
      socket.onMessage(message=>{
        const p=JSON.parse(String(message))
        if(p[3]==="event"&&p[4].event==="at-rest-conjoint")actions.push([sockets,p[4].value.action,Boolean(p[4].value.reference)])
        server.send(message)
      })
      server.onMessage(message=>socket.send(message))
    })
    assert.equal((await page.goto(`http://127.0.0.1:${port}/machine/at-rest`)).status(),200)
    await page.locator(".phx-connected #at-rest-aperture[data-renderer=three]").waitFor()
    const hook=page.locator("#at-rest-hook")
    await hook.evaluate(el=>new Promise(resolve=>window.liveSocket.owner(el).getHook(el).appliance.select("ninth-perch",false,resolve)))
    const panel=page.locator("#at-rest-conjoint")
    await panel.locator(":scope > summary").press("Enter")
    await page.waitForFunction(()=>{
      const el=document.querySelector("#at-rest-hook")
      return window.liveSocket.owner(el).getHook(el).appliance.conjointRegard.references.has("A")
    })
    await hook.evaluate(el=>window.liveSocket.owner(el).getHook(el).appliance.conjointRegard.read("B"))
    const waitB=(timeout=10000)=>page.waitForFunction(()=>{
       const el=document.querySelector("#at-rest-hook")
       const app=window.liveSocket?.owner(el)?.getHook(el)?.appliance
       return app?.conjointRegard?.chart==="B"&&!app.conjointRegard.request&&app.conjointRegard.references.has("B")
    },null,{timeout})
    await waitB()
    const read=()=>page.evaluate(()=>{
      const el=document.querySelector("#at-rest-hook")
      const app=window.liveSocket?.owner(el)?.getHook(el)?.appliance
      const c=app?.conjointRegard
      return {build:document.querySelector("#at-rest")?.dataset.build,connected:window.liveSocket?.socket.isConnected()??false,
        selected:app?.context?.selected?.id,turn:app?.context?.standing?.turn,chart:c?.chart,
        open:c?.panel.open,reading:c?.references.get("B")?.reading,canvas:document.querySelectorAll("#at-rest-canvas").length}
    })
    const before=await read()
    assert.equal(before.build,build)
    const {reading:retained}=before
    const root=process.env.EARLINE_CR013_ROOT
    assert.ok(root)
    await writeFile(root+"/restart-request","restart one synthetic worker\n",{flag:"wx"})
    let restart
    for(let attempt=0;attempt<150&&!restart;attempt++){
      try{restart=JSON.parse(await readFile(root+"/restart.json","utf8"))}
      catch(error){if(error.code!=="ENOENT")throw error;await new Promise(resolve=>setTimeout(resolve,50))}
    }
    assert.ok(restart.query_after_restart&&restart.due_call_resumed&&restart.appeared_with_new_pid)
    await hook.evaluate(el=>window.liveSocket.owner(el).getHook(el).appliance.conjointRegard.read("A"))
    await page.waitForFunction(()=>{
      const el=document.querySelector("#at-rest-hook")
      return window.liveSocket.owner(el).getHook(el).appliance.conjointRegard.chart==="A"
    })
    await hook.evaluate(el=>window.liveSocket.owner(el).getHook(el).appliance.conjointRegard.read("B"))
    await waitB()
    const afterWorker=await read()
    assert.deepEqual(afterWorker.reading,retained)
    assert.equal(sockets,1)
    assert.equal(afterWorker.turn,0)
    delete afterWorker.reading
    const start=performance.now()
    drop()
    let resumed=true
    await page.waitForFunction(()=>window.liveSocket?.socket.isConnected()===false,null,{timeout:3000}).catch(()=>{})
    await waitB(12000).catch(()=>{resumed=false})
    const after=await read()
    const equal=Boolean(resumed&&after.reading&&JSON.stringify(after.reading)===JSON.stringify(before.reading))
    delete before.reading
    delete after.reading
    result.push({build,connects:sockets,fullDocumentNavigations:navigations,actions,before,afterWorker,after,resumed,equal,
      milliseconds:+(performance.now()-start).toFixed(3)})
    await page.close()
  }
} finally {await browser.close()}
await writeFile(process.argv[2],JSON.stringify(result,null,2)+"\n")
