import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"
import {pathToFileURL} from "node:url"

const playwright = process.env.STEERING_PLAYWRIGHT || "playwright"
const {chromium} = await import(playwright)

if (process.argv[2] === "plate") {
  const browser = await chromium.launch({
    executablePath: process.env.STEERING_CHROMIUM, args: ["--no-sandbox"]
  })
  try {
    const page = await browser.newPage({viewport: {width: 390, height: 844}, hasTouch: true})
    const errors = []
    page.on("pageerror", error => errors.push(error.message))
    await page.setContent(await readFile(process.argv[3], "utf8"))
    await page.locator("#room").selectOption("3")
    await page.locator('[data-view="side"]').press("Enter")
    assert.match(await page.locator("#pocket").textContent(), /ROOMING\/04/)
    await page.locator("#chart").selectOption("B")
    assert.match(await page.locator("#pocket").textContent(), /ROOMING\/01/)
    await page.locator("#room").selectOption("7")
    await page.locator('[data-view="elevation"]').tap()
    await page.locator("#chart").selectOption("A")
    assert.equal(await page.locator("#room").inputValue(), "3")
    assert.equal(await page.locator('[data-view="side"]').getAttribute("aria-pressed"), "true")
    await page.locator("#return").tap()
    assert.equal(await page.locator("#room").inputValue(), "0")
    await page.locator("#chart").selectOption("B")
    assert.equal(await page.locator("#room").inputValue(), "7")
    await page.locator("#return").tap()
    assert.equal(await page.locator('[data-view="plan"]').getAttribute("aria-pressed"), "true")
    assert.equal(await page.locator("#room").inputValue(), "0")
    assert.deepEqual(errors, [])
  } finally {
    await browser.close()
  }
} else if (process.argv[2] === "lesson") {
  const source = await readFile(process.argv[3], "utf8")
  const original = '  await actor.inspect("preview","pupil",audience,/Prepared locally/)'
  assert.equal(source.split(original).length, 2)
  const lesson = source
    .replace(original, '  const appointment = await actor.inspect("preview", "pupil", audience, /Prepared locally/)')
    .replace("  return invitation", "  return {invitation, appointment}")
    .replace(`  const aOffer = await offer(a, fixture.pupil)
  const bOffer = await offer(b, fixture.teacher)`,
             '  const {invitation: aOffer, appointment: aSource} = await offer(a, fixture.pupil)\n' +
             '  const {invitation: bOffer, appointment: bSource} = await offer(b, fixture.teacher)')
    .replace('  assert.notEqual(fromA.term, fromB.term)', [
      '  assert.notEqual(fromA.term, fromB.term)',
      '  assert.equal(fromA.term, aSource.term)',
      '  assert.equal(fromB.term, bSource.term)',
      '  assert.deepEqual(fromA.source, aSource.derivative.file)',
      '  assert.deepEqual(fromB.source, bSource.derivative.file)',
      '  assert.deepEqual(fromA.receiving, aSource.receiving)',
      '  assert.deepEqual(fromB.receiving, bSource.receiving)'
    ].join("\n"))
    .replace("    build, independentTerms: true", "    build, sameAppointedSourceAndPocketing: true, independentTerms: true")
  await loadVariant(lesson)
} else {
  // Reuse the ordinary fixture setup, assertions and reload. Change just the positive
  // confirmation input, so a real browser touch traverses the existing gesture guard.
  const source = await readFile(process.argv[3], "utf8")
  const original = '    await act("restep-accessible")'
  assert.equal(source.split(original).length, 2)
  const touch = `
    const canvas = $("canvas")
    await canvas.evaluate(el => el.scrollIntoView({block: "center"}))
    const bounds = await canvas.boundingBox()
    const cdp = await page.context().newCDPSession(page)
    const x = bounds.x + bounds.width * .5
    async function stroke(from, toward) {
      const position = u => [{x, y: bounds.y + bounds.height * u / 600}]
      await cdp.send("Input.dispatchTouchEvent", {type: "touchStart", touchPoints: position(from)})
      await cdp.send("Input.dispatchTouchEvent", {type: "touchMove", touchPoints: position((from + toward) / 2)})
      await cdp.send("Input.dispatchTouchEvent", {type: "touchMove", touchPoints: position(toward)})
      await cdp.send("Input.dispatchTouchEvent", {type: "touchEnd", touchPoints: []})
    }
    try {
      await stroke(68, 25)
      await $("restep-status").getByText(/Sweep TOWARD HERE, downward/).waitFor({state: "attached"})
      assert.deepEqual(await state(), lock)
      await stroke(68, 152)
    } finally {
      await cdp.detach()
    }`
  const mobile = source.replace(original, touch)
    .replace('fixture.teacher, layouts[0])', 'fixture.teacher, layouts[1])')
  assert.notEqual(mobile, source)
  await loadVariant(mobile)
}


async function loadVariant(source) {
  process.env.STEERING_PLAYWRIGHT = playwright.startsWith("/") ? pathToFileURL(playwright).href : playwright
  await import("data:text/javascript;base64," + Buffer.from(source).toString("base64"))
}
