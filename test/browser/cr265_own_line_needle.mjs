import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const url = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
assert.ok(url && build && process.env.PSM_CR261_FIXTURE_FILE)
const owners = JSON.parse(await readFile(process.env.PSM_CR261_FIXTURE_FILE, "utf8")).slice(0, 2)
const bindings = []

async function enter(page, owner) {
  page.setDefaultTimeout(90000)
  await page.route("**/phoenix/live_reload/**", route => route.abort())
  await page.routeWebSocket(/\/phoenix\/live_reload\//, socket => socket.close())
  assert.equal((await page.goto(url, {waitUntil: "domcontentloaded"})).status(), 200)
  await page.locator(".phx-connected #steward-profile > summary").click()
  const form = page.locator("#steward-credentials")
  await form.locator("#profile_name").fill(owner.name)
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await form.locator('[name="profile[action]"][value="return"]').click()
  await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
  const ninth = page.locator("#at-rest-choice-ninth-perch")
  if (!(await ninth.isVisible())) await page.locator("#at-rest-things > summary").click()
  await ninth.click()
  await page.locator("#regard-ninth-diorama").click()
}

try {
  for (const [index, owner] of owners.entries()) {
    const context = await browser.newContext({viewport: {width: 1280, height: 920}})
    const page = await context.newPage()
    const errors = []
    page.on("pageerror", error => errors.push(error.message))
    await enter(page, owner)
    const root = page.locator(".phx-connected #diorama-dimensional")
    await root.waitFor()
    assert.equal(await root.getAttribute("data-build"), build)
    const start = JSON.parse(await root.getAttribute("data-dimensional")).restep_framing
    const canvas = root.locator("canvas[data-world]")
    const pixels = () => canvas.evaluate(node => node.toDataURL())
    const before = await pixels()
    const gallery = root.locator('[data-layer="gallery"]')
    const field = key => root.locator(`[data-gallery-${key}]`)
    const durable = key => field("durable-" + key)
    const chart = index === 0 ? "A" : "B"

    async function open(side) {
      await gallery.click()
      await field("chart").selectOption(side)
      for (let step = 0; step < 3; step++) await field("inward").click()
      await field("durable").locator(":scope > summary").click()
      await durable("read").click()
      await durable("controls").waitFor()
    }

    await open(chart)
    await durable("placement").filter({hasText: "Ready for your Quilling."}).waitFor()
    const text = `Independently authored synthetic Line ${index + 1}`
    await durable("text").fill("A declined draft")
    await durable("decline").click()
    assert.equal(await durable("text").inputValue(), "")
    await durable("text").fill(text)
    await durable("place").click()
    await durable("placement").filter({hasText: text}).waitFor()
    await durable("setting").selectOption(index === 0 ? "inquire_on_request" : "quiet")
    await durable("condition").click()
    await durable("state").filter({hasText: /Own Conditioning revision 1/}).waitFor()
    if (index === 0) {
      await durable("inquire").click()
      await durable("question").filter({hasText: /What relation shall we inspect/}).waitFor()
    } else assert.ok(await durable("inquire").isDisabled())
    await durable("lantern").click()
    await durable("state").filter({hasText: "Own Lanterning retained"}).waitFor()
    await durable("propose").click()
    await durable("state").filter({hasText: "Common Revisioning proposal pending"}).waitFor()

    const report = await root.evaluate(async (node, chart) => {
      const data = JSON.parse(node.dataset.dimensional)
      const hook = window.liveSocket.owner(node).getHook(node)
      const native = fields => new Promise(resolve => hook.pushEvent("ninth-pivot-reference", {
        ...data.access, action: "gallery-flooring", election: "durable-read",
        revision: data.digest, level: 0, room: "ROOMING/01", kind: "door",
        chart, visibility: "own", ...fields
      }, resolve))
      const current = (await native({})).durable_line
      const opposite = (await native({chart: chart === "A" ? "B" : "A"})).durable_line
      return {current, opposite, refused: await Promise.all([
        native({revision:"stale"}), native({visibility:"public"}), native({room:"ROOMING/02"}),
        native({election:"durable-place", binding:"foreign", expected:current.revision, text:"foreign"})
      ])}
    }, chart)
    bindings.push(report.current.binding)
    assert.equal(report.current.binding, report.opposite.binding)
    assert.deepEqual(report.current.placement, report.opposite.placement)
    assert.deepEqual(report.current.condition, report.opposite.condition)
    assert.equal(report.current.placement.operation_performed, false)
    assert.equal(report.current.placement.text, text)
    assert.ok(report.refused.every(read => ["source_held", "line_source_held"].includes(read.durable_line?.status)))

    await field("leave").click()
    assert.equal(await pixels(), before)
    assert.equal(await gallery.evaluate(button => document.activeElement === button), true)
    if (await field("durable").getAttribute("open") !== null) await field("durable").locator(":scope > summary").click()
    await open(chart === "A" ? "B" : "A")
    await durable("placement").filter({hasText: text}).waitFor()
    await durable("state").filter({hasText: /Own Conditioning revision 1.*Own Lanterning retained/}).waitFor()

    await page.locator("#return-ninth-diorama").click()
    await page.locator('#at-rest-aperture[data-selected="ninth-perch"]').waitFor()
    await page.locator("#regard-ninth-diorama").click()
    await root.waitFor()
    assert.deepEqual(JSON.parse(await root.getAttribute("data-dimensional")).restep_framing, start)
    await open(chart)
    await durable("placement").filter({hasText:text}).waitFor()
    assert.deepEqual(errors, [])
    console.log(`Authenticated NINTH · ${chart} · private Needle, own Conditioning, Lanterning and exact Return passed`)
    await context.close()
  }
  assert.notEqual(bindings[0], bindings[1])
} finally {
  await browser.close()
}
