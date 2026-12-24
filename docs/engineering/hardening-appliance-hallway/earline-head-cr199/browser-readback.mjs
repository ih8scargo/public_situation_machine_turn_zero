import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT)
const entrance = process.env.PSM_BROWSER_MACHINE_URL
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
const scratch = process.env.EARLINE_CR199_SCRATCH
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
    const panel = page.locator("#at-rest-four-crossing")
    await open(panel)
    const hook = page.locator("#at-rest-hook")
    const snapshot = () => hook.evaluate(node => {
      const a = window.liveSocket.owner(node).getHook(node).appliance
      const view = a.model.view
      return {turn:a.context.standing.turn, acquired:a.context.restep.acquired,
        source:a.context.selected.source, view:[view.center.toArray(),view.yaw,view.elevation,view.range,view.zoom]}
    })
    const audio = () => page.evaluate(() => window.earlineSoundStarts)
    const before = await snapshot()
    const enteringAudio = await audio()
    assert.equal(before.turn, 1)
    const view = page.locator("#at-rest-four-crossing-chart")
    const output = page.locator("#at-rest-four-crossing-reading")
    const cases = []
    const corners = ["lower-left","upper-left","upper-right","lower-right"]
    for (const [chart, order] of [["A",corners],["B",[...corners].reverse()]]) {
      await view.selectOption(chart)
      for (const corner of order) {
        await action(panel.locator(`[data-understage="corner-${corner}"]`))
        await page.waitForFunction(({chart,corner}) => {
          const output = document.querySelector("#at-rest-four-crossing-reading")
          const reading = output?.dataset.reading && JSON.parse(output.dataset.reading)
          return reading?.chart === chart && reading.selected.corner === corner
        }, {chart,corner})
        const reading = JSON.parse(await output.getAttribute("data-reading"))
        assert.equal(reading.mounted_registration,null)
        assert.deepEqual(reading.circuit[0],reading.circuit.at(-1))
        cases.push({chart,corner,source:reading.source,from:reading.selected.from,
          direction:reading.selected.direction, target:reading.regard.target,
          inverseResidual:reading.selected.inverse_residual,circuit:reading.circuit})
      }
    }
    await action(panel.locator('[data-understage="corner-return"]'))
    await output.getByText("Entering Regarding restored").waitFor()
    assert.deepEqual(await snapshot(),before)
    assert.deepEqual(await audio(),enteringAudio)
    assert.deepEqual(errors,[])
    outputs.push({owner,input,turn:before.turn,ordinaryCorners:cases,exactReturn:true,noAdditionalAudio:true})
    await context.close()
  }
  await writeFile(scratch + "/browser.json", JSON.stringify({build, outputs}, null, 2))
} finally {
  await browser.close()
}
