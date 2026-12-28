import assert from "node:assert/strict"
import {mkdir, readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_FOLD_PROFILES, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const errors = []
const captures = process.env.PSM_FOLD_CAPTURE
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
    !process.env.PSM_FOLD_REPLAY || key === process.env.PSM_FOLD_REPLAY)) {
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
    const frames = []
    async function sample(stage) {
      await page.waitForTimeout(450)
      frames.push(await page.locator("#at-rest-hook").evaluate((n,stage) => {
        const app = window.liveSocket.owner(n).getHook(n).appliance
        const c = app.camera
        const box = app.renderer.domElement.getBoundingClientRect()
        return {stage, chart:document.querySelector("#at-rest-gallery-regard-chart").value,
          eye:app.roomingRegard.reading.eye, origin:c.position.toArray(),world:c.matrixWorld.toArray(),
          projection:c.projectionMatrix.toArray(),near:c.near,far:c.far,fov:c.fov,
          aspect:c.aspect,canvas:[box.width,box.height]}
      },stage))
    }
    await sample("idle")
    assert.deepEqual(await read(),retained)
    const fold = agar.locator("[data-folded-square]")
    await reveal(fold, fold.getByRole("slider"))
    const degrees = fold.locator("[data-folded-degrees]")
    const status = fold.locator("[data-folded-status]")
    await fold.getByText(/Idle HERE/).waitFor()
    const slider = fold.getByRole("slider")
    assert.equal(await slider.isDisabled(), true)
    const before = await fold.locator("[data-folded-chart]").allTextContents()
    assert.equal(before.length, 2)
    assert.match(before[0], /^A chart · Screen CENTER/)
    assert.match(before[1], /^B chart · Screen CENTER/)
    assert.equal(await fold.getByLabel("Directed square Relationing").locator("option").count(), 16)
    assert.equal(await fold.getByLabel("Motor Card addressed").locator("option").count(), 10)
    await fold.getByLabel("Directed square Relationing").selectOption("15")
    await fold.getByLabel("Motor Card addressed").selectOption("9")
    await fold.getByText(/Adjacent Card 8 refused/).waitFor()
    const restraint = fold.getByLabel("Detached I restraint comparison")
    await restraint.fill("270")
    await fold.getByText(/I overtravel refused/).waitFor()
    await restraint.fill("135")
    await fold.getByText(/owning axis, origin and signed placement remain NIL/).waitFor()

    const stale = await send(null, {degrees:23, rooming:chosen, scope:"stale"}, "at-rest-folded-square")
    assert.match(stale.refusal, /signed ROOMING/)
    assert.match((await send(null, {degrees:361, rooming:chosen}, "at-rest-folded-square")).refusal, /bounded ROUNDABOUT/)

    await press(fold.getByRole("button", {name:"Take hold of folded Square"}))
    assert.equal(await slider.isEnabled(), true)
    if (input === "keyboard") {
      await slider.press("ArrowRight")
    } else {
      await slider.scrollIntoViewIfNeeded()
      const box = await slider.boundingBox()
      const position = {x:box.width * .72, y:box.height / 2}
      if (input === "touch") await slider.tap({position})
      else await slider.click({position})
    }
    await fold.getByText("Both signed views updated. Issuing held.", {exact:true}).waitFor()
    assert.doesNotMatch(await degrees.textContent(), /^0°/)
    const after = await fold.locator("[data-folded-chart]").allTextContents()
    assert.notEqual(after[0], before[0])
    assert.notEqual(after[1], before[1])
    before.forEach((line, index) => {
      const anchor = value => value.slice(0, value.indexOf(" · ordered corners"))
      assert.equal(anchor(after[index]), anchor(line))
    })
    await press(fold.getByRole("button", {name:"Release folded Square"}))
    assert.equal(await slider.isDisabled(), true)
    assert.match(await status.textContent(), /^Released/)
    await sample("released")
    await page.locator("#at-rest-gallery-regard-chart").selectOption(chart === "A" ? "B" : "A")
    await sample("other")
    await page.locator("#at-rest-gallery-regard-chart").selectOption(chart)
    await sample("inverse")
    assert.deepEqual(await fold.locator("[data-folded-chart]").allTextContents(), after)
    await press(fold.getByRole("button", {name:"Withhold folded Square"}))
    await fold.getByText("Withheld at the entering fold.", {exact:true}).waitFor()
    assert.deepEqual(await fold.locator("[data-folded-chart]").allTextContents(), before)
    await press(fold.getByRole("button", {name:"BACK from folded Square"}))
    assert.equal(await fold.getAttribute("open"), null)
    assert.ok(await fold.locator("summary").evaluate(node => node === document.activeElement))
    assert.deepEqual(await read(), retained)
    await sample("back")
    console.log(JSON.stringify({before,after,frames,build,input,chart,door:chosen,relations:16,cards:10,
      paired:true,withhold:true,focus:true,turn:retained.standing.turn}))
    await ctx.close()
  }
  assert.deepEqual(errors, [])
} finally {
  await browser.close()
}
