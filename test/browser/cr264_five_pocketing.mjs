import assert from "node:assert/strict"
import {readFile, writeFile, access} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const ordinary = process.env.PSM_BROWSER_MACHINE_URL
const fixture = process.env.PSM_CR261_FIXTURE_FILE
const url = ordinary || "http://127.0.0.1:4001/workshop/diorama-at-rest?regard=dimension"
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})

let firstBinding

async function verify(page, chart, index) {
  const root = page.locator(".phx-connected #diorama-dimensional")
  await root.waitFor()
  if (ordinary) assert.equal(await root.getAttribute("data-build"), process.env.THIRTIETH_EXPECT_BUILD)
  const canvas = root.locator("[data-world]")
  const pixels = () => canvas.evaluate(node => node.toDataURL())
  const original = await pixels()
  const glass = root.locator('[data-layer="glass"]')
  const article = root.locator("[data-five-pocketing-panel]")
  const field = key => article.locator(`[data-five-pocketing-${key}]`)
  await glass.click()
  await root.locator("[data-glass-chart]").selectOption(chart)
  await article.locator("summary").first().click()
  assert.equal(await article.locator("[data-five-square]").count(), 4)
  for (const [address, direction] of [["F-OUT", "G-IN → F-OUT"], ["F-IN", "F-IN → G-OUT"], ["G-OUT", "F-IN → G-OUT"], ["G-IN", "G-IN → F-OUT"]]) {
    await article.locator(`[data-five-square="${address}"]`).click()
    assert.ok((await field("reading").textContent()).includes(direction))
  }
  await field("view").selectOption("section")
  await article.getByText("Ordered boundaries, signed basis and source", {exact:true}).click()
  assert.match(await field("source").textContent(), /Groundward .*Fieldside .*physical spacing, incidence, elevation datum and output held/)
  assert.equal(await field("here").isDisabled(), true)
  await field("point").selectOption("fieldward_pair")
  await field("lock").click()
  assert.equal(await field("point").isDisabled(), true)
  assert.match(await field("comparison").textContent(), /PRETEND lock .*CENTER .*HERE 0.375 \/ OVER ACROSS 0.375/)
  await field("here").selectOption("0.25")
  assert.equal(await field("across").inputValue(), "0.375")
  await field("across").selectOption("0.5")
  assert.equal(await field("here").inputValue(), "0.25")

  if (ordinary) {
    await field("regard").click()
    await field("owner").filter({hasText: /Ready .*one COB reference.*within the signed planar boundary.*TURN 0/}).waitFor()
    await field("preview").click()
    await field("owner").filter({hasText: /PRETEND elected .*FIVE endpoints.*COB envelope/}).waitFor()

    const result = await root.evaluate(async (node, chart) => {
      const data = JSON.parse(node.dataset.dimensional)
      const hook = window.liveSocket.owner(node).getHook(node)
      const read = fields => new Promise(resolve => hook.pushEvent("ninth-pivot-reference", {
        ...data.access, action: "five-pocketing", election: "regard", visibility: "own",
        revision: data.digest, chart, ...fields
      }, reply => resolve(reply.five_pocketing)))
      const own = await read({})
      const reciprocal = await read({chart: chart === "A" ? "B" : "A"})
      const placed = await read({election: "preview", binding: own.binding, point: "fieldward_pair", here: 0.25, across: 0.5})
      const refused = await Promise.all([
        read({source: "foreign"}), read({revision: "stale"}), read({visibility: "public"}),
        read({chart: "C"}), read({election: "preview", binding: "foreign", point: "center", here: 0.25, across: 0.5}),
        read({election: "preview", binding: own.binding, point: "center", here: 0.6, across: 0.5})
      ])
      return {own, reciprocal, placed, refused}
    }, chart)
    assert.equal(result.own.binding, result.reciprocal.binding)
    assert.deepEqual(result.own.pocket, result.reciprocal.pocket)
    assert.equal(result.own.cob.count, 1)
    assert.equal(result.placed.status, "preview")
    assert.notDeepEqual(result.placed.within.from, result.placed.within.toward)
    assert.ok(result.placed.within.margin.every(value => value >= 0))
    assert.equal(result.placed.within.actual_transform, null)
    assert.equal(result.own.cob.envelope, null)
    assert.equal(result.own.cob.support, null)
    assert.equal(result.own.b58, null)
    assert.ok(result.own.footprint.margin.every(value => value >= 0))
    assert.ok(result.reciprocal.footprint.inverse_error < 1e-10)
    assert.ok(result.refused.every(reply => reply.status === "source_held"))
    console.log(`Own source ${index + 1} chart pair passed`)
    if (index === 0) firstBinding = result.own.binding
    else assert.notEqual(result.own.binding, firstBinding)
    await root.locator("[data-glass-chart]").selectOption(chart === "A" ? "B" : "A")
    assert.equal(await field("owner").textContent(), "")
    await field("regard").click()
    await field("owner").filter({hasText: /Ready .*one COB reference/}).waitFor()
  } else {
    assert.equal(await field("own").count(), 0)
  }

  await field("decline").click()
  assert.equal(await field("here").isDisabled(), true)
  await root.locator("[data-glass-leave]").click()
  assert.equal(await pixels(), original)
  assert.equal(await glass.evaluate(el => document.activeElement === el), true)
}

try {
  const owners = ordinary ? JSON.parse(await readFile(fixture, "utf8")).slice(0, 2) : [null]
  for (const [index, owner] of owners.entries()) {
    const context = await browser.newContext({viewport: {width: 1280, height: 920}})
    const page = await context.newPage()
    page.setDefaultTimeout(90000)
    const errors = []
    page.on("pageerror", error => errors.push(error.message))
    await page.route("**/phoenix/live_reload/**", route => route.abort())
    await page.routeWebSocket(/\/phoenix\/live_reload\//, socket => socket.close())
    assert.equal((await page.goto(url, {waitUntil: "domcontentloaded", timeout: 90000})).status(), 200)
    if (ordinary) {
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

    const chart = index === 0 ? "A" : "B"
    await verify(page, chart, index)
    if (ordinary) {
      await page.locator("#return-ninth-diorama").click()
      await page.locator('#at-rest-aperture[data-selected="ninth-perch"]').waitFor()
      assert.equal(await page.locator("#dimensional-clothespin").count(), 0)
    }
    assert.deepEqual(errors, [])
    console.log(`${ordinary ? "Authenticated NINTH" : "Workshop"} · ${chart} · two panes, four Squares, normalized FIVE and exact Return passed`)
    await context.close()
  }

  if (ordinary) {
    await writeFile(fixture + ".read", "")
    for (let attempt = 0; attempt < 25; attempt++) {
      if (await access(fixture + ".verified").then(() => true, () => false)) break
      await new Promise(resolve => setTimeout(resolve, 500))
    }
    assert.match(await readFile(fixture + ".verified", "utf8"), /snapshots unchanged/)
    console.log("Exact native Standing and CardMotor snapshots unchanged.")
  }
} finally {
  await browser.close()
}
