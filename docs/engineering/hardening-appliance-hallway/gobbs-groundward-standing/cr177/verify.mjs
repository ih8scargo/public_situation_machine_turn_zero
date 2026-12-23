import assert from "node:assert/strict"
import {spawn,execFileSync} from "node:child_process"
import {existsSync,mkdtempSync,readFileSync,rmSync,writeFileSync} from "node:fs"
import {join} from "node:path"
import {fileURLToPath} from "node:url"
import {setTimeout as delay} from "node:timers/promises"
import {cardLookup,disclosure,marks,measure,restore,station} from "./model.mjs"

const held=marks(.5)
assert.equal(marks(0).every(p=>p.point[1]===0),true)
assert.deepEqual(restore(held[2]),held[2].point)
assert.equal(restore({uv:held[2].uv}),null)
assert.deepEqual(held[2].uv,held[3].uv)
assert.notEqual(held[2].signedDepth,held[3].signedDepth)
const outward=measure(.5,"NEAR MARK","FAR MARK")
const reversed=measure(.5,"FAR MARK","NEAR MARK")
assert.equal(outward.out,-reversed.out)
for(const direction of ["human","gobbs"]){
  assert.equal(disclosure(direction,0,3).lines.length,0)
  assert.equal(disclosure(direction,1,3).effective,1)
  assert.equal(disclosure(direction,2,3).effective,2)
  assert.equal(disclosure(direction,3,3,true).lines.length,0)
}
const first=station.cards[0]
assert.equal(cardLookup({id:first.id,ordinal:1,chart:first.chart,locality:first.occupying}),null)
assert.equal(cardLookup({id:first.id,ordinal:first.ordinal,chart:"B",locality:first.occupying}),null)
assert.equal(cardLookup({id:first.id,ordinal:first.ordinal,chart:first.chart,locality:"Pan station 24"}),null)

const build=execFileSync("git",["rev-parse","HEAD"],{encoding:"utf8"}).trim()
const binary=fileURLToPath(new URL("serve.mjs",import.meta.url))
const server=spawn(process.execPath,[binary],
  {env:{...process.env,GOBBS_CR177_PORT:"0",GOBBS_CR177_BIND:"127.0.0.1"},stdio:["ignore","pipe","inherit"]})
