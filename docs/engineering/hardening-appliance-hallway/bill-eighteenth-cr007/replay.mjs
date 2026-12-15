// CR-007 replay adapted from Earline’s exact seventh-economy.mjs (f0560228).
import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"
import {gzipSync} from "node:zlib"
const {chromium}=await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const origin=process.env.EARLINE_ORIGIN || "http://127.0.0.1:15732"
assert.match(origin,/^http:\/\/127\.0\.0\.1:\d+$/)
const build=process.env.THIRTIETH_EXPECT_BUILD
const browser=await chromium.launch({executablePath:process.env.STEERING_CHROMIUM || "/usr/bin/chromium",
 args:["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]})
try {
  const page=await browser.newPage({viewport:{width:1280,height:920},reducedMotion:"reduce"})
  const pending=new Map(), responses=[], errors=[]
  const cdp = await page.context().newCDPSession(page)
  await cdp.send("Network.enable")
  const extensions = []
  cdp.on("Network.webSocketHandshakeResponseReceived", ({response}) => {
    const negotiated = Object.entries(response.headers).find(([name]) => name.toLowerCase() === "sec-websocket-extensions")
    extensions.push(negotiated?.[1] ?? null)
  })
  let mode="first"
  page.on("pageerror",e=>errors.push(e.message))
  page.on("websocket", socket=>{
    socket.on("framesent",({payload})=>{
      const f=JSON.parse(payload.toString())
      if(f[3]==="event" && f[4].event==="at-rest-conjoint")
        pending.set(f[1],{mode,action:f[4].value.action,start:performance.now(),sentReference:typeof f[4].value.reference==="string"})
    })
    socket.on("framereceived",({payload})=>{
      const raw=payload.toString(), f=JSON.parse(raw), request=pending.get(f[1])
      if(f[3]!=="phx_reply" || !request)return
      pending.delete(f[1])
      const {r:reply,...patch}=f[4]?.response?.diff ?? {}
      responses.push({mode:request.mode,action:request.action,sentReference:request.sentReference,
        ms:+(performance.now()-request.start).toFixed(3), decoded:Buffer.byteLength(raw), gzipEstimate:gzipSync(raw).length,
        patchKeys:Object.keys(patch), patchJsonBytes: Buffer.byteLength(JSON.stringify(patch)), replyKeys:Object.keys(reply??{}), reuse:reply?.reuse??null, refusal:reply?.refusal??null})
    })
  })
  assert.equal((await page.goto(origin+"/machine/at-rest", {waitUntil:"domcontentloaded", timeout:60000})).status(),200)
  await page.locator(".phx-connected #at-rest-aperture[data-renderer=three]").waitFor()
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"),build)
  const hook=page.locator("#at-rest-hook")
  await hook.evaluate(el=>new Promise(resolve=>window.liveSocket.owner(el).getHook(el).appliance.select("ninth-perch",false,resolve)))
  const data=fn=>hook.evaluate(fn)
  const panel=page.locator("#at-rest-conjoint")
  await panel.locator(":scope > summary").press("Enter")
  const button=chart=>panel.locator('[data-conjoint-action="'+chart+'"]')
  await page.waitForFunction(()=> {
    const el=document.querySelector("#at-rest-hook"), app=window.liveSocket.owner(el).getHook(el).appliance
    return Boolean(app.conjointRegard.references.get("A"))
  })
  const getRead=chart=>data(el=> {
    const c=window.liveSocket.owner(el).getHook(el).appliance.conjointRegard
    return Object.fromEntries([...c.references].map(([key,packet])=>[key,packet.reading]))
  }).then(result=>result[chart])
  await data(el=>{
    const app=window.liveSocket.owner(el).getHook(el).appliance, render=app.renderer.render.bind(app.renderer)
    const stats={draws:0,invalidates:0,disposals:0,patches:0,canvas:app.canvas,pausedAt:performance.now()}
    const invalidate=app.invalidate.bind(app), dispose=app.renderer.dispose.bind(app.renderer)
    app.invalidate=(...args)=>{stats.invalidates++;return invalidate(...args)}
    app.renderer.render=(...args)=>{stats.draws++;return render(...args)}
    app.renderer.dispose=(...args)=>{stats.disposals++;return dispose(...args)}
    const obs=new MutationObserver(entries=>stats.patches+=entries.length)
    obs.observe(app.aperture.parentElement,{subtree:true,attributes:true,childList:true})
    window.earlineStats=stats
  })
  const samples=[]
  const choose=async (chart,lane)=>{
    mode=lane
    if (lane === "rehydrate") await hook.evaluate((el, target) =>
      window.liveSocket.owner(el).getHook(el).appliance.conjointRegard.references.delete(target), chart)
    const previous=responses.length
    const begin = await page.evaluate(() => [window.earlineStats.draws, window.earlineStats.invalidates])
    const t=performance.now()
    await hook.evaluate((el,chart)=>window.liveSocket.owner(el).getHook(el).appliance.conjointRegard.read(chart),chart)
    await page.waitForFunction(chart=>{
      const el=document.querySelector("#at-rest-hook"), app=window.liveSocket.owner(el).getHook(el).appliance
      return app.conjointRegard.chart===chart && !app.conjointRegard.request
    },chart,{timeout:12000}).catch(e=>{console.log(JSON.stringify(responses.slice(-5)));throw e})
    await page.evaluate(()=>new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve))))
    assert.equal(responses.length,previous+1)
    const record=responses.at(-1)
    assert.equal(record.action,chart)
    assert.equal(record.refusal,null)
    if(lane==="warm") assert.equal(record.reuse,true)
    if(lane==="rehydrate") assert.equal(record.reuse,false)
    const elapsed = +(performance.now()-t).toFixed(3)
    const end = await page.evaluate(() => [window.earlineStats.draws, window.earlineStats.invalidates])
    samples.push({...record, hookToTwoFramesMs:elapsed, draws:end[0]-begin[0], invalidates:end[1]-begin[1]})
    return getRead(chart)
  }
  const expected={A:await getRead("A"),B:await choose("B","first-signed-B")}
  assert.ok(expected.A && expected.B)
  for(let i=0;i<48;i++){
    const chart=i%2===0?"A":"B"
    const lane=i%4<2?"warm":"rehydrate"
    assert.deepEqual(await choose(chart,lane),expected[chart])
  }
  const invalid=await data(el=>new Promise(resolve=>{
    const app=window.liveSocket.owner(el).getHook(el).appliance
    app.sendPreference("at-rest-conjoint",{action:"A",token:"not-the-elected-token",source:app.context.selected.source,
      revision:app.root.dataset.build,reference:app.conjointRegard.references.get("A").id},resolve)
  }))
  assert.ok(invalid.refusal)
  const guards={}
  for(const [name,change] of Object.entries({foreignScope:{scope:"foreign"},receiver:{receiver_revision:["foreign"]},
      build:{revision:"obsolete"},source:{source:"foreign"},session:{token:"foreign"}})){
    const answer=await hook.evaluate((el,change)=>new Promise(resolve=>{
      const app=window.liveSocket.owner(el).getHook(el).appliance
      const c=app.conjointRegard
      const {scope,geometry_revision,receiver_revision,selected}=app.context
      app.hook.pushEvent("at-rest-conjoint",{action:"B",scope,geometry_revision,receiver_revision,source:selected.source,
        revision:app.root.dataset.build,token:c.token,reference:c.references.get("B")?.id,...change},resolve)
    }),change)
    assert.ok(answer.refusal,name)
    guards[name]=answer.refusal
  }
  mode="missing-fragment"
  const missingStart=responses.length
  await hook.evaluate(el=>{
    const app=window.liveSocket.owner(el).getHook(el).appliance
    const send=app.sendPreference
    app.sendPreference=function(event,packet,reply){
      app.sendPreference=send
      return send.call(app,event,packet,response=>{
        app.conjointRegard.references.delete("B")
        reply(response)
      })
    }
    app.conjointRegard.read("B")
  })
  await page.waitForFunction(()=>{
    const el=document.querySelector("#at-rest-hook")
    const c=window.liveSocket.owner(el).getHook(el).appliance.conjointRegard
    return c.chart==="B"&&!c.request&&c.references.has("B")
  })
  const missing=responses.slice(missingStart).map(row=>row.reuse)
  assert.deepEqual(missing,[true,false])
  assert.deepEqual(await getRead("B"),expected.B)
  const referenceProbe={}
  for(const chart of ["A","B"]){
    const reading=expected[chart]
    referenceProbe[chart]={reliableSix:reading.reliable_six,
      signedRegarding:reading.regarding,routeSource:reading.route?.helical?.spatial_source,
      framingTail:reading.string_regarding?.interim_interim_tail,
      materialIdentity:reading.string_regarding?.material_identity,
      fittedPinning:reading.string_regarding?.fitted_pinning}
  }
  const metrics=await data(el=>{
    const app=window.liveSocket.owner(el).getHook(el).appliance, s=window.earlineStats
    return {draws:s.draws,invalidates:s.invalidates,rendererDisposals:s.disposals,mutationRecords:s.patches,
      oneCanvas:app.canvas===s.canvas&&document.querySelectorAll("#at-rest-canvas").length===1,
      selected:app.selected,turn:app.context.standing.turn}
  })
  await hook.evaluate(el=>window.liveSocket.owner(el).getHook(el).appliance.conjointRegard.close(true))
  await page.waitForFunction(()=>!document.querySelector("#at-rest-conjoint").open)
  const after=await data(el=>{
    const app=window.liveSocket.owner(el).getHook(el).appliance
    return {turn:app.context.standing.turn,selected:app.selected, focus:document.activeElement?.nodeName}
  })
  assert.equal(after.turn,0)
  assert.equal(after.selected,"ninth-perch")
  assert.deepEqual(errors,[])
  const p=(arr,q)=>[...arr].sort((a,b)=>a-b)[Math.ceil(q*arr.length)-1]
  const summary=Object.fromEntries(["first-signed-B","warm","rehydrate"].map(lane=>{
    const list=samples.filter(x=>x.mode===lane)
    return [lane,{n:list.length,...Object.fromEntries(["decoded","gzipEstimate","ms","hookToTwoFramesMs","patchJsonBytes","draws","invalidates"].map(k=>
      [k,{p50:p(list.map(x=>x[k]),.5),p95:p(list.map(x=>x[k]),.95)}]))}]
  }))
  await writeFile(process.argv[2]||"/tmp/earline-conjoint-economy.json",JSON.stringify({build,extensions,metrics,after,guards,missing,referenceProbe,wrongTokenRefused:true,exactFieldEquality:true,summary,samples},null,2)+"\n")
  console.log(JSON.stringify(summary))
} finally {await browser.close()}
