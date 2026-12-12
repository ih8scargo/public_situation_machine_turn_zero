import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4402/machine/at-rest"
const build = process.env.THIRTIETH_EXPECT_BUILD
assert.match(build, /^[a-f0-9]{40}$/)
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const cases = []
try {
  for (const [width, height, touch] of [[1280, 920, false], [390, 844, true], [844, 390, true]]) {
    const page = await browser.newPage({viewport: {width, height}, hasTouch: touch, reducedMotion: "reduce"})
    const errors = [], documents = []
    page.on("pageerror", error => errors.push(error.message))
    page.on("domcontentloaded", () => documents.push(page.url()))
    const $ = name => page.locator("#at-rest-" + name)
    const activate = node => touch ? node.tap() : node.click()
    const canvas = $("canvas"), aperture = $("aperture")
    const state = async () => {
      await page.evaluate(() => new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve))))
      return JSON.parse(await aperture.getAttribute("data-view"))
    }
    const signed = async name => JSON.parse(await $(name).textContent())
    assert.equal((await page.goto(entrance)).status(), 200)
    await page.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]").waitFor()
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
    assert.equal(await page.locator("main[data-constitutional-succession]").count(), 1)
    assert.equal(await page.locator("#at-rest canvas").count(), 1)
    assert.equal(await $("cob").count(), 1)
    assert.equal(await $("native-string").count(), 1)

    const receiver = await aperture.getAttribute("data-receiver-revision")
    await canvas.press("ArrowLeft")
    const aperturePose = await state()
    await activate($("two-origins").locator(":scope > summary"))
    await page.getByRole("status").filter({hasText: "Chart A. Signed internal issue"}).waitFor()
    const comparisons = []
    for (const chart of ["A", "B"]) {
      const origin = await signed("two-measures")
      assert.equal(origin.chart, chart)
      assert.equal(origin.human.issue_point, null)
      assert.equal(origin.machine.pupil, null)
      assert.equal(origin.machine.axial_comparison.referenceRayThroughBore, true)
      assert.equal(await $("two-lower").isDisabled(), true)

      const before = await state()
      await activate($("two-center"))
      const center = await state()
      assert.deepEqual(center.center, origin.transverse.monitor.center.native)
      assert.deepEqual([center.yaw, center.elevation, center.range, center.zoom],
        [before.yaw, before.elevation, before.range, before.zoom])
      await activate($("two-lower"))
      const lower = await state()
      assert.deepEqual(lower.center, origin.transverse.monitor.lower_left.native)
      assert.deepEqual(lower.center.map((value, i) => value - center.center[i]), origin.transverse.monitor.offset.native)
      if (chart === "A") await activate($("two-return"))
      else await $("two-return").press("Escape")
      assert.deepEqual(await state(), before)
      assert.equal(await $("two-center").evaluate(el => el === document.activeElement), true)
      assert.equal(await aperture.getAttribute("data-receiver-revision"), receiver)
      comparisons.push({origin, before, center, lower, exactReturn: true})
      await activate($("draft-bearing"))
      if (chart === "A") await page.getByRole("status").filter({hasText: "Chart B. Signed internal issue"}).waitFor()
    }
    assert.deepEqual(await state(), aperturePose)
    await activate($("two-computering").locator("summary"))
    await $("two-computering-standing").filter({hasText: "Door-to-computer"}).waitFor()
    const computering = await signed("two-computering-measures")
    assert.equal(computering.real_real.point, null)
    assert.equal(computering.door_assignment.standing, "held")
    await activate($("two-succession").locator("summary"))
    await $("two-succession-standing").filter({hasText: "requires two consecutive authored receipts"}).waitFor()

    const refusals = await $("hook").evaluate(async el => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      const params = {office: "origins", chart: "A", revision: app.root.dataset.build,
        source: app.things.get("ninth-perch").source}
      const probe = changes => new Promise(resolve =>
        app.sendPreference("at-rest-two-zero-read", {...params, ...changes}, resolve))
      return Promise.all([probe({revision: "stale"}), probe({source: "foreign"}),
        probe({chart: "foreign"}), probe({office: "acquire"})])
    })
    assert.ok(refusals.every(reply => typeof reply.refusal === "string" && !reply.reading))
    assert.deepEqual(documents, [entrance])
    assert.deepEqual(errors, [])
    cases.push({viewport: [width, height], touch, comparisons, computering, refusals, documents})
    await page.close()
    console.log(`Two ZERO,ZERO · ${width}×${height} · charts A/B, exact Return and scoped refusals`)
  }
} finally {
  await browser.close()
}
if (process.env.PSM_EVIDENCE) await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({build, entrance, cases}, null, 2) + "\n")
