import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const base = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_CR274_FIXTURE_FILE, "utf8"))
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})

async function enter(owner, chart) {
  const context = await browser.newContext({viewport: {width: 1280, height: 920}})
  const page = await context.newPage()
  page.setDefaultTimeout(90000)
  await page.route("**/phoenix/live_reload/**", route => route.abort())
  await page.routeWebSocket(/\/phoenix\/live_reload\//, socket => socket.close())
  assert.equal((await page.goto(base, {waitUntil: "domcontentloaded"})).status(), 200)
  await page.locator(".phx-connected #steward-profile > summary").click()
  const credentials = page.locator("#steward-credentials")
  await credentials.locator("#profile_name").fill(owner)
  await credentials.locator("#profile_password").fill("synthetic-private-passphrase")
  await credentials.locator('[name="profile[action]"][value="return"]').click()
  await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
  const ninth = page.locator("#at-rest-choice-ninth-perch")
  if (!(await ninth.isVisible())) await page.locator("#at-rest-things > summary").click()
  await ninth.click()
  await page.locator("#regard-ninth-diorama").click()
  const root = page.locator(".phx-connected #diorama-dimensional")
  await root.waitFor()
  assert.equal(await root.getAttribute("data-build"), build)
  const field = key => root.locator(`[data-gallery-${key}]`)
  const grocery = key => field("grocery-" + key)
  const geo = key => field("geo-" + key)
  const gallery = root.locator('[data-layer="gallery"]')
  const pixels = () => root.locator("canvas[data-world]").evaluate(node => node.toDataURL())
  const before = await pixels()
  await gallery.click()
  await field("chart").selectOption(chart)
  for (let step = 0; step < 3; step++) await field("inward").click()
  await field("authorize").click()
  await field("grocery").waitFor()
  if (await field("grocery").getAttribute("open") === null) {
    await field("grocery").locator(":scope > summary").click()
  }
  await grocery("own-read").click()
  await grocery("status").filter({hasText: /authorized authored|Own HERE/}).waitFor()
  const openReceipt = async receipt => {
    await grocery("cartridge").selectOption(receipt)
    await grocery("own-read").click()
    await grocery("status").filter({hasText: "received Cartridge"}).waitFor()
  }
  const native = (cartridge) => root.evaluate(async (node, {chart, cartridge}) => {
    const data = JSON.parse(node.dataset.dimensional)
    const hook = window.liveSocket.owner(node).getHook(node)
    return new Promise(resolve => hook.pushEvent("ninth-pivot-reference", {
      ...data.access, action: "gallery-flooring", election: "grocery-own-read",
      revision: data.digest, level: 0, room: "ROOMING/01", kind: "door",
      chart, visibility: "own", cartridge
    }, response => resolve(response.grocery_line)))
  }, {chart, cartridge})
  const geography = (election = "read", fields = {}) => root.evaluate(async (node, {chart, election, fields}) => {
    const data = JSON.parse(node.dataset.dimensional)
    const hook = window.liveSocket.owner(node).getHook(node)
    return new Promise(resolve => hook.pushEvent("ninth-pivot-reference", {
      ...data.access, action: "gallery-flooring", election: "geo-" + election,
      revision: data.digest, level: 0, room: "ROOMING/01", kind: "door",
      chart, visibility: "own", ...fields
    }, response => resolve(response.geographical_bearinging)))
  }, {chart, election, fields})
  const openGeography = async () => {
    const panel = field("geo")
    if ((await panel.getAttribute("open")) === null) await panel.locator(":scope > summary").click()
    await geo("read").click()
    await geo("status").filter({hasText: "Own appointments"}).waitFor()
  }
  const returnFromGallery = async () => {
    await grocery("return").click()
    await field("leave").click()
    assert.equal(await pixels(), before)
    assert.equal(await gallery.evaluate(button => document.activeElement === button), true)
  }
  return {context, grocery, openReceipt, native, geo, geography, openGeography, returnFromGallery}
}

try {
  const references = new Set()
  const readings = []
  const geographical = []
  const garden = {purpose: "visit-public-garden", destination: "synthetic-public-garden"}
  for (const [index, household] of fixture.households.entries()) {
    const chart = index === 0 ? "A" : "B"
    const session = await enter(household.name, chart)
    const {grocery} = session
    await session.openReceipt(household.receipt)
    const authored = await session.native(household.receipt)
    references.add(authored.authored.reference)
    assert.equal(authored.demand, "none")
    await grocery("recipe").selectOption("breakfast")
    await grocery("prepare").click()
    await grocery("status").filter({hasText: "local revision 1"}).waitFor()
    await grocery("ingredient").selectOption("tomatoes")
    await grocery("amount").fill(index === 0 ? "200" : "400")
    await grocery("preview").click()
    await grocery("change").waitFor()
    await grocery("decline").click()
    assert.equal((await session.native(household.receipt)).history.length, 0)
    await grocery("preview").click()
    await grocery("elect").click()
    await grocery("rows").getByText(index === 0 ? /unmet 100 g/ : /unmet 0 g/).waitFor()
    readings.push(await session.native(household.receipt))
    await session.openGeography()
    await session.geo("regard").click()
    await session.geo("status").filter({hasText: "region relation unknown"}).waitFor()
    await session.geo("region").selectOption(index === 0 ? "synthetic-coast" : "synthetic-inland")
    await session.geo("appoint-region").click()
    await session.geo("status").filter({hasText: index === 0 ?
      "same demonstration region" : "different demonstration region"}).waitFor()
    const current = await session.geography()
    assert.equal(current.permissions.availability, "held")
    assert.equal(current.permissions.furnishing, "held")
    geographical.push(current)
    await session.geo("return").click()
    await session.returnFromGallery()
    await session.context.close()
  }

  assert.equal(references.size, 1)
  assert.notEqual(readings[0].binding, readings[1].binding)
  for (const [index, household] of fixture.households.entries()) {
    const reopened = await enter(household.name, index === 0 ? "B" : "A")
    await reopened.openReceipt(household.receipt)
    assert.deepEqual(await reopened.native(household.receipt), readings[index])
    await reopened.openGeography()
    assert.deepEqual(await reopened.geography(), geographical[index])
    const current = geographical[index]
    for (const radius of [1, 10, 100]) {
      assert.deepEqual(await reopened.geography("regard", {...garden, radius,
        binding: current.binding, expected: current.revision}), {status: "geographical_scope_held"})
    }
    assert.deepEqual(await reopened.geography("furnish", {recipient: fixture.other,
      binding: current.binding, expected: current.revision}), {status: "geographical_scope_held"})
    assert.deepEqual(await reopened.geography(), current)
    if (index === 0) {
      await reopened.geo("withdraw-region").click()
      await reopened.geo("status").filter({hasText: "region relation unknown"}).waitFor()
      await reopened.geo("withdraw-regard").click()
      await reopened.geo("status").filter({hasText: "Garden Regard unelected"}).waitFor()
      assert.equal((await reopened.geography()).result, null)

      await reopened.grocery("ingredient").selectOption("tomatoes")
      await reopened.grocery("unit").selectOption("mg")
      await reopened.grocery("amount").fill("250000")
      await reopened.grocery("preview").click()
      await reopened.grocery("elect").click()
      await reopened.grocery("rows").getByText(/unmet 50 g/).waitFor()
    }
    await reopened.context.close()
  }
  const other = await enter(fixture.other, "A")
  assert.equal((await other.native(fixture.households[0].receipt)).status, "authored_line_held")
  assert.equal(await other.grocery("cartridge-choice").isHidden(), true)
  const foreign = geographical[0]
  assert.deepEqual(await other.geography("regard", {...garden,
    binding: foreign.binding, expected: foreign.revision}), {status: "geographical_scope_held"})
  assert.equal((await other.geography()).revision, 0)
  await other.context.close()
  console.log("Connected Cartridge and manual Geographical Bearinging passed: two private households, reciprocal charts, exact Return, changed provisions, independent venue regard, withdrawal and foreign/probe refusals")
} finally {
  await browser.close()
}
