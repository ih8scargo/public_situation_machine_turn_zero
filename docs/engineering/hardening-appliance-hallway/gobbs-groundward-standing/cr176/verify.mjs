import assert from "node:assert/strict"
import {spawn, execFileSync} from "node:child_process"
import {existsSync, mkdtempSync, readFileSync, rmSync, writeFileSync} from "node:fs"
import {join} from "node:path"
import {fileURLToPath} from "node:url"
import {setTimeout as delay} from "node:timers/promises"
import {gauge,pull,read,station} from "./model.mjs"

const original=station()
const args={target:"ROOMING/07", slice:3, owner:"local", setting:3, see:true,
  hailing:"relevant", pair:["PARTICULAR","SIX"], pivot:0, reverse:false, lock:"from", station:0}
const samples=original.angles.map((angle,slice)=>read({...args,slice}).sight)
assert.deepEqual(samples.map(r=>r.obstruction?.id ?? null),[null,"cb:monitor","cb:monitor","cb:monitor"])
assert.ok(samples.every(r=>r.sectionHit.t===1 && Math.abs(r.edgeMargin+.590)<1e-8))
assert.ok(Math.abs(samples[3].obstruction.t-.797912844)<1e-9)
const part=original.parts.find(p=>p.id===args.target)
const baseline=gauge(part,samples[3],args.pair,false,0)
const reversed=gauge(part,samples[3],args.pair,true,0)
for(const key of Object.keys(baseline.components)) assert.equal(baseline.components[key],-reversed.components[key])
const moved=gauge(part,samples[3],args.pair,false,45)
assert.deepEqual(moved.components,baseline.components)
assert.deepEqual(moved.marks.PARTICULAR,baseline.marks.PARTICULAR)
assert.notDeepEqual(moved.marks.SIX.view,baseline.marks.SIX.view)
assert.equal(gauge(part,samples[3],["FROM","UNSOURCED"],false,0).components,null)
assert.equal(read({...args,owner:"peer"}).projected,null)
assert.equal(read({...args,owner:"peer"}).steering.effective,1)
assert.equal(read({...args,setting:0}).hailing.disposition,"unavailable for current Regard")
assert.equal(read({...args,target:"ROOMING/08"}).hailing.disposition,"unavailable for current Regard")
assert.equal(read(args).hailing.eligible.address,"ROOMING/07/T")
const pulls=["from","toward"].map(end=>[-5,-2,0,2,5].map(s=>pull(end,s)))
for(const rows of pulls) {
  assert.ok(Math.abs(rows[0].comparisonRatio-rows[4].comparisonRatio)<1e-8)
  assert.ok(Math.abs(rows[1].comparisonRatio-rows[3].comparisonRatio)<1e-8)
  assert.deepEqual(rows.map(r=>r.fraction),[1,.4,0,.4,1])
  assert.ok(rows.every(r=>r.actualCarriedFraction===null && r.pairedTone===null))
}

const build=execFileSync("git",["rev-parse","HEAD"],{encoding:"utf8"}).trim()
const server=spawn(process.execPath,[fileURLToPath(new URL("serve.mjs",import.meta.url))],
  {env:{...process.env,GOBBS_CR176_PORT:"0",GOBBS_CR176_BIND:"127.0.0.1"},stdio:["ignore","pipe","inherit"]})
