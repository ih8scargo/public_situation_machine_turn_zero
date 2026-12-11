import assert from "node:assert/strict"
import {setTimeout as delay} from "node:timers/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-gl=angle", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const profiles = [
  {name: "accepted", url: process.env.PSM_ACCEPTED_URL || "http://127.0.0.1:4390/machine/at-rest",
    build: "98d4c1040a9bc1f0f9d188003b0faec6ee75e169"},
  {name: "refused", url: process.env.PSM_REFUSED_URL || "http://127.0.0.1:4395/machine/at-rest",
    build: "53fc04ae97d31b9e7d5eae0c8f17245815d47520"}
]
const viewports = [[1280, 900, false], [390, 844, true], [844, 390, true]]
const int = n => Math.round(n)
const q = (samples, fraction) => {
  const sorted = [...samples].sort((a, b) => a - b)
  return sorted.length ? Math.round(sorted[Math.ceil(fraction * sorted.length) - 1] * 10) / 10 : null
}

function instrument() {
  let run
  let lastFrame
  let movesSinceFrame = 0
  const pending = []
  requestAnimationFrame(function sample(now) {
    if (run) {
      if (lastFrame !== undefined) run.frames.push(now - lastFrame)
      if (movesSinceFrame) run.movesPerFrame.push(movesSinceFrame)
      movesSinceFrame = 0
      for (const t of pending) run.inputToFollowingFrame.push(performance.now() - t)
      pending.length = 0
    }
    lastFrame = now
    requestAnimationFrame(sample)
  })
  const state = () => ({frames: [], movesPerFrame: [], inputToFollowingFrame: [], pointer: [],
    events: 0, witnessWrites: 0, draws: 0, lastInput: null, firstPresentedInput: []})
  window.psmPerf = {
    start: () => {run = state(); lastFrame = undefined; movesSinceFrame = 0; pending.length = 0},
    stop: () => {const summary = run; run = undefined; return summary}
  }
  document.addEventListener("pointermove", event => {
    if (!run || !event.isTrusted || event.buttons !== 1) return
    run.events++
    movesSinceFrame++
    run.pointer.push(event.timeStamp)
    run.lastInput = performance.now()
    pending.push(run.lastInput)
  }, true)
  new MutationObserver(records => {
    if (!run) return
    run.witnessWrites += records.length
    if (run.lastInput !== null && records.length && records.some(record => record.target.id === "shell-aperture")) {
      run.firstPresentedInput.push(performance.now() - run.lastInput)
      run.lastInput = null
    }
  }).observe(document, {subtree: true, attributes: true, attributeFilter: ["data-witness"]})
  for (const k of ["drawArrays", "drawElements", "drawArraysInstanced", "drawElementsInstanced"]) {
    const native = WebGL2RenderingContext.prototype[k]
    if (native) WebGL2RenderingContext.prototype[k] = function (...args) {
      if (run) run.draws++
      return native.apply(this, args)
    }
  }
}

