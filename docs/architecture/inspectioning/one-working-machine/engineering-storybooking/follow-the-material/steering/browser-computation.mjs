import assert from "node:assert/strict"
import {createHash} from "node:crypto"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const url = new URL("?at-rest&witness", process.env.STEERING_URL || "http://127.0.0.1:4216/")
const executablePath = process.env.STEERING_CHROMIUM
const browser = await chromium.launch(executablePath ? {executablePath} : {})
const zero = "rooming:pretend/01"
const high = "rooming:pretend/17"

try {
  for (const mobile of [true, false]) {
    const viewport = mobile ? {width: 390, height: 844} : {width: 1100, height: 930}
    const context = await browser.newContext({viewport, hasTouch: mobile, isMobile: mobile})
    const page = await context.newPage()
    const cdp = mobile ? await context.newCDPSession(page) : null
    const problems = []
    page.on("pageerror", error => problems.push(error.message))
    page.on("request", request => {
      if (request.method() !== "GET" || new URL(request.url()).origin !== url.origin) problems.push(request.url())
    })
    const by = id => page.locator("#" + id)
    const press = async id => mobile ? by(id).tap() : by(id).click()
    const select = (id, value) => by(id).selectOption(value)
    const detail = id => by(id).locator(":scope > summary").click()
    const read = async () => JSON.parse(await by("mobile-readback").textContent())
    const orbit = async () => JSON.parse(await by("geometry").getAttribute("data-orbit"))
    const roomIds = async () => Object.keys(JSON.parse(await by("inhabitation-readback").textContent()).rooms)
    const sameReadings = async () => {
      const fields = id => by(id).evaluate(el => ({...el.dataset}))
      assert.deepEqual(await fields("mobile-upper"), await fields("mobile-lower"))
      assert.equal(await by("mobile-upper-reading").textContent(), await by("mobile-lower-reading").textContent())
    }
    const square = async id => {
      const {width, height} = await by(id).boundingBox()
      assert.ok(Math.abs(width - height) < 2, id + " " + width + " vs. " + height)
      assert.ok(width <= viewport.width)
    }
    async function path(points) {
      if (mobile) {
        const send = (type, values) => cdp.send("Input.dispatchTouchEvent", {
          type, touchPoints: values.map(([x, y], id) => ({x, y, id})),
        })
        await send("touchStart", [points[0]])
        for (const point of points.slice(1)) await send("touchMove", [point])
        await send("touchEnd", [])
      } else {
        await page.mouse.move(...points[0])
        await page.mouse.down()
        for (const point of points.slice(1)) await page.mouse.move(...point)
        await page.mouse.up()
      }
    }
    async function center(id) {
      await by(id).scrollIntoViewIfNeeded()
      const {x, y, width, height} = await by(id).boundingBox()
      return [x + width / 2, y + height / 2]
    }
    async function drag(id, dx, dy) {
      const [x, y] = await center(id)
      return path([[x, y], [x + dx / 2, y + dy / 2], [x + dx, y + dy]])
    }
    async function waitForResult(status) {
      await page.waitForFunction(expected => {
        const record = JSON.parse(document.getElementById("mobile-readback").textContent)
        return !record.operation && record.last?.status === expected
      }, status)
      const {last} = await read()
      assert.equal(await by("mobile-cob").getAttribute("data-form"), "globular")
      assert.equal(last.actualAcquisitionDelta, 0)
      assert.equal(last.receipt, null)
      assert.equal(last.payout, null)
      assert.deepEqual(last.path.map(station => station.index), [0, 24, 48, 72, 96, 120, 144])
      return last
    }
    function fieldNote() {
      return page.request.get(new URL("local-field-note.txt", page.url()).href).then(async response => {
        assert.equal(response.status(), 200)
        return response.body()
      })
    }

    await page.goto(url.href)
    await by("computing").waitFor({state: "visible"})
    await square("geometry")
    await square("mobile-apron")
    assert.equal(await by("mobile-cob").isDisabled(), true)
    const starting = await read()
    await drag("geometry", 46, -32)
    assert.notEqual((await orbit()).yaw, 0)
    if (mobile) {
      const [x, y] = await center("geometry")
      const before = (await orbit()).distance
      await cdp.send("Input.dispatchTouchEvent", {type: "touchStart", touchPoints: [
        {x: x - 25, y, id: 0}, {x: x + 25, y, id: 1},
      ]})
      await cdp.send("Input.dispatchTouchEvent", {type: "touchMove", touchPoints: [
        {x: x - 48, y, id: 0}, {x: x + 48, y, id: 1},
      ]})
      await cdp.send("Input.dispatchTouchEvent", {type: "touchEnd", touchPoints: []})
      assert.ok((await orbit()).distance < before)
    } else {
      const before = (await orbit()).distance
      await page.mouse.wheel(0, -130)
      await page.waitForFunction(distance => JSON.parse(document.getElementById("geometry").dataset.orbit).distance < distance, before)
      await page.keyboard.down("Shift")
      await drag("geometry", 28, 13)
      await page.keyboard.up("Shift")
      assert.notEqual((await orbit()).x, 0)
    }
    assert.deepEqual(await read(), starting)
    assert.deepEqual(await roomIds(), [])

    await press("mobile-aboard")
    await select("mobile-level", "2")
    await press("mobile-room")
    assert.deepEqual(await roomIds(), [])
    await press("mobile-draw")
    assert.equal((await read()).held, null)
    await select("mobile-level", "0")
    await press("mobile-room")
    assert.deepEqual(await roomIds(), [zero])
    await select("mobile-level", "2")
    await press("mobile-room")
    assert.deepEqual(await roomIds(), [zero, high])

    const [dialX, dialY] = await center("mobile-dial")
    await path([[dialX + 40, dialY], [dialX + 37, dialY + 15], [dialX + 28, dialY + 28]])
    assert.equal((await read()).reference.id, "next:rooming:pretend/18")
    assert.deepEqual(await roomIds(), [zero, high])
    await sameReadings()
    await select("mobile-level", "0")
    await press("mobile-cob")
    assert.equal(await by("mobile-cob").getAttribute("data-form"), "square")
    await by("mobile-text").fill("AMBER")
    await detail("mobile-voice")
    await by("mobile-transcript").fill("AMBER THREAD")
    await press("mobile-use-transcript")
    const held = (await read()).held
    assert.equal(held.revision, 2)
    assert.equal(held.lastInput, "simulated voice transcript")
    assert.equal(held.fashioning.receivingRoom, zero)
    assert.equal((await read()).operation, null)
    const beforeNavigation = await orbit()
    await press("mobile-next")
    assert.equal((await read()).reference.id, "next:rooming:pretend/02")
    assert.deepEqual((await read()).held, held)
    assert.deepEqual(await orbit(), beforeNavigation)
    await sameReadings()
    await press("mobile-aboard")
    assert.deepEqual((await read()).held, held)
    await press("mobile-aboard")
    await by("mobile-files").getByRole("button", {name: "AMBER THREAD"}).click()
    const beforeInspect = await read()
    await drag("geometry", -26, 20)
    assert.deepEqual(await read(), beforeInspect)

    await press("mobile-native")
    await page.waitForSelector("#mobile-cob[data-form=travelling]")
    assert.equal((await read()).operation.kind, "stringing")
    const refused = await waitForResult("refused")
    assert.equal(refused.native.solid, "cb:seat")
    assert.ok(Math.abs(refused.native.margin + .15) < 1e-12)
    assert.match(await by("mobile-action").textContent(), /-0\.150000/)
    assert.deepEqual((await read()).held, held)
    await select("mobile-receiver", high)
    assert.equal((await read()).held.fashioning.receivingRoom, zero)
    await press("mobile-reappoint")
    assert.equal((await read()).held.fashioning.receivingRoom, high)
    assert.deepEqual((await read()).held.predecessorReceiving, [held.fashioning])
    await press("mobile-confirm")
    await waitForResult("staged")
    assert.equal((await read()).reference.staging.here.id, high)
    assert.notEqual((await read()).reference.staging.here.id, (await read()).reference.staging.next.id)
    assert.equal((await read()).held, null)

    await detail("mobile-netting")
    await press("mobile-appoint-window")
    const shoulder = (await read()).window
    assert.equal(shoulder.bow.orientation, "shoulder")
    assert.equal(shoulder.evaluation, null)
    assert.equal(await by("mobile-bug").getAttribute("data-awake"), "false")
    await select("mobile-bow", "sideways")
    await press("mobile-appoint-window")
    const sideways = (await read()).window
    assert.equal(sideways.predecessor, shoulder.id)
    assert.deepEqual(sideways.bow.corners, shoulder.bow.corners)
    await drag("mobile-wedge", -37, 0)
    assert.equal((await read()).reference.bearing, "TOWARD FROM")
    assert.deepEqual((await read()).window, sideways)
    await sameReadings()
    await press("mobile-evaluate")
    await waitForResult("unfulfilled")
    assert.equal(await by("mobile-bug").getAttribute("data-awake"), "false")
    await select("mobile-evaluation", "selected")
    await press("mobile-evaluate")
    await waitForResult("fulfilled")
    assert.equal(await by("mobile-bug").getAttribute("data-awake"), "true")
    await drag("mobile-wedge", 75, 0)
    assert.equal((await read()).window.bow.orientation, "sideways")
    assert.equal((await read()).reference.bearing, "TOWARD TOWARD")
    await sameReadings()

    const bytes = await fieldNote()
    await press("mobile-well")
    assert.equal((await read()).reference.from.id, "fixture:local-field-note")
    assert.equal(await by("mobile-read-source").getAttribute("href"), "./local-field-note.txt")
    assert.equal((await read()).held, null)
    await by("mobile-seam").evaluate(el => el.scrollIntoView({block: "center"}))
    const note = await by("mobile-well").boundingBox()
    const seam = await by("mobile-seam").boundingBox()
    const x = note.x + note.width / 2, y = note.y + note.height / 2
    await path([[x, y], [x, y - 16], [x, y - 30]])
    assert.equal((await read()).held, null)
    await path([[x, y], [x, y - 27], [x, seam.y + seam.height / 2], [x, seam.y - 12]])
    const drawn = (await read()).held
    assert.equal(drawn.source.id, "fixture:local-field-note")
    assert.equal(drawn.source.revision, createHash("sha256").update(bytes).digest("hex"))
    assert.equal(drawn.staging, undefined)
    assert.equal((await read()).operation, null)
    assert.equal(await page.locator(".draw-ghost").count(), 0)
    await drag("mobile-wedge", 0, 36)
    for (const [extent, difference] of [[4, -.5], [6, 0], [8, .5]]) {
      const record = await read()
      assert.equal(record.extent.extent, extent)
      assert.ok(Math.abs(record.extent.signedRadiusDifference - difference) < 1e-12)
      assert.equal(record.extent.fixedSix, 6)
      assert.equal(record.extent.interpolationLaw, null)
      assert.deepEqual(record.held, drawn)
      await sameReadings()
      if (extent !== 8) await drag("mobile-wedge", 0, -36)
    }
    await press("mobile-confirm")
    await waitForResult("staged")
    assert.equal((await read()).reference.from.id, drawn.source.id)
    assert.deepEqual(await fieldNote(), bytes)
    assert.deepEqual(problems, [])
    console.log(viewport.width + "×" + viewport.height + " Chromium passed: independent " +
      (mobile ? "touch orbit/pinch" : "pointer orbit/pan/zoom") +
      ", rotary, retained Fashioning, native refusal, PRETEND staging, reciprocal Netting, SEAM drag, and pivoted FOUR/SIX/EIGHT.")
    await context.close()
  }
} finally {
  await browser.close()
}
