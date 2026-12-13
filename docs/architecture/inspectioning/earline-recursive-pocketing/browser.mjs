import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"

const executable = "31ed0c90e4cab4352eebc813abe646a7154f5aad"
const geometry = "b4953629968702c9e07a7a1db1a5f37f847b26b29c78a46261069303cc6b4741"
const origin = process.env.EARLINE_BROWSER_ORIGIN ?? "http://127.0.0.1:4402"
assert.ok(["http://127.0.0.1:4402", "http://127.0.0.1:4449"].includes(origin))
assert.equal((await (await fetch(origin + "/machine/status")).text()).trim(), "PSM private appliance " + executable)

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT ?? "playwright")
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})

function stats(values) {
  const sorted = values.slice().sort((a, b) => a - b)
  assert.ok(sorted.length > 0)
  return {
    n: sorted.length, min: sorted[0], p50: sorted[Math.ceil(sorted.length * .5) - 1],
    p95: sorted[Math.ceil(sorted.length * .95) - 1], max: sorted.at(-1)
  }
}

const allowed = (event, value) => {
  const context = event === "at-rest-context" &&
    (Object.keys(value).length === 0 || (value.restore === "ninth-perch" &&
      Object.keys(value).every(key => ["restore", "source", "scope", "geometry_revision", "receiver_revision"].includes(key))))
  return context ||
    (event === "at-rest-conjoint" && ["elect", "A", "B", "return"].includes(value.action)) ||
    (event === "at-rest-native-basis" && value.chart === "A") ||
    (event === "at-rest-roundabout-read" && ["A", "B"].includes(value.chart))
}

