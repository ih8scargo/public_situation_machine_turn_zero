import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"

const origin = "http://127.0.0.1:4402"
const fixture = "http://127.0.0.1:4450"
const executable = "31ed0c90e4cab4352eebc813abe646a7154f5aad"
const geometry = "b4953629968702c9e07a7a1db1a5f37f847b26b29c78a46261069303cc6b4741"
assert.equal((await (await fetch(origin + "/machine/status")).text()).trim(), "PSM private appliance " + executable)
const {chromium} = await import(process.env.STEERING_PLAYWRIGHT ?? "playwright")
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})

const stats = numbers => {
  const sorted = numbers.slice().sort((a, b) => a - b)
  return {n: sorted.length, median: sorted[Math.ceil(sorted.length / 2) - 1],
    p95: sorted[Math.ceil(sorted.length * .95) - 1], max: sorted.at(-1)}
}

const allowed = (base, event, data) => {
  const context = event === "at-rest-context" &&
    (Object.keys(data).length === 0 || (["ninth-perch", "table"].includes(data.restore) &&
     Object.keys(data).every(key => ["restore", "source", "scope", "geometry_revision", "receiver_revision"].includes(key))))
  const prepared = base === fixture && ((event === "at-rest-native-iii" &&
    ["touch", "swirl", "door", "default-lock", "confirm"].includes(data.action)) ||
    (event === "at-rest-regard" && ["ROOMING/01", "table"].includes(data.address)))
  return context || prepared ||
    (event === "at-rest-conjoint" && ["elect", "A", "B", "return"].includes(data.action)) ||
    (event === "at-rest-sensory" && data.action === "table")
}

async function visit(viewport, selection, exercise, base = origin) {
  assert.equal((await (await fetch(base + "/machine/status")).text()).trim(), "PSM private appliance " + executable)
  const context = await browser.newContext({viewport, reducedMotion: "reduce"})
  const blocked = []
  const requests = []
  const pending = new Map()
  try {
    await context.route("**/*", route => {
      const request = route.request()
      if (new URL(request.url()).origin === base && ["GET", "HEAD"].includes(request.method())) {
        return route.continue()
      }
      blocked.push(request.method())
      return route.abort()
    })
    await context.routeWebSocket("**/live/websocket*", socket => {
      const server = socket.connectToServer()
      socket.onMessage(value => {
        const [, ref, , type, {event, value: data}] = JSON.parse(String(value))
        if (type === "event") {
          if (!allowed(base, event, data)) {
            blocked.push(event)
            return
          }
          const name = event + (data.action ? ":" + data.action : "")
          pending.set(ref, {name, started: performance.now()})
        }
        server.send(value)
      })
      server.onMessage(value => {
        const [, ref, , type] = JSON.parse(String(value))
        const event = pending.get(ref)
        if (type === "phx_reply" && event) {
          pending.delete(ref)
          requests.push({name: event.name, milliseconds: performance.now() - event.started, bytes: Buffer.byteLength(value)})
        }
        socket.send(value)
      })
    })

    const page = await context.newPage()
    page.setDefaultTimeout(12000)
    const started = performance.now()
    assert.equal((await page.goto(base + "/machine/at-rest")).status(), 200)
    await page.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]").waitFor()
    const readyMs = performance.now() - started
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), executable)
    const hook = page.locator("#at-rest-hook")
    if (base === fixture) await prepareTable(page)
    else await hook.evaluate((element, id) => {
      const app = window.liveSocket.owner(element).getHook(element).appliance
      app.sendPreference("at-rest-context", {restore: id, source: app.things.get(id).source}, reply => app.acceptReply(reply))
    }, selection)
    await page.locator(`#at-rest-aperture[data-selected="${selection}"]`).waitFor()

    const stand = () => hook.evaluate(el => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      const base = [...app.meshes.values()].flatMap(mesh => mesh.children.map(part => part.geometry.id))
      return new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(() => resolve({
        view: JSON.parse(app.aperture.dataset.view),
        standing: app.context.standing,
        geometry: app.context.geometry_revision,
        base,
        rendererCalls: app.renderer.info.render.calls
      }))))
    })
    const before = await stand()
    assert.equal(before.geometry, geometry)
    const metrics = await exercise(page, hook, stand, before, requests)
    assert.deepEqual(blocked, [])
    const traffic = Object.fromEntries([...new Set(requests.map(item => item.name))].map(name => {
      const group = requests.filter(item => item.name === name)
      return [name, {milliseconds: stats(group.map(item => item.milliseconds)), bytes: stats(group.map(item => item.bytes))}]
    }))
    return {viewport, readyMs, baseGeometryObjects: before.base.length, metrics, traffic}
  } finally {
    await context.close()
  }
}

