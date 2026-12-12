import assert from "node:assert/strict"
import {createHash} from "node:crypto"
import {mkdir, writeFile} from "node:fs/promises"
import {join} from "node:path"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4392/machine/at-rest"
const build = process.env.THIRTIETH_EXPECT_BUILD
const evidence = process.env.WITNESS_SCREENSHOTS
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const report = []
const close = (value, expected, tolerance = 1e-9) => assert.ok(Math.abs(value - expected) <= tolerance, `${value} differs from ${expected}`)

try {
  if (evidence) await mkdir(evidence, {recursive: true})
  for (const [width, height] of [[1280, 900], [390, 844]]) {
    const touch = width < 500
    const page = await browser.newPage({viewport: {width, height}, hasTouch: touch})
    const errors = [], serverOperations = [], writes = []
    page.on("pageerror", error => errors.push(error.message))
    page.on("request", request => {
      if (!["GET", "HEAD", "OPTIONS"].includes(request.method())) writes.push(request.method())
    })
    page.on("websocket", socket => socket.on("framesent", ({payload}) => {
      const frame = JSON.parse(payload.toString())
      if (frame[3] === "event") serverOperations.push(frame[4]?.event)
    }))
    const root = page.locator("#shell-aperture")
    const canvas = page.locator("#shell-theatre")
    const current = () => root.getAttribute("data-witness").then(JSON.parse)
    const waiting = (name, threshold) => page.waitForFunction(([key, bound]) => {
      const witness = JSON.parse(document.querySelector("#shell-aperture").dataset.witness)
      return witness.view[key] < bound
    }, [name, threshold])
    const standing = () => page.locator("#appliance-shell").getAttribute("data-standing")
    const pixels = async () => createHash("sha256")
      .update(await canvas.evaluate(element => element.toDataURL())).digest("hex")
    const cdp = touch ? await page.context().newCDPSession(page) : null
    const fingers = (type, points = []) => cdp.send("Input.dispatchTouchEvent", {
      type, touchPoints: points.map((point, id) => ({id, x: point.x, y: point.y}))
    })
    const drag = async (start, end, cancel = false) => {
      if (touch) {
        await fingers("touchStart", [start])
        for (const t of [.3, .6, 1]) await fingers("touchMove", [{
          x: start.x + (end.x - start.x) * t, y: start.y + (end.y - start.y) * t
        }])
        await fingers(cancel ? "touchCancel" : "touchEnd")
      } else {
        await page.mouse.move(start.x, start.y)
        await page.mouse.down()
        await page.mouse.move(end.x, end.y, {steps: 4})
        if (cancel) await page.keyboard.press("Escape")
        await page.mouse.up()
      }
    }
    const tap = point => touch ? page.touchscreen.tap(point.x, point.y) : page.mouse.click(point.x, point.y)
    const tapLocal = locator => touch ? locator.tap() : locator.click()
    const back = async () => {
      if (touch) {
        const rect = await canvas.boundingBox()
        const y = rect.y + rect.height * .30
        await fingers("touchStart", [{x: rect.x + rect.width * .20, y}, {x: rect.x + rect.width * .29, y}])
        await fingers("touchEnd")
      } else {
        await page.keyboard.press("Escape")
      }
    }
    const shot = name => evidence && root.screenshot({path: join(evidence, `${name}-${width}.png`)})
    await page.goto(entrance)
    await page.locator("#shell-aperture[data-witness]").waitFor()
    if (build) assert.equal(await page.locator("#appliance-shell").getAttribute("data-build"), build)
    assert.equal(await root.locator("canvas").count(), 1)
    assert.equal(await root.locator("#shell-cob").count(), 1)
    assert.equal(await page.locator("aside, #at-rest-instruments, #site-navigation").count(), 0)
    const before = await current()
    const material = await standing()
    const beforePixels = await pixels()
    const rect = await canvas.boundingBox()
    const recess = await page.locator("#shell-recess").boundingBox()
    close(recess.width, recess.height, 1)
    assert.equal(await root.locator("[data-wedge]").count(), 4)
    assert.equal(before.aperture[0], before.aperture[1])
    assert.ok(before.viewport[0] > before.aperture[0] || before.viewport[1] > before.aperture[1])
    const screen = (x, y) => ({x: rect.x + x * rect.width, y: rect.y + y * rect.height})
    // The portrait recess places the directional WEDGINGS over the outer part of the canvas.
    const rotate = () => touch ? drag(screen(.19, .30), screen(.77, .30)) : drag(screen(.12, .18), screen(.70, .18))

    await rotate()
    const opposite = await current()
    assert.equal(opposite.side, "B")
    assert.equal(opposite.address, before.address)
    await rotate()
    const circuit = await current()
    assert.ok(Math.abs(circuit.view.yaw - before.view.yaw) > 2 * Math.PI)
    assert.deepEqual(circuit.view.center, before.view.center)
    await back()
    assert.deepEqual(await current(), opposite)
    await back()
    assert.deepEqual(await current(), before)
    assert.equal(await pixels(), beforePixels)

    await drag(screen(.15, .58), screen(.15, .26))
    const down = await current()
    assert.ok(down.nativeEye[1] < 0)
    assert.ok(down.flooring.fromUnder)
    assert.ok(down.flooring.opacity < before.flooring.opacity)
    assert.deepEqual(down.flooring.bounds, before.flooring.bounds)
    assert.ok(down.clipping.samples > 0)
    assert.deepEqual(down.clipping.projection, {near: 0, far: 0})
    for (const source of ["here-approaching", "next-approaching", "seat-back", "waistband", "gallery-floor", "pp-computer", "rp-computer", "main-projection"]) {
      assert.ok(down.flooring.paths.includes(source), source)
    }
    const floorProbe = await root.evaluate(element => {
      const hook = window.liveSocket.owner(element).getHook(element)
      const {view} = hook.state
      const nativeEye = JSON.parse(element.dataset.witness).nativeEye
      const [minimum, maximum] = hook.packet.theatre.bounds
      const z = (minimum[2] + maximum[2]) / 2
      const ground = minimum[1]
      const through = x => {
        const from = [x, ground - .5, z]
        const toward = [x, ground + .5, z]
        const position = point => ({...view, transverse: point.map((value, i) => value - nativeEye[i] + view.transverse[i])})
        const {blocked} = hook.theatre.clearSweep(position(from), position(toward))
        return {from, toward, blocked}
      }
      return {inside: through((minimum[0] + maximum[0]) / 2), outside: through(maximum[0] + .5)}
    })
    assert.equal(floorProbe.inside.blocked, "Groundward stock")
    assert.equal(floorProbe.outside.blocked, null)
    await shot("down-under")
    await drag(screen(.15, .35), screen(.15, .74))
    const up = await current()
    assert.ok(up.nativeEye[1] > up.view.center[1])
    await back()
    assert.deepEqual(await current(), down)
    await back()
    assert.deepEqual(await current(), before)

    // Plan a contact from the drawn, source-addressed (non-globe) Rail itself.
    const contact = await root.evaluate(element => {
      const hook = window.liveSocket.owner(element).getHook(element)
      const route = hook.packet.line.rail
      const rect = element.getBoundingClientRect()
      for (let i = route.length - 2; i >= 0; i--) {
        for (const fraction of [.3, .55, .7]) {
          const point = route[i].point.map((a, axis) => a + (route[i + 1].point[axis] - a) * fraction)
          const [x, y] = hook.theatre.project(point)
          const clientX = x + rect.left, clientY = y + rect.top
          if (document.elementFromPoint(clientX, clientY) !== hook.canvas) continue
          const hit = hook.theatre.purchaseAt({clientX, clientY, pointerType: "mouse"})
          if (hit?.segment === i && hit.fraction > .1 && hit.fraction < .9) return {x: clientX, y: clientY, hit}
        }
      }
      return null
    })
    assert.ok(contact, "A visible, finite Rail interval admits a contact.")
    await tap(contact)
    const held = await current()
    assert.ok(held.purchase)
    assert.equal(held.purchase.segment, contact.hit.segment)
    assert.ok(held.purchase.fraction > 0 && held.purchase.fraction < 1)
    assert.deepEqual(held.view.center, held.purchase.point)
    assert.equal(held.address, before.address)
    const heldPixels = await pixels()
    await shot("held-rail")

    await tapLocal(page.locator("#shell-wedge-up"))
    const stepped = await current()
    assert.equal(stepped.purchase.point[1], 8)
    assert.equal(stepped.address, held.address)
    await back()
    assert.deepEqual(await current(), held)

    const right = await page.locator("#shell-wedge-right").boundingBox()
    const wedgeStart = {x: right.x + right.width / 2, y: right.y + right.height * .38}
    await drag(wedgeStart, {x: wedgeStart.x - 42, y: wedgeStart.y + 53})
    const transverse = await current()
    assert.deepEqual(transverse.purchase, held.purchase)
    assert.deepEqual(transverse.view.center, held.view.center)
    assert.notDeepEqual(transverse.view.transverse, held.view.transverse)
    for (const key of ["yaw", "elevation", "range", "zoom"]) assert.equal(transverse.view[key], held.view[key])
    assert.notDeepEqual(transverse.nativeEye, held.nativeEye)
    assert.ok(transverse.clipping.drawnBeyondSquare > 0)
    assert.deepEqual(transverse.clipping.projection, {near: 0, far: 0})
    await shot("transverse-held")

    await page.evaluate(() => { document.documentElement.style.fontSize = "125%" })
    await page.setViewportSize({width: width + 50, height: height - 21})
    const awaitMeasuredCanvas = target => page.waitForFunction(viewportWidth => {
      const width = document.querySelector("#shell-theatre").getBoundingClientRect().width
      return window.innerWidth === viewportWidth &&
        JSON.parse(document.querySelector("#shell-aperture").dataset.witness).viewport[0] === Math.round(width)
    }, target)
    await awaitMeasuredCanvas(width + 50)
    assert.deepEqual((await current()).view, transverse.view)
    assert.deepEqual((await current()).purchase, transverse.purchase)
    await page.setViewportSize({width, height})
    await page.evaluate(() => { document.documentElement.style.fontSize = "" })
    await awaitMeasuredCanvas(width)
    await back()
    assert.deepEqual(await current(), held)
    assert.equal(await pixels(), heldPixels)

    const pinch = async (apart, spread) => {
      const pair = fraction => [screen(.47 - fraction, .30), screen(.47 + fraction, .30)]
      await fingers("touchStart", pair(apart))
      for (const step of [.35, .7, 1]) await fingers("touchMove", pair(apart + step * (spread - apart)))
      await fingers("touchEnd")
    }
    if (touch) await pinch(.065, .13)
    else {
      await page.mouse.move(...Object.values(screen(.4, .38)))
      await page.mouse.wheel(0, -310)
    }
    await waiting("range", held.view.range - .2)
    const approach = await current()
    assert.deepEqual(approach.view.center, held.view.center)
    assert.equal(approach.view.zoom, held.view.zoom)
    assert.notDeepEqual(approach.nativeEye, held.nativeEye)
    await shot("approached")
    if (touch) await pinch(.13, .065)
    else {
      await page.mouse.wheel(0, 310)
      await page.waitForFunction(range => JSON.parse(document.querySelector("#shell-aperture").dataset.witness).view.range > range, approach.view.range)
    }
    const withdraw = await current()
    assert.ok(withdraw.view.range > approach.view.range)
    assert.deepEqual(withdraw.purchase, held.purchase)
    await back()
    assert.deepEqual(await current(), approach)
    await back()
    assert.deepEqual(await current(), held)
    assert.equal(await pixels(), heldPixels)

    await rotate()
    const heldOpposite = await current()
    assert.notEqual(heldOpposite.side, held.side)
    assert.deepEqual(heldOpposite.purchase, held.purchase)
    assert.equal(heldOpposite.address, held.address)
    await shot("held-reciprocal")
    await drag(screen(.19, .34), screen(.43, .51), true)
    assert.deepEqual(await current(), heldOpposite)
    await tapLocal(page.locator("#shell-cob"))
    const released = await current()
    assert.equal(released.purchase, null)
    assert.deepEqual(released.view, heldOpposite.view)
    await back()
    assert.deepEqual(await current(), heldOpposite)
    await back()
    assert.deepEqual(await current(), held)
    await back()
    assert.deepEqual(await current(), before)
    assert.equal(await pixels(), beforePixels)

    if (!touch) {
      await canvas.press("PageUp")
      assert.ok((await current()).view.range < before.view.range)
      await back()
      await canvas.press("Equal")
      assert.deepEqual((await current()).nativeEye, before.nativeEye)
      assert.ok((await current()).view.zoom > before.view.zoom)
      await back()
      await canvas.press("Shift+ArrowRight")
      assert.notDeepEqual((await current()).view.transverse, before.view.transverse)
      assert.deepEqual((await current()).view.center, before.view.center)
      await back()
      assert.deepEqual(await current(), before)
    }

    assert.deepEqual(errors, [])
    assert.deepEqual(writes, [])
    assert.deepEqual(serverOperations, [])
    assert.equal(await standing(), material)
    report.push({viewport: [width, height], mode: touch ? "touch" : "pointer and keyboard", before,
      circuit, down, up, held, stepped, transverse, approach, withdraw, heldOpposite, released, floorProbe,
      exactReturn: true, identicalCanvas: true, materialReadbackEqual: true, canceledExactly: true,
      writes, serverOperations})
    await cdp?.detach()
    await page.close()
  }
} finally {
  await browser.close()
}
const result = JSON.stringify({build, viewports: report}, null, 2)
if (evidence) await writeFile(join(evidence, "navigation.json"), result + "\n")
console.log(result)
