import assert from "node:assert/strict"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const build = process.env.THIRTIETH_EXPECT_BUILD
const url = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4352/machine"
assert.match(build, /^[a-f0-9]{40}$/)
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const results = []
try {
  for (const [width, height] of [[1180, 920], [390, 844]]) {
    const touch = width === 390
    const page = await browser.newPage({viewport: {width, height}, hasTouch: touch})
    page.setDefaultTimeout(9000)
    const errors = []
    page.on("pageerror", error => errors.push(error.message))
    await page.goto(url)
    const aperture = page.locator(".phx-connected #at-rest-aperture[data-renderer=three][data-context-generation]")
    await aperture.waitFor()
    const root = page.locator("#at-rest")
    assert.equal(await root.getAttribute("data-build"), build)
    const initial = JSON.parse(await root.getAttribute("data-standing"))
    const act = element => touch ? element.tap() : element.click()
    await act(page.locator("#at-rest-things > summary"))
    await act(page.locator("#at-rest-choice-ninth-perch"))
    await page.locator('#at-rest-aperture[data-selected="ninth-perch"]').waitFor()
    const bearing = page.locator("#at-rest-out-bearing")
    const originalView = JSON.parse(await aperture.getAttribute("data-view"))
    await act(bearing)
    await page.waitForFunction(() => {
      const aperture = document.querySelector("#at-rest-aperture")
      if (aperture.dataset.outBearing !== "ninth-perch") return false
      const {eye} = JSON.parse(aperture.dataset.view)
      return Math.hypot(eye[0] - 3, eye[1] - 1.63, eye[2] + 3) < 1e-8
    })
    const seated = await page.evaluate(() => {
      const hook = document.querySelector("#at-rest-hook")
      const app = window.liveSocket.owner(hook).getHook(hook).appliance
      const selected = app.context.selected
      const mesh = app.meshes.get(selected.id).children.find(child => child.material.map)
      const viewport = app.canvas.getBoundingClientRect()
      const probe = app.camera.position.clone().fromArray(selected.origin).project(app.camera)
      return {
        front: mesh.material.map.image.width,
        texturePick: app.hitIds({
          clientX: viewport.left + (probe.x + 1) * viewport.width / 2,
          clientY: viewport.top + (1 - probe.y) * viewport.height / 2
        }),
        groundward: selected.groundward,
        EIGHTH: selected.registration.perch.eighth_reference,
        opticalPaths: app.comparisonPaths.length
      }
    })
    assert.equal(seated.front, 768)
    assert.ok(seated.texturePick.includes("ninth-perch"))
    assert.equal(seated.opticalPaths, 3)
    assert.deepEqual(seated.groundward, {folder: null, file: null})
    if (process.env.PSM_NINTH_SCREENSHOTS)
      await page.screenshot({path: `${process.env.PSM_NINTH_SCREENSHOTS}/${width}-seated.png`})
    await act(bearing)
    await page.waitForFunction(previous => {
      const el = document.querySelector("#at-rest-aperture")
      return !el.dataset.outBearing && JSON.stringify(JSON.parse(el.dataset.view)) === JSON.stringify(previous)
    }, originalView)
    await act(page.locator("#at-rest-ninth-measure"))
    const report = page.locator('#at-rest-ninth-report[data-mount="qualified"]')
    await report.waitFor()
    assert.match(await report.textContent(), /1 connected solid/)
    assert.deepEqual(JSON.parse(await root.getAttribute("data-standing")), initial)
    assert.deepEqual(errors, [])
    results.push({width, height, touch, standing: initial, seated,
      returned: true, manifold: await report.textContent()})
    await page.close()
  }
} finally {
  await browser.close()
}
console.log(JSON.stringify({build, results}, null, 2))
