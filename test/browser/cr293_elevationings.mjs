import assert from "node:assert/strict"
import {mkdir, readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_ELEVATIONS_PROFILES, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const errors = []
const captures = process.env.PSM_ELEVATIONS_CAPTURE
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
    !process.env.PSM_ELEVATIONS_REPLAY || key === process.env.PSM_ELEVATIONS_REPLAY)) {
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
    const section = agar.locator("[data-elevationings]")
    const bearing = section.getByLabel("Surveyed bearing")
    await reveal(section, bearing)
    const status = section.locator("[data-elevations-status]")
    await section.getByText("Read-only 1.750 comparison. Ceiling election held.", {exact:true}).waitFor()
    assert.equal(await bearing.locator("option").count(), 8)
    await bearing.selectOption("ROOMING/05")
    const ray = section.locator("[data-elevations-ray]")
    assert.match(await ray.textContent(), /-144.462322208°/)
    assert.match(await ray.textContent(), /A ONE → A TWO at \(1.571428571, 1.75, -5\)/)
    assert.match(await ray.textContent(), /B THREE → B FOUR/)
    const count = section.getByText(/HERE FOUR/)
    assert.equal(await count.count(), 1)
    const invalid = await send(null, {chart:"A", mode:"adjoining", degrees:46, rooming:chosen}, "at-rest-elevationings")
    assert.match(invalid.refusal, /bounded PRETEND/)
    const foreign = await send(null, {chart:"A", mode:"adjoining", degrees:0, rooming:chosen, scope:"foreign"}, "at-rest-elevationings")
    assert.match(foreign.refusal, /signed ROOMING/)
    const hinge = section.getByRole("slider")
    const chartSelect = section.getByLabel("Signed chart")
    const mode = section.getByLabel("Joint arrangement")
    const selectText = copy => section.getByText(copy).first()
    await hinge.press("End")
    await selectText(/A adjoining · -45°/).waitFor()
    await mode.selectOption("within")
    await selectText(/A outer −Z · -45°/).waitFor()
    await selectText(/B inner −Z · -45°/).waitFor()
    await hinge.press("Home")
    await selectText(/A outer −Z · 45°/).waitFor()
    await chartSelect.selectOption("B")
    await section.getByText(/ROOMING\/05.*Chart B/).waitFor()
    await section.locator('select:has(option[value="longitudinal"])').selectOption("longitudinal")
    const screenRay = await ray.textContent()
    await page.setViewportSize({width: viewport.width + 18, height: viewport.height + 19})
    assert.equal(await ray.textContent(), screenRay)
    await press(section.getByRole("button", {name:"Withhold bending"}))
    await section.getByText("Withheld at the flat 1.750 reference.", {exact:true}).waitFor()
    await selectText(/A outer −Z · 0°/).waitFor()
    const before = await read()
    await press(section.getByRole("button", {name:"BACK from 1.750 Elevationings"}))
    assert.equal(await section.getAttribute("open"), null)
    assert.ok(await section.locator(":scope > summary").evaluate(node => node === document.activeElement))
    assert.deepEqual(await read(), before)
    assert.equal(before.standing.turn, 0)
    console.log(JSON.stringify({build,input,chart,from:chosen,bearings:8,hinges:2,returned:true,focus:true,turn:before.standing.turn}))
    await ctx.close()
  }
  assert.deepEqual(errors, [])
} finally {
  await browser.close()
}