async function ninth(page, hook, stand, before, requests) {
  const cameraOnly = await hook.evaluate(async el => {
    const app = window.liveSocket.owner(el).getHook(el).appliance
    const draw = app.draw.bind(app)
    const timings = []
    const next = () => new Promise(requestAnimationFrame)
    app.draw = () => {
      const start = performance.now()
      const frame = draw()
      timings.push(performance.now() - start)
      return frame
    }
    const t0 = Number(app.aperture.dataset.draws)
    try {
      for (let i = 0; i < 24; i++) {
        app.canvas.dispatchEvent(new KeyboardEvent("keydown", {
          key: i % 3 === 2 ? "ArrowLeft" : "ArrowRight", bubbles: true, cancelable: true
        }))
        await next()
      }
      await next()
    } finally {
      app.draw = draw
    }
    return {timings, frames: Number(app.aperture.dataset.draws) - t0}
  })
  const pivoted = await stand()
  assert.notDeepEqual(pivoted.view, before.view)
  assert.deepEqual(pivoted.standing, before.standing)
  assert.deepEqual(pivoted.base, before.base)
  const beforeChart = requests.length
  const cameraEvents = requests.map(item => item.name).filter(name => !name.startsWith("at-rest-context"))
  assert.deepEqual(cameraEvents, [])

  await hook.evaluate(el => {
    const app = window.liveSocket.owner(el).getHook(el).appliance
    const part = app.conjointRegard
    const draw = part.draw.bind(part)
    window.earlineConjoint = []
    part.draw = reading => {
      const prior = part.group.children.map(child => child.geometry.id)
      const started = performance.now()
      draw(reading)
      const elapsed = performance.now() - started
      const ids = part.group.children.map(child => child.geometry.id)
      window.earlineConjoint.push({chart: reading.chart, elapsed,
        previous: prior.length, next: ids.length, reused: ids.filter(id => prior.includes(id)).length,
        optionalClosed: !part.measures.parentElement.open})
    }
  })
  const panel = page.locator("#at-rest-conjoint")
  const summary = panel.locator(":scope > summary")
  const action = name => panel.locator(`[data-conjoint-action="${name}"]`)
  await summary.press("Enter")
  await panel.and(page.locator('[data-chart="A"]')).waitFor()
  const signed = panel.locator("[data-conjoint-measures]")
  const packetA = JSON.parse(await signed.textContent())
  const nativeMarks = packet => packet.sections.map(section =>
    [section.source, section.geometry.map(mark => [mark.kind, mark.points])])
  for (let i = 0; i < 8; i++) {
    await action("B").press("Enter")
    await panel.and(page.locator('[data-chart="B"]')).waitFor()
    const packetB = JSON.parse(await signed.textContent())
    assert.deepEqual(packetA.groundward, packetB.groundward)
    assert.deepEqual(packetA.material, packetB.material)
    assert.deepEqual(nativeMarks(packetA), nativeMarks(packetB))
    await action("A").press("Enter")
    await panel.and(page.locator('[data-chart="A"]')).waitFor()
    assert.deepEqual(JSON.parse(await signed.textContent()), packetA)
  }
  await action("return").press("Enter")
  await panel.and(page.locator(":not([open])")).waitFor()
  assert.equal(await summary.evaluate(el => el === document.activeElement), true)
  const returned = await stand()
  assert.deepEqual(returned.view, pivoted.view)
  assert.deepEqual(returned.standing, pivoted.standing)
  assert.deepEqual(returned.base, before.base)

  const drawings = await page.evaluate(() => window.earlineConjoint)
  assert.ok(drawings.every(entry => entry.optionalClosed))
  assert.ok(drawings.slice(1).every(entry => entry.previous > 0 && entry.reused === 0))
  const unusedSignedDetail = await page.evaluate(packet => {
    return Array.from({length: 24}, () => {
      const t0 = performance.now()
      const length = JSON.stringify(packet, null, 2).length
      return {duration: performance.now() - t0, length}
    })
  }, packetA)
  return {
    cameraOnlyRenderedFrames: cameraOnly.frames, cameraDrawMs: stats(cameraOnly.timings),
    cameraOnlyConjointEvents: cameraEvents.length,
    ordinaryConjointEventsAfterCamera: requests.length - beforeChart,
    overlayDrawMs: stats(drawings.map(row => row.elapsed)),
    overlayObjectsPerChart: stats(drawings.map(row => row.next)),
    reusedOverlayGeometries: 0, sameNativeOverlayPointsAcrossCharts: true, exactReturnAndFocus: true,
    optionalJSONFormattingMs: stats(unusedSignedDetail.map(row => row.duration)),
    optionalFormattedCharacters: unusedSignedDetail[0].length
  }
}

