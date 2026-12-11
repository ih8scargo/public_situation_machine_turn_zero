import assert from "node:assert/strict"
import {createHash} from "node:crypto"
import {readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const baseline = "ce88844b1c263b0fd66aff36642e287187888b82"
const entrance = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4390/machine/at-rest"
const data = JSON.parse(await readFile(new URL("./native.json", import.meta.url)))
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const output = []
const distance = (a, b) => Math.hypot(...a.map((x, i) => x - b[i]))

try {
  for (const viewport of [{width: 1280, height: 900}, {width: 390, height: 844}]) {
    const touch = viewport.width < 500
    const page = await browser.newPage({viewport, hasTouch: touch})
    const writes = [], operations = []
    await page.route("**/*", route => {
      const method = route.request().method()
      if (["GET", "HEAD", "OPTIONS"].includes(method)) return route.continue()
      writes.push(method)
      return route.abort()
    })
    page.on("websocket", ws => ws.on("framesent", ({payload}) => {
      const host = JSON.parse(payload)
      if (host[3] === "event") operations.push(host[4]?.event)
    }))
    await page.goto(entrance)
    assert.equal(await page.locator("#appliance-shell").getAttribute("data-build"), baseline)
    const root = page.locator("#shell-aperture[data-witness]")
    const canvas = root.locator("canvas")
    const cob = root.locator("#shell-cob")
    const sign = root.locator("#shell-ninth")
    await root.waitFor()
    assert.equal(await canvas.count(), 1)
    assert.equal(await cob.count(), 1)
    assert.equal(await sign.isVisible(), false)
    const read = () => root.getAttribute("data-witness").then(JSON.parse)
    const pixels = async () => createHash("sha256")
      .update(await canvas.evaluate(node => node.toDataURL())).digest("hex")
    const custody = () => page.locator("#appliance-shell").getAttribute("data-standing")
    const before = await read()
    const frozen = await custody()
    const original = await pixels()
    const sample = () => root.evaluate((element, source) => {
      const hook = window.liveSocket.owner(element).getHook(element)
      if (hook.authorized) throw new Error("Use a fresh nonpersistent shell context")
      const box = element.getBoundingClientRect()
      const frame = hook.recess.getBoundingClientRect()
      const middle = [frame.left + frame.width / 2 - box.left, frame.top + frame.height / 2 - box.top]
      const normalized = (point) => {
        const [x, y, depth] = hook.theatre.project(point)
        return [(x - middle[0]) / frame.width, (y - middle[1]) / frame.height, depth]
      }
      return {
        middle, size: [frame.width, frame.height],
        closedNinth: normalized(source.perch.center),
        openNinth: normalized(source.perch.aperture[0][0].map((value, i) => (value + source.perch.aperture[0][2][i]) / 2)),
        floor: normalized(source.floor.sceneOrigin),
        areaCentroid: normalized(source.floor.areaCentroid),
        filedFloor: normalized(source.floor.filingReference),
        six: source.presentation.six.geometry.corners.map(normalized),
        seven: source.presentation.seven.geometry.corners.map(normalized)
      }
    }, data)
    const initial = await sample()

    // Compare a viewer pivot using the existing take law, with the operative COB
    // and Rail Purchase restored before rendering. This files no PINNING event.
    await canvas.focus()
    await root.evaluate((element, point) => {
      const hook = window.liveSocket.owner(element).getHook(element)
      hook.changeView(() => {
        const held = hook.state.purchase
        hook.take({point})
        hook.state.purchase = held
      })
    }, data.floor.sceneOrigin)
    const aimed = await read()
    const projected = await sample()
    assert.deepEqual(aimed.view.center, data.floor.sceneOrigin)
    assert.deepEqual(aimed.purchase, before.purchase)
    assert.deepEqual(aimed.cob, before.cob)
    assert.ok(distance(before.nativeEye, aimed.nativeEye) < 1e-10)
    assert.ok(Math.hypot(...projected.floor.slice(0, 2)) < 1e-10)

    await canvas.press("PageUp")
    const approached = await read()
    assert.ok(approached.view.range < aimed.view.range, JSON.stringify(approached.blocked))
    assert.equal(approached.view.zoom, aimed.view.zoom)
    assert.deepEqual(approached.view.center, aimed.view.center)
    await canvas.press("Escape")
    assert.deepEqual(await read(), aimed)
    await canvas.press("PageDown")
    const withdrawn = await read()
    assert.ok(withdrawn.view.range > aimed.view.range)
    assert.equal(withdrawn.view.zoom, aimed.view.zoom)
    await canvas.press("Escape")
    assert.deepEqual(await read(), aimed)
    await canvas.press("Equal")
    const magnified = await read()
    assert.ok(magnified.view.zoom > aimed.view.zoom)
    assert.equal(magnified.view.range, aimed.view.range)
    assert.deepEqual(magnified.nativeEye, aimed.nativeEye)
    await canvas.press("Escape")
    assert.deepEqual(await read(), aimed)
    await canvas.press("Shift+ArrowRight")
    const transverse = await read()
    assert.notDeepEqual(transverse.view.transverse, aimed.view.transverse)
    assert.deepEqual(transverse.view.center, aimed.view.center)
    assert.equal(transverse.view.range, aimed.view.range)
    assert.equal(transverse.view.yaw, aimed.view.yaw)
    await canvas.press("Escape")
    assert.deepEqual(await read(), aimed)
    await canvas.press("ArrowRight")
    const pivoted = await read()
    assert.notEqual(pivoted.view.yaw, aimed.view.yaw)
    assert.equal(pivoted.view.range, aimed.view.range)
    assert.deepEqual(pivoted.view.center, aimed.view.center)
    await canvas.press("Escape")
    assert.deepEqual(await read(), aimed)
    await canvas.press("Escape")
    assert.deepEqual(await read(), before)
    assert.equal(await pixels(), original)
    assert.equal(await custody(), frozen)
    assert.equal(await canvas.evaluate(node => node === document.activeElement), true)

    if (touch) await cob.tap()
    else await cob.click()
    const purchased = await read()
    assert.ok(purchased.purchase?.source)
    assert.notDeepEqual(purchased.view.center, aimed.view.center)
    await canvas.press("i")
    assert.equal(await sign.isVisible(), true)
    assert.deepEqual((await read()).purchase, purchased.purchase)
    const fold = sign.locator("[data-fold]")
    if (touch) await fold.tap()
    else await fold.click()
    assert.equal(await sign.isVisible(), false)
    assert.deepEqual((await read()).purchase, purchased.purchase)
    await canvas.press("Escape")
    assert.equal(await sign.isVisible(), false)
    assert.deepEqual(await read(), purchased)
    await canvas.press("Escape")
    assert.deepEqual(await read(), before)

    const range = (w) => ({
      range: w.view.range, zoom: w.view.zoom, transverse: w.view.transverse,
      yaw: w.view.yaw, elevation: w.view.elevation, eye: w.nativeEye,
      rangeDeltaFromPin: w.view.range - aimed.view.range,
      signedNinthNormalFromEye: data.perch.readable.normal.reduce((sum, n, i) =>
        sum + n * (w.nativeEye[i] - data.perch.center[i]), 0),
      varianceFromSeatNormal: data.perch.readable.normal.reduce((sum, n, i) =>
        sum + n * (w.nativeEye[i] - data.perch.center[i]), -data.perch.seatToFlat.normal)
    })
    assert.deepEqual(writes, [])
    assert.deepEqual(operations, [])
    output.push({
      viewport, initial, projected, aimed: range(aimed), approached: range(approached), withdrawn: range(withdrawn), magnified: range(magnified),
      transverse: range(transverse), pivoted: range(pivoted), cobPurchase: purchased.purchase,
      exactReturn: true, identicalCanvas: true, focusRestored: true, unchangedStanding: true,
      quietSignAndIndependentFold: true, foldRecordedAsReturnStep: false, writes, operations
    })
    await page.close()
  }
} finally {
  await browser.close()
}

console.log(JSON.stringify({build: baseline, screens: output}, null, 2))
