import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"
const {chromium}=await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const build="a6f4ce2b8db5e7fdc993667ec6a1f8879dcea5af"
const port=Number(process.env.EARLINE_HELD_PORT||14753)
const browser=await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,args:[
  "--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]})
const evidence=[]
try {
  for(const variant of ["signed-success","signed-refusal-then-retry"])
  for(const [width,height,input] of [[1280,920,"pointer"],[390,844,"touch"],[844,390,"keyboard"]]) {
    const page=await browser.newPage({viewport:{width,height},hasTouch:input==="touch",reducedMotion:"reduce"})
    page.setDefaultTimeout(12000)
    let targetRef, releaseReply, replyRefusal, signedClears=0
    const held=Promise.withResolvers()
    let materialEvents=0
    const errors=[]
    page.on("pageerror",err=>errors.push(err.message))
    await page.routeWebSocket("**/live/websocket*",socket=>{
      const server=socket.connectToServer()
      socket.onMessage(message=>{
        const frame=JSON.parse(String(message))
        if(frame[3]==="event"){
          if(frame[4].event==="at-rest-docenting-clear") {
            signedClears++
            if(signedClears===1) {
              targetRef=frame[1]
              if(variant==="signed-refusal-then-retry") {
                frame[4].value.scope="private-adverse-scope-control"
                server.send(JSON.stringify(frame))
                return
              }
            }
          }
          if(frame[4].event==="at-rest-native-iii"&&frame[4].value.action==="restep-sweep")materialEvents++
        }
        server.send(message)
      })
      server.onMessage(message=>{
        const frame=JSON.parse(String(message))
        if(frame[3]==="phx_reply"&&frame[1]===targetRef&&!releaseReply){
          replyRefusal=frame[4]?.response?.diff?.r?.refusal??null
          releaseReply=()=>socket.send(message)
          held.resolve()
          return
        }
        socket.send(message)
      })
    })
    assert.equal((await page.goto(`http://127.0.0.1:${port}/machine/at-rest`)).status(),200)
    await page.locator(".phx-connected #at-rest-aperture[data-renderer=three]").waitFor()
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"),build)
    const native=page.locator("#at-rest-native-iii")
    await native.locator(":scope > summary").press("Enter")
    await native.locator('[data-native-iii="touch"]').press("Enter")
    await native.and(page.locator('[data-phase="seated"]')).waitFor()
    const under=page.locator("#at-rest-understage")
    const inner=page.locator("#at-rest-docenting")
    const outer=under.locator('[data-understage="return"]')
    const state=()=>page.locator("#at-rest-hook").evaluate(el=>{
      const app=window.liveSocket.owner(el).getHook(el).appliance
      const under=app.element("understage")
      const button=under.querySelector('[data-understage="return"]')
      const pose=app.model.view
      return {open:under.open,busy:Boolean(app.docenting.busy),queued:Boolean(app.docenting.understageReturn),
        selected:app.context.selected?.id??null,view:app.aperture.dataset.view,
        pose:[...pose.center.toArray(),pose.yaw,pose.elevation,pose.range,pose.zoom],
        renderer:app.aperture.dataset.renderer,
        canvasCount:document.querySelectorAll("#at-rest-canvas").length,
        standing:app.context.standing,
        focus:document.activeElement===under.querySelector(":scope > summary")?"Understage summary":
          document.activeElement?.getAttribute("data-docent")||document.activeElement?.getAttribute("data-understage"),
        feedback:document.querySelector("#at-rest-understage-return-status")?.textContent.trim(),
        feedbackRole:document.querySelector("#at-rest-understage-return-status")?.getAttribute("role"),
        feedbackVisible:Boolean(document.querySelector("#at-rest-understage-return-status")?.getClientRects().length),
        outerText:button.textContent.trim(),outerBusy:button.getAttribute("aria-busy"),
        disclosureBusy:under.getAttribute("aria-busy"),
        statuses:[...under.querySelectorAll('[role="status"]')].filter(x=>x.getClientRects().length).map(x=>x.textContent.trim())}
    })
    const entering=await state()
    assert.equal(entering.selected,null)
    await under.locator(":scope > summary").press("Enter")
    await inner.getByRole("combobox",{name:"Storybooking locality"}).selectOption("letter-cage")
    await inner.locator('[data-docent="elect"]').press("Enter")
    await page.locator('#at-rest-aperture[data-selected="letter-cage"]').waitFor()
    await inner.locator('[data-docent="return"]').press("Enter")
    await Promise.race([held.promise,new Promise((_,reject)=>setTimeout(()=>reject(Error("signed reply absent")),5000))])
    const pending=await state()
    assert.ok(pending.busy&&pending.open)
    assert.equal(await outer.isEnabled(),true)
    const activate=async()=>{
      if(input==="pointer")await outer.click()
      if(input==="touch")await outer.tap()
      if(input==="keyboard")await outer.press("Enter")
    }
    await activate()
    const afterActivation=await state()
    assert.ok(afterActivation.open&&afterActivation.busy)
    assert.match(afterActivation.feedback,/Return pending.*signed restore/)
    assert.equal(afterActivation.feedbackRole,"status")
    assert.equal(afterActivation.feedbackVisible,true)
    const start=performance.now()
    releaseReply()
    await page.waitForFunction(()=>!window.liveSocket.owner(document.querySelector("#at-rest-hook")).getHook(
      document.querySelector("#at-rest-hook")).appliance.docenting.busy)
    await page.evaluate(()=>new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve))))
    const onePress=await state()
    const releaseToTwoFramesMs=+(performance.now()-start).toFixed(3)
    if(variant==="signed-success"){
      assert.equal(replyRefusal,null)
      assert.equal(onePress.open,false)
      assert.equal(onePress.focus,"Understage summary")
      assert.equal(signedClears,1)
    } else {
      assert.ok(replyRefusal)
      assert.equal(onePress.open,true)
      assert.equal(onePress.selected,"letter-cage")
      assert.equal(onePress.feedback,replyRefusal)
      assert.equal(onePress.feedbackVisible,true)
      assert.equal(onePress.queued,false)
      await activate()
      await page.waitForFunction(()=>!document.querySelector("#at-rest-understage").open)
      await page.evaluate(()=>new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve))))
      assert.equal(signedClears,2)
    }
    const complete=await state()
    assert.deepEqual(complete.standing,entering.standing)
    assert.deepEqual(complete.pose,entering.pose)
    assert.equal(complete.selected,entering.selected)
    assert.equal(complete.focus,"Understage summary")
    assert.equal(complete.open,false)
    assert.equal(materialEvents,0)
    assert.deepEqual(errors,[])
    evidence.push({build,variant,viewport:[width,height],input,entering,pending,afterActivation,onePress,
      replyRefusal,complete,releaseToTwoFramesMs,signedClears,materialEvents,errors})
    await page.close()
  }
} finally {await browser.close()}
await writeFile(process.argv[2],JSON.stringify(evidence,null,2)+"\n")
