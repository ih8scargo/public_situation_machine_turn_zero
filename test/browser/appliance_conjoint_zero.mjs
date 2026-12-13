import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"

const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
assert.match(entrance, /^http:\/\/127\.0\.0\.1:(14552|4402)\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})

const cases = []
try {
  for (const [width, height, hasTouch] of [[1280, 920, false], [390, 844, true], [844, 390, true]]) {
    const page = await browser.newPage({viewport: {width, height}, hasTouch})
    const errors = []
    page.on("pageerror", error => errors.push(error.message))
    const press = node => hasTouch ? node.tap() : node.press("Enter")
    const aperture = page.locator("#at-rest-aperture")
    const canvas = page.locator("#at-rest-canvas")
    const panel = page.locator("#at-rest-conjoint")
    const summary = panel.locator(":scope > summary")
    const action = name => panel.locator('[data-conjoint-action="' + name + '"]')
    const zeroes = panel.locator("[data-conjoint-zero]")
    const lower = zeroes.locator("[data-conjoint-zero-lower]")
    const upper = zeroes.locator("[data-conjoint-zero-upper]")
    const measureDetails = panel.locator("details:has(> [data-conjoint-measures])")
    const pose = () => aperture.getAttribute("data-view")
    const waitPose = prior => page.waitForFunction(value =>
      document.querySelector("#at-rest-aperture").dataset.view === value, prior)
    const chart = value => panel.and(page.locator('[data-chart="' + value + '"]')).waitFor()
    const readState = () => page.locator("#at-rest-hook").evaluate(node => {
      const app = window.liveSocket.owner(node).getHook(node).appliance
      return {
        standing: app.context.standing,
        nativeReceipt: app.context.native_iii.receipt,
        regard: app.conjointRegard.measurement,
        layers: app.conjointRegard.zeroLayer?.children.length
      }
    })

    assert.equal((await page.goto(entrance)).status(), 200)
    await page.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]").waitFor()
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
    await page.locator("#at-rest-things > summary").press("Enter")
    await page.locator('#at-rest-thing-list [data-thing="ninth-perch"]').press("Enter")
    await aperture.and(page.locator('[data-selected="ninth-perch"]')).waitFor()
    const entry = await pose()
    const initial = await readState()

    await press(summary)
    await chart("A")
    await press(zeroes.locator(":scope > summary"))
    await zeroes.getByText(/17 source stations/).waitFor()
    const lowerOrigin = await lower.getAttribute("data-native-origin")
    const priorPivot = await upper.getAttribute("data-pose")
    assert.ok(lowerOrigin && priorPivot)
    const viewA = await readState()
    assert.equal(viewA.layers, 7)
    const {lower: seated, upper: regard, paired_extent: paired, signed_resolution: resolution} =
      viewA.regard.conjoint_zero
    assert.equal(regard.pretend.degrees, 45)
    assert.deepEqual(JSON.parse(lowerOrigin), seated.native_mouth)
    assert.equal(seated.originating_pinning, null)
    assert.equal(paired.mounted_lanterning, null)
    assert.equal(paired.stations.length, 17)
    assert.ok(paired.max_rate_residual < 1e-9)
    assert.equal(resolution.material_head_confirmation, null)
    assert.equal(resolution.material_tail_pinning, null)
    const fit = viewA.regard.workshop_fitment.active_fitment
    assert.equal(fit.candidates.length, 2)
    assert.equal(fit.conjoint_investigation.elected, null)
    assert.ok(fit.conjoint_investigation.support.support_minimum < 0)

    await canvas.press("ArrowRight")
    await page.waitForFunction(prior => document.querySelector("[data-conjoint-zero-upper]").dataset.pose !== prior,
      priorPivot)
    assert.equal(await lower.getAttribute("data-native-origin"), lowerOrigin)
    assert.deepEqual((await readState()).standing, initial.standing)
    const changed = await pose()
    assert.notEqual(changed, entry)

    await press(action("B"))
    await chart("B")
    const viewB = await readState()
    assert.notDeepEqual(viewB.regard.conjoint_zero.lower.native_mouth, seated.native_mouth)
    assert.ok(viewB.regard.conjoint_zero.paired_extent.max_rate_residual < 1e-9)
    await press(action("A"))
    await chart("A")
    await waitPose(changed)

    await press(measureDetails.locator(":scope > summary"))
    await measureDetails.getByText(/same_target_optical_extent/).waitFor()
    await press(action("return"))
    await panel.and(page.locator(":not([open])")).waitFor({state: "visible"})
    await waitPose(entry)
    assert.ok(await summary.evaluate(node => document.activeElement === node))
    const after = await readState()
    assert.deepEqual(after.standing, initial.standing)
    assert.deepEqual(after.nativeReceipt, initial.nativeReceipt)
    assert.equal(after.layers, undefined)
    assert.deepEqual(errors, [])
    cases.push({
      viewport: [width, height], hasTouch, stations: paired.stations.length,
      rateResidual: paired.max_rate_residual, supportMinimum: fit.conjoint_investigation.support.support_minimum,
      upperPivot: true, lowerHeld: true, exactReciprocalAndEntryReturn: true, materialHoldsPreserved: true
    })
    await page.close()
  }
} finally {
  await browser.close()
}

const evidence = JSON.stringify({build, entrance, cases}, null, 2) + "\n"
if (process.env.PSM_ZERO_EVIDENCE) await writeFile(process.env.PSM_ZERO_EVIDENCE, evidence)
process.stdout.write(evidence)
