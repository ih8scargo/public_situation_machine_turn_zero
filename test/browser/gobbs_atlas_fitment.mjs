import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const url = process.env.PSM_ATLAS_CAB_URL
assert.match(url, /^http:\/\/127\.0\.0\.1:\d+\/experiments\/architecture\?mode=companion$/)
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader"]
})
try {
  const page = await browser.newPage({viewport:{width:1400,height:920}, reducedMotion:"reduce"})
  page.setDefaultTimeout(60000)
  const host = page.locator("#opening-geometry")
  const read = () => host.evaluate(el => ({
    distance:el.dataset.navDistance, velocity:el.dataset.navVelocity, position:el.dataset.cobPosition,
    seat:el.dataset.cobRegarding, sign:el.querySelector("#course-sign-reading").getAttribute("data-sign")
  }))
  const control = id => page.locator("#" + id)
  await page.goto(url)

  async function appoint() {
    await page.waitForFunction(() => document.querySelector("#opening-geometry")?.dataset.ready === "true")
    const ring = await control("pulling-ring").boundingBox()
    await page.mouse.move(ring.x + ring.width / 2, ring.y + ring.height / 2)
    await page.mouse.down()
    await page.mouse.move(ring.x + ring.width / 2, ring.y + ring.height / 2 + 30, {steps:8})
    await page.mouse.up()
    await control("early-puffing-squeeze").click()
    await control("take-hold-cob").click()
    await control("cob-handoff-depth").evaluate(input => {
      input.value = 100
      input.dispatchEvent(new Event("input", {bubbles:true}))
    })
    await control("complete-cob-handoff").click()
    await page.waitForFunction(() => document.querySelector("#opening-geometry").dataset.handoff === "retained")
    await control("appoint-traversal-course").click()
    await page.waitForFunction(() => JSON.parse(document.querySelector("#opening-geometry").dataset.model).traversal.appointed)
    await control("gauge-workshop").locator("summary").click()
  }

  const elect = () => control("gauge-workshop-enter").click()
  const result = () => control("gauge-workshop-result").textContent()
  const returnCab = () => control("gauge-workshop-return").click()
  const waitForStation = name => page.waitForFunction(station =>
    document.querySelector("#gauge-workshop-result").dataset.station === station, name)
  const hold = async (id, check) => {
    const button = control(id)
    await button.focus()
    await page.keyboard.down("Space")
    try { await check() } finally { await page.keyboard.up("Space") }
  }

  await appoint()
  const outside = await read()
  await elect()
  const scrub = host.locator("#cob-skate-purchase")
  await scrub.focus()
  await page.keyboard.press("End")
  assert.match(await result(), /Scrub is outside/)
  await returnCab()
  assert.deepEqual(await read(), outside)
  assert.equal(await page.evaluate(() => document.activeElement.id), "gauge-workshop-enter")

  await control("take-cob-regarding").click()
  const entering = await read()
  await elect()
  await control("gauge-workshop-visual").check()
  await control("gauge-workshop-gear").selectOption("B")
  await hold("treadmill-strong", () => waitForStation("SIX"))
  assert.match(await result(), /SIX · forward/)
  await control("cob-immediate-stop").click()
  await control("cob-reverse-drive").click()
  await hold("treadmill-strong", () => waitForStation("EIGHT"))
  assert.match(await result(), /EIGHT · reverse/)
  await returnCab()
  assert.deepEqual(await read(), entering)
  await control("gauge-workshop-replay").click()
  const replay = await result()
  assert.match(replay, /Replay · EIGHT · reverse · Gear B/)
  await page.reload()
  await page.waitForFunction(() => document.querySelector("#opening-geometry")?.dataset.ready === "true")
  await page.waitForFunction(() => JSON.parse(document.querySelector("#opening-geometry").dataset.model).traversal.appointed)
  await control("gauge-workshop").locator("summary").click()
  await control("gauge-workshop-replay").click()
  assert.equal(await result(), replay)

  await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({
    forward:true, reverse:true, scrubRefused:true, restoredCabAndFocus:true, replayAfterReload:true, replay
  }) + "\n")
} finally {
  await browser.close()
}
