import assert from "node:assert/strict"
import {createHash} from "node:crypto"
import {mkdir, writeFile} from "node:fs/promises"
import {join} from "node:path"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4390/machine/at-rest"
const build = process.env.THIRTIETH_EXPECT_BUILD
const evidence = process.env.WITNESS_SCREENSHOTS
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const output = []
try {
  if (evidence) await mkdir(evidence, {recursive: true})
  for (const [width, height] of [[1280, 900], [390, 844]]) {
    const touch = width < 500
    const page = await browser.newPage({viewport: {width, height}, hasTouch: touch})
    const errors = []
    page.on("pageerror", error => errors.push(error.message))
    const activate = locator => touch ? locator.tap() : locator.click()
    const aperture = page.locator("#shell-aperture")
    const current = () => aperture.getAttribute("data-witness").then(JSON.parse)
    const canvas = page.locator("#shell-theatre")
    const pixels = async () => createHash("sha256")
      .update(await canvas.evaluate(element => element.toDataURL())).digest("hex")
    const shot = async name => {
      if (evidence) await aperture.screenshot({path: join(evidence, `${name}-${width}.png`)})
    }
    const standing = () => page.locator("#appliance-shell").getAttribute("data-standing")
    const pick = id => page.locator(`#shell-regard-${id}`)
    const note = page.locator("#shell-ninth")

    await page.goto(entrance)
    await page.locator("#shell-aperture[data-witness]").waitFor()
    assert.equal(await aperture.locator("canvas").count(), 1)
    assert.equal(await page.locator("#shell-cob").count(), 1)
    assert.equal(await page.locator("aside, #site-navigation, #at-rest-things").count(), 0)
    assert.equal(await page.locator("[data-regard]").count(), 4)
    if (build) assert.equal(await page.locator("#appliance-shell").getAttribute("data-build"), build)
    assert.equal(await note.isVisible(), false)
    const before = await standing()
    const zero = await current()
    const zeroPixels = await pixels()
    const packet = await aperture.getAttribute("data-source").then(JSON.parse)
    assert.equal(zero.address, "0")
    assert.equal(zero.cells, 512)
    assert.equal(new Set(packet.cells.map(cell => cell.id)).size, 512)
    assert.equal(zero.projectionPitch, 45)
    assert.ok(zero.sectionFacets > 0)
    assert.deepEqual(zero.reciprocal.from, packet.perch.origin)
    assert.ok(zero.reciprocal.residual < 1e-12)
    assert.equal(packet.things["reciprocal-five"].registration.direct_miss.through, false)
    await shot("zero")

    if (touch) await activate(pick("1"))
    else await pick("1").press("Enter")
    const one = await current()
    assert.equal(one.address, "1")
    assert.equal(one.leg.from, "0")
    assert.ok(one.illumination.primary.includes("seat"))
    assert.ok(one.illumination.secondary.includes("table"))
    assert.ok(one.illumination.dim.includes("projectioning-crossing"))
    await activate(pick("1"))
    assert.equal(await note.isVisible(), true)
    assert.equal(await note.getByRole("heading").textContent(), "Traversaling Seat")
    assert.deepEqual((await current()).cob, packet.line.original)
    await shot("one-ninth")
    await activate(page.locator("[data-through]"))
    const three = await current()
    assert.equal(three.address, "3")
    assert.equal(three.leg.from, "1")
    await shot("three")

    await activate(page.locator("[data-through]"))
    const six = await current()
    const sixPixels = await pixels()
    assert.equal(six.address, "6")
    assert.equal(six.leg.from, "3")
    assert.ok(six.illumination.primary.includes("six"))
    assert.deepEqual(six.illumination.secondary, ["reciprocal-five", "seam-curve"])
    assert.deepEqual(six.illumination.dim, ["eight", "projectioning-crossing"])
    await activate(page.locator("[data-sign]"))
    const b = await current()
    assert.equal(b.side, "B")
    assert.deepEqual(b.illumination, six.illumination)
    assert.notDeepEqual(b.leg.points, six.leg.points)
    assert.equal(b.leg.chord, six.leg.chord)
    await shot("six-reciprocal")
    await activate(page.locator("[data-return]"))
    assert.deepEqual(await current(), six)
    assert.equal(await pixels(), sixPixels)

    await activate(page.locator("[data-fold]"))
    assert.equal(await note.isVisible(), false)
    await activate(pick("1"))
    assert.equal((await current()).leg.from, "6")
    await activate(pick("1"))
    assert.equal(await note.isVisible(), true)
    await page.locator("#shell-cell").fill("EIGHT/7/7/0")
    await page.getByRole("button", {name: "Read", exact: true}).click()
    assert.equal((await current()).selectedCell, "EIGHT/7/7/0")
    assert.match(await note.locator("output").textContent(), /EIGHT\/7\/7\/0/)
    for (let step = 0; step < 7; step++) await canvas.press("Escape")
    assert.deepEqual(await current(), zero)
    assert.equal(await pixels(), zeroPixels)
    assert.equal(await standing(), before)
    assert.deepEqual(errors, [])
    output.push({viewport: [width, height], mode: touch ? "touch" : "mouse and keyboard",
      zero, one, three, six, reciprocalSix: b, zeroCanvasSha256: zeroPixels,
      sixCanvasSha256: sixPixels, exactReturn: true, standingEqual: true, errors})
    await page.close()
  }
} finally {
  await browser.close()
}
const record = JSON.stringify({build, viewports: output}, null, 2)
if (evidence) await writeFile(join(evidence, "browser.json"), record + "\n")
console.log(record)
