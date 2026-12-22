// Read-only ordinary verifier for the already-filed synthetic 31-address occurrence.
import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const profiles = JSON.parse(await readFile(process.env.PSM_CR094_FIXTURE_FILE, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.equal(build, "2460c05df4794653f2e67b163b5bcc60ed436119")

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
try {
  const page = await browser.newPage({viewport: {width: 1280, height: 920}, reducedMotion: "reduce"})
  page.setDefaultTimeout(45000)
  const errors = []
  page.on("pageerror", error => errors.push(error.message))
  const open = async details => {
    if (await details.getAttribute("open") === null) await details.locator(":scope > summary").click()
  }
  const course = page.locator("#at-rest-conjoint")
  const tuple = course.locator("[data-conjoint-tupleship]")
  const action = name => course.locator(`[data-conjoint-action="${name}"]`)
  const choose = async chart => {
    await action(chart).press("Enter")
    await course.and(page.locator(`[data-chart="${chart}"]`)).waitFor()
  }
  const app = () => page.locator("#at-rest-hook").evaluate(el => {
    const hook = window.liveSocket.owner(el).getHook(el).appliance
    const acquired = hook.context.restep?.acquired
    const retained = hook.conjointRegard?.measurement?.tupleship?.five_seven?.authored?.retained
    return {
      acquired: acquired && {turn: acquired.turn, marks: acquired.marks},
      retained: retained && {file: retained.file, term: retained.term, turn: retained.turn,
        addresses: retained.addresses, debit: retained.reciprocal_debit}
    }
  })

  assert.equal((await page.goto(entrance)).status(), 200)
  await open(page.locator(".phx-connected #steward-profile"))
  const form = page.locator("#steward-credentials")
  await form.locator("#profile_name").fill(profiles.teacher)
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await Promise.all([page.waitForNavigation({waitUntil: "domcontentloaded"}),
    form.locator('[name="profile[action]"][value="return"]').click()])
  await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)

  await open(page.locator("#at-rest-things"))
  await page.locator("#at-rest-choice-ninth-perch").click()
  const aperture = page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]')
  await aperture.waitFor()
  const before = (await app()).acquired
  assert.equal(before.marks.count, 31)
  const pose = await aperture.getAttribute("data-view")
  await open(course)
  await course.and(page.locator('[data-chart="A"]')).waitFor()
  await choose("B")
  await open(tuple)
  await tuple.getByRole("button", {name: "Read ordered authored addresses"}).press("Enter")
  const select = tuple.getByRole("combobox", {name: "Authored address", exact: true})
  const status = tuple.locator("[data-tuple-address-status]")
  const previous = tuple.getByRole("button", {name: "Previous authored address"})
  const next = tuple.getByRole("button", {name: "Next authored address"})
  const material = tuple.getByRole("list", {name: "Same Letter course"})
  await open(tuple.locator("[data-tuple-material-details]"))
  const rows = []
  const initial = (await app()).retained

  for (const address of [1, 12, 16, 31]) {
    await select.selectOption(String(address))
    assert.equal(await select.inputValue(), String(address))
    const reading = initial.addresses[address - 1]
    assert.equal(reading.address, address)
    assert.equal(await previous.isDisabled(), address === 1)
    assert.equal(await next.isDisabled(), address === 31)
    const qualifier = address === 1 ? /filed computational Head/ : /transverse frame for this address are unregistered/
    await material.getByText(qualifier).waitFor()
    const same = (await app()).retained
    assert.equal(same.turn, 1)
    assert.equal(same.debit, 0)
    assert.deepEqual(same.file, initial.file)
    assert.equal(same.term, initial.term)
    rows.push({address, identity: reading.identity, glyph: reading.glyph,
      previousDisabled: address === 1, nextDisabled: address === 31, status: await status.innerText()})
  }
  assert.equal(rows[0].glyph, rows[1].glyph)
  assert.notEqual(rows[0].identity, rows[1].identity)
  await choose("A")
  assert.equal(await select.inputValue(), "31")
  const aboard = (await app()).retained
  assert.deepEqual(aboard.addresses.map(row => row.identity), initial.addresses.map(row => row.identity))
  assert.equal(aboard.term, initial.term)
  assert.deepEqual(aboard.file, initial.file)
  assert.equal(aboard.debit, 0)
  await action("return").press("Enter")
  assert.equal(await aperture.getAttribute("data-view"), pose)
  await page.reload()
  await page.waitForFunction(() => {
    const node = document.querySelector("#at-rest-hook")
    return node && window.liveSocket?.isConnected() &&
      window.liveSocket.owner(node)?.getHook(node)?.appliance?.context?.restep?.acquired
  })
  assert.deepEqual((await app()).acquired, before)
  assert.deepEqual(errors, [])
  await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({build, chartFirst: "B",
    source: initial.file, term: initial.term, rows, reciprocalDebit: 0, exactReturnAndReload: true}))
} finally {
  await browser.close()
}
