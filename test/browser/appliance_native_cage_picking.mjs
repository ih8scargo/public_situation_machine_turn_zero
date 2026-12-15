import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"

// Adapts Earline's connected receipt at d5b9501f721205b34d31d71cd6d2d7684682a7ec.
const machine = new URL(process.env.PSM_BROWSER_MACHINE_URL ?? "http://127.0.0.1:14557/machine/at-rest")
assert.equal(machine.hostname, "127.0.0.1", "Use the private loopback candidate")
assert.equal(machine.pathname, "/machine/at-rest")
const origin = machine.origin
const build = process.env.THIRTIETH_EXPECT_BUILD
assert.match(build, /^[a-f0-9]{40}$/, "Supply the exact candidate commit")
const geometry = process.env.THIRTIETH_EXPECT_GEOMETRY ?? "b4953629968702c9e07a7a1db1a5f37f847b26b29c78a46261069303cc6b4741"
assert.match(geometry, /^[a-f0-9]{64}$/, "Supply the exact native geometry digest")
const [output] = process.argv.slice(2)
assert.ok(output, "Supply the path for the browser witness JSON")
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
    case "at-rest-conjoint":
      return ["elect", "A", "B", "return", "inscriptioning"].includes(data.action)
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
    try {
      await conjoint.and(page.locator('[data-chart="A"]')).waitFor()
    } catch (error) {
      console.error(JSON.stringify({observed, refusedEvents, errors,
        result: await conjoint.evaluate(panel => ({
          open: panel.open, chart: panel.dataset.chart, status: panel.querySelector("[data-conjoint-status]").textContent
        }))
      }))
      throw error
    }
    assert.equal(await conjoint.locator("[data-conjoint-measures]").textContent(), "")
    const evidence = conjoint.locator("details").filter({
      has: page.getByText("Signed sources and acquired Standing", {exact: true})
    })
    await use(summary(evidence))
    const a = await read("A")
    await use(action("B"))
    const b = await read("B")
    for (const chart of [a, b]) {
      assert.equal(chart.ray_line.regarding.hit.inside, true)
      assert.equal(chart.ray_line.projectioning.hit.inside, false)
    }
    assert.deepEqual(a.groundward, b.groundward)
    assert.deepEqual(a.material, b.material)
    assert.equal(a.phase.pending.opened, false)
    assert.equal(a.computing.real_real.point, null)
    const district = conjoint.locator("[data-conjoint-localities]")
    await use(summary(district))
    await district.locator("[data-locality-binding]").getByText(/authorized Groundward File/).waitFor()
    const there = district.locator('[data-locality-id="there"]')
    await use(there)
    await district.locator("[data-locality-witness]").getByText(/BY ONE EXTENT.*35\.264389683/).waitFor()
    const cages = district.locator("[data-native-cages]")
    const sourceLabels = [
      "17 · O · SITUATION", "18 · N · SITUATION", "19 · M · MACHINE"
    ]
    const cageStatus = cages.locator("[data-native-cage-witness]")
    const select = index => cages.locator(`[data-cage-id="inscription-letter-${index}"]`)
    const step = direction => cages.locator(`[data-cage-step="${direction}"]`)
    const bEntry = await state()

    stage = "Prepared Letter-Cage"
    await use(summary(cages))
    assert.deepEqual(await cages.locator("[data-cage-id]").allTextContents(), sourceLabels)
    await use(select(18))
    await cageStatus.getByText(/N · SITUATION.*View B/).waitFor()
    await page.waitForFunction(prior =>
      document.querySelector("#at-rest-aperture").dataset.view !== prior, JSON.stringify(bEntry.pose))
    await node("canvas").scrollIntoViewIfNeeded()
    await state()
    const checkCenter = async index => {
      const id = `inscription-letter-${index}`
      const label = sourceLabels[index - 17].split(" · ").slice(1).join(" · ")
      const center = await hook((el, id) => {
        const app = window.liveSocket.owner(el).getHook(el).appliance
        const group = app.conjointRegard.cageLayer
        const subject = group.children.find(part => part.isMesh && part.userData.cage === id)
        const projected = subject.getWorldPosition(subject.position.clone()).project(app.camera)
        const box = app.canvas.getBoundingClientRect()
        const x = box.left + (projected.x + 1) * box.width / 2
        const y = box.top + (1 - projected.y) * box.height / 2
        const target = document.elementFromPoint(x, y)
        const ray = new app.ray.constructor()
        ray.setFromCamera(projected, app.camera)
        const [hit] = ray.intersectObjects(group.children.filter(part => part.isMesh), false)
        const occluded = hit && ray.intersectObjects(app.opaqueParts, false)
          .some(solid => solid.object.parent.visible && solid.distance < hit.distance - .001)
        const control = new group.constructor()
        const foreground = subject.clone()
        foreground.position.copy(subject.getWorldPosition(subject.position.clone())).lerp(ray.ray.origin, .2)
        control.add(foreground)
        control.updateMatrixWorld(true)
        return {
          x, y, hit: hit?.object.userData.cage ?? null, occluded: Boolean(occluded),
          target: target?.id || target?.className || null,
          foregroundRefused: app.conjointRegard.cageHit(ray, [foreground]) === null
        }
      }, id)
      const context = `${width}×${height} · ${id} · ${JSON.stringify(center)}`
      assert.equal(center.target, "at-rest-canvas", context)
      assert.equal(center.hit, id, context)
      assert.equal(center.occluded, false, context)
      assert.equal(center.foregroundRefused, true, context)
      const beforePick = await state()
      await summary(cages).evaluate(element => element.focus({preventScroll: true}))
      if (touch) await page.touchscreen.tap(center.x, center.y)
      else await page.mouse.click(center.x, center.y)
      await page.waitForFunction(id => document.activeElement?.dataset.cageId === id, id)
      await cageStatus.getByText(new RegExp(`${label}.*${id}.*View B.*signed transverse offset`)).waitFor()
      assert.deepEqual(await state(), beforePick)
      return {id, ...center, focus: true, signed: await cageStatus.textContent()}
    }
    const n18 = await checkCenter(18)
    const light = cages.locator("[data-cage-illuminate]")
    const layerStatus = cages.locator("[data-cage-layer-status]")
    const readLayers = () => hook(el => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      const regard = app.conjointRegard
      return regard.cageLayer.children.filter(part => part.visible).map(part => {
        const cage = regard.cageReading.find(entry => entry.id === part.userData.cage)
        if (part.isMesh) return {id: cage.id, glyph: true, centered: part.position.toArray()
          .every((value, axis) => value === cage.native.anchor[axis])}
        const {array} = part.geometry.attributes.position
        const pairs = cage.native.edges
        const boundary = pairs.map(([left]) => left).concat(pairs.map(([, right]) => right).reverse()).flat()
        return {id: cage.id, glyph: false, nativeBoundary: array.length === boundary.length &&
          array.every((value, axis) => Math.abs(value - boundary[axis]) < 1e-5)}
      })
    })
    const observedBeforeLight = observed.length
    await use(light)
    await layerStatus.getByText(/N · layer 18 · Elected layer illuminated.*bound Pocketing/).waitFor()
    assert.equal(await light.getAttribute("aria-pressed"), "true")
    assert.equal(await select(18).getAttribute("aria-pressed"), "true")
    assert.deepEqual(await readLayers(), [
      {id: "inscription-letter-18", glyph: false, nativeBoundary: true},
      {id: "inscription-letter-18", glyph: true, centered: true}
    ])
    assert.equal(observed.length, observedBeforeLight)
    if (width === 1280 && process.env.PSM_CR020_CAPTURE) {
      await cages.screenshot({path: process.env.PSM_CR020_CAPTURE})
    }
    await use(step(1))
    await cageStatus.getByText(/M · MACHINE.*View B/).waitFor()
    await layerStatus.getByText(/M · layer 19 · Elected layer illuminated/).waitFor()
    await node("canvas").scrollIntoViewIfNeeded()
    await state()
    const m19 = await checkCenter(19)
    await use(light)
    assert.equal(await light.getAttribute("aria-pressed"), "false")
    assert.equal((await readLayers()).length, 6)
    await use(step(-1))
    await cageStatus.getByText(/N · SITUATION.*View B/).waitFor()
    await use(step(-1))
    await cageStatus.getByText(/O · SITUATION.*View B/).waitFor()
    await node("canvas").scrollIntoViewIfNeeded()
    await state()
    const o17 = await checkCenter(17)
    const beforeMotion = await state()
    const eventsBeforeMotion = observed.length
    const outRead = cages.locator("[data-cage-read-view]")
    const viewRead = cages.locator("[data-cage-out-reading]")
    await use(outRead)
    const readingBeforeMotion = await viewRead.textContent()
    assert.match(readingBeforeMotion, /View B · inscription-letter-17 · native Regard center/)
    await node("canvas").scrollIntoViewIfNeeded()
    if (touch) {
      await node("canvas").press("ArrowRight")
    } else {
      await page.mouse.move(o17.x, o17.y)
      await page.mouse.down()
      await page.mouse.move(o17.x + 22, o17.y + 10, {steps: 4})
      await page.mouse.up()
    }
    const moved = await state()
    assert.notDeepEqual(moved.pose, beforeMotion.pose)
    assert.deepEqual(moved.standing, beforeMotion.standing)
    assert.equal(await viewRead.textContent(), readingBeforeMotion)
    await use(outRead)
    assert.notEqual(await viewRead.textContent(), readingBeforeMotion)
    assert.equal(observed.length, eventsBeforeMotion)
    await use(cages.locator("[data-cage-return]"))
    assert.deepEqual(await state(), bEntry)
    assert.equal(await summary(cages).evaluate(el => el === document.activeElement), true)
    await use(action("A"))
    assert.deepEqual(await read("A"), a)
    const aEntry = await state()
    await use(summary(cages))
    await use(select(18))
    await cageStatus.getByText(/N · SITUATION.*View A/).waitFor()
    assert.equal(await light.getAttribute("aria-pressed"), "false")
    await use(light)
    assert.equal((await readLayers()).length, 2)
    await use(cages.locator("[data-cage-return]"))
    assert.deepEqual(await state(), aEntry)
    await use(action("return"))
    await conjoint.and(page.locator(":not([open])")).waitFor()
    assert.deepEqual(await state(), perch)
    assert.equal(await summary(conjoint).evaluate(el => el === document.activeElement), true)
    assert.deepEqual(refusedEvents, [])
    assert.deepEqual(errors, [])

    return {
      viewport: [width, height],
      input: touch ? "touch" : "keyboard and pointer",
      sourceLabels,
      authenticatedFileOffered: false,
      signedThereDisclosedWithOneExtentOpen: true,
      accessibleN18AndForwardBackward: true,
      frontPicks: [o17, n18, m19],
      electedNativeLayerIlluminationInBothCharts: true,
      localMotionChangedViewWithoutSendingEvent: true,
      currentRegardReadOnlyWhenElected: true,
      exactCageApproachReturn: true,
      exactNinthReturnAndFocus: true,
      totalAllowedEvents: observed.length,
      pageErrors: errors.length,
      materialWrites: 0
    }
  } finally {
    await context.close()
  }
}

try {
  const served = [
    await ordinary(1280, 920, false),
    await ordinary(390, 844, true),
    await ordinary(844, 390, true)
  ]
  assert.equal((await (await fetch(origin + "/machine/status")).text()).trim(), "PSM private appliance " + build)
  await writeFile(output, JSON.stringify({build, geometry, served}, null, 2) + "\n")
} finally {
  await browser.close()
}
