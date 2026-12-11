import assert from "node:assert/strict"
import {createHash} from "node:crypto"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const build = process.env.PSM_REHEARSAL_BUILD
const url = process.env.PSM_REHEARSAL_URL || "http://127.0.0.1:4393/machine/at-rest"
assert.match(build ?? "", /^[a-f0-9]{40}$/)
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-gl=angle", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const candidates = {
  two: [[4,3.4,-1],[7,4.02,-3]], monitor: [[5,4.4,-1],[8,4.02,-4]],
  flat: [[1.12,4.28,-1],[4.12,4.02,-3.88]], inscribed: [[1.6,4.28,-1],[4.6,4.02,-3.88]]
}
const reports = []

function near(actual, expected) {
  assert.equal(actual.length, expected.length)
  assert.ok(actual.every((value, i) => Math.abs(value - expected[i]) < 1e-12),
    `Expected ${actual} at ${expected}`)
}

function retained(state) {
  return [state.address, state.side, state.revision, state.view, state.cob, state.purchase,
    state.sourceReview, state.selectedCell, state.selectedFacet, state.presentation.camera]
}

function moved(first, last) {
  return last.presentation.cobPixel.slice(0, 2).map((x, i) =>
    Math.round((x - first.presentation.cobPixel[i]) * 10000) / 10000)
}

