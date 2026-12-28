import assert from "node:assert/strict"
import {mkdir, readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_REGISTER_PROFILES, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const errors = []
const captures = process.env.PSM_REGISTER_CAPTURE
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
  await form.locator('[name="profile[action]"][value="return"]').click({noWaitAfter:true})
  await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
  const ninth = page.locator("#at-rest-choice-ninth-perch")
  await reveal(page.locator("#at-rest-things"), ninth)
  await press(ninth)
  await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
  const snapshot = () => page.locator("#at-rest-hook").evaluate(node => {
    const app = window.liveSocket.owner(node).getHook(node).appliance
    return {standing: app.context.standing, restep: app.context.restep, native: app.context.native_iii,
      selected: app.context.selected, view: app.aperture.dataset.view,
      markers: ["door-one-current-regard", "door-one-held-cross"].map(name => Boolean(app.scene?.getObjectByName(name)))}
  })
  return {ctx, page, snapshot, press, reveal}
}

try {
  for (const [name, profile, input, chart, viewport] of [
    ["wide", fixture.a, "pointer", "A", {width:1440,height:900}],
    ["phone", fixture.b, "touch", "B", {width:390,height:844}],
    ["square", fixture.a, "keyboard", "A", {width:900,height:900}]
  ]) {
    const {ctx,page,press,snapshot} = await enter(profile,input,viewport)
    const before = await snapshot()
    const card = name => page.locator("#ninth-course-" + name)
    await press(card("open"))

    const read = async (ordinal, chart = null) => {
      await page.waitForFunction(({ordinal,chart}) => {
        const node = document.querySelector("[data-ninth-course]")
        const reading = JSON.parse(node?.dataset.reading || "null")
        return reading?.ordinal === ordinal && (!chart || reading.chart === chart) &&
          Boolean(reading.standing_geometry)
      },{ordinal,chart})
      return JSON.parse(await page.locator("[data-ninth-course]").getAttribute("data-reading"))
    }

    await card("card").selectOption("2")
    const initial = await read(2)
    if (initial.chart !== chart) await press(card("reciprocal"))
    await read(2,chart)
    await press(card("standing-geometry").locator(":scope > summary"))
    for (const ordinal of [2,5,9]) {
      await card("card").selectOption(String(ordinal))
      const starting = await read(ordinal,chart)
      const geometry = starting.standing_geometry
      assert.equal(geometry.body.points.length,9)
      assert.equal(geometry.body.inventory.historical_twenty_nine_association,null)
      assert.equal(geometry.tenth.fitted_corners,null)
      assert.ok(geometry.tenth.filed.through.length > 1)
      assert.equal(geometry.five.bore,.32)
      assert.equal(geometry.two.mounted,null)
      assert.equal(geometry.two.faces.find(face=>face.name==="Far Glass").aimed.on_segment,true)
      assert.equal(geometry.two.faces.find(face=>face.name==="Far Glass").horizontal.inside,false)
      await card("geometry-route").getByText(/Fitted TENTH corners unset/).waitFor()
      await press(card("reciprocal"))
      const inverse = await read(ordinal, chart === "A" ? "B" : "A")
      assert.deepEqual(inverse.standing_geometry.body.points.map(row=>row.native),geometry.body.points.map(row=>row.native))
      assert.ok(inverse.standing_geometry.body.points.every(row=>row.inverse_residual<1e-12))
      await press(card("reciprocal"))
      await read(ordinal,chart)
    }
    if (captures) {
      await card("standing-geometry").locator(":scope > summary").evaluate(node=>node.scrollIntoView({block:"start"}))
      await page.screenshot({path:`${captures}/${name}-standing-geometry.png`})
    }
    const hook = page.locator("#at-rest-hook")
    const trigger = await hook.evaluate(node => {
      const app = window.liveSocket.owner(node).getHook(node).appliance
      const main = node.closest("main") ?? document.querySelector("main")
      const scope = JSON.parse(main.dataset.encompassingContext)
      const reading = JSON.parse(document.querySelector("[data-ninth-course]").dataset.reading)
      const socket = window.liveSocket.owner(node).getHook(node)
      const packet = {...scope, ordinal:reading.ordinal, chart:reading.chart,
        mode:"thing", source:reading.card, elected:true}
      return Promise.all([
        new Promise(resolve=>socket.pushEvent("at-rest-encompassing-read",{...packet,owner_scope:"foreign"},resolve)),
        new Promise(resolve=>socket.pushEvent("at-rest-encompassing-read",{...packet,geometry_revision:"stale"},resolve))
      ])
    })
    assert.deepEqual(trigger.map(reply=>reply.refusal),["foreign_owner","stale_geometry_revision"])
    assert.ok(trigger.every(reply=>reply.reading===undefined))
    await press(card("return"))
    await page.waitForFunction(view=>document.querySelector("#at-rest-aperture").dataset.view===view,before.view)
    const after = await snapshot()
    assert.deepEqual(after.standing,before.standing)
    assert.deepEqual(after.restep?.acquired,before.restep?.acquired)
    console.log(JSON.stringify({build, input, chart, width:viewport.width, cards:[2,5,9], signedBodyPoints:9,
      firstMissing:"fitted TENTH corners", exactReturn:true, staleAndForeignRefused:true}))
    await ctx.close()
  }
  if (fixture.successor) {
    const {ctx,page,press,snapshot,reveal} = await enter(fixture.successor,"pointer",{width:1280,height:920})
    const before = await snapshot()
    assert.ok(before.native.successor, "Fresh authored first receipt must expose a successor")
    const panel = page.locator("#at-rest-native-iii")
    const action = name => panel.locator(`[data-native-iii="${name}"]:visible:enabled`)
    await reveal(panel,action("successor"))
    await page.locator("#at-rest-successor-u").fill("0.12")
    await page.locator("#at-rest-successor-v").fill("-0.08")
    await press(action("successor"))
    await press(action("lock"))
    await press(action("confirm"))
    await page.waitForFunction(() => {
      const node = document.querySelector("#at-rest-hook")
      return window.liveSocket?.owner(node)?.getHook(node)?.appliance?.context.native_iii?.successor_receipt
    })
    const after = await snapshot()
    assert.equal(after.native.receipt.pocket,"rooming:pretend/01/pocketing/01")
    assert.deepEqual(after.native.receipt,before.native.receipt)
    assert.equal(after.native.successor_receipt.source,"rooming:pretend/01/pocketing/02")
    assert.deepEqual(after.native.successor_receipt.address,[0.12,-0.08])
    assert.equal(after.standing.turn,before.standing.turn)
    assert.deepEqual(after.restep?.acquired,before.restep?.acquired)
    console.log(JSON.stringify({build,ordinaryOwnSuccessor:true,firstReceiptRetained:true,turn:after.standing.turn}))
    await ctx.close()
  }
  assert.deepEqual(errors,[])
} finally {
  await browser.close()
}