const profiles=[],browsers=[]
const viewports=[]
try{
  const ready=await new Promise((ok,reject)=>{
    server.stdout.once("data",out=>ok(String(out)))
    server.once("exit",code=>reject(new Error("Server exit "+code)))
  })
  const route=ready.match(/\b(\d+)(\/machine\/at-rest\/pretend\/cr177)/)
  assert.ok(route,ready)
  const home="http://127.0.0.1:"+route[1]+route[2]
  const original=await fetch(home+"/station").then(r=>r.text())
  assert.equal((await fetch(home+"/station",{method:"POST"})).status,405)
  const check=await fetch(home+"/card?"+new URLSearchParams({
    id:first.id,chart:"B",ordinal:first.ordinal,locality:first.occupying}))
  assert.equal(check.status,404)
  await Promise.all(station.cards.map(async card=>{
    const result=await fetch(home+"/card?"+new URLSearchParams({
      id:card.id,chart:card.chart,ordinal:card.ordinal,locality:card.occupying
    })).then(r=>r.json())
    assert.deepEqual(result,card)
  }))

  for(const [width,height,touch] of [[1280,920,false],[390,844,true]]){
    const profile=mkdtempSync(join(process.env.GOBBS_CR177_SCRATCH??"/workspace/scratch","gobbs-cr177-chromium-"))
    profiles.push(profile)
    const browser=spawn(process.env.GOBBS_CR177_CHROMIUM??"chromium",[
      "--headless=new","--no-sandbox","--disable-background-networking","--no-first-run",
      "--remote-debugging-port=0","--user-data-dir="+profile,"about:blank"
    ],{stdio:"ignore"})
    browsers.push(browser)
    const portFile=join(profile,"DevToolsActivePort")
    for(let i=0;!existsSync(portFile)&&i<100;i++) await delay(60)
    const port=readFileSync(portFile,"utf8").split("\n")[0]
    let page
    for(let i=0;!page&&i<80;i++){
      const pages=await fetch("http://127.0.0.1:"+port+"/json/list").then(r=>r.json())
      page=pages.find(item=>item.type==="page")
      if(!page) await delay(50)
    }
    assert.ok(page,"Chromium starts a page")
    const ws=new WebSocket(page.webSocketDebuggerUrl)
    await new Promise((ok,reject)=>{ws.addEventListener("open",ok);ws.addEventListener("error",reject)})
    const pending=new Map(),faults=[],requests=[]
    let id=0
    ws.addEventListener("message",({data})=>{
      const msg=JSON.parse(data)
      if(msg.id){pending.get(msg.id)(msg);pending.delete(msg.id)}
      if(msg.method==="Runtime.exceptionThrown") faults.push(msg.params.exceptionDetails)
      if(msg.method==="Network.requestWillBeSent") requests.push(msg.params.request.url)
    })
    async function send(method,params={}){
      const key=++id
      const result=await new Promise(ok=>{pending.set(key,ok);ws.send(JSON.stringify({id:key,method,params}))})
      assert.ok(!result.error,JSON.stringify(result.error))
      return result.result
    }
    async function evaluate(expression){
      const {result,exceptionDetails}=await send("Runtime.evaluate",{expression,returnByValue:true})
      assert.ok(!exceptionDetails,JSON.stringify(exceptionDetails))
      return result.value
    }
    const el=id=>"document.getElementById("+JSON.stringify(id)+")"
    const text=id=>evaluate(el(id)+"?.textContent ?? ''")
    async function until(id,pattern){
      let value
      for(let i=0;i<120;i++){value=await text(id);if(pattern.test(value))return value;await delay(40)}
      assert.match(value,pattern,id)
    }
    const choose=(id,v,event="change")=>evaluate(`(()=>{const e=${el(id)};e.value=${JSON.stringify(v)};e.dispatchEvent(new Event("${event}"));})()`)
    const click=id=>evaluate(el(id)+".click()")
    await send("Runtime.enable")
    await send("Network.enable")
    await send("Page.enable")
    await send("Emulation.setDeviceMetricsOverride",{width,height,deviceScaleFactor:1,mobile:touch})
    if(touch) await send("Emulation.setTouchEmulationEnabled",{enabled:true,maxTouchPoints:1})
    await send("Page.navigate",{url:home})
    await until("standing",/TURN 0/)
    await until("held",/Seated Regard/)
    await until("card-read",/here\/0/)
    const target=await evaluate(`(()=>{
      const e=document.querySelector('[data-mark="NEAR MARK"]');e.scrollIntoView({block:"center"});
      const p=e.getBoundingClientRect();return {x:p.x+p.width/2,y:p.y+p.height/2};
    })()`)
    if(touch){
      await send("Input.dispatchTouchEvent",{type:"touchStart",touchPoints:[target]})
      await send("Input.dispatchTouchEvent",{type:"touchEnd",touchPoints:[]})
    }else{
      await send("Input.dispatchMouseEvent",{type:"mousePressed",button:"left",clickCount:1,...target})
      await send("Input.dispatchMouseEvent",{type:"mouseReleased",button:"left",clickCount:1,...target})
    }
    await until("held",/Finger · NEAR MARK/)
    await choose("bar","FAR MARK")
    await click("hold")
    await until("held",/Bar · FAR MARK/)
    await click("throw")
    await until("inverse",/Screen position alone has no inverse/)
    await until("ambiguity",/First in the \+Z comparison: NEAR MARK/)
    await until("optical",/0\.797912844/)
    await click("reverse")
    await until("measure",/OUT BY -2\.5000/)
    await click("reference")
    await until("held",/Re-referenced · NEAR MARK/)
    await click("flat")
    await until("flat-facts",/volume 0\.00/)
    await choose("depth","0.75","input")
    await until("flat-facts",/volume 18\.00/)
    await choose("lattice","ROOMING/06/T")
    await until("lattice-reading",/actual emission held/)
    await choose("winding","8")
    await until("coil-reading",/Helical 8.*share plan position/)
    await choose("cup","gobbs")
    await until("cup-state",/Gobbs HERE → Human HERE.*requested Open · effective Intervening II/)
    await click("withdraw")
    await until("cup-state",/effective Blank/)
    assert.equal(await text("lines"),"")
    await choose("request","3")
    await until("cup-state",/effective Blank/)
    await choose("cup","human")
    await until("cup-state",/Human HERE → Gobbs HERE.*effective Open/)
    await until("lines",/Inspectioning-er Mobs.*Constitutioning Human.*Gobbs/)
    await until("five",/2\.535286.*2\.773341/)
    await click("next")
    await until("card-read",/here\/1/)
    await choose("chart","B")
    await until("card-read",/across\/1/)
    await click("previous")
    await until("card-read",/across\/0/)
    await choose("locality","/02 Gauge arrival")
    await until("card-read",/separate native locality/)
    await choose("locality","bow-string")
    await until("card-read",/across\/8.*bow-string/)
    await click("reverse-stations")
    await until("stations",/27 → 26 → 25 → 24/)
    await until("pan",/margin -0\.15/)
    await until("road",/Motor sequence 7 before and after/)
    assert.equal(await evaluate("document.documentElement.scrollWidth <= window.innerWidth"),true)
    assert.equal(await fetch(home+"/station").then(r=>r.text()),original)
    assert.deepEqual(faults,[])
    assert.ok(requests.every(u=>u.startsWith(home)||u==="data:,"),JSON.stringify(requests))
    console.log(width+"×"+height+" · "+(touch?"touch":"pointer")+" · reversible geometry, Cups and native crosswalk")
    viewports.push({width,height,access:touch?"touch and Bar":"pointer and Bar",exactStationReturn:true})
    ws.close()
  }
  if(process.argv.includes("--record")) writeFileSync(new URL("evidence.json",import.meta.url),JSON.stringify({
    servedCommit:build,route:route[2],viewports,cardFaces:station.cards.length,localities:station.localities.length,
    nativeSourceBuild:station.road.build, nativeRoadRefusal:station.road.firstRefusal,
    passed:{turn:station.road.turn,nativeStandingEqual:station.road.fullStandingEqual},
    optical:station.bellows.obstruction,five:station.five,seven:station.seven,
    coincidence:{near:held[2],far:held[3]},depthInverse:{recovered:restore(held[2]),screenOnly:restore({uv:held[2].uv})}
  },null,2)+"\n")
}finally{
  for(const browser of browsers) browser.kill()
  const exited=p=>p.exitCode!==null||p.signalCode!==null?Promise.resolve():new Promise(done=>p.once("exit",done))
  await Promise.all(browsers.map(exited))
  server.kill()
  await exited(server)
  for(const profile of profiles) rmSync(profile,{recursive:true,force:true})
}
