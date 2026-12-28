import assert from "node:assert/strict"
import {mkdir, readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_DEFLECT_PROFILES, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const errors = []
const captures = process.env.PSM_DEFLECT_CAPTURE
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
    !process.env.PSM_DEFLECT_REPLAY || key === process.env.PSM_DEFLECT_REPLAY)) {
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
    const section = agar.locator("[data-deflectioning]")
    const view = section.getByLabel("Fixed Camera comparison")
    await reveal(section, view)
    const status = section.getByRole("status")
    const charts = section.locator("[data-deflection-chart]")
    assert.match(await status.textContent(), /whole width held/)
    const eye = await charts.allTextContents()
    assert.equal(eye.length, 2)
    assert.match(eye[0], /^A · Camera origin/)
    assert.match(eye[1], /^B · Camera origin/)
    await view.selectOption("table")
    const table = await charts.allTextContents()
    assert.notDeepEqual(table, eye)
    assert.match(await status.textContent(), /Invariant Table Camera/)
    const reverse = section.getByRole("button", {name:"Regard from the other end"})
    await press(reverse)
    assert.match(await status.textContent(), /inverse from Screen/)
    const inverse = await charts.allTextContents()
    assert.notDeepEqual(inverse, table)
    const screenMarks = text => [...text.matchAll(/Screen u,v \(([^)]+)\)/g)].map(row => row[1])
    assert.deepEqual(screenMarks(inverse[0]), screenMarks(table[0]))
    assert.deepEqual(screenMarks(inverse[1]), screenMarks(table[1]))
    await section.getByLabel("Four-pixel display split").uncheck()
    assert.deepEqual(await charts.allTextContents(), inverse)
    await page.setViewportSize({width: viewport.width + 18, height: viewport.height + 19})
    assert.deepEqual(await charts.allTextContents(), inverse)
    await press(section.getByRole("button", {name:"Pause Regarding"}))
    assert.equal(await view.isDisabled(), true)
    assert.equal(await reverse.isDisabled(), true)
    await press(section.getByRole("button", {name:"Resume Regarding"}))
    await press(reverse)
    assert.deepEqual(await charts.allTextContents(), table)
    await view.selectOption("here")
    assert.deepEqual(await charts.allTextContents(), eye)
    assert.match(await section.getByText(/YT Hip .*filed height 1.18/).first().textContent(), /PRETEND height 1.23/)
    await press(section.getByRole("button", {name:"BACK from Deflectioning"}))
    assert.equal(await section.getAttribute("open"), null)
    assert.ok(await section.locator("summary").evaluate(node => node === document.activeElement))
    assert.deepEqual(await read(), retained)
    console.log(JSON.stringify({build,input,chart,door:chosen,cameras:2,paired:true,inverse:true,
      resized:true,widthHeld:true,focus:true,turn:retained.standing.turn}))
    await ctx.close()
  }
  assert.deepEqual(errors, [])
} finally {
  await browser.close()
}
