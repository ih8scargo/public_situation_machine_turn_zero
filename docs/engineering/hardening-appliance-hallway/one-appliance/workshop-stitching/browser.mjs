import assert from "node:assert/strict"
import {mkdir, writeFile} from "node:fs/promises"
import {join} from "node:path"

const output = process.argv[2]
assert.ok(output, "Supply a local output directory")
await mkdir(output, {recursive: true})
const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})

try {
  const page = await browser.newPage({viewport: {width: 1280, height: 920}})
  await page.route("**/*", route => ["GET", "HEAD"].includes(route.request().method()) ? route.continue() : route.abort())
  await page.goto(process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4400/machine/at-rest?regard=diorama")
  const main = page.locator("#appliance-shell")
  assert.equal(await main.getAttribute("data-build"), "241d61a88a580ba00dc1bfe206568cb56e92a969")
  const aperture = page.locator("#shell-aperture")
  const canvas = aperture.locator("canvas").first()
  await page.waitForFunction(() => document.querySelector("#shell-aperture")?.dataset.witness)
  const read = () => aperture.evaluate(el => JSON.parse(el.dataset.witness))
  const standing = await main.getAttribute("data-standing")
  const states = []
  async function sample(name) {
    const {address, revision, side, view, nativeEye, flooring, cob, presentation} = await read()
    states.push({name, address, revision, side, view, nativeEye, flooring, cob, offset: presentation.offset})
    await canvas.screenshot({path: join(output, name + ".png")})
  }
  await page.locator("#shell-regard-1").click()
  await page.waitForFunction(() => JSON.parse(document.querySelector("#shell-aperture").dataset.witness).address === "1")
  const original = await read()
  await sample("a-seat")
  await canvas.focus()
  for (let i = 0; i < 5; i++) await canvas.press("ArrowLeft")
  await page.waitForFunction(start => JSON.parse(document.querySelector("#shell-aperture").dataset.witness).view.yaw !== start, original.view.yaw)
  await sample("a-side")
  for (let i = 0; i < 26 && !(await read()).flooring.fromUnder; i++) {
    await canvas.press("ArrowDown")
    await canvas.evaluate(() => new Promise(requestAnimationFrame))
  }
  assert.equal((await read()).flooring.fromUnder, true)
  await sample("a-underside")
  await page.locator("#shell-reciprocal").click()
  await page.waitForFunction(() => JSON.parse(document.querySelector("#shell-aperture").dataset.witness).side === "B")
  await sample("b-underside")
  await page.locator("#shell-regard-3").click()
  await page.waitForFunction(() => JSON.parse(document.querySelector("#shell-aperture").dataset.witness).address === "3")
  await page.locator("#shell-regard-1").click()
  await page.waitForFunction(() => !JSON.parse(document.querySelector("#shell-aperture").dataset.witness).flooring.fromUnder)
  await sample("b-seat")
  assert.equal(await main.getAttribute("data-standing"), standing)
  await writeFile(join(output, "browser.json"), JSON.stringify({states, standingPreserved: true}, null, 2) + "\n")
} finally {
  await browser.close()
}
