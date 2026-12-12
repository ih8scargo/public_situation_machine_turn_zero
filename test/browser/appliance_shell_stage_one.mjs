import assert from "node:assert/strict"
import {createHash} from "node:crypto"
import {mkdir, writeFile} from "node:fs/promises"
import {join} from "node:path"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entry = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4397/machine/at-rest"
const build = process.env.THIRTIETH_EXPECT_BUILD
const folder = process.env.WITNESS_SCREENSHOTS
assert.match(build, /^[a-f0-9]{40}$/)
if (folder) await mkdir(folder, {recursive: true})
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const near = (a, b, tolerance = 1e-7) => assert.ok(Math.abs(a - b) <= tolerance, `${a} differs from ${b}`)
const closePoint = (a, b) => a.forEach((value, axis) => near(value, b[axis]))
const report = []

try {
  for (const [width, height, touch] of [[1280, 900, false], [390, 844, true], [844, 390, true]]) {
    const page = await browser.newPage({viewport: {width, height}, hasTouch: touch})
    page.setDefaultTimeout(10000)
    const cdp = touch ? await page.context().newCDPSession(page) : null
    const errors = [], operations = [], writes = []
    page.on("pageerror", error => errors.push(error.message))
    page.on("request", request => {
      if (!["GET", "HEAD"].includes(request.method())) writes.push(request.method())
    })
    page.on("websocket", socket => socket.on("framesent", ({payload}) => {
      if (typeof payload === "string" && JSON.parse(payload)[3] === "event") operations.push(payload)
    }))
    const by = id => page.locator(`#shell-${id}`)
    const activate = locator => touch ? locator.tap() : locator.click()
    const click = id => activate(by(id))
    const aperture = by("aperture"), canvas = by("theatre"), note = by("ninth")
    const state = () => aperture.getAttribute("data-witness").then(JSON.parse)
    const status = () => by("optical-status").textContent()
    const hash = async () => createHash("sha256")
      .update(await canvas.evaluate(node => node.toDataURL())).digest("hex")
    const shot = name => folder && aperture.screenshot({path: join(folder, `${name}-${width}.png`)})
    const standing = () => page.locator("#appliance-shell").getAttribute("data-standing")
    const direct = (id, revision) => aperture.evaluate((element, [id, revision]) => {
      window.liveSocket.owner(element).getHook(element).advanceCorner(id, revision)
    }, [id, revision])

    await page.goto(entry)
    await page.locator("#shell-aperture[data-witness]").waitFor()
    assert.equal(await page.locator("#appliance-shell").getAttribute("data-build"), build)
    assert.equal(await aperture.locator("canvas").count(), 1)
    assert.equal(await by("cob").count(), 1)
    const ground = await standing()
    const source = await aperture.getAttribute("data-source")
    const optics = await aperture.getAttribute("data-optical-registration").then(JSON.parse)
    const manifest = await aperture.getAttribute("data-primitive-registration").then(JSON.parse)
    assert.equal(manifest.addresses.length, 29)
    assert.equal(optics.revision, manifest.revision)
    const zero = await state()
    const pixels = await hash()
    assert.equal(zero.stageOne.frame, "EIGHT")
    assert.equal(zero.purchase, null)
    assert.equal(zero.stageOne.whole, true)
    const fit = (snapshot, box) => {
      const [x, y] = snapshot.stageOne.protectedBounds
      assert.ok(x[0] >= 0 && y[0] >= 0 && x[1] <= box.width && y[1] <= box.height)
    }
    fit(zero, await canvas.boundingBox())
    await shot("around-eight")
    if (touch) {
      const corner = await by("corner-nw").boundingBox()
      const x = Math.round(corner.x + corner.width / 2), y = Math.round(corner.y + corner.height / 2)
      await cdp.send("Input.dispatchTouchEvent", {type: "touchStart", touchPoints: [{x, y}]})
      await cdp.send("Input.dispatchTouchEvent", {type: "touchMove", touchPoints: [{x: x + 52, y}]})
      await cdp.send("Input.dispatchTouchEvent", {type: "touchEnd", touchPoints: []})
      assert.equal(page.url(), entry)
      assert.deepEqual(await state(), zero)
    }
    await click("source-approach")
    assert.match(await status(), /requires the current directed ADVANCE/)
    assert.deepEqual(await state(), zero)
    await by("approach").press("Enter")
    assert.equal((await state()).stageOne.leg.step, "whole")
    await click("withdraw")
    assert.deepEqual(await state(), zero)
    assert.equal(await hash(), pixels)
    await click("shake-off")

    const courseSamples = []
    for (const side of ["A", "B"]) {
      if (side === "B") await click("reciprocal")
      const entering = await state()
      assert.equal(entering.side, side)
      for (const course of optics.corners) {
        const origin = await state()
        const canvasBefore = await hash()
        await activate(page.locator(`[data-corner=${course.label}]`))
        const advanced = await state()
        assert.deepEqual(advanced.nativeEye, origin.nativeEye)
        assert.equal(advanced.stageOne.advance.id, course.id)
        assert.equal(advanced.stageOne.advance.direction, side === "A" ? "UP FROM" : "DOWN TOWARD")
        assert.ok(course.lower.finite_incidence.every(hit => hit.inside && hit.parameter > 0))
        assert.ok(course.upper.versus_lower_plane.every(hit => hit.parameter < 0))
        assert.equal(course.mounted_receiver, null)
        closePoint(advanced.stageOne.advance.target, side === "A" ? course.endpoint.a : course.lower.origin.a)
        await click("source-approach")
        const joined = await state()
        assert.equal(joined.stageOne.leg.step, "NINTH entry")
        closePoint(joined.nativeEye, side === "A" ? course.lower.origin.a : course.endpoint.a)
        await click("source-approach")
        const half = await state()
        assert.equal(half.stageOne.leg.step, "HALF")
        near(half.stageOne.leg.distance, .5)
        assert.deepEqual(half.stageOne.leg.from, joined.nativeEye)
        await click("source-approach")
        const next = await state()
        near(next.stageOne.leg.distance, .5)
        assert.deepEqual(next.stageOne.leg.from, half.nativeEye)
        if (!touch && course.label === "upper-left") {
          for (let i = 0; i < 16; i++) {
            const prior = await state()
            await click("source-approach")
            if (/no further|stopped at/.test(await status())) {
              assert.deepEqual(await state(), prior)
              assert.match(await status(), /no further clear HALF/)
              break
            }
            near((await state()).stageOne.leg.distance, .5)
            assert.ok(i < 14, "HALF must stop at its finite endpoint")
          }
        } else {
          await click("withdraw")
          assert.deepEqual(await state(), half)
          await click("withdraw")
          assert.deepEqual(await state(), joined)
          await click("withdraw")
          assert.deepEqual(await state(), advanced)
        }
        await click("shake-off")
        assert.deepEqual(await state(), origin)
        assert.equal(await hash(), canvasBefore)
        courseSamples.push({source: course.id, chart: side, entry: joined.nativeEye,
          half: half.stageOne.leg, subsequent: next.stageOne.leg, exactReturn: true})
      }
    }
    await click("reciprocal")
    assert.equal((await state()).side, "A")

    await direct(optics.corners[0].id, "stale")
    assert.match(await status(), /revision changed/)
    await direct(optics.corners[0].id + "/unregistered", build)
    assert.match(await status(), /no admitted/)
    await click("regard-6")
    const six = await state()
    assert.equal(six.stageOne.frame, "SIX")
    assert.equal(await page.locator("[data-corner]:visible").count(), 0)
    await direct(optics.corners[0].id, build)
    assert.match(await status(), /FROM EIGHT alone/)
    assert.deepEqual(await state(), six)
    await click("approach")
    assert.equal((await state()).stageOne.leg.step, "whole")
    await click("withdraw")
    assert.deepEqual(await state(), six)
    await click("shake-off")

    await click("regard-0")
    await activate(note.locator("#shell-wedging"))
    const four = await state()
    assert.equal(four.stageOne.frame, "FOUR")
    await direct(optics.corners[0].id, build)
    assert.match(await status(), /FROM EIGHT alone/)
    assert.deepEqual(await state(), four)
    await click("approach")
    await click("withdraw")
    assert.deepEqual(await state(), four)
    await click("shake-off")

    const grip = by("presentation-grip"), center = by("presentation-center")
    await grip.scrollIntoViewIfNeeded()
    assert.equal(await grip.evaluate(node => getComputedStyle(node).touchAction), "none")
    const point = await grip.boundingBox()
    const start = {x: Math.round(point.x + point.width / 2), y: Math.round(point.y + point.height / 2)}
    const move = async (mode = "release") => {
      if (touch) {
        await cdp.send("Input.dispatchTouchEvent", {type: "touchStart", touchPoints: [start]})
        await cdp.send("Input.dispatchTouchEvent", {type: "touchMove", touchPoints: [{x: start.x + 42, y: start.y + 56}]})
        await cdp.send("Input.dispatchTouchEvent", {type: mode === "cancel" ? "touchCancel" : "touchEnd", touchPoints: []})
      } else {
        await page.mouse.move(start.x, start.y)
        await page.mouse.down()
        await page.mouse.move(start.x + 42, start.y + 56, {steps: 3})
        if (mode === "cancel") await page.keyboard.press("Escape")
        await page.mouse.up()
      }
    }
    const centered = await state()
    await move("cancel")
    assert.deepEqual(await state(), centered)
    await move()
    await page.waitForFunction(() => JSON.parse(document.querySelector("#shell-aperture").dataset.witness)
      .presentation.offset[0] !== 0)
    await aperture.evaluate(element => {
      const hook = window.liveSocket.owner(element).getHook(element)
      if (hook.presentation.active) throw Error("Exterior grip retained capture after release")
    })
    const shifted = await state()
    assert.deepEqual(shifted.presentation.offset, [42, 56])
    assert.deepEqual(shifted.presentation.camera, centered.presentation.camera)
    shifted.presentation.offset.forEach((value, axis) =>
      near(shifted.presentation.cobPixel[axis] - centered.presentation.cobPixel[axis], value, .3))
    const projected = await aperture.evaluate(element => {
      const hook = window.liveSocket.owner(element).getHook(element)
      const where = element.getBoundingClientRect()
      const [x, y] = hook.theatre.project(hook.packet.line.original)
      return hook.theatre.purchaseAt({clientX: where.x + x, clientY: where.y + y, pointerType: "mouse"})
    })
    assert.deepEqual(projected.point, shifted.cob)

    await grip.focus()
    const entered = await state()
    const enteredPaint = await hash()
    await click("regard-3")
    await page.waitForFunction(() => document.querySelector("#shell-aperture").dataset.card === "3")
    await click("advance-thing")
    const thing = await state()
    assert.equal(thing.stageOne.advance.kind, "thing")
    assert.equal(thing.stageOne.advance.id, "table")
    await click("table-center")
    const centerAdvance = await state()
    assert.deepEqual(centerAdvance.nativeEye, thing.nativeEye)
    assert.equal(centerAdvance.stageOne.advance.kind, "table-center")
    assert.deepEqual(centerAdvance.stageOne.advance.target, optics.table_center)
    await click("source-approach")
    assert.equal((await state()).stageOne.leg.step, "HALF")
    await click("stickering")
    assert.match(await by("sticking-read").textContent(), /Table CENTER/)
    await activate(center)
    await page.waitForFunction(() => JSON.parse(document.querySelector("#shell-aperture").dataset.witness)
      .presentation.offset[0] === 0)
    assert.deepEqual((await state()).presentation.offset, [0, 0])
    await click("shake-off")
    assert.deepEqual(await state(), entered)
    assert.equal(await hash(), enteredPaint)
    assert.equal(await page.evaluate(() => document.activeElement.id), "shell-presentation-grip")

    await activate(center)
    await page.waitForFunction(() => JSON.parse(document.querySelector("#shell-aperture").dataset.witness)
      .presentation.offset[0] === 0)
    await click("cob")
    const held = await state()
    assert.ok(held.purchase)
    if (!await note.isVisible()) await click("regard-0")
    assert.ok(await note.isVisible())
    await page.evaluate(() => { document.documentElement.style.fontSize = "150%" })
    const stage = await canvas.boundingBox()
    const box = await note.boundingBox()
    const clear = {x: box.x - stage.x - stage.width, y: box.y - stage.y - stage.height}
    assert.ok(clear.x >= 0 || clear.y >= 0, "The full Sign must remain outside the stage")
    await shot("exterior-sign")
    await click("wedge-down")
    assert.equal((await state()).purchase.from, "vertical-rail-9")
    await canvas.press("Escape")
    assert.deepEqual((await state()).purchase, held.purchase)
    assert.equal(await standing(), ground)
    assert.equal(await aperture.getAttribute("data-source"), source)
    assert.deepEqual(errors, [])
    assert.deepEqual(operations, [])
    assert.deepEqual(writes, [])
    report.push({viewport: [width, height], touch, courseSamples, fit: zero.stageOne.protectedBounds,
      exterior: clear, typography: 1.50, exteriorDrag: [42, 56], exactReturn: true,
      exactNestedShakeOff: true, standingEqual: true, sourceEqual: true, errors, operations, writes})
    await page.close()
  }
} finally {
  await browser.close()
}
const evidence = JSON.stringify({build, entry, viewports: report}, null, 2) + "\n"
if (folder) await writeFile(join(folder, "stage-one.json"), evidence)
console.log(evidence)
