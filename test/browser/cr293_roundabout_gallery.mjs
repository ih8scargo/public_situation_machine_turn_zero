import assert from "node:assert/strict"
import {mkdir, readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_ROUNDABOUT_PROFILES, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const errors = []
const captures = process.env.PSM_ROUNDABOUT_CAPTURE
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
    !process.env.PSM_ROUNDABOUT_REPLAY || key === process.env.PSM_ROUNDABOUT_REPLAY)) {
    const {ctx, page, press, reveal, read, send} = await enter(fixture[key], input, viewport)
    const native = page.locator("#at-rest-native-iii")
    const action = id => native.locator(`button[data-native-iii="${id}"]`)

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
    const section = agar.locator("[data-gallery-course]")
    const start = section.getByRole("button", {name:"Begin course at TWO"})
    const status = section.locator("[data-gallery-course-status]")
    await reveal(section, start)
    await section.getByText(/Idle in this ROOMING/).waitFor()
    await press(start)
    await section.getByText("ROOMING/02 · stop 1 of 9.", {exact:true}).waitFor()
    const camera = async () => page.locator("#at-rest-hook").evaluate(node => {
      const app = window.liveSocket.owner(node).getHook(node).appliance
      const {camera, model} = app
      return {camera:camera.matrixWorld.toArray(), target:model.view.center.toArray()}
    })
    const settle = () => page.waitForFunction(() => {
      const node = document.querySelector("#at-rest-hook")
      const app = window.liveSocket.owner(node).getHook(node).appliance
      const eye = app.roomingRegard?.reading.eye
      return eye && app.camera.position.toArray().every((v, i) => Math.abs(v - eye[i]) < 1e-8)
    })
    await settle()
    const original = await camera()
    const startAtTwo = await read()
    const next = section.getByRole("button", {name:"Next surveyed ROOMING"})
    const order = ["/03", "/04", "/05", "/06", "/07", "/08", "/01", "/02"]
    const panel = section.locator("[data-roundabout-gallery]")
    const through = panel.getByRole("button", {name:"PRETEND THROUGH"})
    await reveal(panel, through)
    await panel.getByText(/opposite ROOMING\/06 · 135° flanks ROOMING\/05 \/ ROOMING\/07/).waitFor()
    assert.equal(await through.isDisabled(), true)
    await panel.getByLabel("Sightline target").selectOption("1")
    await panel.getByRole("status").getByText(/Occluded at all samples/).waitFor()
    const projected = () => page.locator("#at-rest-hook").evaluate(node =>
      window.liveSocket.owner(node).getHook(node).appliance.roomingRegard.roundaboutDrawing.children.length)
    await press(through)
    await panel.getByRole("status").getByText(/PRETEND THROUGH · projected sights/).waitFor()
    assert.equal(await projected(), 10)
    await page.setViewportSize({width:viewport.width - 12, height:viewport.height - 9})
    assert.equal(await projected(), 10)
    await press(panel.getByRole("button", {name:"Restore material sightline"}))
    assert.equal(await projected(), 0)
    assert.equal(await through.evaluate(node => node === document.activeElement), true)
    await panel.getByLabel("Comparison Camera").selectOption("table")
    await panel.getByRole("status").getByText(/Exposed at all samples/).waitFor()
    await panel.getByLabel("Comparison Camera").selectOption("seated")
    for (let index = 0; index < order.length; index++) {
      await press(next)
      const expected = index === order.length - 1
        ? "Returned to original TWO."
        : `ROOMING${order[index]} · stop ${index + 2} of 9.`
      await section.getByText(expected, {exact:true}).first().waitFor()
      if (order[index] === "/03") {
        await panel.getByRole("status").getByText(/Partially occluded across the samples/).waitFor()
      }
      if (order[index] === "/05") {
        await panel.getByText(/cb:yt-pipe\/station\/24/).waitFor()
        await panel.getByLabel("Prepared Station").selectOption("26")
        await panel.getByText(/Station 26 .* sample 42.*trial UP 0.05/).waitFor()
      }
    }
    await settle()
    await page.waitForFunction(expected => {
      const node = document.querySelector("#at-rest-hook")
      const app = window.liveSocket.owner(node).getHook(node).appliance
      return app.camera.matrixWorld.toArray().every((value, i) => Math.abs(value - expected[i]) < 1e-8)
    }, original.camera, {timeout:10000})
    assert.deepEqual((await camera()).target, original.target)
    await panel.getByText(/1.23 through the SIXTH. 1.32 through the SEVENTH/).waitFor()
    await panel.getByText(/parallel to the transported Collar face. Signed gap -0.490233987.*1.152552086 short/).waitFor()
    await panel.getByLabel("Civic Letter").selectOption("inscription-letter-13")
    await panel.getByText(/inscription-letter-13. Existing E Detent.*No signed same-occurrence binding/).waitFor()
    await press(panel.getByRole("button", {name:"Regard opposite ROOMING"}))
    await panel.getByText(/ROOMING\/06 · Excursioning and Closure/).waitFor()
    await press(section.getByRole("button", {name:"Withhold at original TWO"}))
    await section.getByText(/Withheld at original TWO/).waitFor()
    await press(section.getByRole("button", {name:"BACK to original TWO"}))
    await page.locator("[data-gallery-course]:not([open]) > summary:focus").waitFor()
    const ending = await read()
    assert.deepEqual(ending.native.first_touch, retained.native.first_touch)
    assert.deepEqual(ending.view, startAtTwo.view)
    assert.equal(ending.standing.turn, 0)
    console.log(JSON.stringify({build,input,chart,rooms:8,pretendRestored:true,fold:true,station:true,detentHeld:true,holdingRetained:true,cameraReturned:true,turn:0}))
    await ctx.close()
  }
  assert.deepEqual(errors, [])
} finally {
  await browser.close()
}
