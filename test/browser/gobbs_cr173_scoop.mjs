import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"
const route=process.env.PSM_BROWSER_MACHINE_URL
const build=process.env.THIRTIETH_EXPECT_BUILD
assert.match(route,/^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build,/^[0-9a-f]{40}$/)
const {chromium}=await import(process.env.STEERING_PLAYWRIGHT||"playwright")
const browser=await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,
  args:["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]})
const results=[]
try {
  for (const width of [1280,390]) {
    const touch=width===390
    const page=await browser.newPage({viewport:{width,height:touch?844:920},hasTouch:touch})
    page.setDefaultTimeout(90000)
    const errors=[],actions=[]
    page.on("pageerror",e=>errors.push(e.message))
    page.on("websocket",s=>s.on("framesent",({payload})=>{
      const frame=JSON.parse(payload.toString())
      if(frame[3]==="event"&&frame[4].event==="at-rest-native-iii") actions.push(frame[4].value.action)
    }))
    const $=id=>page.locator("#at-rest-"+id)
    const click=el=>touch?el.tap():el.click()
    const open=async el=>{
      if(await el.getAttribute("open")===null) await click(el.locator(":scope > summary"))
    }
    await page.goto(route)
    await page.locator(".phx-connected #at-rest-hook").waitFor({state:"attached"})
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"),build)
    await open($("things"))
    await click($("choice-ninth-perch"))
    await $("aperture").and(page.locator('[data-selected="ninth-perch"]')).waitFor()
    await open($("native-iii"))
    const read=()=>$("hook").evaluate(el=>{
      const app=window.liveSocket.owner(el).getHook(el).appliance
      const {scope,standing,restep,receiver_revision}=app.context
      return {scope,standing,restep,receiver_revision,view:app.aperture.dataset.view}
    })
    const before=await read()
    const panel=$("scoop")
    await open(panel)
    const notes=panel.locator("[data-reading]")
    assert.equal(await notes.evaluate(el=>getComputedStyle(el).position),"static")
    await notes.filter({hasText:/0.023995/}).waitFor()
    const range=panel.locator("input")
    await range.press("End")
    assert.match(await panel.locator("output").textContent(),/0.200000/)
    await panel.locator("[data-trial]").selectOption("cut")
    await range.press("Home")
    await range.press("PageUp")
    await range.evaluate(el=>{
      el.value=500
      el.dispatchEvent(new Event("input",{bubbles:true}))
    })
    const readouts=[]
    for (const side of ["A","B"]) {
      await panel.locator("[data-side]").selectOption(side)
      for (const plane of ["volume","transverse","plan","elevation"]) {
        await panel.locator("[data-plane]").selectOption(plane==="transverse"?"section":plane)
        const result=await panel.locator("output").textContent()
        assert.ok(result.startsWith(side))
        assert.match(result,/-0.049098/)
        assert.ok(await panel.locator("canvas").evaluate(el=>el.width===640&&el.clientWidth>100&&
          el.getContext("2d").getImageData(320,244,1,1).data[3]===255))
        readouts.push({plane,result})
      }
    }
    assert.match(await notes.textContent(),/2.791181 … 3.154696/)
    const matched = []
    for (const side of ["A", "B"]) {
      await panel.locator("[data-side]").selectOption(side)
      const fixedPose = []
      for (const plane of ["opening", "under"]) {
        await panel.locator("[data-plane]").selectOption(plane)
        const account = await panel.locator("output").textContent()
        assert.match(account, plane === "opening" ? /Toward the Opening/ : /FROM DOWN UNDER/)
        assert.match(account, /Mounted passage held/)
        fixedPose.push(account.slice(account.indexOf("50.0%")))
        assert.match(await notes.textContent(), /signed datum bridge/)
      }
      assert.equal(fixedPose[0], fixedPose[1])
      matched.push(fixedPose[0])
    }
    assert.notEqual(matched[0], matched[1])
    if(process.env.SCOOP_SCREEN) await panel.screenshot({path:process.env.SCOOP_SCREEN+width+".png"})
    await panel.locator("[data-scoop-return]").press("Enter")
    await panel.locator("output").getByText(/Entering trial restored/).waitFor()
    assert.equal(await panel.locator("[data-trial]").inputValue(),"seat")
    assert.equal(await panel.locator("[data-plane]").inputValue(),"volume")
    assert.equal(await panel.locator("[data-side]").inputValue(),"A")
    assert.equal(await range.inputValue(),"500")
    assert.equal(await panel.locator("summary").evaluate(el=>el.ownerDocument.activeElement===el),true)
    await click(panel.locator("summary"))
    assert.deepEqual(await read(),before)
    assert.deepEqual(actions,[])
    assert.deepEqual(errors,[])
    results.push({width,readouts,matched,nativeActions:actions,unchanged:true,returned:true})
    await page.close()
  }
  await writeFile(process.argv[2],JSON.stringify({build,results},null,2)+"\n")
} finally {await browser.close()}
