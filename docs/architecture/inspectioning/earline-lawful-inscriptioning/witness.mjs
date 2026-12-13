import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"

const origin = "http://127.0.0.1:4402"
const original = "e2da875baafdca514c1bd1a4196444c2a83a12a5"
const successor = "28c8425ec29890432edca39ae577315e1ecb21fe"
const geometry = "b4953629968702c9e07a7a1db1a5f37f847b26b29c78a46261069303cc6b4741"
const [output, build = original] = process.argv.slice(2)
assert.ok([original, successor].includes(build))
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
      return data.view === "framing"
    case "at-rest-conjoint":
      return ["elect", "A", "B", "return"].includes(data.action)
    case "at-rest-bounded-furnishing":
      return data.mode === "toy"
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
    const text = await conjoint.locator("[data-conjoint-inscription]").textContent()
    assert.equal(text, b.material.inscription || "")
    assert.equal(await conjoint.locator("[data-conjoint-inscription]").isHidden(), !b.material.inscription)
    const held = {
      rememberVisible: await action("remember-regard").isVisible(),
      recoverVisible: await action("recover-regard").isVisible()
    }
    assert.equal(held.rememberVisible || held.recoverVisible, false)
    const anonymousPairedPurchaseVisible = await conjoint.locator("[data-conjoint-toy]").isVisible()
    assert.equal(anonymousPairedPurchaseVisible, false)
    await use(action("return"))
    await conjoint.and(page.locator(":not([open])")).waitFor()
    assert.deepEqual(await state(), perch)
    assert.equal(await summary(conjoint).evaluate(el => el === document.activeElement), true)


    const architecture = node("architecture")
    const choose = (role, value) =>
      architecture.locator(`[data-architecture="${role}"]${value ? `[data-value="${value}"]` : ""}`).filter({visible: true})
    const activeRead = attr => node("aperture").getAttribute(attr).then(value => JSON.parse(value || "null"))
    await use(summary(architecture))
    stage = "Registered Framing"
    await use(choose("open", "framing"))
    await page.waitForFunction(() =>
      JSON.parse(document.querySelector("#at-rest-aperture").dataset.architectureReading || "null")?.mode === "framing")
    const before = await state()
    stage = "Toy Box from Rail THREE"
    await use(choose("furnishing-open", "toy"))
    await page.waitForFunction(() =>
      JSON.parse(document.querySelector("#at-rest-aperture").dataset.furnishingReading || "null")?.mode === "toy")
    const toy = await activeRead("data-furnishing-reading")
    assert.equal(toy.rail.station.ordinal, "THREE")
    assert.match(toy.status, /fitted Rail transfer remains open/)
    await use(choose("furnishing-return"))
    assert.deepEqual(await state(), before)
    assert.equal(await choose("furnishing-open", "toy").evaluate(el => el === document.activeElement), true)
    assert.deepEqual(errors, [])
    assert.deepEqual(refusedEvents, [])
    return {
      viewport: [width, height], touch, oneAperture: true, signedDetailsOnElection: true,
      existingAuthoredMaterialInscription: text.trim() || null, exactNinthReturn: true,
      upperOnlyPivotLowerOriginRetained: true, held, exactToyBoxReturn: true,
      ordinaryRailOrdinal: toy.rail.station.ordinal, boundedRailStatus: toy.status,
      anonymousPairedPurchaseVisible,
      observedEvents: [...new Set(observed)], pageErrors: errors.length
    }
  } finally {
    await context.close()
  }
}

try {
  const served = [await ordinary(1280, 920, false), await ordinary(390, 844, true)]
  await writeFile(output, JSON.stringify({build, geometry, served}, null, 2) + "\n")
} finally {
  await browser.close()
}
