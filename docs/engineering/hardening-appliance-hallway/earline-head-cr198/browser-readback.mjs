import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"
const {chromium} = await import(process.env.STEERING_PLAYWRIGHT)
const launch = process.env.PSM_BROWSER_MACHINE_URL
assert.match(launch, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
const scratch = process.env.EARLINE_CR198_SCRATCH
const profiles = JSON.parse(await readFile(scratch + "/profiles.json","utf8"))
const build = process.env.THIRTIETH_EXPECT_BUILD
const browser = await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,
  args:["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]})
const evidence = []
try {
  for (const [name,input] of [["first","keyboard"],["second","touch"]]) {
    const touch = input === "touch"
    const context = await browser.newContext({viewport: touch ? {width:390,height:844} : {width:1280,height:920},
      hasTouch:touch,reducedMotion:"reduce"})
    const page = await context.newPage()
    page.setDefaultTimeout(45000)
    const errors = []
    page.on("pageerror", error => errors.push(error.message))
    const press = locator => touch ? locator.tap() : locator.press("Enter")
    const open = async locator => {
      if (await locator.getAttribute("open") === null) await press(locator.locator(":scope > summary"))
    }
    await page.goto(launch)
    await open(page.locator(".phx-connected #steward-profile"))
    const form = page.locator("#steward-credentials")
    await form.locator("#profile_name").fill(profiles[name])
    await form.locator("#profile_password").fill("synthetic-private-passphrase")
    await form.locator('[name="profile[action]"][value="return"]').click()
    await page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"})
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"),build)
    await open(page.locator("#at-rest-things"))
    await press(page.locator("#at-rest-choice-ninth-perch"))
    await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
    const architecture = page.locator("#at-rest-architecture")
    const control = (id,value) => architecture.locator(`[data-architecture="${id}"]${value ? `[data-value="${value}"]` : ""}`).filter({visible:true})
    const hook = page.locator("#at-rest-hook")
    const snapshot = () => hook.evaluate(node => {
      const app = window.liveSocket.owner(node).getHook(node).appliance
      return {turn:app.context.standing.turn, native:app.context.native_iii,
        selected:app.context.selected.source, view:app.aperture.dataset.view}
    })
    const before = await snapshot()
    assert.equal(before.turn,0)
    await open(architecture)
    await press(control("open","framing"))
    await press(control("framing-panel","on-on"))
    const reading = () => hook.evaluate(node =>
      window.liveSocket.owner(node).getHook(node).appliance.architecture?.onOn)
    const wait = (side,station) => page.waitForFunction(({side,station}) => {
      const node = document.querySelector("#at-rest-hook")
      const read = window.liveSocket.owner(node)?.getHook(node)?.appliance.architecture?.onOn
      return read?.side === side && read.station === station
    }, {side,station})
    await press(page.locator("#at-rest-on-on-ahead"))
    await wait("A",1)
    const first = await reading()
    await press(page.locator("#at-rest-on-on-reciprocal"))
    await wait("B",1)
    const across = await reading()
    assert.deepEqual(across.section,first.section)
    await press(page.locator("#at-rest-on-on-ahead"))
    await wait("B",2)
    const moved = await reading()
    assert.deepEqual(moved.subject,first.subject)
    assert.deepEqual(moved.contact,first.contact)
    assert.deepEqual(moved.head,first.head)
    assert.deepEqual(moved.tail,first.tail)
    assert.notDeepEqual(moved.chart_section,across.chart_section)
    await press(page.locator("#at-rest-on-on-reciprocal"))
    await wait("A",2)
    await press(page.locator("#at-rest-on-on-return"))
    await page.waitForFunction(() => document.querySelector("#at-rest-on-on-return").disabled)
    assert.equal(await reading(),null)
    const after = await snapshot()
    assert.deepEqual({...after,view:null},{...before,view:null})
    await press(control("furnishing-open", "tables"))
    await control("furnishing-pivot","xt:1").waitFor()
    const table = () => hook.evaluate(node => {
      const app = window.liveSocket.owner(node).getHook(node).appliance
      const built = app.furnishing
      return {center:built.source.tables.xt.center, seat:built.source.course.seat,
        station:built.pivots.xt, focus:built.source.tables.xt.pivots[built.pivots.xt].target}
    })
    const tableEntry = await table()
    await press(control("furnishing-pivot","xt:1"))
    await page.waitForFunction(() => {
      const node = document.querySelector("#at-rest-hook")
      return window.liveSocket.owner(node)?.getHook(node)?.appliance.furnishing?.pivots.xt === 1
    })
    const tablePivot = await table()
    assert.deepEqual(tablePivot.center,tableEntry.center)
    assert.deepEqual(tablePivot.seat,tableEntry.seat)
    assert.notDeepEqual(tablePivot.focus,tableEntry.focus)
    await press(control("furnishing-pivot","xt:-1"))
    assert.deepEqual(await table(),tableEntry)
    await press(control("furnishing-return"))
    const tableAfter = await snapshot()
    assert.deepEqual({...tableAfter,view:null},{...before,view:null})
    const packets = [first,across,moved].map(read => ({
      side:read.side, station:read.station, source:read.subject, contact:read.contact,
      section:read.chart_section, inverse:read.return_residual, seven:read.seven,
      eye:read.optics.eye.incidence, light:read.optics.light.incidence
    }))
    assert.deepEqual(errors,[])
    evidence.push({input,packets,standingExact:true,previewTurn:after.turn,
      onOnCameraRestored:after.view === before.view, tableComparison:{entry:tableEntry,
        pivot:tablePivot,restored:true}})
    await context.close()
  }
  await writeFile(scratch + "/browser.json", JSON.stringify({build,evidence},null,2))
} finally {
  await browser.close()
}
