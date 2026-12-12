import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const profiles = [
  {label: process.env.PSM_COMPARISON_BUILD ? "BASELINE" : "ZERO",
    url: process.env.PSM_ZERO_URL || "http://127.0.0.1:4396/machine/at-rest",
    build: process.env.PSM_COMPARISON_BUILD || "e3d22bf97811f74f8a0b211cb84d28022f126050"},
  {label: "ONE", url: process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4397/machine/at-rest",
    build: process.env.THIRTIETH_EXPECT_BUILD}
]
assert.match(profiles[1].build, /^[a-f0-9]{40}$/)
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const sizes = [[1280, 900, false], [390, 844, true], [844, 390, true]]
const cases = []
const trials = Number(process.env.PSM_POINTER_TRIALS ?? 3)
assert.ok(Number.isInteger(trials) && trials >= 3 && trials <= 12)
const near = (value, expected) => assert.ok(Math.abs(value - expected) < 1e-10,
  `${value} differs from ${expected}`)

function instrument() {
  let measured
  let lastFrame
  document.addEventListener("pointerdown", event => {
    window.stageOnePointer = {id: event.pointerId, type: event.pointerType}
  }, true)
  document.addEventListener("pointermove", event => {
    if (measured && event.buttons === 1) measured.moves++
  }, true)
  const native = WebGL2RenderingContext.prototype.drawElements
  WebGL2RenderingContext.prototype.drawElements = function (...args) {
    if (measured) measured.draws++
    return native.apply(this, args)
  }
  new MutationObserver(records => {
    if (measured) measured.updates += records.length
  }).observe(document, {subtree: true, attributes: true, attributeFilter: ["data-witness"]})
  requestAnimationFrame(function next(now) {
    if (measured) {
      measured.frames++
      if (lastFrame !== undefined) measured.frameMs.push(now - lastFrame)
      lastFrame = now
    }
    requestAnimationFrame(next)
  })
  window.stageOneMeasure = {
    start() {
      lastFrame = undefined
      measured = {moves: 0, updates: 0, draws: 0, frames: 0, frameMs: []}
    },
    stop() { const result = measured; measured = undefined; return result }
  }
}

try {
  for (const [width, height, touch] of sizes) {
    for (const profile of profiles) {
      const page = await browser.newPage({viewport: {width, height}, hasTouch: touch})
      const cdp = await page.context().newCDPSession(page)
      await cdp.send("Performance.enable")
      await page.addInitScript(instrument)
      const errors = []
      page.on("pageerror", error => errors.push(error.message))
      await page.goto(profile.url)
      const root = page.locator("#shell-aperture[data-witness]")
      await root.waitFor()
      assert.equal(await page.locator("#appliance-shell").getAttribute("data-build"), profile.build)
      const canvas = root.locator("canvas")
      const witness = () => root.getAttribute("data-witness").then(JSON.parse)
      const start = await canvas.evaluate(element => {
        const box = element.getBoundingClientRect()
        const hook = window.liveSocket.owner(element.closest("#shell-aperture")).getHook(element.closest("#shell-aperture"))
        for (const y of [.25, .35, .52, .61]) {
          for (const x of [.18, .24, .30, .37]) {
            const point = {x: Math.round(box.left + box.width*x), y: Math.round(box.top + box.height*y)}
            if (document.elementFromPoint(point.x, point.y) === element &&
                !hook.theatre.purchaseAt({clientX: point.x, clientY: point.y, pointerType: "mouse"})) return point
          }
        }
        return null
      })
      assert.ok(start, "A clear canvas contact with no native Rail hold is required")
      const metrics = async () => Object.fromEntries((await cdp.send("Performance.getMetrics"))
        .metrics.map(metric => [metric.name, metric.value]))
      const measures = []
      for (let trial = 0; trial < trials; trial++) {
        const canceled = trial >= Math.ceil(trials / 2)
        const before = await witness()
        const canvasRect = await canvas.boundingBox()
        assert.equal(before.purchase, null)
        const time0 = await metrics()
        if (touch) await cdp.send("Input.dispatchTouchEvent", {type: "touchStart", touchPoints: [start]})
        else {
          await page.mouse.move(start.x, start.y)
          await page.mouse.down()
        }
        const result = await canvas.evaluate(async (node, from) => {
          window.stageOneMeasure.start()
          const started = performance.now()
          const pointer = window.stageOnePointer
          for (let step = 1; step <= 12; step++) {
            node.dispatchEvent(new PointerEvent("pointermove", {
              bubbles: true, button: -1, buttons: 1, isPrimary: true,
              pointerId: pointer.id, pointerType: pointer.type,
              clientX: from.x + step * 6, clientY: from.y + Math.round(step * .5)
            }))
          }
          await new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve)))
          return {...window.stageOneMeasure.stop(), elapsedMs: performance.now() - started}
        }, start)
        const time1 = await metrics()
        assert.equal(result.moves, 12)
        assert.ok(result.draws > 0)
        assert.ok(result.updates > 0)
        if (profile.label === "ONE") assert.equal(result.updates, 1)
        const after = await witness()
        near(after.view.yaw - before.view.yaw, -72 / canvasRect.width * 2 * Math.PI)
        near(after.view.elevation - before.view.elevation, 6 / canvasRect.height * Math.PI)
        if (canceled && touch) {
          await cdp.send("Input.dispatchTouchEvent", {type: "touchCancel", touchPoints: []})
        } else if (canceled) {
          await page.keyboard.press("Escape")
          await page.mouse.up()
        } else {
          if (touch) await cdp.send("Input.dispatchTouchEvent", {type: "touchEnd", touchPoints: []})
          else await page.mouse.up()
          await canvas.press("Escape")
        }
        assert.deepEqual(await witness(), before)
        const delta = key => time1[key] - time0[key]
        measures.push({...result, layouts: delta("LayoutCount"), styleRecalculations: delta("RecalcStyleCount"),
          layoutMs: delta("LayoutDuration") * 1000, scriptMs: delta("ScriptDuration") * 1000,
          mainThreadMs: delta("TaskDuration") * 1000, canvas: [canvasRect.width, canvasRect.height],
          fullInputConsumed: true, returnedExactly: true, canceledCapture: canceled})
      }
      assert.deepEqual(errors, [])
      cases.push({label: profile.label, build: profile.build, viewport: [width, height], touch, measures})
      await page.close()
    }
  }
} finally {
  await browser.close()
}
const output = JSON.stringify({workload: "Twelve pointer moves in one browser task after actual pointer capture. Equal viewport and raw deltas, native ZERO source and initial orbit. Each host layout keeps its own canvas bounds.", cases}, null, 2) + "\n"
if (process.env.PERFORMANCE_WITNESS_FILE) await writeFile(process.env.PERFORMANCE_WITNESS_FILE, output)
console.log(output)
