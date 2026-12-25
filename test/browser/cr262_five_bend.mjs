import assert from "node:assert/strict"
import {readFile, writeFile, access} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const ordinary = process.env.PSM_BROWSER_MACHINE_URL
const fixture = process.env.PSM_CR261_FIXTURE_FILE
const url = ordinary || "http://127.0.0.1:4001/workshop/diorama-at-rest?regard=dimension"
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})

async function verify(page, chart) {
  const root = page.locator(".phx-connected #diorama-dimensional")
  await root.waitFor()
  if (ordinary) assert.equal(await root.getAttribute("data-build"), process.env.THIRTIETH_EXPECT_BUILD)
  const field = key => root.locator(`[data-${key}]`)
  const glass = key => field("glass-" + key)
  const pixels = () => field("world").evaluate(canvas => canvas.toDataURL())
  const before = await pixels()
  await field('layer="glass"').click()
  await glass("chart").selectOption(chart)
  await glass("panel").getByText("Signed Glass source and THROUGH-ALONG").click()
  assert.match(await glass("evidence").textContent(), /filed Ray FOR Regarding.*finite Glass miss/)
  assert.equal(await glass("cells").locator("li").count(), 6)
  await glass("course").selectOption("filed_eye")
  assert.match(await glass("course-status").textContent(), /Filed Eye.*finite Glass miss/)
  await glass("course").selectOption("aimed")
  assert.equal(await glass("cells").locator("li").count(), 4)
  const forward = await glass("course-segment").locator("option").allTextContents()
  await glass("course-segment").selectOption("1")
  await glass("reverse").click()
  assert.deepEqual(await glass("course-segment").locator("option").allTextContents(),
    [forward[0], ...forward.slice(1).reverse()])
  assert.equal(await glass("course-segment").inputValue(), "1")
  await glass("reverse").click()

  await glass("bend-panel").locator("summary").click()
  assert.ok(await glass("bend-here").isDisabled())
  await glass("bend-lock").click()
  const lock = await glass("bend-point").textContent()
  assert.match(lock, /PRETEND FIVE locked.*finite Glass entrance.*model section depth 0.0045.*45°/)
  assert.ok(await glass("bend-candidate").isDisabled())
  assert.match(await glass("bend-lengths").textContent(), /developed 1 EX-TENTS/)
  const initialAcross = await glass("bend-across").inputValue()
  await glass("bend-here").selectOption("0.75")
  assert.equal(await glass("bend-across").inputValue(), initialAcross)
  assert.match(await glass("bend-lengths").textContent(), /HERE 0.75.*refused outside finite Glass face.*developed 1.25/)
  await glass("bend-across").selectOption("0.25")
  assert.equal(await glass("bend-here").inputValue(), "0.75")
  assert.equal(await glass("bend-point").textContent(), lock)
  assert.match(await glass("bend-lengths").textContent(), /developed 1 EX-TENTS/)
  await glass("bend-release").click()
  await glass("bend-candidate").selectOption("control")
  await glass("bend-lock").click()
  assert.notEqual(await glass("bend-point").textContent(), lock)
  assert.match(await glass("bend-lengths").textContent(), /HERE 0.5.*refused outside/)
  await glass("bend-release").click()

  await glass("glyph-panel").locator("summary").click()
  for (const [value, name] of [["O", "LETTER O"], ["0", "NUMERAL 0"], ["+", "PLUS"], ["I", "LETTER I"]]) {
    await glass("glyph").selectOption(value)
    await glass("glyph-preview").click()
    assert.ok((await glass("glyph-reading").textContent()).includes(name))
    assert.match(await glass("glyph-reading").textContent(), /TURN and material remain unchanged/)
    await glass("glyph-return").click()
    assert.match(await glass("glyph-reading").textContent(), /^Ready/)
  }

  await glass("glyph").selectOption("O")
  await glass("glyph-check").selectOption("raised")
  await glass("glyph-preview").click()
  assert.match(await glass("glyph-reading").textContent(), /height residual 0.01 · height refused/)
  await glass("glyph").selectOption("I")
  await glass("glyph-check").selectOption("lateral_miss")
  assert.match(await glass("glyph-reading").textContent(), /refused · outside the finite PRETEND opening/)
  await glass("glyph-check").selectOption("backwards")
  assert.match(await glass("glyph-reading").textContent(), /UP reverses the DOWN order/)
  await glass("glyph-check").selectOption("nominal")
  assert.match(await glass("glyph-reading").textContent(), /PRETEND opening hit and 0.1 lay/)
  await glass("glyph-return").click()
  await glass("leave").click()
  assert.equal(await pixels(), before)
  assert.equal(await field('layer="glass"').evaluate(el => document.activeElement === el), true)
}

try {
  const owners = ordinary ? JSON.parse(await readFile(fixture, "utf8")).slice(0, 2) : [null]
  for (const [index, owner] of owners.entries()) {
    const context = await browser.newContext({viewport: {width: 1280, height: 920}})
    const page = await context.newPage()
    page.setDefaultTimeout(90000)
    const errors = []
    page.on("pageerror", error => errors.push(error.message))
    await page.routeWebSocket(/\/phoenix\/live_reload\//, socket => socket.close())
    assert.equal((await page.goto(url, {waitUntil: "domcontentloaded", timeout: 90000})).status(), 200)
    if (ordinary) {
      await page.locator(".phx-connected #steward-profile > summary").click()
      const form = page.locator("#steward-credentials")
      await form.locator("#profile_name").fill(owner.name)
      await form.locator("#profile_password").fill("synthetic-private-passphrase")
      await form.locator('[name="profile[action]"][value="return"]').click()
      await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
      const ninth = page.locator("#at-rest-choice-ninth-perch")
      if (!(await ninth.isVisible())) await page.locator("#at-rest-things > summary").click()
      await ninth.click()
      await page.locator("#regard-ninth-diorama").click()
    }

    const chart = index === 0 ? "A" : "B"
    await verify(page, chart)
    if (ordinary) {
      await page.locator("#return-ninth-diorama").click()
      await page.locator('#at-rest-aperture[data-selected="ninth-perch"]').waitFor()
      assert.equal(await page.locator("#dimensional-clothespin").count(), 0)
    }
    assert.deepEqual(errors, [])
    console.log(`${ordinary ? "Authenticated NINTH" : "Workshop"} · ${chart} · independent HALF preview, directed ledgers, glyph choice and exact Return passed`)
    await context.close()
  }

  if (ordinary) {
    await writeFile(fixture + ".read", "")
    for (let attempt = 0; attempt < 25; attempt++) {
      if (await access(fixture + ".verified").then(() => true, () => false)) break
      await new Promise(resolve => setTimeout(resolve, 500))
    }
    assert.match(await readFile(fixture + ".verified", "utf8"), /snapshots unchanged/)
    console.log("Exact native Standing and CardMotor snapshots unchanged.")
  }
} finally {
  await browser.close()
}
