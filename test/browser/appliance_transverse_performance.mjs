import assert from "node:assert/strict"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const build = process.env.THIRTIETH_EXPECT_BUILD
assert.match(build, /^[a-f0-9]{40}$/)
const targets = [
  {office: process.env.PSM_ECONOMY_BASELINE ? "Exact baseline" : "Stage ONE",
    url: process.env.PSM_ECONOMY_BASELINE || "http://127.0.0.1:4397/machine/at-rest",
    build: process.env.PSM_ECONOMY_BASELINE_BUILD || "3539f577e3732a7156b758e42cd6965e115ea525"},
  {office: "Transverse", url: process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4398/machine/at-rest", build}
]
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const matched = []
let baseline

try {
  for (const target of targets) {
    const page = await browser.newPage({viewport: {width: 1280, height: 900}})
    page.setDefaultTimeout(12000)
    const errors = [], writes = []
    page.on("pageerror", error => errors.push(error.message))
    page.on("request", request => {
      if (!["GET", "HEAD", "OPTIONS"].includes(request.method())) writes.push(request.method())
    })
    const started = performance.now()
    const response = await page.goto(target.url)
    await page.locator("#shell-aperture[data-witness]").waitFor()
    const root = page.locator("#shell-aperture")
    const mountedMs = performance.now() - started
    const available = [
      ["#shell-stage-begin", "#shell-stage-sign"],
      ["#shell-traversaling-seat", "#shell-circuit-sign"],
      ["#shell-regard-0", "#shell-ninth"]
    ]
    const [firstButton, firstSign] = available[await root.evaluate(root =>
      root.querySelector("#shell-stage-begin") ? 0 : root.querySelector("#shell-traversaling-seat") ? 1 : 2)]
    const electedAt = performance.now()
    await page.locator(firstButton).click()
    await page.locator(firstSign).waitFor()
    const firstSignMs = performance.now() - electedAt
    if (await page.locator("#shell-shake-off").isVisible()) await page.locator("#shell-shake-off").click()
    else await page.locator(firstButton).click()
    assert.equal(await page.locator("#appliance-shell").getAttribute("data-build"), target.build)
    const manifest = await root.getAttribute("data-primitive-registration").then(JSON.parse)
    const geometry = manifest.geometry_revision
    const standing = () => page.locator("#appliance-shell").getAttribute("data-standing")
    const readback = await standing()
    const source = await root.getAttribute("data-source")
    const query = (id, chart = "B", generation = geometry) => root.evaluate((element, params) =>
      new Promise(resolve => {
        const started = performance.now()
        window.liveSocket.owner(element).getHook(element).pushEvent("at-rest-primitive-read", params, result => {
          resolve({result, elapsedMs: performance.now() - started, bytes: new TextEncoder().encode(JSON.stringify(result)).length})
        })
      }), {id, chart, geometry_revision: generation, revision: target.build})

    const ids = (await query("G07")).result.registration.geometry.cages.map(row => row.id)
    assert.equal(ids.length, 25)
    const digests = []
    for (const id of ids) {
      const {result} = await query(id)
      digests.push([id, result.registration.digest])
    }
    const {result: invalid} = await query("inscription-letter-26")
    assert.equal(invalid.refusal, "unregistered_letter")
    const repeated = []
    for (let index = 0; index < 12; index++) {
      const {result, ...measurement} = await query(ids[12])
      assert.equal(result.registration.digest, digests[12][1])
      repeated.push(measurement)
    }

    const witness = await root.getAttribute("data-witness")
    const reconnectStarted = performance.now()
    await page.evaluate(() => window.liveSocket.disconnect())
    await page.waitForFunction(() => !window.liveSocket.isConnected())
    await page.evaluate(() => window.liveSocket.connect())
    await page.waitForFunction(() => {
      const element = document.querySelector("#shell-aperture")
      if (!element) return false
      const view = window.liveSocket.owner(element)
      return view?.isConnected() && !view.isJoinPending()
    })
    const reconnectMs = performance.now() - reconnectStarted
    const {result: afterReconnect} = await query(ids[12])
    assert.equal(afterReconnect.registration.digest, digests[12][1])
    assert.equal(afterReconnect.registration.held_here.turn, 0)
    assert.equal(await standing(), readback)
    assert.equal(await root.getAttribute("data-source"), source)

    if (baseline) {
      assert.equal(await root.getAttribute("data-witness"), witness)
      assert.deepEqual(digests, baseline.digests)
      assert.equal(geometry, baseline.geometry)
      const {result: stale} = await query(ids[12], "B", "simulated-other-geometry")
      assert.deepEqual(stale, {refusal: "stale_geometry_revision"})
      const circuitReply = await root.evaluate(el => new Promise(resolve => {
        const contract = JSON.parse(el.dataset.circuitRegistration)
        window.liveSocket.owner(el).getHook(el).pushEvent("at-rest-circuit-read", {
          office: "seat", id: contract.seat.id, source: contract.seat.source,
          revision: contract.revision, geometry_revision: contract.geometry_revision, chart: "A"
        }, resolve)
      }))
      assert.equal(circuitReply.reading.id, "seat")
      assert.equal(circuitReply.reading.geometry_revision, geometry)
    } else baseline = {digests, geometry}
    assert.deepEqual(writes, [])
    assert.deepEqual(errors, [])
    matched.push({office: target.office, build: target.build, geometry, htmlBytes: (await response.body()).length,
      sourceBytes: Buffer.byteLength(source), mountedMs, firstSignMs, reconnectMs, repeated,
      exactCages: digests, invalid: invalid.refusal, reconnectExact: true,
      staleGeometryRefused: target === targets[1]})
    await page.close()
  }
} finally {
  await browser.close()
}
process.stdout.write(JSON.stringify({workload: "twelve sequential middle Letter reads after 25 exact digest reads",
  viewports: [1280, 900], read_sockets: matched}, null, 2) + "\n")
