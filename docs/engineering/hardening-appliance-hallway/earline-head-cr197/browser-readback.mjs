import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT)
const entrance = process.env.PSM_BROWSER_MACHINE_URL
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
const scratch = process.env.EARLINE_CR197_SCRATCH
const fixture = JSON.parse(await readFile(scratch + "/entering-fixture.json", "utf8"))
const build = process.env.THIRTIETH_EXPECT_BUILD

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const outputs = []

try {
  for (const [owner, input] of [["a","keyboard"], ["b","touch"]]) {
    const touch = input === "touch"
    const context = await browser.newContext({viewport: touch ? {width:390,height:844} : {width:1280,height:920},
      hasTouch: touch, reducedMotion: "reduce"})
    await context.addInitScript(() => {
      window.earlineSoundStarts = []
      const start = AudioScheduledSourceNode.prototype.start
      AudioScheduledSourceNode.prototype.start = function (...args) {
        window.earlineSoundStarts.push(this.constructor.name)
        return start.apply(this, args)
      }
    })
    const page = await context.newPage()
    const errors = []
    page.on("pageerror", error => errors.push(error.message))
    page.setDefaultTimeout(40000)
    const action = locator => touch ? locator.tap() : locator.press("Enter")
    const open = async locator => {
      if (await locator.getAttribute("open") === null) await action(locator.locator(":scope > summary"))
    }
    await page.goto(entrance)
    await open(page.locator(".phx-connected #steward-profile"))
    const credentials = page.locator("#steward-credentials")
    await credentials.locator("#profile_name").fill(fixture[owner])
    await credentials.locator("#profile_password").fill("synthetic-private-passphrase")
    await credentials.locator('[name="profile[action]"][value="return"]').click()
    await page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"})
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
    await open(page.locator("#at-rest-things"))
    await action(page.locator("#at-rest-choice-ninth-perch"))
    await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
    await open(page.locator("#at-rest-understage"))
    const panel = page.locator('[data-docent-furnishing]')
    const part = name => panel.locator(`[data-en-${name}]`)
    const control = id => panel.locator(`[data-docent="furnishing-${id}"]`)
    const hook = page.locator("#at-rest-hook")
    const snapshot = () => hook.evaluate(node => {
      const a = window.liveSocket.owner(node).getHook(node).appliance
      return {turn:a.context.standing.turn, acquired:a.context.restep.acquired,
        source:a.context.selected.source, view:a.aperture.dataset.view}
    })
    const audio = () => page.evaluate(() => window.earlineSoundStarts)
    const before = await snapshot()
    const enteringAudio = await audio()
    assert.equal(before.turn, 1)
    await action(control("ask"))
    await part("status").getByText(/through U13/).waitFor()
    assert.ok(await part("controls").isHidden())
    await action(control("no"))
    await part("status").getByText(/declined/).waitFor()
    assert.deepEqual(await snapshot(), before)

    await action(control("ask"))
    await part("status").getByText(/through U13/).waitFor()
    await action(control("yes"))
    await part("controls").waitFor()
    const packet = await hook.evaluate(node => {
      const app = window.liveSocket.owner(node).getHook(node).appliance
      const request = source => new Promise(resolve =>
        app.sendPreference("at-rest-en-furnishing", {source}, resolve))
      return (async () => ({
        matching: await request(app.context.selected.source),
        stale: await request("stale-ninth")
      }))()
    })
    assert.match(packet.stale.refusal, /signed NINTH/)
    assert.match(packet.matching.reading.folder, /FOLDER FOR EN-FURNISHING-MENTING/)
    assert.match(packet.matching.reading.purchase_reading, /TURN 1|acquired|SEVENTH/i)
    await action(control("return"))
    await part("controls").waitFor({state:"hidden"})
    assert.deepEqual(await snapshot(), before)
    const afterAudio = await audio()
    assert.deepEqual(afterAudio, enteringAudio)
    assert.deepEqual(errors, [])
    outputs.push({owner,input, source:before.source, turn:before.turn,
      folder:packet.matching.reading.folder, groundward:packet.matching.reading.groundward,
      purchase:packet.matching.reading.purchase_reading, staleRefusal:packet.stale.refusal,
      exactReturn:true, noAdditionalAudio:true, declinedUnchanged:true})
    await context.close()
  }
  await writeFile(scratch + "/browser.json", JSON.stringify({build, outputs}, null, 2))
} finally {
  await browser.close()
}