async function course(browserContext, iterations, browserControls) {
  const blocked = []
  const frames = []
  const inflight = new Map()
  await browserContext.route("**/*", route => {
    const request = route.request()
    if (new URL(request.url()).origin === origin && ["GET", "HEAD"].includes(request.method())) {
      return route.continue()
    }
    blocked.push(request.method())
    return route.abort()
  })
  await browserContext.routeWebSocket("**/live/websocket*", socket => {
    const server = socket.connectToServer()
    socket.onMessage(value => {
      const frame = JSON.parse(String(value))
      const [, ref, , type, packet] = frame
      if (type === "event") {
        if (!allowed(packet.event, packet.value)) {
          blocked.push(packet.event)
          return
        }
        inflight.set(ref, {label: packet.event + (packet.value.action ? ":" + packet.value.action : ""),
          start: performance.now(), outgoingBytes: Buffer.byteLength(value)})
      }
      server.send(value)
    })
    server.onMessage(value => {
      const [, ref, , type] = JSON.parse(String(value))
      const sent = inflight.get(ref)
      if (type === "phx_reply" && sent) {
        inflight.delete(ref)
        frames.push({label: sent.label, roundTripMs: performance.now() - sent.start,
          outgoingBytes: sent.outgoingBytes, incomingBytes: Buffer.byteLength(value)})
      }
      socket.send(value)
    })
  })

  const page = await browserContext.newPage()
  page.setDefaultTimeout(15000)
  const cdp = await browserContext.newCDPSession(page)
  await cdp.send("Performance.enable")
  const started = performance.now()
  assert.equal((await page.goto(origin + "/machine/at-rest")).status(), 200)
  await page.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]").waitFor()
  const readyMs = performance.now() - started
  const hook = page.locator("#at-rest-hook")
  const panel = page.locator("#at-rest-conjoint")
  const summary = panel.locator(":scope > summary")
  const action = name => panel.locator(`[data-conjoint-action="${name}"]`)
  const select = () => hook.evaluate(el => {
    const app = window.liveSocket.owner(el).getHook(el).appliance
    app.sendPreference("at-rest-context", {restore: "ninth-perch", source: app.things.get("ninth-perch").source},
      reply => app.acceptReply(reply))
  })
  const snapshot = () => hook.evaluate(el => {
    const app = window.liveSocket.owner(el).getHook(el).appliance
    return new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(() => resolve({
      pose: JSON.parse(app.aperture.dataset.view), standing: app.context.standing,
      receiver: app.context.receiver_revision, geometry: app.context.geometry_revision
    }))))
  })
  const read = async chart => {
    await panel.and(page.locator(`[data-chart="${chart}"]`)).waitFor()
    return JSON.parse(await panel.locator("[data-conjoint-measures]").textContent())
  }
  const waitClosed = () => panel.and(page.locator(":not([open])")).waitFor()
  await select()
  await page.locator('#at-rest-aperture[data-selected="ninth-perch"]').waitFor()
  const before = await snapshot()
  assert.equal(before.geometry, geometry)
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"), executable)
  const rapid = await hook.evaluate(el => {
    const app = window.liveSocket.owner(el).getHook(el).appliance
    const request = (event, params) => new Promise(resolve => app.sendPreference(event, params, resolve))
    const common = {source: app.context.selected.source, revision: app.root.dataset.build}
    return request("at-rest-native-basis", {...common, chart: "A"}).then(async basis => {
      if (basis.refusal || !basis.token) throw Error(basis.refusal || "No native basis token")
      const results = await Promise.all(Array.from({length: 12}, (_, i) =>
        request("at-rest-roundabout-read", {...common, a: basis.token, chart: i % 2 === 0 ? "A" : "B"})))
      return results.map(result => ({chart: result.reading?.chart, stationCount: result.reading?.stations.length,
        sameFirst: result.reading?.stations[0].a, end: result.reading?.stations.at(-1).developed}))
    })
  })
  assert.ok(rapid.every((item, i) => item.stationCount === 145 && item.chart === (i % 2 === 0 ? "A" : "B")))
  assert.ok(rapid.every(item => JSON.stringify(item.sameFirst) === JSON.stringify(rapid[0].sameFirst) && item.end === rapid[0].end))
  assert.deepEqual(await snapshot(), before)

  for (let i = 0; i <= iterations; i++) {
    await summary.press("Enter")
    const a = await read("A")
    await action("B").press("Enter")
    const b = await read("B")
    assert.deepEqual(a.groundward, b.groundward)
    assert.deepEqual(a.material, b.material)
    await action("A").press("Enter")
    assert.deepEqual(await read("A"), a)
    await action("return").press("Enter")
    await waitClosed()
    if (i === 0) {
      assert.deepEqual(await snapshot(), before)
      for (const entry of frames.filter(item => item.label.startsWith("at-rest-conjoint"))) entry.warmup = true
    }
  }

  let pivots = null
  let exactEntryUnderDelay = null
  let staleAfterClose = null
  let reloadReelection = null

  if (browserControls) {
    const framesBeforePivot = frames.length
    const canvas = page.locator("#at-rest-canvas")
    const enteringPivot = await snapshot()
    const pivotStart = performance.now()
    for (let i = 0; i < 24; i++) await canvas.press("ArrowRight")
    const pivoted = await snapshot()
    const pivotMs = performance.now() - pivotStart
    assert.notDeepEqual(pivoted.pose, enteringPivot.pose)
    assert.deepEqual(pivoted.standing, enteringPivot.standing)
    pivots = {keys: 24, wallMs: pivotMs, measuredReadReplies: frames.length - framesBeforePivot}

    const postpone = () => hook.evaluate(el => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      const original = app.sendPreference.bind(app)
      app.sendPreference = (event, data, reply) => original(event, data, result => {
        if (event === "at-rest-conjoint" && data.action === "elect") {
          window.releaseEarline = () => {
            delete window.releaseEarline
            app.sendPreference = original
            reply(result)
          }
        } else reply(result)
      })
    })
    const waitReply = () => page.waitForFunction(() => typeof window.releaseEarline === "function")
    const release = () => page.evaluate(() => window.releaseEarline())

    await postpone()
    await summary.press("Enter")
    await waitReply()
    await canvas.press("ArrowRight")
    const pending = await snapshot()
    assert.notDeepEqual(pending.pose, pivoted.pose)
    await release()
    await read("A")
    await action("B").press("Enter")
    await read("B")
    await action("return").press("Enter")
    await waitClosed()
    assert.deepEqual(await snapshot(), pivoted)
    assert.equal(await summary.evaluate(node => document.activeElement === node), true)
    exactEntryUnderDelay = true

    await postpone()
    await summary.press("Enter")
    await waitReply()
    await summary.press("Escape")
    await waitClosed()
    await release()
    assert.deepEqual(await snapshot(), pivoted)
    assert.equal(await panel.getAttribute("data-chart"), null)
    staleAfterClose = true

    await page.reload()
    await page.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]").waitFor()
    await select()
    await page.locator('#at-rest-aperture[data-selected="ninth-perch"]').waitFor()
    const renewed = await snapshot()
    assert.deepEqual(renewed.standing, before.standing)
    assert.equal(renewed.geometry, before.geometry)
    await summary.press("Enter")
    await read("A")
    await action("return").press("Enter")
    await waitClosed()
    assert.deepEqual(await snapshot(), renewed)
    reloadReelection = true
  }

  assert.deepEqual(blocked, [])
  const resources = await page.evaluate(() => {
    const entries = performance.getEntriesByType("resource")
    const navigation = performance.getEntriesByType("navigation")[0]
    const js = entries.find(row => new URL(row.name).pathname.endsWith("/app.js"))
    return {htmlEncodedBytes: navigation.encodedBodySize, jsEncodedBytes: js?.encodedBodySize ?? null,
      jsDecodedBytes: js?.decodedBodySize ?? null, domNodes: document.querySelectorAll("*").length}
  })
  const {metrics} = await cdp.send("Performance.getMetrics")
  const samples = frames.filter(sample => !sample.warmup)
  const timings = Object.fromEntries([...new Set(samples.map(row => row.label))].map(label => {
    const rows = samples.filter(row => row.label === label)
    return [label, {roundTripMs: stats(rows.map(row => row.roundTripMs)),
      outgoingBytes: stats(rows.map(row => row.outgoingBytes)), incomingBytes: stats(rows.map(row => row.incomingBytes))}]
  }))
  return {readyMs, resources, jsHeapUsedBytes: metrics.find(metric => metric.name === "JSHeapUsedSize").value,
    timings, roundaboutDeterministic: true, exactEntryUnderDelay, staleAfterClose, reloadReelection, pivots}
}

try {
  const context = options => browser.newContext({viewport: {width: 1280, height: 920}, reducedMotion: "reduce", ...options})
  const use = async (options, count, tests) => {
    const isolated = await context(options)
    try { return await course(isolated, count, tests) }
    finally { await isolated.close() }
  }
  const desktop = await use({}, 20, true)
  const mobile = await use({viewport: {width: 390, height: 844}, hasTouch: true}, 8, false)
  const parallel = origin.endsWith(":4449") ?
    await Promise.all(Array.from({length: 4}, () => use({}, 4, false))) : []
  await writeFile(process.argv[2], JSON.stringify({executable, geometry, origin, desktop, mobile, parallel}, null, 2) + "\n")
} finally { await browser.close() }
