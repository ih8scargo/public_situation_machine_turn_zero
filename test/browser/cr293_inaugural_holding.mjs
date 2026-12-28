import assert from "node:assert/strict"
import {mkdir, readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_HOLDING_PROFILES, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const errors = []
const captures = process.env.PSM_HOLDING_CAPTURE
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
  for (const [key, input, chart, , viewport] of replays.filter(([key]) =>
    !process.env.PSM_HOLDING_REPLAY || key === process.env.PSM_HOLDING_REPLAY)) {
    const {ctx, page, press, reveal, read, send} = await enter(fixture[key], input, viewport)
    const native = page.locator("#at-rest-native-iii")
    const action = id => native.locator(`button[data-native-iii="${id}"]`)

    const holding = page.locator("#at-rest-inaugural-holding")
    const ready = holding.locator("[data-inaugural-ready]")
    await reveal(native, action("touch"))
    assert.match(await ready.textContent(), /AT REST · TURN ZERO/)
    const purchase = holding.locator("[data-inaugural-purchase]")
    const hold = purchase.getByRole("button", {name:"Take hold of Globular COB"})
    await reveal(purchase, hold)
    assert.equal(await hold.isDisabled(), true)
    await press(action("touch"))
    await holding.getByText(/Seat registration · FIRST TOUCH/).waitFor()
    await holding.getByText(/Regarding Bar reference · same FIRST TOUCH/).waitFor()
    const entered = await read()
    const original = entered.native.first_touch
    assert.equal(entered.standing.turn, 0)
    assert.equal(original.inauguralRegistrations.occasion, original.occasion)
    assert.equal(original.inauguralRegistrations.pair.length, 2)
    assert.equal(original.inauguralRegistrations.screen.presentedPoint, null)
    assert.equal(original.inauguralRegistrations.pair[1].authoredOccurrence, null)
    assert.ok(await page.locator("#at-rest-first-touch-purchase").evaluate(node => node === document.activeElement))
    const again = await send("touch")
    assert.match(again.refusal, /requires AT REST/)
    const wrong = await send(null, {operation:"hold", occasion:original.occasion, scope:"foreign"}, "at-rest-inaugural-holding")
    assert.match(wrong.refusal, /signed occasion/)
    const squeeze = purchase.getByRole("button", {name:"SQUEEZE TOWARD HERE"})
    assert.equal(await squeeze.isDisabled(), true)
    const attempted = await send(null, {operation:"squeeze-here", occasion:original.occasion}, "at-rest-inaugural-holding")
    assert.match(attempted.refusal, /Take hold/)
    await press(hold)
    await purchase.getByText("Globular COB held in PRETEND.", {exact:true}).waitFor()
    await press(purchase.getByRole("button", {name:"Regard the prepared Purchase"}))
    await purchase.getByText("Prepared Purchase selected for Regarding.", {exact:true}).waitFor()
    await press(squeeze)
    await purchase.getByText(/Independent SQUEEZE TOWARD HERE selected/).waitFor()
    await press(purchase.getByRole("button", {name:"SQUEEZE OVER ACROSS"}))
    await purchase.getByText(/Independent SQUEEZE OVER ACROSS selected/).waitFor()
    await press(purchase.getByRole("button", {name:"Release preview hold"}))
    await purchase.getByText(/Preview released/).waitFor()
    await press(hold)
    await purchase.getByText("Globular COB held in PRETEND.", {exact:true}).waitFor()
    await press(purchase.getByRole("button", {name:"Withhold preview"}))
    await purchase.getByText(/Preview withheld/).waitFor()
    await press(hold)
    await purchase.getByText("Globular COB held in PRETEND.", {exact:true}).waitFor()
    await press(purchase.getByRole("button", {name:"BACK from Purchase"}))
    await page.locator("[data-inaugural-purchase]:not([open]) > summary:focus").waitFor()
    assert.equal(await purchase.getAttribute("open"), null)
    assert.ok(await purchase.locator(":scope > summary").evaluate(node => node === document.activeElement))
    const held = await read()
    assert.deepEqual(held.native.first_touch, original)
    assert.equal(held.standing.turn, 0)
    assert.equal(held.native.inaugural_holding.hand.phase, "withheld")
    assert.equal(held.native.inaugural_holding.installed_purchase, null)
    assert.equal(held.native.inaugural_holding.authored_issuing, null)
    await reveal(page.locator("#at-rest-first-holding-release"), action("relinquish-holding"))
    await press(action("relinquish-holding"))
    await page.locator("#at-rest-first-holding-receipt").waitFor({state:"visible"})
    const released = await read()
    assert.deepEqual(released.native.first_touch, original)
    assert.equal(released.standing.turn, 0)
    assert.equal(released.native.inaugural_holding.continuing, false)
    console.log(JSON.stringify({build,input,chart,mode:original.mode, paired:true, retained:true, released:true, returned:true, turn:released.standing.turn}))
    await ctx.close()
  }
  assert.deepEqual(errors, [])
} finally {
  await browser.close()
}
