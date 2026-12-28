import assert from "node:assert/strict"
import {mkdir, readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_U13_PROFILES, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const errors = []
const captures = process.env.PSM_U13_CAPTURE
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
  return {ctx, page, snapshot, press}
}

const C = "constitutional:HERE", F = "field-side"
const near = (a,b) => assert.ok(Math.abs(a-b) < 1e-9, a + " differs from " + b)
try {
  const profiles = [
    [fixture.a, "pointer", "A", {width: 1440, height: 900}, "desktop"],
    [fixture.b, "touch", "B", {width: 390, height: 840}, "phone"]
  ]
  if (captures) profiles.push([fixture.a, "pointer", "A", {width: 900, height: 900}, "square"])
  for (const [profile, input, first, viewport, surface] of profiles) {
    const human = await enter(profile, input, viewport)
    const {page} = human
    const course = page.locator("[data-ninth-course]")
    const card = name => course.locator("#ninth-course-" + name)
    const before = await human.snapshot()
    await human.press(card("open"))
    const read = async (ordinal, chart) => {
      await page.waitForFunction(({ordinal,chart}) => {
        const r = JSON.parse(document.querySelector("[data-ninth-course]").dataset.reading ?? "null")
        return r && r.ordinal === ordinal && (!chart || r.chart === chart) && r.square_office_binding
      },{ordinal,chart})
      return JSON.parse(await course.getAttribute("data-reading"))
    }
    await page.waitForFunction(() => Boolean(JSON.parse(document.querySelector("[data-ninth-course]").dataset.reading ?? "null")?.square_office_binding))
    let active = JSON.parse(await course.getAttribute("data-reading")).chart
    if (active !== first) {
      await human.press(card("reciprocal"))
      const ordinal = Number(await card("card").inputValue())
      active = (await read(ordinal,first)).chart
    }
    const heldResponse = () => page.evaluate(() => JSON.parse(document.querySelector("[data-ninth-course]").dataset.reading))
    await card("card").selectOption("9")
    await read(9, first)
    await human.press(card("stanchion").locator(":scope > summary"))
    await card("stanchion-standing").getByText(/Groundward to Seat.*finite receiver and mounted support/).waitFor()
    await card("stanchion-detent").getByText(/Original 0.01 FOR Particularizing. Mount HELD/).waitFor()
    await card("stanchion-comparisons").getByText(/Directed finite Gauge receiver HELD/).waitFor()
    const firstData = (await heldResponse()).stanchion
    assert.equal(firstData.chart, first)
    assert.equal(firstData.material_effect, "none")
    assert.equal(firstData.numerical.particularizing_reserve, .01)
    assert.ok(Math.abs(firstData.numerical.conditional_result-.586626756750649)<1e-12)
    assert.equal(firstData.detent.local_trial.directed_tangents.length,2)
    await card("stanchion-detent").getByText(/Signed fold tangents.*inverse tangents.*local inverse/).waitFor()
    near(firstData.numerical.finite_gap,1.430028139)
    assert.equal(firstData.letters.length,25)
    assert.equal(firstData.cage.recipient,null)
    assert.equal(firstData.table.receiver,null)
    assert.equal(firstData.detent.mounted_receiver,null)
    const scope = await course.evaluate(node => JSON.parse(node.closest("main").dataset.encompassingContext))
    const fixed = await heldResponse()
    const packet = {...scope, ordinal:9, chart:first, mode:"thing", source:fixed.card, elected:true, stanchion:true}
    for (const [override, refusal] of [[{owner_scope:"foreign"},"foreign_owner"],
      [{geometry_revision:"stale"},"stale_geometry_revision"]]) {
      const reply = await page.locator("#at-rest-hook").evaluate((node, fields) => new Promise(resolve =>
        window.liveSocket.owner(node).getHook(node).pushEvent("at-rest-encompassing-read", fields, resolve)),
        {...packet,...override})
      assert.equal(reply.refusal,refusal)
      assert.equal(reply.reading,undefined)
    }
    const choices = firstData.letters.filter(row=>row.letter.toUpperCase()==="I")
    assert.ok(choices.length > 1)
    for (const letter of choices) {
      await card("stanchion-letter").selectOption(letter.id)
      await page.waitForFunction(id => JSON.parse(document.querySelector("[data-ninth-course]").dataset.reading ?? "null")?.stanchion?.cage?.office?.id===id,letter.id)
      const selected = (await heldResponse()).stanchion
      assert.equal(selected.cage.recipient,null)
      assert.equal(selected.table.receiver,null)
      assert.equal(selected.detent.mounted_receiver,null)
      console.log(JSON.stringify({chart:first,letter,endpoints:selected.cage.endpoints.map(endpoint=>endpoint.address),recipient:selected.cage.recipient,receiver:selected.table.receiver}))
    }
    if (captures) {
      const control = card("stanchion-letter")
      await control.scrollIntoViewIfNeeded()
      await page.screenshot({path: captures + "/" + surface + "-letter-i.png"})
    }
    const options = await card("stanchion-letter").locator("option").allTextContents()
    for (const [i, label] of options.entries()) {
      assert.ok(label.startsWith(`${i + 2} ·`))
      assert.ok(label.endsWith(`· civic ${i + 1}`))
    }
    const original = "inscription-letter-13"
    await card("stanchion-letter").selectOption(original)
    const waitLeaf = async (chart, id) => page.waitForFunction(({chart,id}) => {
      const r = JSON.parse(document.querySelector("[data-ninth-course]").dataset.reading ?? "null")
      return r?.chart === chart && r.stanchion?.cage?.office?.id === id
    }, {chart,id})
    await waitLeaf(first, original)
    await human.press(card("u13").locator(":scope > summary"))
    const center = (await heldResponse()).stanchion.projectioning_center
    assert.equal(center.comparison.addresses[original].displayed_ordinal,14)
    assert.deepEqual(center.comparison.addresses[original].trial_bar_boundaries,[12.5,13.5])
    assert.deepEqual(center.framing.rows.map(row=>Number(row.letter_trial.toFixed(2))),[.48,.49,.50,.51,.52])
    assert.equal(center.ordered_signed_measure,null)
    await card("u13-values").getByText(/Ordered signed measure/).waitFor()
    await human.press(card("signed-winding").locator(":scope > summary"))
    const readWinding = async (station, chart) => {
      await page.waitForFunction(({station,chart}) => {
        const r = JSON.parse(document.querySelector("[data-ninth-course]").dataset.reading ?? "null")
        return r?.chart === chart && r?.winding_addressing?.signed?.station?.index === station
      }, {station,chart})
      return (await heldResponse()).winding_addressing.signed
    }
    const elevations = []
    for (const station of [0, 8, 16]) {
      await card("winding-dial").selectOption(String(station))
      const dial = await readWinding(station, first)
      assert.equal(dial.station.degrees,station*45)
      assert.equal(dial.station.sample,96)
      assert.equal(dial.station.winding,station/8)
      assert.equal((await heldResponse()).stanchion.cage.office.id,original)
      elevations.push(dial.signed_elevation)
    }
    assert.equal(elevations[0],0)
    assert.ok(elevations[1]>0)
    near(elevations[2],2*elevations[1])
    assert.equal(await card("winding-next").isDisabled(),true)
    if (captures) {
      await card("u13").scrollIntoViewIfNeeded()
      await page.screenshot({path: captures + "/" + surface + "-u13.png"})
    }
    const other = choices.at(-1).id
    console.log(JSON.stringify({input,first,surface,dialDegrees:[0,360,720],elevations,original,orderedSignedMeasure:center.ordered_signed_measure}))
    await card("stanchion-letter").selectOption(other)
    await page.waitForFunction(id => JSON.parse(document.querySelector("[data-ninth-course]").dataset.reading ?? "null")?.stanchion?.cage?.office?.id===id,other)
    assert.deepEqual((await heldResponse()).stanchion.frame,firstData.frame)
    await human.press(card("reciprocal"))
    const across = first === "A" ? "B" : "A"
    await read(9, across)
    const reciprocal = (await heldResponse()).stanchion
    assert.equal(reciprocal.cage.office.id,other)
    assert.equal(reciprocal.chart,across)
    assert.equal((await readWinding(16,across)).station.index,16)
    assert.deepEqual(reciprocal.detent.return, reciprocal.detent.forward.toReversed())
    assert.equal(reciprocal.numerical.shared_occurrence,null)
    await human.press(card("back"))
    await read(8, across)
    assert.equal((await heldResponse()).stanchion.cage.office.id,other)
    await card("card").selectOption("5")
    await read(5, across)
    assert.equal((await heldResponse()).stanchion.table.receiver,null)
    await card("card").selectOption("9")
    await read(9, across)
    if (await card("square-relationing").getAttribute("open") === null)
      await human.press(card("square-relationing").locator(":scope > summary"))
    await card("square-from").selectOption(C)
    await card("square-toward").selectOption(F)
    await card("square-status").getByText("constitutional:HERE → field-side",{exact:false}).waitFor()
    await human.press(card("square-reverse"))
    await card("square-status").getByText("field-side → constitutional:HERE",{exact:false}).waitFor()
    await human.press(card("return"))
    await page.waitForFunction(view=>document.querySelector("#at-rest-aperture").dataset.view===view,before.view)
    const after = await human.snapshot()
    assert.deepEqual(after.standing, before.standing)
    assert.deepEqual(after.restep?.acquired, before.restep?.acquired)
    console.log(JSON.stringify({build,input,first,surface,cards:[5,8,9],letterChoices:25,foreignAndStaleRefused:true,originalReserve:firstData.numerical.particularizing_reserve,locative:firstData.detent.locative!==null,returned:true,materialEffect:"none"}))
    await human.ctx.close()
  }
  assert.deepEqual(errors,[])
} finally {
  await browser.close()
}
