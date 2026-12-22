import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"

const base = process.env.CR172_ORDINARY ?? "http://127.0.0.1:4172"
assert.match(base, /^http:\/\/127\.0\.0\.1:\d+$/)
const build = "4646a580d3a6ad52363013408d288a55070b9dd9"
const {chromium} = await import(process.env.STEERING_PLAYWRIGHT ?? "playwright")
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})

const results = []
try {
  for (const [width,height,input] of [[1100,850,"mouse"], [390,844,"touch"]]) {
    const context = await browser.newContext({viewport:{width,height}, hasTouch:input==="touch",
      reducedMotion:"reduce"})
    try {
      const page = await context.newPage()
      page.setDefaultTimeout(9000)
      const errors = []
      page.on("pageerror", error => errors.push(error.message))
      assert.equal((await page.goto(base + "/machine/at-rest")).status(),200)
      const main = page.locator("#at-rest")
      const canvas = page.locator("#at-rest-canvas")
      const aperture = page.locator("#at-rest-aperture")
      const hook = page.locator("#at-rest-hook")
      const panel = page.locator("#at-rest-coming-aboard")
      const status = page.locator("#at-rest-rehearsal-status")
      const act = control => input==="touch" ? control.tap() : control.click()
      const state = () => hook.evaluate(async el => {
        await new Promise(r=>requestAnimationFrame(()=>requestAnimationFrame(r)))
        const app=window.liveSocket.owner(el).getHook(el).appliance
        return {view:JSON.parse(app.aperture.dataset.view), turn:app.context.standing.turn,
          selected:app.selected??null, acquired:app.context.restep.acquired??null,
          rehearsal:{phase:app.rehearsal.phase,step:app.rehearsal.step,
            door:app.rehearsal.door??null, lock:app.rehearsal.lock??null}}
      })
      await page.locator(".phx-connected #at-rest-aperture[data-renderer=three]").waitFor()
      assert.equal(await main.getAttribute("data-build"),build)
      await canvas.scrollIntoViewIfNeeded()
      const entered = await state()

      // Read a real screen ray at the projected COB. Keep hit testing separate
      // from motion and from the actual pointer/touch release below.
      const contact = await hook.evaluate(el=>{
        const app=window.liveSocket.owner(el).getHook(el).appliance
        const {camera,canvas,things,meshes,ray,model}=app
        const cob=things.get("bodily-cob"), rect=canvas.getBoundingClientRect()
        const ndc=model.view.center.clone().set(...cob.origin).project(camera)
        const x=Math.round(rect.x+(ndc.x+1)*rect.width/2)
        const y=Math.round(rect.y+(1-ndc.y)*rect.height/2)
        const event={clientX:x,clientY:y}
        const visible=app.hitIds(event)
        const candidates=app.hitIds(event,true)
        const hits=ray.intersectObjects([...meshes.values()].filter(x=>x.visible),true)
        const hit=hits.find(x=>x.object.userData.id==="bodily-cob")
        return {viewport:[innerWidth,innerHeight],screen:[x,y],canvas:[rect.x,rect.y,rect.width,rect.height],
          visible,candidates,pixelTarget:document.elementFromPoint(x,y)?.id,cobOrigin:cob.origin,
          cameraRay:{origin:ray.ray.origin.toArray(),direction:ray.ray.direction.toArray()},
          cobHit:hit?{primitive:hit.object.type,point:hit.point.toArray(),distance:hit.distance,index:hit.faceIndex??null,
            normal:hit.face?.normal.clone().transformDirection(hit.object.matrixWorld).toArray()??null}:null}
      })
      const [x,y]=contact.screen
      if (contact.pixelTarget==="at-rest-canvas") {
        if (input==="touch") await page.touchscreen.tap(x,y)
        else await page.mouse.click(x,y)
      }
      const choices=page.locator("#at-rest-hit-choices")
      const monitorSamples=() => hook.evaluate(el=>{
        const app=window.liveSocket.owner(el).getHook(el).appliance
        const {camera,canvas,model,ray}=app, rect=canvas.getBoundingClientRect()
        const landmarks=[
          ["W center",[3,2.4,-1]],["off-center south-west",[2.5,1.9,-1]],
          ["off-center south-east",[3.5,1.9,-1]],["outside finite +X",[5.4,1.9,-1]],
          ["same south-east again",[3.5,1.9,-1]],["outside CSS test",[30,1.9,-1]]
        ]
        return landmarks.map(([reference,aim])=>{
          const point=model.view.center.clone().set(...aim).project(camera)
          const css=[Math.round(rect.x+(point.x+1)*rect.width/2),Math.round(rect.y+(1-point.y)*rect.height/2)]
          const event={clientX:css[0],clientY:css[1]}
          const screenWithinCss=css[0]>=rect.x&&css[0]<=rect.right&&css[1]>=rect.y&&css[1]<=rect.bottom
          const visible=screenWithinCss?app.hitIds(event):[]
          const all=screenWithinCss?app.hitIds(event,true):[]
          if(!screenWithinCss) app.aimRay(event)
          return {reference,aim,css,canvas:[rect.x,rect.y,rect.width,rect.height],visible,all,
            screenWithinCss,
            ray:{origin:ray.ray.origin.toArray(),direction:ray.ray.direction.toArray()}}
        })
      })
      const beforeNamed=await state()
      const candidate=choices.locator('[data-thing="bodily-cob"]')
      if (await candidate.isVisible()) await act(candidate)
      const afterContact=await state()
      const things=page.locator("#at-rest-things")
      if (await things.getAttribute("open")===null) await things.locator(":scope > summary").press("Enter")
      const named=page.locator("#at-rest-choice-bodily-cob")
      if (await named.count()) await named.press("Enter")
      const namedSelection=await state()
      assert.equal(namedSelection.turn,entered.turn)
      assert.equal(namedSelection.acquired,null)

      // A new visit isolates the read-only rehearsal from the ordinary selection.
      await page.reload()
      await page.locator(".phx-connected #at-rest-aperture[data-renderer=three]").waitFor()
      const before=await state()
      if(await panel.getAttribute("open")===null) await panel.locator(":scope > summary").press("Enter")
      const button = (action,extra="") => panel.locator(`[data-rehearsal="${action}"]${extra}`)
      const phase = value => panel.locator(`:scope[data-phase="${value}"]`).waitFor()
      const locks = []
      await act(button("touch"))
      await phase("seated")
      const seated=await state()
      const cdp=input==="touch"?await context.newCDPSession(page):null
      async function draw(turns,cancel=false) {
        await canvas.scrollIntoViewIfNeeded()
        const rect=await canvas.boundingBox()
        const position=f=>{
          const angle=Math.PI/2+turns*2*Math.PI*f
          return {x:Math.round(rect.x+rect.width*(.5+.25*Math.cos(angle))),
            y:Math.round(rect.y+rect.height*(.5+.25*Math.sin(angle)))}
        }
        const start=position(0)
        if(cdp) await cdp.send("Input.dispatchTouchEvent",{type:"touchStart",touchPoints:[start]})
        else { await page.mouse.move(start.x,start.y); await page.mouse.down() }
        for(let i=1;i<=24;i++){
          const next=position(i/24)
          if(cdp) await cdp.send("Input.dispatchTouchEvent",{type:"touchMove",touchPoints:[next]})
          else await page.mouse.move(next.x,next.y)
        }
        if(cdp) await cdp.send("Input.dispatchTouchEvent",{type:cancel?"touchCancel":"touchEnd",touchPoints:[]})
        else if(cancel){await page.keyboard.press("Escape"); await page.mouse.up()}
        else await page.mouse.up()
        return start
      }
      await draw(.23)
      await page.waitForFunction(()=>document.querySelector("#at-rest-rehearsal-status").textContent.includes("stopped short"))
      const shortRefusal=await status.textContent()
      await draw(.9,true)
      assert.deepEqual(await state(),seated)
      const firstSwirl=await draw(.9)
      await phase("within")
      const door=button("door",'[data-door="ROOMING/01"]')
      await act(door)
      let delivery="pointer"
      if (!(await button("lock").isVisible())) {
        await door.focus()
        await page.keyboard.press("Space")
        delivery="focus + Space"
      }
      await button("lock").waitFor()
      await act(button("lock"))
      await page.waitForFunction(()=>document.querySelector("#at-rest-rehearsal-status").textContent.includes("Rehearsal LOCK"))
      locks.push((await state()).rehearsal.lock)
      const lockMessage=await status.textContent()
      await act(button("reset"))
      await phase("rest")
      const returned=await state()
      assert.deepEqual(returned.view,before.view)
      assert.equal(returned.turn,before.turn)
      assert.equal(returned.acquired,null)
      assert.equal(returned.rehearsal.lock,null)

      await button("touch").press("Enter")
      await phase("seated")
      await button("swirl").press("Enter")
      await phase("within")
      const equivalent=await state()
      assert.equal(equivalent.rehearsal.door,null)
      await button("reset").press("Enter")
      await phase("rest")
      assert.deepEqual((await state()).view,before.view)
      await canvas.scrollIntoViewIfNeeded()
      const defaultSamples=await monitorSamples()
      if (await things.getAttribute("open")===null) await things.locator(":scope > summary").press("Enter")
      await act(page.locator("#at-rest-choice-ninth-perch"))
      await page.locator('#at-rest-aperture[data-selected="ninth-perch"]').waitFor()
      await canvas.scrollIntoViewIfNeeded()
      const enteringNinth=await state()
      const viewA=await monitorSamples()
      await act(page.locator("#at-rest-draft-bearing"))
      await page.locator('#at-rest-aperture[data-regard-chart="B"]').waitFor()
      const oppositeNinth=await state()
      const viewB=await monitorSamples()
      await act(page.locator("#at-rest-ninth-switch"))
      const returnedNinth=await state()
      await canvas.scrollIntoViewIfNeeded()
      const returnedA=await monitorSamples()
      assert.deepEqual(returnedNinth,enteringNinth)
      assert.notDeepEqual(oppositeNinth.view,enteringNinth.view)
      assert.deepEqual(errors,[])
      results.push({build,input,contact,entered,beforeNamed,afterContact,namedSelection,
        monitor:{defaultSamples,enteringNinth,viewA,oppositeNinth,viewB,returnedNinth,returnedA},
        rehearsal:{before,seated,shortRefusal,canceledRestored:true,firstSwirl,delivery,locks,lockMessage,returned,
          keyboard:equivalent},pageErrors:errors})
    } finally {await context.close()}
  }
} finally {
  await browser.close()
  await writeFile(process.argv[2],JSON.stringify(results,null,2)+"\n")
}