const profiles=[]
const browsers=[]
try {
  const ready=await new Promise((ok,reject)=>{
    server.stdout.once("data",out=>ok(String(out)))
    server.once("exit",code=>reject(new Error("Server exit "+code)))
  })
  const route=ready.match(/\b(\d+)(\/machine\/at-rest\/pretend\/cr176)/)
  assert.ok(route,ready)
  const home="http://127.0.0.1:"+route[1]+route[2]
  const beforeText=await fetch(home+"/station").then(r=>r.text())
  const before=JSON.parse(beforeText)
  assert.equal((await fetch(home+"/station",{method:"POST",body:"unavailable"})).status,405)
  assert.equal((await fetch(home+"/read?slice=4")).status,400)
  const measurements=[]
  for(const [width,height,touch] of [[1280,920,false],[390,844,true]]) {
    const profile=mkdtempSync(join(process.env.GOBBS_CR176_SCRATCH ?? "/workspace/scratch","gobbs-cr176-chromium-"))
    profiles.push(profile)
    const browser=spawn(process.env.GOBBS_CR176_CHROMIUM ?? "chromium",[
      "--headless=new","--no-sandbox","--disable-background-networking","--no-first-run",
      "--remote-debugging-port=0","--user-data-dir="+profile,"about:blank"
    ],{stdio:"ignore"})
    browsers.push(browser)
    const portFile=join(profile,"DevToolsActivePort")
    for(let i=0;!existsSync(portFile)&&i<100;i++) await delay(60)
    const port=readFileSync(portFile,"utf8").split("\n")[0]
    const pages=await fetch("http://127.0.0.1:"+port+"/json/list").then(r=>r.json())
    const ws=new WebSocket(pages.find(page=>page.type==="page").webSocketDebuggerUrl)
    await new Promise((ok,reject)=>{ws.addEventListener("open",ok);ws.addEventListener("error",reject)})
    const pending=new Map()
    const faults=[],requests=[]
    let id=0
    ws.addEventListener("message",({data})=>{
      const msg=JSON.parse(data)
      if(msg.id){pending.get(msg.id)(msg);pending.delete(msg.id)}
      if(msg.method==="Runtime.exceptionThrown") faults.push(msg.params.exceptionDetails)
      if(msg.method==="Network.requestWillBeSent") requests.push(msg.params.request.url)
    })
    async function send(method,params={}) {
      const key=++id
      const reply=await new Promise(ok=>{pending.set(key,ok);ws.send(JSON.stringify({id:key,method,params}))})
      assert.ok(!reply.error,JSON.stringify(reply.error))
      return reply.result
    }
    async function evaluate(expression) {
      const {result,exceptionDetails}=await send("Runtime.evaluate",{expression,returnByValue:true})
      assert.ok(!exceptionDetails,JSON.stringify(exceptionDetails))
      return result.value
    }
    const el=id=>"document.getElementById("+JSON.stringify(id)+")"
    const text=id=>evaluate(el(id)+"?.textContent ?? ''")
    async function until(id,pattern) {
      let value
      for(let i=0;i<100;i++){value=await text(id);if(pattern.test(value)) return value;await delay(45)}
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
    await until("station",/TURN 2.*String 0/)
    await until("view",/ordinary sight · quiet/)
    const frozen=()=>evaluate('["gallery","seat","station","history"].map(k=>document.getElementById(k).outerHTML).join("|")')
    const originalStanding=await frozen()
    const hit=await evaluate(`(()=>{const e=document.querySelector('[data-target="ROOMING/07"]');e.scrollIntoView({block:"center"});const p=e.getBoundingClientRect();return {x:p.x+p.width/2,y:p.y+p.height/2};})()`)
    if(touch) {
      await send("Input.dispatchTouchEvent",{type:"touchStart",touchPoints:[hit]})
      await send("Input.dispatchTouchEvent",{type:"touchEnd",touchPoints:[]})
    } else {
      await send("Input.dispatchMouseEvent",{type:"mousePressed",button:"left",clickCount:1,...hit})
      await send("Input.dispatchMouseEvent",{type:"mouseReleased",button:"left",clickCount:1,...hit})
    }
    await until("particular",/Finger · ROOMING\/07/)
    await choose("bar-target","ROOMING/07")
    await click("bar-hold")
    await until("particular",/Bar · ROOMING\/07/)
    const stableParticular=await text("particular")
    await choose("slice","3")
    const obstruction=await until("eye-read",/Monitor first at t=0\.797912844/)
    await until("section-read",/t=1\.000000000/)
    assert.ok(!/PRETEND/.test(await text("plan")))
    await click("see")
    await until("view",/FOR PRETENDING/)
    await until("plan",/PRETEND/)
    const measure=await until("measure",/ACROSS.*UP BY.*OUT BY/)
    await click("reverse")
    await until("pinned",/SIX → PARTICULAR/)
    assert.notEqual(await text("measure"),measure)
    await choose("pivot","45","input")
    await until("angle",/45°/)
    await click("reference")
    await until("measure",new RegExp(measure.replace(/[.*+?^${}()|[\]\\]/g,"\\$&")))
    await choose("toward","UNSOURCED")
    await until("measure",/no signed 3-D point or depth/)
    await choose("toward","SIX")
    for(const i of [0,1,2,3]){
      await choose("slice",String(i))
      await until("section-read",new RegExp("^"+samples[i].angle+"°"))
      await until("eye-read",new RegExp(samples[i].openingPlaneT.toFixed(9).replace(".","\\.")))
    }
    await choose("hailing","relevant")
    await until("bell",/Relevant · ROOMING\/07\/T/)
    await until("hailing-reading",/HAILING\/1.*BUG|HAILING\/1.*ROOMING\/07\/T/)
    for(const h of ["stale","foreign","withdrawn","quiet"]){
      await choose("hailing",h)
      await until("bell",new RegExp("^"+h+"$"))
      assert.equal(await text("hailing-reading"),"")
    }
    await choose("pull","-2","input")
    await until("curve",/station -2.*comparison travel 0\.40.*actual carried fraction NIL/)
    await choose("lock","toward")
    await until("curve",/TOWARD · station -2/)
    await choose("pull","5","input")
    await until("curve",/station 5.*comparison travel 1\.00/)
    await click("release-pull")
    await until("curve",/station 0/)
    await click("reference-pull")
    await until("curve",/station 5/)
    await click("release-pull")
    await until("curve",/station 0/)
    await choose("bar-target","ROOMING/08")
    await click("bar-hold")
    await until("particular",/ROOMING\/08/)
    await click("reference-pull")
    await until("curve",/station 0/)
    assert.equal(await text("comparison"),"")
    await choose("bar-target","ROOMING/07")
    await click("bar-hold")
    await until("particular",/ROOMING\/07/)
    // Open requests on the receiving side leave its intermediate cap intact.
    await choose("owner","peer")
    await until("stewardship",/requested Open · effective Intervening I/)
    await until("view",/^unavailable$/)
    await choose("owner","local")
    for(const [i,setting] of [...sourceSettings(),...sourceSettings().reverse()]){
      await choose("veil",String(i))
      await until("stewardship",new RegExp("effective "+setting+"$"))
    }
    await click("withdraw")
    await until("stewardship",/effective Blank/)
    await choose("veil","3")
    await click("return")
    await until("view",/^ordinary sight$/)
    assert.equal(await text("particular"),stableParticular)
    assert.ok(!/PRETEND/.test(await text("plan")))
    await click("displace")
    await until("displaced",/comparison \+X separation 2/)
    await click("displace")
    await until("displaced",/comparison \+X separation 3/)
    assert.equal(await frozen(),originalStanding)
    assert.equal(await evaluate("document.documentElement.scrollWidth <= window.innerWidth"),true)
    assert.deepEqual(faults,[])
    assert.ok(requests.every(url=>url.startsWith(home) || url==="data:,"),JSON.stringify(requests.filter(url=>!url.startsWith(home))))
    const afterText=await fetch(home+"/station").then(r=>r.text())
    assert.equal(afterText,beforeText)
    measurements.push({width,height,access:touch?"touch and Bar":"pointer and Bar",obstruction,measure,unchangedSnapshot:true})
    ws.close()
    console.log(width+"×"+height+" · served through sight, source pin, Gauge, steward cap, Hailing and pull. Exact server snapshot preserved.")
  }
  if(process.argv.includes("--record")) writeFileSync(new URL("evidence.json",import.meta.url),JSON.stringify({
    route:route[2], servedCommit:build, measurements, audit:before.audit, bellows:samples,
    gauge:{baseline,reversed,moved}, pulls, eligibility:"synthetic server occurrence",
    nativeAuthority:"CR-174 sealed records carried as inherited evidence", currentNativeReplay:false
  },null,2)+"\n")
} finally {
  for(const browser of browsers) browser.kill()
  const exited=browser=>browser.exitCode!==null||browser.signalCode!==null?Promise.resolve():new Promise(ok=>browser.once("exit",ok))
  await Promise.all(browsers.map(exited))
  server.kill()
  await exited(server)
  for(const profile of profiles) rmSync(profile,{recursive:true,force:true})
}
function sourceSettings(){return original.localSettings.map((setting,i)=>[i,setting])}
