// Run at the native root with the private CR109 pair. No valid sweep is issued.
import {readFileSync} from "node:fs"
import {spawnSync} from "node:child_process"
const prefix=readFileSync("test/browser/cr109.mjs","utf8").split("const area=")[0]
async function course(){
  const people=[]
  const order=process.env.REVERSE?[0,1]:[1,0]
  for(const i of order) people[i]=await approach(i?fixture.visitor:fixture.teacher,[390,844,"touch"])
  for(const i of order){
    const actor=people[i],peer=people[1-i],{page,hook}=actor
    const baseline=await actor.snapshot(), other=await peer.snapshot()
    assert.equal(baseline.standing.turn,1-i)
    const settle=()=>page.evaluate(()=>new Promise(r=>requestAnimationFrame(()=>requestAnimationFrame(r))))
    const read=()=>hook.evaluate(el=>{
      const a=window.liveSocket.owner(el).getHook(el).appliance
      const c=a.camera,b=a.canvas.getBoundingClientRect()
      return {camera:[...c.position.toArray(),...c.quaternion.toArray(),...c.projectionMatrix.elements],chart:a.aperture.dataset.regardChart||'A',lock:!!a.context.restep?.token,scroll:scrollY,mid:b.top+b.height/2,size:[b.width,b.height]}
    })
    const mirror=page.locator("#at-rest-draft-bearing")
    await mirror.evaluate(el=>{for(let p=el.parentElement;p;p=p.parentElement)if(p.tagName==="DETAILS")p.open=true})
    if(process.env.PAIR){
      const desk=await approach(i?fixture.visitor:fixture.teacher,layouts[0])
      const desktop=await desk.snapshot()
      const same=(a,b)=>JSON.stringify(a)===JSON.stringify(b)
      console.log("twin",i,same(desktop.standing,baseline.standing),same(desktop.source,baseline.source),same(desktop.receiver,baseline.receiver))
      const monitor=()=>desk.hook.evaluate(el=>window.liveSocket.owner(el).getHook(el).appliance.aperture.dataset.regardChart||"A")
      await mirror.tap();await settle()
      await desk.page.waitForTimeout(500)
      console.log("charts",i,(await read()).chart,await monitor())
      await mirror.tap();await settle()
      for(const client of [actor,desk]){
        const mobile=client===actor
        const session=await client.context.newCDPSession(client.page)
        for(const width of mobile?[390,844]:[1280]){
          if(width===844)await client.page.setViewportSize({width,height:390})
          await client.page.waitForTimeout(400)
          const canvas=client.page.locator("#at-rest-canvas")
          await canvas.evaluate(el=>el.scrollIntoView({block:"center",behavior:"instant"}))
          await client.page.waitForTimeout(200)
          const sample=()=>client.hook.evaluate(el=>{
            const a=window.liveSocket.owner(el).getHook(el).appliance
            return {lock:!!a.context.restep?.token,scroll:scrollY,cam:[...a.camera.position.toArray(),...a.camera.quaternion.toArray()],turn:a.context.standing.turn}
          })
          const b=await canvas.boundingBox()
          const x=Math.round(b.x+.46*b.width),y=Math.round(b.y+.11*b.height)
          const delta=Math.round(.082*b.height)
          const onCanvas=await canvas.evaluate((el,[x,y])=>document.elementFromPoint(x,y)===el,[x,y])
          if(!onCanvas){console.log("occluded",i,width);continue}
          const first=await sample()
          assert.ok(!first.lock)
          const visits=[]
          for(const [from,to] of [[y,y+delta],[y+delta,y],[y,y-delta],[y-delta,y]]){
            if(mobile){
              for(const [type,Y] of [["touchStart",from],["touchMove",to],["touchEnd",null]])
                await session.send("Input.dispatchTouchEvent",{type,touchPoints:Y===null?[]:[{x,y:Y}]})
            }else{
              const mouse=client.page.mouse
              await mouse.move(x,from);await mouse.down();await mouse.move(x,to);await mouse.up()
            }
            await client.page.waitForTimeout(200)
            const next=await sample()
            assert.equal(next.turn,first.turn)
            visits.push([next.scroll-first.scroll,Math.max(...first.cam.map((v,k)=>Math.abs(next.cam[k]-v)))])
          }
          console.log("drag",i,width,delta,JSON.stringify(visits))
        }
      }
      assert.deepEqual(await peer.snapshot(),other)
      await desk.context.close()
      continue
    }
    for(const [width,height] of [[390,844],[844,390],[1280,920],[390,844]]){
      await page.setViewportSize({width,height})
      await page.waitForTimeout(350)
      const before=await read()
      assert.ok(!before.lock)
      const box=await mirror.boundingBox()
      const press=async()=>{if(width===1280)await mirror.press("Enter");else await mirror.tap();await settle()}
      await press()
      const across=await read()
      await press()
      const back=await read()
      assert.equal(across.chart,"B")
      assert.equal(back.chart,before.chart)
      const results=[]
      for(const dy of [-54,54,54]){
        const refused=await hook.evaluate((el,dy)=>new Promise(resolve=>{
          const app=window.liveSocket.owner(el).getHook(el).appliance
          app.sendPreference("at-rest-native-iii",{action:"restep-sweep",token:"unarmed",face:"A",from:[300,60],toward:[300,60+dy]},r=>resolve(Boolean(r.refusal)))
        }),dy)
        results.push(refused)
      }
      assert.ok(results.every(Boolean))
      assert.deepEqual(await actor.snapshot(),baseline)
      assert.deepEqual(await peer.snapshot(),other)
      const delta=(a,b)=>Math.max(...a.camera.map((x,i)=>Math.abs(x-b.camera[i])))
      console.log(JSON.stringify({turn:1-i,width,box,results,canvas:back.size,scroll:[before.scroll,across.scroll,back.scroll],mid:across.mid,change:delta(before,across),returnError:delta(before,back)}))
    }
  }
  assert.deepEqual(errors,[])
}
const result=spawnSync(process.execPath,["--input-type=module"],{stdio:["pipe","inherit","inherit"],input:prefix+"\ntry{await ("+course.toString()+")()}finally{await browser.close()}"})
process.exitCode=result.status??1
