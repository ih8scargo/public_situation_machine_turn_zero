import assert from "node:assert/strict"
import {writeFileSync} from "node:fs"
import {pathToFileURL} from "node:url"

const {chromium} = await import(pathToFileURL(process.env.STEERING_PLAYWRIGHT))
const entrance = process.env.PSM_BROWSER_MACHINE_URL ?? "http://127.0.0.1:4402"
const build = "3e6096bb5a6f28c104342c34e4809456c4594b80"
const geometry = "b4953629968702c9e07a7a1db1a5f37f847b26b29c78a46261069303cc6b4741"
const status = async () => (await (await fetch(entrance + "/machine/status")).text()).trim()
assert.equal(await status(), "PSM private appliance " + build)
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM, args: ["--use-gl=angle", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const results = []
try {
  for (const setting of [
    {width: 1180, height: 920, touch: false, motion: "no-preference"},
    {width: 390, height: 844, touch: true, motion: "reduce"},
    {width: 844, height: 390, touch: true, motion: "no-preference"}
  ]) {
    const {width, height, touch, motion} = setting
    const context = await browser.newContext({viewport: {width, height}, hasTouch: touch, isMobile: touch, reducedMotion: motion})
    const page = await context.newPage()
    const readEvents = []
    const blockedEvents = []
    await page.routeWebSocket("**/live/websocket**", socket => {
      const server = socket.connectToServer()
      socket.onMessage(message => {
        const packet = JSON.parse(message.toString())
        const event = packet[3] === "event" ? packet[4]?.event : null
        if (event && event !== "at-rest-context") { blockedEvents.push(event); return }
        if (event) readEvents.push(event)
        server.send(message)
      })
    })
    // The persistent service already supports WebSocket. Prevent long-poll fallback.
    await page.route("**/live/longpoll**", route => route.abort())
    await page.goto(entrance + "/machine/at-rest")
    await page.waitForFunction(() => {
      const hook = document.querySelector("#at-rest-hook")
      return hook && window.liveSocket?.owner(hook)?.getHook(hook)?.appliance?.sounding
    })
    const before = await page.evaluate(() => {
      const hook = document.querySelector("#at-rest-hook")
      const app = window.liveSocket.owner(hook).getHook(hook).appliance
      const sound = app.sounding
      sound.enable.click()
      return {
        geometry: document.querySelector("[data-geometry-revision]")?.dataset.geometryRevision,
        webgl: app.renderer?.isWebGLRenderer ?? false,
        canvasCount: document.querySelectorAll("#at-rest canvas").length,
        paperHooks: document.querySelectorAll('[phx-hook*="TablePlane"],[phx-hook*="SeventhSounding"]').length,
        couponTag: document.querySelector("#at-rest-coupon-paper")?.tagName,
        reducedMotion: matchMedia("(prefers-reduced-motion: reduce)").matches,
        untrustedEnableRefused: !sound.context,
        quiet: sound.test.disabled && sound.voices.size === 0
      }
    })
    assert.equal(before.geometry, geometry)
    assert.equal(before.webgl, true)
    assert.equal(before.canvasCount, 1)
    assert.equal(before.paperHooks, 0)
    assert.equal(before.couponTag, "IMG")
    assert.equal(before.reducedMotion, motion === "reduce")
    assert.equal(before.untrustedEnableRefused && before.quiet, true)
    const enable = page.locator('[data-sound="enable"]')
    await (touch ? enable.tap() : enable.click())
    await page.waitForFunction(() => {
      const hook = document.querySelector("#at-rest-hook")
      const sound = window.liveSocket.owner(hook).getHook(hook).appliance.sounding
      return sound.context?.state === "running" && sound.output?.gain.value > .03
    })
    const trigger = page.locator('[data-sound="test"]')
    await (touch ? trigger.tap() : trigger.click())
    const result = await page.evaluate(async () => {
      const hook = document.querySelector("#at-rest-hook")
      const sound = window.liveSocket.owner(hook).getHook(hook).appliance.sounding
      const wait = milliseconds => new Promise(resolve => setTimeout(resolve, milliseconds))
      const info = {state: sound.context.state, gain: sound.output.gain.value, voices: sound.voices.size}
      const samples = []
      for (let index = 0; index < 22; index += 1) {
        samples.push(sound.meter.getValue())
        await wait(18)
      }
      info.meterDB = samples.filter(Number.isFinite).reduce((peak, sample) => Math.max(peak, sample), -Infinity)
      if (!Number.isFinite(info.meterDB)) info.meterDB = null
      await wait(950)
      info.cleanedAfterVoice = sound.voices.size === 0
      sound.apply({level: 100})
      await wait(80)
      info.maxGain = sound.output.gain.value
      sound.receiveScope("local-browser-probe")
      sound.selection({scope: "foreign", sequence: 1, kind: "Selectioning", sound: "THUMP/CLUNK"})
      info.foreignQuiet = sound.voices.size === 0
      sound.apply({muted: true})
      await wait(80)
      sound.selection({scope: "local-browser-probe", sequence: 1, kind: "Selectioning", sound: "THUMP/CLUNK"})
      info.mutedGain = sound.output.gain.value
      info.mutedQuiet = sound.test.disabled && sound.voices.size === 0
      sound.apply({muted: false, level: 25})
      sound.selection({scope: "local-browser-probe", sequence: 1, kind: "Selectioning", sound: "THUMP/CLUNK"})
      info.replayedQuiet = sound.voices.size === 0
      sound.selection({scope: "local-browser-probe", sequence: 2, kind: "Selectioning", sound: "THUMP/CLUNK"})
      info.freshScopedVoices = sound.voices.size
      sound.destroy()
      info.destroyedQuiet = sound.voices.size === 0
      return info
    })
    assert.equal(result.state, "running")
    assert.ok(result.gain > .03 && result.gain < .04)
    assert.ok(result.maxGain > .14 && result.maxGain <= .150001)
    assert.equal(result.voices, 1)
    assert.ok(result.meterDB === null || result.meterDB < 0)
    assert.ok(result.cleanedAfterVoice && result.foreignQuiet && result.mutedQuiet && result.replayedQuiet && result.destroyedQuiet)
    assert.equal(result.mutedGain, 0)
    assert.equal(result.freshScopedVoices, 1)
    assert.deepEqual(blockedEvents, [])
    results.push({setting, before, result, readEvents, blockedEvents})
    await context.close()
  }
} finally {
  await browser.close()
}
assert.equal(await status(), "PSM private appliance " + build)
writeFileSync(process.argv[2], JSON.stringify({build, geometry, results}, null, 2) + "\n")
