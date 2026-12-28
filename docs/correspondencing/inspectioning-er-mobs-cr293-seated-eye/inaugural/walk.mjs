import assert from "node:assert/strict"
import {mkdir, readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_WATER_PROFILES, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const errors = []
const captures = process.env.PSM_WATER_CAPTURE
if (captures) await mkdir(captures, {recursive:true})

async function enter(profile, method, viewport) {
  const hasTouch = method === "touch"
  const ctx = await browser.newContext({
    viewport,
    hasTouch, reducedMotion: "reduce"
  })
  const page = await ctx.newPage()
  await page.route("**/phoenix/live_reload/**", route => route.abort())
  await page.routeWebSocket(/\/phoenix\/live_reload\//, socket => socket.close())
  page.setDefaultTimeout(90000)
  page.on("pageerror", error => {
    errors.push(error.message)
    console.error(error.message)
  })
  const press = (el, options) => method === "keyboard" ? el.press("Enter", options) :
    method === "touch" ? el.tap(options) : el.click(options)
  const details = async (el, options) => {
    if (await el.getAttribute("open", options) === null) await press(el.locator(":scope > summary"), options)
  }
  const reveal = async (el, target) => {
    for (let attempt = 0; attempt < 5; attempt++) {
      try {
        if (await target.isVisible()) return
        await details(el, {timeout: 4000})
        await target.waitFor({state: "visible", timeout: 2000})
        return
      } catch (error) {
        if (error.name !== "TimeoutError" || attempt === 4) throw error
      }
    }
  }
  assert.equal((await page.goto(entrance)).status(), 200)
  const form = page.locator("#steward-credentials")
  await reveal(page.locator(".phx-connected #steward-profile"), form.locator("#profile_name"))
  await form.locator("#profile_name").fill(profile)
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await Promise.all([
    page.waitForResponse(response => response.url().endsWith("/machine/profile") && response.request().method() === "POST"),
    form.locator('[name="profile[action]"][value="return"]').click()
  ])
  await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
  const hook = page.locator("#at-rest-hook")
  const read = () => hook.evaluate(node => {
    const app = window.liveSocket.owner(node).getHook(node).appliance
    return {
      native: app.context.native_iii, standing: app.context.standing,
      selected: app.context.selected, survey: app.roomingRegard?.reading.survey, route: app.roomingRegard?.reading.route,
      view: {center: app.model.view.center.toArray(), yaw: app.model.view.yaw, pitch: app.model.view.pitch}
    }
  })
  const send = (action, fields = {}, event = "at-rest-native-iii") => hook.evaluate((node, {action, fields, event}) => {
    const app = window.liveSocket.owner(node).getHook(node).appliance
    const context = app.context
    return new Promise(resolve => app.hook.pushEvent(event, {
      action, source: context.selected?.source, scope: context.scope,
      geometry_revision: context.geometry_revision, receiver_revision: context.receiver_revision,
      ...(event === "at-rest-groundward" ? {office: "agar", holding: app.groundwardAgar.holding.id,
        browse: app.groundwardBrowse, step: app.groundward.step} : {}),
      ...fields
    }, resolve))
  }, {action, fields, event})
  return {ctx, page, press, reveal, read, send}
}

const replays = [
  ["a", "pointer", "A", 1, {width:1440,height:900}],
  ["b", "touch", "B", 5, {width:390,height:844}],
  ["c", "keyboard", "B", 3, {width:900,height:900}]
]
const room = index => `ROOMING/0${index}`

try {
  for (const [key, input, chart, first, viewport] of replays.filter(([key]) =>
    !process.env.PSM_WATER_REPLAY || key === process.env.PSM_WATER_REPLAY)) {
    const {ctx, page, press, reveal, read, send} = await enter(fixture[key], input, viewport)
    const native = page.locator("#at-rest-native-iii")
    const action = id => native.locator(`button[data-native-iii="${id}"]`)

    if(input==="keyboard"){
    const mountOpen = page.getByRole("button", {name: "Regard Water Table mounting section"})
    await reveal(page.locator("#at-rest-understage"), mountOpen)
    const mount = page.locator("[data-docent-water-panel]")
    await press(mountOpen)
    await mount.getByText(/Filed bore control/).waitFor()
    assert.match(await mount.textContent(), /Mounting transform to the Wall floor NIL/)
    await press(mount.getByRole("button", {name: "BACK from mounting section"}))
    await mount.waitFor({state:"hidden"})
    assert.equal(await page.evaluate(() => document.activeElement.dataset.docent), "water-table")
    }
    const chosen = room(first)
    const door = page.locator(`[id="at-rest-choice-${chosen}"]`)
    await reveal(native, action("touch"))
    const original=await read()
    assert.equal(original.native.phase,"rest")
    const hook=page.locator("#at-rest-hook"),canvas=page.locator("#at-rest-canvas")
    const touchLabel=page.locator("#at-rest-first-touch-purchase"),aperture=page.locator("#at-rest-aperture")
    let previousView,cancelled=false
    const touch=input==="touch"
    assert.match((await send("touch",{receiver_revision:["stale"]})).refusal,/signed native context has changed/)
  if (input === "keyboard") {
    await action("touch").press("Enter")
  } else {
    const things = page.locator("#at-rest-things")
    if (await things.getAttribute("open") === null) await things.locator(":scope > summary").press("Enter")
    await page.locator("#at-rest-choice-seated-human").press("Enter")
    await page.locator('#at-rest-aperture[data-selected="seated-human"]').waitFor()
    await page.locator("#at-rest-center").press("Enter")
    await page.locator("#at-rest-isolate").press("Enter")
    await page.locator('#at-rest-isolate[aria-pressed="true"]').waitFor()
    await canvas.evaluate(node => node.scrollIntoView({block: "center"}))
    previousView = await aperture.getAttribute("data-view")
    const target = await hook.evaluate(node => {
      const app = window.liveSocket.owner(node).getHook(node).appliance
      const rect = app.canvas.getBoundingClientRect()
      for (let row = 2; row < 58; row++) {
        for (let column = 2; column < 58; column++) {
          const x = Math.round(rect.left + rect.width * column / 60)
          const y = Math.round(rect.top + rect.height * row / 60)
          if (document.elementFromPoint(x, y) === app.canvas &&
              app.firstTouchPurchase({clientX: x, clientY: y})?.monitor) return {x, y}
        }
      }
    })
    assert.ok(target, "The native seated landmark is visible at the entered canvas")
    if (touch) {
      const cdp = await ctx.newCDPSession(page)
      await cdp.send("Input.dispatchTouchEvent", {type: "touchStart", touchPoints: [target]})
      await cdp.send("Input.dispatchTouchEvent", {type: "touchCancel", touchPoints: []})
      assert.equal(await touchLabel.textContent(), "")
      cancelled = true
      await page.waitForTimeout(500)
      await canvas.evaluate(node=>node.scrollIntoView({block:"center"}))
      await page.touchscreen.tap(target.x, target.y)
      await page.waitForTimeout(2500)
      if ((await read()).native.phase==="rest") {
        console.log(JSON.stringify({input, direct:"still at rest after tap", cancelled}))
        await action("touch").tap()
      }
    } else {
      await page.mouse.move(target.x, target.y)
      await page.mouse.down()
      await canvas.dispatchEvent("pointercancel", {pointerId: 1, bubbles: true})
      await page.mouse.up()
      assert.equal(await touchLabel.textContent(), "")
      cancelled = true
      await page.mouse.click(target.x, target.y)
    }
  }


    await page.waitForFunction(() => {
      const n = document.querySelector("#at-rest-hook")
      return window.liveSocket.owner(n).getHook(n).appliance.context.native_iii.phase === "seated"
    })
    await touchLabel.getByText(/No material TURN/).waitFor()
    const now=await read(), receipt=now.native.first_touch
    assert.equal(now.standing.turn,0)
    assert.equal(receipt.materialEffect,"none")
    assert.equal(receipt.poofingCrossLock,null)
    assert.equal(now.native.independent_pointer.first_touch_binding,null)
    const displayed=await touchLabel.textContent()
    const repeat=await send("touch",{})
    assert.ok(repeat.refusal)
    assert.deepEqual((await read()).native.first_touch,receipt)
    const screen=await hook.evaluate(n=>{
      const a=window.liveSocket.owner(n).getHook(n).appliance
      const box=a.canvas.getBoundingClientRect()
      return {css:[box.width,box.height],buffer:[a.canvas.width,a.canvas.height],dpr:window.devicePixelRatio}
    })
    console.log(JSON.stringify({build,input,displayed,cancelled,mode:receipt.mode,occasion:receipt.occasion,screen,
      presentation:receipt.presentation,eye:receipt.bodilyEye,centerward:receipt.bodilyEyeTowardMonitor,
      repeat:repeat.refusal,phase:now.native.phase,bar:now.native.bar_available,successor:Boolean(now.native.successor)}))
    if(input!=="keyboard"){
      await page.reload()
      await page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"})
      await page.waitForFunction(()=>{const n=document.querySelector("#at-rest-hook");return !!(n&&window.liveSocket?.owner(n)?.getHook(n)?.appliance?.context?.native_iii?.first_touch)})
      assert.deepEqual((await read()).native.first_touch,receipt)
      const restored=await touchLabel.textContent()
      await reveal(native,page.locator("#at-rest-first-holding-release"))
      await reveal(page.locator("#at-rest-first-holding-release"),action("relinquish-holding"))
      await press(action("relinquish-holding"))
      await page.locator("#at-rest-first-holding-receipt").waitFor()
      const after=await read()
      assert.deepEqual(after.native.first_touch,receipt)
      assert.equal(after.standing.turn,0)
      assert.ok(after.native.holding_release)
      const retry=await send("touch",{})
      assert.ok(retry.refusal)
      console.log(JSON.stringify({input,restored,release:true,turn:after.standing.turn,retry:retry.refusal}))
      await ctx.close()
      continue
    }
    const samples = Array.from({length:9}, (_, i) => {
      const angle = i * Math.PI / 5
      return [275 + 90 * Math.cos(angle), 272 + 90 * Math.sin(angle)]
    })
    assert.equal((await send("swirl", {samples})).context.native_iii.phase, "within")
    await reveal(page.locator("#at-rest-things"), door)
    await press(door)
    await page.locator(`#at-rest-aperture[data-selected="${chosen}"]`).waitFor()
    await press(action("regard-rooming"))
    await page.locator("#at-rest-gallery-regard-chart").selectOption(chart)
    const agar = page.locator("#at-rest-rooming-agar")
    const opener = agar.getByRole("button", {name:"Open Groundward File"})
    await reveal(agar, opener)
    await page.waitForFunction(() => {
      const node = document.querySelector("#at-rest-hook")
      const app = window.liveSocket.owner(node).getHook(node).appliance
      const eye = app.roomingRegard?.reading.eye
      return eye && app.camera.position.toArray().every((value, i) => Math.abs(value - eye[i]) < 1e-9)
    })
    const retained = await read()
    assert.equal(Boolean(retained.route.available.opening), first === 1)

    await press(opener)
    const modal = page.locator("#at-rest-groundward")
    const listing = modal.locator("#at-rest-groundward-entries")
    await press(listing.locator('button[data-resource="folder"]').first())
    const file = listing.locator('button[data-resource="file"]').first()
    await file.waitFor()
    const id = await file.getAttribute("data-id")
    const revision = await file.getAttribute("data-revision")
    const request = fields => send("file", fields, "at-rest-groundward")
    assert.match((await request({id, revision:"stale"})).refusal, /exact source revision/)
    assert.match((await request({id, revision, step:"stale"})).refusal, /File election has changed/)
    assert.match((await request({id, revision, step:null})).refusal, /File election has changed/)
    assert.match((await request({id, revision, scope:"foreign"})).refusal, /signed Agar File/)
    assert.match((await request({id, revision, holding:"foreign"})).refusal, /exact signed Groundward Holding/)
    await press(file)
    const detail = modal.locator("#at-rest-groundward-agar-glass")
    const fileWater = detail.locator("[data-water-agar]")
    await detail.waitFor({state:"visible"})
    await reveal(detail, fileWater.getByRole("button", {name:"Take hold"}))
    await fileWater.getByText(/Available FOR Regarding · File/).waitFor()
    assert.match(await fileWater.textContent(), /Idle HERE · no Issuing/)
    const trail=[]
    const operate = async name => {
      await press(fileWater.getByRole("button",{name,exact:true}))
      const n=await read()
      assert.deepEqual(n.native.first_touch,receipt)
      assert.deepEqual(n.native.receipt,retained.native.receipt)
      assert.equal(n.standing.turn,0)
      trail.push([name,(await status.textContent()).slice(0,130)])
    }
    const status = fileWater.locator("p[role=status]")
    await operate("SQUEEZE TOWARD HERE")
    assert.match(await status.textContent(), /refused/)
    await operate("Take hold")
    await operate("SQUEEZE TOWARD HERE")
    assert.match(await status.textContent(), /Retained Knee–Hip Purchase/)
    await operate("Release")
    assert.match(await status.textContent(), /Idle HERE/)
    await operate("Take hold")
    await operate("SQUEEZE TOWARD OVER ACROSS")
    assert.match(await status.textContent(), /Upper EYE BAR sweep/)
    await operate("Release")
    await operate("Pause / resume")
    await operate("Begin Issuing rehearsal")
    const head = fileWater.locator("[data-water-head]")
    assert.match(await head.textContent(), /NIL/)
    await operate("Pause / resume")
    await operate("Begin Issuing rehearsal")
    const alpha = await head.textContent()
    assert.match(alpha, /-5.710593137499642/)
    await fileWater.getByLabel("Detached heading (degrees)").fill("26.56505117707799")
    await operate("Begin Issuing rehearsal")
    assert.equal(await head.textContent(), alpha)
    await operate("Withhold")
    assert.match(await head.textContent(), /NIL/)
    await operate("Begin Issuing rehearsal")
    const beta = await head.textContent()
    assert.match(beta, /26.56505117707799/)
    await operate("Preview partial I")
    await operate("Check complete I")
    assert.match(await status.textContent(), /Completion held/)
    assert.equal(await head.textContent(), beta)
    await operate("BACK to idle HERE")
    assert.match(await head.textContent(), /NIL/)
    await press(modal.locator("#at-rest-groundward-return"))
    await modal.waitFor({state:"hidden"})
    assert.deepEqual(await read(), retained)
    assert.equal(await opener.evaluate(node => node === document.activeElement), true)
    console.log(JSON.stringify({build,input,chart,door:chosen, mount:true, phase:retained.native.phase,
      trail,alpha,beta,squeeze:"both + accidental refusal", issued:false, firstRetained:true, turn:retained.standing.turn}))
    await ctx.close()
  }
  assert.deepEqual(errors, [])
} finally {
  await browser.close()
}
