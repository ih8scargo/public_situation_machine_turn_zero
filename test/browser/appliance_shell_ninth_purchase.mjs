import assert from "node:assert/strict"
import {createHash} from "node:crypto"
import {mkdir, writeFile} from "node:fs/promises"
import {join} from "node:path"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4395/machine/at-rest"
const build = process.env.THIRTIETH_EXPECT_BUILD
assert.ok(build, "Set THIRTIETH_EXPECT_BUILD to the exact executable")
const evidence = process.env.WITNESS_SCREENSHOTS
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const near = (value, expected, tolerance = 1e-7) =>
  assert.ok(Math.abs(value - expected) <= tolerance, `${value} differs from ${expected}`)
const native = ({presentation, clipping, ...rest}) => rest
const report = []

try {
  if (evidence) await mkdir(evidence, {recursive: true})
  for (const [width, height, touch] of [[1280, 900, false], [390, 844, true], [844, 390, true]]) {
    const page = await browser.newPage({viewport: {width, height}, hasTouch: touch, reducedMotion: "reduce"})
    const errors = [], writes = [], operations = []
    page.on("pageerror", error => errors.push(error.message))
    page.on("request", request => {
      if (!["GET", "HEAD"].includes(request.method())) writes.push(request.method())
    })
    page.on("websocket", socket => socket.on("framesent", ({payload}) => {
      if (typeof payload === "string" && JSON.parse(payload)[3] === "event") operations.push("live event")
    }))

    const root = page.locator("#shell-aperture")
    const machine = page.locator("#appliance-shell")
    const grip = page.locator("#shell-presentation-grip")
    const center = page.locator("#shell-presentation-center")
    const canvas = page.locator("#shell-theatre")
    const note = page.locator("#shell-ninth")
    const state = () => root.getAttribute("data-witness").then(JSON.parse)
    const pixels = async () => createHash("sha256")
      .update(await canvas.evaluate(element => element.toDataURL())).digest("hex")
    const cdp = touch ? await page.context().newCDPSession(page) : null
    const shot = name => evidence && root.screenshot({path: join(evidence, `${name}-${width}.png`)})
    const activate = locator => touch ? locator.tap() : locator.click()
    const tap = (x, y) => touch ? page.touchscreen.tap(x, y) : page.mouse.click(x, y)
    const finger = (type, point) => cdp.send("Input.dispatchTouchEvent", {
      type, touchPoints: point ? [{id: 0, ...point}] : []
    })
    const drag = async (dx, dy, cancel = false) => {
      const rect = await grip.boundingBox()
      const from = {x: Math.round(rect.x + rect.width / 2), y: Math.round(rect.y + rect.height / 2)}
      const towards = {x: from.x + dx, y: from.y + dy}
      if (touch) {
        await finger("touchStart", from)
        await finger("touchMove", towards)
      } else {
        await page.mouse.move(from.x, from.y)
        await page.mouse.down()
        await page.mouse.move(towards.x, towards.y, {steps: 3})
      }
      await page.waitForFunction(() => !JSON.parse(document.querySelector("#shell-aperture").dataset.witness)
        .presentation.offset.every(value => value === 0))
      const moved = await state()
      if (touch) await finger(cancel ? "touchCancel" : "touchEnd")
      else {
        if (cancel) await page.keyboard.press("Escape")
        await page.mouse.up()
      }
      return moved
    }

    const response = await page.goto(entrance)
    assert.equal(response.status(), 200)
    await page.locator("#shell-aperture[data-witness]").waitFor()
    assert.equal(await root.locator("canvas").count(), 1)
    assert.equal(await root.locator("#shell-cob").count(), 1)
    assert.equal(await machine.getAttribute("data-build"), build)
    const standing = await machine.getAttribute("data-standing")
    const packet = await root.getAttribute("data-source")
    const read = JSON.parse(packet)
    const reach = await page.locator("#shell-recess").boundingBox()
    const exterior = await grip.boundingBox()
    assert.ok(exterior.y >= 0 && exterior.y + exterior.height < reach.y, "Grip lies wholly above the opening")

    await activate(page.locator("#shell-cob"))
    const held = await state()
    assert.ok(held.purchase)
    assert.match(await page.locator("[data-cob-action]").textContent(), /Release COB hold/)
    const initialPixels = await pixels()
    const ray = await root.evaluate((element, point) => {
      const hook = window.liveSocket.owner(element).getHook(element)
      const rect = element.getBoundingClientRect()
      const [x, y] = hook.theatre.project(point)
      return hook.theatre.purchaseAt({clientX: x + rect.left, clientY: y + rect.top, pointerType: "mouse"})
    }, held.purchase.point)
    assert.deepEqual(ray, held.purchase, "The centered ray reads the held COB")

    await drag(42, 56)
    const shifted = await state()
    assert.deepEqual(native(shifted), native(held))
    assert.deepEqual(shifted.presentation.camera, held.presentation.camera)
    assert.deepEqual(shifted.presentation.offset, [42, 56])
    shifted.presentation.offset.forEach((delta, axis) =>
      near(shifted.presentation.cobPixel[axis] - held.presentation.cobPixel[axis], delta))
    assert.notEqual(await pixels(), initialPixels)
    const hit = await root.evaluate((element, point) => {
      const hook = window.liveSocket.owner(element).getHook(element)
      const rect = element.getBoundingClientRect()
      const [x, y] = hook.theatre.project(point)
      const physical = {clientX: x + rect.left, clientY: y + rect.top, pointerType: "mouse"}
      return hook.theatre.purchaseAt(physical)
    }, held.purchase.point)
    assert.deepEqual(hit, held.purchase, "Inverse projection resolves the same source from the displaced COB pixel")

    const shiftedPixels = await pixels()
    assert.notDeepEqual((await drag(-22, 37, true)).presentation.offset, shifted.presentation.offset)
    assert.deepEqual(await state(), shifted)
    assert.equal(await pixels(), shiftedPixels)

    await activate(page.locator("#shell-regard-1"))
    await activate(page.locator("#shell-regard-1"))
    assert.equal(await note.isVisible(), true)
    await activate(note.locator("#shell-needle"))
    await activate(note.locator("[data-site=finite]"))
    const beforeBack = await state()
    assert.deepEqual(beforeBack.presentation.offset, [42, 56])
    const back = page.locator("#shell-wedge-down")
    const backBox = await back.boundingBox()
    const noteBox = await note.boundingBox()
    assert.ok(noteBox.y + noteBox.height <= backBox.y - 7, "NINTH clears the lower WEDGING")
    if (touch) assert.ok(backBox.height >= 44, "Touch has a 44px-deep lower WEDGING")
    const contact = [backBox.x + backBox.width / 2, backBox.y + backBox.height / 2]
    assert.equal(await page.evaluate(([x, y]) =>
      document.elementFromPoint(x, y)?.closest("button")?.id, contact), "shell-wedge-down")
    const beforeBackPixels = await pixels()
    await shot("ninth-and-rail-back")
    await tap(...contact)
    const stepped = await state()
    const station = read.line.rail.at(-1)
    assert.equal(stepped.purchase.from, station.id)
    assert.equal(stepped.purchase.toward, "cob")
    assert.equal(stepped.purchase.fraction, 0)
    assert.deepEqual(stepped.purchase.point, station.point)
    assert.deepEqual(stepped.presentation.offset, beforeBack.presentation.offset)
    assert.deepEqual(stepped.sourceReview, beforeBack.sourceReview)
    assert.equal(await note.isVisible(), true)
    await page.keyboard.press("Escape")
    assert.deepEqual(await state(), beforeBack)
    assert.equal(await pixels(), beforeBackPixels)
    await activate(center)
    const centered = await state()
    assert.deepEqual(centered.presentation.offset, [0, 0])
    assert.deepEqual(centered.presentation.camera, beforeBack.presentation.camera)
    assert.deepEqual(native(centered), native(beforeBack))

    await activate(note.locator("[data-sign]"))
    const reciprocal = await state()
    assert.equal(reciprocal.side, "B")
    await grip.press("ArrowRight")
    await grip.press("ArrowUp")
    const keyboard = await state()
    assert.deepEqual(keyboard.presentation.offset, [24, -24])
    assert.deepEqual(keyboard.presentation.camera, reciprocal.presentation.camera)
    assert.deepEqual(native(keyboard), native(reciprocal))

    await page.evaluate(() => { document.documentElement.style.fontSize = "150%" })
    await page.setViewportSize({width: 760, height: 410})
    await page.waitForFunction(() => JSON.parse(document.querySelector("#shell-aperture").dataset.witness).viewport[0] === 760)
    const resized = await state()
    assert.deepEqual(resized.presentation.offset, [24, -24])
    assert.deepEqual(resized.purchase, reciprocal.purchase)
    assert.deepEqual(resized.sourceReview, reciprocal.sourceReview)
    const resizedGrip = await grip.boundingBox()
    const resizedOpening = await page.locator("#shell-recess").boundingBox()
    assert.ok(resizedGrip.y >= 0 && resizedGrip.y + resizedGrip.height < resizedOpening.y)
    await center.press("Enter")
    assert.deepEqual((await state()).presentation.offset, [0, 0])
    assert.equal(await machine.getAttribute("data-standing"), standing)
    assert.equal(await root.getAttribute("data-source"), packet)
    assert.deepEqual(writes, [])
    assert.deepEqual(operations, [])
    assert.deepEqual(errors, [])
    report.push({viewport: [width, height], touch, shift: shifted.presentation.offset,
      cobPixelDelta: shifted.presentation.cobPixel.slice(0, 2).map((value, axis) =>
        value - held.presentation.cobPixel[axis]),
      cameraEqual: true, inversePurchaseEqual: true, cancellationExact: true,
      railBack: stepped.purchase, lowerHit: {clearancePx: backBox.y - noteBox.y - noteBox.height, heightPx: backBox.height},
      exactReturn: true, centerIndependent: true, resized: [760, 410], fontScale: 1.5,
      standingEqual: true, sourceEqual: true, writes, operations, errors})
    await page.close()
  }
} finally {
  await browser.close()
}
const record = JSON.stringify({build, viewports: report}, null, 2) + "\n"
if (evidence) await writeFile(join(evidence, "ninth-purchase.json"), record)
console.log(record)
