import assert from "node:assert/strict"
import { writeFile } from "node:fs/promises"

const { chromium } = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
assert.match(build, /^[a-f0-9]{40}$/)
const browser = await chromium.launch({ executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"] })

try {
  const page = await browser.newPage({ viewport: { width: 1280, height: 940 } })
  const errors = []
  page.on("pageerror", error => errors.push(error.message))
  assert.equal((await page.goto(entrance)).status(), 200)
  await page.locator("#at-rest-aperture[data-view]").waitFor()

  const main = page.locator("#at-rest")
  const aperture = page.locator("#at-rest-aperture")
  const item = id => page.locator(`#ninth-course-${id}`)
  const course = page.locator("[data-ninth-course]")
  const context = async () => ({
    standing: await main.getAttribute("data-standing"),
    receiver: await main.getAttribute("data-encompassing-context"),
    view: await aperture.getAttribute("data-view")
  })
  const read = () => course.getAttribute("data-reading").then(JSON.parse)
  const at = (ordinal, chart) => page.waitForFunction(([number, side]) => {
    const value = JSON.parse(document.querySelector("[data-ninth-course]").dataset.reading || "null")
    return value?.ordinal === number && value?.chart === side && value?.shared_seat
  }, [ordinal, chart])
  const compare = async (ordinal, chart) => {
    await at(ordinal, chart)
    const card = await read()
    assert.equal(card.shared_seat.material_delta, 0)
    assert.equal(card.shared_seat.supported_join, null)
    assert.equal(card.shared_seat.approval.office, "Stewardly Co-Occupancyingship")
    assert.equal(card.shared_seat.operative_seam.optics.common_forward_light, null)
    assert.equal(card.shared_seat.operative_seam.road_and_gauge.realized_arrival, null)
    assert.equal(card.shared_seat.operative_seam.receiving.accepted_interval, null)
    assert.equal(card.shared_seat.previous === null, ordinal === 0)
    assert.equal(card.shared_seat.next === null, ordinal === 9)
    assert.match(await item("shared-turn").textContent(), /TURN 0.*change from this read: 0/)
    assert.match(await item("shared-support").textContent(), /Seat.*Table.*UP/)
    return card
  }

  assert.equal(await main.getAttribute("data-build"), build)
  const before = await context()
  await item("open").focus()
  await page.keyboard.press("Enter")
  await at(0, "A")
  await item("shared-seat").locator(":scope > summary").click()
  assert.match(await item("shared-approval").textContent(), /Stewardly Co-Occupancyingship.*embodied PRETEND/)
  await item("operative-seam").locator(":scope > summary").press("Enter")
  assert.equal(await item("operative-roots").locator("dt").count(), 5)
  assert.match(await item("operative-roots").textContent(), /finite forward hits in the pure-UP comparison: 0/)
  const a = []
  for (let n = 0; n < 10; n += 1) {
    if (n > 0) await item("next").click()
    a.push(await compare(n, "A"))
  }

  await item("reciprocal").click()
  const b = []
  for (let n = 9; n >= 0; n -= 1) {
    if (n < 9) await item("back").click()
    const card = await compare(n, "B")
    assert.equal(a[n].native_return_to, card.card)
    assert.equal(card.native_return_to, a[n].card)
    b.push(card.card)
  }
  assert.equal(await item("shared-seat").getAttribute("open"), "")
  assert.equal(new Set([...a.map(card => card.card), ...b]).size, 20)

  await item("return").click()
  assert.equal(await course.getAttribute("data-reading"), null)
  assert.equal(await item("shared-turn").textContent(), "")
  assert.equal(await item("operative-roots").textContent(), "")
  assert.deepEqual(await context(), before)
  assert.equal(await page.evaluate(() => document.activeElement.id), "ninth-course-open")
  assert.deepEqual(errors, [])
  if (process.env.PSM_SHARED_SEAT_EVIDENCE) {
    await writeFile(process.env.PSM_SHARED_SEAT_EVIDENCE, JSON.stringify({
      build, faces: 20, order: "A ZERO → NINTH, B NINTH → ZERO",
      reciprocalIdentities: true, unchangedStanding: true, exactReturn: true, pageErrors: errors
    }, null, 2) + "\n")
  }
  console.log("PASS shared Seat reading through twenty native faces and exact Return")
} finally {
  await browser.close()
}
