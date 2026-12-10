import assert from "node:assert/strict"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const build = process.env.THIRTIETH_EXPECT_BUILD
const entrance = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4351/machine"
assert.match(build, /^[a-f0-9]{40}$/)
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const results = []
try {
  for (const [width, height] of [[1180, 920], [390, 844], [844, 390]]) {
    const page = await browser.newPage({viewport: {width, height}, hasTouch: width < 1000})
    const errors = []
    const events = []
    page.on("pageerror", error => errors.push(error.message))
    page.on("websocket", socket => socket.on("framesent", ({payload}) => {
      const frame = JSON.parse(payload.toString())
      if (frame[3] === "event") events.push(frame[4].event)
    }))
    assert.equal((await page.goto(entrance)).status(), 200)
    const aperture = page.locator(".phx-connected #at-rest-aperture[data-context-generation]")
    await aperture.waitFor()
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
    const standing = await page.locator("#at-rest").getAttribute("data-standing")
    const scene = JSON.parse(await page.locator("#at-rest-scene-source").getAttribute("data-scene"))
    const sources = Object.fromEntries(scene.things.map(thing => [thing.id, thing]))
    const {bodily} = sources["bodily-cob"].registration
    const {optical_comparison: optical} = sources.pointingable.registration
    const {waistband} = sources.waistband.registration
    const {pinning} = sources["prepared-pinning"].registration
    assert.deepEqual(bodily.feet.map(foot => foot.contact), [null, null, null, null])
    assert.deepEqual(bodily.a.slice(0, 2), [[6, 3, -2], [6, 4, -2]])
    assert.deepEqual(bodily.down.slice(0, 2), [[3, 0, -3], [3, 1, -3]])
    assert.ok(bodily.inverse_residual < 1e-10)
    assert.deepEqual(optical, [sources["bodily-cob"].origin, sources.pointingable.origin])
    assert.notDeepEqual(optical[0], sources.cob.origin)
    assert.deepEqual(waistband.seam.map(p => p[0]), [1, 5])
    assert.deepEqual(waistband.bar.map(p => p[0]), [1.8, 4.2])
    assert.deepEqual(pinning.half, [[3, 1, -3], [3, 1, -2.5]])
    assert.ok(Math.abs(pinning.radial_extent - Math.sqrt(2)) < 1e-10)
    assert.equal(pinning.chord.toFixed(9), "1.652716932")
    assert.deepEqual(pinning.stations, [0, 0.13, 0.26, 0.39])
    assert.ok(pinning.inverse_residual < 1e-10)
    await elect(page, "bodily-cob")
    const relation = page.locator("#at-rest-follow")
    const follows = []
    if (await relation.isVisible()) {
      await relation.click()
      await active(page, "pointingable")
      follows.push("bodily-cob → pointingable")
    } else await elect(page, "pointingable")
    const renderedOptical = await page.locator("#at-rest-hook").evaluate(el => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      const line = app.comparisonMesh.children[0]
      const starts = line.geometry.getAttribute("instanceStart")
      const ends = line.geometry.getAttribute("instanceEnd")
      return {points: [[starts.getX(0), starts.getY(0), starts.getZ(0)],
        [ends.getX(0), ends.getY(0), ends.getZ(0)]], opacity: line.material.opacity}
    })
    assert.equal(renderedOptical.opacity, 0.38)
    for (const [i, point] of renderedOptical.points.entries())
      assert.ok(Math.hypot(...point.map((value, j) => value - optical[i][j])) < 1e-6)
    await page.locator("#at-rest-retained [data-source='bodily-cob']").waitFor({state: "attached"})
    assert.match(await page.locator("#at-rest-office").textContent(), /carried COB mount.*remain open/)
    await elect(page, "waistband")
    if (await relation.isVisible()) {
      await relation.click()
      await active(page, "prepared-pinning")
      follows.push("waistband → prepared-pinning")
    } else await elect(page, "prepared-pinning")
    assert.match(await page.locator("#at-rest-office").textContent(), /LOCK ONE \/ RELATION TWO/)
    assert.match(await page.locator("#at-rest-registration").textContent(), /1.652716932/)
    if (await relation.isVisible()) {
      await relation.click()
      await active(page, "table")
      follows.push("prepared-pinning → table")
    } else await elect(page, "table")
    assert.equal(await page.locator("canvas").count(), 1)
    assert.equal(await page.locator("#at-rest").getAttribute("data-standing"), standing)
    assert.ok(events.every(event => ["at-rest-context", "at-rest-regard", "at-rest-follow", "at-rest-arrange"].includes(event)), events.join(", "))
    assert.deepEqual(errors, [])
    results.push({viewport: [width, height], follows, optical, renderedOptical, bodily, stations: pinning.stations,
      chord: pinning.chord, pinningResidual: pinning.inverse_residual, standing: JSON.parse(standing)})
    await page.close()
  }
} finally {
  await browser.close()
}
console.log(JSON.stringify({build, results}, null, 2))

async function active(page, address) {
  await page.locator(`#at-rest-current[data-source="${address}"]`).waitFor({state: "attached"})
}

async function elect(page, address) {
  await page.locator("#at-rest-things summary").press("Enter")
  await page.locator(`#at-rest-choice-${address}`).press("Enter")
  await active(page, address)
}
