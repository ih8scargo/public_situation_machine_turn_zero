import assert from "node:assert/strict"
import {mkdir} from "node:fs/promises"
import {join} from "node:path"
import registration from "./registration.json" with {type: "json"}

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM})
const url = new URL("?at-rest&registration-witness", process.env.STEERING_URL || "http://127.0.0.1:4216/")
const images = process.env.APPLIANCE_CAPTURE_DIR
if (images) await mkdir(images, {recursive: true})

try {
  for (const touch of [true, false]) {
    const viewport = touch ? {width: 390, height: 844} : {width: 1180, height: 920}
    const session = await browser.newContext({viewport, hasTouch: touch, isMobile: touch})
    const page = await session.newPage()
    const cdp = await session.newCDPSession(page)
    const by = id => page.locator("#" + id)
    const errors = []
    const read = async id => JSON.parse(await by(id).textContent())
    const act = node => touch ? node.tap() : node.click()
    const details = async (id, summary) => {
      const node = by(id).getByText(summary, {exact: true})
      if (!await node.evaluate(el => el.parentElement.open)) await node.click()
    }
    const locate = async id => {
      const box = await by(id).boundingBox()
      assert.ok(box, id)
      return box
    }
    const capture = async name => {
      if (images && touch) await page.screenshot({path: join(images, name + ".png"), animations: "disabled"})
    }
    const select = (id, value) => by(id).selectOption(value)
    async function drag(points, cancel = false) {
      if (touch) {
        const send = (type, p) => cdp.send("Input.dispatchTouchEvent", {type,
          touchPoints: p ? [{x: p[0], y: p[1], id: 0}] : []})
        await send("touchStart", points[0])
        for (const point of points.slice(1)) await send("touchMove", point)
        await send(cancel ? "touchCancel" : "touchEnd")
      } else {
        await page.mouse.move(...points[0])
        await page.mouse.down()
        for (const point of points.slice(1)) await page.mouse.move(...point, {steps: 3})
        if (cancel) {
          await by("human-cob").dispatchEvent("pointercancel")
          // Release the actual device without bringing the pointer back onto the control.
          await page.mouse.move(2, viewport.height - 2, {steps: 3})
        }
        await page.mouse.up()
      }
    }
    const bodyPoints = async dy => {
      const box = await locate("human-cob")
      const x = box.x + box.width / 2, y = box.y + box.height / 2
      return [[x, y], [x, y + dy * .6], [x, y + dy]]
    }

    page.on("pageerror", error => errors.push(error.message))
    page.on("request", req => { if (req.method() !== "GET" || new URL(req.url()).origin !== url.origin) errors.push(req.url()) })
    await page.goto(url.href)
    await by("human-cob").waitFor()
    const body = page.locator("#geometry [data-cob=cob]")
    assert.equal(await body.getAttribute("data-recovery"), registration.recovery.revision)
    assert.equal(await body.locator(".human-cob-face").getAttribute("d"), registration.recovery.paths[0])
    assert.equal(await body.locator("[data-point-index]").count(), 4)
    assert.equal(await body.locator("[data-pointing-able-thing] path").count(), 2)
    const before = await read("human-readback")
    await act(by("human-geometry"))
    assert.equal(await by("diorama").getAttribute("data-scene"), "registered")
    assert.ok(await by("register-thing").locator("option").count() >= 181)
    assert.equal((await read("human-readback")).room, null)
    await page.evaluate(() => window.scrollTo(0, 0))
    await capture("12-complete-at-rest")
    const projectedBridge = page.locator("#geometry polyline[data-registration=bridge]").first()
    const registeredOutline = await projectedBridge.getAttribute("points")
    const aperture = await locate("geometry")
    const pivot = [aperture.x + aperture.width * .45, aperture.y + aperture.height * .46]
    await drag([pivot, [pivot[0] + 30, pivot[1] - 7], [pivot[0] + 60, pivot[1] - 17]])
    await page.waitForFunction(points => document.querySelector("#geometry polyline[data-registration=bridge]")?.getAttribute("points") !== points, registeredOutline)
    assert.deepEqual(await read("human-readback"), before)
    await act(by("orbit-home"))
    await select("register-thing", "bridge")
    await act(by("register-approach"))
    await details("register-details", "Inspect the Registrationing here")
    assert.equal((await read("register-readback"))["THIS ONE THING"][0], "AI:bridge")
    assert.ok((await read("register-readback"))["THROUGHBY WHAT"].some(rel => rel.id === "AR-20"))
    const bridgeReadback = await read("register-readback")
    assert.equal(bridgeReadback["constituted exchange"].station.station, 24)
    assert.ok(bridgeReadback["signed monitor-mediated regard"].incoming.signed < 0)
    assert.ok(bridgeReadback["signed monitor-mediated regard"].returning.signed > 0)
    const square = await locate("geometry")
    const panel = await locate("register-details")
    assert.ok(panel.y >= square.y + square.height - 2)
    assert.ok(Math.abs(square.width - square.height) < 1.5)
    assert.ok(await page.locator("#geometry [data-registration=bridge]").count())
    await page.evaluate(() => window.scrollTo(0, 0))
    await capture("08-registered-bridge")
    await act(by("register-withdraw"))
    assert.equal(await by("register-details").evaluate(el => el.open), false)
    assert.ok(await page.locator("#geometry [data-registration=bridge]").count())
    assert.deepEqual(await read("human-readback"), before)
    await select("register-thing", "table-footings")
    assert.match(await by("register-disposition").textContent(), /HELD.*Missing/)
    assert.ok(await by("register-approach").isDisabled())
    await select("register-thing", "table")
    await details("register-details", "Inspect the Registrationing here")
    assert.deepEqual((await read("register-readback"))["FROM WHERE"][0], [6, 3.02, -2])
    assert.deepEqual((await read("register-readback"))["Table divisions"].divisions,
      [{diameter: 1, radius: .5}, {diameter: 2, radius: 1}, {diameter: 3, radius: 1.5}])
    await select("label-mode", "off")
    const visiblePaths = await page.locator("#geometry [data-registration]").count()
    assert.ok(visiblePaths > 100)
    assert.equal(await page.locator("#geometry [data-label]:visible").count(), 0)
    await act(by("human-geometry"))
    await act(by("human-cob"))
    await act(by("mobile-room"))

    await details("human-flooring", "Appoint a Flooring relation")
    await by("human-flooring-input").fill("The Groundward Theatre")
    await act(by("human-flooring-appoint"))
    assert.match(await by("human-flooring-name").textContent(), /FLOORING ZERO · The Groundward Theatre/)
    await by("human-flooring-input").fill("Theatre revised")
    await act(by("human-flooring-appoint"))
    assert.equal((await read("human-readback")).flooring.previous.name, "The Groundward Theatre")
    await select("head", "15")
    await by("human-cob").scrollIntoViewIfNeeded()
    const relaxed = await read("human-readback")
    await drag(await bodyPoints(78), true)
    assert.deepEqual(await read("human-readback"), relaxed)
    assert.equal((await read("mobile-readback")).held, null)
    await drag(await bodyPoints(78))
    assert.equal(await by("geometry").getAttribute("data-cob-side"), "under")
    assert.equal(await page.locator("#geometry [data-pointer-side=over]").count(), 1)
    assert.equal(await page.locator("#geometry [data-form=Square] [data-point-index]").count(), 4)
    assert.equal(await page.locator("#geometry [data-exchange=through-way]").count(), 1)
    const left = await locate("human-groundward"), right = await locate("human-yt")
    assert.ok(left.x + left.width <= right.x + 1)
    assert.equal((await read("mobile-readback")).held, null)
    await page.evaluate(() => window.scrollTo(0, 0))
    await capture("11-through-seam")
    const source = new URL("local-field-note.txt", page.url()).href
    const bytes = await (await page.request.get(source)).body()
    await by("mobile-well").click()
    await by("mobile-draw").click()
    const held = (await read("mobile-readback")).held
    assert.equal(held.source.id, "fixture:local-field-note")
    assert.equal(held.originatingImpression.length, 1)
    const initial = held.originatingImpression[0]
    assert.ok(initial.heading[1] !== 0)
    await select("head", "-15")
    assert.deepEqual((await read("mobile-readback")).held.originatingImpression, [initial])
    await by("human-bearing-appoint").click()
    assert.equal((await read("mobile-readback")).held.originatingImpression[1].predecessor, initial.id)
    await by("human-cob").scrollIntoViewIfNeeded()
    await drag(await bodyPoints(-77))
    const preStaging = await read("human-readback")
    assert.equal(preStaging.phase, "Globular")
    assert.equal(preStaging.exchange.committed, false)
    assert.ok(preStaging.exchange.side.signed > 0)
    assert.equal(preStaging.exchange.receiver.pocket, held.fashioning.originRoom + "/pocketing/01")
    assert.equal(await page.locator("#geometry [data-exchange=over-bridge]").count(), 1)
    assert.equal(await page.locator("#geometry [data-receiver]").count(), 1)
    const opening = await locate("human-opening"), qualification = await locate("human-executive-at-cob")
    assert.ok(qualification.x + qualification.width <= opening.x ||
      qualification.y + qualification.height <= opening.y || opening.y + opening.height <= qualification.y)
    assert.equal((await read("mobile-readback")).operation, null)
    await page.evaluate(() => window.scrollTo(0, 0))
    await capture("09-prepared-return")
    await by("mobile-confirm").click()
    await page.waitForFunction(() => JSON.parse(document.querySelector("#mobile-readback").textContent).held === null)
    assert.deepEqual(await (await page.request.get(source)).body(), bytes)
    assert.equal((await read("human-readback")).exchange.committed, true)
    await by("human-pick").click()
    await details("human-netting-tools", "THIS HERE HERE and ABOUT")
    await by("harbor-reference").click()
    await by("harbor-about").click()
    await details("human-netting-tools", "Cast and appoint IF–THEN")
    await by("harbor-cast").click()
    await details("human-netting-tools", "Evaluate and Regard a TERM")
    await by("harbor-run").click()
    await page.waitForFunction(() => JSON.parse(document.querySelector("#harbor-readback").textContent).terms.length === 1)
    const result = await read("harbor-readback")
    assert.equal(result.terms[0].measure.status, "encounter")
    const tube = (await read("human-readback")).tube
    assert.equal(tube.id, tube.tube)
    assert.equal(tube.tube, tube.pocketing)
    await by("human-table-compare").click()
    assert.equal(await page.locator("#geometry [data-table-division]").count(), 3)
    await select("human-table-division", "2")
    await by("human-bug-relation").click()
    assert.match(await by("human-table-relation").textContent(), /division 2/)
    await by("geometry").evaluate(el => el.scrollIntoView({block: "start"}))
    const purchase = await locate("human-bug-relation")
    const start = [purchase.x + purchase.width / 2, purchase.y + purchase.height / 2]
    assert.ok(start[1] < viewport.height, "Bug control visible alongside the Table")
    const ring = page.locator("#geometry [data-table-division='1']")
    const drop = await ring.evaluate(el => {
      const matrix = el.getScreenCTM()
      for (let i = 0; i < 24; i++) {
        const point = el.getPointAtLength(el.getTotalLength() * i / 24).matrixTransform(matrix)
        if (document.elementFromPoint(point.x, point.y) === el) return [point.x, point.y]
      }
      return null
    })
    assert.ok(drop, "Table ONE has a visible pointed extent")
    await drag([start, [(start[0] + drop[0]) / 2, (start[1] + drop[1]) / 2], drop])
    assert.match(await by("human-table-relation").textContent(), /division 1/)
    await select("human-table-division", "3")
    const box = await locate("geometry")
    const miss = [box.x + 22, box.y + box.height * .75]
    await drag([start, [(start[0] + miss[0]) / 2, (start[1] + miss[1]) / 2], miss])
    assert.match(await by("human-table-relation").textContent(), /division 1/)
    assert.deepEqual((await read("harbor-readback")).terms, result.terms)
    await page.evaluate(() => window.scrollTo(0, 0))
    await capture("10-table-comparison")
    assert.deepEqual(errors, [])

    await page.route("**/composition.json", async route => {
      const response = await route.fetch()
      const value = await response.json()
      value.things.find(x => x.id === "table").anchor[1] += 1
      await route.fulfill({response, json: value})
    })
    await page.reload()
    await page.waitForFunction(() => document.querySelector("#standing").textContent.startsWith("Registrationing refusal"))
    assert.equal(await by("human-cob").isVisible(), false)
    await session.close()
    console.log((touch ? "Touch" : "Desktop") + " · complete local registry, historic form, source-displacement refusal, retained bearing, prepared signed return and separate Table Bug relation passed.")
  }
} finally {
  await browser.close()
}
