// Inspection adaptation of test/browser/cr292_eight_roomings.mjs at ce71f06b. Fresh local synthetic profiles only.
import assert from "node:assert/strict"
import {mkdir, readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_EIGHT_ROOMINGS_PROFILES, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const errors = []
const captures = process.env.PSM_EIGHT_ROOMINGS_CAPTURE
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
  await page.waitForTimeout(2300)
  const form = page.locator("#steward-credentials")
  await reveal(page.locator(".phx-connected #steward-profile"), form.locator("#profile_name"))
  await form.locator("#profile_name").fill(profile)
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await form.locator('[name="profile[action]"][value="return"]').click({noWaitAfter:true})
  await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
  const hook = page.locator("#at-rest-hook")
  const read = () => hook.evaluate(node => {
    const app = window.liveSocket.owner(node).getHook(node).appliance
    return {
      generation: app.context.generation, focus: [document.activeElement?.tagName,document.activeElement?.id,document.activeElement?.dataset.nativeIii,document.activeElement?.textContent.trim().slice(0,48)], native: app.context.native_iii, standing: app.context.standing,
      selected: app.context.selected, survey: app.roomingRegard?.reading.survey,
      view: {center: app.model.view.center.toArray(), yaw: app.model.view.yaw, pitch: app.model.view.pitch}
    }
  })
  const send = (action, fields = {}) => hook.evaluate((node, {action, fields}) => {
    const app = window.liveSocket.owner(node).getHook(node).appliance
    const context = app.context
    return new Promise(resolve => app.hook.pushEvent("at-rest-native-iii", {
      action, source: context.selected?.source, scope: context.scope,
      geometry_revision: context.geometry_revision, receiver_revision: context.receiver_revision,
      ...fields
    }, resolve))
  }, {action, fields})
  return {ctx, page, press, reveal, read, send}
}

