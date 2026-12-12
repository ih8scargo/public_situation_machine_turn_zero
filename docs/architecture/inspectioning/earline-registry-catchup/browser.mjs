import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT ?? "playwright")
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const build = "8b7fae43f2e8dffb5a5169516180e5e1461ad6ff"
const origin = "http://127.0.0.1:4402"
const readEvents = new Set(["at-rest-context", "at-rest-regard", "at-rest-native-basis", "at-rest-stage-one-read"])
const evidence = []

try {
  for (const [width, height, touch] of [[1280, 920, false], [390, 844, true], [844, 390, true]]) {
    const context = await browser.newContext({viewport: {width, height}, hasTouch: touch, reducedMotion: "reduce"})
    const sent = [], denied = [], errors = []
    try {
      await context.route("**/*", route => {
        const request = route.request()
        if (new URL(request.url()).origin === origin && ["GET","HEAD"].includes(request.method())) return route.continue()
        denied.push(request.method())
        return route.abort()
      })
      await context.routeWebSocket("**/live/websocket*", socket => {
        const server = socket.connectToServer()
        socket.onMessage(message => {
          const row = JSON.parse(String(message))
          if (row[3] === "event") {
            const event = row[4]?.event
            if (!readEvents.has(event)) { denied.push(event); return }
            sent.push(event)
          }
          server.send(message)
        })
        server.onMessage(message => socket.send(message))
      })
      const page = await context.newPage()
      page.setDefaultTimeout(12000)
      page.on("pageerror", error => errors.push(error.name))
      assert.equal((await page.goto(origin + "/machine/at-rest")).status(), 200)
      await page.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]").waitFor()
      assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
      const $ = id => page.locator("#at-rest-" + id)
      const snapshot = () => $("hook").evaluate(el => {
        const app = window.liveSocket.owner(el).getHook(el).appliance
        return new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(() => resolve({
          standing: app.context.standing, pose: app.aperture.dataset.view,
          geometry: app.context.geometry_revision, receipt: app.context.native_iii.receipt,
          seat: app.things.get("seat").origin, eye: app.things.get("regarding-eye").origin,
          cob: app.things.get("bodily-cob").origin,
          tunnelReference: app.things.get("tunneling-reference")?.source ?? null,
          ray: app.helicalRay?.geometry.attributes.position.count ?? null
        }))))
      })
      await $("things").locator(":scope > summary").press("Enter")
      await $("thing-list").locator('[data-thing="transverse-bar"]').press("Enter")
      await page.locator('#at-rest-aperture[data-selected="transverse-bar"]').waitFor()
      const enter = await snapshot()
      assert.equal(enter.standing.identity, "fresh")
      const phase = await $("hook").evaluate(el => {
        const app = window.liveSocket.owner(el).getHook(el).appliance
        return new Promise(resolve => app.sendPreference("at-rest-stage-one-read", {action: "pending"}, resolve))
      })
      assert.equal(phase.refusal, "unappointed_profile")
      for (const id of ["shell-stage-pending","shell-stage-horn","shell-stage-opening"])
        assert.equal(await page.locator("#" + id).count(), 0)
      await $("native-basis").locator(":scope > summary").press("Enter")
      const basis = $("native-basis-reading").locator("[data-basis]")
      const read = async chart => {
        await $("native-basis-status").filter({hasText: "View " + chart}).waitFor()
        await basis.waitFor()
        return JSON.parse(await basis.getAttribute("data-basis")).helical
      }
      const a = await read("A")
      const next = $("native-basis").locator('[data-helical="next"]')
      const cursor = sent.length
      for (let step = 0; step < 8; step++) await next.press("Enter")
      await $("helical-station").filter({hasText: "Station 8 · 360°"}).waitFor()
      const over = await snapshot()
      assert.deepEqual(sent.slice(cursor), [])
      assert.equal(over.ray, 2)
      await $("draft-bearing").press("Enter")
      await $("helical-station").filter({hasText: "Station 8 · 360° · B"}).waitFor()
      const b = await read("B")
      assert.equal(a.stations.length, 17)
      assert.equal(b.stations.length, 17)
      assert.deepEqual(a.fixed_eye.a, b.fixed_eye.a)
      assert.deepEqual(a.fixed_seat.a, b.fixed_seat.a)
      assert.deepEqual(a.station_step, b.station_step)
      assert.notDeepEqual(a.next_pitch, b.next_pitch)
      await $("draft-bearing").press("Enter")
      await $("helical-station").filter({hasText: "Station 8 · 360° · A"}).waitFor()
      await next.press("Escape")
      const restore = await snapshot()
      assert.deepEqual(restore, enter)
      assert.equal(restore.ray, null)
      assert.equal(await page.locator("#at-rest canvas").count(), 1)
      assert.deepEqual(denied, [])
      assert.deepEqual(errors, [])
      evidence.push({viewport:[width,height],touch,build,enter,fixedEyeRayAt8:over.ray,
        exactReturn:true,phaseRefusal:phase.refusal,phaseControlsOnOrdinary:0,
        stations:a.stations.length,stepA:a.station_step,stepBReturned:b.station_step,
        pitchA:a.next_pitch,pitchB:b.next_pitch,sent,blocked:denied})
    } finally { await context.close() }
  }
  await writeFile(process.argv[2], JSON.stringify({origin,browser:browser.version(),evidence}, null, 2) + "\n")
} finally { await browser.close() }
