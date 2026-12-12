import assert from "node:assert/strict"
const {chromium}=await import(process.env.STEERING_PLAYWRIGHT)
const profiles=[
  {profile:"4400 ordinary viewer", url:"http://127.0.0.1:4400/machine/at-rest?regard=flat", build:"241d61a88a580ba00dc1bfe206568cb56e92a969"},
  {profile:"4401 single ordinary viewer", url:"http://127.0.0.1:4401/machine/at-rest", build:process.env.THIRTIETH_EXPECT_BUILD}
]
const browser=await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,args:["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]})
const runs=[]
try {
  for(const profile of profiles) for(const [width,height,touch] of [[1280,920,false],[390,844,true],[844,390,true]]){
    const page=await browser.newPage({viewport:{width,height},hasTouch:touch,reducedMotion:"reduce"})
    page.setDefaultTimeout(10000)
    const start=performance.now()
    assert.equal((await page.goto(profile.url)).status(),200)
    const aperture=page.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]")
    await aperture.waitFor()
    const startupMs=performance.now()-start
    const root=page.locator("#at-rest")
    assert.equal(await root.getAttribute("data-build"),profile.build)
    const readTimesMs=await page.locator("#at-rest-hook").evaluate(async(el)=>{
      const hook=window.liveSocket.owner(el).getHook(el)
      const samples=[]
      for(let i=0;i<12;i++){
        const before=performance.now()
        await new Promise((resolve,reject)=>hook.pushEvent("at-rest-context",{},reply=>reply.context ? resolve(reply) : reject(new Error("missing context"))))
        samples.push(performance.now()-before)
      }
      return samples
    })
    const canvas=page.locator("#at-rest-canvas")
    await canvas.evaluate(el=>el.scrollIntoView({block:"center"}))
    const client=await page.context().newCDPSession(page)
    await client.send("Performance.enable")
    const measure=async()=>Object.fromEntries((await client.send("Performance.getMetrics")).metrics.map(({name,value})=>[name,value]))
    const raf=()=>page.evaluate(()=>new Promise(done=>requestAnimationFrame(()=>requestAnimationFrame(done))))
    await raf()
    const initial=await aperture.getAttribute("data-view")
    const point=await canvas.evaluate(el=>{
      const box=el.getBoundingClientRect()
      for(const fx of [.68,.5,.35])for(const fy of [.32,.47,.57,.65]){
        const x=box.x+fx*box.width,y=box.y+fy*box.height
        if(y>8&&y<innerHeight-20&&x+55<innerWidth&&document.elementFromPoint(x,y)===el)return {x,y}
      }
      return null
    })
    assert.ok(point)
    const input=[]
    for(const canceled of [false,false,false,true,true,true]){
      const {x,y}=point
      let started
      if(touch){await client.send("Input.dispatchTouchEvent",{type:"touchStart",touchPoints:[{x,y}]})}
      else{await page.mouse.move(x,y);await page.mouse.down()}
      started=await measure()
      if(touch){
        for(let i=1;i<=12;i++)await client.send("Input.dispatchTouchEvent",{type:"touchMove",touchPoints:[{x:x+4*i,y:y+0.5*i}]})
      }else await page.mouse.move(x+48,y+6,{steps:12})
      await raf()
      const displaced=(await aperture.getAttribute("data-view"))!==initial
      if(touch) await client.send("Input.dispatchTouchEvent",{type:canceled?"touchCancel":"touchEnd",touchPoints:[]})
      else {
        if(canceled)await aperture.evaluate(el=>{
          const hook=window.liveSocket.owner(el.parentElement).getHook(el.parentElement)
          const id=[...hook.appliance.contacts.keys()][0]
          if(id!=null)el.dispatchEvent(new PointerEvent("pointercancel",{pointerId:id,pointerType:"mouse",bubbles:true}))
        })
        await page.mouse.up()
      }
      await raf()
      const ended=await measure()
      await canvas.press("Home")
      await raf()
      const exactReturn=(await aperture.getAttribute("data-view"))===initial
      assert.ok(displaced&&exactReturn)
      input.push({canceled,nativeTouch:touch,displaced,exactReturn,
        mainThreadMs:(ended.TaskDuration-started.TaskDuration)*1000,
        layouts:ended.LayoutCount-started.LayoutCount})
    }
    runs.push({profile:profile.profile,build:profile.build,viewport:[width,height],startupMs,readTimesMs,input})
    await page.close()
  }
}finally{await browser.close()}
console.log(JSON.stringify({workload:"Twelve ordinary addressed context reads. Three completed and three canceled 12-move navigations in each viewport. Desktop cancellation dispatches pointercancel on the real capture. Touch cancellation uses CDP. Home is a separate explicit Return.",runs},null,2))
