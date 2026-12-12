import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"
import {setTimeout as delay} from "node:timers/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT ?? "playwright")
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const profiles = [
  [4400, "241d61a88a580ba00dc1bfe206568cb56e92a969"],
  [4399, "ab0888fa756bf6980055af78964d3b9283e9502a"]
]
const readEvents = new Set(["at-rest-circuit-read", "at-rest-stage-one-read"])

async function witness(port, build, width, height, touch) {
  const origin = `http://127.0.0.1:${port}`
  const ctx = await browser.newContext({viewport: {width, height}, hasTouch: touch, reducedMotion: "reduce"})
  const denied = [], events = [], errors = []
  await ctx.route("**/*", route => {
    const request = route.request()
    if (new URL(request.url()).origin === origin && ["GET", "HEAD"].includes(request.method())) return route.continue()
    denied.push(request.method())
    return route.abort()
  })
  await ctx.routeWebSocket("**/live/websocket*", socket => {
    const endpoint = socket.connectToServer()
    socket.onMessage(message => {
      const row = JSON.parse(String(message))
      if (row[3] === "event") {
        if (!readEvents.has(row[4]?.event)) { denied.push(row[4]?.event); return }
        const {office, id, action, chart, station} = row[4].value
        events.push({office, id, action, chart, station})
      }
      endpoint.send(message)
    })
    endpoint.onMessage(message => socket.send(message))
  })

  try {
    const page = await ctx.newPage()
    page.setDefaultTimeout(8000)
    const cdp = touch ? await ctx.newCDPSession(page) : null
    page.on("pageerror", error => errors.push(error.name))
    const status = await ctx.request.get(origin + "/machine/status")
    assert.match(await status.text(), new RegExp(build))
    await page.goto(origin + "/machine/at-rest?regard=diorama")
    const main = page.locator("#appliance-shell")
    const button = name => page.locator("#shell-" + name)
    const root = button("aperture"), canvas = button("theatre")
    const act = name => touch ? button(name).tap() : button(name).click()
    const state = () => root.getAttribute("data-witness").then(JSON.parse)
    const focus = () => page.evaluate(() => document.activeElement.id)
    const awaitCircuit = id => page.waitForFunction(id =>
      JSON.parse(document.querySelector("#shell-aperture").dataset.witness).circuit?.id === id, id)
    const point = async wanted => {
      await canvas.scrollIntoViewIfNeeded()
      return canvas.evaluate((el, wanted) => {
        const box = el.getBoundingClientRect()
        const hook = window.liveSocket.owner(el).getHook(el.closest("#shell-aperture"))
        for (let v = .12; v < .88; v += .025) for (let u = .12; u < .88; u += .025) {
          const clientX = Math.round(box.x + u * box.width)
          const clientY = Math.round(box.y + v * box.height)
          const query = {clientX, clientY, pointerType: "mouse"}
          if (document.elementFromPoint(clientX, clientY) !== el || hook.theatre.purchaseAt(query)) continue
          const hit = hook.theatre.pick(query)
          if (wanted === "free" || hit?.thing === wanted) return {x: clientX, y: clientY}
        }
        return null
      }, wanted)
    }
    const contact = async (p, milliseconds) => {
      if (touch) {
        await cdp.send("Input.dispatchTouchEvent", {type: "touchStart", touchPoints: [p]})
        if (milliseconds) await delay(milliseconds)
        await cdp.send("Input.dispatchTouchEvent", {type: "touchEnd", touchPoints: []})
      } else {
        await page.mouse.move(p.x, p.y)
        await page.mouse.down()
        if (milliseconds) await delay(milliseconds)
        await page.mouse.up()
      }
    }
    await page.waitForFunction(() => window.liveSocket?.isConnected() && document.querySelector("#shell-aperture")?.dataset.witness)
    assert.equal(await main.getAttribute("data-build"), build)
    const standing = await main.getAttribute("data-standing")
    assert.equal(JSON.parse(standing).identity, "fresh")
    const custody = await main.getAttribute("data-stage-context")
    const packet = await root.getAttribute("data-source")
    const contract = await root.getAttribute("data-circuit-registration").then(JSON.parse)
    const zero = await state()

    const touchSeat = await point("seat")
    const election = []
    for (const dwellMs of [0, 750]) {
      const contactCode = touchSeat ? "native seat hit" : "source-tethered Seat control"
      if (touchSeat) await contact(touchSeat, dwellMs)
      else if (touch) await button("traversaling-seat").tap()
      else await button("traversaling-seat").press("Enter")
      await awaitCircuit("seat")
      const s = await state()
      assert.equal(s.stageOne.advance.direction, "ADVANCING-MENTING")
      assert.equal(s.stageOne.leg, null)
      assert.deepEqual(s.view, zero.view)
      election.push({contact: contactCode, dwellMs: touchSeat ? dwellMs : null, advance: s.stageOne.advance.id, chart: s.side})
      await button("circuit-title").press("Escape")
      assert.deepEqual(await state(), zero)
    }

    await act("reciprocal")
    const grip = button("presentation-grip")
    await grip.press("ArrowRight")
    await grip.press("ArrowDown")
    await page.waitForFunction(() => JSON.parse(document.querySelector("#shell-aperture")
      .dataset.witness).presentation.offset.every(value => value === 24))
    const offset = await state()
    assert.equal(offset.side, "B")
    assert.ok(offset.presentation.offset.some(value => value !== 0))
    await button("traversaling-seat").focus()
    await page.keyboard.press("Enter")
    await awaitCircuit("seat")
    const hold = await state()
    assert.deepEqual(hold.view, offset.view)
    await act("circuit-framing")
    await awaitCircuit("what-for")
    const query = (office, id, extra = {}) => root.evaluate((el, query) => {
      const hook = window.liveSocket.owner(el).getHook(el)
      return new Promise(resolve => hook.pushEvent("at-rest-circuit-read", query, resolve))
    }, {office, id, chart: "B", revision: build, geometry_revision: contract.geometry_revision, ...extra})
    const a = (await query("framing", "what-for", {chart: "A"})).reading
    const b = (await query("framing", "what-for")).reading
    assert.deepEqual(a.offices, b.offices)
    assert.deepEqual(b.interval, [6, 0, 6])
    assert.equal(b.receipt, null)
    assert.equal(b.actual_acquisition, false)
    const framing = await state()
    await act("lock-from")
    await awaitCircuit("from")
    await act("bar-plus")
    const forwardLock = await query("lock", "from", {station: 5})
    const inverseLock = await query("lock", "toward", {station: -5})
    assert.equal(forwardLock.reading.station, 5)
    assert.equal(inverseLock.reading.station, -5)
    const signedFrom = forwardLock.reading.signed.B
    const signedToward = inverseLock.reading.signed.B
    assert.notDeepEqual(signedFrom.held, signedToward.held)
    assert.equal(signedFrom.degrees, -signedToward.degrees)
    assert.deepEqual(signedFrom.returning, signedFrom.approaching.toReversed())
    assert.deepEqual(signedToward.returning, signedToward.approaching.toReversed())
    const heldTransport = await query("re-step", "what-for")
    const outside = await query("lock", "from", {station: 6})
    assert.equal(heldTransport.refusal, "held_consequential_or_unqualified")
    assert.equal(outside.refusal, "outside_bar")
    const pastLock = await state()
    assert.deepEqual(pastLock.view, framing.view)
    assert.deepEqual(pastLock.presentation.offset, offset.presentation.offset)
    await act("shake-off")
    assert.deepEqual(await state(), offset)
    assert.equal(await focus(), "shell-traversaling-seat")

    await button("stage-begin").focus()
    await page.keyboard.press("Enter")
    await act("stage-wedge")
    const wedge = await state()
    await act("stage-around")
    assert.equal((await state()).enrichedStageOne.index.degrees, 24)
    await act("stage-swirl")
    const swirl = await state()
    assert.deepEqual(swirl.view, wedge.view)
    const p = await point("free")
    assert.ok(p)
    if (touch) {
      await cdp.send("Input.dispatchTouchEvent", {type: "touchStart", touchPoints: [p]})
      await cdp.send("Input.dispatchTouchEvent", {type: "touchMove", touchPoints: [{x: p.x + 16, y: p.y + 12}]})
      await cdp.send("Input.dispatchTouchEvent", {type: "touchCancel", touchPoints: []})
    } else {
      await page.mouse.move(p.x, p.y)
      await page.mouse.down()
      await page.mouse.move(p.x + 16, p.y + 12)
      await page.keyboard.press("Escape")
      await page.mouse.up()
    }
    assert.deepEqual(await state(), swirl)
    await button("stage-buttoning").locator("summary").press("Enter")
    await act("stage-pending")
    await page.waitForFunction(() =>
      JSON.parse(document.querySelector("#shell-aperture").dataset.witness).enrichedStageOne.phase?.phase === "pending")
    await act("stage-opening")
    await page.waitForFunction(() =>
      JSON.parse(document.querySelector("#shell-aperture").dataset.witness).enrichedStageOne.phase?.phase === "opening-refused")
    const phaseText = (await button("stage-phase").textContent()).replace(/\s+/g, " ").trim()
    await act("stage-return")
    assert.deepEqual(await state(), offset)
    assert.equal(await focus(), "shell-stage-begin")
    assert.equal(await main.getAttribute("data-standing"), standing)
    assert.equal(await main.getAttribute("data-stage-context"), custody)
    assert.equal(await root.getAttribute("data-source"), packet)
    assert.deepEqual(errors, [])
    assert.deepEqual(denied, [])
    return {port, build, viewport: [width, height], touch, election,
      geometry: contract.geometry_revision, entry: {side: offset.side, offset: offset.presentation.offset},
      framing: {interval: b.interval, acquired: b.actual_acquisition, receipt: b.receipt},
      locks: {from: forwardLock.reading.holdings, toward: inverseLock.reading.holdings,
        signedEndpoints: [signedFrom.held, signedToward.held],
        signedDegrees: [signedFrom.degrees, signedToward.degrees],
        sourceLength: [signedFrom.road.source_length, signedToward.road.source_length],
        authoredRevision: [signedFrom.revision, signedToward.revision],
        reversedPointOrder: true,
        stationRangeRefusal: outside.refusal, separateReStepRefusal: heldTransport.refusal, viewHeld: true},
      swirl: {office: swirl.enrichedStageOne.index.office, degrees: swirl.enrichedStageOne.index.degrees, sameViewAsWedge: true},
      opening: phaseText, exactDragCancellation: true, exactReturnsAndFocus: true,
      unchangedStandingAndCustody: true, observedReadEvents: events}
  } finally { await ctx.close() }
}

try {
  const cases = []
  for (const profile of profiles) {
    for (const viewport of [[1280, 900, false], [390, 844, true], [844, 390, true]]) {
      const result = await witness(...profile, ...viewport)
      cases.push(result)
      process.stderr.write(`${result.port} ${result.viewport.join("×")} passed\n`)
    }
  }
  await writeFile(process.argv[2], JSON.stringify({cases}, null, 2) + "\n")
} finally { await browser.close() }
