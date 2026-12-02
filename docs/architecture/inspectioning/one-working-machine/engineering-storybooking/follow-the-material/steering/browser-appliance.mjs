import assert from "node:assert/strict"
import {mkdir} from "node:fs/promises"
import {join} from "node:path"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM})
const base = new URL("?at-rest&registration-witness", process.env.STEERING_URL || "http://127.0.0.1:4216/")
const captureDir = process.env.APPLIANCE_CAPTURE_DIR
if (captureDir) await mkdir(captureDir, {recursive: true})
const first = "rooming:pretend/01/pocketing/01"
const second = "rooming:pretend/01/pocketing/02"

try {
  for (const touch of [true, false]) {
    const viewport = touch ? {width: 390, height: 844} : {width: 1200, height: 940}
    const ctx = await browser.newContext({viewport, hasTouch: touch, isMobile: touch})
    const page = await ctx.newPage()
    const cdp = await ctx.newCDPSession(page)
    const errors = []
    page.on("pageerror", error => errors.push(error.message))
    page.on("console", message => { if (message.type() === "error" && !message.text().includes("Failed to load resource")) errors.push(message.text()) })
    page.on("request", request => {
      if (request.method() !== "GET" || new URL(request.url()).origin !== base.origin) errors.push(request.url())
    })
    const by = id => page.locator("#" + id)
    const click = id => by(id).click()
    const button = name => page.getByRole("button", {name, exact: true})
    const tap = node => touch ? node.tap({timeout: 7000}) : node.click({timeout: 7000})
    const select = (id, value) => by(id).selectOption(value)
    const read = async (id = "human-readback") => JSON.parse(await by(id).textContent())
    const frame = () => read("harbor-readback")
    const details = async (section, name) => {
      const item = by(section).getByText(name, {exact: true})
      if (!await item.evaluate(el => el.parentElement.open)) await item.click()
    }
    const box = async id => {
      const result = await by(id).boundingBox()
      assert.ok(result, id + " must be rendered")
      return result
    }
    async function inViewport(id) {
      const pos = await box(id)
      const window = page.viewportSize()
      assert.ok(pos.x >= 0 && pos.y >= 0 && pos.x + pos.width <= window.width + 1 &&
        pos.y + pos.height <= window.height + 1, id + " leaves the actual viewport " + JSON.stringify(pos))
      return pos
    }
    async function besides(primary, action, limit) {
      const a = await box(primary), b = await box(action)
      const dx = Math.max(0, a.x - b.x - b.width, b.x - a.x - a.width)
      const dy = Math.max(0, a.y - b.y - b.height, b.y - a.y - a.height)
      assert.ok(Math.hypot(dx, dy) <= limit, primary + " and " + action + " are " + Math.hypot(dx, dy) + "px apart")
    }
    async function square() {
      const aperture = await box("geometry")
      assert.ok(Math.abs(aperture.width - aperture.height) < 1.5)
      assert.equal(await by("geometry").getAttribute("viewBox"), "0 0 600 600")
      return aperture
    }
    async function gesture(points) {
      if (touch) {
        const send = (type, p) => cdp.send("Input.dispatchTouchEvent", {type, touchPoints: p ? [{x: p[0], y: p[1], id: 0}] : []})
        await send("touchStart", points[0])
        for (const point of points.slice(1)) await send("touchMove", point)
        await send("touchEnd")
      } else {
        await page.mouse.move(...points[0])
        await page.mouse.down()
        for (const point of points.slice(1)) await page.mouse.move(...point, {steps: 3})
        await page.mouse.up()
      }
    }
    async function drag(id, dx, dy) {
      await by(id).scrollIntoViewIfNeeded()
      const p = await box(id), x = p.x + p.width / 2, y = p.y + p.height / 2
      await gesture([[x, y], [x + dx * .55, y + dy * .55], [x + dx, y + dy]])
    }
    async function capture(name, top = true) {
      if (!touch || !captureDir) return
      if (top) await page.evaluate(() => window.scrollTo(0, 0))
      await page.screenshot({path: join(captureDir, name + ".png"), animations: "disabled"})
    }
    async function settle() {
      await page.waitForFunction(() => JSON.parse(document.querySelector("#mobile-readback").textContent).held === null)
    }
    async function foot() {
      await besides("mobile-text", "harbor-stage-foot", 170)
      await tap(button("Stage held Footing"))
      await tap(button("Confirm local Footing · PRETEND"))
      await settle()
    }
    async function cast(degrees, branch = "presence") {
      if (!await by("human-netting-tools").isVisible()) await tap(button("Observationary Netting"))
      await besides("human-locality", "human-netting-tools", 54)
      await details("human-netting-tools", "THIS HERE HERE and ABOUT")
      await click("harbor-reference")
      await select("harbor-bearing", degrees)
      await click("harbor-about")
      await details("human-netting-tools", "Cast and appoint IF–THEN")
      await besides("harbor-bug-count", "harbor-cast", 135)
      await select("harbor-branch", branch)
      await select("harbor-bow", "sideways")
      await click("harbor-cast")
      assert.match(await by("harbor-terms-status").textContent(), /Prospective/)
    }
    async function evaluate(route, revision, status) {
      const count = (await frame()).terms.length
      await details("human-netting-tools", "Evaluate and Regard a TERM")
      await select("harbor-route", route)
      await select("harbor-revision", revision)
      await click("harbor-run")
      await page.waitForFunction(expected => JSON.parse(document.querySelector("#harbor-readback").textContent).terms.length === expected, count + 1)
      const record = (await frame()).terms.at(-1)
      assert.equal(record.measure.status, status)
      assert.equal(record.receipt, null)
      assert.equal(record.payout, null)
      return record
    }

    await page.goto(base.href)
    await by("human-cob").waitFor()
    assert.equal(await page.evaluate(() => window.scrollY), 0)
    await inViewport("human-identity")
    const origin = await square()
    const body = await inViewport("human-cob")
    assert.ok(body.width >= origin.width * .27)
    const glyph = await page.locator("#geometry .human-cob-face").boundingBox()
    assert.ok(glyph.width >= origin.width * .23)
    assert.ok(Math.abs(glyph.x + glyph.width / 2 - origin.x - origin.width / 2) < 2)
    assert.ok(Math.abs(body.x + body.width / 2 - origin.x - origin.width / 2) < 2)
    assert.equal(await by("human-cob").getAttribute("data-glow"), "aboard")
    assert.equal(await page.locator("#geometry [data-cob=cob][data-form=Globular] [data-point-index]").count(), 4)
    assert.equal(await page.locator("#geometry [data-cob=cob] [data-pointing-able-thing]").count(), 1)
    assert.equal(await page.locator("#geometry .human-cob-glyph").evaluate(el => getComputedStyle(el).animationName), "human-bobbining")
    await page.emulateMedia({reducedMotion: "reduce"})
    assert.equal(await page.locator("#geometry .human-cob-glyph").evaluate(el => getComputedStyle(el).animationName), "none")
    await page.emulateMedia({reducedMotion: "no-preference"})
    await capture("01-opening")
    const initial = await read()
    await inViewport("human-geometry")
    await tap(button("Material geometry"))
    const orbitBefore = await by("geometry").getAttribute("data-orbit")
    await drag("geometry", 48, -33)
    assert.notEqual(await by("geometry").getAttribute("data-orbit"), orbitBefore)
    assert.deepEqual(await read(), initial)
    await tap(button("Return to Ball"))
    await tap(button("Come aboard with the COB"))
    assert.equal(await by("diorama").getAttribute("data-aboard"), "true")
    assert.equal((await read()).room, null)
    await inViewport("mobile-room")
    await besides("human-opening-where", "mobile-room", 12)
    assert.equal(await by("human-opening").getAttribute("data-glow"), "appointment")
    assert.equal(await page.locator("#geometry [data-opening='rooming:pretend/01']").count(), 1)
    await capture("02-opening-one")
    await select("mobile-level", "2")
    assert.equal(await by("human-opening").getAttribute("data-glow"), "withheld")
    assert.ok(await by("mobile-room").isDisabled())
    await select("mobile-level", "0")
    await tap(button("Furnish ROOMING 1"))
    assert.equal((await read()).room, "rooming:pretend/01")

    await tap(button("Take the Needle or recover held Stringing"))
    const draftSquare = await square()
    await by("mobile-text").fill("ROOM " + "continuous-material-and-held-registration ".repeat(2).slice(0, 59))
    assert.equal((await read("mobile-readback")).held.text.length, 64)
    assert.equal((await square()).width, draftSquare.width)
    await by("mobile-text").fill("RO")
    await by("mobile-text").fill("ROOM")
    await capture("03-square-fashioning")
    const held = (await read("mobile-readback")).held
    assert.equal((await read()).berth, "confirm")
    assert.equal(await page.locator("#geometry [data-cob=cob][data-form=Square] .human-cob-face").count(), 1)
    await click("human-restand")
    assert.equal(await by("diorama").getAttribute("data-aboard"), "true")
    assert.equal((await read()).about, "RE-STANDING")
    assert.deepEqual((await read("mobile-readback")).held, held)
    await tap(button("Take the Needle or recover held Stringing"))
    assert.equal(await by("mobile-text").inputValue(), "ROOM")
    await foot()
    await besides("human-locality", "harbor-adjacent", 1)
    await tap(button("Appoint adjacent Pocketing"))
    assert.equal((await read()).pocket, second)
    await drag("human-cob", 0, 75)
    assert.equal((await read()).about, "FROM-STANDING")
    assert.equal(await page.locator("#geometry .human-chain-path").count(), 1)
    await besides("mobile-seam", "mobile-well", 82)
    await besides("mobile-well", "mobile-draw", 8)
    assert.ok(await by("mobile-draw").isDisabled())
    await capture("04-cob-and-well")
    const sourceURL = new URL("local-field-note.txt", page.url()).href
    const note = await (await page.request.get(sourceURL)).body()
    await by("mobile-seam").evaluate(el => el.scrollIntoView({block: "center"}))
    const seam = await box("mobile-seam"), file = await box("mobile-well")
    const x = file.x + file.width / 2, y = file.y + file.height / 2
    await gesture([[x, y], [x, seam.y + seam.height / 2], [x, seam.y - 13]])
    assert.equal((await read("mobile-readback")).held.source.id, "fixture:local-field-note")
    assert.equal((await read("mobile-readback")).operation, null)
    await drag("human-cob", 0, -68)
    assert.equal((await read()).about, "HERE ALONGSIDE")
    assert.equal((await read("mobile-readback")).operation, null)
    await click("mobile-confirm")
    await page.waitForSelector('#diorama[data-working="true"]')
    await settle()
    assert.deepEqual(await (await page.request.get(sourceURL)).body(), note)

    await by("human-files").getByRole("button", {name: "ROOM", exact: true}).click()
    await drag("human-bring-file", 0, -44)
    assert.equal((await read()).workingFrom.term, held.id)
    await by("mobile-text").fill("SE")
    await by("mobile-text").fill("SECOND")
    await foot()
    assert.equal((await read()).pocket, first)
    await cast("30", "through")
    await capture("05-casting-and-conditioning", false)
    const refused = await evaluate("native", "selected", "native refusal")
    assert.deepEqual(refused.visited.map(item => item.index), [0, 24])
    const earlier = await evaluate("crossing", "first", "encounter")
    assert.equal(earlier.result.value, false)
    await details("human-netting-tools", "Bell and outward bearing")
    await click("harbor-bell")
    const later = await evaluate("crossing", "selected", "encounter")
    assert.equal(later.result.value, true)
    assert.equal(later.bell.sounded, true)
    await besides("harbor-bell", "harbor-outward", 105)
    await click("harbor-outward")
    assert.equal((await frame()).outward.at(-1).publication, null)
    assert.deepEqual((await frame()).terms.at(-1), later)
    await tap(button("Harbor"))
    assert.equal(await page.locator("#geometry .harbor-return").count(), 1)
    await select("harbor-history", earlier.id)
    assert.equal((await frame()).showing.record, earlier.id)
    await select("harbor-history", "")
    await capture("06-observationing-harbor")
    await besides("harbor-purchase", "mobile-view-gauge", 8)
    await tap(button("Gauge"))
    assert.equal(await by("diorama").getAttribute("data-scene"), "gauge")
    assert.match(await by("geometry").textContent(), /signed variation/)
    await tap(button("Purchase Surface"))
    const contour = await page.locator("#geometry .helix").first().getAttribute("points")
    await drag("mobile-wedge", -38, 0)
    assert.notEqual(await page.locator("#geometry .helix").first().getAttribute("points"), contour)
    assert.deepEqual((await frame()).terms.at(-1), later)

    const resizeStart = await frame()
    await page.setViewportSize(touch ? {width: 844, height: 390} : {width: 620, height: 730})
    await square()
    await page.evaluate(() => { document.documentElement.style.fontSize = "150%" })
    await square()
    assert.deepEqual(await frame(), resizeStart)
    await cdp.send("Emulation.setPageScaleFactor", {pageScaleFactor: 1.25})
    assert.equal(await page.evaluate(() => visualViewport.scale), 1.25)
    assert.deepEqual(await frame(), resizeStart)
    await cdp.send("Emulation.setPageScaleFactor", {pageScaleFactor: 1})
    await page.evaluate(() => { document.documentElement.style.fontSize = "" })
    await page.setViewportSize(viewport)
    const before = await square()
    if (await by("human-netting-tools").isVisible()) await click("human-pick")
    assert.equal((await square()).width, before.width)
    assert.deepEqual((await frame()).terms, resizeStart.terms)
    await by("human-files").getByRole("button", {name: "Local Field Note", exact: true}).click()
    await cast("-30")
    assert.equal((await frame()).pocket, second)
    const other = await evaluate("crossing", "selected", "encounter")
    assert.equal(other.bugs[0].awake, true)
    assert.equal((await read()).ready.ready, false)
    await tap(button("Framing qualifications"))
    await tap(button("Qualify current ceiling"))
    await tap(button("Qualify prospective entry"))
    assert.equal((await read()).ready.ready, true)
    await besides("harbor-green", "harbor-step", 10)
    await inViewport("harbor-step")
    await capture("07-executive-ready", false)
    await tap(button("RE-STEP"))
    assert.equal((await read()).ready.ready, false)
    assert.match(await by("human-frame-place").textContent(), /Framing 2/)
    assert.equal((await frame()).terms.at(-1).id, other.id)
    assert.deepEqual((await frame()).architecture.aperture.here.span, [4, 4])
    assert.equal(await page.locator("#human-frame #harbor-step").count(), 1)
    assert.deepEqual(errors, [])
    console.log((touch ? "390/844 portrait and landscape" : "1200/620 desktop") +
      ": principal Ball, central same COB, situated controls, Well and File File gestures, viewport and custody, fulfilled and refused encounters, available and successful explicit RE-STEP passed.")
    await ctx.close()
  }
} finally {
  await browser.close()
}
