import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"
import {gzipSync} from "node:zlib"
const {chromium}=await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const origin=process.env.EARLINE_ORIGIN || "http://127.0.0.1:15732"
assert.match(origin,/^http:\/\/127\.0\.0\.1:\d+$/)
const build="d15137eb66185f3d844380d266f1666acec24508"
const browser=await chromium.launch({executablePath:process.env.STEERING_CHROMIUM || "/usr/bin/chromium",
 args:["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]})
try {
  const page=await browser.newPage({viewport:{width:1280,height:920},reducedMotion:"reduce"})
  const pending=new Map(), responses=[], errors=[]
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
        patchKeys:Object.keys(patch), replyKeys:Object.keys(reply??{}), reuse:reply?.reuse??null, refusal:reply?.refusal??null})
    })
  })
  assert.equal((await page.goto(origin+"/machine/at-rest")).status(),200)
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
    samples.push({...record, hookToTwoFramesMs:+(performance.now()-t).toFixed(3)})
    return getRead(chart)
  }
  const expected={A:await getRead("A"),B:await choose("B","first-signed-B")}
  assert.ok(expected.A && expected.B)
  for(let i=0;i<Number(process.env.EARLINE_REFERENCE_SAMPLES||48);i++){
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
  const rejected = {}
  for (const [name, changes] of Object.entries({staleBuild:{revision:"0".repeat(40)},
      foreignScope:{scope:"foreign-scope"}, changedReceiver:{receiver_revision:["foreign"]}, changedSource:{source:"rooming:pretend/01/pocketing/02"}, foreignToken:{token:"foreign-scope"}})) {
    const outcome = await hook.evaluate((el, changes) => new Promise(resolve => {
      const app=window.liveSocket.owner(el).getHook(el).appliance
      const c=app.conjointRegard
      app.hook.pushEvent("at-rest-conjoint",{action:"B",token:c.token,source:app.context.selected.source,
        revision:app.root.dataset.build,reference:c.references.get("B")?.id,scope:app.context.scope,
        geometry_revision:app.context.geometry_revision,receiver_revision:app.context.receiver_revision,...changes},resolve)
    }), changes)
    assert.ok(outcome.refusal,name)
    rejected[name]=outcome.refusal
  }
  // Emulate losing only the browser's geometry fragment after sending an authentic reference.
  mode="missing-fragment"
  const start=responses.length
  await hook.evaluate(el=>{
    const app=window.liveSocket.owner(el).getHook(el).appliance
    const original=app.sendPreference
    app.sendPreference=function(event,packet,reply){
      if(event==="at-rest-conjoint"&&packet.action==="B"){
        app.sendPreference=original
        return original.call(app,event,packet,result=>{
          app.conjointRegard.references.delete("B")
          reply(result)
        })
      }
      return original.call(app,event,packet,reply)
    }
    app.conjointRegard.read("B")
  })
  await page.waitForFunction(()=>{
    const el=document.querySelector("#at-rest-hook")
    const c=window.liveSocket.owner(el).getHook(el).appliance.conjointRegard
    return c.chart==="B"&&!c.request&&c.references.has("B")
  })
  assert.deepEqual(responses.slice(start).map(x=>x.reuse),[true,false])
  assert.deepEqual(await getRead("B"),expected.B)
  const recovery={replies:responses.slice(start),exactFieldEquality:true}
  mode="reconnect"
  const rejoinStart=responses.length
  await page.evaluate(()=>new Promise(resolve=>{
    const conn=window.liveSocket.socket.conn
    conn.addEventListener("close",resolve,{once:true})
    conn.close()
  }))
  let resumed = true
  await page.waitForFunction(()=>{
    const el=document.querySelector("#at-rest-hook")
    const c=window.liveSocket?.owner(el)?.getHook(el)?.appliance?.conjointRegard
    return c?.chart==="B"&&!c.resume&&!c.request&&c.references.has("B")
  },null,{timeout:7000}).catch(()=>{resumed=false})
  const reconnect = {resumed,replies:responses.slice(rejoinStart),
    exactFieldEquality:resumed && JSON.stringify(await getRead("B"))===JSON.stringify(expected.B),
    readback:await page.evaluate(()=>{
      const el=document.querySelector("#at-rest-hook")
      const app=window.liveSocket?.owner(el)?.getHook(el)?.appliance
      const c=app?.conjointRegard
      return {url:location.pathname,connected:window.liveSocket?.socket.isConnected()??false,
        frame:document.querySelector("#at-rest")?.dataset.build??null,
        documentState:document.readyState,chart:c?.chart,resume:c?.resume,
        request:Boolean(c?.request),references:[...(c?.references.keys()??[])],open:c?.panel.open,
        status:c?.status.textContent,selected:app?.selected,turn:app?.context?.standing?.turn}
    })}
  if(!resumed){
    await writeFile(process.argv[2],JSON.stringify({build,rejected,recovery,reconnect,errors},null,2)+"\n")
    console.log(JSON.stringify(reconnect))
  } else {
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
    return [lane,{n:list.length,...Object.fromEntries(["decoded","gzipEstimate","ms","hookToTwoFramesMs"].map(k=>
      [k,{p50:p(list.map(x=>x[k]),.5),p95:p(list.map(x=>x[k]),.95)}]))}]
  }))
  await writeFile(process.argv[2]||"/tmp/earline-conjoint-economy.json",JSON.stringify({build,metrics,after,rejected,recovery,reconnect,wrongTokenRefused:true,exactFieldEquality:true,summary,samples},null,2)+"\n")
  console.log(JSON.stringify(summary))
  }
} finally {await browser.close()}
