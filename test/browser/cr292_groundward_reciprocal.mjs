import assert from "node:assert/strict"
import {mkdir, readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_GROUNDWARD_PROFILES, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const errors = []
const captures = process.env.PSM_GROUNDWARD_CAPTURE
if (captures) await mkdir(captures, {recursive:true})

async function enter(profile, method, viewport, cardRoute = true) {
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
  if (cardRoute) {
    const ninth = page.locator("#at-rest-choice-ninth-perch")
    await reveal(page.locator("#at-rest-things"), ninth)
    await press(ninth)
    await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
  }
  const snapshot = () => page.locator("#at-rest-hook").evaluate(node => {
    const app = window.liveSocket.owner(node).getHook(node).appliance
    return {standing: app.context.standing, restep: app.context.restep, native: app.context.native_iii,
      selected: app.context.selected, view: app.aperture.dataset.view, survey: app.roomingRegard?.reading.survey,
      center: app.model.view.center.toArray(), yaw: app.model.view.yaw, pitch: app.model.view.pitch,
      markers: ["door-one-current-regard", "door-one-held-cross"].map(name => Boolean(app.scene?.getObjectByName(name)))}
  })
  return {ctx, page, snapshot, press, reveal}
}

const near = (actual, expected) => assert.ok(Math.abs(actual - expected) < 1e-8, `${actual} versus ${expected}`)
const disclosures = name => `#ninth-course-${name} > summary`
const focusOnly = process.env.PSM_GROUNDWARD_FOCUS_ONLY === "1"
const fixtures = [
  ["wide", fixture.a, "pointer", "A", {width:1440,height:900}],
  ["phone", fixture.b, "touch", "B", {width:390,height:844}],
  ["square", fixture.a, "keyboard", "B", {width:900,height:900}]
]

try {
  for (const [name, profile, input, chart, viewport] of fixtures) {
    const {ctx, page, press, snapshot} = await enter(profile, input, viewport)
    const card = id => page.locator("#ninth-course-" + id)
    const before = await snapshot()
    const opener = card("open")
    const select = card("card")
    const open = async () => {
      if (input === "keyboard") await opener.focus()
      else await page.locator("#at-rest-choice-ninth-perch").focus()
      await press(opener)
    }
    const ready = async (ordinal, chart) => {
      await page.waitForFunction(({ordinal, chart}) => {
        const reading = JSON.parse(document.querySelector("[data-ninth-course]").dataset.reading || "null")
        return reading?.ordinal === ordinal && (!chart || reading.chart === chart) && Boolean(reading.standing_geometry)
      }, {ordinal, chart})
      return JSON.parse(await page.locator("[data-ninth-course]").getAttribute("data-reading"))
    }
    const restored = async () => {
      await card("sign").waitFor({state:"hidden"})
      await page.evaluate(() => new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve))))
      const focus = await page.evaluate(() => document.activeElement.id || document.activeElement.tagName)
      assert.equal(focus, "ninth-course-open")
      assert.equal(await opener.getAttribute("aria-expanded"), "false")
      assert.deepEqual(await snapshot(), before)
    }

    await open()
    await select.selectOption("2")
    await ready(2)
    await press(card("return"))
    await restored()
    if (focusOnly) {
      await ctx.close()
      continue
    }

    await open()
    const options = await select.locator("option").count()
    assert.equal(options, 10)
    await select.selectOption("2")
    const initial = await ready(2)
    if (initial.chart !== chart) await press(card("reciprocal"))
    await ready(2, chart)
    await press(page.locator(disclosures("standing-geometry")))
    await press(page.locator(disclosures("groundward-geometry")))
    await press(page.locator(disclosures("historical-body")))
    for (const ordinal of [2, 5, 9]) {
      await select.selectOption(String(ordinal))
      const {standing_geometry: geometry} = await ready(ordinal, chart)
      const read = geometry.groundward_reciprocal
      assert.equal(read.groundward.length, 12)
      assert.equal(read.groundward.transverse.h_overhang, 1.5)
      assert.equal(read.groundward.common_i.fitted_axis, null)
      assert.equal(read.cap.columns.length, 4)
      assert.equal(read.cap.independent_b, null)
      for (const row of read.cap.columns) {
        assert.equal(row.extent, 1.75)
        assert.equal(row.appointed_role, null)
        assert.equal(row.owner_local_mate, null)
      }
      assert.equal(Object.keys(read.historical_body.landmarks).length, 29)
      assert.equal(read.historical_body.point_association, null)
      assert.notDeepEqual(read.historical_body.landmarks.Lwrist.signed, read.historical_body.landmarks.Lwrist.signed_yaw)
      assert.equal(geometry.tenth.fitted_corners, null)
      assert.equal(await card("geometry-landmarks").locator("li").count(), 29)
      await card("geometry-groundward").getByText(/CAP ordered top/).waitFor()
    }
    if (captures) await page.screenshot({path:`${captures}/${name}-groundward.png`})
    await press(card("center"))
    if (input === "keyboard") await page.keyboard.press("Escape")
    else await press(card("return"))
    await restored()
    console.log(JSON.stringify({build, input, chart, options, landmarks:29, cap:4, focus:"ninth-course-open", exactReturn:true}))
    await ctx.close()
  }

  if (!focusOnly) {
    for (const [name, , input, chart, viewport] of fixtures) {
      const {ctx, page, press, reveal, snapshot} = await enter(fixture.gallery[name], input, viewport, false)
      const controls = page.locator("#at-rest-native-iii")
      const action = id => controls.locator(`button[data-native-iii="${id}"]`)
      const output = page.locator("#at-rest-rooming-registration")
      await reveal(controls, action("touch"))
      await press(action("touch"))
      await page.waitForFunction(() => {
        const node = document.querySelector("#at-rest-hook")
        return window.liveSocket.owner(node).getHook(node).appliance.context.native_iii.phase === "seated"
      })
      const swirl = await page.locator("#at-rest-hook").evaluate(node => {
        const hook = window.liveSocket.owner(node).getHook(node)
        const {context} = hook.appliance
        const samples = Array.from({length:9}, (_, index) => {
          const angle = index * Math.PI / 5
          return [275 + 90 * Math.cos(angle), 272 + 90 * Math.sin(angle)]
        })
        return new Promise(resolve => hook.pushEvent("at-rest-native-iii", {
          action:"swirl", source:context.selected?.source, scope:context.scope,
          geometry_revision:context.geometry_revision, receiver_revision:context.receiver_revision, samples
        }, resolve))
      })
      assert.equal(swirl.context?.native_iii?.phase, "within", swirl.refusal)

      for (const door of ["ROOMING/01", "ROOMING/05"]) {
        const selection = page.locator(`[id="at-rest-choice-${door}"]`)
        await reveal(page.locator("#at-rest-things"), selection)
        await press(selection)
        await page.locator(`#at-rest-aperture[data-selected="${door}"][data-renderer="three"]`).waitFor()
        const before = await snapshot()
        await press(action("regard-rooming"))
        await output.waitFor({state:"visible"})
        await page.locator("#at-rest-gallery-regard-chart").selectOption(chart)
        await output.getByText(/Door center residual 2\.795849474/).waitFor()
        const survey = (await snapshot()).survey
        const pair = survey.reciprocal
        assert.equal(survey.door, door)
        assert.equal(Boolean(survey.opening), door === "ROOMING/01")
        assert.equal(pair.reciprocal_first, null)
        assert.equal(pair.reciprocal_next, null)
        near(pair.adjustments.shell_residual, 0)
        near(pair.adjustments.local_adjustment, 15.172915345525)
        near(pair.charts[chart].reversed_five_from_h.jamb_margin, -.827457627119)
        near(pair.charts[chart].reversed_five_from_turned_h.jamb_margin, -.259684122516)
        near(pair.charts[chart].turned_five_camera_aim.uv[0], 1.309147765)
        assert.equal(pair.charts[chart].turned_five_camera_aim.inside, false)
        await press(action("rooming-camera"))
        await press(action("back-gallery"))
        await output.waitFor({state:"hidden"})
        const after = await snapshot()
        assert.deepEqual(after.center, before.center)
        assert.deepEqual(after.standing, before.standing)
        assert.equal(after.native.prospect, null)
      }
      console.log(JSON.stringify({build, input, chart, reciprocalRoomings:["ROOMING/01","ROOMING/05"], exactReturn:true}))
      await ctx.close()
    }
  }
  assert.deepEqual(errors, [])
} finally {
  await browser.close()
}
