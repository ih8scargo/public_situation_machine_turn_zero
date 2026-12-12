import assert from "node:assert/strict"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const targets = [
  {port: 4397, build: "3539f577e3732a7156b758e42cd6965e115ea525"},
  {port: 4398, build: "29bc8b90bd4423037b66eda384acda5275f75f7d"}
]
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const results = []

try {
  for (const {port, build} of targets) {
    const page = await browser.newPage({viewport: {width: 844, height: 390}, hasTouch: true})
    const events = [], writes = [], errors = []
    page.on("pageerror", error => errors.push(error.message))
    page.on("request", req => { if (!["GET", "HEAD"].includes(req.method())) writes.push(req.method()) })
    page.on("websocket", ws => ws.on("framesent", ({payload}) => {
      const [,,, kind, message] = JSON.parse(payload.toString())
      if (kind === "event") events.push(message.event)
    }))

    const route = "http://127.0.0.1:" + port + "/machine/at-rest"
    await page.goto(route)
    const root = page.locator("#shell-aperture")
    await page.locator("#shell-aperture[data-witness]").waitFor()
    const canvas = page.locator("#shell-theatre")
    const machine = page.locator("#appliance-shell")
    const read = () => root.getAttribute("data-witness").then(JSON.parse)
    const standing = await machine.getAttribute("data-standing")
    const source = await root.getAttribute("data-source")
    assert.equal(await machine.getAttribute("data-build"), build)
    const entry = await read()

    await canvas.press("PageUp")
    const range = await read()
    assert.equal(range.stageOne.advance, null)
    assert.equal(range.stageOne.leg, null)
    assert.ok(range.view.range < entry.view.range)
    await canvas.press("Home")
    assert.deepEqual(await read(), entry)

    const reciprocal = page.locator("#shell-reciprocal")
    await reciprocal.tap()
    const b = await read()
    assert.equal(b.side, "B")
    const yawDelta = b.view.yaw - entry.view.yaw
    assert.ok(Math.abs(Math.abs(Math.atan2(Math.sin(yawDelta), Math.cos(yawDelta))) - Math.PI) < 1e-12)
    assert.deepEqual(b.view.center, entry.view.center)
    await canvas.press("Home")
    assert.deepEqual(await read(), entry)

    const letters = {}
    if (port === 4398) {
      const ask = payload => root.evaluate((el, data) => new Promise(resolve =>
        window.liveSocket.owner(el).getHook(el).pushEvent("at-rest-primitive-read", data, resolve)), payload)
      const exact = {revision: build, geometry_revision: entry.revision, id: "inscription-letter-18", chart: "A"}
      const a = (await ask(exact)).registration
      const b = (await ask({...exact, chart: "B"})).registration
      assert.equal(a.digest, b.digest)
      assert.equal(a.id, exact.id)
      assert.equal(a.consequential.approved_by_this_read, false)
      letters.digest = a.digest
      letters.staleBuild = (await ask({...exact, revision: "stale"})).refusal
      letters.staleGeometry = (await ask({...exact, geometry_revision: "stale"})).refusal
      assert.equal(letters.staleBuild, "stale_revision")
      assert.equal(letters.staleGeometry, "stale_geometry_revision")
      assert.deepEqual(events, Array(4).fill("at-rest-primitive-read"))
    } else {
      assert.deepEqual(events, [])
    }
    assert.equal(await machine.getAttribute("data-standing"), standing)
    assert.equal(await root.getAttribute("data-source"), source)
    assert.deepEqual(errors, [])
    assert.deepEqual(writes, [])
    results.push({build, route, viewport: [844, 390], touch: true, geometry: entry.revision,
      pageUpRange: [entry.view.range, range.view.range], directedAdvance: false,
      reciprocalDegrees: Math.abs(yawDelta) * 180 / Math.PI,
      cameraFocusHeld: true, exactReturn: true, letters, events, writes})
    await page.close()
  }
} finally {
  await browser.close()
}

console.log(JSON.stringify(results, null, 2))