try {
  for (const [width, height, touch] of [[1280,900,false], [390,844,true], [844,390,true]]) {
    const context = await browser.newContext({viewport: {width, height}, hasTouch: touch})
    const page = await context.newPage()
    page.setDefaultTimeout(12000)
    const errors = [], writes = [], serverOperations = []
    page.on("pageerror", e => errors.push(e.message))
    page.on("request", r => {
      if (!["GET", "HEAD"].includes(r.method())) writes.push(r.method())
    })
    page.on("websocket", s => s.on("framesent", frame => {
      if (String(frame.payload).includes('"event"')) serverOperations.push("LiveView event")
    }))
    await page.goto(url)
    await page.waitForFunction(() => document.querySelector("#shell-aperture")?.dataset.witness)
    const main = page.locator("#appliance-shell")
    assert.equal(await main.getAttribute("data-build"), build)
    const standing = await main.getAttribute("data-standing")
    const monotonicStart = await page.evaluate(() => performance.now())
    const canvas = page.locator("#shell-theatre")
    const shell = page.locator("#shell-aperture")
    const state = async () => JSON.parse(await shell.getAttribute("data-witness"))
    const press = selector => page.locator(selector).press("Enter")
    const tap = selector => touch ? page.locator(selector).tap() : page.locator(selector).click()
    const grip = page.locator("#shell-presentation-grip")
    const pixelHash = async () => createHash("sha256").update(await canvas.evaluate(el => el.toDataURL())).digest("hex")

    const outer = await grip.evaluate(el => {
      const grip = el.getBoundingClientRect(), aperture = document.querySelector("#shell-recess").getBoundingClientRect()
      return grip.bottom <= aperture.top &&
        document.elementFromPoint(grip.x + grip.width / 2, grip.y + grip.height / 2) === el
    })
    assert.equal(outer, true)
    async function drag(dx, dy, cancel = false) {
      const box = await grip.boundingBox()
      const x = Math.round(box.x + box.width / 2), y = Math.round(box.y + box.height / 2)
      if (touch) {
        const input = await context.newCDPSession(page)
        const send = (type, points) => input.send("Input.dispatchTouchEvent", {type, touchPoints: points})
        await send("touchStart", [{x,y,id: 1}])
        for (const f of [.4,.8,1]) await send("touchMove", [{x: x + f*dx, y: y + f*dy, id: 1}])
        await send(cancel ? "touchCancel" : "touchEnd", [])
        await input.detach()
      } else {
        await page.mouse.move(x,y)
        await page.mouse.down()
        await page.mouse.move(x+dx,y+dy,{steps: 5})
        if (cancel) await page.keyboard.press("Escape")
        await page.mouse.up()
      }
    }

    await press("#shell-regard-1")
    await press("#shell-cob")
    await canvas.press("i")
    await press("#shell-needle")
    const initial = await state()
    assert.equal(initial.sourceReview?.office, "needle")
    assert.ok(initial.purchase)
    const initiallyRendered = await pixelHash()
    await drag(0,-20)
    const up = await state()
    assert.deepEqual(retained(up), retained(initial))
    assert.deepEqual(up.presentation.offset, [0,-20])
    assert.deepEqual(moved(initial,up), [0,-20])
    assert.notEqual(await pixelHash(), initiallyRendered)
    await drag(28,0)
    const across = await state()
    assert.deepEqual(retained(across), retained(initial))
    assert.deepEqual(moved(initial,across), [28,-20])
    await drag(24,20,true)
    assert.deepEqual((await state()).presentation.offset, [28,-20])
    await tap("#shell-presentation-center")
    assert.deepEqual(await state(), initial)
    assert.equal(await pixelHash(), initiallyRendered)
    await drag(-20,20)
    const down = await state()
    assert.deepEqual(retained(down), retained(initial))
    assert.deepEqual(moved(initial,down), [-20,20])
    await page.setViewportSize({width: width+12, height: height+12})
    await page.waitForFunction(([w,h]) =>
      JSON.parse(document.querySelector("#shell-aperture").dataset.witness).viewport.join() === [w,h].join(),
      [width+12,height+12])
    assert.deepEqual((await state()).presentation.offset, [-20,20])
    assert.deepEqual((await state()).view, initial.view)
    await tap("#shell-presentation-center")
    await press("[data-site-return]")

    const squares = []
    for (const [choice, [a,b]] of Object.entries(candidates)) {
      const before = await state(), pixels = await pixelHash()
      await press("#shell-four-squares")
      assert.equal((await state()).sourceReview.stage, "elect")
      await page.locator("#shell-four-approach").selectOption(choice)
      const from = await state()
      assert.equal(from.sourceReview.stage, "from")
      await tap("#shell-four-advance")
      const through = await state()
      assert.equal(through.sourceReview.stage, "through")
      near(through.sourceReview.signedPoint, from.side === "A" ? a : b)
      await tap("#shell-four-advance")
      const toward = await state()
      assert.equal(toward.sourceReview.stage, "toward")
      assert.notEqual(toward.side, from.side)
      near(toward.sourceReview.signedPoint, from.side === "A" ? b : a)
      assert.deepEqual(toward.purchase, before.purchase)
      await tap("#shell-four-advance")
      assert.deepEqual(await state(), before)
      assert.equal(await pixelHash(), pixels)
      assert.equal(await page.locator(":focus").getAttribute("id"), "shell-four-squares")
      squares.push({choice, through: through.sourceReview.signedPoint, reciprocal: toward.sourceReview.signedPoint})
    }
    await drag(18,16)
    await press("#shell-cob")
    assert.equal((await state()).purchase, null)
    assert.deepEqual((await state()).presentation.offset, [18,16])
    await press("#shell-cob")
    assert.ok((await state()).purchase)
    assert.deepEqual((await state()).presentation.offset, [18,16])
    await tap("#shell-presentation-center")
    assert.equal(await shell.locator("canvas").count(), 1)
    assert.equal(await main.getAttribute("data-standing"), standing)
    assert.ok(await page.evaluate(() => performance.now()) > monotonicStart)
    assert.deepEqual([errors,writes,serverOperations], [[],[],[]])
    reports.push({viewport: [width,height], input: touch ? "emulated touch" : "desktop pointer and keyboard",
      exteriorHit: outer, pixelOffsets: [moved(initial,up),moved(initial,across),moved(initial,down)], canceledExactly: true,
      centerAndCanvasReturnedExactly: true, resizeRetainedViewAndOffset: true, sameNativeStanding: true,
      cobReacquiredWhileOffset: true, browserElapsedClockAdvanced: true, squares, errors,writes,serverOperations})
    await context.close()
  }
  console.log(JSON.stringify({build,reports},null,2))
} finally {
  await browser.close()
}
