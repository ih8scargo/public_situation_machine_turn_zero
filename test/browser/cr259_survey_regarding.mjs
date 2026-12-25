import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const ordinary = process.env.PSM_BROWSER_MACHINE_URL
const workshop = "http://127.0.0.1:4001/workshop/diorama-at-rest?regard=dimension"
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})

async function verify(page, chart) {
  const root = page.locator(".phx-connected #diorama-dimensional")
  await root.waitFor()
  if (ordinary) assert.equal(await root.getAttribute("data-build"), process.env.THIRTIETH_EXPECT_BUILD)
  const field = name => root.locator(`[data-${name}]`)
  const pixels = () => field("world").evaluate(canvas => canvas.toDataURL())
  await field('layer="cage"').click()
  await root.locator("[data-cage-status][data-result=ok]").waitFor()
  await field('view="across"').click()
  const before = await pixels()
  const selected = await field("cage-seat").textContent()
  await field("survey-from-cage").click()
  await field("survey-course-panel").waitFor()
  assert.equal(await field("survey-segment").evaluate(el => document.activeElement === el), true)
  await field("survey-chart").selectOption(chart)
  const segment = field("survey-segment")
  const ids = await segment.locator("option").evaluateAll(options => options.map(option => option.value))
  assert.ok(ids.length >= 4)
  await segment.selectOption(ids[2])
  assert.match(await field("survey-segment-reading").textContent(), /EX-TENTS.*occupancy unassessed.*passage held/)
  const drawing = await pixels()
  await field("survey-reverse").click()
  assert.equal(await segment.inputValue(), ids[2])
  assert.deepEqual(await segment.locator("option").evaluateAll(options => options.map(option => option.value)), [...ids].reverse())
  await field("survey-reverse").click()
  assert.equal(await pixels(), drawing)

  await field("survey-course").click()
  assert.equal(await field("survey-bearing").locator("option").count(), 8)
  for (let index = 1; index <= 8; index++) {
    await field("survey-bearing").selectOption("ROOMING/0" + index)
    assert.match(await field("survey-reading").textContent(), new RegExp("ROOMING/0" + index + ".*survey pitch 0"))
  }
  await field("survey-tilt").selectOption("15")
  assert.match(await field("survey-reading").textContent(), /virtual tilt 15°/)
  await field("survey-source").locator("summary").click()
  assert.match(await field("survey-evidence").textContent(), /Door corners.*4.6 EX-TENTS.*180° survey trial misses.*mounted camera/)
  await field("survey-reverse").click()
  assert.match(await field("survey-reading").textContent(), /survey Door → threshold → first → Eye/)
  await field("survey-leave").click()
  assert.equal(await field("cage-seat").textContent(), selected)
  assert.equal(await pixels(), before)
  assert.equal(await field('view="across"').getAttribute("aria-pressed"), "true")
  assert.equal(await field("survey-from-cage").evaluate(el => document.activeElement === el), true)
}

try {
  const fixture = ordinary && JSON.parse(await readFile(process.env.PSM_CR222_FIXTURE_FILE, "utf8"))
  for (const chart of ordinary ? ["A", "B"] : ["B"]) {
    const context = await browser.newContext({viewport: {width: 1280, height: 920}})
    const page = await context.newPage()
    page.setDefaultTimeout(90000)
    const errors = []
    page.on("pageerror", error => errors.push(error.message))
    await page.routeWebSocket(/\/phoenix\/live_reload\//, socket => socket.close())
    assert.equal((await page.goto(ordinary || workshop, {waitUntil: "domcontentloaded", timeout: 90000})).status(), 200)
    if (ordinary) {
      await page.locator(".phx-connected #steward-profile > summary").click()
      const form = page.locator("#steward-credentials")
      await form.locator("#profile_name").fill(fixture.find(row => row.chart === chart).pupil)
      await form.locator("#profile_password").fill("synthetic-private-passphrase")
      await form.locator('[name="profile[action]"][value="return"]').click()
      await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
      const ninth = page.locator("#at-rest-choice-ninth-perch")
      if (!(await ninth.isVisible())) await page.locator("#at-rest-things > summary").click()
      await ninth.click()
      await page.locator("#regard-ninth-diorama").click()
    }
    await verify(page, chart)
    assert.equal(await page.locator("#dimensional-clothespin").count(), ordinary ? 0 : 1)
    if (ordinary) {
      await page.locator("#return-ninth-diorama").click()
      await page.locator('#at-rest-aperture[data-selected="ninth-perch"]').waitFor()
    }
    assert.deepEqual(errors, [])
    await context.close()
    console.log(`${ordinary ? "Authenticated NINTH" : "Public Workshop"} · chart ${chart} · eight Bearings, reciprocal THROUGH-ALONG and exact Cage Return passed`)
  }
} finally {
  await browser.close()
}