async function prepareTable(page) {
  // This sequence runs only on the synthetic 4450 fixture.
  const local = page.locator("#at-rest-native-iii")
  const button = name => local.locator(`[data-native-iii="${name}"]`)
  await local.locator(":scope > summary").press("Enter")
  await button("touch").press("Enter")
  await page.locator('#at-rest-native-iii[data-phase="seated"]').waitFor()
  const canvas = page.locator("#at-rest-canvas")
  await canvas.evaluate(el => el.scrollIntoView({block: "center"}))
  const room = await canvas.evaluate(el => {
    const {x, y, width, height} = el.getBoundingClientRect()
    for (let i = 0; i < 12; i++) {
      const angle = i * Math.PI / 6
      if (document.elementFromPoint(x + width * (.5 + .18 * Math.cos(angle)),
        y + height * (.5 + .18 * Math.sin(angle))) === el) return {x, y, width, height, angle}
    }
  })
  assert.ok(room)
  for (let i = 0; i <= 26; i++) {
    const angle = room.angle + i * Math.PI * 1.75 / 26
    await page.mouse.move(room.x + room.width * (.5 + .18 * Math.cos(angle)),
      room.y + room.height * (.5 + .18 * Math.sin(angle)))
    if (i === 0) await page.mouse.down()
  }
  await page.mouse.up()
  await page.locator('#at-rest-native-iii[data-phase="within"]').waitFor()
  await local.locator('[data-native-door="ROOMING/01"]').press("Enter")
  await page.locator('#at-rest-aperture[data-selected="ROOMING/01"]').waitFor()
  await button("door").press("Enter")
  await page.locator('#at-rest-native-iii[data-phase="rooming"]').waitFor()
  await button("default-lock").waitFor()
  await button("default-lock").press("Enter")
  await button("confirm").waitFor()
  await button("confirm").press("Enter")
  const status = page.locator("#at-rest-native-status")
  await status.filter({hasText: "Pocketing 1 confirmed"}).waitFor().catch(async error => {
    throw new Error("Synthetic Paper setup: " + (await status.textContent()), {cause: error})
  })
  const things = page.locator("#at-rest-things")
  if (!await things.evaluate(el => el.open)) await things.locator(":scope > summary").press("Enter")
  await page.locator('#at-rest-thing-list [data-thing="table"]').press("Enter")
}

async function paper(page, hook, stand, before, requests) {
  const panel = page.locator("#at-rest-table-plane")
  await panel.locator("summary").press("Enter")
  await panel.and(page.locator('[data-paper="ready"]')).waitFor()
  await hook.evaluate(el => {
    const app = window.liveSocket.owner(el).getHook(el).appliance
    const plane = app.tablePlane
    const paint = plane.paint.bind(plane)
    const draw = plane.draw.bind(plane)
    window.earlinePaper = []
    plane.paint = () => {
      const prior = plane.contour
      const started = performance.now()
      paint()
      window.earlinePaper.push({paintMs: performance.now() - started,
        sameContour: prior === plane.contour, count: plane.contour.segments.length})
    }
    plane.draw = () => {
      const prior = plane.drawing.map(child => child.geometry.id)
      const started = performance.now()
      draw()
      const next = plane.drawing.map(child => child.geometry.id)
      Object.assign(window.earlinePaper.at(-1), {drawMs: performance.now() - started,
        reusedGeometry: next.filter(id => prior.includes(id)).length})
    }
  })
  const framesBefore = requests.length
  for (let i = 0; i < 12; i++) await panel.locator(`[data-table-vertex="${i % 4}"]`).press("Enter")
  const framesAfter = requests.length
  assert.equal(framesAfter, framesBefore)
  const readings = (await page.evaluate(() => window.earlinePaper)).filter(row => row.drawMs !== undefined)
  assert.equal(readings.length, 12)
  assert.ok(readings.every(row => !row.sameContour && row.count === 4 && row.reusedGeometry === 0))
  await panel.locator("[data-table-return]").press("Enter")
  await panel.and(page.locator(":not([open])")).waitFor()
  const returned = await stand()
  assert.deepEqual(returned.view, before.view)
  assert.deepEqual(returned.standing, before.standing)
  assert.deepEqual(returned.base, before.base)
  assert.equal(await page.locator("#at-rest-paper-table-canvas").count(), 0)
  return {recreatedContours: readings.length, newThreeGeometriesOnEveryElection: true,
    electionNetworkReplies: 0, paintMs: stats(readings.map(row => row.paintMs)),
    drawMs: stats(readings.map(row => row.drawMs)), exactReturn: true}
}

try {
  const desktop = await visit({width: 1280, height: 920}, "ninth-perch", ninth)
  const narrow = await visit({width: 390, height: 844}, "ninth-perch", ninth)
  const paperTable = await visit({width: 1280, height: 920}, "table", paper, fixture)
  await writeFile(process.argv[2], JSON.stringify({executable, geometry, desktop, narrow, paperTable}, null, 2) + "\n")
} finally {
  await browser.close()
}
