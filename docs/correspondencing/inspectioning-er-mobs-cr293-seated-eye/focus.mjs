import assert from "node:assert/strict"
import {mkdir, readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_SEAT_PROFILES, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const errors = []
const captures = process.env.PSM_SEAT_CAPTURE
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
  await page.waitForTimeout(2100)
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
const fixtures = [
  ["wide", fixture.a, "pointer", "A", {width:1440,height:900}],
  ["phone", fixture.b, "touch", "B", {width:390,height:844}],
  ["square", fixture.a, "keyboard", "B", {width:900,height:900}]
]

try {
  for (const [name, profile, input, chart, viewport] of fixtures) {
    const {ctx, page, press, snapshot} = await enter(profile, input, viewport)
    const card = id => page.locator("#ninth-course-" + id)
    const active=()=>page.evaluate(()=>{const e=document.activeElement;return [e.tagName,e.id,e.dataset.architecture,e.dataset.value]})
    const tabNext=async()=>{await page.keyboard.press("Tab");return active()}
    const camera=()=>page.locator("#at-rest-hook").evaluate(async el=>{
      await new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve)))
      const app=window.liveSocket.owner(el).getHook(el).appliance
      return [...app.camera.matrixWorld.elements,...app.camera.projectionMatrix.elements,...app.model.view.center.toArray()]
    })
    const initialCamera=await camera()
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
      assert.deepEqual(await camera(),initialCamera)
      console.log(JSON.stringify({build,input,route:"ninth",invoke:"ninth-course-open",returned:await active(),next:await tabNext(),camera:true,standing:true}))
    }

    await open()
    await select.selectOption("2")
    await ready(2)
    await press(card("return"))
    await restored()

    await open()
    const options = await select.locator("option").count()
    assert.equal(options, 10)
    await select.selectOption("2")
    const initial = await ready(2)
    if (initial.chart !== chart) await press(card("reciprocal"))
    await ready(2, chart)
    await press(page.locator(disclosures("standing-geometry")))
    await press(page.locator(disclosures("seat-contact")))
    await press(page.locator(disclosures("closing-register")))
    for (const ordinal of [2, 5, 9]) {
      await select.selectOption(String(ordinal))
      const {standing_geometry: geometry} = await ready(ordinal, chart)
      assert.equal(geometry.closing_register.floor.length,12)
      await card("closing-values").getByText(/Proposed Fifth Point/).waitFor()
      const contact = geometry.seat_contact
      assert.deepEqual(Object.keys(contact.patches).sort(), ["L", "R"])
      for (const patch of Object.values(contact.patches)) {
        assert.equal(patch.corners.length, 4)
        near(patch.finite_contact_area, .0144)
        assert.equal(patch.supported_occurrence, null)
      }
      assert.equal(contact.prepared.maximum.degrees, 720)
      near(contact.prepared.maximum.elevation, 2)
      assert.equal(contact.prepared.fifth_point, null)
      assert.equal(contact.prepared.highest_installed, null)
      assert.equal(contact.prepared.fitted_tenth, null)
      assert.equal(contact.independently_filed_b, null)
      assert.equal(contact.segments.length, 15)
      assert.equal(Object.keys(contact.hands).length, 4)
      await card("seat-contact-values").getByText(/U13 civic 13 · displayed 14 · prepared maximum/).waitFor()
    }
    if (captures) await page.screenshot({path:`${captures}/${name}-seat-contact.png`})
    await press(card("center"))
    if (input === "keyboard") await page.keyboard.press("Escape")
    else await press(card("return"))
    await restored()
    console.log(JSON.stringify({build, input, chart, options, seatContacts:2, archivedSegments:15, preparedMaximum:2, focus:"ninth-course-open", exactReturn:true}))
    const el=id=>page.locator("#at-rest-"+id)
    const openPanel=async id=>{const d=el(id);if(await d.getAttribute("open")===null)await press(d.locator(":scope > summary"))}
    const arch=(key,val)=>el("architecture").locator('[data-architecture="'+key+'"]'+(val?'[data-value="'+val+'"]':'')+':visible')
    const atlas=()=>el("aperture").evaluate(e=>JSON.parse(e.dataset.architectureReading).atlas)
    await openPanel("understage")
    await openPanel("architecture")
    await press(arch("open","framing"))
    await press(arch("framing-panel","diorama"))
    const invoke=arch("atlas-focus","cards")
    const prior=await snapshot(), cam=await camera()
    await invoke.focus()
    const expected=await tabNext()
    await press(invoke)
    assert.equal((await atlas()).index,9)
    const old=(await atlas()).chart
    await press(el("architecture").locator('[data-architecture-tools="framing"] > [data-architecture="side"]'))
    assert.notEqual((await atlas()).chart,old)
    assert.equal((await atlas()).index,9)
    await press(arch("atlas-step","-1"))
    assert.equal((await atlas()).index,8)
    await press(arch("atlas-return"))
    const finalCam=await camera()
    assert.ok(!(await atlas()))
    assert.deepEqual(prior,await snapshot())
    assert.deepEqual(finalCam,cam)
    console.log(JSON.stringify({build,input,route:"common",invoke:"atlas-focus cards",steps:[9,"reciprocal 9",8],expected,returned:await active(),restored:await invoke.evaluate(e=>document.activeElement===e),next:await tabNext(),camera:true,standing:true}))
    await ctx.close()
  }

  {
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
        await output.getByText(/Opposite bearing from Table plan at Eye height/).waitFor()
        const survey = (await snapshot()).survey
        const trial = survey.door_height_trial
        assert.equal(survey.door, door)
        assert.equal(Boolean(survey.opening), door === "ROOMING/01")
        assert.equal(trial.finite_entry, door === "ROOMING/05")
        assert.equal(Boolean(trial.opening), door === "ROOMING/01")
        assert.equal(trial.independent_receiver, null)
        near(trial.charts[chart].jamb_margin, door === "ROOMING/05" ? .338959358243 : -.259684122516)
        near(trial.charts[chart].residual, 0)
        near(survey.scissoring.zero_at, 1.54875)
        await press(action("rooming-camera"))
        await press(action("back-gallery"))
        await output.waitFor({state:"hidden"})
        const after = await snapshot()
        assert.deepEqual(after.center, before.center)
        assert.deepEqual(after.standing, before.standing)
        assert.equal(after.native.prospect, null)
        if (door === "ROOMING/05") {
          const direct = page.locator("#at-rest-door-regard")
          const elective = direct.locator('[data-direct-door="ROOMING/05"]')
          await reveal(direct, elective)
          await press(elective)
          const control = id => direct.locator(`[data-door-correction="${id}"]`)
          await control("withhold").waitFor({state:"visible"})
          await press(control("withhold"))
          await direct.locator("[data-door-status]").getByText(/Withheld/).waitFor()
          await press(control("back"))
          await control("withhold").waitFor({state:"hidden"})
          const returned = await snapshot()
          assert.deepEqual(returned.standing, before.standing)
          assert.deepEqual(returned.center, before.center)
          assert.equal(returned.native.prospect, null)
        }
      }
      console.log(JSON.stringify({build, input, chart, reciprocalRoomings:["ROOMING/01","ROOMING/05"], exactReturn:true}))
      await ctx.close()
    }
  }
  assert.deepEqual(errors, [])
} finally {
  await browser.close()
}
