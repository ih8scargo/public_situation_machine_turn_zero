import assert from "node:assert/strict"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const build = process.env.THIRTIETH_EXPECT_BUILD
const entrance = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4351/machine"
assert.match(build, /^[a-f0-9]{40}$/)
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const results = []
try {
  for (const [width, height] of [[1180, 920], [390, 844]]) {
    const page = await browser.newPage({viewport: {width, height}, hasTouch: width < 1000})
    const errors = []
    page.on("pageerror", error => errors.push(error.message))
    assert.equal((await page.goto(entrance)).status(), 200)
    await page.locator(".phx-connected #at-rest-aperture[data-context-generation]").waitFor()
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
    const standing = await page.locator("#at-rest").getAttribute("data-standing")
    const scene = JSON.parse(await page.locator("#at-rest-scene-source").getAttribute("data-scene"))
    const {coupon} = scene.things.find(thing => thing.id === "seat-axle").registration
    assert.deepEqual(coupon.axial_interval, [0.12, 0.16])
    assert.ok(coupon.inverse_residual < 1e-10)
    await page.locator("#at-rest-things summary").press("Enter")
    await page.locator("#at-rest-choice-seat-axle").press("Enter")
    const sign = page.locator('#at-rest-current[data-source="seat-axle"]')
    await sign.waitFor({state: "attached"})
    if (!await sign.isVisible()) await page.locator("#at-rest-isolate[aria-pressed=false]").click()
    await sign.waitFor({timeout: 6500})
    const binary = page.waitForResponse(response => new URL(response.url()).pathname.endsWith(".wasm"))
    await page.locator("#at-rest-coupon").click()
    const response = await binary
    assert.equal(response.status(), 200)
    assert.match(response.headers()["content-type"], /application\/wasm/)
    const report = page.locator("#at-rest-coupon-report")
    await page.waitForFunction(() => /Open mesh refused/.test(document.querySelector("#at-rest-coupon-report").textContent))
    const reading = await report.textContent()
    assert.match(reading, /centered: positive clearance, margin 0\.04, volume 0/)
    assert.match(reading, /rotated: positive clearance, margin 0\.015/)
    assert.match(reading, /boundary: boundary contact, margin 0, volume 0/)
    assert.match(reading, /displaced: positive-volume interference.*9\.420e-7/)
    assert.match(reading, /Mounted load path remains open/)
    const paper = await page.locator("#at-rest-coupon-paper").getAttribute("src")
    assert.match(paper, /^data:image\/png;base64,/)
    assert.equal(await page.locator("canvas").count(), 1)
    assert.equal(await page.locator("#at-rest").getAttribute("data-standing"), standing)
    assert.deepEqual(errors, [])
    results.push({viewport: [width, height], reading, wasm: new URL(response.url()).pathname,
      paperBytes: Buffer.from(paper.split(",")[1], "base64").length,
      inverseResidual: coupon.inverse_residual, standing: JSON.parse(standing)})
    await page.close()
  }
} finally {
  await browser.close()
}
console.log(JSON.stringify({build, results}, null, 2))
