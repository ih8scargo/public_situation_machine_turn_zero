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

async function actor(profile, touch) {
  const context = await browser.newContext({
    viewport: touch ? {width: 390, height: 844} : {width: 1280, height: 920},
    hasTouch: touch, reducedMotion: "reduce"
  })
  const page = await context.newPage()
  page.setDefaultTimeout(45000)
  const errors = []
  page.on("pageerror", error => errors.push(error.message))
  const elect = locator => touch ? locator.tap() : locator.press("Enter")
  const open = async details => {
    if (await details.getAttribute("open") === null) await elect(details.locator(":scope > summary"))
  }
  await page.goto(entrance)
  await open(page.locator(".phx-connected #steward-profile"))
  const form = page.locator("#steward-credentials")
  await form.locator("#profile_name").fill(profile)
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await Promise.all([page.waitForNavigation({waitUntil: "domcontentloaded"}),
    elect(form.locator('[name="profile[action]"][value="return"]'))])

  const hook = page.locator("#at-rest-hook")
  const conjoint = page.locator("#at-rest-conjoint")
  const tuple = conjoint.locator("[data-conjoint-tupleship]")
  const stage = tuple.locator("[data-tuple-stage-plate]")
  const reading = stage.locator("[data-stage-reading]")
  const control = stage.getByRole("combobox", {name: "Own filed RE-STEP"})
  const choose = name => elect(conjoint.locator(`[data-conjoint-action="${name}"]`))
  const state = () => hook.evaluate(node => {
    const app = window.liveSocket.owner(node).getHook(node).appliance
    return {turn: app.context.standing.turn, receipt: app.context.restep.acquired,
      view: app.aperture.dataset.view, selected: app.context.selected.id}
  })
  const rows = () => hook.evaluate(node => {
    const app = window.liveSocket.owner(node).getHook(node).appliance
    return app.conjointRegard.tupleship.reading.stage_plate.turn_references
  })
  async function lesson(chart) {
    await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
    await open(page.locator("#at-rest-things"))
    await elect(page.locator("#at-rest-choice-ninth-perch"))
    await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
    const entered = await state()
    await open(conjoint)
    await conjoint.and(page.locator('[data-chart="A"]')).waitFor()
    if (chart === "B") await choose("B")
    await open(tuple)
    await elect(tuple.getByRole("button", {name: "Inspect the Situationing Stage and Near Aperture"}))
    await stage.getByRole("combobox", {name: "Regarding plate"}).selectOption("lesson")
    await reading.getByText(/Own filed RE-STEP comparison withheld. 2 signed owner-local/).waitFor()
    const references = await rows()

    assert.deepEqual(references.map(row => [row.turn, row.predecessor]), [[1, 0], [2, 1]])
    assert.equal(references[1].prior_material, references[0].material)
    assert.equal(references[1].term, entered.receipt.draft_revision)
    assert.equal(references[1].material, entered.receipt.material)
    assert.notEqual(references[0].term, references[1].term)
    assert.notEqual(references[0].receipt_link, references[1].receipt_link)

    for (const row of references) {
      await control.selectOption(String(row.turn))
      await reading.getByText(new RegExp(`Own verified TURN ${row.turn} FROM ${row.predecessor}.*${row.term}`)).waitFor()
    }
    await control.selectOption("")
    await reading.getByText(/comparison withheld/).waitFor()
    await stage.getByRole("combobox", {name: "Regarding plate"}).selectOption("pretending")
    await reading.getByText(/Standing COB Mark · tip/).waitFor()
    await reading.getByText(/Acquired Gauge · TURN 2.*entered NIL.*Same-occurrence Bar\/Gauge join held/).waitFor()
    await choose("return")
    await page.waitForFunction(view => document.querySelector("#at-rest-aperture").dataset.view === view, entered.view)
    assert.deepEqual(await state(), entered)
    return references
  }
  return {context, page, errors, lesson}
}

try {
  const a = await actor(fixture.a, false)
  const b = await actor(fixture.b, true)
  const aa = await a.lesson("A")
  const bb = await b.lesson("B")
  for (const left of aa) for (const right of bb) {
    assert.notEqual(left.term, right.term)
    assert.notEqual(left.receipt_link, right.receipt_link)
  }
  await b.page.reload()
  assert.deepEqual(await b.lesson("B"), bb)
  await a.page.reload()
  assert.deepEqual(await a.lesson("A"), aa)
  assert.deepEqual([...a.errors, ...b.errors], [])
  await Promise.all([a.context.close(), b.context.close()])
  await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({build, a: aa, b: bb,
    exactReturn: true, ownReload: true, independent: true, withheld: true}, null, 2) + "\n")
  console.log("CR-173 two owner-local signed TURN histories ·", build)
} finally {
  await browser.close()
}
