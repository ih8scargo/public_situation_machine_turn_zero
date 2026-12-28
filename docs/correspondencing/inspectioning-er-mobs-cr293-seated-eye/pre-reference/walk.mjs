import assert from "node:assert/strict"
import {mkdir, readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_AGAR_PROFILES, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const errors = []
const captures = process.env.PSM_AGAR_CAPTURE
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
try {
  for (const [key, input, chart, first, viewport] of replays.filter(([key]) =>
    !process.env.PSM_AGAR_REPLAY || key === process.env.PSM_AGAR_REPLAY)) {
    const {ctx, page, press, reveal, read, send} = await enter(fixture[key], input, viewport)
    const native = page.locator("#at-rest-native-iii")
    const action = id => native.locator(`button[data-native-iii="${id}"]`)
    const room = index => `ROOMING/0${index}`
    const start = room(first)
    const door = page.locator(`[id="at-rest-choice-${start}"]`)
    await reveal(native, action("touch"))
    await press(action("touch"))
    await page.waitForFunction(() => window.liveSocket.owner(document.querySelector("#at-rest-hook"))
      .getHook(document.querySelector("#at-rest-hook")).appliance.context.native_iii.phase === "seated")
    const samples = Array.from({length:9}, (_, index) => {
      const angle = index * Math.PI / 5
      return [275 + 90 * Math.cos(angle), 272 + 90 * Math.sin(angle)]
    })
    assert.equal((await send("swirl", {samples})).context?.native_iii?.phase, "within")
    await reveal(page.locator("#at-rest-things"), door)
    await press(door)
    await page.locator(`#at-rest-aperture[data-selected="${start}"][data-renderer="three"]`).waitFor()
    const initial = await read()
    await press(action("regard-rooming"))
    const chartControl = page.locator("#at-rest-gallery-regard-chart")
    await chartControl.selectOption(chart)
    const agar = page.locator("#at-rest-rooming-agar")
    const opener = agar.getByRole("button", {name:"Open Groundward File"})
    const modal = page.locator("#at-rest-groundward")
    const listing = modal.locator("#at-rest-groundward-entries")
    const glass = modal.locator("#at-rest-groundward-agar-glass")
    const trace = modal.locator("#at-rest-groundward-agar-trace")
    const camera = () => page.locator("#at-rest-hook").evaluate(node => {
      const camera = window.liveSocket.owner(node).getHook(node).appliance.camera
      return [camera.matrixWorld.toArray(), camera.projectionMatrix.toArray()]
    })
    const request = (action, fields) => send(action, fields, "at-rest-groundward")
    let originalFile

    for (let step = 0; step < 8; step++) {
      const id = room((first - 1 + step) % 8 + 1)
      await page.waitForFunction(id => {
        const node = document.querySelector("#at-rest-hook")
        return window.liveSocket.owner(node).getHook(node).appliance.roomingRegard?.reading.route.toward === id
      }, id)
      await reveal(agar, opener)
      await agar.getByText(/Mounted axis, shared aperture and physical pinnings: NIL/).waitFor()
      const retained = await read()
      assert.equal(Boolean(retained.route.available.opening), id === room(1))
      const depth = page.locator("#at-rest-rooming-pocketing")
      const depthStatus = page.locator("#at-rest-rooming-depth")
      for (const [value, label] of [["1", "ONE"], ["2", "TWO"], ["1", "ONE"], ["0", "Door"]]) {
        await depth.selectOption(value)
        await depthStatus.getByText(new RegExp(`Selected ${label}`)).waitFor()
      }
      const m=await page.locator("#at-rest-hook").evaluate(node=>{
        const a=window.liveSocket.owner(node).getHook(node).appliance
        const c=a.camera,b=a.canvas.getBoundingClientRect()
        const pockets=a.roomingRegard.reading.gallery.pockets.map(p=>p.center)
        return {pockets,box:[b.width,b.height],vp:c.projectionMatrix.clone().multiply(c.matrixWorldInverse).toArray()}
      })
      console.log(JSON.stringify({input,id,...m,depth:(await depthStatus.textContent()).trim()}))
      const matrix = await camera()
      await press(opener)
      await modal.waitFor()
      await press(listing.locator('button[data-resource="folder"]').first())
      const file = listing.locator('button[data-resource="file"]').first()
      await file.waitFor()
      const fileId = await file.getAttribute("data-id")
      const revision = await file.getAttribute("data-revision")
      if (step === 0) {
        assert.match((await request("file",{id:fileId, revision,step:"stale"})).refusal,/election has changed/)
        assert.match((await request("file",{id:fileId, revision,browse:"stale"})).refusal,/originating Groundward File/)
        assert.match((await request("use-for-stringing",{})).refusal,/read-only comparison/)
        assert.match((await request("file", {id:"missing-file", revision})).refusal, /exact source revision/)
        assert.match((await request("file", {id:fileId, revision:"stale"})).refusal, /exact source revision/)
        assert.match((await request("file", {id:fileId, revision, scope:"foreign"})).refusal, /signed Agar File/)
        assert.match((await request("file", {id:fileId, revision, holding:"foreign"})).refusal, /exact signed Groundward Holding/)
      }
      await press(file)
      await trace.getByText(/File-to-angle registration NIL/).waitFor()
      assert.match(await trace.textContent(), new RegExp(`File File ${fileId}`))
      assert.match(await trace.textContent(), /Grounding.ordinary_resources\/6/)
      const sourceTrace = await trace.textContent()
      if(!step) console.log(JSON.stringify({input,fileId,revisionPresent:!!revision,trace:sourceTrace.replace(/[a-f0-9]{8,}(-[a-f0-9]+)*/gi,"…").slice(0,480)}))
      originalFile ??= sourceTrace
      assert.equal(sourceTrace, originalFile)
      await press(glass.locator(":scope > summary"))
      const preview = glass.getByRole("button", {name:"Preview next XT detent"})
      await press(preview)
      const status = glass.getByRole("status")
      await status.getByText(/Detached XT detent 1 · 22.5°/).waitFor()
      assert.deepEqual(await camera(), matrix)
      await press(glass.getByRole("button", {name:"Withhold detent"}))
      await status.getByText(/Withheld. Returned to the original detent/).waitFor()
      if (captures && step === 0) await glass.screenshot({path:`${captures}/${input}-agar.png`})
      assert.equal(await trace.textContent(),originalFile)
      await press(modal.getByRole("button", {name:"Return", exact:true}))
      await modal.waitFor({state:"hidden"})
      assert.equal(await page.evaluate(() => document.activeElement.id), "at-rest-rooming-agar-file")
      assert.deepEqual(await read(), retained)
      assert.deepEqual(await camera(), matrix)
      await press(page.locator("#at-rest-rooming-route-next"))
    }
    await press(action("back-gallery"))
    assert.deepEqual(await read(), initial)

    const ninth = page.locator("#at-rest-choice-ninth-perch")
    await reveal(page.locator("#at-rest-things"), ninth)
    await press(ninth)
    await page.locator('#at-rest-aperture[data-selected="ninth-perch"]').waitFor()
    const card = id => page.locator("#ninth-course-" + id)
    await press(card("open"))
    await card("card").selectOption("2")
    await page.waitForFunction(() => Boolean(JSON.parse(
      document.querySelector("[data-ninth-course]").dataset.reading || "null")?.standing_geometry?.agar))
    for (const id of ["standing-geometry", "closing-register", "agar"])
      await press(card(id).locator(":scope > summary"))
    await card("agar").getByText(/Mounted axis, shared aperture and physical pinnings: NIL/).waitFor()
    await press(card("agar-file"))
    await modal.waitFor()
    await press(modal.getByRole("button", {name:"Return", exact:true}))
    await modal.waitFor({state:"hidden"})
    assert.equal(await page.evaluate(() => document.activeElement.id), "ninth-course-agar-file")
    console.log(JSON.stringify({build, input, chart, start, routes:8, realFile:true, exactReturn:true,
      adverse:["stale step","stale browse","use-for-stringing","missing", "stale", "foreign", "wrong Holding"], detachedOnly:true, closingRegister:true}))
    await ctx.close()
  }
  assert.deepEqual(errors, [])
} finally {
  await browser.close()
}