async function measure(spec, viewport, repetition) {
  const [width, height, touch] = viewport
  const context = await browser.newContext({viewport: {width, height}, hasTouch: touch})
  const page = await context.newPage()
  page.setDefaultTimeout(10000)
  const cdp = await context.newCDPSession(page)
  await cdp.send("Performance.enable")
  await page.addInitScript(instrument)
  const failures = [], mutations = []
  page.on("pageerror", error => failures.push(error.message))
  page.on("request", request => { if (!["GET", "HEAD"].includes(request.method())) mutations.push(request.method()) })
  page.on("websocket", socket => socket.on("framesent", frame => {
    if (String(frame.payload).includes('"event"')) mutations.push("LiveView event")
  }))
  await page.goto(spec.url)
  await page.waitForFunction(() => document.querySelector("#shell-aperture")?.dataset.witness)
  const main = page.locator("#appliance-shell")
  assert.equal(await main.getAttribute("data-build"), spec.build)
  const standing = await main.getAttribute("data-standing")
  const aperture = page.locator("#shell-aperture")
  const witness = () => aperture.evaluate(element => JSON.parse(element.dataset.witness))
  const canv = page.locator("#shell-theatre")
  await page.locator("#shell-regard-3").press("Enter")
  const panel = page.locator("#shell-ninth")
  if (!await panel.isVisible()) await canv.press("i")
  assert.equal((await witness()).address, "3")
  await delay(180)
  const before = await witness()
  const nav = await page.evaluate(() => {
    const e = performance.getEntriesByType("navigation")[0]
    return {html_ms: e.responseEnd, dom_content_ms: e.domContentLoadedEventEnd,
      transfer_bytes: e.transferSize, square: document.querySelector("#shell-recess").getBoundingClientRect().width}
  })
  const from = await page.evaluate(() => {
    const canvas = document.querySelector("#shell-theatre")
    const rect = canvas.getBoundingClientRect()
    for (const y of [.42, .52, .62, .36, .66]) {
      for (const x of [.22, .26, .29, .33]) {
        const start = [Math.round(rect.left + rect.width * x), Math.round(rect.top + rect.height * y)]
        if ([0, 36, 72].every(dx => document.elementFromPoint(start[0] + dx, start[1]) === canvas)) return start
      }
    }
    return null
  })
  assert.ok(from, "No clear native drag path with note open")
  const touchPoint = (x, y) => [{x, y, id: 1}]
  const start = async (x,y) => touch ? cdp.send("Input.dispatchTouchEvent",{type:"touchStart",touchPoints:touchPoint(x,y)}) :
    page.mouse.move(x,y).then(() => page.mouse.down())
  const move = async (x,y) => touch ? cdp.send("Input.dispatchTouchEvent",{type:"touchMove",touchPoints:touchPoint(x,y)}) :
    page.mouse.move(x,y)
  const end = async () => touch ? cdp.send("Input.dispatchTouchEvent",{type:"touchEnd",touchPoints:[]}) : page.mouse.up()
  const metric = async () => Object.fromEntries((await cdp.send("Performance.getMetrics")).metrics.map(m => [m.name,m.value]))
  const stats = []
  const expectedContact = touch ? "CDP touch" : "mouse"
  for (const trial of [0, 1, 2]) {
    const pre = await metric()
    await page.evaluate(() => window.psmPerf.start())
    const t0 = performance.now()
    let sent = 0
    await start(...from)
    for (let i = 1; i <= 24; i++) {
      const x = from[0] + i * 3
      const y = from[1] + int(5 * Math.sin(i * Math.PI / 24))
      await move(x, y)
      sent++
      await delay(13)
    }
    await end()
    // Stop promptly so fewer cheap idle frames enter the gesture distribution.
    const raw = await page.evaluate(() => window.psmPerf.stop())
    const elapsed = performance.now() - t0
    const post = await metric()
    const after = await witness()
    assert.equal(after.address, before.address)
    assert.notDeepEqual(after.view, before.view, "The comparison must actually pivot")
    assert.ok(raw.events > 5 && raw.witnessWrites > 5 && raw.draws > 0)
    stats.push({trial, elapsed_ms: Math.round(elapsed), sent, events: raw.events, redraws: raw.witnessWrites, gpu_calls: raw.draws,
      frame_samples: raw.frames.length, frame_ms_p50: q(raw.frames, .5), frame_ms_p95: q(raw.frames, .95),
      frames_over_33ms: raw.frames.filter(v => v > 33.4).length,
      input_to_next_raf_ms_p50: q(raw.inputToFollowingFrame, .5),
      input_to_next_raf_ms_p95: q(raw.inputToFollowingFrame, .95),
      input_to_witness_ms_p95: q(raw.firstPresentedInput, .95),
      style_recalculations: post.RecalcStyleCount - pre.RecalcStyleCount,
      layouts: post.LayoutCount - pre.LayoutCount,
      style_ms: Math.round((post.RecalcStyleDuration - pre.RecalcStyleDuration) * 1000),
      layout_ms: Math.round((post.LayoutDuration - pre.LayoutDuration) * 1000)})
    await canv.press("Escape")
    assert.deepEqual((await witness()).view, before.view)
    await delay(110)
  }
  assert.equal(await main.getAttribute("data-standing"), standing)
  assert.deepEqual(mutations, [])
  assert.deepEqual(failures, [])
  const noHold = !before.purchase
  const summary = {profile: spec.name, build: spec.build, viewport, repetition, input: expectedContact,
    navigation: nav, start: from, noHold, zeroMutations: true, stats}
  await context.close()
  return summary
}

const results = []
try {
  for (const viewport of viewports) {
    for (const repetition of [1, 2]) {
      for (const spec of repetition === 1 ? profiles : [...profiles].reverse()) {
        results.push(await measure(spec, viewport, repetition))
        process.stderr.write(`Finished ${spec.name} ${viewport[0]}x${viewport[1]} pass ${repetition}\n`)
      }
    }
  }
} finally {
  await browser.close()
}
console.log(JSON.stringify({engine: browser.version(), renderer: "Chromium ANGLE SwiftShader",
  note: "Same 72px oblique canvas pivot with THREE and NINTH open. No native events or writes. Following rAF is a sampling proxy.",
  results}, null, 2))
