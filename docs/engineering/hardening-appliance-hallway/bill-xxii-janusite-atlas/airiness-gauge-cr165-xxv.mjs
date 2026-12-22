import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT)
const fixture = JSON.parse(await readFile(process.env.PSM_CR094_FIXTURE_FILE, "utf8"))
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const results = []
try {
  for (const [view, profile] of [["B", fixture.pupil], ["A", fixture.teacher]]) {
    const context = await browser.newContext({
      viewport: view === "B" ? {width: 390, height: 844} : {width: 1280, height: 920},
      hasTouch: view === "B", reducedMotion: "reduce"
    })
    const page = await context.newPage()
    page.setDefaultTimeout(20000)
    const errors = []
    page.on("pageerror", error => errors.push(error.message))
    const click = selector => page.locator(selector)[view === "B" ? "tap" : "click"]()
    const open = async selector => {
      if (await page.locator(selector).getAttribute("open") === null) {
        await click(selector + " > summary")
      }
    }
    const focused = () => page.evaluate(() => document.activeElement.outerHTML.split(">")[0])
    const pose = () => page.locator("#at-rest-aperture").getAttribute("data-view")
    assert.equal((await page.goto(process.env.PSM_BROWSER_MACHINE_URL)).status(), 200)
    await open(".phx-connected #steward-profile")
    await page.locator("#profile_name").fill(profile)
    await page.locator("#profile_password").fill("synthetic-private-passphrase")
    await Promise.all([page.waitForNavigation({waitUntil: "domcontentloaded"}),
      click('#steward-credentials [name="profile[action]"][value="return"]')])
    await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), process.env.THIRTIETH_EXPECT_BUILD)
    await open("#at-rest-things")
    await click("#at-rest-choice-ninth-perch")
    await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
    await open("#at-rest-understage")
    const entering = await pose()
    await click('[data-docent="plate"]')
    await click(`[data-ground-plate-chart="${view}"]`)
    await page.waitForFunction(chart => document.querySelector("[data-ground-plate-status]").textContent.startsWith("View " + chart), view)
    const plate = JSON.parse(await page.locator("[data-ground-plate-details]").textContent())
    const foot = plate.paths.find(path => path.id === "foot-seat")
    const doll = plate.paths.find(path => path.id === "doll")
    assert(foot && doll)
    assert.deepEqual(foot.points[0], plate.circle.center)
    await click("[data-ground-plate-close]")
    assert.match(await focused(), /^<summary/)
    assert.equal(await pose(), entering)
    await click('[data-understage="gauge"]')
    const status = page.locator("#at-rest-architecture-status")
    await page.locator("#at-rest-furnishing-gauge").waitFor()
    const initial = await status.textContent()
    await click('[data-architecture="furnishing-gauge"][data-value="up"]')
    const addressed = await status.textContent()
    assert.match(initial, /A04 13\/25 · X pivot 0°/)
    assert.match(addressed, /A04 14\/25 · X pivot 0°/)
    await click('[data-architecture="furnishing-gauge"][data-value="pivot"]')
    const pivot = await status.textContent()
    assert.match(pivot, /A04 14\/25 · X pivot 15°/)
    await click('[data-architecture="furnishing-gauge"][data-value="bearing"]')
    const reverse = await status.textContent()
    assert.match(reverse, /A04 14\/25 · X pivot 15°.*B horizontal/)
    await click('[data-architecture="furnishing-gauge"][data-value="refusal"]')
    const raised = await status.textContent()
    assert.match(raised, /Refusal outside the finite Seat-back face/)
    await click('[data-architecture="furnishing-gauge"][data-value="return"]')
    assert.equal(await status.textContent(), initial)
    await click("#at-rest-toy-return")
    assert.match(await focused(), /^<summary/)
    await click('[data-understage="return"]')
    await page.locator('#at-rest-aperture[data-selected="ninth-perch"]').waitFor()
    await page.waitForFunction(prior => document.querySelector("#at-rest-aperture").dataset.view === prior, entering)
    assert.match(await focused(), /^<summary/)
    assert.deepEqual(errors, [])
    results.push({view, foot: foot.points, doll: doll.points, initial, addressed, pivot, reverse, raised,
      entering: JSON.parse(entering), exactly_restored: true, focus_restored: true})
    await context.close()
  }
  const comparison = await browser.newPage({viewport: {width: 390, height: 844}, hasTouch: true})
  await comparison.setContent(await readFile(process.env.PSM_AIR_COMPARISON_PATH, "utf8"))
  await comparison.locator('[data-enter="B"]').tap()
  await comparison.locator('#address').selectOption("24")
  await comparison.locator('#phase').selectOption("15")
  await comparison.locator('#bearing').selectOption("8")
  const selected = await comparison.locator("#reading").textContent()
  const recovered = await comparison.locator("#source").textContent()
  assert.match(selected, /24 of 0–24 · 90° · \+0.50 EX-TENTS/)
  assert.equal(await comparison.locator("#next").isDisabled(), true)
  await comparison.locator('[data-direction="up"]').press("Enter")
  assert.match(await comparison.locator("#direction").textContent(), /Bearinging is principal.*finite MISS/)
  assert.equal(await comparison.locator("#reading").textContent(), selected)
  assert.equal(await comparison.locator("#source").textContent(), recovered)
  await comparison.locator('[data-chart="A"]').tap()
  assert.match(await comparison.locator("#reading").textContent(), /12 of 0–24 · 45° · -0.50 EX-TENTS/)
  await comparison.locator('[data-chart="B"]').tap()
  assert.equal(await comparison.locator("#reading").textContent(), selected)
  await comparison.locator("#restore").tap()
  assert.match(await comparison.locator("#direction").textContent(), /SIXTH Landinging is principal/)
  await comparison.locator('#bearing').selectOption("6")
  assert.match(await comparison.locator("#reading").textContent(), /0.00 EX-TENTS/)
  await comparison.locator("#exit").tap()
  assert.equal(await comparison.locator('[data-enter="B"]').evaluate(el => document.activeElement === el), true)
  await comparison.locator('[data-enter="A"]').tap()
  assert.match(await comparison.locator("#reading").textContent(), /-0.50 EX-TENTS/)
  await comparison.locator("#exit").tap()
  assert.equal(await comparison.locator('[data-enter="A"]').evaluate(el => document.activeElement === el), true)
  await writeFile(process.env.PSM_AIR_EVIDENCE, JSON.stringify({native: results, comparison: {selected,
    bothInauguralsRestored: true, sameAddressThroughChangeOfOffice: true}}, null, 2) + "\n")
} finally {
  await browser.close()
}
