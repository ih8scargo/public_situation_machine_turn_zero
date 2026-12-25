import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"
import {join} from "node:path"
import {setTimeout as delay} from "node:timers/promises"

const scratch = process.env.PSM_CR249_B04_SCRATCH
const build = process.env.THIRTIETH_EXPECT_BUILD
const url = process.env.PSM_BROWSER_MACHINE_URL
assert.match(url, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
const {chromium} = await import(process.env.STEERING_PLAYWRIGHT)
const browser = await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,
  args:["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const errors = []

async function fixture(name) {
  const timeout = Date.now() + 90000
  while (Date.now() < timeout) {
    try { return JSON.parse(await readFile(join(scratch, name + ".json"), "utf8")) }
    catch (error) { if (error.code !== "ENOENT") throw error }
    await delay(100)
  }
  throw new Error("Fixture did not finish " + name)
}

const acknowledge = name => writeFile(join(scratch, name + "-seen"), "ok", {mode:0o600})

async function openNinth(page, profile) {
  const root = page.locator("#at-rest")
  assert.equal(await root.getAttribute("data-build"), build)
  const authenticated = page.locator(".phx-connected #steward-authenticated")
  const form = page.locator(".phx-connected #steward-credentials")
  await authenticated.or(form).first().waitFor({state:"attached"})
  if (await authenticated.count() === 0) {
    const profilePanel = page.locator("#steward-profile")
    if (await profilePanel.getAttribute("open") === null) await profilePanel.locator(":scope > summary").click()
    await form.locator("#profile_name").fill(profile)
    await form.locator("#profile_password").fill("synthetic-private-passphrase")
    await form.locator('[name="profile[action]"][value="return"]').click()
  }
  await authenticated.waitFor({state:"attached"})
  const things = page.locator("#at-rest-things")
  if (await things.getAttribute("open") === null) await things.locator(":scope > summary").click()
  await page.locator("#at-rest-choice-ninth-perch").click()
  await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
  await page.locator("#regard-ninth-diorama").click()
  await page.locator("#diorama-dimensional").waitFor()
}

async function read(page) {
  return JSON.parse(await page.locator("#diorama-dimensional").getAttribute("data-dimensional")).restep_framing
}

try {
  const evidence = []
  for (const {chart, profile} of await fixture("manifest")) {
    const context = await browser.newContext({viewport:{width:1280,height:920}, reducedMotion:"reduce"})
    const page = await context.newPage()
    page.on("pageerror", error => errors.push(error.message))
    await page.goto(url)
    await openNinth(page, profile)
    const zero = await read(page)
    assert.equal(zero.turn, 0)
    assert.deepEqual(zero.cells.map(row => row.phase), ["entering", "unavailable", "unavailable"])
    await acknowledge(chart + "-0")

    const results = []
    for (const index of [1, 2]) {
      const step = chart + "-" + index
      await fixture(step + "-prepared")
      await page.reload()
      await openNinth(page, profile)
      const prepared = await read(page)
      assert.equal(prepared.turn, index - 1)
      assert.equal(prepared.cells[index].phase, "prepared")
      await acknowledge(step + "-prepared")

      const actual = await fixture(step + "-acquired")
      await page.reload()
      await openNinth(page, profile)
      const current = await read(page)
      assert.equal(current.turn, index)
      const cell = current.cells[index]
      assert.equal(cell.phase, "acquired · current")
      assert.equal(cell.receipt, actual.receipt)
      assert.equal(cell.predecessor_link, actual.predecessor)
      assert.equal(cell.term, actual.term)
      assert.equal(cell.file.id, actual.file)
      assert.equal(cell.road.registration, actual.road)
      assert.deepEqual(cell.frame.A.corners, actual.plane.corners)
      assert.deepEqual(cell.geometry.A.head, actual.head)
      assert.deepEqual(cell.geometry.A.tail, actual.tail)
      assert.equal(cell.isolated_budget.remaining, actual.remaining)
      assert.deepEqual(cell.continuity.lines.map(line => line.id), ["half-here", "half-across"])
      assert.equal(cell.continuity.acquired, null)
      for (const signed of ["A","B"]) {
        const [here, across] = cell.continuity.lines.map(line => line.charts[signed])
        assert.deepEqual(here.toward, across.from)
        assert.ok(here.inverse_residual < 1e-9 && across.inverse_residual < 1e-9)
      }
      assert.deepEqual(current.current.succession.departure_frame,cell.departure_frame)
      if (index === 2) {
        assert.equal(current.cells[1].phase, "retained historical")
        assert.equal(current.cells[1].receipt, results[0].receipt)
        assert.ok(cell.predecessor_link)
        assert.equal(cell.predecessor.turn, 1)
        assert.equal(cell.predecessor.revision, current.cells[1].term)
        assert.deepEqual(current.current.succession.frame,current.cells[1].frame)
        assert.equal(cell.successive_pin_tail.previous_term, current.cells[1].term)
        assert.deepEqual(cell.successive_pin_tail.charts.A.from, current.cells[1].geometry.A.tail)
        assert.deepEqual(cell.successive_pin_tail.charts.A.toward, cell.geometry.A.tail)
        if (cell.successive_pin_tail.charts.A.chord === 0) {
          assert.equal(cell.successive_pin_tail.charts.A.direction,null)
        }
        assert.equal(current.cells[1].file.id, cell.file.id)
        assert.equal(current.cells[1].file.revision, cell.file.revision)
      }

      const host = page.locator("#diorama-dimensional")
      const framing = host.locator("[data-restep-framing]")
      await framing.locator(":scope > summary").click()
      const row = framing.locator('[data-framing-cell="' + index + '"]')
      const selectChart = async target => {
        await host.locator("select[data-chart]").selectOption(target)
        await host.locator("button[data-reference]").click()
        assert.equal(await row.getAttribute("data-chart"), target)
      }
      if (chart === "B") await selectChart("B")
      const before = await row.locator("pre").textContent()
      assert.match(before,/HALF FOR HERE/)
      assert.match(before,/HALF FOR HERE FROM OVER ACROSS FROM HERE/)
      const currentText = await framing.locator("[data-framing-current]").textContent()
      if (cell.departure_frame) assert.match(currentText,/Current course departure plane/)
      if (index === 2) assert.match(currentText,/Retained predecessor frame/)
      await selectChart(chart === "A" ? "B" : "A")
      assert.notEqual(await row.locator("pre").textContent(), before)
      await host.locator("button[data-return]").click()
      assert.equal(await row.getAttribute("data-chart"), chart)
      assert.equal(await row.locator("pre").textContent(), before)
      assert.deepEqual(await read(page), current)

      await page.reload()
      await openNinth(page, profile)
      assert.deepEqual(await read(page), current)
      results.push({...actual, signedChartInverse: current.datums[chart].inverse, exactReturn:true, exactReload:true})
      await acknowledge(step + "-acquired")
    }
    evidence.push({chart, observed:[0, 1, 2], evidence:results})
    await context.close()
  }
  assert.deepEqual(errors, [])
  console.log(JSON.stringify({build, evidence}, null, 2))
} finally {
  await browser.close()
}
