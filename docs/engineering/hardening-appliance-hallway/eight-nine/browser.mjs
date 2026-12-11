import assert from "node:assert/strict"
import {createHash} from "node:crypto"
import {readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const measure = JSON.parse(await readFile(new URL("./native.json", import.meta.url)))
const build = "ce88844b1c263b0fd66aff36642e287187888b82"
const entrance = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4390/machine/at-rest"
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const output = []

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
      const frame = JSON.parse(payload)
      if (frame[3] === "event") operations.push(frame[4]?.event)
    }))
    const activate = locator => touch ? locator.tap() : locator.click()
    await page.goto(entrance)
    const root = page.locator("#shell-aperture[data-witness]")
    await root.waitFor()
    const main = page.locator("#appliance-shell")
    assert.equal(await main.getAttribute("data-build"), build)
    assert.equal(await root.locator("#shell-cob").count(), 1)
    const canvas = root.locator("canvas")
    assert.equal(await canvas.count(), 1)
    const read = () => root.getAttribute("data-witness").then(JSON.parse)
    const pixels = async () => createHash("sha256")
      .update(await canvas.evaluate(node => node.toDataURL())).digest("hex")
    const start = await read()
    const originalCanvas = await pixels()
    const standing = await main.getAttribute("data-standing")
    const packet = await root.getAttribute("data-source")
    const source = JSON.parse(packet)
    const address = measure.manifold.sample.id
    const cell = source.cells.find(entry => entry.id === address)
    assert.deepEqual(cell.center, measure.manifold.sample.center)
    assert.deepEqual(cell.frameB, measure.manifold.sample.frameB)

    const project = () => root.evaluate((element, points) => {
      const hook = window.liveSocket.owner(element).getHook(element)
      const result = Object.fromEntries(Object.entries(points).map(([id, p]) => [id, hook.theatre.project(p)]))
      return {points: result, side: hook.state.side}
    }, {
      "ZERO": measure.squares.grounded.center,
      "EIGHT rail": measure.courses.eight_point,
      "EIGHT roof": measure.courses.roof,
      "NINTH Flat": measure.squares.flat_center,
      "EIGHT opening": measure.courses.historical.opening,
      "sample cell": cell.center,
      "Lower-left XT": measure.projectioning.lower_left.point
    })

    await canvas.press("i")
    await page.locator("#shell-cell").fill(address)
    await activate(page.getByRole("button", {name: "Read", exact: true}))
    const a = await read()
    assert.equal(a.selectedCell, address)
    const viewA = await project()
    await activate(page.locator("[data-sign]"))
    const b = await read()
    assert.equal(b.selectedCell, address)
    assert.equal(b.side, "B")
    const viewB = await project()
    assert.notDeepEqual(viewB.points, viewA.points)
    await canvas.press("PageUp")
    const approach = await read()
    assert.ok(approach.view.range < b.view.range)
    assert.equal(approach.selectedCell, address)
    await canvas.press("Escape")
    assert.deepEqual(await read(), b)
    await canvas.press("Escape")
    assert.deepEqual(await read(), a)
    await canvas.press("Escape")
    await canvas.press("Escape")
    assert.deepEqual(await read(), start)
    assert.equal(await pixels(), originalCanvas)
    assert.equal(await main.getAttribute("data-standing"), standing)
    assert.equal(await root.getAttribute("data-source"), packet)
    assert.deepEqual(writes, [])
    assert.deepEqual(operations, [])

    output.push({viewport, input: touch ? "touch election, keyboard range" : "pointer and keyboard",
      address, cell, viewA, viewB, rangeB: b.view.range, approachedRangeB: approach.view.range,
      identicalCanvas: true, exactReturn: true, unchangedPacket: true, unchangedStanding: true, writes, operations})
    await page.close()
  }
} finally {
  await browser.close()
}

console.log(JSON.stringify({build, viewports: output}, null, 2))
