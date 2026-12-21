import assert from "node:assert/strict"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const machine = new URL(process.env.ELEVENTH_MACHINE_URL || "http://127.0.0.1:4310/machine")
assert.equal(machine.protocol, "http:")
assert.equal(machine.hostname, "127.0.0.1")
assert.match(machine.port, /^\d+$/)
const entrance = new URL("/machine/inaugural-inspectioning", machine)
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM || process.env.BROWSER_BIN})

async function enter(page) {
  const response = await page.goto(entrance.href)
  assert.equal(response.status(), 200)
  await page.waitForFunction(() => window.liveSocket?.isConnected())
  await page.locator("#inspection-witness").waitFor()
}

async function press(page, id, touch) {
  const target = page.locator(id)
  if (!touch) return target.click()
  await page.bringToFront()
  await target.tap()
}

function decision(page, standing, inspection) {
  return page.locator(
    `#inspection-decision[data-standing="${standing}"][data-inspection="${inspection}"]`
  ).waitFor()
}

async function evidence(options) {
  const context = await browser.newContext(options)
  try {
    const page = await context.newPage()
    const issues = []
    page.on("pageerror", error => issues.push(error.message))
    await enter(page)
    await press(page, "#inspection-request-incoming", options.hasTouch)
    await decision(page, "objection", "incomplete")
    assert.match(await page.locator("#inspection-decision").textContent(), /IA-03/)
    assert.equal((await page.locator("#inspection-incoming-inherited").textContent()).trim(), "incomplete")
    assert.equal((await page.locator("#inspection-incoming-morphology").textContent()).trim(), "incomplete")
    await press(page, "#inspection-execute-morphology", options.hasTouch)
    await page.waitForFunction(() => document.querySelector("#inspection-incoming-morphology")?.textContent.trim() === "complete")
    await decision(page, "objection", "incomplete")
    await press(page, "#inspection-morphology-evidence", options.hasTouch)
    const specimens = {
      "supplied-line": ["recognized", /bobbinning.*BOBBINING/s],
      "cooperative-tether": ["recognized", /co bobinning.*CO-BOBBINING/s],
      "historical-handling": ["historical", /THIS ONE STEWARDLY CO-CAPTAIN CO-BOBBINING THING/],
      "ceremonial-scope": ["historical", /The Stewardly Co-Bobbing/],
      "buoyant-office": ["protected", /BOBBINGING/],
      "competing-offices": ["unresolved", /Unresolved/]
    }
    for (const [id, [status, words]] of Object.entries(specimens)) {
      const witness = page.locator("#inspection-morphology-" + id)
      assert.equal(await witness.getAttribute("data-status"), status)
      assert.match(await witness.textContent(), words)
    }
    await press(page, "#inspection-execute", options.hasTouch)
    await decision(page, "available", "complete")
    assert.equal((await page.locator("#inspection-incoming-inherited").textContent()).trim(), "complete")
    assert.deepEqual(issues, [])
  } finally {
    await context.close()
  }
}

async function inscribedOverride(options) {
  const context = await browser.newContext(options)
  try {
    const page = await context.newPage()
    const issues = []
    page.on("pageerror", error => issues.push(error.message))
    await enter(page)
    await press(page, "#inspection-request-incoming", options.hasTouch)
    await decision(page, "objection", "incomplete")
    const stale = await context.newPage()
    await enter(stale)
    await decision(stale, "objection", "incomplete")
    await press(page, "#inspection-fixture-override", options.hasTouch)
    await decision(page, "available", "incomplete")
    assert.match(await page.locator("#inspection-morphology-standing").textContent(), /unexecuted/)
    await press(stale, "#inspection-execute-morphology", options.hasTouch)
    await stale.locator("#inspection-notice").waitFor()
    assert.match(await stale.locator("#inspection-notice").textContent(), /revision changed/)
    await stale.close()
    await page.reload()
    await page.waitForFunction(() => window.liveSocket?.isConnected())
    await decision(page, "available", "incomplete")
    await press(page, "#inspection-inscription-1 summary", options.hasTouch)
    const inscription = await page.locator("#inspection-inscription-1").textContent()
    assert.match(inscription, /IA-02/)
    assert.match(inscription, /IA-03/)
    assert.match(inscription, /Inspectioning at override · incomplete/)
    assert.match(inscription, /One disposable Eleventh incoming Correspondencing Mobs commissioning/)
    await press(page, "#inspection-request-commission", options.hasTouch)
    await decision(page, "objection", "incomplete")
    assert.match(await page.locator("#inspection-decision").textContent(), /IA-01/)
    await press(page, "#inspection-request-external", options.hasTouch)
    await decision(page, "objection", "outside this witness")
    assert.equal(await page.locator("#inspection-fixture-override").count(), 0)
    const foreignHost = await page.request.get(entrance.href, {headers: {host: "localhost:" + machine.port}})
    assert.equal(foreignHost.status(), 404)
    const [gallery] = await Promise.all([
      page.waitForResponse(response => new URL(response.url()).pathname === "/machine/engineering/history"),
      press(page, '#inaugural-inspectioning a[href="/machine/engineering/history#machine-gallery"]', options.hasTouch)
    ])
    assert.equal(gallery.status(), 200)
    await page.waitForURL("**/machine/engineering/history#machine-gallery")
    await page.locator("#machine-gallery-pathway #machine-gallery").waitFor()
    assert.deepEqual(issues, [])
  } finally {
    await context.close()
  }
}

try {
  const views = [
    {viewport: {width: 1180, height: 920}, isMobile: false, hasTouch: false},
    {viewport: {width: 390, height: 844}, isMobile: true, hasTouch: true},
    {viewport: {width: 844, height: 390}, isMobile: true, hasTouch: true}
  ]
  for (const options of views) {
    await evidence(options)
    await inscribedOverride(options)
    console.log(`Eleventh IA-03 Morphological Inspectioning ${options.viewport.width}×${options.viewport.height} · exact evidence, independent IA-01, scoped IA-02, refusal and Return passed.`)
  }
} finally {
  await browser.close()
}
