import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"

const executable = "7da5cc0fc079b9426536b7c28b0c4153db8a8e10"
const geometry = "b4953629968702c9e07a7a1db1a5f37f847b26b29c78a46261069303cc6b4741"
const address = "http://127.0.0.1:4402"
assert.equal((await (await fetch(address + "/machine/status")).text()).trim(),
  "PSM private appliance " + executable)

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT ?? "playwright")
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const results = []

try {
  for (const [width, height, touch] of [[1280, 920, false], [390, 844, true], [844, 390, true]]) {
    const context = await browser.newContext({viewport: {width, height}, hasTouch: touch, reducedMotion: "reduce"})
    const events = new Set()
    const blocked = []
    await context.route("**/*", async route => {
      const request = route.request()
      if (new URL(request.url()).origin === address && ["GET", "HEAD"].includes(request.method())) {
        return route.continue()
      }
      blocked.push(request.method())
      return route.abort()
    })
    await context.routeWebSocket("**/live/websocket*", socket => {
      const server = socket.connectToServer()
      socket.onMessage(payload => {
        const frame = JSON.parse(String(payload))
        if (frame[3] === "event") {
          const {event, value} = frame[4]
          const contextRead = event === "at-rest-context" && Object.keys(value).length === 0
          const restore = event === "at-rest-context" && value.restore === "ninth-perch" &&
            Object.keys(value).every(key => ["restore", "source", "scope", "geometry_revision", "receiver_revision"].includes(key))
          const conjoint = event === "at-rest-conjoint" && ["elect", "A", "B", "return"].includes(value.action)
          if (!contextRead && !restore && !conjoint) {
            blocked.push(event)
            return
          }
          events.add(conjoint ? value.action : restore ? "restore" : "read-context")
        }
        server.send(payload)
      })
      server.onMessage(payload => socket.send(payload))
    })

    try {
      const page = await context.newPage()
      page.setDefaultTimeout(12000)
      assert.equal((await page.goto(address + "/machine/at-rest")).status(), 200)
      await page.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]").waitFor()
      assert.equal(await page.locator("#at-rest").getAttribute("data-build"), executable)
      const panel = page.locator("#at-rest-conjoint")
      const summary = panel.locator(":scope > summary")
      const signed = panel.locator("details").filter({
        has: page.getByText("Signed sources and acquired Standing", {exact: true})
      })
      const sign = signed.locator("summary")
      const held = panel.locator("details").filter({has: page.getByText("Held Fitmentings", {exact: true})})
      const button = action => panel.locator(`[data-conjoint-action="${action}"]`)
      const activate = target => touch ? target.tap() : target.press("Enter")
      const hook = page.locator("#at-rest-hook")
      const snapshot = () => hook.evaluate(el => {
        const app = window.liveSocket.owner(el).getHook(el).appliance
        return new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(() => resolve({
          pose: JSON.parse(app.aperture.dataset.view), standing: app.context.standing,
          receiver: app.context.receiver_revision, storage: app.context.native_iii,
          geometry: app.context.geometry_revision
        }))))
      })
      await hook.evaluate(el => {
        const app = window.liveSocket.owner(el).getHook(el).appliance
        app.sendPreference("at-rest-context", {
          restore: "ninth-perch", source: app.things.get("ninth-perch").source
        }, reply => app.acceptReply(reply))
      })
      await page.locator('#at-rest-aperture[data-selected="ninth-perch"]').waitFor()
      const before = await snapshot()
      assert.equal(before.geometry, geometry)

      const read = async chart => {
        await panel.and(page.locator(`[data-chart="${chart}"]`)).waitFor()
        return JSON.parse(await panel.locator("[data-conjoint-measures]").textContent())
      }
      const disclosed = () => signed.evaluate(el => el.open)
      await activate(summary)
      const a = await read("A")
      assert.equal(await disclosed(), false)
      await activate(button("B"))
      const b = await read("B")
      assert.equal(await disclosed(), false)
      assert.deepEqual(a.groundward, b.groundward)
      assert.deepEqual(a.material, b.material)
      assert.equal(a.computing.real_real.point, null)
      assert.equal(a.optical.opened.moving_pan_polygon, null)
      assert.equal(a.phase.pending.opened, false)
      assert.equal(a.material.identity, undefined)
      assert.ok(a.held.length > 0)
      assert.equal(await held.locator("[data-conjoint-held] li").count(), a.held.length)
      assert.equal(await button("return").isVisible(), true)

      await activate(sign)
      assert.equal(await disclosed(), true)
      assert.deepEqual(await read("B"), b)
      await activate(button("A"))
      assert.equal(await disclosed(), true)
      assert.deepEqual(await read("A"), a)
      await activate(sign)
      assert.equal(await disclosed(), false)
      assert.deepEqual(await read("A"), a)
      await activate(button("return"))
      await panel.and(page.locator(":not([open])")).waitFor()
      assert.deepEqual(await snapshot(), before)
      assert.equal(await summary.evaluate(el => el === document.activeElement), true)
      assert.equal(await page.locator("#at-rest-aperture canvas").count(), 1)
      assert.deepEqual(blocked, [])
      assert.deepEqual([...events].sort(), ["A", "B", "elect", "read-context", "restore", "return"])
      results.push({
        viewport: [width, height], touch, events: [...events],
        optionalSignedReadingInitiallyClosed: true, BWhileSignedReadingClosed: true,
        samePacketAfterDisclosure: true, AWhileSignedReadingOpen: true,
        sameGroundwardAndMaterialAcrossCharts: true, exactQuiescentReturn: true,
        returnedFocusToElection: true, canvases: 1
      })
    } finally {
      await context.close()
    }
  }
} finally {
  await browser.close()
}

await writeFile(process.argv[2], JSON.stringify({executable, geometry, results}, null, 2) + "\n")
