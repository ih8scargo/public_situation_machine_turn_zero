import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_CR224_FIXTURE_FILE, "utf8"))
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const errors = []
const results = []
try {
  for (const [index, pair] of fixture.entries()) {
    const touch = index === 1
    const context = await browser.newContext({hasTouch: touch, reducedMotion: "reduce",
      viewport: touch ? {width: 420, height: 880} : {width: 1320, height: 960}})
    const page = await context.newPage()
    page.on("pageerror", error => errors.push(error.message))
    await page.goto(process.env.PSM_BROWSER_MACHINE_URL)
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
    const panel = page.locator("#at-rest-gallery-plan")
    await page.locator(".phx-connected #steward-profile > summary").click()
    const form = page.locator("#steward-credentials")
    await form.locator("#profile_name").fill(index === 0 ? pair.pupil : pair.teacher)
    await form.locator("#profile_password").fill("synthetic-private-passphrase")
    await form.locator('[name="profile[action]"][value="return"]').click()
    await page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"})
    await page.locator("#at-rest-things > summary").click()
    await page.locator("#at-rest-choice-ninth-perch").click()
    await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
    await page.locator("#at-rest-native-iii > summary").click()
    await panel.waitFor()
    const snapshot = () => page.locator("#at-rest-hook").evaluate(node => {
      const app = window.liveSocket.owner(node).getHook(node).appliance
      return {scope: app.context.scope, revision: app.context.receiver_revision, standing: app.context.standing,
        selected: app.selected, native: app.native, restep: app.context.restep}
    })
    const prior = await snapshot()
    const pad = panel.locator("[data-tracking-pad]")
    const output = panel.locator("[data-tracking-readout]")
    const read = () => output.textContent()
    assert.match(await read(), /^A · 6\.000000, 3\.020000, -2\.000000/)
    assert.match(await read(), /1\.500000 .*1\.628631/)
    assert.equal(await panel.locator("[data-plan-door]").count(), 8)
    for (const button of await panel.locator("[data-plan-door]").all()) {
      await button.press("Enter")
      assert.equal(await button.getAttribute("aria-pressed"), "true")
    }
    await pad.press("ArrowRight")
    assert.match(await read(), /^A · 6\.081432/)
    await pad.press("Shift+ArrowLeft")
    assert.match(await read(), /^A · 6\.065145/)
    await pad.press("Escape")
    assert.match(await read(), /^A · 6\.000000/)
    await panel.locator("[data-tracking-purchase='0']").press("Enter")
    assert.doesNotMatch(await read(), /^A · 6\.000000/)
    for (let i = 0; i < 13; i++) await pad.press("ArrowDown")
    for (let i = 0; i < 10; i++) await pad.press("ArrowRight")
    assert.match(await read(), /reference vector crosses equator.*offset from bottom of Outer U/)
    await panel.locator("[data-tracking-return]").press("Enter")
    await panel.locator("[data-chart]").selectOption("B")
    assert.match(await read(), /^B · 9\.000000, 3\.020000, -2\.620000 · inverse [\de+.-]+/)
    await pad.scrollIntoViewIfNeeded()
    const b = await pad.boundingBox()
    const x = b.x + b.width/2, y = b.y + b.height/2
    if (touch) {
      await page.touchscreen.tap(x + b.width / 4, y)
      assert.doesNotMatch(await read(), /^B · 9\.000000/)
      const cdp = await context.newCDPSession(page)
      await cdp.send("Input.dispatchTouchEvent", {type:"touchStart", touchPoints:[{x, y}]})
      await cdp.send("Input.dispatchTouchEvent", {type:"touchMove", touchPoints:[{x:x+b.width/4,y}]})
      await cdp.send("Input.dispatchTouchEvent", {type:"touchCancel", touchPoints:[]})
      await output.filter({hasText: /^B · 9\.000000/}).waitFor()
    } else {
      await page.mouse.move(x, y)
      await page.mouse.down()
      await page.mouse.move(x + b.width/4, y)
      assert.doesNotMatch(await read(), /^B · 9\.000000/)
      await page.mouse.move(x + b.width * .55, y)
      await output.filter({hasText: /^B · 9\.000000/}).waitFor()
      await page.mouse.up()
    }
    assert.deepEqual(await snapshot(), prior)
    await page.locator("#at-rest-native-iii > summary").click()
    await panel.waitFor({state: "hidden"})
    await page.locator("#at-rest-native-iii > summary").click()
    await panel.waitFor()
    assert.match(await read(), /^B · 9\.000000/)
    assert.deepEqual(await snapshot(), prior)
    results.push({input: touch ? "touch and keyboard" : "pointer and keyboard", owner: index + 1,
      charts:["A","B"], surveyedDoors:8, recordUnchanged:true})
    await context.close()
  }
  assert.deepEqual(errors, [])
  console.log(JSON.stringify({build, results}))
} finally {
  await browser.close()
}
