import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_CR173_REFERENCE_FIXTURE, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})

async function witness(profile, chart, input) {
  const touch = input === "touch"
  const context = await browser.newContext({
    viewport: touch ? {width: 390, height: 844} : {width: 1280, height: 920},
    hasTouch: touch, reducedMotion: "reduce"
  })
  try {
    const page = await context.newPage()
    const errors = []
    page.on("pageerror", error => errors.push(error.message))
    page.setDefaultTimeout(35000)
    const press = locator => touch ? locator.tap() : input === "keyboard" ? locator.press("Enter") : locator.click()
    const open = async details => {
      if (await details.getAttribute("open") === null) await press(details.locator(":scope > summary"))
    }
    await page.goto(entrance)
    await open(page.locator(".phx-connected #steward-profile"))
    const form = page.locator("#steward-credentials")
    await form.locator("#profile_name").fill(profile)
    await form.locator("#profile_password").fill("synthetic-private-passphrase")
    await Promise.all([page.waitForNavigation({waitUntil: "domcontentloaded"}),
      press(form.locator('[name="profile[action]"][value="return"]'))])
    await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
    await open(page.locator("#at-rest-things"))
    await press(page.locator("#at-rest-choice-ninth-perch"))
    const aperture = page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]')
    await aperture.waitFor()
    const state = () => page.locator("#at-rest-hook").evaluate(node => {
      const app = window.liveSocket.owner(node).getHook(node).appliance
      return {turn: app.context.standing.turn, receipt: app.context.restep.acquired,
        selected: app.context.selected.id, view: app.aperture.dataset.view}
    })
    const entering = await state()
    const panel = page.locator("#at-rest-conjoint")
    const regard = name => press(panel.locator(`[data-conjoint-action="${name}"]`))
    await open(panel)
    await panel.and(page.locator('[data-chart="A"]')).waitFor()
    if (chart === "B") {
      await regard("B")
      await panel.and(page.locator('[data-chart="B"]')).waitFor()
    }
    const tuple = panel.locator("[data-conjoint-tupleship]")
    const detail = tuple.locator("[data-tuple-plane-detail]")
    const akimbo = name => press(tuple.locator(`[data-tuple-action="akimbo-${name}"]`))
    const reading = async () => JSON.parse(await detail.textContent())
    await open(tuple)
    await page.waitForFunction(() => {
      const node = document.querySelector("#at-rest-hook")
      const app = window.liveSocket.owner(node).getHook(node).appliance
      const tuple = app.conjointRegard.tupleship
      return tuple.ready() && !tuple.controls.disabled
    })
    await akimbo("return")
    await detail.waitFor()
    const neutral = await reading()
    assert.equal(neutral.elected, null)
    assert.equal(neutral.seam.registry.normalized_center, .5)
    assert.equal(neutral.seam.netting.capture, null)
    const reports = {}
    for (const [side, stations] of [["left", [1, 0]], ["right", [0, 1]]]) {
      await akimbo(side)
      const push = await reading()
      assert.deepEqual(push.elected.stations, stations)
      assert.deepEqual(push.seam, neutral.seam)
      assert.equal(push.bar.lock, "from")
      assert.equal(push.sweep.length, 9)
      assert.equal(push.sweep[1].finite_cut, null)
      assert.ok(push.elected.inverse_residual < 1e-9)
      await akimbo("reverse")
      const pull = await reading()
      assert.deepEqual(pull.seam, neutral.seam)
      assert.equal(pull.bar.lock, "toward")
      assert.notDeepEqual(pull.bar.path, push.bar.path.slice().reverse())
      assert.deepEqual(pull.sweep, push.sweep.slice().reverse())
      assert.deepEqual([pull.course.from, pull.course.toward], [push.course.toward, push.course.from])
      assert.deepEqual([pull.tamping.before, pull.tamping.after], [push.tamping.after, push.tamping.before])
      reports[side] = {stations, last: push.elected, firstRefused: push.sweep[1], exactInverse: true}
      await akimbo("return")
      assert.deepEqual(await reading(), neutral)
    }
    await regard("return")
    await page.waitForFunction(view => document.querySelector("#at-rest-aperture").dataset.view === view, entering.view)
    assert.deepEqual(await state(), entering)
    await page.reload()
    await open(page.locator(".phx-connected #at-rest-things"))
    await press(page.locator("#at-rest-choice-ninth-perch"))
    await aperture.waitFor()
    const reopened = await state()
    assert.equal(reopened.turn, entering.turn)
    assert.deepEqual(reopened.receipt, entering.receipt)
    assert.deepEqual(errors, [])
    return {chart, input, turn: entering.turn, seam: neutral.seam, reports, exactReturn: true, ownReload: true}
  } finally {
    await context.close()
  }
}

try {
  const a = await witness(fixture.a, "A", "keyboard")
  const b = await witness(fixture.b, "B", "touch")
  const pointer = await witness(fixture.a, "A", "pointer")
  assert.deepEqual(pointer.seam, a.seam)
  assert.notEqual(a.seam.marks.acquired.identity.revision, b.seam.marks.acquired.identity.revision)
  await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({build, a, b, pointer}, null, 2) + "\n")
  console.log("CR-173 W S-E-A-M and independent single-edge comparisons ·", build)
} finally {
  await browser.close()
}
