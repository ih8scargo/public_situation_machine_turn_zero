import assert from "node:assert/strict"
import {createHash} from "node:crypto"
import {mkdir, writeFile} from "node:fs/promises"
import {join} from "node:path"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4390/machine/at-rest"
const build = process.env.THIRTIETH_EXPECT_BUILD
assert.ok(build, "Set THIRTIETH_EXPECT_BUILD to the exact executable under test")
const evidence = process.env.WITNESS_SCREENSHOTS
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const viewports = []
try {
  if (evidence) await mkdir(evidence, {recursive: true})
  for (const [width, height] of [[1280, 900], [390, 844]]) {
    const touch = width < 500
    const page = await browser.newPage({viewport: {width, height}, hasTouch: touch})
    const errors = []
    const writes = []
    const operations = []
    page.on("pageerror", error => errors.push(error.message))
    page.on("request", request => {
      if (!["GET", "HEAD"].includes(request.method())) writes.push(request.method())
    })
    page.on("websocket", socket => socket.on("framesent", ({payload}) => {
      if (typeof payload === "string" && JSON.parse(payload)[3] === "event") operations.push("live event")
    }))
    const activate = locator => touch ? locator.tap() : locator.click()
    const machine = page.locator("#appliance-shell")
    const aperture = page.locator("#shell-aperture")
    const canvas = page.locator("#shell-theatre")
    const note = page.locator("#shell-ninth")
    const selected = () => aperture.getAttribute("data-witness").then(JSON.parse)
    const standing = () => machine.getAttribute("data-standing")
    const pixels = async () => createHash("sha256")
      .update(await canvas.evaluate(element => element.toDataURL())).digest("hex")
    const elect = key => activate(note.locator(`[data-site=${key}]`))
    const openCard = id => activate(page.locator(`#shell-regard-${id}`))
    const restore = () => canvas.press("Escape")
    const shot = async name => {
      if (evidence) await aperture.screenshot({path: join(evidence, `${name}-${width}.png`)})
    }

    const response = await page.goto(entrance)
    assert.equal(response.status(), 200)
    await page.locator("#shell-aperture[data-witness]").waitFor()
    assert.equal(await machine.getAttribute("data-build"), build)
    assert.equal(await aperture.locator("canvas").count(), 1)
    assert.equal(await aperture.locator("#shell-cob").count(), 1)
    assert.match(await page.locator("#shell-regard-6").textContent(), /Standinging Landinging/)
    const sourceBytes = await aperture.getAttribute("data-source")
    const packet = JSON.parse(sourceBytes)
    const source = packet.wedging_needle
    assert.equal(packet.cards["6"].title, "Standinging Landinging")
    const ground = await standing()
    const ordinary = await selected()
    const ordinaryPixels = await pixels()
    assert.equal(ordinary.address, "0")
    assert.equal(ordinary.side, "A")
    assert.equal(ordinary.sourceReview, null)

    await openCard("0")
    const beforeWedge = await selected()
    assert.equal(await note.locator("#shell-needle").isVisible(), false)
    await activate(note.locator("#shell-wedging"))
    const readings = {}
    const verifySite = async (office, key, side, locality) => {
      const current = await selected()
      assert.equal(current.side, side)
      assert.deepEqual(current.sourceReview, {office, locality: key, signedPoint: locality.point[side.toLowerCase()]})
      assert.equal(await note.locator(`[data-site=${key}]`).getAttribute("aria-pressed"), "true")
      assert.equal(await standing(), ground)
      readings[`${office}:${key}:${side}`] = current.sourceReview.signedPoint
      return current
    }
    for (const office of ["wedging", "needle"]) {
      const center = office === "wedging" ? source.localities.center : source.pocket_center
      const seed = await verifySite(office, "center", "A", center)
      for (const key of ["center", "finite", "two"]) {
        const locality = key === "center" ? center : source.localities[key]
        await elect(key)
        const a = await verifySite(office, key, "A", locality)
        assert.deepEqual(a.view, seed.view)
        assert.deepEqual(a.cob, seed.cob)
        const aPixels = await pixels()
        await activate(note.locator("[data-sign]"))
        const b = await verifySite(office, key, "B", locality)
        assert.notDeepEqual(b.view, a.view)
        assert.deepEqual(b.purchase, a.purchase)
        if (key === "two") await shot(`${office}-B`)
        await restore()
        assert.deepEqual(await selected(), a)
        assert.equal(await pixels(), aPixels)
      }

      if (office === "wedging") {
        assert.match(await note.locator("[data-site-refusal]").textContent(), /0\.733052389/)
        assert.match(await note.locator("[data-site-optics]").textContent(), /Eye .*Light/)
        await activate(note.locator("[data-site-return]"))
        assert.deepEqual(await selected(), beforeWedge)
        assert.equal(await note.locator("#shell-wedging").evaluate(node => node === document.activeElement), true)
        await activate(note.locator("[data-fold]"))
        assert.equal(await note.isVisible(), false)
        await activate(aperture.locator("#shell-cob"))
        assert.equal(await aperture.getAttribute("data-held"), "true")
        await openCard("1")
        await openCard("1")
        assert.equal(await note.isVisible(), true)
        await activate(note.locator("#shell-needle"))
        await shot("needle-center-A")
      }
    }

    assert.match(await note.locator("[data-site-read]").textContent(), /\/15 → \/16 → \/17/)
    assert.match(await note.locator("[data-site-refusal]").textContent(), /forward stop Y=1\.04 .* reverse stop Y=1\.10 .* margin -0\.15/)
    assert.equal(source.needle.station.occupiedPassageAvailable, false)
    assert.equal(source.wedging.actual_pinning, null)
    assert.notDeepEqual(source.optics.eye, source.optics.light)
    await restore()
    await verifySite("needle", "finite", "A", source.localities.finite)
    await restore()
    await verifySite("needle", "center", "A", source.pocket_center)
    await restore()
    assert.equal((await selected()).sourceReview, null)
    assert.equal(await note.isVisible(), true)
    await activate(note.locator("#shell-needle"))
    await elect("two")
    await activate(note.locator("[data-fold]"))
    assert.equal(await note.isVisible(), false)
    assert.equal((await selected()).sourceReview, null)
    await restore()
    await restore()
    await restore()
    assert.deepEqual(await selected(), ordinary)
    assert.equal(await pixels(), ordinaryPixels)
    assert.equal(await aperture.getAttribute("data-source"), sourceBytes)
    assert.equal(await standing(), ground)
    assert.deepEqual(writes, [])
    assert.deepEqual(operations, [])
    assert.deepEqual(errors, [])
    viewports.push({viewport: [width, height], mode: touch ? "touch" : "mouse and keyboard",
      readings, exactReturn: true, unchangedSource: true, heldStandingEqual: true,
      ordinaryCanvasSha256: ordinaryPixels, writes, operations, errors})
    await page.close()
  }
} finally {
  await browser.close()
}
const record = JSON.stringify({build, viewports}, null, 2)
if (evidence) await writeFile(join(evidence, "wedging-needle.json"), record + "\n")
console.log(record)
