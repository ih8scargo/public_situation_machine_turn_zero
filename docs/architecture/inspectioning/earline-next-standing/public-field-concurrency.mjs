import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const origin = process.env.EARLINE_ORIGIN || "http://127.0.0.1:14760"
assert.match(origin, /^http:\/\/127\.0\.0\.1:\d+$/)
const build = "b647190f903d855456669932986c885f9d8c063d"
const browser = await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,
  args:["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]})
const results=[]
const suffix=(list, key)=>{
  const sorted=list.map(row=>row[key]).sort((a,b)=>a-b)
  return {n:sorted.length,p50:sorted[Math.ceil(sorted.length*.5)-1],
    p95:sorted[Math.ceil(sorted.length*.95)-1],max:sorted.at(-1)}
}

async function open() {
  const page=await browser.newPage({viewport:{width:1280,height:920},reducedMotion:"reduce"})
  const replies=[], errors=[], sent=new Map()
  let mode="setup"
  page.on("pageerror",e=>errors.push(e.message))
  page.on("websocket",socket=>{
    socket.on("framesent", ({payload})=>{
      const f=JSON.parse(payload.toString())
      if(f[3]==="event"&&f[4]?.event==="at-rest-conjoint") {
        sent.set(f[1],{mode,action:f[4].value.action,timestamp:performance.now(),reference:!!f[4].value.reference})
      }
    })
    socket.on("framereceived",({payload})=>{
      const wire=payload.toString()
      const f=JSON.parse(wire)
      if(f[3]!=="phx_reply"||!sent.has(f[1])) return
      const r=sent.get(f[1])
      sent.delete(f[1])
      const {r:reply,...patch}=f[4].response.diff??{}
      replies.push({mode:r.mode, action:r.action, sentReference:r.reference,
        elapsedMs:performance.now()-r.timestamp, decodedBytes:Buffer.byteLength(wire),
        nonReplyDiffKeys:Object.keys(patch).length,reuse:reply?.reuse??null,refusal:reply?.refusal??null})
    })
  })
  assert.equal((await page.goto(origin+"/machine/at-rest")).status(),200)
  await page.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]").waitFor()
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"),build)
  const hook=page.locator("#at-rest-hook")
  await hook.evaluate(el=>new Promise(resolve=>window.liveSocket.owner(el).getHook(el).appliance.select("ninth-perch",false,resolve)))
  await page.locator("#at-rest-conjoint > summary").press("Enter")
  await page.waitForFunction(()=>{
    const el=document.querySelector("#at-rest-hook")
    return window.liveSocket.owner(el).getHook(el).appliance.conjointRegard.references.has("A")
  })
  const current=chart=>hook.evaluate((el,chart)=>window.liveSocket.owner(el).getHook(el)
    .appliance.conjointRegard.references.get(chart)?.reading,chart)
  await hook.evaluate(el=>{
    const app=window.liveSocket.owner(el).getHook(el).appliance
    const state={canvas:app.canvas,draws:0,disposals:0}
    const draw=app.renderer.render.bind(app.renderer),dispose=app.renderer.dispose.bind(app.renderer)
    app.renderer.render=(...args)=>{state.draws++;return draw(...args)}
    app.renderer.dispose=(...args)=>{state.disposals++;return dispose(...args)}
    window.cr011Visual=state
  })
  const recordDrawCount=()=>page.evaluate(()=>window.cr011Visual.draws)
  const choose=async(chart,lane)=>{
    mode=lane
    const start=performance.now(), first=replies.length, before=await recordDrawCount()
    await hook.evaluate((el,[chart,lane])=>{
      const c=window.liveSocket.owner(el).getHook(el).appliance.conjointRegard
      if(lane==="full")c.references.delete(chart)
      c.read(chart)
    },[chart,lane])
    await page.waitForFunction(chart=>{
      const el=document.querySelector("#at-rest-hook")
      const c=window.liveSocket.owner(el).getHook(el).appliance.conjointRegard
      return c.chart===chart&&!c.request&&c.references.has(chart)
    },chart)
    await page.evaluate(()=>new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve))))
    const after=await recordDrawCount()
    assert.equal(replies.length,first+1)
    const reply=replies.at(-1)
    assert.equal(reply.action,chart)
    assert.equal(reply.refusal,null)
    assert.equal(reply.reuse,lane==="warm")
    return {...reply,twoFrameMs:performance.now()-start,draws:after-before}
  }
  const a=await current("A")
  const cold=await choose("B","firstB")
  const b=await current("B")
  const readings={A:a,B:b}
  return {
    cold,
    elected:replies.find(row=>row.action==="elect"),
    run:async(chart,lane)=>{
      const sample=await choose(chart,lane)
      assert.deepEqual(await current(chart),readings[chart])
      return sample
    },
    fallback:async()=>{
      mode="missing"
      const start=replies.length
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
      const fallback=replies.slice(start)
      assert.deepEqual(fallback.map(x=>x.reuse),[true,false])
      assert.deepEqual(await current("B"),b)
      return fallback
    },
    done:async()=>{
      await hook.evaluate(el=>window.liveSocket.owner(el).getHook(el).appliance.conjointRegard.close(true))
      await page.waitForFunction(()=>!document.querySelector("#at-rest-conjoint").open)
      const fidelity=await hook.evaluate(el=>{
        const app=window.liveSocket.owner(el).getHook(el).appliance, s=window.cr011Visual
        return {turn:app.context.standing.turn,selected:app.selected,focus:document.activeElement.tagName,
          oneRetainedCanvas:app.canvas===s.canvas&&document.querySelectorAll("#at-rest-canvas").length===1,
          disposals:s.disposals}
      })
      assert.deepEqual(fidelity,{turn:0,selected:"ninth-perch",focus:"SUMMARY",oneRetainedCanvas:true,disposals:0})
      assert.deepEqual(errors,[])
      await page.close()
      return fidelity
    }
  }
}

try{
  for (const count of [1,4]){
    const sessions=await Promise.all(Array.from({length:count},open))
    const samples=[]
    for(let i=0;i<24;i++){
      const chart=i%2===0?"A":"B"
      const lane=i%4<2?"warm":"full"
      samples.push(...await Promise.all(sessions.map(session=>session.run(chart,lane))))
    }
    const recovery=await sessions[0].fallback()
    assert.deepEqual(recovery.map(r=>r.sentReference),[true,false])
    const fidelity=await Promise.all(sessions.map(session=>session.done()))
    const summary=Object.fromEntries(["warm","full"].map(lane=>[lane,
      Object.fromEntries(["A","B"].map(chart=>{
        const laneRows=samples.filter(r=>r.mode===lane&&r.action===chart)
        return [chart,Object.fromEntries(["elapsedMs","twoFrameMs","decodedBytes","draws","nonReplyDiffKeys"]
          .map(metric=>[metric,suffix(laneRows,metric)]))]
      }))]))
    results.push({sessions:count, setup:sessions.map(x=>({election:x.elected,firstB:x.cold})),
      shapedReadCount:samples.length,summary, samples, recovery, fidelity})
  }
} finally { await browser.close() }
await writeFile(process.argv[2],JSON.stringify({build,results},null,2)+"\n")
