import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const url = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4175/machine/at-rest"
const build = "93b55e5f68ff60c9950417eb110e2a65b72e90a0"
assert.match(url, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
const fixtures = JSON.parse(await readFile(process.argv[2], "utf8"))
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})

function phase(reading) {
  return {bar: reading.bar, elected: reading.elected,
    firstRefusal: reading.sweep?.find(sample => sample.finite_cut === null) ?? null}
}

async function witness(width, height, input) {
  const touch = input === "touch"
  const context = await browser.newContext({viewport: {width, height}, hasTouch: touch, reducedMotion: "reduce"})
  try {
    const page = await context.newPage()
    page.setDefaultTimeout(30000)
    const errors = []
    page.on("pageerror", error => errors.push(error.message))
    const press = locator => touch ? locator.tap() : input === "keyboard" ? locator.press("Enter") : locator.click()
    const open = async details => {
      if (await details.getAttribute("open") === null) await press(details.locator(":scope > summary"))
    }
    await page.goto(url)
    await open(page.locator(".phx-connected #steward-profile"))
    const form = page.locator("#steward-credentials")
    await form.locator("#profile_name").fill(fixtures[input])
    await form.locator("#profile_password").fill("synthetic-private-passphrase")
    await Promise.all([page.waitForNavigation({waitUntil: "domcontentloaded"}),
      press(form.locator('[name="profile[action]"][value="return"]'))])
    await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
    const aperture = page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]')
    const chooseNinth = async () => {
      await open(page.locator(".phx-connected #at-rest-things"))
      await press(page.locator("#at-rest-choice-ninth-perch"))
      await aperture.waitFor()
    }
    await chooseNinth()
    const state = () => page.locator("#at-rest-hook").evaluate(node => {
      const app = window.liveSocket.owner(node).getHook(node).appliance
      return {turn: app.context.standing.turn, acquired: app.context.restep.acquired,
        term: app.context.restep.acquired?.draft_revision ?? null,
        file: app.context.standing.file ?? null, reference: app.context.receiver_revision,
        selected: app.context.selected.id, view: app.aperture.dataset.view}
    })
    async function bounds() {
      return page.evaluate(() => {
        function rect(selector) {
          const r = document.querySelector(selector).getBoundingClientRect()
          return [r.x + window.scrollX, r.y + window.scrollY, r.width, r.height]
        }
        return {viewport: [innerWidth, innerHeight], documentWidth: document.documentElement.scrollWidth,
          square: rect("#at-rest-aperture"), canvas: rect("#at-rest-aperture canvas"),
          detail: rect("[data-tuple-plane-detail]")}
      })
    }
    const entering = await state()
    assert.equal(entering.turn, 0)
    assert.equal(entering.acquired, null)
    const before = await bounds()
    const panel = page.locator("#at-rest-conjoint")
    await open(panel)
    await panel.and(page.locator('[data-chart="A"]')).waitFor()
    const tuple = panel.locator("[data-conjoint-tupleship]")
    await open(tuple)
    await page.waitForFunction(() => {
      const node = document.querySelector("#at-rest-hook")
      const tuple = window.liveSocket.owner(node).getHook(node).appliance.conjointRegard.tupleship
      return tuple.ready() && !tuple.controls.disabled
    })
    const akimbo = async name => {
      const button = tuple.locator(`[data-tuple-action="akimbo-${name}"]`)
      await press(button)
      return (await button.textContent()).trim()
    }
    const detail = tuple.locator("[data-tuple-plane-detail]")
    const reading = async () => JSON.parse(await detail.textContent())
    const labels = {neutral: await akimbo("return")}
    await detail.waitFor()
    const neutral = await reading()
    assert.equal(neutral.elected, null)
    assert.equal(neutral.seam.registry.normalized_center, .5)
    assert.equal(neutral.seam.netting.capture, null)
    const opened = await bounds()
    const reports = {}
    for (const [side, stations] of [["left", [1, 0]], ["right", [0, 1]]]) {
      labels[side] = await akimbo(side)
      const push = await reading()
      assert.deepEqual(push.elected.stations, stations)
      assert.deepEqual(push.seam, neutral.seam)
      assert.equal(push.bar.lock, "from")
      assert.equal(push.sweep.length, 9)
      assert.equal(push.sweep[1].finite_cut, null)
      assert.ok(push.elected.inverse_residual < 1e-9)
      labels.reciprocal = await akimbo("reverse")
      const pull = await reading()
      assert.equal(pull.bar.lock, "toward")
      assert.deepEqual(pull.seam, neutral.seam)
      assert.notDeepEqual(pull.bar.path, push.bar.path.slice().reverse())
      assert.deepEqual(pull.sweep, push.sweep.slice().reverse())
      assert.deepEqual([pull.course.from, pull.course.toward], [push.course.toward, push.course.from])
      assert.deepEqual([pull.tamping.before, pull.tamping.after], [push.tamping.after, push.tamping.before])
      const taken = await state()
      for (const key of ["turn", "file", "term", "reference", "acquired"]) {
        assert.deepEqual(taken[key], entering[key])
      }
      await akimbo("return")
      assert.deepEqual(await reading(), neutral)
      reports[side] = {
        push: phase(push), pull: phase(pull), refusedCross: push.sweep[1], exactNeutral: true,
        lockedCurveGap: Math.max(...pull.bar.path.map((p, i) =>
          Math.hypot(...p.map((x, k) => x - push.bar.path.at(-1-i)[k])))),
      }
    }
    const restore = panel.locator('[data-conjoint-action="return"]')
    labels.exact = (await restore.textContent()).trim()
    await press(restore)
    await page.waitForFunction(view => document.querySelector("#at-rest-aperture").dataset.view === view, entering.view)
    assert.deepEqual(await state(), entering)
    await page.reload()
    await chooseNinth()
    const reopened = await state()
    for (const key of ["turn", "file", "term", "reference", "acquired"]) {
      assert.deepEqual(reopened[key], entering[key])
    }
    assert.deepEqual(errors, [])
    return {input, build, labels, entering, reopened, before, opened,
      neutral: {bar: neutral.bar, seam: neutral.seam}, reports, exactReturn: true}
  } finally {
    await context.close()
  }
}

try {
  const results = []
  for (const spec of [[1280, 920, "keyboard"], [1280, 920, "pointer"],
    [390, 844, "touch"], [844, 390, "touch"]]) results.push(await witness(...spec))
  await writeFile(process.argv[3], JSON.stringify(results, null, 2) + "\n")
} finally {
  await browser.close()
}
