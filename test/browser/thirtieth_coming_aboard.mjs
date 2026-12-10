import assert from "node:assert/strict"
const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const build = process.env.THIRTIETH_EXPECT_BUILD
const entrance = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4351/machine"
assert.match(build, /^[a-f0-9]{40}$/)
const browser = await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,
  args:["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]})
const results = []
try {
  for (const [width,height] of [[1180,920],[390,844]]) {
    if (process.env.WITNESS_VIEWPORT && Number(process.env.WITNESS_VIEWPORT) !== width) continue
    const touch = width < 1000
    const page = await browser.newPage({viewport:{width,height},hasTouch:touch})
    page.setDefaultTimeout(7000)
    const events = []
    const errors = []
    page.on("pageerror", error => errors.push(error.message))
    page.on("websocket", socket => socket.on("framesent", ({payload}) => {
      const packet = JSON.parse(payload.toString())
      if (packet[3] === "event") events.push(packet[4].event)
    }))
    const main = page.locator("#at-rest")
    const aperture = page.locator("#at-rest-aperture")
    const canvas = page.locator("#at-rest-canvas")
    const rehearsal = page.locator("#at-rest-coming-aboard")
    const status = page.locator("#at-rest-rehearsal-status")
    const section = page.locator("#at-rest-current[data-source=prepared-pinning]")
    const act = el => el.press("Enter")
    const access = () => page.locator(".phx-connected #at-rest-aperture[data-context-generation]").waitFor()
    const phase = phase => page.locator(`#at-rest-coming-aboard[data-phase="${phase}"]`).waitFor()
    const button = id => rehearsal.locator(`[data-rehearsal="${id}"]`)
    const circuit = async (extent,cancel) => {
      const rect = await canvas.boundingBox()
      const at = index => {
        const angle = extent * index / 24
        return {x:rect.x + rect.width * (0.5 + 0.20 * Math.cos(angle)),
          y:rect.y + rect.height * (0.5 + 0.20 * Math.sin(angle))}
      }
      if (touch) {
        const cdp = await page.context().newCDPSession(page)
        await cdp.send("Input.dispatchTouchEvent",{type:"touchStart",touchPoints:[at(0)]})
        for (let i = 1; i <= 24; i++)
          await cdp.send("Input.dispatchTouchEvent",{type:"touchMove",touchPoints:[at(i)]})
        await cdp.send("Input.dispatchTouchEvent",{type:cancel ? "touchCancel" : "touchEnd",touchPoints:[]})
        await cdp.detach()
      } else {
        const start = at(0)
        await page.mouse.move(start.x,start.y)
        await page.mouse.down()
        for (let i = 1; i <= 24; i++) {
          const point = at(i)
          await page.mouse.move(point.x,point.y)
        }
        if (cancel) await canvas.evaluate(el => {
          const app = window.liveSocket.owner(el).getHook(document.querySelector("#at-rest-hook")).appliance
          el.dispatchEvent(new PointerEvent("pointercancel",{pointerId:app.rehearsalContact.id,bubbles:true}))
        })
        await page.mouse.up()
      }
    }
    await page.goto(entrance)
    await access()
    assert.equal(await main.getAttribute("data-build"),build)
    const standing = await main.getAttribute("data-standing")

    await act(page.locator("#at-rest-things > summary"))
    await act(page.locator("#at-rest-choice-prepared-pinning"))
    await aperture.and(page.locator("[data-selected=prepared-pinning]")).waitFor()
    await section.waitFor({state:"attached"})
    await act(page.locator("#at-rest-center"))
    if (await page.locator("#at-rest-isolate[aria-pressed=false]").isVisible())
      await act(page.locator("#at-rest-isolate[aria-pressed=false]"))
    await page.waitForFunction(() => {
      const hook = document.querySelector("#at-rest-hook")
      const app = window.liveSocket.owner(hook).getHook(hook).appliance
      return JSON.parse(app.aperture.dataset.view).center.every((value, index) =>
        Math.abs(value - app.model.view.center.toArray()[index]) < 1e-6)
    })
    const before = await aperture.getAttribute("data-view")
    await act(page.locator("#at-rest-out-bearing"))
    await page.waitForFunction(previous => document.querySelector("#at-rest-aperture").dataset.view !== previous,before)
    const out = await aperture.getAttribute("data-out-bearing")
    const angle = await page.locator("#at-rest-hook").evaluate(el => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      const n = app.things.get("prepared-pinning").registration.pinning.normal
      const {yaw,elevation} = app.model.view
      const v = [Math.cos(elevation)*Math.sin(yaw),Math.sin(elevation),Math.cos(elevation)*Math.cos(yaw)]
      return Math.acos(v.reduce((sum,value,i) => sum+value*n[i],0))*180/Math.PI
    })
    assert.equal(out,"prepared-pinning")
    assert.ok(Math.abs(angle - 45) < 1e-9)
    await canvas.press("Escape")
    await page.waitForFunction(previous => document.querySelector("#at-rest-aperture").dataset.view === previous,before)
    assert.equal(await aperture.getAttribute("data-out-bearing"),null)
    assert.equal(await aperture.getAttribute("data-selected"),"prepared-pinning")
    const target = await page.locator("#at-rest-hook").evaluate(el => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      const rect = app.canvas.getBoundingClientRect()
      for (let y = rect.height * 0.15; y < rect.height * 0.85; y += 4) {
        for (let x = rect.width * 0.15; x < rect.width * 0.85; x += 4) {
          const clientX = Math.round(rect.x+x), clientY = Math.round(rect.y+y)
          if (document.elementFromPoint(clientX,clientY) === app.canvas &&
              app.hitIds({clientX,clientY}).includes("prepared-pinning")) return {x:clientX,y:clientY}
        }
      }
      return null
    })
    assert.ok(target, "The prepared receiving face has an eligible physical hold point")
    if (touch) {
      const cdp = await page.context().newCDPSession(page)
      await cdp.send("Input.dispatchTouchEvent",{type:"touchStart",touchPoints:[target]})
      await aperture.and(page.locator("[data-out-bearing=prepared-pinning]")).waitFor()
      await cdp.send("Input.dispatchTouchEvent",{type:"touchEnd",touchPoints:[]})
      await cdp.detach()
    } else {
      await page.mouse.move(target.x,target.y)
      await page.mouse.down()
      await aperture.and(page.locator("[data-out-bearing=prepared-pinning]")).waitFor()
      await page.mouse.up()
    }
    await canvas.press("Escape")
    await page.waitForFunction(previous => document.querySelector("#at-rest-aperture").dataset.view === previous,before)
    await canvas.press("Home")

    await act(rehearsal.locator("summary"))
    await act(button("touch"))
    await phase("seated")
    const beforeCancel = events.filter(event => event === "at-rest-rehearsal").length
    await circuit(Math.PI,true)
    assert.equal(await rehearsal.getAttribute("data-phase"),"seated")
    assert.equal(events.filter(event => event === "at-rest-rehearsal").length,beforeCancel)
    await circuit(Math.PI,false)
    await page.getByText("The signed SWIRL stopped short of the native locative threshold.",{exact:true}).waitFor()
    await circuit(Math.PI * 1.7,false)
    await phase("within")
    await act(button("door").and(page.locator("[data-door='ROOMING/02']")))
    await page.getByText("This surveyed Door has no signed Pocketing in the inaugural rehearsal.",{exact:true}).waitFor()
    await act(button("door").and(page.locator("[data-door='ROOMING/01']")))
    await page.getByText(/Surveyed Door 1.*Mounted passage remains open/).waitFor()
    const offFootprint = await page.locator("#at-rest-hook").evaluate(el => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      return new Promise(resolve => app.sendPreference("at-rest-rehearsal",
        {step:app.rehearsal.step,action:"lock",address:[15,15]}, resolve))
    })
    assert.match(offFootprint.refusal,/inside the directed first Pocketing/)
    await act(button("lock"))
    await page.getByText("Rehearsal LOCK · ROOMING 1 · Pocketing 1",{exact:true}).waitFor()
    await act(button("confirm"))
    await phase("confirmed")
    assert.match(await status.textContent(),/ROOMING 1 · Pocketing 1/)
    const finished = await status.textContent()
    const repeated = await page.locator("#at-rest-hook").evaluate(el => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      return new Promise(resolve => app.sendPreference("at-rest-rehearsal",
        {step:app.rehearsal.step,action:"confirm"},resolve))
    })
    assert.match(repeated.refusal,/unused rehearsal LOCK/)
    await act(button("reset"))
    await phase("rest")
    await page.reload()
    await access()
    assert.equal(await status.textContent(),"Read-only rehearsal · AT REST")
    assert.equal(await main.getAttribute("data-standing"),standing)
    await page.locator("#at-rest-canvas").waitFor({state:"attached"})
    assert.equal(await page.evaluate(() => document.querySelectorAll("canvas").length),1)
    assert.ok(events.every(event => ["at-rest-context","at-rest-regard","at-rest-rehearsal"].includes(event)),events.join(", "))
    assert.deepEqual(errors,[])
    results.push({viewport:[width,height],signedBearing:angle,returned:true,canceled:true,foreclosed:true,
      mountedPassage:"open",wrongDoor:true,offFootprint:offFootprint.refusal,replay:repeated.refusal,
      confirmation:finished,standing:JSON.parse(standing),events})
    await page.close()
  }
} finally { await browser.close() }
console.log(JSON.stringify({build,results},null,2))
