import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_CR109_FIXTURE_FILE, "utf8"))
assert.match(entrance,/^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build,/^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath:process.env.STEERING_CHROMIUM,
  args:["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]
})
const evidence = {build,layouts:[]}
const modes = [[1280,920,"pointer"],[390,844,"touch"],[844,390,"keyboard"]]

async function visit([width,height,input]) {
  const context = await browser.newContext({
    viewport:{width:1280,height:920},
    hasTouch:input === "touch"
  })
  const page = await context.newPage()
  page.setDefaultTimeout(60000)
  const errors = []
  page.on("pageerror",error=>errors.push(error.message))
  const act = element => input === "touch" ? element.tap() : input === "keyboard" ? element.press("Enter") : element.click()
  const open = async element => {
    if (await element.getAttribute("open") === null) await act(element.locator(":scope > summary"))
  }

  try {
    assert.equal((await page.goto(entrance)).status(),200)
    const profile = page.locator(".phx-connected #steward-profile")
    if (await profile.getAttribute("open") === null) await profile.locator(":scope > summary").click()
    const form = page.locator("#steward-credentials")
    await form.locator("#profile_name").fill(fixture.teacher)
    await form.locator("#profile_password").fill("synthetic-private-passphrase")
    await Promise.all([page.waitForNavigation({waitUntil:"domcontentloaded"}),
      form.locator('[name="profile[action]"][value="return"]').click()])
    await page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"})
    await page.setViewportSize({width,height})
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"),build)
    await open(page.locator("#at-rest-things"))
    await act(page.locator("#at-rest-choice-ninth-perch"))
    await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
    const understage = page.locator("#at-rest-understage")
    await open(understage)
    const hook = page.locator("#at-rest-hook")
    const state = () => hook.evaluate(element=>{
      const app = window.liveSocket.owner(element).getHook(element).appliance
      return {view:JSON.parse(app.aperture.dataset.view), standing:app.context.standing,
        receiver:app.context.receiver_revision, source:app.context.selected.source}
    })
    const before = await state()
    const panel = page.locator("#at-rest-docenting")
    await panel.getByLabel("Storybooking locality").selectOption("lanterning-passages")
    await act(panel.locator('[data-docent="elect"]'))
    await page.locator('#at-rest-aperture[data-selected="lanterning-passages"]').waitFor()
    await act(panel.locator('[data-docent="office"]'))
    const status = panel.locator("[data-docent-sounding-readiness]")
    await panel.getByText(/appointed material roll.*signed handoff held/).waitFor()
    const reading = await status.textContent()
    assert.match(reading,/Seat Pan control · signed closure margin -0.15/)
    assert.match(reading,/RE-SOUNDING Cup UP OVER the Horn FROM HERE/)
    assert.match(reading,/PENDING UN-BUTTONING · RE-SOUNDING affords this presentation/)
    assert.match(reading,/Internal RE-SOUNDING HELD/)
    assert.match(reading,/Cup FROM Seat.*signed along Regard.*Eye.*Light/)
    assert.match(reading,/Projectioning THROUGH the local Cylinder through E TOWARD the ENCOUNTERINGMENTING Wharf.*E₃ 0.279247 u.*common passage held/)
    assert.match(reading,/RE-CUPPING AROUND ABOUT FROM BEHIND.*RE-SOUNDING furnishes invitation.*HAILING furnishes offered Return.*RE-STEPPING is the common Wharf receiving office/)
    assert.match(reading,/Appointed \/02 Gauge · (opposite-side finite UV|awaits the matching retained receipt)/)
    await act(panel.locator('[data-docent="return"]'))
    await page.locator('#at-rest-aperture[data-selected="ninth-perch"]').waitFor()
    await page.waitForFunction(before => {
      const aperture = document.querySelector("#at-rest-aperture")
      return aperture?.dataset.view === JSON.stringify(before)
    },before.view)
    assert.deepEqual(await state(),before)
    assert.deepEqual(errors,[])
    return {layout:[width,height,input], exactReturn:true, readback:reading}
  } finally {
    await context.close()
  }
}

try {
  for (const mode of modes) {
    evidence.layouts.push(await visit(mode))
    await writeFile(process.env.PSM_EVIDENCE,JSON.stringify(evidence),{mode:0o600})
    console.log("Completed",mode)
  }
} finally { await browser.close() }
