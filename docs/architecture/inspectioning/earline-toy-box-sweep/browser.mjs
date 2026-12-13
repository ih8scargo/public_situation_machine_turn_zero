import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const origin = "http://127.0.0.1:4402"
const build = "51d70a47476f2cf09dcb2cfdd0da1142cf7143ba"
const geometry = "b4953629968702c9e07a7a1db1a5f37f847b26b29c78a46261069303cc6b4741"
const [output, workshop, twoZero] = process.argv.slice(2)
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
    case "at-rest-bounded-furnishing":
      return ["toy", "tables", "pedal", "gauge"].includes(data.mode)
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
    stage = "Rail THREE"
    await use(choose("furnishing-open", "toy"))
    await mode("data-furnishing-reading", "toy")
    const toy = await reading("data-furnishing-reading")
    assert.equal(toy.rail.station.ordinal, "THREE")
    assert.match(toy.status, /fitted Rail transfer remains open/)
    await use(choose("furnishing-return"))
    assert.deepEqual(await state(), framing)
    assert.equal(await choose("furnishing-open", "toy").evaluate(el => el === document.activeElement), true)
    stage = "two Table Regards"
    await use(choose("furnishing-open", "tables"))
    await mode("data-furnishing-reading", "tables")
    assert.equal((await reading("data-furnishing-reading")).side, "A")
    await use(choose("furnishing-side"))
    assert.equal((await reading("data-furnishing-reading")).side, "B")
    await use(choose("furnishing-return"))
    assert.deepEqual(await state(), framing)
    stage = "PRETEND Pedal"
    await use(choose("furnishing-open", "pedal"))
    await mode("data-furnishing-reading", "pedal")
    assert.match((await reading("data-furnishing-reading")).status, /Mounted Foot contact and consequential receipt remain open/)
    await use(choose("furnishing-return"))
    assert.deepEqual(await state(), framing)
    stage = "Gauge"
    await use(choose("furnishing-open", "gauge"))
    await node("architecture-status").filter({hasText: "current signed Holding"}).waitFor()
    assert.deepEqual(await state(), framing)
    await use(choose("return"))
    assert.deepEqual(await state(), perch)

    stage = "SOUNDING"
    const sounding = node("sounding")
    const audio = kind => sounding.locator(`[data-sound="${kind}"]`)
    assert.equal(await audio("test").isDisabled(), true)
    await use(audio("enable"))
    await sounding.getByRole("status").filter({hasText: "SOUNDING enabled"}).waitFor()
    const floor = await hook(el => window.liveSocket.owner(el).getHook(el).appliance.sounding.meter.getValue())
    const [peak] = await Promise.all([
      hook(async el => {
        const sound = window.liveSocket.owner(el).getHook(el).appliance.sounding
        let peak = -Infinity
        const end = performance.now() + 1100
        while (performance.now() < end) {
          const levels = [sound.meter.getValue()].flat()
          peak = Math.max(peak, ...levels)
          if (peak > -55) return peak
          await new Promise(requestAnimationFrame)
        }
        return peak
      }),
      touch ? audio("test").tap() : audio("test").click()
    ])
    assert.ok(!Number.isFinite(floor) || floor < -70)
    assert.ok(Number.isFinite(peak) && peak > -55)
    assert.deepEqual((await state()).standing, perch.standing)
    assert.deepEqual(refusedEvents, [])
    assert.ok(errors.every(error => error.message.includes("reading 'near'") && error.frame?.includes("Aperture.standingMark")),
      JSON.stringify(errors))
    return {viewport: [width, height], touch, ordinaryCanvases: 1, exactNinthReturnAndFocus: true, signedDetailsDeferredUntilElection: true,
      exactToyTablePedalReturn: true, toyRailOrdinal: toy.rail.station.ordinal, gaugeUnpreparedRefused: true,
      materialAndLocativeStandingPreserved: true,
      sounding: {gestureAuthorized: true, aloneTestSignalDb: peak, productionPreferenceWrites: 0},
      adverseRenderingErrors: errors, observedEvents: Array.from(new Set(observed))}
  } finally {
    await context.close()
  }
}

try {
  const served = [await ordinary(1280, 920, false), await ordinary(390, 844, true)]
  assert.ok(served.some(mode => mode.adverseRenderingErrors.length > 0), "Expected exact known standing-mark adverse control")
  const workshopPacket = JSON.parse(await readFile(workshop, "utf8"))
  const zeroPacket = JSON.parse(await readFile(twoZero, "utf8"))
  assert.equal(workshopPacket.build, build)
  assert.equal(zeroPacket.build, build)
  assert.equal(workshopPacket.entrance, "http://127.0.0.1:14550/machine/at-rest")
  assert.equal(zeroPacket.entrance, workshopPacket.entrance)
  assert.equal(workshopPacket.cases.length, 3)
  assert.equal(zeroPacket.cases.length, 3)
  const zero = zeroPacket.cases.map(({viewport, touch, comparisons, refusals}) => {
    assert.ok(comparisons.every(row => row.exactReturn))
    assert.equal(refusals.length, 4)
    return {viewport, touch, exactReturns: 2, refusedReadSubstitutions: 4}
  })
  await writeFile(output, JSON.stringify({build, geometry, served,
    isolated: {workshop: workshopPacket.cases, monitorTwoZeroes: zero}}, null, 2) + "\n")
} finally {
  await browser.close()
}
