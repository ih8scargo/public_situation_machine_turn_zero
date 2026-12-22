import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const route = process.env.PSM_BROWSER_MACHINE_URL
const expectedBuild = process.env.THIRTIETH_EXPECT_BUILD
const owners = JSON.parse(await readFile(process.env.PSM_YAW_RETAINED_FIXTURE, "utf8"))
assert.match(route, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(expectedBuild, /^[a-f0-9]{40}$/)
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})

async function witness(profile, first, marks) {
  const touch = first === "B"
  const second = touch ? "A" : "B"
  const context = await browser.newContext({
    viewport: touch ? {width: 390, height: 844} : {width: 1280, height: 920},
    hasTouch: touch, reducedMotion: "reduce"
  })
  try {
    const page = await context.newPage()
    page.setDefaultTimeout(35000)
    const errors = []
    page.on("pageerror", error => errors.push(error.message))
    const click = target => touch ? target.tap() : target.click()
    const open = async details => {
      if (await details.getAttribute("open") === null) await click(details.locator(":scope > summary"))
    }
    assert.equal((await page.goto(route)).status(), 200)
    await open(page.locator(".phx-connected #steward-profile"))
    const auth = page.locator("#steward-credentials")
    await auth.locator("#profile_name").fill(profile)
    await auth.locator("#profile_password").fill("synthetic-private-passphrase")
    await Promise.all([page.waitForNavigation({waitUntil: "domcontentloaded"}),
      click(auth.locator('[name="profile[action]"][value="return"]'))])

    const panel = page.locator("#at-rest-conjoint")
    const canvas = page.locator("#at-rest-canvas")
    const aperture = page.locator("#at-rest-aperture")
    const tuple = panel.locator("[data-conjoint-tupleship]")
    const action = name => panel.locator(`[data-conjoint-action="${name}"]`)
    const pose = () => aperture.getAttribute("data-view")
    const measure = () => page.locator("#at-rest-hook").evaluate(node => {
      const app = window.liveSocket.owner(node).getHook(node).appliance
      const {measurement} = app.conjointRegard
      const retained = measurement?.tupleship.five_seven.authored.retained
      return {retained, letter: measurement?.tupleship.reciprocal_gallery.letter,
        receipt: app.context.restep}
    })
    const chooseNinth = async () => {
      await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
      assert.equal(await page.locator("#at-rest").getAttribute("data-build"), expectedBuild)
      await open(page.locator("#at-rest-things"))
      await click(page.locator("#at-rest-choice-ninth-perch"))
      await aperture.and(page.locator('[data-selected="ninth-perch"][data-renderer="three"]')).waitFor()
    }
    const chart = async name => {
      await click(action(name))
      await panel.and(page.locator(`[data-chart="${name}"]`)).waitFor()
    }

    await chooseNinth()
    const entry = await pose()
    const before = (await measure()).receipt
    assert.equal(before.acquired.marks.count, marks)
    await open(panel)
    await panel.and(page.locator('[data-chart="A"]')).waitFor()
    if (first === "B") await chart(first)
    const initial = await measure()
    assert.equal(initial.retained.reciprocal_debit, 0)
    assert.equal(initial.retained.addresses.length, marks)
    assert.equal(new Set(initial.retained.addresses.map(row => row.identity)).size, marks)
    assert.deepEqual(initial.retained.addresses.map(row => row.address), Array.from({length: marks}, (_, i) => i + 1))
    await open(tuple)
    await click(tuple.locator('[data-tuple-action="authored-addresses"]'))
    await open(tuple.locator("[data-tuple-material-details]"))
    const address = tuple.getByRole("combobox", {name: "Authored address", exact: true})
    const course = tuple.getByRole("list", {name: "Same Letter course"})
    for (let number = 1; number <= marks; number++) {
      await address.selectOption(String(number))
      await course.getByText(/First unsupported physical joint/).waitFor()
      await course.getByText(number === 1 ? /binds the filed computational Head/ : /transverse frame for this address are unregistered/).waitFor()
    }
    assert.equal(await tuple.getByRole("button", {name: "Next authored address"}).isDisabled(), true)
    const firstPose = await pose()
    await canvas.press("ArrowLeft")
    await page.waitForFunction(prior => document.querySelector("#at-rest-aperture").dataset.view !== prior, firstPose)
    const changedPose = await pose()
    await chart(second)
    const reciprocal = (await measure()).retained.addresses
    for (const [i, current] of reciprocal.entries()) {
      const {position: originalPoint, ...original} = initial.retained.addresses[i]
      const {position: currentPoint, ...identity} = current
      assert.deepEqual(identity, original)
      if (originalPoint) {
        const [x, y, z] = originalPoint
        const expected = first === "A" ? [x + 3, z + 5.02, 0.4 - y] : [x - 3, 0.4 - z, y - 5.02]
        assert.ok(currentPoint.every((value, axis) => Math.abs(value - expected[axis]) < 1e-9))
      } else assert.equal(currentPoint, null)
    }
    await chart(first)
    await page.waitForFunction(prior => document.querySelector("#at-rest-aperture").dataset.view === prior, changedPose)
    assert.deepEqual(await measure(), initial)
    assert.equal(await address.inputValue(), String(marks))
    await action("return").press("Enter")
    await page.waitForFunction(prior => document.querySelector("#at-rest-aperture").dataset.view === prior, entry)
    await page.reload({waitUntil: "domcontentloaded"})
    await chooseNinth()
    assert.deepEqual((await measure()).receipt, before)
    assert.deepEqual(errors, [])
    return {chart: first, count: marks, soleBoundHead: initial.retained.addresses.filter(row => row.position)
      .map(row => ({address: row.address, position: row.position, source: row.position_source})),
      transverseBindings: initial.retained.addresses.filter(row => row.transverse_letter_orientation).length,
      nativeCageId: initial.letter.id, reciprocalDebit: initial.retained.reciprocal_debit,
      exactReturnAndReload: true, independentPivotPreserved: true, distinctOwnerReceipt: true}
  } finally {
    await context.close()
  }
}

try {
  const lanes = [await witness(owners.pupil, "B", 17), await witness(owners.teacher, "A", 31)]
  await writeFile(process.env.PSM_CR166_BROWSER_EVIDENCE, JSON.stringify({build: expectedBuild, lanes}, null, 2) + "\n")
} finally {
  await browser.close()
}
