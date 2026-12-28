import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_CLOSING_PROFILES, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const errors = []

async function enter(profile, method, viewport) {
  const hasTouch = method === "touch"
  const ctx = await browser.newContext({
    viewport,
    hasTouch, reducedMotion: "reduce"
  })
  const page = await ctx.newPage()
  await page.route("**/phoenix/live_reload/**", route => route.abort())
  await page.routeWebSocket(/\/phoenix\/live_reload\//, socket => socket.close())
  page.setDefaultTimeout(30000)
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
  await page.locator('#at-rest-aperture[data-renderer="three"]').waitFor()
  return {ctx, page, press, reveal}
}

const currentControl = page => page.evaluate(() => {
  const item = document.activeElement
  if (item === document.body) return "BODY"
  return item.id || [item.tagName, item.dataset.architecture, item.dataset.value,
    item.textContent?.trim().replace(/\s+/g, " ")].filter(Boolean).join(":").slice(0, 120)
})

const stationary = page => page.evaluate(async () => {
  await new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve)))
  const node = document.querySelector("#at-rest-hook")
  const app = window.liveSocket.owner(node).getHook(node).appliance
  return {
    standing: app.context.standing, selected: app.context.selected, receipt: app.context.native_iii.receipt,
    acquired: app.context.restep.acquired, side: app.architecture.side,
    camera: app.camera.matrixWorld.toArray(), projection: app.camera.projectionMatrix.toArray()
  }
})

const baseline = process.env.PSM_CLOSING_BASELINE === "1"
const fixtures = [
  [fixture.a, "pointer", {width:1440,height:900}],
  [fixture.b, "touch", {width:390,height:844}],
  [fixture.c || fixture.a, "keyboard", {width:900,height:900}]
]

try {
  for (const [profile, input, viewport] of fixtures) {
    const {ctx, page, press, reveal} = await enter(profile, input, viewport)
    const app = page.locator("#at-rest-architecture")
    const control = (name, value) =>
      app.locator(`[data-architecture="${name}"]${value ? `[data-value="${value}"]` : ""}`)
    const opener = control("atlas-focus", "cards")
    const framing = control("open", "framing")
    await reveal(app, framing)
    await press(framing)
    await press(control("framing-panel", "diorama"))
    await opener.waitFor()
    const before = await stationary(page)
    await opener.focus()
    const invoking = await currentControl(page)
    await page.keyboard.press("Tab")
    const expectedTab = await currentControl(page)
    await press(opener)
    const waitCard = (index, chart) => page.waitForFunction(({index, chart}) => {
      const node = document.querySelector("#at-rest-hook")
      const app = window.liveSocket.owner(node).getHook(node).appliance
      const active = app.architecture?.atlasRead()
      return active?.focus === "cards" && active.index === index && (!chart || active.chart === chart)
    }, {index, chart})
    await waitCard(9, before.side)
    const reciprocal = app.locator('[data-architecture-tools="framing"] > [data-architecture="side"]')
    const afterSide = before.side === "A" ? "B" : "A"
    await press(reciprocal)
    await waitCard(9, afterSide)
    await press(control("atlas-step", "-1"))
    await waitCard(8, afterSide)
    await press(control("atlas-return"))
    await page.locator("#at-rest-atlas-detail").waitFor({state:"hidden"})
    const after = await stationary(page)
    const focus = await currentControl(page)
    await page.keyboard.press("Tab")
    const nextTab = await currentControl(page)
    assert.deepEqual(after, before)
    console.log(JSON.stringify({build, input, width:viewport.width, invoking, focus, nextTab, expectedTab, chartRestored:before.side,
      sequence:[9,9,8], exactCameraStandingSelectionReceipt:true}))
    if (baseline) assert.notEqual(focus, invoking)
    else {
      assert.equal(focus, invoking)
      assert.equal(nextTab, expectedTab)
    }
    await ctx.close()
  }
  assert.deepEqual(errors, [])
} finally {
  await browser.close()
}
