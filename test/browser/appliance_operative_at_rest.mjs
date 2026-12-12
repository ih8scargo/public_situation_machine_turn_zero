import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = "http://127.0.0.1:4402/machine/at-rest"
const build = process.env.THIRTIETH_EXPECT_BUILD
const measuringBaseline = process.env.PSM_BASELINE === "1"
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const cases = []
try {
  for (const [width, height, touch, colorScheme] of [
    [1280, 920, false, "light"], [390, 844, true, "dark"], [844, 390, true, "dark"]
  ]) {
    const page = await browser.newPage({viewport: {width, height}, hasTouch: touch, colorScheme})
    const errors = []
    page.on("pageerror", error => errors.push(error.message))
    const $ = id => page.locator("#at-rest-" + id)
    const joined = () => page.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]").waitFor()
    const start = performance.now()
    assert.equal((await page.goto(entrance)).status(), 200)
    await joined()
    const coldMs = performance.now() - start
    const warmStart = performance.now()
    await page.reload()
    await joined()
    const warmMs = performance.now() - warmStart
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
    const before = await $("aperture").getAttribute("data-receiver-revision")
    const buttons = await page.locator("#at-rest button").count()
    const disclosures = await page.locator("#at-rest details").count()
    const immutableReadUs = Number(await page.locator("#at-rest").getAttribute("data-scene-read-us"))
    const editBox = await $("draft-edit").boundingBox()
    await $("draft-edit").press("Enter")
    const field = $("native-string")
    await field.fill("Disposable keyboard witness")
    const palette = await field.evaluate(el => {
      const style = getComputedStyle(el)
      return {foreground: style.color, surface: style.backgroundColor, caret: style.caretColor, size: style.fontSize}
    })
    await $("draft-editor-return").press("Enter")
    assert.equal(await $("draft-edit").evaluate(el => el === document.activeElement), true)
    let charts
    if (!measuringBaseline) {
      assert.equal(await $("coming-aboard").count(), 0)
      assert.ok(editBox.y >= 0 && editBox.y + editBox.height <= height)
      assert.deepEqual(palette, {foreground: "rgb(48, 42, 32)", surface: "rgb(255, 248, 234)", caret: "rgb(48, 42, 32)", size: "16px"})
      await $("things").locator(":scope > summary").press("Enter")
      await $("thing-list").locator('[data-thing="transverse-bar"]').press("Enter")
      await page.locator('#at-rest-aperture[data-selected="transverse-bar"]').waitFor()
      const basis = $("native-basis")
      const pose = await $("aperture").getAttribute("data-view")
      const rejected = await $("hook").evaluate(el => {
        const app = window.liveSocket.owner(el).getHook(el).appliance
        return new Promise(resolve => app.sendPreference("at-rest-native-basis", {
          chart: "B", a: "unissued", revision: app.root.dataset.build,
          source: app.context.selected.source
        }, resolve))
      })
      assert.match(rejected.refusal, /View A first/)
      await basis.locator(":scope > summary").press("Enter")
      const record = async chart => {
        await $("native-basis-status").filter({hasText: "View " + chart}).waitFor()
        return JSON.parse(await basis.locator("[data-basis]").getAttribute("data-basis"))
      }
      const a = await record("A")
      await $("draft-bearing").press("Enter")
      const b = await record("B")
      assert.equal(a.source, b.source)
      assert.equal(a.on_on.extent, b.on_on.extent)
      assert.equal(b.piton.mount, null)
      assert.deepEqual(a.letter, b.letter)
      await $("draft-bearing").press("Enter")
      await record("A")
      await page.waitForFunction(pose => document.querySelector("#at-rest-aperture").dataset.view === pose, pose)
      assert.equal(await page.locator("#at-rest canvas").count(), 1)
      assert.equal(await $("native-string").count(), 1)
      assert.equal(await $("native-status").textContent(), "AT REST")
      assert.deepEqual(JSON.parse(await $("aperture").getAttribute("data-receiver-revision")).slice(0,3),
        JSON.parse(before).slice(0,3))
      charts = {A: a.on_on, B: b.on_on, letter: a.letter.interval, coil: a.coil, rejected, exactReturn: true}
    }
    assert.deepEqual(errors, [])
    cases.push({viewport:[width,height], touch, coldMs, warmMs, immutableReadUs, buttons, disclosures, editY:editBox.y, palette, charts})
    console.log(`${width}×${height} · ${measuringBaseline ? "baseline" : "operative"} · ${coldMs.toFixed(0)}ms cold`)
    await page.close()
  }
} finally {
  await browser.close()
}
if (process.env.PSM_EVIDENCE) await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({build, entrance, cases}, null, 2) + "\n")
