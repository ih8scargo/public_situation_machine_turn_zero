import assert from "node:assert/strict"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const target = process.env.PSM_GAUGE_URL || "http://127.0.0.1:4390/machine/at-rest"
const expected = "98d4c1040a9bc1f0f9d188003b0faec6ee75e169"
const cases = [[1280, 900, false], [390, 844, true]]
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-gl=angle", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const witnesses = []

try {
  for (const [width, height, touch] of cases) {
    const context = await browser.newContext({viewport: {width, height}, hasTouch: touch})
    const page = await context.newPage()
    const errors = [], mutations = []
    page.on("pageerror", error => errors.push(error.message))
    page.on("request", request => {
      if (!["GET", "HEAD"].includes(request.method())) mutations.push(request.method())
    })
    page.on("websocket", socket => socket.on("framesent", frame => {
      if (String(frame.payload).includes('"event"')) mutations.push("LiveView event")
    }))
    await page.goto(target)
    const main = page.locator("#appliance-shell")
    const aperture = page.locator("#shell-aperture")
    const note = page.locator("#shell-ninth")
    const canvas = page.locator("#shell-theatre")
    await page.waitForFunction(() => document.querySelector("#shell-aperture")?.dataset.witness)
    assert.equal(await main.getAttribute("data-build"), expected)
    const standing = await main.getAttribute("data-standing")
    assert.notEqual(standing, null)
    const state = async () => JSON.parse(await aperture.getAttribute("data-witness"))
    const tap = id => touch ? page.locator(id).tap() : page.locator(id).click()
    // Read relevant public geometry only. The session and server Standing are never serialized.
    const packet = JSON.parse(await aperture.getAttribute("data-source"))
    const controls = await aperture.locator("[data-wedge]").evaluateAll(items =>
      items.map(item => ({direction: item.dataset.wedge, label: item.textContent.trim(),
        shape: getComputedStyle(item).clipPath})))
    assert.deepEqual(controls.map(item => item.direction), ["up", "down", "left", "right"])
    assert.equal(await aperture.locator("canvas").count(), 1)

    await page.locator("#shell-regard-6").press("Enter")
    if (!await note.isVisible()) await canvas.press("i")
    const before = await state()
    assert.equal(before.address, "6")
    assert.equal(await note.locator(".shell-inscription").innerText(), "NINTH · FROM THE LINE")
    assert.equal(await note.locator("[data-note-title]").innerText(), "Standinging Landinging")
    const labelBefore = await note.locator("[data-sign]").innerText()
    await tap("#shell-ninth [data-sign]")
    const reciprocal = await state()
    assert.notEqual(reciprocal.side, before.side)
    await tap("#shell-ninth [data-return]")
    assert.deepEqual(await state(), before)
    assert.equal(await note.locator("[data-sign]").innerText(), labelBefore)

    await page.locator("#shell-wedging").press("Enter")
    const wedging = (await state()).sourceReview
    assert.equal(wedging.office, "wedging")
    await page.locator("[data-site-return]").press("Enter")
    assert.deepEqual(await state(), before)
    assert.equal(await main.getAttribute("data-standing"), standing)
    assert.deepEqual(errors, [])
    assert.deepEqual(mutations, [])

    witnesses.push({
      viewport: [width, height], touch_emulated: touch, build: expected, source_revision: packet.revision,
      single_canvas: true, controls, title: await note.locator(".shell-inscription").innerText(),
      from: {side: before.side, presentation_eye: before.nativeEye, cob: before.cob},
      reciprocal: {side: reciprocal.side, presentation_eye: reciprocal.nativeEye, cob: reciprocal.cob},
      native_seated_eye: packet.perch.groundward.eye, note_source: packet.perch.source,
      table: packet.things.table.origin, rail_level: packet.line.rail[3].point, rings: [packet.land.base, packet.land.top],
      wedging, exact_return: true, equal_standing: true, mutation_count: mutations.length, errors
    })
    await context.close()
  }
} finally {
  await browser.close()
}
console.log(JSON.stringify(witnesses, null, 2))
