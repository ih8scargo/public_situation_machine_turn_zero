import assert from "node:assert/strict"
import {createHash} from "node:crypto"
import {mkdir, writeFile} from "node:fs/promises"
import {join} from "node:path"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entry = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4398/machine/at-rest"
const build = process.env.THIRTIETH_EXPECT_BUILD
const folder = process.env.WITNESS_SCREENSHOTS
assert.match(build, /^[a-f0-9]{40}$/)
if (folder) await mkdir(folder, {recursive: true})
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const sizes = [[1280, 900, false], [390, 844, true], [844, 390, true]]
const viewports = []
const near = (actual, expected, tolerance = 1e-8) =>
  assert.ok(Math.abs(actual - expected) <= tolerance, `${actual} differs from ${expected}`)

try {
  for (const [width, height, touch] of sizes) {
    const page = await browser.newPage({viewport: {width, height}, hasTouch: touch})
    page.setDefaultTimeout(12000)
    const cdp = touch ? await page.context().newCDPSession(page) : null
    const writes = [], errors = [], operations = []
    page.on("pageerror", error => errors.push(error.message))
    page.on("request", request => {
      if (!["GET", "HEAD", "OPTIONS"].includes(request.method())) writes.push(request.method())
    })
    page.on("websocket", socket => socket.on("framesent", ({payload}) => {
      const frame = JSON.parse(payload.toString())
      if (frame[3] === "event") operations.push(frame[4].event)
    }))
    const by = id => page.locator(`#shell-${id}`)
    const root = by("aperture"), canvas = by("theatre"), sign = by("circuit-sign")
    const activate = locator => touch ? locator.tap() : locator.click()
    const click = id => activate(by(id))
    const snapshot = () => root.getAttribute("data-witness").then(JSON.parse)
    const pixels = async () => createHash("sha256").update(await canvas.evaluate(el => el.toDataURL())).digest("hex")
    const standing = () => page.locator("#appliance-shell").getAttribute("data-standing")
    const wait = (id, side = null) => page.waitForFunction(([id, side]) => {
      const {circuit} = JSON.parse(document.querySelector("#shell-aperture").dataset.witness)
      return circuit?.id === id && (!side || circuit.side === side)
    }, [id, side])
    const query = (payload, event = "at-rest-circuit-read") => root.evaluate((element, [payload, event]) =>
      new Promise(resolve => window.liveSocket.owner(element).getHook(element).pushEvent(event, payload, resolve)),
    [payload, event])
    const focused = () => page.evaluate(() => document.activeElement.id)
    const shot = name => folder && page.screenshot({path: join(folder, `${name}-${width}.png`)})
    await page.goto(entry)
    await page.locator("#shell-aperture[data-witness]").waitFor()
    assert.equal(await page.locator("#appliance-shell").getAttribute("data-build"), build)
    assert.equal(await root.locator("canvas").count(), 1)
    assert.equal(await by("cob").count(), 1)
    const source = await root.getAttribute("data-source")
    const contract = await root.getAttribute("data-circuit-registration").then(JSON.parse)
    const primitive = await root.getAttribute("data-primitive-registration").then(JSON.parse)
    assert.equal(primitive.geometry_revision, contract.geometry_revision)
    assert.equal(primitive.addresses.length, 29)
    const credentials = {chart: "A", revision: build, geometry_revision: contract.geometry_revision}
    const ground = await standing()
    const initial = await snapshot()
    const seat = by("traversaling-seat")
    await seat.hover()
    assert.equal(operations.length, 0)
    assert.deepEqual(await snapshot(), initial)
    if (touch) {
      await seat.scrollIntoViewIfNeeded()
      const box = await seat.boundingBox()
      const x = Math.round(box.x + box.width / 2), y = Math.round(box.y + box.height / 2)
      await cdp.send("Input.dispatchTouchEvent", {type: "touchStart", touchPoints: [{x, y}]})
      await cdp.send("Input.dispatchTouchEvent", {type: "touchCancel", touchPoints: []})
      assert.equal(operations.length, 0)
      assert.deepEqual(await snapshot(), initial)
    }

    const nativeSeat = await canvas.evaluate(element => {
      const box = element.getBoundingClientRect()
      const hook = window.liveSocket.owner(element.closest("#shell-aperture")).getHook(element.closest("#shell-aperture"))
      const [x, y] = hook.theatre.projectLocal(hook.packet.things.seat.origin)
      for (let dy = -36; dy <= 36; dy += 2) {
        for (let dx = -36; dx <= 36; dx += 2) {
          const clientX = box.left + x + dx, clientY = box.top + y + dy
          const event = {clientX, clientY, pointerType: "mouse"}
          if (document.elementFromPoint(clientX, clientY) === element &&
              hook.theatre.pick(event)?.thing === "seat" && !hook.theatre.purchaseAt(event)) {
            return {x: clientX, y: clientY}
          }
        }
      }
      return null
    })
    if (!touch && nativeSeat) await page.mouse.click(nativeSeat.x, nativeSeat.y)
    else if (!touch) await seat.click()
    else await seat.tap()
    await wait("seat")
    assert.equal(operations.length, 1)
    const staged = await snapshot()
    assert.equal(staged.stageOne.advance.kind, "transverse-seat")
    assert.equal(staged.stageOne.advance.id, "seat")
    assert.deepEqual(staged.view, initial.view)
    assert.ok(await sign.isVisible())
    await page.evaluate(() => { document.documentElement.style.fontSize = "150%" })
    const frame = await canvas.boundingBox(), exterior = await sign.boundingBox()
    const clear = exterior.x >= frame.x + frame.width || exterior.y >= frame.y + frame.height
    assert.ok(clear, "The fuller Sign must stay exterior at 150% type")
    assert.equal(await by("wedge-down").evaluate(node => {
      const r = node.getBoundingClientRect()
      return document.elementFromPoint(r.x + r.width / 2, r.y + r.height / 2)?.closest("button")?.id
    }), "shell-wedge-down")
    await click("circuit-fold")
    assert.ok((await snapshot()).circuit.folded)
    await click("circuit-fold")
    assert.equal((await snapshot()).circuit.folded, false)

    const legs = []
    const invariant = staged.circuit.signed
    for (const entry of contract.legs) {
      await click("circuit-next")
      await wait(entry.id)
      const a = (await snapshot()).circuit
      assert.equal(a.leg + 1, entry.order)
      assert.equal(a.signed.relative_level, invariant.relative_level)
      assert.deepEqual(a.signed.eye, invariant.eye)
      assert.deepEqual(a.signed.light, invariant.light)
      assert.deepEqual(a.signed.reference_camera, invariant.reference_camera)
      assert.deepEqual(a.signed.reverse, [...a.signed.path].reverse())
      assert.ok(!a.signed.monitor.throughAvailable)
      await click("circuit-inverse")
      assert.ok((await snapshot()).circuit.inverse)
      await click("circuit-inverse")
      assert.deepEqual((await snapshot()).circuit, a)
      await click("reciprocal")
      await wait(entry.id, "B")
      const b = (await snapshot()).circuit
      assert.deepEqual(b.signed.reverse, [...b.signed.path].reverse())
      assert.equal(b.signed.relative_level, invariant.relative_level)
      await click("reciprocal")
      await wait(entry.id, "A")
      assert.deepEqual((await snapshot()).circuit, a)
      legs.push({id: a.id, order: a.leg + 1, a: a.signed.path, b: b.signed.path,
        relativeLevel: b.signed.relative_level})
    }

    const glass = []
    for (const [index, item] of contract.glass.entries()) {
      if (index === 1) await click("reciprocal")
      await click(`glass-${item.id}`)
      await wait(item.id, index === 0 ? "A" : "B")
      const prior = await snapshot()
      const initialPixels = await pixels()
      assert.equal(await by("circuit-title").textContent(), item.title)
      assert.match(await by("circuit-operands").textContent(), /Computational relay through · physical stock intersects/)
      assert.match(await by("circuit-operands").textContent(), /Finite relay refused/)
      await click("glass-turn")
      const turned = await snapshot()
      assert.equal(turned.circuit.turn, 1)
      assert.deepEqual(turned.circuit.signed, prior.circuit.signed)
      assert.deepEqual(turned.view, prior.view)
      assert.notEqual(await pixels(), initialPixels)
      if (folder) {
        await by("circuit-title").evaluate(node => node.scrollIntoView({block: "center"}))
        await shot("glass")
      }
      await click("glass-turn-back")
      assert.deepEqual(await snapshot(), prior)
      assert.equal(await pixels(), initialPixels)
      glass.push({id: item.id, chart: prior.side, turn: 90, inverse: true, source: prior.circuit.signed.author_origin})
    }

    await click("circuit-framing")
    await wait("what-for", "B")
    assert.match(await by("circuit-operands").textContent(), /6 → 0 → 6/)
    const locks = []
    for (const lock of ["from", "toward"]) {
      await click(`lock-${lock}`)
      await wait(lock, "B")
      for (const [i, station] of contract.lock_stations.entries()) {
        await click(`bar-${["minus", "center", "plus"][i]}`)
        await page.waitForFunction(station => JSON.parse(document.querySelector("#shell-aperture")
          .dataset.witness).circuit?.signed?.station === station, station)
        const curve = (await snapshot()).circuit.signed
        assert.equal(curve.lock, lock)
        assert.deepEqual(curve.returning, [...curve.approaching].reverse())
        near(curve.road.unscrolled + curve.road.re_rolled, curve.road.source_length)
        locks.push({endpoint: lock, station, held: curve.held, returned: true})
      }
    }

    const beforeRefusals = await snapshot()
    const data = {...credentials, office: "seat", id: "seat", source: contract.seat.source}
    const refusals = []
    for (const [patch, reason] of [
      [{revision: "stale"}, "stale_revision"], [{geometry_revision: "stale"}, "stale_geometry_revision"],
      [{chart: "VA"}, "unregistered_chart"], [{source: "drawn seat"}, "unregistered_source"],
      [{office: "physical-glass"}, "held_consequential_or_unqualified"],
      [{office: "literal-face"}, "held_consequential_or_unqualified"],
      [{office: "road-collapse"}, "held_consequential_or_unqualified"],
      [{office: "re-step"}, "held_consequential_or_unqualified"],
      [{office: "lock", id: "from", station: 6}, "outside_bar"],
      [{office: "lock", id: "both", station: 0}, "unsupported_lock"]
    ]) {
      assert.deepEqual(await query({...data, ...patch}), {refusal: reason})
      assert.deepEqual(await snapshot(), beforeRefusals)
      refusals.push(reason)
    }
    await page.evaluate(() => { document.documentElement.style.fontSize = "" })
    await click("shake-off")
    await page.waitForFunction(() => !JSON.parse(document.querySelector("#shell-aperture").dataset.witness).circuit)
    assert.deepEqual(await snapshot(), initial)

    await click("approach")
    const previousApproach = await snapshot()
    assert.equal(previousApproach.stageOne.leg.step, "whole")
    await click("traversaling-seat")
    await wait("seat")
    await click("shake-off")
    assert.deepEqual(await snapshot(), previousApproach)
    await click("withdraw")
    assert.deepEqual(await snapshot(), initial)

    const grip = by("presentation-grip")
    await click("reciprocal")
    await click("cob")
    await grip.press("ArrowRight")
    await grip.press("ArrowDown")
    await page.waitForFunction(() => JSON.parse(document.querySelector("#shell-aperture").dataset.witness)
      .presentation.offset.every(value => value === 24))
    const held = await snapshot()
    const previousPixels = await pixels()
    await seat.focus()
    await seat.press("Enter")
    await wait("seat", "B")
    const approachEntry = await snapshot()
    assert.deepEqual(approachEntry.purchase, held.purchase)
    await click("source-approach")
    const approached = await snapshot()
    assert.equal(approached.stageOne.leg.step, "HALF")
    near(approached.stageOne.leg.distance, .5)
    await click("withdraw")
    assert.deepEqual(await snapshot(), approachEntry)
    await click("shake-off")
    assert.deepEqual(await snapshot(), held)
    assert.equal(await pixels(), previousPixels)
    assert.equal(await focused(), "shell-traversaling-seat")

    assert.equal(await standing(), ground)
    assert.equal(await root.getAttribute("data-source"), source)
    assert.deepEqual(writes, [])
    assert.deepEqual(errors, [])
    assert.ok(operations.length > 0)
    assert.ok(operations.every(event => event === "at-rest-circuit-read"))
    viewports.push({viewport: [width, height], touch, nativeSeatPointer: Boolean(!touch && nativeSeat),
      signExteriorAt150Percent: clear, legs, glass, locks, refusals, exactHeldReturn: true,
      preservedStanding: true, writes, operations: operations.length})
    await page.close()
  }
} finally {
  await browser.close()
}
const output = JSON.stringify({build, entry, viewports}, null, 2) + "\n"
if (folder) await writeFile(join(folder, "transverse-browser.json"), output)
process.stdout.write(output)
