import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const records = []

try {
  for (const [layout, viewport] of [
    ["pointer", {width: 1280, height: 920}],
    ["touch", {width: 390, height: 844}],
    ["keyboard", {width: 844, height: 390}]
  ]) {
    const page = await browser.newPage({viewport, hasTouch: layout === "touch", reducedMotion: "reduce"})
    page.setDefaultTimeout(25000)
    await page.addInitScript(() => {
      const pixels = document.createElement("canvas")
      pixels.width = 64
      pixels.height = 48
      const context = pixels.getContext("2d")
      const paint = () => {
        context.fillStyle = "#49b"
        context.fillRect(0, 0, 64, 48)
      }
      paint()
      setInterval(paint, 50)
      const device = window.localTestDevice = {elections: 0, mode: "deny", tracks: []}
      const stream = () => {
        const live = pixels.captureStream(20)
        device.tracks.push(...live.getTracks())
        return live
      }
      Object.defineProperty(navigator.mediaDevices, "getUserMedia", {value: constraints => {
        if (constraints.audio !== false) throw new Error("Readiness requested audio")
        device.elections += 1
        if (device.mode === "deny") return Promise.reject(new DOMException("declined", "NotAllowedError"))
        if (device.mode === "late") return new Promise(resolve => { device.allow = () => resolve(stream()) })
        return Promise.resolve(stream())
      }})
    })
    const errors = []
    const events = []
    page.on("pageerror", err => errors.push(err.message))
    page.on("websocket", link => link.on("framesent", ({payload}) => {
      const event = JSON.parse(payload.toString())
      if (event[3] === "event") events.push(event[4].event)
    }))
    const act = node => layout === "touch" ? node.tap() : layout === "keyboard" ? node.press("Enter") : node.click()
    const id = name => page.locator("#at-rest-" + name)
    const app = op => id("hook").evaluate((el, op) => {
      const instance = window.liveSocket.owner(el).getHook(el).appliance
      return op === "state" ? {
        standing: instance.context.standing,
        native: instance.context.native_iii,
        receiver: instance.context.receiver_revision,
        cob: instance.things.get("bodily-cob").origin,
        reveal: instance.inauguralDrawing?.children.length ?? 0
      } : new Promise(resolve => instance.sendPreference("at-rest-native-iii", op, resolve))
    }, op)

    assert.equal((await page.goto(entrance)).status(), 200)
    await page.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]").waitFor()
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
    const entering = await app("state")
    const native = id("native-iii")
    const before = events.length
    assert.equal(entering.native.phase, "rest")
    assert.equal(entering.native.preparation, null)
    assert.equal(entering.reveal, 0)
    assert.equal(await id("cob").count(), 1)
    assert.equal(await page.locator("#steward-authenticated").count(), 0)

    const local = id("local-regard")
    const camera = name => local.locator('[data-local-regard="' + name + '"]')
    const summary = local.locator(":scope > summary")
    await act(summary)
    assert.equal(await page.evaluate(() => window.localTestDevice.elections), 0)
    await act(camera("start"))
    await camera("status").getByText(/permission declined/).waitFor()

    await page.evaluate(() => { window.localTestDevice.mode = "late" })
    await act(camera("start"))
    await camera("status").getByText(/Waiting/).waitFor()
    await act(camera("return"))
    await page.evaluate(() => window.localTestDevice.allow())
    await page.waitForFunction(() => window.localTestDevice.tracks[0]?.readyState === "ended")
    assert.equal(await local.locator("video").isVisible(), false)

    await page.evaluate(() => { window.localTestDevice.mode = "allow" })
    await act(summary)
    await act(camera("start"))
    await camera("hold").waitFor()
    await act(camera("hold"))
    await local.locator("img").waitFor({state: "visible"})
    assert.match(await local.locator("img").getAttribute("src"), /^data:image\/png;base64,/)
    assert.equal(await page.evaluate(() => window.localTestDevice.tracks.every(track => track.readyState === "ended")), true)
    await act(camera("return"))
    assert.equal(await local.locator("img").getAttribute("src"), null)
    assert.deepEqual(await app("state"), entering)
    assert.deepEqual(events.slice(before), [])

    await act(native.locator(":scope > summary"))
    await act(native.locator('[data-native-iii="touch"]'))
    await native.and(page.locator('[data-phase="seated"]')).waitFor()
    await id("native-preparation").waitFor()
    const seated = await app("state")
    assert.equal(seated.reveal, 3)
    assert.deepEqual(seated.cob, entering.cob)
    assert.equal(seated.native.preparation.cob, "bodily-cob")
    assert.equal(seated.native.preparation.half_offices.length, 2)
    assert.deepEqual(seated.native.preparation.opening_slice, {rooming: 1, pocketing: 1, phase: "prepared"})
    assert.equal(seated.native.receipt, null)
    assert.equal(seated.standing.turn, entering.standing.turn)

    const repeated = await app({action: "touch"})
    assert.match(repeated.refusal, /AT REST|already been addressed/)
    assert.deepEqual(await app("state"), seated)
    await act(native.locator(":scope > summary"))
    await native.locator("#at-rest-native-preparation[hidden]").waitFor({state: "attached"})
    assert.equal((await app("state")).reveal, 0)
    await act(native.locator(":scope > summary"))
    await id("native-preparation").waitFor()
    assert.deepEqual(await app("state"), seated)
    assert.equal(await page.locator("#at-rest canvas").count(), 1)
    assert.deepEqual(errors, [])

    records.push({layout, anonymousAperture: true, permissionExplicit: true,
      deniedAndLateCanceled: true, heldFrameCleared: true, noCameraEvents: true,
      sameCOB: true, preparedHalves: 2, duplicateTouchRefused: true, previewReceipt: null})
    await page.close()
  }
} finally {
  await browser.close()
}

await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({build, records}, null, 2) + "\n")
