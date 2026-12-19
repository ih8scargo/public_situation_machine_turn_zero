import assert from "node:assert/strict"
import { writeFile } from "node:fs/promises"

const { chromium } = await import(process.env.PLAYWRIGHT_MODULE || "playwright")
const browser = await chromium.launch({
  executablePath: process.env.CHROMIUM_PATH,
  args: ["--no-sandbox"]
})

try {
  const page = await browser.newPage({ viewport: { width: 1280, height: 940 } })
  const errors = []
  page.on("pageerror", error => errors.push(error.message))
  const base = process.env.PSM_TOY_BOX_URL || "http://127.0.0.1:4001"
  await page.goto(new URL("/experiments/architecture", base).href)
  await page.locator(".phx-connected").first().waitFor()

  const room = page.locator("#room-toy-box")
  const part = id => page.locator("#rtb-head-" + id)
  const angles = () => Promise.all(["A", "B"].map(side => part(side).getAttribute("data-degrees")))
  const ray = side => part("ray-" + side).getAttribute("x2")
  const digest = () => Promise.all(["source", "standing"].map(scope => room.getAttribute(`data-${scope}-digest`)))
  const select = async (control, viaKeyboard = false) => {
    const revision = await room.getAttribute("data-revision")
    const button = part(control)
    if (viaKeyboard) {
      await button.focus()
      await page.keyboard.press("Enter")
    } else {
      await button.click()
    }
    await page.waitForFunction(value => document.querySelector("#room-toy-box").dataset.revision !== value, revision)
  }

  const before = await digest()
  const rayBefore = await Promise.all(["A", "B"].map(ray))
  for (const side of ["A", "B"]) assert.ok(await part(side).locator("svg").isVisible())
  assert.deepEqual(await angles(), ["0", "0"])
  await select("A-push")
  assert.deepEqual(await angles(), ["7.5", "0"])
  assert.notEqual(await ray("A"), rayBefore[0])
  assert.equal(await ray("B"), rayBefore[1])

  await select("B-pull", true)
  assert.deepEqual(await angles(), ["7.5", "-7.5"])
  assert.match(await part("angle").innerText(), /165\.0°|165°/)
  await select("A-return")
  await select("B-return", true)
  assert.deepEqual(await angles(), ["0", "0"])
  assert.deepEqual(await Promise.all(["A", "B"].map(ray)), rayBefore)
  assert.deepEqual(await digest(), before)
  assert.equal(await room.getAttribute("data-acquired-delta"), "0")

  await page.setViewportSize({ width: 390, height: 844 })
  assert.ok(await page.locator("#rtb-head-regarding").evaluate(region => region.scrollWidth <= region.clientWidth))
  assert.deepEqual(errors, [])
  if (process.env.PSM_HEAD_EVIDENCE) {
    await writeFile(process.env.PSM_HEAD_EVIDENCE, JSON.stringify({
      route: "/experiments/architecture", pointerAndKeyboard: true, independentHeads: true,
      returnExact: true, sourceAndStandingRetained: true, acquisitionDelta: 0,
      mobileWidth: 390, pageErrors: errors
    }, null, 2) + "\n")
  }
  console.log("PASS paired Head Regarding, pointer and keyboard, exact Return and 390 px layout.")
} finally {
  await browser.close()
}