try {
  for (const [key, input, first, viewport] of [
    ["a", "pointer", "A", {width: 1440, height: 900}],
    ["b", "touch", "B", {width: 390, height: 844}],
    ["c", "keyboard", "B", {width: 900, height: 900}]
  ]) {
    const {ctx, page, press, reveal, read, send} = await enter(fixture[key], input, viewport)
    const controls = page.locator("#at-rest-native-iii")
    const action = name => controls.locator(`button[data-native-iii="${name}"]`)
    const waitPhase = phase => page.waitForFunction(phase => {
      const node = document.querySelector("#at-rest-hook")
      return window.liveSocket?.owner(node)?.getHook(node)?.appliance?.context.native_iii?.phase === phase
    }, phase)
    const surveyOutput = page.locator("#at-rest-rooming-registration")
    await reveal(controls, action("touch"))
    const initial = await read()
    assert.equal(initial.native.phase, "rest")
    await press(action("touch"))
    await waitPhase("seated")
    const seated = await read()
    const samples = Array.from({length: 9}, (_, index) => {
      const angle = index * Math.PI / 5
      return [275 + 90 * Math.cos(angle), 272 + 90 * Math.sin(angle)]
    })
    const swirled = await send("swirl", {samples})
    assert.equal(swirled.context?.native_iii?.phase, "within", swirled.refusal)
    const ids = Array.from({length:8}, (_, n) => `ROOMING/0${n + 1}`)
    const order = first === "A" ? ids : ids.toReversed()
    const selectDoor = async id => {
      const control = page.locator(`[id="at-rest-choice-${id}"]`)
      await reveal(page.locator("#at-rest-things"), control)
      await press(control)
      await page.locator(`#at-rest-aperture[data-selected="${id}"][data-renderer="three"]`).waitFor()
    }

    for (const id of order) {
      await selectDoor(id)
      const before = await read()
      await press(action("regard-rooming"))
      await surveyOutput.waitFor({state:"visible"})
      const survey = (await read()).survey
      assert.equal(survey.door, id)
      console.log("SURVEY",JSON.stringify([key,id,survey.survey,survey.pair,survey.native_receivers]))
      assert.equal(survey.repinning.originating_pin,null)
      assert.equal(survey.pair.support,null)
      for (const chart of [first, first === "A" ? "B" : "A"]) {
        await page.locator("#at-rest-gallery-regard-chart").selectOption(chart)
        console.log("CHART",JSON.stringify([key,id,chart,await surveyOutput.textContent(),survey.charts[chart].inverse_residual]))
        assert.ok(survey.charts[chart].inverse_residual < 1e-12)
        assert.equal(survey.repinning.prepared[chart].residual,0)
        assert.equal(survey.repinning.prepared[chart].owning_occurrence,null)
      }
      const filed = id === ids[0]
      assert.equal(Boolean(survey.opening),filed)
      assert.equal(Boolean(before.native.gallery?.prepared), filed)
      const galleryStatus = page.locator("#at-rest-gallery-plan [data-plan-readout]")
      if (await galleryStatus.isVisible()) {
        assert.match(await galleryStatus.textContent(), filed ? /Door preview · rooming:pretend\/01/ : /Door preview · none/)
      }
      const options = page.locator("#at-rest-rooming-pocketing option")
      assert.match(await options.nth(1).textContent(), filed ? /Filed/ : /Transported/)
      if (filed) await surveyOutput.getByText(/Opening ONE/).waitFor()
      else await surveyOutput.getByText(/Opening Pocketing unset/).waitFor()
      if (captures && [ids[0], ids[5]].includes(id)) {
        await surveyOutput.evaluate(node => node.scrollIntoView({block:"start"}))
        await page.screenshot({path:`${captures}/${key}-${id.replace("/","-")}.png`})
      }
      await press(action("rooming-camera"))
      await press(action("back-gallery"))
      await surveyOutput.waitFor({state:"hidden"})
      assert.deepEqual((await read()).view, before.view)
      assert.deepEqual((await read()).standing, before.standing)
      assert.deepEqual((await read()).native.first_touch, seated.native.first_touch)
      assert.equal((await read()).native.prospect, null)
      const back=await read()
      assert.deepEqual(back.native.receipt,before.native.receipt)
      assert.deepEqual(back.native.token,before.native.token)
      assert.deepEqual(back.selected,before.selected)
      console.log("BACK",JSON.stringify([key,id,before.focus,back.focus,before.generation,back.generation]))
      if (!filed) {
        const denied = await send("door")
        assert.match(denied.refusal, /no directed receiver/)
        const wrong = await send("poof-opening", {
          door:id, receiver:"rooming:pretend/01/pocketing/01", address:[0,0]
        })
        assert.match(wrong.refusal, /own registered opening Pocketing/)
      }
    }
    await selectDoor(ids[0])
    await press(action("door"))
    await waitPhase("rooming")
    const own = (await read()).native.opening_pocketing
    const request = {door:own.door, receiver:own.receiver, address:[0,0]}
    assert.match((await send("poof-opening", {...request, source:"foreign"})).refusal, /current signed Door/)
    assert.match((await send("poof-opening", {...request, geometry_revision:"stale"})).refusal, /signed native context/)
    assert.match((await send("poof-opening", {...request, receiver:"rooming:pretend/01/pocketing/02"})).refusal, /own registered opening Pocketing/)
    await press(action("pocket"))
    await page.waitForFunction(id => {
      const node = document.querySelector("#at-rest-hook")
      return window.liveSocket?.owner(node)?.getHook(node)?.appliance?.context.native_iii.prospect?.pocket === id
    }, own.receiver)
    const after = await read()
    assert.equal(after.native.token,null)
    assert.equal(after.native.receipt,null)
    assert.equal(after.standing.turn,initial.standing.turn)
    assert.deepEqual(after.native.first_touch,seated.native.first_touch)
    await press(action("close"))
    await waitPhase("within")
    assert.equal((await read()).native.prospect,null)
    console.log(JSON.stringify({build,input,first,width:viewport.width,rooms:order,opening:own.receiver,
      unsupportedDoors:7,wrongRoomRefused:true,staleRefused:true,foreignRefused:true,exactViewReturn:true,receipt:null}))
    await ctx.close()
  }
  assert.deepEqual(errors, [])
} finally {
  await browser.close()
}
