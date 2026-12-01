import assert from "node:assert/strict"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const url = new URL("?at-rest&witness", process.env.STEERING_URL || "http://127.0.0.1:4216/")
const executablePath = process.env.STEERING_CHROMIUM
const browser = await chromium.launch(executablePath ? {executablePath} : {})
const seamSource = "./local-field-note.txt"
const first = "rooming:pretend/01/pocketing/01"
const second = "rooming:pretend/01/pocketing/02"

try {
  for (const mobile of [true, false]) {
    const viewport = mobile ? {width: 390, height: 844} : {width: 1100, height: 930}
    const context = await browser.newContext({viewport, hasTouch: mobile, isMobile: mobile})
    const page = await context.newPage()
    const cdp = await context.newCDPSession(page)
    const failures = []
    page.on("pageerror", error => failures.push(error.message))
    page.on("request", request => {
      if (request.method() !== "GET" || new URL(request.url()).origin !== url.origin) failures.push(request.url())
    })
    const by = id => page.locator("#" + id)
    const clickNode = node => mobile ? node.tap() : node.click()
    const click = id => clickNode(by(id))
    const detail = name => clickNode(by("harbor-controls").locator("summary").filter({hasText: name}))
    const select = (id, value) => by(id).selectOption(value)
    const read = async (id = "harbor-readback") => JSON.parse(await by(id).textContent())
    const record = async () => (await read()).terms.at(-1)
    const isGreen = async () => (await by("harbor-green").getAttribute("data-ready")) === "true"
    async function square() {
      const box = await by("geometry").boundingBox()
      assert.ok(Math.abs(box.width - box.height) < 2, JSON.stringify(box))
      assert.equal(await by("geometry").getAttribute("viewBox"), "0 0 600 600")
      assert.ok(await page.evaluate(() => document.documentElement.scrollWidth <= document.documentElement.clientWidth + 1))
    }
    async function pointer(points) {
      if (mobile) {
        const send = (type, p) => cdp.send("Input.dispatchTouchEvent", {type,
          touchPoints: p ? [{x: p[0], y: p[1], id: 0}] : []})
        await send("touchStart", points[0])
        for (const p of points.slice(1)) await send("touchMove", p)
        await send("touchEnd")
      } else {
        await page.mouse.move(...points[0])
        await page.mouse.down()
        for (const p of points.slice(1)) await page.mouse.move(...p, {steps: 2})
        await page.mouse.up()
      }
    }
    async function drag(id, dx, dy) {
      await by(id).scrollIntoViewIfNeeded()
      const {x, y, width, height} = await by(id).boundingBox()
      const from = [x + width / 2, y + height / 2]
      return pointer([from, [from[0] + dx / 2, from[1] + dy / 2], [from[0] + dx, from[1] + dy]])
    }
    async function addFoot(prefix, final) {
      await click("mobile-cob")
      await by("mobile-text").fill(prefix)
      await by("mobile-text").fill(final)
      await click("harbor-stage-foot")
      await click("harbor-confirm-foot")
      assert.equal((await read("mobile-readback")).held, null)
    }
    async function evaluate(route, revision, status) {
      const count = (await read()).terms.length
      await select("harbor-route", route)
      await select("harbor-revision", revision)
      await click("harbor-run")
      await page.waitForFunction(previous => {
        const next = JSON.parse(document.getElementById("harbor-readback").textContent)
        return next.terms.length === previous + 1
      }, count)
      const actual = await record()
      assert.equal(actual.measure.status, status)
      assert.equal(actual.receipt, null)
      assert.equal(actual.payout, null)
      assert.deepEqual(actual.path.map(item => item.index), [0, 24, 48, 72, 96, 120, 144])
      return actual
    }
    async function condition(degrees, branch = "presence", count = "2", orientation = "shoulder") {
      await click("harbor-reference")
      await select("harbor-bearing", degrees)
      await click("harbor-about")
      await select("harbor-branch", branch)
      await select("harbor-bug-count", count)
      await select("harbor-bow", orientation)
      await click("harbor-cast")
      assert.match(await by("harbor-terms-status").textContent(), /Prospective/)
    }

    await page.goto(url.href)
    await by("computing").waitFor({state: "visible"})
    await square()
    const initial = await read()
    await drag("geometry", 48, -29)
    assert.notEqual(JSON.parse(await by("geometry").getAttribute("data-orbit")).yaw, 0)
    assert.deepEqual(await read(), initial)
    assert.deepEqual(initial.architecture.aperture.here.span, [4, 4])
    assert.notDeepEqual(initial.architecture.zero.frame, initial.architecture.zero.cob)
    await click("mobile-aboard")
    await click("mobile-room")
    await click("harbor-open")
    await detail("Footings, ceiling and prospective entry")
    await addFoot("RO", "ROOM")
    await click("harbor-adjacent")
    const fixtureUrl = new URL(seamSource, page.url())
    const fixture = await (await page.request.get(fixtureUrl.href)).body()
    await by("mobile-seam").evaluate(el => el.scrollIntoView({block: "center"}))
    const tile = await by("mobile-well").boundingBox()
    const seam = await by("mobile-seam").boundingBox()
    const x = tile.x + tile.width / 2, y = tile.y + tile.height / 2
    await pointer([[x, y], [x, y - 18], [x, seam.y + seam.height / 2], [x, seam.y - 11]])
    assert.equal((await read("mobile-readback")).held.source.id, "fixture:local-field-note")
    await by("mobile-confirm").click()
    await page.waitForFunction(() => JSON.parse(document.getElementById("mobile-readback").textContent).held === null)
    assert.deepEqual(await (await page.request.get(fixtureUrl.href)).body(), fixture)
    assert.equal((await read()).pocket, second)
    await clickNode(by("mobile-files").getByRole("button", {name: "ROOM", exact: true}))
    await addFoot("SE", "SECOND")
    assert.equal((await read()).pocket, first)
    await click("harbor-step")
    assert.equal(await isGreen(), false)
    assert.match(await by("harbor-green").textContent(), /TWO particular Pocketings/)

    await detail("THIS HERE HERE and ABOUT")
    await detail("Cast and appoint IF–THEN")
    await detail("Evaluate and Regard a TERM")
    await detail("Bell and outward bearing")
    await click("harbor-reference")
    const original = (await read()).reference
    await select("harbor-plane", "longitudinal")
    await select("harbor-corner", "2")
    await condition("30", "through", "2", "sideways")
    const current = (await read()).reference
    assert.equal(current.previous, original.id)
    await select("harbor-reference-history", original.id)
    assert.equal((await read()).showing.reference.id, original.id)
    await select("harbor-reference-history", "")
    assert.equal((await read()).showing.reference.id, current.id)

    const miss = await evaluate("miss", "selected", "non-encounter")
    assert.equal(miss.ground, null)
    assert.match(miss.result.subsequent, /withheld/)
    const refused = await evaluate("native", "selected", "native refusal")
    assert.deepEqual(refused.visited.map(item => item.index), [0, 24])
    assert.equal(refused.measure.refusal.solid, "cb:seat")
    await click("harbor-bell")
    const earlier = await evaluate("crossing", "first", "encounter")
    assert.equal(earlier.bugs[0].awake, true)
    assert.equal(earlier.bugs[1].awake, false)
    assert.equal(earlier.bell.sounded, false)
    const later = await evaluate("crossing", "selected", "encounter")
    assert.equal(later.bell.sounded, true)
    assert.equal(later.condition.window.bow.orientation, "sideways")
    assert.notEqual(later.turn, earlier.turn)

    await click("harbor-view-b")
    assert.equal(await by("geometry").getAttribute("data-harbor-view"), "B")
    assert.equal(await page.locator("#geometry .harbor-return").count(), 1)
    await select("harbor-history", earlier.id)
    assert.equal((await read()).showing.record, earlier.id)
    assert.match(await by("harbor-bell-status").textContent(), /waiting/)
    await select("harbor-history", "")
    assert.equal((await read()).showing.record, later.id)
    await click("harbor-view-a")
    assert.equal(await page.locator("#geometry .harbor-face").count(), 1)
    assert.deepEqual(await record(), later)

    await click("harbor-purchase")
    const contour = await page.locator("#geometry .helix").first().getAttribute("points")
    await drag("mobile-wedge", -38, 0)
    assert.notEqual(await page.locator("#geometry .helix").first().getAttribute("points"), contour)
    assert.deepEqual(await record(), later)
    await click("harbor-outward")
    assert.equal((await read()).outward.at(-1).publication, null)
    assert.deepEqual(await record(), later)

    await click("harbor-view-b")
    const beforeResize = await read()
    await page.setViewportSize(mobile ? {width: 844, height: 390} : {width: 620, height: 760})
    await square()
    assert.deepEqual(await read(), beforeResize)
    await page.evaluate(() => { document.documentElement.style.fontSize = "150%" })
    await square()
    assert.deepEqual(await read(), beforeResize)
    await cdp.send("Emulation.setPageScaleFactor", {pageScaleFactor: 1.25})
    assert.equal(await page.evaluate(() => visualViewport.scale), 1.25)
    assert.deepEqual(await read(), beforeResize)
    await cdp.send("Emulation.setPageScaleFactor", {pageScaleFactor: 1})
    await page.evaluate(() => { document.documentElement.style.fontSize = "" })
    await page.setViewportSize(viewport)
    await square()

    await clickNode(by("mobile-files").getByRole("button", {name: "Local Field Note", exact: true}))
    await select("harbor-plane", "transverse")
    await select("harbor-corner", "1")
    await condition("-30", "presence", "3")
    const firstCast = (await read()).condition
    await select("harbor-bug-count", "1")
    await click("harbor-cast")
    assert.equal((await read()).condition.bugs.length, 1)
    await select("harbor-condition-history", firstCast.id)
    assert.equal((await read()).showing.condition, firstCast.id)
    assert.match(await by("harbor-bugs-status").textContent(), /3 Bugs/)
    await select("harbor-condition-history", "")
    await select("harbor-bug-count", "3")
    await click("harbor-cast")
    const p2 = await evaluate("crossing", "selected", "encounter")
    assert.equal(p2.condition.bugs.length, 3)
    assert.equal(p2.condition.about.degrees, -30)
    assert.equal(p2.pocket, second)
    await click("harbor-step")
    assert.match(await by("harbor-green").textContent(), /ceiling/)
    await click("harbor-ceiling")
    assert.match(await by("harbor-green").textContent(), /prospective entry/)
    await click("harbor-entry")
    assert.equal(await isGreen(), true)
    const ready = await read()
    assert.deepEqual(ready.readiness.evidence, [later.id, p2.id])
    assert.deepEqual(ready.architecture.zero.frame, initial.architecture.zero.frame)
    await click("harbor-step")
    const framed = await read()
    assert.equal(await isGreen(), false)
    assert.notDeepEqual(framed.architecture.zero.frame, initial.architecture.zero.frame)
    assert.deepEqual(framed.terms, ready.terms)
    assert.deepEqual(framed.architecture.zero.cob, initial.architecture.zero.cob)
    assert.equal(framed.architecture.purchase.calibrated.extent, 6)
    assert.deepEqual(failures, [])
    console.log(mobile ? "Portrait touch, rotated landscape, enlarged text and browser page scale passed." :
      "Desktop and narrow desktop pointer, enlarged text and browser page scale passed.")
    await context.close()
  }
  console.log("Harbor browser passed: exact TERM recall, separate Bell, signed pivot, two Pocketings, derived green and explicit framed succession.")
} finally {
  await browser.close()
}
