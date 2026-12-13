import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"

const origin = "http://127.0.0.1:4402"
const build = "8c2b314ea5561a92af8418faed06af4f6a9ba247"
const geometry = "b4953629968702c9e07a7a1db1a5f37f847b26b29c78a46261069303cc6b4741"
const [output] = process.argv.slice(2)
assert.equal((await (await fetch(origin + "/machine/status")).text()).trim(), "PSM private appliance " + build)
const {chromium} = await import(process.env.STEERING_PLAYWRIGHT ?? "playwright")
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})

const allowed = (event, data) => {
  switch (event) {
    case "at-rest-context":
      return Object.keys(data).length === 0 || (data.restore === "ninth-perch" &&
        Object.keys(data).every(key => ["restore", "source", "scope", "geometry_revision", "receiver_revision"].includes(key)))
    case "at-rest-architecture":
      return ["framing", "harbor"].includes(data.view)
    case "at-rest-conjoint":
      return ["elect", "A", "B", "return"].includes(data.action)
    case "at-rest-on-on":
      return data.operation === "begin" && data.token == null
    default:
      return false
  }
}

async function ordinary(width, height, touch) {
  const context = await browser.newContext({viewport: {width, height}, hasTouch: touch, reducedMotion: "reduce"})
  const refusedEvents = []
  const observed = []
  try {
    await context.route("**/*", route => {
      const request = route.request()
      if (new URL(request.url()).origin === origin && ["GET", "HEAD"].includes(request.method())) {
        return route.continue()
      }
      refusedEvents.push(request.method())
      return route.abort()
    })
    await context.routeWebSocket("**/live/websocket*", socket => {
      const server = socket.connectToServer()
      socket.onMessage(message => {
        const frame = JSON.parse(String(message))
        if (frame[3] === "event") {
          const {event, value} = frame[4]
          if (!allowed(event, value)) {
            refusedEvents.push(event)
            return
          }
          observed.push(event)
        }
        server.send(message)
      })
      server.onMessage(message => socket.send(message))
    })

    const page = await context.newPage()
    page.setDefaultTimeout(12000)
    const node = suffix => page.locator("#at-rest-" + suffix)
    const use = locator => touch ? locator.tap() : locator.press("Enter")
    const summary = part => part.locator(":scope > summary")
    const hook = (fn, arg) => node("hook").evaluate(fn, arg)
    const errors = []
    let stage = "initial"
    page.on("pageerror", error => errors.push({stage, message: error.message,
      frame: error.stack.split("\n").find(line => line.includes("Aperture.standingMark")) ?? null}))

    assert.equal((await page.goto(origin + "/machine/at-rest")).status(), 200)
    await page.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]").waitFor()
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
    const state = () => hook(el => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      return new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(() => resolve({
        pose: JSON.parse(app.aperture.dataset.view), standing: app.context.standing,
        geometry: app.context.geometry_revision, native: app.context.native_iii
      }))))
    })
    const entry = await state()
    assert.equal(entry.geometry, geometry)
    assert.equal(await page.locator("#at-rest-aperture canvas").count(), 1)
    await hook(el => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      app.sendPreference("at-rest-context", {restore: "ninth-perch", source: app.things.get("ninth-perch").source},
        reply => app.acceptReply(reply))
    })
    await page.locator('#at-rest-aperture[data-selected="ninth-perch"]').waitFor()
    const perch = await state()

    stage = "NINTH A/B"
    const conjoint = node("conjoint")
    const action = name => conjoint.locator(`[data-conjoint-action="${name}"]`)
    const read = async chart => {
      return page.waitForFunction(chart => {
        const panel = document.querySelector("#at-rest-conjoint")
        const body = panel?.querySelector("[data-conjoint-measures]")?.textContent
        return panel?.dataset.chart === chart && body ? JSON.parse(body) : false
      }, chart).then(handle => handle.jsonValue())
    }
    await use(summary(conjoint))
    await conjoint.and(page.locator('[data-chart="A"]')).waitFor()
    assert.equal(await conjoint.locator("[data-conjoint-measures]").textContent(), "")
    const evidence = conjoint.locator("details").filter({
      has: page.getByText("Signed sources and acquired Standing", {exact: true})
    })
    await use(summary(evidence))
    const a = await read("A")
    await use(action("B"))
    const b = await read("B")
    assert.deepEqual(a.groundward, b.groundward)
    assert.deepEqual(a.material, b.material)
    assert.equal(a.phase.pending.opened, false)
    assert.equal(a.computing.real_real.point, null)
    const zero = conjoint.locator("[data-conjoint-zero]")
    await use(summary(zero))
    const upper = zero.locator("[data-conjoint-zero-upper]")
    const lower = zero.locator("[data-conjoint-zero-lower]")
    await upper.filter({hasText: "Upper ZERO"}).waitFor()
    const beforePivot = await upper.getAttribute("data-pose")
    const lowerOrigin = await lower.getAttribute("data-native-origin")
    assert.ok(beforePivot && lowerOrigin)
    await node("canvas").press("ArrowRight")
    await page.waitForFunction(prior => document.querySelector("[data-conjoint-zero-upper]").dataset.pose !== prior, beforePivot)
    assert.equal(await lower.getAttribute("data-native-origin"), lowerOrigin)
    assert.deepEqual((await state()).standing, perch.standing)
    await use(action("return"))
    await conjoint.and(page.locator(":not([open])")).waitFor()
    assert.deepEqual(await state(), perch)
    assert.equal(await summary(conjoint).evaluate(el => el === document.activeElement), true)

    const architecture = node("architecture")
    const choose = (role, value) => architecture.locator(`[data-architecture="${role}"]${value ? `[data-value="${value}"]` : ""}`).filter({visible: true})
    const reading = attr => node("aperture").getAttribute(attr).then(value => JSON.parse(value || "null"))
    const mode = (attribute, value) => page.waitForFunction(({attribute, value}) => {
      const aperture = document.querySelector("#at-rest-aperture")
      return JSON.parse(aperture.getAttribute(attribute) || "null")?.mode === value
    }, {attribute, value})
    await use(summary(architecture))
    stage = "Framing"
    await use(choose("open", "framing"))
    await mode("data-architecture-reading", "framing")
    const framing = await state()
    stage = "ON-ON entrance"
    await use(choose("framing-panel", "on-on"))
    const framingReading = () => reading("data-architecture-reading")
    const instrument = (await framingReading()).instrument
    assert.notEqual(instrument.bar.source, instrument.piton.source)
    assert.equal(instrument.piton.mount, null)
    assert.equal(instrument.eye.hit.inside, true)
    assert.ok(instrument.eye.hit.parameter > 0)
    assert.equal(instrument.light.hit.inside, false)
    await use(choose("on-on-source"))
    assert.match(await node("on-on-detail").textContent(), /physical attachment is unregistered/)
    for (const direction of ["ahead", "back"]) {
      await use(node("on-on-" + direction))
      await page.waitForFunction(() => {
        const reading = JSON.parse(document.querySelector("#at-rest-aperture").dataset.architectureReading)
        return /signed Holding and confirmed Pocketing/.test(reading.refused)
      })
      assert.equal((await framingReading()).readback, null)
    }
    for (const office of ["reciprocal", "return", "scan", "sound"]) {
      assert.ok(await node("on-on-" + office).isDisabled())
    }

    stage = "Coiling and Lanterning"
    await use(choose("framing-panel", "coiling"))
    const coiling = await framingReading()
    assert.equal(coiling.section, "coiling")
    assert.match(coiling.status, /sleeping/)
    assert.match(coiling.status, /Trial common aperture refused/)
    assert.equal(coiling.footings.filter(item => item.acquired === true).length, 0)
    const after = await state()
    assert.deepEqual(after.standing, framing.standing)
    assert.deepEqual(after.native, framing.native)
    assert.deepEqual(errors, [])
    assert.deepEqual(refusedEvents, [])

    return {
      viewport: [width, height],
      touch,
      exactNinthReturnAndFocus: true,
      upperOnlyRegarding: true,
      instrument: {
        bar: instrument.bar.source,
        piton: instrument.piton.source,
        mount: instrument.piton.mount,
        station: instrument.station,
        eye: instrument.eye.hit,
        light: instrument.light.hit
      },
      forwardAndBackwardHoldingRefusals: observed.filter(event => event === "at-rest-on-on").length,
      noReciprocalOrSoundingWithoutElectedBar: true,
      preparedCoiling: {nativeClasped: coiling.nativeClasped, sameStanding: true,
        footings: coiling.footings.map(({id, present, awake, acquired}) => ({id, present, awake, acquired}))},
      writes: 0,
      pageErrors: errors.length
    }
  } finally {
    await context.close()
  }
}

try {
  const served = [await ordinary(1280, 920, false), await ordinary(390, 844, true)]
  assert.ok(served.every(item => item.forwardAndBackwardHoldingRefusals === 2))
  await writeFile(output, JSON.stringify({build, geometry, served}, null, 2) + "\n")
} finally {
  await browser.close()
}
