import assert from "node:assert/strict"
import {mkdir, readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_GLASS_PROFILES, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const errors = []
const captures = process.env.PSM_GLASS_CAPTURE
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
    !process.env.PSM_GLASS_REPLAY || key === process.env.PSM_GLASS_REPLAY)) {
    const {ctx, page, press, reveal, read, send} = await enter(fixture[key], input, viewport)
    const native = page.locator("#at-rest-native-iii")
    const action = id => native.locator(`button[data-native-iii="${id}"]`)

    const idle = await read(); await page.waitForTimeout(300); assert.deepEqual(await read(),idle)
    if (process.env.PSM_GLASS_CONFIRM === "1") {
      const ninth = page.locator("#at-rest-choice-ninth-perch")
      await reveal(page.locator("#at-rest-things"), ninth)
      await press(ninth)
      await page.locator('#at-rest-aperture[data-selected="ninth-perch"]').waitFor()
      await reveal(native, action("successor"))
      const before = await read()
      assert.ok(before.native.successor)
      await page.locator("#at-rest-successor-u").fill("0.12")
      await page.locator("#at-rest-successor-v").fill("-0.08")
      await press(action("successor"))
      await action("return").waitFor({state:"visible"})
      await press(action("return"))
      await page.waitForFunction(() => {
        const n = document.querySelector("#at-rest-hook")
        return !window.liveSocket.owner(n).getHook(n).appliance.context.native_iii.successor_pending
      })
      assert.deepEqual((await read()).native.receipt, before.native.receipt)
      await press(action("successor"))
      await action("lock").waitFor({state:"visible"})
      await press(action("lock"))
      await action("confirm").waitFor({state:"visible"})
      await press(action("confirm"))
      await page.waitForFunction(() => {
        const n = document.querySelector("#at-rest-hook")
        return Boolean(window.liveSocket.owner(n).getHook(n).appliance.context.native_iii.successor_receipt)
      })
      await page.waitForFunction(() => document.activeElement.id === "at-rest-native-status")
      const after = await read()
      assert.deepEqual(after.native.receipt, before.native.receipt)
      assert.equal(after.native.successor_receipt.source, "rooming:pretend/01/pocketing/02")
      assert.equal(after.standing.turn, before.standing.turn)
      await page.keyboard.press("Tab")
      const nextTab = await page.evaluate(() => {
        const active = document.activeElement
        const status = document.getElementById("at-rest-native-status")
        return Boolean(active && active !== document.body && active !== status &&
          (status.compareDocumentPosition(active) & Node.DOCUMENT_POSITION_FOLLOWING))
      })
      assert.ok(nextTab)
      console.log(JSON.stringify({build,input,ownSecond:true,focus:true,nextTab,firstRetained:true,turn:after.standing.turn}))
      await ctx.close()
      continue
    }

    const before = await read()
    const openPlan = page.getByRole("button", {name:"Regard EIGHT Camera bearings and Glass Return"})
    const plate = page.locator("[data-docent-glass-return-panel]")
    const camera = () => page.locator("#at-rest-hook").evaluate(n => {
      const c = window.liveSocket.owner(n).getHook(n).appliance.camera
      return [c.matrixWorld.toArray(), c.projectionMatrix.toArray()]
    })
    const initialCamera = await camera()
    await reveal(page.locator("#at-rest-understage"), openPlan)
    await press(openPlan)
    await plate.getByRole("img", {name:/Chart A signed Camera/}).waitFor()
    await plate.getByLabel("Signed chart").selectOption(chart)
    await plate.getByRole("img", {name:new RegExp(`Chart ${chart} signed Camera`)}).waitFor()
    assert.equal(await plate.locator("svg [data-square]").count(), 16)
    const bearings = []
    for (let i = 0; i < 8; i++) {
      const id = room((first - 1 + i) % 8 + 1)
      await plate.getByLabel("Camera bearing").selectOption(id)
      const text = await plate.getByText(new RegExp(`${id} · original camera bearing`)).textContent()
      const value = text.match(/camera bearing ([\d.-]+)°/)[1]
      bearings.push(value)
      assert.match(text, /clearance.*First finite solid/s)
    }
    assert.equal(new Set(bearings).size, 8)
    await press(plate.getByRole("button", {name:"Show zero-gap centerlines"}))
    await plate.getByText(/zero-gap originals/).waitFor()
    await plate.getByLabel("Incident course").selectOption("3")
    await plate.getByText(/Monitor finite receiver missed/).waitFor()
    await plate.getByLabel("Incident course").selectOption("0")
    assert.match(await plate.getByText(/Mirror \/ appointed-to-Sacral/).textContent(), /finite cut/s)
    if (captures) await plate.locator("svg").first().screenshot({path:`${captures}/${input}-camera-plate.png`})
    await press(plate.getByRole("button", {name:"Return from Camera Plate"}))
    await plate.waitFor({state:"hidden"})
    assert.equal(await page.evaluate(() => document.activeElement.dataset.docent), "glass-return-plan")
    assert.deepEqual(await read(), before)
    assert.deepEqual(await camera(), initialCamera)

    const chosen = room(first)
    const door = page.locator(`[id="at-rest-choice-${chosen}"]`)
    await reveal(native, action("touch"))
    await press(action("touch"))
    await page.waitForFunction(() => {
      const n = document.querySelector("#at-rest-hook")
      return window.liveSocket.owner(n).getHook(n).appliance.context.native_iii.phase === "seated"
    })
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
    const matrix = await camera()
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
    const pittoning = modal.locator("#at-rest-groundward-pittoning")
    const appointed = pittoning.getByText("The Groundward PITTONING File stands FROM HERE.", {exact:true})
    await pittoning.waitFor({state:"visible"})
    await reveal(pittoning, appointed)
    const act = name => press(pittoning.getByRole("button", {name, exact:true}))
    await act("Preview restomp FROM WITHIN")
    await pittoning.getByText(/Actual parent.*new Pocketing Folder/s).waitFor()
    await act("Preview Folder ALONGSIDE WITH")
    await pittoning.getByText(/projected placement separate Folder/).waitFor()
    await act("Test cyclic placement")
    await pittoning.getByText(/Cyclic placement refused/).waitFor()
    await act("Withhold placement")
    await act("Move toward Screen")
    await pittoning.getByText(/First forbidden motion/).waitFor()
    await act("Clip on")
    await act("Pinch")
    for (let i = 0; i < 3; i++) await act("Move toward Screen")
    await pittoning.getByText(/Finite Screen guard/).waitFor()
    await act("Release")
    await act("Withhold pinch")
    await pittoning.getByLabel("Detached angle").selectOption("180")
    await pittoning.getByText(/180° detached appearance/).waitFor()
    await act("Restore CRISP from original")
    await pittoning.getByText(/0° detached appearance/).waitFor()
    await press(modal.getByRole("button", {name:"Return", exact:true}))
    await modal.waitFor({state:"hidden"})
    assert.equal(await page.evaluate(() => document.activeElement.id), "at-rest-rooming-agar-file")
    assert.deepEqual(await read(), retained)
    assert.deepEqual(await camera(), matrix)
    console.log(JSON.stringify({build,input,chart,from:chosen,cameras:8,squares:16,zeroGap:true,fileReturn:true,
      cyclicRefused:true,finiteScreenGuard:true,restoredCrisp:true}))
    await ctx.close()
  }
  assert.deepEqual(errors, [])
} finally {
  await browser.close()
}
