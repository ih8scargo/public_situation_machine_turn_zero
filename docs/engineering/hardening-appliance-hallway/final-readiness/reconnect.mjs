import assert from "node:assert/strict"
import {performance} from "node:perf_hooks"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const target = process.env.PSM_READINESS_URL || "http://127.0.0.1:4393/machine/at-rest"
const expected = "e4689bf194f2a41eee4b5bca82de1af5f89198d4"
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox","--use-gl=angle","--use-angle=swiftshader","--enable-unsafe-swiftshader"]})
const client = await browser.newContext({viewport: {width: 1280, height: 900}})
let blackout = false
const active = new Set(), starts = [], writes = [], events = [], pageErrors = []
await client.routeWebSocket(/\/live\/websocket/, route => {
  starts.push({duringOutage: blackout, at: performance.now()})
  if (blackout) {
    route.close()
    return
  }
  const server = route.connectToServer()
  active.add(route)
  route.onClose(() => {
    active.delete(route)
    server.close()
  })
  server.onClose(() => {
    active.delete(route)
    route.close()
  })
})

const snapshot = async page => page.locator("#shell-aperture").evaluate(el => {
  const {view, purchase, presentation, revision} = JSON.parse(el.dataset.witness)
  return {view, purchase, presentation, revision, standing: el.closest("main").dataset.standing}
})
try {
  const pages = await Promise.all([client.newPage(), client.newPage()])
  for (const page of pages) {
    page.on("pageerror", error => pageErrors.push(error.message))
    page.on("request", request => {
      if (!["GET","HEAD"].includes(request.method())) writes.push(request.method())
    })
    page.on("websocket", socket => socket.on("framesent", frame => {
      if (String(frame.payload).includes('"event"')) events.push("LiveView event")
    }))
  }
  const first = performance.now()
  const ready = await Promise.all(pages.map(async page => {
    await page.goto(target)
    await page.waitForFunction(() => document.querySelector("#shell-aperture")?.dataset.witness &&
      window.liveSocket?.isConnected())
    assert.equal(await page.locator("#appliance-shell").getAttribute("data-build"), expected)
    await page.locator("#shell-cob").press("Enter")
    await page.locator("#shell-presentation-grip").press("ArrowUp")
    return Math.round(performance.now() - first)
  }))
  assert.equal(active.size, 2)
  const before = await Promise.all(pages.map(snapshot))
  assert.ok(before.every(s => s.purchase && s.presentation.offset[1] === -24))
  blackout = true
  const onset = performance.now()
  for (const socket of active) socket.close()
  await Promise.all(pages.map(page => page.waitForFunction(() => !window.liveSocket.isConnected())))
  await new Promise(resolve => setTimeout(resolve, 900))
  const duringAttempts = starts.filter(x => x.duringOutage).length
  assert.ok(duringAttempts)
  blackout = false
  const released = performance.now()
  const recovered = await Promise.all(pages.map(async page => {
    await page.waitForFunction(() => window.liveSocket.isConnected() &&
      !document.querySelector("#appliance-shell")?.classList.contains("phx-disconnected"))
    return Math.round(performance.now() - released)
  }))
  const after = await Promise.all(pages.map(snapshot))
  assert.deepEqual(after, before)
  assert.equal(active.size, 2)
  assert.deepEqual(writes, [])
  assert.deepEqual(events, [])
  assert.deepEqual(pageErrors, [])
  console.log(JSON.stringify({build: expected, clients: 2, startToBrowserReadyMs: ready,
    injectedBrowserTransportOutageMs: Math.round(released-onset), failedHandshakeAttempts: duringAttempts,
    reconnectedAfterRestoringTransportMs: recovered, activeSocketsAfter: active.size,
    exactLocalRegardHoldOffsetAndStanding: true, writes, events, pageErrors}, null, 2))
} finally {
  await browser.close()
}
