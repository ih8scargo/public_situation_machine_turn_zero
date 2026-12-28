import assert from "node:assert/strict"
import {mkdir, readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_293_PROFILES, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const errors = []
const captures = process.env.PSM_293_CAPTURE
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

const ids = Array.from({length:8}, (_, index) => `ROOMING/0${index + 1}`)
try {
  const replays = [
    ["a", "pointer", "A", 0, {width:1440,height:900}],
    ["b", "touch", "B", 4, {width:390,height:844}],
    ["c", "keyboard", "B", 2, {width:900,height:900}]
  ]
  for (const [key, input, chart, axis, viewport] of replays.filter(([key]) =>
    !process.env.PSM_293_REPLAY || key === process.env.PSM_293_REPLAY)) {
    const {ctx, page, press, reveal, read, send} = await enter(fixture[key], input, viewport)
    const native = page.locator("#at-rest-native-iii")
    const action = id => native.locator(`button[data-native-iii="${id}"]`)
    const route = id => page.locator(`#at-rest-rooming-route-${id}`)
    const waitPhase = phase => page.waitForFunction(phase => {
      const node = document.querySelector("#at-rest-hook")
      return window.liveSocket.owner(node).getHook(node).appliance.context.native_iii.phase === phase
    }, phase)
    await reveal(native, action("touch"))
    await press(action("touch"))
    await waitPhase("seated")
    const samples = Array.from({length:9}, (_, i) => {
      const angle = i * Math.PI / 5
      return [275 + 90 * Math.cos(angle), 272 + 90 * Math.sin(angle)]
    })
    const swirled = await send("swirl", {samples})
    assert.equal(swirled.context?.native_iii?.phase, "within", swirled.refusal)
    const initial=swirled.context
    assert.equal(initial.native_iii.phase,"within")
    console.log(JSON.stringify({input,within:true,initialChoice:initial.selected?.id??null}))
    const starting = ids[axis]
    const doorButton = page.locator(`[id="at-rest-choice-${starting}"]`)
    await reveal(page.locator("#at-rest-things"), doorButton)
    await press(doorButton)
    await page.locator(`#at-rest-aperture[data-selected="${starting}"][data-renderer="three"]`).waitFor()
    const before = await read()
    await press(action("regard-rooming"))
    const waitForDoor = id => page.waitForFunction(id => {
      const node = document.querySelector("#at-rest-hook")
      return window.liveSocket.owner(node).getHook(node).appliance.roomingRegard?.reading.route.toward === id
    }, id)
    await waitForDoor(starting)
    await page.locator("#at-rest-gallery-regard-chart").selectOption(chart)
    const refs = (await read()).route.charts[chart].fixed
    const integrated = new Set()
    const confirm = async id => {
      await waitForDoor(id)
      const result = await read()
      assert.equal(result.route.toward, id)
      assert.equal(result.route.from, starting)
      assert.deepEqual(result.route.charts[chart].fixed, refs)
      assert.deepEqual(result.selected, before.selected)
      assert.deepEqual(result.standing, before.standing)
      assert.deepEqual(result.native.receipt, before.native.receipt)
      assert.equal(Boolean(result.route.available.opening), id === ids[0])
      assert.equal(result.route.charts[chart].new_occupation, null)
      assert.ok(result.route.charts[chart].ordered.inverse_residual < 1e-12)
      const arrival = result.route.charts[chart].from_prior_door
      assert.equal(arrival.toward, id)
      assert.ok(ids.includes(arrival.from))
      assert.ok(arrival.residual < 1e-12)
      integrated.add(id)
    }
    const labels = page.locator("#at-rest-rooming-depth")
    const depth = page.locator("#at-rest-rooming-pocketing")
    const camera = () => page.locator("#at-rest-hook").evaluate(node => {
      const app = window.liveSocket.owner(node).getHook(node).appliance
      return app.camera.matrixWorld.toArray()
    })
    for (let i = 0; i < 8; i++) {
      await confirm(ids[(axis + i) % 8])
      await depth.selectOption("1")
      await labels.getByText(/Selected ONE/).waitFor()
      const one = await camera()
      await depth.selectOption("2")
      await labels.getByText(/Selected TWO/).waitFor()
      const two = await camera()
      if(i===0){
        await labels.scrollIntoViewIfNeeded()
        console.log(JSON.stringify({input,depth:(await labels.textContent()).trim().slice(0,450)}))
        await page.screenshot({path:({a:"wide",b:"phone",c:"square"})[key]+".png"})
      }
      assert.ok(Math.max(...one.map((value, index) => Math.abs(value - two[index]))) < 1e-12)
      assert.match(await labels.textContent(), /1\.728035085/)
      await depth.selectOption("1")
      await labels.getByText(/Selected ONE/).waitFor()
      assert.deepEqual(await camera(), one)
      await depth.selectOption("0")
      await labels.getByText(/Selected Door/).waitFor()
      await press(route("next"))
    }
    for (let i = 0; i < 8; i++) {
      await confirm(ids[(axis - i + 8) % 8])
      if(input==="touch" && i===7){
        await page.evaluate(()=>{
          const prev=document.querySelector("#at-rest-rooming-route-previous")
          prev.addEventListener("click",()=>queueMicrotask(()=>{
            window.race=[prev.matches(":disabled"),document.querySelector("#at-rest-rooming-route-door").matches(":disabled"),document.querySelector('[data-native-iii="back-gallery"]').matches(":enabled")]
          }),{once:true})
        })
      }
      await press(route("previous"))
      if(input==="touch" && i===7){
        await route("door").selectOption(ids[0])
        console.log(JSON.stringify({pending:await page.evaluate(()=>window.race)}))
        assert.deepEqual(await page.evaluate(()=>window.race),[true,true,true])
      }
    }
    for (let i = 0; i < 4; i++) {
      const source = ids[i]
      const target = ids[i + 4]
      await route("door").selectOption(source)
      await confirm(source)
      await press(route("opposite"))
      await confirm(target)
      await press(route("opposite"))
      await confirm(source)
    }
    await route("door").selectOption("ROOMING/05")
    await confirm("ROOMING/05")
    assert.equal(await route("elect").isVisible(), false)
    await route("door").selectOption("ROOMING/01")
    await confirm("ROOMING/01")
    await press(route("opposite"))
    await confirm("ROOMING/05")
    const opposite = (await read()).route.charts[chart].from_prior_door
    assert.equal(opposite.from, "ROOMING/01")
    assert.ok(Math.abs(opposite.degrees - 164.8270846545) < 1e-8)
    assert.ok(Math.abs(opposite.wrong_order_residual - 3.4258184014) < 1e-8)
    await press(route("withhold"))
    await route("reading").getByText(/Withheld proposed mark/).waitFor()
    const refused = await send("regard-rooming", {rooming:"ROOMING/05", geometry_revision:"stale"})
    assert.match(refused.refusal, /current surveyed Gallery Door/)
    const foreign = await send("regard-rooming", {rooming:"ROOMING/05", scope:"foreign"})
    assert.match(foreign.refusal, /current surveyed Gallery Door/)
    await press(action("back-gallery"))
    await route("door").waitFor({state:"hidden"})
    const returned = await read()
    assert.deepEqual(returned, before)
    assert.equal(await page.evaluate(() => document.activeElement.dataset.nativeIii), "regard-rooming")
    const ninth = page.locator("#at-rest-choice-ninth-perch")
    await reveal(page.locator("#at-rest-things"), ninth)
    await press(ninth)
    await page.locator('#at-rest-aperture[data-selected="ninth-perch"]').waitFor()
    const card = id => page.locator("#ninth-course-" + id)
    await press(card("open"))
    await card("card").selectOption("2")
    await page.waitForFunction(() => {
      const node = document.querySelector("[data-ninth-course]")
      return Boolean(JSON.parse(node.dataset.reading || "null")?.standing_geometry?.rooming_marks)
    })
    await press(card("standing-geometry").locator(":scope > summary"))
    await press(card("rooming-witness").locator(":scope > summary"))
    await card("rooming-witness-values").getByText(/L Hip/).waitFor()
    await card("rooming-glyphs").getByText(/U\+0049/).waitFor()
    await card("rooming-glyphs").getByText(/U\+0031/).waitFor()
    await card("rooming-glyphs").getByText(/U\+004F/).waitFor()
    await card("rooming-glyphs").getByText(/U\+0030/).waitFor()
    await card("rooming-glyphs").getByText(/U\+0045/).waitFor()
    await press(card("closing-register").locator(":scope > summary"))
    await card("closing-values").getByText(/Computatorium EIGHT × EIGHT floor/).waitFor()
    const joins = card("source-join-values")
    await press(card("closing-register").getByText("Five missing source joins", {exact:true}))
    assert.equal(await joins.locator("li").count(), 5)
    await joins.getByText(/COB-RAIL/).waitFor()
    if (captures) await page.screenshot({path:`${captures}/${key}-rooming-witnesses.png`})
    await press(card("return"))
    assert.equal(await page.evaluate(() => document.activeElement.id), "ninth-course-open")
    console.log(JSON.stringify({build, input, chart, start:starting, routes:[...integrated], reciprocalJumps:4,
      exactReturn:true, withheldFive:true, staleAndForeignRefused:true, glyphAndHipWitnesses:true,depthSequenceAllEight:true,greenSourceJoins:0}))
    await ctx.close()
  }
  assert.deepEqual(errors, [])
} finally {
  await browser.close()
}
