import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"
import {pathToFileURL} from "node:url"
const playwrightModule = process.env.EARLINE_PLAYWRIGHT_MODULE
const {chromium} = await import(playwrightModule ? pathToFileURL(playwrightModule).href : "playwright")
const origin = new URL(process.env.EARLINE_WORKSHOP_ORIGIN || "http://127.0.0.1:15655").origin
assert.match(origin, /^http:\/\/(127\.0\.0\.1|localhost)(:\d+)?$/)
const build = "fb64afe4789287271ce34316d3e68a94aafea95a"
const browser = await chromium.launch({executablePath: process.env.EARLINE_CHROMIUM || "/usr/bin/chromium",
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
try {
  const results = []
  for (const [layout, width, height, hasTouch] of [
    ["desktop", 1280, 920, false], ["portrait", 390, 844, true], ["landscape", 844, 390, true]
  ]) {
    const context = await browser.newContext({viewport: {width, height}, hasTouch, reducedMotion: "reduce"})
    const pending = new Map()
    const samples = []
    let action
    const bytes = value => Buffer.byteLength(JSON.stringify(value ?? null))
    await context.route("**/*", route =>
      new URL(route.request().url()).origin === origin &&
      ["GET", "HEAD"].includes(route.request().method()) ? route.continue() : route.abort())
    const events = [], blocked = []
    await context.routeWebSocket("**/live/websocket*", socket => {
      const server = socket.connectToServer()
      socket.onMessage(message => {
        const frame = JSON.parse(String(message))
        if (frame[3] === "event") {
          const name = frame[4].event
          if (!["at-rest-encompassing-read", "at-rest-context"].includes(name)) {
            blocked.push(name)
            return
          }
          events.push(name)
          if (name === "at-rest-encompassing-read") pending.set(frame[1], {action, start: performance.now()})
        }
        server.send(message)
      })
      server.onMessage(message => {
        const frame = JSON.parse(String(message))
        if (frame[3] === "phx_reply" && pending.has(frame[1])) {
          const sent = pending.get(frame[1])
          pending.delete(frame[1])
          const {r: reply, ...patch} = frame[4]?.response?.diff ?? {}
          samples.push({action: sent.action, frameBytes: Buffer.byteLength(String(message)),
            explicitReplyBytes: bytes(reply), patchBytes: bytes(patch),
            readingBytes: bytes(reply?.reading),
            elapsedMs: +(performance.now() - sent.start).toFixed(3)})
        }
        socket.send(message)
      })
    })
    const page = await context.newPage()
    page.setDefaultTimeout(12000)
    const errors = []
    page.on("pageerror", e => errors.push(e.message))
    assert.equal((await page.goto(origin + "/machine/at-rest")).status(), 200)
    await page.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]").waitFor()
    const atm = page.locator("#at-rest")
    assert.equal(await atm.getAttribute("data-build"), build)
    const course = page.locator("[data-ninth-course]")
    const p = async suffix => {
      action = suffix
      const control = page.locator("#ninth-course-" + suffix)
      await (hasTouch ? control.tap() : control.press("Enter"))
    }
    const current = async () => ({
      standing: await atm.getAttribute("data-standing"),
      view: await page.locator("#at-rest-aperture").getAttribute("data-view"),
      custody: await atm.getAttribute("data-encompassing-context")
    })
    const check = async (ordinal, chart) => {
      await page.waitForFunction(([ordinal, chart]) => {
        const read = JSON.parse(document.querySelector("[data-ninth-course]").dataset.reading || "null")
        return read?.ordinal === ordinal && read.chart === chart
      }, [ordinal, chart])
      return JSON.parse(await course.getAttribute("data-reading"))
    }
    const before = await current()
    const pairs = []
    await p("open")
    for (let ordinal = 0; ordinal < 10; ordinal++) {
      const a = await check(ordinal, "A")
      await p("reciprocal")
      const b = await check(ordinal, "B")
      assert.equal(a.native_return_to, b.card)
      assert.equal(b.native_return_to, a.card)
      assert.equal(a.thing, b.thing)
      assert.equal(a.story_digest, b.story_digest)
      assert.notDeepEqual(a.direction, b.direction)
      pairs.push({ordinal, a: a.card, b: b.card, thing: a.thing, anchor: a.anchor_source})
      await p("reciprocal")
      assert.deepEqual(await check(ordinal, "A"), a)
      if (ordinal < 9) await p("next")
    }
    await p("return")
    assert.deepEqual(await current(), before)
    assert.equal(await page.evaluate(() => document.activeElement.id), "ninth-course-open")
    assert.deepEqual(errors, [])
    assert.deepEqual(blocked, [])
    assert.equal(pending.size, 0)
    assert.equal(samples.length, 30)
    results.push({layout, width, height, hasTouch, pairs, samples,
      exactReturn: true, focusedOpener: true, events: [...new Set(events)], blocked, errors})
    await context.close()
  }
  await writeFile(process.argv[2] || "/tmp/earline-heex-read.json",
    JSON.stringify({build, samplesAreDecodedWebSocketText: true, results}, null, 2) + "\n")
  console.log("90 signed read-event replies; exact pose, custody and focus Return in each layout")
} finally {
  await browser.close()
}
